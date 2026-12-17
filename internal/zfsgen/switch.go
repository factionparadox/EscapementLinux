package zfsgen

import (
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"time"

	"github.com/factionparadox/EscapementLinux/internal/generation"
)

// BuildDir is where a new boot environment is mounted while its files are
// written. /run is in RAM, so a crash mid-build leaves nothing behind there.
const BuildDir = "/run/escapement/build"

// Switch returns the actions that make generation n from tree and make it
// the one the boot menu starts, plus the clean-up that removes it again if
// any step fails. It changes nothing on its own; pass the result to Run.
//
// The steps:
//
//  1. create a fresh boot environment for generation n;
//  2. mount it somewhere private and write the generation's files into it;
//  3. label it with its number, date and summary;
//  4. snapshot /var and /home as @gen-n, pairing today's state with it;
//  5. point the pool's bootfs at it, so the next boot starts it.
//
// A fresh dataset, rather than a clone of the running one, means each
// generation holds exactly what its config describes and nothing left over
// from before, and old generations can be deleted in any order.
//
// from says where it grew from: its parent generation and the boot
// environment to fall back to if its first boot doesn't finish. A new
// generation always starts on trial (see PropTrial).
func Switch(n int, tree generation.Tree, summary string, created time.Time, from Origin) (actions, cleanup []Action) {
	ds := Dataset(n)
	mnt := filepath.Join(BuildDir, fmt.Sprintf("gen-%d", n))

	actions = []Action{
		{Title: fmt.Sprintf("Making generation %d", n),
			Args: []string{"zfs", "create", "-o", "mountpoint=/", "-o", "canmount=noauto", ds}},
		{Title: "Preparing a place to build it",
			Fn:       func() error { return os.MkdirAll(mnt, 0o755) },
			Describe: "mkdir -p " + mnt},
		// zfsutil lets mount(8) mount a ZFS dataset somewhere other than its
		// mountpoint property, which stays "/" for when it is booted.
		{Title: "Mounting it",
			Args: []string{"mount", "-t", "zfs", "-o", "zfsutil", ds, mnt}},
		{Title: fmt.Sprintf("Writing its files (%d)", len(tree)),
			Fn:       func() error { return tree.Write(mnt) },
			Describe: fmt.Sprintf("write %d files into %s", len(tree), mnt)},
		{Title: "Unmounting it",
			Args: []string{"umount", mnt}},
	}
	actions = append(actions, label(ds, n, summary, created)...)
	actions = append(actions, from.actions(ds)...)
	actions = append(actions,
		Action{Title: "Pairing system state with it",
			Args: []string{"zfs", "snapshot", fmt.Sprintf("%s/var@gen-%d", Pool, n)}},
		Action{Title: "Pairing your home with it",
			Args: []string{"zfs", "snapshot", fmt.Sprintf("%s/home@gen-%d", Pool, n)}},
		// This is the moment the switch takes effect. Everything before it
		// can fail without changing what the machine boots into.
		Action{Title: fmt.Sprintf("Starting generation %d from the next boot", n),
			Args: []string{"zpool", "set", "bootfs=" + ds, Pool}},
	)

	// If anything fails before bootfs moves, remove the half-made
	// generation so it can't be booted by accident. -f unmounts first if
	// needed; snapshots that weren't taken yet simply don't exist.
	cleanup = []Action{
		{Title: "Unmounting the half-made generation", Args: []string{"umount", mnt}},
		{Title: "Removing the half-made generation", Args: []string{"zfs", "destroy", "-f", ds}},
		{Title: "Removing its state snapshot", Args: []string{"zfs", "destroy", fmt.Sprintf("%s/var@gen-%d", Pool, n)}},
		{Title: "Removing its home snapshot", Args: []string{"zfs", "destroy", fmt.Sprintf("%s/home@gen-%d", Pool, n)}},
	}
	return actions, cleanup
}

// Origin is where a new generation grew from.
type Origin struct {
	// Parent is the generation that was running when it was made; 0 if
	// none was (wind run from the installer's live system).
	Parent int
	// Fallback is the boot environment to start if the new generation's
	// first boot doesn't finish: the running one, which has proved it
	// works by running. "" means there is nothing to fall back to.
	Fallback string
}

// actions records the origin on the new boot environment and puts it on
// trial.
func (o Origin) actions(ds string) []Action {
	var a []Action
	if o.Parent > 0 {
		a = append(a, Action{Title: fmt.Sprintf("Noting it grew from generation %d", o.Parent),
			Args: []string{"zfs", "set", fmt.Sprintf("%s=%d", PropParent, o.Parent), ds}})
	}
	if o.Fallback != "" {
		a = append(a,
			Action{Title: "Noting what to start if it doesn't",
				Args: []string{"zfs", "set", PropFallback + "=" + o.Fallback, ds}},
			Action{Title: "Putting it on trial for its first boot",
				Args: []string{"zfs", "set", PropTrial + "=" + TrialPending, ds}})
	}
	return a
}

// Install returns the actions that turn the boot environment the installer
// has already mounted at root into generation 1. The installer made the
// dataset and will take the @gen-1 snapshots itself; this writes the files
// and labels the dataset.
func Install(root string, tree generation.Tree, created time.Time) []Action {
	actions := []Action{
		{Title: fmt.Sprintf("Writing generation 1 (%d files)", len(tree)),
			Fn:       func() error { return tree.Write(root) },
			Describe: fmt.Sprintf("write %d files into %s", len(tree), root)},
	}
	return append(actions, label(Dataset(1), 1, "first generation", created)...)
}

