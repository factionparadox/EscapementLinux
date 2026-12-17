package generation

import (
	"fmt"
	"sort"
	"strings"
	"time"

	"github.com/factionparadox/EscapementLinux/internal/config"
)

// accounts.go writes /etc/passwd, /etc/group and /etc/shadow from the
// users in config.star. These files are rebuilt whole for every
// generation, so there is no drift: an account exists if and only if the
// config says so (plus the few system accounts below).

// systemGroups are groups every system has, with fixed numbers so that
// file ownership means the same thing in every generation. People are
// added to them through user(groups = […]).
var systemGroups = []struct {
	Name string
	GID  int
}{
	{"root", 0},
	{"wheel", 10}, // may use doas to act as root
	{"audio", 11},
	{"video", 12},
	{"input", 13},
	{"seat", 14}, // may use the screen, keyboard and mouse (seatd), so run Titanium
	{"users", 100},
	{"nogroup", 65534},
}

// extraGroupBase is where groups that config.star mentions but that aren't
// in systemGroups start being numbered. They are numbered in alphabetical
// order so the same set of names always gets the same numbers.
const extraGroupBase = 2000

// renderAccounts returns passwd, group and shadow for the config's users.
// created sets shadow's "last password change" day.
func renderAccounts(users []config.User, created time.Time) (passwd, group, shadow string) {
	var pw, gr, sh strings.Builder

	// root has no password: it is locked ("!"), and people in wheel use
	// doas instead. nobody owns nothing and can't log in. root's shell is
	// bash, as everyone's is by default (see config's user()).
	pw.WriteString("root:x:0:0:root:/root:/bin/bash\n")
	pw.WriteString("nobody:x:65534:65534:Nobody:/:/sbin/nologin\n")
	day := created.Unix() / 86400 // shadow counts days since 1 Jan 1970
	fmt.Fprintf(&sh, "root:!:%d::::::\n", day)
	fmt.Fprintf(&sh, "nobody:!:%d::::::\n", day)

	// Everyone gets a home in /home and a private group with the same
	// number as their user ID (the usual Linux convention).
	for _, u := range users {
		// GECOS (the full-name field) can't contain ':' or a newline, as
		// those are passwd's separators.
		gecos := strings.NewReplacer(":", " ", "\n", " ").Replace(u.FullName)
		fmt.Fprintf(&pw, "%s:x:%d:%d:%s:/home/%s:%s\n", u.Name, u.UID, u.UID, gecos, u.Name, u.Shell)
		// Fields after the hash: last change, min age 0, max age 99999
		// (never expires), warn 7 days.
		fmt.Fprintf(&sh, "%s:%s:%d:0:99999:7:::\n", u.Name, u.PasswordHash, day)
	}

	// Work out who is in which group.
	members := map[string][]string{}
	for _, u := range users {
		for _, g := range u.Groups {
			members[g] = append(members[g], u.Name)
		}
	}

	known := map[string]bool{}
	for _, g := range systemGroups {
		known[g.Name] = true
		fmt.Fprintf(&gr, "%s:x:%d:%s\n", g.Name, g.GID, strings.Join(members[g.Name], ","))
	}
	// Private groups, one per person.
	for _, u := range users {
		known[u.Name] = true
		fmt.Fprintf(&gr, "%s:x:%d:\n", u.Name, u.UID)
	}
	// Any other group a user() asked for.
	var extra []string
	for g := range members {
		if !known[g] {
			extra = append(extra, g)
		}
	}
	sort.Strings(extra)
	for i, g := range extra {
		fmt.Fprintf(&gr, "%s:x:%d:%s\n", g, extraGroupBase+i, strings.Join(members[g], ","))
	}

	return pw.String(), gr.String(), sh.String()
}
