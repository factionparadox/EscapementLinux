package zfsgen

import (
	"bufio"
	"bytes"
	"strings"
	"testing"
	"time"

	"github.com/factionparadox/EscapementLinux/internal/generation"
)

func TestParseList(t *testing.T) {
	out := "rpool/ROOT\t-\t-\t-\n" +
		"rpool/ROOT/gen-2\t2\t2026-12-15T22:58:00Z\t+vesktop, 1 file changed\n" +
		"rpool/ROOT/gen-1\t1\t2026-12-01T10:00:00Z\tfirst generation\n" +
		"rpool/ROOT/other\t-\t-\t-\n"
	gens := parseList(out)
	if len(gens) != 2 || gens[0].N != 1 || gens[1].Summary != "+vesktop, 1 file changed" {
		t.Fatalf("%+v", gens)
	}
	if Next(gens) != 3 {
		t.Errorf("next = %d", Next(gens))
	}
	if _, err := Find(gens, 7); err == nil || !strings.Contains(err.Error(), "there are: 1, 2") {
		t.Errorf("find error = %v", err)
	}
}

func TestRunningRoot(t *testing.T) {
	mi := `22 1 0:20 / / rw,relatime shared:1 - zfs rpool/ROOT/gen-3 rw,xattr,posixacl
23 22 0:21 / /var rw shared:2 - zfs rpool/var rw
24 22 0:5 / /dev rw - devtmpfs dev rw
`
	if got := rootFromMountinfo(bufio.NewScanner(strings.NewReader(mi))); got != "rpool/ROOT/gen-3" {
		t.Errorf("got %q", got)
	}
	live := "1 0 0:1 / / rw - overlay overlay rw\n"
	if got := rootFromMountinfo(bufio.NewScanner(strings.NewReader(live))); got != "" {
		t.Errorf("live system root = %q, want none", got)
	}
}

// bootfs must be the very last thing a switch does, so a failure anywhere
// earlier leaves the machine booting the generation it already had.
func TestSwitchMovesBootfsLast(t *testing.T) {
	actions, cleanup := Switch(4, generation.Tree{"etc/hostname": {Contents: "x\n", Mode: 0o644}}, "1 file changed", time.Now())
	last := actions[len(actions)-1].Line()
	if last != "zpool set bootfs=rpool/ROOT/gen-4 rpool" {
		t.Fatalf("last action = %q", last)
	}
	for _, a := range actions[:len(actions)-1] {
		if strings.Contains(a.Line(), "bootfs") {
			t.Errorf("bootfs moved early: %s", a.Line())
		}
	}
	var all []string
	for _, a := range actions {
		all = append(all, a.Line())
	}
	joined := strings.Join(all, "\n")
	for _, want := range []string{"zfs create -o mountpoint=/ -o canmount=noauto rpool/ROOT/gen-4", "rpool/var@gen-4", "rpool/home@gen-4", "escapement:generation=4"} {
		if !strings.Contains(joined, want) {
			t.Errorf("missing %q", want)
		}
	}
	if !strings.Contains(cleanup[1].Line(), "zfs destroy -f rpool/ROOT/gen-4") {
		t.Errorf("cleanup = %v", cleanup[1].Line())
	}
}

func TestBackOnlyTouchesStateWhenAsked(t *testing.T) {
	g := Gen{N: 2, Dataset: "rpool/ROOT/gen-2"}
	if len(Back(g, false)) != 1 {
		t.Error("plain back should only move bootfs")
	}
	with := Back(g, true)
	if !strings.Contains(with[1].Line(), "escapement:restore-var=gen-2 rpool/var") {
		t.Errorf("with-state = %v", with[1].Line())
	}
	for _, a := range append(Back(g, true), RestoreState(2, time.Now())...) {
		if strings.Contains(a.Line(), "rpool/home") && !strings.Contains(a.Line(), "snapshot") {
			t.Errorf("going back touched home: %s", a.Line())
		}
	}
}

// Restoring state keeps today's state rather than destroying it.
func TestRestoreStateKeepsToday(t *testing.T) {
	now := time.Date(2026, 12, 16, 19, 30, 0, 0, time.UTC)
	var lines []string
	for _, a := range RestoreState(2, now) {
		lines = append(lines, a.Line())
	}
	joined := strings.Join(lines, "\n")
	if strings.Contains(joined, "destroy") || strings.Contains(joined, "rollback") {
		t.Fatalf("restore must not destroy anything:\n%s", joined)
	}
	for _, want := range []string{
		"zfs inherit escapement:restore-var rpool/var",
		"zfs snapshot rpool/var@before-restore-20261216-193000",
		"zfs clone -o mountpoint=none rpool/var@gen-2 rpool/var-restore",
		"zfs rename rpool/var rpool/retired/var-20261216-193000",
		"zfs rename rpool/var-restore rpool/var",
	} {
		if !strings.Contains(joined, want) {
			t.Errorf("missing %q", want)
		}
	}
	// The request must be cleared before anything else happens.
	if !strings.HasPrefix(lines[0], "zfs inherit") {
		t.Errorf("first step = %s", lines[0])
	}
}

func TestDryRunPrintsAndChangesNothing(t *testing.T) {
	var out bytes.Buffer
	ran := false
	r := Runner{DryRun: true, Out: &out}
	err := r.Run([]Action{{Title: "Thing", Fn: func() error { ran = true; return nil }, Describe: "do the thing"}}, nil)
	if err != nil || ran || !strings.Contains(out.String(), "do the thing") {
		t.Fatalf("err=%v ran=%v out=%q", err, ran, out.String())
	}
}
