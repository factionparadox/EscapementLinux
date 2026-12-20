package main

// systemctl, on lark-init.
//
// A systemd unit is a service here, and its name is the unit's without
// ".service" (systemctl restart NetworkManager.service restarts the
// networkmanager service: names are matched case-blind). What lark-init
// can do, it does: start, stop, restart, status, is-active, is-failed. What
// belongs to config.star (which services start at boot) it explains. Power
// requests go to the init's power socket, as the desktop's do. Exit
// statuses are systemctl's own, so scripts testing them still work: 0 yes,
// 3 not running, 4 no such unit, 5 not loaded.

import (
	"bytes"
	"fmt"
	"net"
	"os"
	"sort"
	"strings"
	"time"

	"github.com/factionparadox/EscapementLinux/internal/initd"
)

// What systemctl's exit statuses mean (systemctl(1), "EXIT STATUS").
const (
	exitOK         = 0
	exitFailed     = 1
	exitNotRunning = 3
	exitNoSuchUnit = 4
	exitNotLoaded  = 5
)

// unitSuffixes are the kinds of unit a name may end in.
var unitSuffixes = []string{".service", ".socket", ".timer", ".target", ".path", ".mount", ".scope", ".slice", ".device", ".swap", ".automount"}

// serviceName turns a unit's name into lark-init's: the kind cut off and
// lower case. kind is the suffix it had (".service" if none).
func serviceName(unit string) (name, kind string) {
	kind = ".service"
	for _, s := range unitSuffixes {
		if strings.HasSuffix(unit, s) {
			unit, kind = strings.TrimSuffix(unit, s), s
			break
		}
	}
	return strings.ToLower(strings.TrimSuffix(unit, "@")), kind
}

// systemctlArgs is a systemctl command line, read.
type systemctlArgs struct {
	verb   string
	names  []string
	user   bool     // --user: the person's own units, which Escapement doesn't have
	now    bool     // --now: enable/disable start/stop it too
	quiet  bool     // -q
	props  []string // -p/--property, for show
	value  bool     // --value, for show
	noFlag []string // flags it doesn't know, kept to mention
}

func parseSystemctl(args []string) systemctlArgs {
	var a systemctlArgs
	for i := 0; i < len(args); i++ {
		s := args[i]
		switch {
		case s == "--user" || s == "--global":
			a.user = true
		case s == "--system":
			a.user = false
		case s == "--now":
			a.now = true
		case s == "-q" || s == "--quiet":
			a.quiet = true
		case s == "--value":
			a.value = true
		case s == "-p" || s == "--property":
			if i+1 < len(args) {
				i++
				a.props = append(a.props, strings.Split(args[i], ",")...)
			}
		case strings.HasPrefix(s, "--property="):
			a.props = append(a.props, strings.Split(strings.TrimPrefix(s, "--property="), ",")...)
		case strings.HasPrefix(s, "-p") && len(s) > 2:
			a.props = append(a.props, strings.Split(s[2:], ",")...)
		case strings.HasPrefix(s, "-"):
			// --no-pager, --no-block, --no-legend, --full, --all, --type=…,
			// --state=…, --force, --runtime, …: nothing changes here.
			a.noFlag = append(a.noFlag, s)
		case a.verb == "":
			a.verb = s
		default:
			a.names = append(a.names, s)
		}
	}
	if a.verb == "" {
		a.verb = "list-units"
	}
	return a
}

func systemctl(args []string) int {
	a := parseSystemctl(args)

	// Power first: these don't name units.
	switch a.verb {
	case "poweroff", "reboot", "suspend", "hibernate", "hybrid-sleep", "suspend-then-hibernate", "halt", "kexec", "soft-reboot":
		return power(a.verb)
	case "is-system-running":
		// What systemctl itself says on a machine not started by
		// systemd; programs asking only want to know whether it was.
		if !a.quiet {
			fmt.Println("offline")
		}
		return exitFailed
	case "daemon-reload", "daemon-reexec", "reset-failed", "set-environment", "unset-environment", "import-environment", "revert", "preset-all", "log-level", "log-target":
		return exitOK // nothing held here needs reloading
	case "show-environment":
		for _, e := range os.Environ() {
			fmt.Println(e)
		}
		return exitOK
	}

	if a.user {
		// User units: Escapement has no per-person service manager, so
		// there's nothing for these to act on.
		if !a.quiet {
			note("systemctl", "there are no per-person services here (%s ignored)", a.verb)
		}
		switch a.verb {
		case "is-active", "is-enabled", "is-failed", "status":
			return exitNotRunning
		}
		return exitOK
	}

	switch a.verb {
	case "list-units", "list-unit-files", "list-dependencies":
		return status(nil, a.quiet)
	case "status":
		return status(a.names, a.quiet)
	case "is-active", "is-failed":
		return isActive(a)
	case "is-enabled":
		return isEnabled(a)
	case "start", "stop", "restart", "reload", "try-restart", "reload-or-restart", "try-reload-or-restart", "condrestart", "force-reload", "kill":
		return control(a)
	case "enable", "disable", "reenable", "mask", "unmask", "preset", "link":
		return enable(a)
	case "show":
		return show(a)
	case "cat":
		return cat(a.names)
	case "list-timers", "list-sockets", "list-jobs", "list-machines", "list-paths":
		return exitOK // none of these exist here
	}
	note("systemctl", "%q is one of systemd's own, which Escapement doesn't have (manual 7 has lark-init's commands)", a.verb)
	return exitFailed
}

