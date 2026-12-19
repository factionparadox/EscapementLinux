package companion

import (
	"fmt"
	"hash/fnv"
	"sort"
	"strings"
	"time"
)

// The companion's life, from the Creatures board: "It grows from how the
// machine is lived in. No form is a punishment, and it never dies."
//
// Each minute the desktop is in use, Titanium tells the companion what
// was happening (Tick). The minutes add up by line (writing, gaming, late
// nights, tinkering, calm, music, time), and the line with the most
// decides what it grows into:
//
//	hatch        one of the four children (by the hour it hatched)
//	day 3        a teen leaning towards its line so far
//	day 10       the first form of its line
//	then         further along that line every 120 hours spent in it; a
//	             different line clearly ahead for a fortnight moves it there
//
// and the rare forms come from milestones: generation 100 (Centen), going
// back in time on a hundredth day (Chronon), a thousand hours together
// (Antikythera), and Halley, which visits for a day now and then, then
// leaves.

// Activity is what Titanium saw in one minute.
type Activity struct {
	App        string // the focused window's app ID ("crystal", "steam")
	Title      string // its title
	Generation int    // the running generation
	Idle       bool   // nobody touched anything this minute
}

// Line IDs, as in Lines.
const (
	LineWriting   = "writing"
	LineGaming    = "gaming"
	LineNight     = "night"
	LineTinkering = "tinkering"
	LineCalm      = "calm"
	LineMusic     = "music"
	LineTime      = "time"
)

// What each kind of program counts towards, by words in its app ID or (for
// terminals) its title. A minute counts for one line at most; night counts
// on top, by the clock.
var lineWords = []struct {
	line  string
	words []string
}{
	{LineGaming, []string{"steam", "lutris", "heroic", "minecraft", "retroarch", "dolphin-emu", "pcsx2", "gamescope"}},
	{LineMusic, []string{"spotify", "rhythmbox", "strawberry", "amberol", "lollypop", "elisa", "quodlibet", "deadbeef", "cmus", "ncmpcpp", "musikcube", "tauon", "audacious", "fooyin"}},
	{LineTinkering, []string{"config.star", "wind ", "wind:", "nvim /etc", "vim /etc", "make", "cargo", "go build", "gcc", "debug"}},
	{LineWriting, []string{"libreoffice", "writer", "abiword", "obsidian", "ghostwriter", "marktext", "apostrophe", "typora", "gedit", "gnome-text-editor", "kate", "zed", "code", "codium", "emacs", "neovide", "vim", "nvim", "nano", "jewel", "helix", " hx", ".md", ".txt", ".tex"}},
}

// classify is the line a minute counts towards ("" for none).
func classify(a Activity) string {
	if a.Idle {
		return LineCalm // the machine on, and left in peace
	}
	text := strings.ToLower(a.App + " " + a.Title)
	for _, lw := range lineWords {
		for _, w := range lw.words {
			if strings.Contains(text, w) {
				return lw.line
			}
		}
	}
	return ""
}

// Life is the part of the state the life rules keep.
type Life struct {
	Minutes      map[string]float64 `json:"minutes"`        // time in each line, all told
	Recent       map[string]float64 `json:"recent"`         // the same, fading (a fortnight's half-life), for changing line
	LastGen      int                `json:"last_gen"`       // the generation last seen
	FormSince    time.Time          `json:"form_since"`     // when it took its current form
	LineSince    float64            `json:"line_since"`     // its line's minutes when it took this form
	Visiting     string             `json:"visiting"`       // the form it returns to after Halley's visit
	Said         string             `json:"said"`           // what it's saying now
	SaidAt       time.Time          `json:"said_at"`        // and since when
	Rollbacks    int                `json:"rollbacks"`      // trips back in time
	CentenDone   bool               `json:"centen_done"`    // rare forms happen once
	AntikyDone   bool               `json:"antiky_done"`    //
	ChrononDone  bool               `json:"chronon_done"`   //
	LastActiveAt time.Time          `json:"last_active_at"` // for "good morning"
}

// Hatched reports whether there's a companion yet.
func (s State) Hatched() bool { return s.Form != "" }

