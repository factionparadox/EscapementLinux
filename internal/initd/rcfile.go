// Package initd is Escapement's init: the first program the kernel runs
// (PID 1), which brings the system up, starts and watches its services,
// and takes everything down cleanly at power-off.
//
// It does not decide anything itself. Every choice (hostname, keymap,
// which services, in what order, as whom, restarted how) was made in
// config.star and written by wind into /etc/escapement/rc.conf and one rc
// script per service. The init only reads those files and carries them out.
//
// Files:
//
//	rcfile.go      reading rc.conf and the settings at the top of rc scripts
//	reaper.go      collecting every child process that exits (PID 1's duty)
//	supervisor.go  running one service and restarting it by its policy
//	boot.go        the boot sequence, from mounting /proc to the login prompt
//	shutdown.go    stopping services in reverse order and powering off
//	control.go     the root-only socket for status, start, stop and reboot
package initd

import (
	"bufio"
	"fmt"
	"io"
	"os"
	"strings"
)

// The files wind writes for the init, relative to the root.
const (
	RCConf      = "/etc/escapement/rc.conf"
	ServicesDir = "/etc/escapement/services"
)

// ReadSettings reads the key='value' lines of an rc file: rc.conf, or the
// settings block at the top of a service script. It stops at the first
// line that is neither a setting, a comment nor blank, which in a service
// script is the "export" or "exec" lines: the init never runs or evaluates
// anything to read settings.
//
// Values follow the shell rules wind writes them with: single-quoted
// strings, where '\” stands for a quote inside the value, or plain words
// without quotes (like yes and no).
func ReadSettings(r io.Reader) (map[string]string, error) {
	out := map[string]string{}
	sc := bufio.NewScanner(r)
	line := 0
	for sc.Scan() {
		line++
		text := strings.TrimSpace(sc.Text())
		if text == "" || strings.HasPrefix(text, "#") {
			continue
		}
		key, raw, ok := strings.Cut(text, "=")
		if !ok || !isName(key) {
			break // the end of the settings block
		}
		val, err := unquote(raw)
		if err != nil {
			return nil, fmt.Errorf("line %d: %w", line, err)
		}
		out[key] = val
	}
	return out, sc.Err()
}

// ReadSettingsFile is ReadSettings for a file on disk.
func ReadSettingsFile(path string) (map[string]string, error) {
	f, err := os.Open(path)
	if err != nil {
		return nil, err
	}
	defer f.Close()
	s, err := ReadSettings(f)
	if err != nil {
		return nil, fmt.Errorf("%s: %w", path, err)
	}
	return s, nil
}

// isName reports whether s is a shell variable name: letters, digits and
// underscores, not starting with a digit.
func isName(s string) bool {
	if s == "" {
		return false
	}
	for i, r := range s {
		switch {
		case r == '_', r >= 'a' && r <= 'z', r >= 'A' && r <= 'Z':
		case r >= '0' && r <= '9' && i > 0:
		default:
			return false
		}
	}
	return true
}

// unquote undoes the quoting wind's shq applies. A value is a run of pieces,
// each either '…' (taken literally) or \' (a quote) or plain characters
// with no spaces. So 'it'\”s' is it's.
func unquote(s string) (string, error) {
	var b strings.Builder
	for i := 0; i < len(s); {
		switch {
		case s[i] == '\'':
			end := strings.IndexByte(s[i+1:], '\'')
			if end < 0 {
				return "", fmt.Errorf("unclosed quote in %s", s)
			}
			b.WriteString(s[i+1 : i+1+end])
			i += end + 2
		case s[i] == '\\' && i+1 < len(s):
			b.WriteByte(s[i+1])
			i += 2
		case s[i] == ' ' || s[i] == '\t':
			// A space outside quotes ends the value (anything after it,
			// like a trailing comment, isn't part of it).
			return b.String(), nil
		default:
			b.WriteByte(s[i])
			i++
		}
	}
	return b.String(), nil
}

// ServiceSpec is what the init needs to know to run a service, read from
// the settings at the top of its rc script.
type ServiceSpec struct {
	Name         string
	Script       string   // full path of the program to run: the rc script
	Args         []string // extra arguments; only the init's own built-in services use them
	User         string   // account to run as
	Restart      string   // "no", "on-failure" or "always"
	RestartDelay string   // e.g. "1s"
	After        []string // services started before this one
}

// ReadService reads one service's rc script.
func ReadService(dir, name string) (ServiceSpec, error) {
	path := dir + "/" + name
	s, err := ReadSettingsFile(path)
	if err != nil {
		return ServiceSpec{}, err
	}
	spec := ServiceSpec{
		Name:         name,
		Script:       path,
		User:         orDefault(s["user"], "root"),
		Restart:      orDefault(s["restart"], "on-failure"),
		RestartDelay: orDefault(s["restart_delay"], "1s"),
		After:        strings.Fields(s["after"]),
	}
	switch spec.Restart {
	case "no", "on-failure", "always":
	default:
		return spec, fmt.Errorf("%s: unknown restart policy %q", path, spec.Restart)
	}
	return spec, nil
}

func orDefault(s, d string) string {
	if s == "" {
		return d
	}
	return s
}
