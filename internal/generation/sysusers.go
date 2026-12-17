package generation

import (
	"fmt"
	"sort"
	"strconv"
	"strings"
)

// Packages declare the system accounts they need (dbus, polkitd, rtkit,
// …) in sysusers.d files, the format systemd-sysusers reads. Escapement
// reads the same files when it builds a generation, so a package's daemon
// has its account from the generation's first boot, without anything
// running at install time and without systemd.
//
// The lines understood:
//
//	u NAME ID "GECOS" HOME SHELL   an account (and a group of its name)
//	g NAME ID                      a group
//	m USER GROUP                   USER is also in GROUP
//
// ID is a number, "UID:GID", or "-" for one picked here. Picked numbers
// count down from 999 in the order of the names, so the same packages
// always give every account the same number. Anything else (ranges,
// numbers given as file paths) is skipped. Accounts already in the tree
// (root, the people in config.star) are never changed.

// sysuser is one account or group from the files.
type sysuser struct {
	kind  byte // 'u' or 'g'
	name  string
	uid   int // -1: pick one
	gid   int // -1: same as uid
	gecos string
	home  string
	shell string
}

// WithSysusers adds the accounts that sysusers.d files declare to the
// tree's passwd, group and shadow. files maps each file's name to its
// contents; later files don't override earlier ones of the same account.
func (t Tree) WithSysusers(files map[string]string) Tree {
	var entries []sysuser
	type membership struct{ user, group string }
	var members []membership

	names := make([]string, 0, len(files))
	for n := range files {
		names = append(names, n)
	}
	sort.Strings(names)
	for _, n := range names {
		for _, line := range strings.Split(files[n], "\n") {
			f := fields(line)
			if len(f) < 2 || strings.HasPrefix(f[0], "#") {
				continue
			}
			switch f[0] {
			case "u", "u!":
				e := sysuser{kind: 'u', name: f[1], uid: -1, gid: -1, home: "/", shell: "/usr/bin/nologin"}
				if len(f) > 2 {
					e.uid, e.gid = parseID(f[2])
				}
				if len(f) > 3 && f[3] != "-" {
					e.gecos = f[3]
				}
				if len(f) > 4 && f[4] != "-" {
					e.home = f[4]
				}
				if len(f) > 5 && f[5] != "-" {
					e.shell = f[5]
				}
				entries = append(entries, e)
			case "g":
				e := sysuser{kind: 'g', name: f[1], uid: -1, gid: -1}
				if len(f) > 2 {
					e.uid, _ = parseID(f[2])
				}
				entries = append(entries, e)
			case "m":
				if len(f) > 2 {
					members = append(members, membership{f[1], f[2]})
				}
			}
		}
	}

	passwd := parseTable(t["etc/passwd"].Contents)
	group := parseTable(t["etc/group"].Contents)
	shadow := t["etc/shadow"].Contents

	// Numbers already taken, so a picked one never clashes.
	usedUID, usedGID := map[int]bool{}, map[int]bool{}
	for _, r := range passwd.rows {
		n, _ := strconv.Atoi(r[2])
		usedUID[n] = true
	}
	for _, r := range group.rows {
		n, _ := strconv.Atoi(r[2])
		usedGID[n] = true
	}
	next := 999
	pick := func() int {
		for usedUID[next] || usedGID[next] {
			next--
		}
		usedUID[next], usedGID[next] = true, true
		return next
	}

	// Accounts with fixed numbers first, then the rest in name order.
	sort.SliceStable(entries, func(i, j int) bool {
		if (entries[i].uid >= 0) != (entries[j].uid >= 0) {
			return entries[i].uid >= 0
		}
		return entries[i].name < entries[j].name
	})
	for _, e := range entries {
		switch e.kind {
		case 'g':
			if group.has(e.name) {
				continue
			}
			gid := e.uid
			if gid < 0 || usedGID[gid] {
				gid = pick()
			}
			usedGID[gid] = true
			group.add([]string{e.name, "x", strconv.Itoa(gid), ""})
		case 'u':
			if passwd.has(e.name) {
				continue
			}
			uid := e.uid
			if uid < 0 || usedUID[uid] {
				uid = pick()
			}
			usedUID[uid] = true
			gid := e.gid
			if gid < 0 {
				gid = uid
			}
			if !group.has(e.name) {
				usedGID[gid] = true
				group.add([]string{e.name, "x", strconv.Itoa(gid), ""})
			} else {
				gid, _ = strconv.Atoi(group.get(e.name)[2])
			}
			passwd.add([]string{e.name, "x", strconv.Itoa(uid), strconv.Itoa(gid), e.gecos, e.home, e.shell})
			// Locked: nobody logs in as a system account.
			shadow += e.name + ":!:::::::\n"
		}
	}
	for _, m := range members {
		if r := group.get(m.group); r != nil {
			list := strings.Split(r[3], ",")
			if r[3] == "" {
				list = nil
			}
			found := false
			for _, x := range list {
				found = found || x == m.user
			}
			if !found {
				r[3] = strings.Join(append(list, m.user), ",")
			}
		}
	}

	out := Tree{}
	for p, f := range t {
		out[p] = f
	}
	set := func(p, contents string) {
		f := out[p]
		f.Contents = contents
		out[p] = f
	}
	set("etc/passwd", passwd.String())
	set("etc/group", group.String())
	set("etc/shadow", shadow)
	return out
}

// fields splits a sysusers.d line, keeping "quoted text" as one field.
func fields(line string) []string {
	var out []string
	var cur strings.Builder
	quoted, in := false, false
	for _, r := range strings.TrimSpace(line) {
		switch {
		case r == '"':
			quoted = !quoted
			in = true
		case (r == ' ' || r == '\t') && !quoted:
			if in {
				out = append(out, cur.String())
				cur.Reset()
				in = false
			}
		default:
			cur.WriteRune(r)
			in = true
		}
	}
	if in {
		out = append(out, cur.String())
	}
	return out
}

// parseID reads "81", "81:81" or "-": the user and group IDs, -1 if not
// given as numbers.
func parseID(s string) (uid, gid int) {
	u, g, _ := strings.Cut(s, ":")
	uid, gid = -1, -1
	if n, err := strconv.Atoi(u); err == nil {
		uid = n
	}
	if n, err := strconv.Atoi(g); err == nil {
		gid = n
	}
	return uid, gid
}

// table is a colon-separated file (passwd, group) as rows.
type table struct{ rows [][]string }

func parseTable(s string) *table {
	t := &table{}
	for _, l := range strings.Split(strings.TrimRight(s, "\n"), "\n") {
		if l != "" {
			t.rows = append(t.rows, strings.Split(l, ":"))
		}
	}
	return t
}

func (t *table) get(name string) []string {
	for _, r := range t.rows {
		if r[0] == name {
			return r
		}
	}
	return nil
}

func (t *table) has(name string) bool { return t.get(name) != nil }
func (t *table) add(r []string)       { t.rows = append(t.rows, r) }

func (t *table) String() string {
	var b strings.Builder
	for _, r := range t.rows {
		fmt.Fprintln(&b, strings.Join(r, ":"))
	}
	return b.String()
}