// Hatch brings the companion out of its egg: one of the four children,
// chosen by the hour, so it's the same one whenever that hour is.
func (s *State) Hatch(now time.Time, gen int) {
	children := []string{"tick", "blip", "pip", "wisp"}
	s.Form = children[now.Hour()%4]
	s.Born = now
	s.FormSince = now
	s.LastGen = gen
	s.Minutes, s.Recent = map[string]float64{}, map[string]float64{}
	s.write(now, gen, "Hatched as "+s.Name())
	s.say(now, "Hello! I hatched.")
}

// Tick takes one minute of activity. It reports whether anything worth
// redrawing changed (its form or what it says).
func (s *State) Tick(now time.Time, a Activity) bool {
	if !s.Hatched() {
		s.Hatch(now, a.Generation)
		return true
	}
	if s.Minutes == nil {
		s.Minutes, s.Recent = map[string]float64{}, map[string]float64{}
	}
	before, beforeSaid := s.Form, s.Said

	// Fade the recent minutes: a half-life of 14 days, per minute.
	const fade = 0.99996562 // 0.5^(1/(14*24*60))
	for k := range s.Recent {
		s.Recent[k] *= fade
	}
	add := func(line string, m float64) {
		s.Minutes[line] += m
		s.Recent[line] += m
	}
	if line := classify(a); line != "" {
		w := 1.0
		if line == LineCalm {
			w = 0.25 // quiet time counts, slowly
		}
		add(line, w)
	}
	if h := now.Hour(); !a.Idle && (h >= 23 || h < 4) {
		add(LineNight, 1)
	}

	// Generations: a new one is tinkering; an older one is a trip back.
	if a.Generation != 0 && s.LastGen != 0 && a.Generation != s.LastGen {
		if a.Generation > s.LastGen {
			add(LineTinkering, 30)
			s.say(now, fmt.Sprintf("Generation %d! What changed?", a.Generation))
		} else {
			add(LineTime, 120)
			s.Rollbacks++
			if s.Rollbacks == 1 {
				s.write(now, a.Generation, "First trip back in time")
			}
			s.say(now, "We went back in time. I remember the future.")
			if !s.ChrononDone && s.ageDays(now)%100 == 0 && s.ageDays(now) > 0 {
				s.ChrononDone = true
				s.become(now, a.Generation, "chronon")
			}
		}
	}
	if a.Generation != 0 {
		s.LastGen = a.Generation
	}

	// Greet the first activity of a new day.
	if !a.Idle {
		if !s.LastActiveAt.IsZero() && s.LastActiveAt.YearDay() != now.YearDay() {
			s.say(now, greeting(now))
		}
		s.LastActiveAt = now
	}

	s.grow(now, a.Generation)
	s.chatter(now, a)
	return s.Form != before || s.Said != beforeSaid
}

// ageDays is how many whole days old it is.
func (s State) ageDays(now time.Time) int { return int(now.Sub(s.Born).Hours() / 24) }

// Stage is where it is in its life: "child", "teen", "adult" or "rare".
func (s State) Stage() string {
	f, ok := Forms[s.Form]
	switch {
	case !ok:
		return ""
	case f.Line == "egg":
		return "child"
	case f.Line == "teen":
		return "teen"
	case f.Line == "rare":
		return "rare"
	}
	return "adult"
}

