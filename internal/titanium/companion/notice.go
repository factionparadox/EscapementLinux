package companion

// notice.go is how programs tell the companion about a moment worth a
// remark: Jewel, Escapement's editor, says when a save found a problem,
// when one was fixed, when wind was happy with a config.star, and when
// someone has been writing for a long time. The companion decides whether
// to say anything (not too often: it's company, not a nag) and what.
//
// Programs reach it over D-Bus on the session bus, where Titanium serves
// it: org.escapement.Companion, method Notice(event, detail).

import (
	"fmt"
	"strings"
	"time"
)

// The companion's address on the session bus.
const (
	BusName  = "org.escapement.Companion"
	BusPath  = "/org/escapement/Companion"
	BusIface = "org.escapement.Companion"
)

// noticeGap is the least time between remarks about moments, so a run of
// saves doesn't become a running commentary.
const noticeGap = 90 * time.Second

// remarks are what the companion might say about each moment; %s is the
// detail (a line number, a file name). One is picked by the clock, so
// they vary.
var remarks = map[string][]string{
	"jewel.problem": {
		"Line %s looks off to me.",
		"Something's not right on line %s.",
		"Hm. Line %s?",
	},
	"jewel.fixed": {
		"Fixed it! Nicely done.",
		"There. All tidy now.",
		"That's better.",
	},
	"jewel.wind-happy": {
		"wind likes it. Switch when you're ready.",
		"Looks good to wind. Ready when you are.",
	},
	"jewel.long": {
		"You've been writing a while. Stretch?",
		"Long session! Tea, maybe?",
	},
}

// Notice takes a moment a program reported, and says something about it
// if it's been a while since the last remark. It reports whether it did.
func (s *State) Notice(now time.Time, event, detail string) bool {
	options := remarks[event]
	if len(options) == 0 || now.Sub(s.SaidAt) < noticeGap {
		return false
	}
	text := options[int(now.Unix()/7)%len(options)]
	if strings.Contains(text, "%s") {
		if detail == "" || detail == "0" {
			return false // a remark about "line 0" helps nobody
		}
		text = fmt.Sprintf(text, detail)
	}
	s.say(now, text)
	return true
}
