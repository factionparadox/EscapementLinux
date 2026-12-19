package jewel

// notice.go tells the companion about Jewel's moments: a problem found on
// saving, a problem fixed, wind happy with a config.star, a long stretch
// of writing. The companion, which lives in Titanium, decides whether to
// say anything, and what (internal/titanium/companion); Jewel only reports.
//
// It's a D-Bus call to Titanium on the session bus, fire and forget: no
// Titanium (on the console, over ssh) simply means no companion.

import (
	"strings"

	"github.com/godbus/dbus/v5"

	"github.com/factionparadox/EscapementLinux/internal/titanium/companion"
)

// notice passes an event on, if there's a companion to tell.
func (e *Editor) notice(event, detail string) {
	if e.Notice != nil {
		e.Notice("jewel."+event, detail)
	}
}

// DBusNotice is a Notice that calls Titanium's companion over D-Bus. It
// connects once, when first needed.
func DBusNotice() func(event, detail string) {
	var conn *dbus.Conn
	failed := false
	return func(event, detail string) {
		if failed {
			return
		}
		if conn == nil {
			c, err := dbus.ConnectSessionBus()
			if err != nil {
				failed = true
				return
			}
			conn = c
		}
		conn.Object(companion.BusName, companion.BusPath).Go(companion.BusIface+".Notice", dbus.FlagNoReplyExpected, nil, event, detail)
	}
}

// lineOfQuoted finds the line a message is about when it doesn't say: its
// messages quote what they're about (a package's name, a model's), so the
// first line with one of those in quotes, outside a comment, is the line.
// It returns 0 when none is found, else a line number from 1.
func lineOfQuoted(lines []string, msg string) int {
	for _, part := range strings.Split(msg, `"`)[1:] {
		if part == "" || strings.ContainsAny(part, " :") {
			continue
		}
		for i, l := range lines {
			code, _, _ := strings.Cut(l, "#")
			if strings.Contains(code, `"`+part+`"`) {
				return i + 1
			}
		}
	}
	return 0
}