// grow moves it to the form its life calls for, if that's a new one.
func (s *State) grow(now time.Time, gen int) {
	days := s.ageDays(now)
	total := 0.0
	for _, m := range s.Minutes {
		total += m
	}

	// Halley's visit ends after a day.
	if s.Form == "halley" && now.Sub(s.FormSince) >= 24*time.Hour {
		back := s.Visiting
		s.Visiting = ""
		s.become(now, gen, back)
		s.say(now, "Halley flew on. See you in a while.")
		return
	}
	if s.Form == "halley" {
		return
	}

	// Milestones, once each.
	switch {
	case !s.CentenDone && gen >= 100:
		s.CentenDone = true
		s.become(now, gen, "centen")
		return
	case !s.AntikyDone && total >= 1000*60:
		s.AntikyDone = true
		s.become(now, gen, "antikythera")
		return
	}
	// Halley visits about once in 200 days of use, for a day, from
	// adulthood on; which days is fixed by its birth, not by chance, so
	// a rollback can't make it visit twice.
	if days > 10 && now.Sub(s.FormSince) > 48*time.Hour && visitDay(s.Born, days) {
		s.Visiting = s.Form
		s.become(now, gen, "halley")
		s.say(now, "A comet came by!")
		return
	}

	switch stage := s.Stage(); {
	case stage == "child" && days >= 3:
		teens := map[string]string{LineWriting: "scrib", LineTinkering: "bitlet", LineNight: "moff"}
		form, ok := teens[s.lead(s.Minutes)]
		if !ok {
			form = "sprout"
		}
		s.become(now, gen, form)
	case stage == "teen" && days >= 10:
		s.enterLine(now, gen, s.lead(s.Minutes))
	case stage == "adult" || stage == "rare":
		line := Forms[s.Form].Line
		// A different line clearly ahead lately (half as much again)
		// moves it there.
		if lead := s.lead(s.Recent); lead != line && s.Recent[lead] > 1.5*s.Recent[line] && s.Recent[lead] > 600 {
			s.enterLine(now, gen, lead)
			return
		}
		if stage == "rare" {
			return // rare forms stay until habits move it on
		}
		// Further along its line every 120 hours spent in it.
		forms := lineForms(line)
		i := indexOf(forms, s.Form)
		if i >= 0 && i+1 < len(forms) && s.Minutes[line]-s.LineSince >= 120*60 {
			s.become(now, gen, forms[i+1])
		}
	}
}

// enterLine takes the first form of a line ("" or an unknown line: calm).
func (s *State) enterLine(now time.Time, gen int, line string) {
	forms := lineForms(line)
	if len(forms) == 0 {
		forms = lineForms(LineCalm)
	}
	s.become(now, gen, forms[0])
}

// become takes a new form and writes it in the diary.
func (s *State) become(now time.Time, gen int, form string) {
	if form == "" || form == s.Form {
		return
	}
	s.Form = form
	s.FormSince = now
	s.LineSince = s.Minutes[Forms[form].Line]
	s.write(now, gen, "Became "+s.Name())
	s.say(now, "I'm "+s.Name()+" now. "+Forms[form].Note+".")
}

// lead is the line with the most minutes (ties alphabetical; "" if none
// has any).
func (s State) lead(m map[string]float64) string {
	keys := make([]string, 0, len(m))
	for k := range m {
		keys = append(keys, k)
	}
	sort.Strings(keys)
	best, most := "", 0.0
	for _, k := range keys {
		if m[k] > most {
			best, most = k, m[k]
		}
	}
	return best
}

// write adds a diary entry.
func (s *State) write(now time.Time, gen int, text string) {
	s.Diary = append(s.Diary, Entry{When: now, Generation: gen, Text: text})
}

// say sets what it's saying.
func (s *State) say(now time.Time, text string) {
	s.Said, s.SaidAt = text, now
}

// chatter says something about the last while, now and then: at most every
// twenty minutes, so it's company, not a nag.
func (s *State) chatter(now time.Time, a Activity) {
	if now.Sub(s.SaidAt) < 20*time.Minute {
		return
	}
	switch line := classify(a); {
	case now.Hour() >= 23 || now.Hour() < 4:
		s.say(now, "It's late. I'm yawning.")
	case line == LineWriting && s.Recent[LineWriting] > 60:
		s.say(now, "All this writing. Tea?")
	case line == LineGaming:
		s.say(now, "Who's winning?")
	case line == LineMusic:
		s.say(now, "I like this one.")
	case a.Idle:
		s.say(now, "Zz…")
	}
}

func greeting(now time.Time) string {
	switch h := now.Hour(); {
	case h < 12:
		return "Morning! You're back."
	case h < 18:
		return "Afternoon. You're back."
	}
	return "Evening. You're back."
}

// visitDay reports whether Halley visits on a given day of a life: about
// one day in 200, fixed by the companion's birth.
func visitDay(born time.Time, day int) bool {
	h := fnv.New32a()
	fmt.Fprintf(h, "%d/%d", born.Unix(), day)
	return h.Sum32()%200 == 0
}

func lineForms(line string) []string {
	for _, l := range Lines {
		if l.ID == line {
			return l.Forms
		}
	}
	return nil
}

func indexOf(list []string, s string) int {
	for i, x := range list {
		if x == s {
			return i
		}
	}
	return -1
}
