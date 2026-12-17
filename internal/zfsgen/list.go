package zfsgen

import (
	"bufio"
	"fmt"
	"os"
	"os/exec"
	"sort"
	"strconv"
	"strings"
)

// Gen is one generation as ZFS knows it.
type Gen struct {
	N       int
	Dataset string
	Created string // as stored, RFC 3339
	Summary string
	Default bool   // the boot menu starts this one unless told otherwise
	Running bool   // the system is running from this one right now
	Parent  int    // the generation it grew from (PropParent); 0 if unknown
	Trial   string // where it stands on its first boots (PropTrial); "" if never on trial
}

// List returns every generation, oldest first, marking the default and
// the running one.
func List() ([]Gen, error) {
	// -H: no header, tab-separated. -p: exact values. -d 1: only the boot
	// environments directly under ROOT, not anything inside them.
	out, err := exec.Command("zfs", "list", "-H", "-p", "-d", "1", "-t", "filesystem",
		"-o", "name,"+PropGeneration+","+PropCreated+","+PropSummary+","+PropParent+","+PropTrial,
		Pool+"/ROOT").Output()
	if err != nil {
		return nil, fmt.Errorf("listing generations: %w", err)
	}
	gens := parseList(string(out))

	bootfs, _ := exec.Command("zpool", "get", "-H", "-o", "value", "bootfs", Pool).Output()
	running := RunningDataset()
	for i := range gens {
		gens[i].Default = gens[i].Dataset == strings.TrimSpace(string(bootfs))
		gens[i].Running = gens[i].Dataset == running
	}
	return gens, nil
}

// parseList reads `zfs list -H` output. Datasets without a generation
// number (ROOT itself, or anything not made by wind) are skipped. ZFS prints
// "-" for a property that isn't set, which becomes "".
func parseList(out string) []Gen {
	var gens []Gen
	for _, line := range strings.Split(strings.TrimSpace(out), "\n") {
		f := strings.Split(line, "\t")
		if len(f) < 4 {
			continue
		}
		n, err := strconv.Atoi(f[1])
		if err != nil {
			continue
		}
		g := Gen{N: n, Dataset: f[0], Created: dash(f[2]), Summary: dash(f[3])}
		// Parent and trial came later; older listings (and tests) may not
		// have the columns.
		if len(f) > 4 {
			g.Parent, _ = strconv.Atoi(dash(f[4]))
		}
		if len(f) > 5 {
			g.Trial = dash(f[5])
		}
		gens = append(gens, g)
	}
	sort.Slice(gens, func(i, j int) bool { return gens[i].N < gens[j].N })
	return gens
}

func dash(s string) string {
	if s == "-" {
		return ""
	}
	return s
}

// RunningDataset returns the dataset mounted at /, or "" if / isn't ZFS
// (for example in the installer's live system). It reads the kernel's own
// mount table, so it is right even if /etc/mtab isn't.
func RunningDataset() string {
	f, err := os.Open("/proc/self/mountinfo")
	if err != nil {
		return ""
	}
	defer f.Close()
	return rootFromMountinfo(bufio.NewScanner(f))
}

// rootFromMountinfo finds the ZFS dataset mounted at /. A mountinfo line
// looks like:
//
//	36 1 0:21 / / rw,relatime shared:1 - zfs rpool/ROOT/gen-3 rw,xattr
//
// Field 5 is the mount point; after the lone "-" come the filesystem type
// and the source (for ZFS, the dataset name). The last match wins, because
// a later mount on / hides an earlier one.
func rootFromMountinfo(sc *bufio.Scanner) string {
	found := ""
	for sc.Scan() {
		f := strings.Fields(sc.Text())
		if len(f) < 5 || f[4] != "/" {
			continue
		}
		for i, v := range f {
			if v == "-" && i+2 < len(f) {
				if f[i+1] == "zfs" {
					found = f[i+2]
				} else {
					found = ""
				}
				break
			}
		}
	}
	return found
}

// Next returns the number the next generation should have: one more than
// the highest that exists, so numbers are never reused even after an old
// generation is deleted.
func Next(gens []Gen) int {
	n := 0
	for _, g := range gens {
		if g.N > n {
			n = g.N
		}
	}
	return n + 1
}

// Find returns generation n, or an error naming the ones that do exist.
func Find(gens []Gen, n int) (Gen, error) {
	var have []string
	for _, g := range gens {
		if g.N == n {
			return g, nil
		}
		have = append(have, strconv.Itoa(g.N))
	}
	return Gen{}, fmt.Errorf("there is no generation %d (there are: %s)", n, strings.Join(have, ", "))
}

// PendingRestore returns the generation a `wind back --with-state` asked the
// next boot to restore /var from (as "gen-N"), or "" if nothing is pending.
func PendingRestore() (string, error) {
	out, err := exec.Command("zfs", "get", "-H", "-o", "value", PropRestoreVar, Pool+"/var").Output()
	if err != nil {
		return "", fmt.Errorf("reading %s: %w", PropRestoreVar, err)
	}
	return dash(strings.TrimSpace(string(out))), nil
}

// TrialOf returns where boot environment ds stands on its trial
// (PropTrial), or "" if it was never on one.
func TrialOf(ds string) (string, error) {
	out, err := exec.Command("zfs", "get", "-H", "-o", "value", PropTrial, ds).Output()
	if err != nil {
		return "", fmt.Errorf("reading %s's trial: %w", ds, err)
	}
	return dash(strings.TrimSpace(string(out))), nil
}

// PassTrial marks boot environment ds as having started properly, if it
// was on trial. lark-init calls it once the system is fully up, so the
// Chronograph won't fall back from it next time. It reports whether there
// was a trial to pass.
func PassTrial(ds string) (bool, error) {
	t, err := TrialOf(ds)
	if err != nil {
		return false, err
	}
	if t != TrialPending && t != TrialBooting {
		return false, nil
	}
	if err := exec.Command("zfs", "set", PropTrial+"="+TrialOK, ds).Run(); err != nil {
		return false, fmt.Errorf("marking %s as started properly: %w", ds, err)
	}
	return true, nil
}
