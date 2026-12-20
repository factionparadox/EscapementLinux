package main

// journalctl, on Escapement's logs.
//
// There's no journal: each lark-init service writes its own log,
// /var/log/services/NAME.log (manual 7). journalctl -u NAME shows that
// log, -n how many of its last lines, -f follows it as it grows, -k the
// kernel's messages (dmesg). With no unit it lists the logs there are.

import (
	"bufio"
	"fmt"
	"io"
	"os"
	"os/exec"
	"path/filepath"
	"sort"
	"strconv"
	"strings"
	"time"
)

// logDir is where lark-init's service logs are.
var logDir = "/var/log/services"

func journalctl(args []string) int {
	var units []string
	lines, follow, kernel := -1, false, false
	for i := 0; i < len(args); i++ {
		s := args[i]
		val := func() string { // the value of -x VALUE or --x=VALUE
			if k, v, ok := strings.Cut(s, "="); ok && strings.HasPrefix(k, "--") {
				return v
			}
			if len(s) > 2 && s[0] == '-' && s[1] != '-' {
				return s[2:] // -uNAME, -n50
			}
			if i+1 < len(args) {
				i++
				return args[i]
			}
			return ""
		}
		switch {
		case s == "-u" || strings.HasPrefix(s, "--unit") || (strings.HasPrefix(s, "-u") && len(s) > 2):
			units = append(units, val())
		case s == "-n" || strings.HasPrefix(s, "--lines") || (strings.HasPrefix(s, "-n") && len(s) > 2):
			if n, err := strconv.Atoi(val()); err == nil {
				lines = n
			}
		case s == "-e" || s == "--pager-end":
			if lines < 0 {
				lines = 1000 // journalctl -e shows the end: its last thousand
			}
		case s == "-f" || s == "--follow":
			follow = true
		case s == "-k" || s == "--dmesg":
			kernel = true
		case s == "--user" || s == "--user-unit":
			note("journalctl", "there are no per-person services here, so no logs of theirs")
			return 1
		case strings.HasPrefix(s, "-p") || strings.HasPrefix(s, "--priority") ||
			strings.HasPrefix(s, "-S") || strings.HasPrefix(s, "--since") ||
			strings.HasPrefix(s, "-U") || strings.HasPrefix(s, "--until") ||
			strings.HasPrefix(s, "-o") || strings.HasPrefix(s, "--output") ||
			strings.HasPrefix(s, "-t") || strings.HasPrefix(s, "--identifier"):
			// Flags that take a value Escapement's plain logs can't
			// filter by: the value is skipped and the whole log shown.
			if !strings.Contains(s, "=") && len(s) == 2 {
				i++
			}
		}
		// Everything else (-b, --no-pager, -x, -a, …) changes nothing here.
	}

	if kernel {
		cmd := exec.Command("dmesg")
		cmd.Stdout, cmd.Stderr = os.Stdout, os.Stderr
		if err := cmd.Run(); err != nil {
			fmt.Fprintf(os.Stderr, "journalctl: dmesg: %v\n", err)
			return 1
		}
		return 0
	}
	if len(units) == 0 {
		files, _ := filepath.Glob(filepath.Join(logDir, "*.log"))
		sort.Strings(files)
		note("journalctl", "each service keeps its own log in %s; journalctl -u NAME shows one:", logDir)
		for _, f := range files {
			fmt.Println("  " + strings.TrimSuffix(filepath.Base(f), ".log"))
		}
		return 0
	}

	code := 0
	var paths []string
	for _, u := range units {
		name, _ := serviceName(u)
		p := filepath.Join(logDir, name+".log")
		if _, err := os.Stat(p); err != nil {
			fmt.Fprintf(os.Stderr, "-- No entries for %s (there's no %s) --\n", u, p)
			code = 1
			continue
		}
		paths = append(paths, p)
	}
	for _, p := range paths {
		if err := printTail(p, lines, os.Stdout); err != nil {
			fmt.Fprintf(os.Stderr, "journalctl: %v\n", err)
			code = 1
		}
	}
	if follow && len(paths) > 0 {
		followLogs(paths, os.Stdout) // until interrupted
	}
	return code
}

// printTail copies a log to w: its last n lines, or all of it if n < 0.
func printTail(path string, n int, w io.Writer) error {
	f, err := os.Open(path)
	if err != nil {
		return err
	}
	defer f.Close()
	if n < 0 {
		_, err = io.Copy(w, f)
		return err
	}
	// The last n lines, kept as they go past: logs are at most 4 MB.
	ring := make([]string, 0, n)
	sc := bufio.NewScanner(f)
	sc.Buffer(make([]byte, 1<<20), 1<<20)
	for sc.Scan() {
		if n == 0 {
			continue
		}
		if len(ring) == n {
			ring = ring[1:]
		}
		ring = append(ring, sc.Text())
	}
	for _, l := range ring {
		fmt.Fprintln(w, l)
	}
	return sc.Err()
}

// followLogs prints what's added to each log as it's written, checking
// four times a second. A log started again (moved to NAME.log.1 at 4 MB)
// is followed from its new beginning.
func followLogs(paths []string, w io.Writer) {
	offset := map[string]int64{}
	for _, p := range paths {
		if fi, err := os.Stat(p); err == nil {
			offset[p] = fi.Size()
		}
	}
	for range time.Tick(250 * time.Millisecond) {
		for _, p := range paths {
			fi, err := os.Stat(p)
			if err != nil {
				continue
			}
			if fi.Size() < offset[p] {
				offset[p] = 0 // started again
			}
			if fi.Size() == offset[p] {
				continue
			}
			f, err := os.Open(p)
			if err != nil {
				continue
			}
			f.Seek(offset[p], io.SeekStart)
			n, _ := io.Copy(w, f)
			f.Close()
			offset[p] += n
		}
	}
}