// power asks the init's power socket, which the desktop uses too and
// anyone at the desktop (the seat group) may.
func power(verb string) int {
	req := map[string]string{
		"poweroff": "poweroff", "halt": "poweroff", "reboot": "restart", "kexec": "restart", "soft-reboot": "restart",
		"suspend": "sleep", "hybrid-sleep": "sleep", "suspend-then-hibernate": "sleep",
		"hibernate": "hibernate",
	}[verb]
	c, err := net.DialTimeout("unix", initd.PowerSocket, 2*time.Second)
	if err != nil {
		fmt.Fprintf(os.Stderr, "systemctl: can't reach the init's power socket: %v\n", err)
		return exitFailed
	}
	defer c.Close()
	fmt.Fprintln(c, req)
	reply := make([]byte, 512)
	n, _ := c.Read(reply)
	r := strings.TrimSpace(string(reply[:n]))
	if strings.HasPrefix(r, "error") {
		fmt.Fprintf(os.Stderr, "systemctl: %s\n", strings.TrimPrefix(r, "error: "))
		return exitFailed
	}
	return exitOK
}

// serviceState is one line of lark-init's status table.
type serviceState struct{ name, state, pid, line string }

// states reads lark-init's status table. It needs root, as lark-init
// status does; without it, the reason is returned.
func states() (map[string]serviceState, []string, error) {
	var buf bytes.Buffer
	if err := initd.Ask(initd.SocketPath, "status", &buf); err != nil {
		return nil, nil, err
	}
	out := map[string]serviceState{}
	var order []string
	for i, line := range strings.Split(strings.TrimRight(buf.String(), "\n"), "\n") {
		f := strings.Fields(line)
		if i == 0 || len(f) < 3 {
			continue // the heading
		}
		out[f[0]] = serviceState{name: f[0], state: f[1], pid: f[2], line: line}
		order = append(order, f[0])
	}
	return out, order, nil
}

// lookup finds a unit among the services, case-blind.
func lookup(all map[string]serviceState, unit string) (serviceState, bool) {
	name, _ := serviceName(unit)
	for n, s := range all {
		if strings.EqualFold(n, name) {
			return s, true
		}
	}
	return serviceState{}, false
}

// status prints lark-init's table, or the named services' lines.
func status(names []string, quiet bool) int {
	all, order, err := states()
	if err != nil {
		fmt.Fprintf(os.Stderr, "systemctl: %v\n", err)
		return exitFailed
	}
	if len(names) == 0 {
		if !quiet {
			fmt.Printf("%-16s %-11s %7s  %-9s %s\n", "SERVICE", "STATE", "PID", "FOR", "LAST")
			for _, n := range order {
				fmt.Println(all[n].line)
			}
		}
		return exitOK
	}
	code := exitOK
	for _, u := range names {
		s, ok := lookup(all, u)
		if !ok {
			fmt.Fprintf(os.Stderr, "Unit %s could not be found.\n", u)
			code = exitNoSuchUnit
			continue
		}
		if !quiet {
			name, _ := serviceName(u)
			fmt.Printf("● %s - a lark-init service\n     Active: %s\n   Main PID: %s\n        Log: /var/log/services/%s.log\n", u, s.state, s.pid, name)
		}
		if s.state != initd.StateRunning && code == exitOK {
			code = exitNotRunning
		}
	}
	return code
}

// isActive answers is-active (running?) and is-failed (given up on?), a
// word a unit, with 0 only if every one is.
func isActive(a systemctlArgs) int {
	all, _, err := states()
	if err != nil {
		fmt.Fprintf(os.Stderr, "systemctl: %v\n", err)
		return exitFailed
	}
	code := exitOK
	for _, u := range a.names {
		s, ok := lookup(all, u)
		word := "inactive"
		switch {
		case !ok:
			word = "inactive"
		case s.state == initd.StateRunning:
			word = "active"
		case s.state == initd.StateFailed:
			word = "failed"
		case s.state == initd.StateRestarting:
			word = "activating"
		case s.state == initd.StateStopping:
			word = "deactivating"
		}
		if !a.quiet {
			fmt.Println(word)
		}
		want := "active"
		if a.verb == "is-failed" {
			want = "failed"
		}
		if word != want {
			code = exitNotRunning
			if a.verb == "is-failed" {
				code = exitFailed
			}
		}
	}
	return code
}

