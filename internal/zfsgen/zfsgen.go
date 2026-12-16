// Package zfsgen keeps generations on ZFS: each generation is a boot
// environment (a dataset under rpool/ROOT), paired with snapshots of the
// system's state and your home taken when it was made.
//
// Everything here is expressed as Actions, the same way the installer
// works: a list that can be printed for a dry run or carried out one by one,
// with a clean-up list that undoes a half-finished switch.
//
// Files:
//
//	zfsgen.go  Actions and running them
//	list.go    finding the generations that exist and which one is running
//	switch.go  making a new generation, going back, restoring state
package zfsgen

import (
	"fmt"
	"io"
	"os/exec"
	"strings"
)

// Pool is the ZFS pool every Escapement system uses (see the installer).
const Pool = "rpool"

// Dataset returns the boot environment dataset of generation n.
func Dataset(n int) string { return fmt.Sprintf("%s/ROOT/gen-%d", Pool, n) }

// User properties stored on each boot environment. ZFS keeps any property
// with a colon in its name as free-form data, which is how a generation
// carries its own number, date and summary without a separate database.
const (
	PropGeneration = "escapement:generation"
	PropCreated    = "escapement:created"
	PropSummary    = "escapement:summary"
	// PropRestoreVar, set on rpool/var, asks the next boot to restore
	// /var to the state paired with a generation (see RestoreState).
	PropRestoreVar = "escapement:restore-var"
)

// Action is one step of a ZFS operation: either a command (Args) or some
// Go code (Fn), with a title in plain words.
type Action struct {
	Title string
	Args  []string     // a command to run, directly (no shell)
	Fn    func() error // or Go code to run instead
	// Describe is what a dry run prints for an Fn action, since code can't
	// be printed the way a command can.
	Describe string
}

// Line renders the action for logs and dry runs.
func (a Action) Line() string {
	if a.Fn != nil {
		return a.Describe
	}
	return strings.Join(a.Args, " ")
}

// Runner carries out actions, printing each as it goes.
type Runner struct {
	DryRun bool
	Out    io.Writer // progress for the person: titles, and commands in dry runs
}

// Run carries out the actions in order and stops at the first failure.
// If one fails, the cleanup actions run (best effort, errors ignored) to
// undo whatever was half-made, and the original error is returned.
func (r Runner) Run(actions, cleanup []Action) error {
	for _, a := range actions {
		if err := r.do(a); err != nil {
			if !r.DryRun && len(cleanup) > 0 {
				fmt.Fprintln(r.Out, "  Undoing the parts already made…")
				for _, c := range cleanup {
					_ = r.do(c)
				}
			}
			return fmt.Errorf("%s: %w", a.Title, err)
		}
	}
	return nil
}

// do carries out one action. In a dry run it only prints.
func (r Runner) do(a Action) error {
	if r.DryRun {
		fmt.Fprintf(r.Out, "  %-46s %s\n", a.Title, a.Line())
		return nil
	}
	fmt.Fprintf(r.Out, "  %s\n", a.Title)
	if a.Fn != nil {
		return a.Fn()
	}
	out, err := exec.Command(a.Args[0], a.Args[1:]...).CombinedOutput()
	if err != nil {
		if msg := strings.TrimSpace(string(out)); msg != "" {
			return fmt.Errorf("%w: %s", err, msg)
		}
		return err
	}
	return nil
}