// label stores a generation's number, date and summary on its dataset.
func label(ds string, n int, summary string, created time.Time) []Action {
	return []Action{
		{Title: "Labelling it",
			Args: []string{"zfs", "set", fmt.Sprintf("%s=%d", PropGeneration, n), ds}},
		{Title: "Dating it",
			Args: []string{"zfs", "set", PropCreated + "=" + created.UTC().Format(time.RFC3339), ds}},
		{Title: "Describing it",
			Args: []string{"zfs", "set", PropSummary + "=" + summary, ds}},
	}
}

// Back returns the actions that make generation g the one the next boot
// starts. With withState, the next boot also restores /var to the state
// paired with g (see RestoreState); without it, /var is left as it is now.
// Your home is never touched by going back.
//
// Going back to a generation that failed its trial gives it a fresh one,
// falling back to running, so choosing it again is never a trap.
func Back(g Gen, withState bool, running string) []Action {
	var actions []Action
	if g.Trial == TrialFailed && running != "" && running != g.Dataset {
		actions = append(actions,
			Action{Title: "Noting what to start if it doesn't start properly again",
				Args: []string{"zfs", "set", PropFallback + "=" + running, g.Dataset}},
			Action{Title: "Giving it another trial",
				Args: []string{"zfs", "set", PropTrial + "=" + TrialPending, g.Dataset}})
	}
	actions = append(actions, Action{Title: fmt.Sprintf("Starting generation %d from the next boot", g.N),
		Args: []string{"zpool", "set", "bootfs=" + g.Dataset, Pool}})
	if withState {
		// /var can't be swapped while the running system is using it, so
		// this only leaves a note on rpool/var. Early in the next boot,
		// before /var is mounted, the init calls `wind boot restore-state`,
		// which reads the note and does the swap.
		actions = append(actions, Action{
			Title: fmt.Sprintf("Asking the next boot to restore state from generation %d", g.N),
			Args:  []string{"zfs", "set", fmt.Sprintf("%s=gen-%d", PropRestoreVar, g.N), Pool + "/var"},
		})
	}
	return actions
}

// RestoreState returns the actions that replace /var with its state as it
// was when generation n was made. It must run while /var is not mounted,
// which is why the init does it early in boot rather than wind doing it
// live. Nothing is thrown away:
//
//  1. today's /var is snapshotted, then renamed to rpool/retired/var-<time>,
//     keeping every snapshot it had (including those of later generations);
//  2. a clone of var@gen-n becomes the new rpool/var.
//
// So going back is itself reversible: the retired dataset still holds
// everything, and can be cloned back the same way.
func RestoreState(n int, now time.Time) []Action {
	stamp := now.UTC().Format("20060102-150405")
	src := fmt.Sprintf("%s/var@gen-%d", Pool, n)
	retired := fmt.Sprintf("%s/retired/var-%s", Pool, stamp)
	return []Action{
		// Clear the request first, so a failure part-way can't make every
		// following boot try again.
		{Title: "Clearing the restore request",
			Args: []string{"zfs", "inherit", PropRestoreVar, Pool + "/var"}},
		{Title: "Keeping today's state",
			Args: []string{"zfs", "snapshot", fmt.Sprintf("%s/var@before-restore-%s", Pool, stamp)}},
		{Title: fmt.Sprintf("Bringing back the state from generation %d", n),
			Args: []string{"zfs", "clone", "-o", "mountpoint=none", src, Pool + "/var-restore"}},
		// -p creates rpool/retired if this is the first restore. It holds
		// nothing itself, so it is never mounted.
		{Title: "Making room for the old state",
			Args: []string{"zfs", "create", "-p", "-o", "mountpoint=none", "-o", "canmount=off", Pool + "/retired"}},
		{Title: "Retiring today's state (kept, not deleted)",
			Args: []string{"zfs", "rename", Pool + "/var", retired}},
		{Title: "Putting the restored state in place",
			Args: []string{"zfs", "rename", Pool + "/var-restore", Pool + "/var"}},
		{Title: "Mounting it at /var from now on",
			Args: []string{"zfs", "set", "mountpoint=/var", Pool + "/var"}},
		// The retired dataset must not also try to mount at /var.
		{Title: "Keeping the retired state out of the way",
			Args: []string{"zfs", "set", "canmount=off", retired}},
	}
}

// Forget returns the actions that delete generation g for good: its boot
// environment and the state and home snapshots paired with it. It refuses
// (by the caller's check) the running generation and the one set to boot
// next. Snapshots that were already removed by hand are skipped quietly.
func Forget(g Gen) []Action {
	return []Action{
		{Title: fmt.Sprintf("Deleting generation %d", g.N),
			Args: []string{"zfs", "destroy", g.Dataset}},
		{Title: "Deleting its state snapshot",
			Fn:       func() error { return destroyIfPresent(fmt.Sprintf("%s/var@gen-%d", Pool, g.N)) },
			Describe: fmt.Sprintf("zfs destroy %s/var@gen-%d", Pool, g.N)},
		{Title: "Deleting its home snapshot",
			Fn:       func() error { return destroyIfPresent(fmt.Sprintf("%s/home@gen-%d", Pool, g.N)) },
			Describe: fmt.Sprintf("zfs destroy %s/home@gen-%d", Pool, g.N)},
	}
}

// destroyIfPresent destroys a snapshot if it exists, and is fine if not.
func destroyIfPresent(snap string) error {
	if err := exec.Command("zfs", "list", "-H", "-t", "snapshot", snap).Run(); err != nil {
		return nil // already gone
	}
	out, err := exec.Command("zfs", "destroy", snap).CombinedOutput()
	if err != nil {
		return fmt.Errorf("%w: %s", err, strings.TrimSpace(string(out)))
	}
	return nil
}
