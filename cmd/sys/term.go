package main

import (
	"os"

	"golang.org/x/term"
)

// rawMode puts the terminal into raw mode, so a single keypress can be read
// without waiting for enter, and returns a function that puts it back. The
// returned function is safe to call more than once. If stdin isn't a
// terminal (say, input is piped in) it does nothing, and the answer is
// read from whatever arrives.
func rawMode() func() {
	fd := int(os.Stdin.Fd())
	if !term.IsTerminal(fd) {
		return func() {}
	}
	old, err := term.MakeRaw(fd)
	if err != nil {
		return func() {}
	}
	done := false
	return func() {
		if !done {
			done = true
			_ = term.Restore(fd, old)
		}
	}
}
