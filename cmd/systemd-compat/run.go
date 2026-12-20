package main

// The commands that run something: systemd-run, systemd-inhibit,
// systemd-cat. With no systemd to make a transient unit, hold an
// inhibitor lock or send output to the journal, each runs the command
// itself, as asked (environment, working folder, niceness), which is
// what the program calling it wanted done.

import (
	"bufio"
	"fmt"
	"io"
	"os"
	"os/exec"
	"strconv"
	"strings"
	"syscall"
)

// runOption describes one of a command's options: whether it takes a
// value.
type runOptions map[string]bool

// splitCommand reads options up to the command (the first word that isn't
// an option or an option's value, or whatever follows "--"). It returns
// the options it saw, by long or short name, each with its value (or ""),
// and the command with its arguments.
func splitCommand(args []string, takesValue runOptions) (map[string][]string, []string) {
	opts := map[string][]string{}
	for i := 0; i < len(args); i++ {
		s := args[i]
		if s == "--" {
			return opts, args[i+1:]
		}
		if !strings.HasPrefix(s, "-") || s == "-" {
			return opts, args[i:]
		}
		key, val, hasVal := strings.Cut(s, "=")
		if !strings.HasPrefix(s, "--") && len(s) > 2 && takesValue[s[:2]] {
			key, val, hasVal = s[:2], s[2:], true // -EVAR=x, -uNAME
		}
		if takesValue[key] && !hasVal && i+1 < len(args) {
			i++
			val = args[i]
		}
		opts[key] = append(opts[key], val)
	}
	return opts, nil
}

// has reports whether any of the names was given.
func has(opts map[string][]string, names ...string) bool {
	for _, n := range names {
		if _, ok := opts[n]; ok {
			return true
		}
	}
	return false
}

// first is the first value given under any of the names.
func first(opts map[string][]string, names ...string) string {
	for _, n := range names {
		if v := opts[n]; len(v) > 0 {
			return v[0]
		}
	}
	return ""
}

var runTakesValue = runOptions{
	"-u": true, "--unit": true, "-p": true, "--property": true, "--description": true,
	"--slice": true, "-E": true, "--setenv": true, "--uid": true, "--gid": true,
	"--nice": true, "--working-directory": true, "-M": true, "--machine": true,
	"-H": true, "--host": true, "--on-active": true, "--on-boot": true,
	"--on-startup": true, "--on-unit-active": true, "--on-unit-inactive": true,
	"--on-calendar": true, "--on-timezone-change": false, "--on-clock-change": false,
	"--timer-property": true, "--path-property": true, "--socket-property": true,
	"--background": true, "--service-type": true, "--expand-environment": true,
}

// systemdRun runs the command now: in the foreground for --scope, --wait,
// --pipe and --pty (which wait for it), otherwise started on its own and
// left running, as a transient service would be.
func systemdRun(args []string) int {
	opts, cmd := splitCommand(args, runTakesValue)
	if has(opts, "--on-active", "--on-boot", "--on-startup", "--on-unit-active", "--on-unit-inactive", "--on-calendar", "--on-timezone-change", "--on-clock-change") {
		note("systemd-run", "there are no timers to run things later; a schedule goes in config.star as timer(…) (manual 4)")
		return 1
	}
	if has(opts, "-M", "--machine", "-H", "--host") {
		note("systemd-run", "running on another machine or container isn't something it can do")
		return 1
	}
	if len(cmd) == 0 {
		fmt.Fprintln(os.Stderr, "systemd-run: what to run? systemd-run [OPTIONS] COMMAND [ARGS…]")
		return 1
	}
	if u := first(opts, "--uid"); u != "" && u != strconv.Itoa(os.Getuid()) && u != os.Getenv("USER") {
		note("systemd-run", "running as another account isn't done here: use doas -u %s", u)
		return 1
	}
	c := exec.Command(cmd[0], cmd[1:]...)
	c.Env = os.Environ()
	for _, e := range append(opts["-E"], opts["--setenv"]...) {
		if !strings.Contains(e, "=") {
			e += "=" + os.Getenv(e) // -E NAME passes this environment's
		}
		c.Env = append(c.Env, e)
	}
	c.Dir = first(opts, "--working-directory")
	if has(opts, "-d", "--same-dir") {
		c.Dir, _ = os.Getwd()
	}
	if n := first(opts, "--nice"); n != "" {
		if v, err := strconv.Atoi(n); err == nil {
			syscall.Setpriority(syscall.PRIO_PROCESS, 0, v) // children inherit it
		}
	}
	quiet := has(opts, "-q", "--quiet")
	if has(opts, "--scope", "--wait", "-P", "--pipe", "-t", "--pty", "-S", "--shell") {
		c.Stdin, c.Stdout, c.Stderr = os.Stdin, os.Stdout, os.Stderr
		return exitCode(c.Run())
	}
	// A service of its own: started apart from this terminal, and left.
	c.SysProcAttr = &syscall.SysProcAttr{Setsid: true}
	if err := c.Start(); err != nil {
		fmt.Fprintf(os.Stderr, "systemd-run: %v\n", err)
		return 1
	}
	if !quiet {
		unit := first(opts, "-u", "--unit")
		if unit == "" {
			unit = fmt.Sprintf("run-p%d.service", c.Process.Pid)
		}
		fmt.Fprintf(os.Stderr, "Running as unit: %s\n", unit)
	}
	c.Process.Release()
	return 0
}