// isEnabled says whether a service starts at boot: whether this
// generation has an rc script for it (config.star listed it).
func isEnabled(a systemctlArgs) int {
	code := exitOK
	for _, u := range a.names {
		name, _ := serviceName(u)
		_, err := os.Stat(initd.ServicesDir + "/" + name)
		word := "enabled"
		if err != nil {
			word, code = "disabled", exitFailed
		}
		if !a.quiet {
			fmt.Println(word)
		}
	}
	return code
}

// control starts, stops or restarts services through lark-init (root
// only, as lark-init's own commands are). reload restarts: rc scripts
// have no reload.
func control(a systemctlArgs) int {
	req := map[string]string{
		"start": "start", "stop": "stop", "kill": "stop",
	}[a.verb]
	if req == "" {
		req = "restart"
	}
	code := exitOK
	for _, u := range a.names {
		name, kind := serviceName(u)
		switch kind {
		case ".target", ".slice", ".scope", ".device", ".mount", ".swap", ".automount":
			continue // grouping and mounts: lark-init brings these up itself
		case ".socket", ".timer", ".path":
			note("systemctl", "%s: Escapement has no %s units; a timer goes in config.star as timer(…) (manual 4)", u, strings.TrimPrefix(kind, "."))
			code = exitNotLoaded
			continue
		}
		var buf bytes.Buffer
		if err := initd.Ask(initd.SocketPath, req+" "+name, &buf); err != nil {
			fmt.Fprintf(os.Stderr, "systemctl: %v\n", err)
			return exitFailed
		}
		reply := strings.TrimSpace(buf.String())
		if strings.HasPrefix(reply, "error") {
			fmt.Fprintf(os.Stderr, "Failed to %s %s: Unit %s not found.\n", a.verb, u, u)
			note("systemctl", "services start from config.star: add service(%q, unit = %q) to start the package's own (manual 7)", name, name+".service")
			code = exitNotLoaded
		}
	}
	return code
}

// enable explains where that's done: config.star decides which services
// a generation starts. It succeeds, so an installer carrying on after it
// isn't stopped; with --now, it starts or stops the service as well, if
// it's there.
func enable(a systemctlArgs) int {
	for _, u := range a.names {
		name, _ := serviceName(u)
		switch a.verb {
		case "enable", "reenable", "unmask", "preset", "link":
			note("systemctl", "services that start at boot are written in config.star: service(%q, unit = %q), then wind switch (manual 7)", name, name+".service")
		default:
			note("systemctl", "to stop %s starting at boot, take its service(…) out of config.star, then wind switch", name)
		}
	}
	if a.now {
		verb := "start"
		if a.verb == "disable" || a.verb == "mask" {
			verb = "stop"
		}
		return control(systemctlArgs{verb: verb, names: a.names, quiet: a.quiet})
	}
	return exitOK
}

// show prints the few properties anything asks for: whether it's
// running, and its process. -p chooses which; --value leaves out the
// names.
func show(a systemctlArgs) int {
	all, _, err := states()
	if err != nil {
		fmt.Fprintf(os.Stderr, "systemctl: %v\n", err)
		return exitFailed
	}
	for i, u := range a.names {
		if i > 0 {
			fmt.Println()
		}
		s, ok := lookup(all, u)
		active, sub, pid, load := "inactive", "dead", "0", "not-found"
		if ok {
			load = "loaded"
			sub = s.state
			if s.state == initd.StateRunning {
				active, pid = "active", s.pid
			} else if s.state == initd.StateFailed {
				active = "failed"
			}
		}
		props := map[string]string{"Id": u, "Names": u, "LoadState": load, "ActiveState": active, "SubState": sub, "MainPID": pid, "UnitFileState": map[bool]string{true: "enabled", false: "disabled"}[ok]}
		keys := a.props
		if len(keys) == 0 {
			for k := range props {
				keys = append(keys, k)
			}
			sort.Strings(keys)
		}
		for _, k := range keys {
			if a.value {
				fmt.Println(props[k])
			} else {
				fmt.Printf("%s=%s\n", k, props[k])
			}
		}
	}
	return exitOK
}

// cat prints a unit's file, from wherever a package put it.
func cat(names []string) int {
	code := exitOK
	for _, u := range names {
		if !strings.Contains(u, ".") {
			u += ".service"
		}
		found := false
		for _, dir := range []string{"/etc/systemd/system", "/usr/lib/systemd/system", "/usr/lib/systemd/user"} {
			b, err := os.ReadFile(dir + "/" + u)
			if err == nil {
				fmt.Printf("# %s/%s\n%s", dir, u, b)
				found = true
				break
			}
		}
		if !found {
			fmt.Fprintf(os.Stderr, "No files found for %s.\n", u)
			code = exitFailed
		}
	}
	return code
}