var inhibitTakesValue = runOptions{"--what": true, "--who": true, "--why": true, "--mode": true}

// systemdInhibit runs the command. Escapement has no inhibitor locks to
// take (no logind keeps them), so the command runs without one.
func systemdInhibit(args []string) int {
	opts, cmd := splitCommand(args, inhibitTakesValue)
	if has(opts, "--list") {
		return 0 // none held
	}
	if len(cmd) == 0 {
		fmt.Fprintln(os.Stderr, "systemd-inhibit: what to run? systemd-inhibit [OPTIONS] COMMAND [ARGS…]")
		return 1
	}
	c := exec.Command(cmd[0], cmd[1:]...)
	c.Stdin, c.Stdout, c.Stderr = os.Stdin, os.Stdout, os.Stderr
	return exitCode(c.Run())
}

// systemdNotify tells the service manager something, for programs run
// as systemd services (READY=1 and the like). lark-init doesn't listen for
// that, so there's nothing to send and it succeeds; --booted, which asks
// whether systemd started the machine, says no.
func systemdNotify(args []string) int {
	for _, a := range args {
		if a == "--booted" {
			return 1
		}
	}
	return 0
}

var catTakesValue = runOptions{"-t": true, "--identifier": true, "-p": true, "--priority": true, "--stderr-priority": true}

// systemdCat sends a command's output, or its own input, to the journal.
// Without one, output stays where it was going: a service's goes to its
// log anyway. So it runs the command, or copies its input to its output.
func systemdCat(args []string) int {
	_, cmd := splitCommand(args, catTakesValue)
	if len(cmd) == 0 {
		w := bufio.NewWriter(os.Stdout)
		io.Copy(w, os.Stdin)
		w.Flush()
		return 0
	}
	c := exec.Command(cmd[0], cmd[1:]...)
	c.Stdin, c.Stdout, c.Stderr = os.Stdin, os.Stdout, os.Stderr
	return exitCode(c.Run())
}

// systemdTmpfiles is Artix's etmpfiles: systemd-tmpfiles itself, built
// on its own. lark-init runs it at every boot (internal/initd).
func systemdTmpfiles(args []string) int {
	path, err := exec.LookPath("etmpfiles")
	if err != nil {
		fmt.Fprintln(os.Stderr, "systemd-tmpfiles: etmpfiles isn't installed")
		return 1
	}
	if err := syscall.Exec(path, append([]string{"etmpfiles"}, args...), os.Environ()); err != nil {
		fmt.Fprintf(os.Stderr, "systemd-tmpfiles: %v\n", err)
	}
	return 1
}

// systemdSysusers makes system accounts from sysusers.d files. Escapement
// makes them with each generation, from the same files (manual 6), so a
// package's accounts are already there: nothing to do.
func systemdSysusers(args []string) int {
	return 0
}

// exitCode is a finished command's exit status, as a shell would give
// it: its own, 128+the signal that ended it, or 127 if it didn't start.
func exitCode(err error) int {
	if err == nil {
		return 0
	}
	if ee, ok := err.(*exec.ExitError); ok {
		if ws, ok := ee.Sys().(syscall.WaitStatus); ok && ws.Signaled() {
			return 128 + int(ws.Signal())
		}
		return ee.ExitCode()
	}
	fmt.Fprintln(os.Stderr, err)
	return 127
}
