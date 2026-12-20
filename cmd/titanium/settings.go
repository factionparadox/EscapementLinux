package main

import (
	"log"
	"strconv"
	"strings"
	"time"

	"github.com/factionparadox/EscapementLinux/internal/config"
	"github.com/factionparadox/EscapementLinux/internal/titanium/companion"
	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
	"github.com/factionparadox/EscapementLinux/internal/titanium/plane"
	"github.com/factionparadox/EscapementLinux/internal/titanium/sysinfo"
)

// Settings (Super+, or "Settings" in the search). Escapement keeps its
// settings in config.star, so that's where Settings keeps them too: a
// change is used at once where Titanium can (the scale, the look, the
// plane, dimming and the lock, the companion), and stays in this session; "Make generation" then
// writes the changes into config.star with `wind set` and makes the next
// generation from it, in a Crystal window (it needs doas, so a password).
// Settings that only a generation can change (the lid, saving power, the
// voice's model)
// say so, and take effect when it starts.

// configPath is the running system's config.
const configPath = "/etc/escapement/config.star"

// setting is one setting: where it lives in config.star, the values it can
// take there (as `wind set` takes them), and what using one now does.
type setting struct {
	section, label, help string
	kind                 draw.SettingKind
	key                  string   // e.g. "desktop.scale", for wind set
	names, values        []string // shown, and as written to config.star
	later                bool     // only a generation changes it
	use                  func(t *Titanium, value string)

	saved int // the value in config.star when Settings last read it
	now   int // the value in use
}

// settingsPanel is the panel's state.
type settingsPanel struct {
	open     bool
	dirty    bool
	list     []*setting
	sections []string
	section  int
	row      int
	note     string // why the button can't be used, if it can't
	read     bool   // config.star has been read once
	surface  *surface
	hits     []draw.SettingsHit
}

// newSettings lists the settings. Their values are filled in from
// config.star each time the panel opens.
func newSettings() settingsPanel {
	var rowWidths, gaps []string
	for i := 1; i <= 12; i++ {
		rowWidths = append(rowWidths, strconv.Itoa(i))
	}
	for g := 0; g <= 120; g += 8 {
		gaps = append(gaps, strconv.Itoa(g))
	}
	list := []*setting{
		{section: "Screen", label: "Scale",
			help:   "How large things are drawn. Automatic reads the screen.",
			key:    "desktop.scale",
			names:  []string{"Automatic", "1×", "1.25×", "1.5×", "1.75×", "2×", "2.5×", "3×"},
			values: []string{"auto", "1", "1.25", "1.5", "1.75", "2", "2.5", "3"},
			use: func(t *Titanium, v string) {
				t.cfg.Scale, _ = strconv.ParseFloat(v, 64) // "auto" is 0
				t.applyScale()
			}},

		{section: "Screen", label: "Look",
			help:   "Dark turns Titanium's greys over, and Crystal, Scrape and programs that follow the desktop go dark with it.",
			key:    "look.mode",
			names:  []string{"Light", "Dark"},
			values: []string{"light", "dark"},
			use:    func(t *Titanium, v string) { t.setLook(v) }},
		{section: "Screen", label: "Wallpaper",
			help: "The movement is a watch's works under the plane, beating once a second. A picture of your own is set in config.star: look(wallpaper = \"~/Pictures/sea.jpg\").",
			key:  "look.wallpaper",
			// readConfig adds "Your picture" when config.star names one.
			names:  []string{"The movement", "Plain"},
			values: []string{"movement", "plain"},
			use: func(t *Titanium, v string) {
				t.cfg.Look.Wallpaper = v
				t.wm.ManageDirty()
			}},
		{section: "Screen", label: "Movement runs", kind: draw.Switch,
			help:  "Off, the movement stands still. On, it runs only while it can be seen, and only ticks with power saving on.",
			key:   "look.motion",
			names: []string{"Off", "On"}, values: []string{"False", "True"},
			use: func(t *Titanium, v string) {
				on := v == "True"
				t.cfg.Look.Motion = &on
				t.wm.ManageDirty()
			}},

		{section: "Plane", label: "Row fill", kind: draw.Stepper,
			help:  "New windows fill this many cells of a row before starting the next. The plane itself has no edge; windows already open stay where they are.",
			key:   "plane.row_width",
			names: rowWidths, values: rowWidths,
			use: func(t *Titanium, v string) {
				t.cfg.Plane.RowWidth, _ = strconv.Atoi(v)
				t.plane.RowWidth = t.cfg.Plane.RowWidth
				t.statusChanged = true // the minimap's width
			}},
		{section: "Plane", label: "Space between cells", kind: draw.Stepper,
			help:  "In points, around every window on the plane.",
			key:   "plane.gap",
			names: gaps, values: gaps,
			use: func(t *Titanium, v string) {
				t.cfg.Plane.Gap, _ = strconv.Atoi(v)
				if t.outW > 0 {
					t.layout = plane.NewLayout(t.outW, t.outH, t.cfg.Plane.Gap)
				}
				t.focusChanged = true // so the view follows again
			}},
		{section: "Plane", label: "Keep the focused window centred", kind: draw.Switch,
			help:  "Off, the plane moves only as far as it must to show the focused window.",
			key:   "plane.centre_focus",
			names: []string{"Off", "On"}, values: []string{"False", "True"},
			use: func(t *Titanium, v string) {
				t.cfg.Plane.CentreFocus = v == "True"
				t.focusChanged = true
			}},

		{section: "Power", label: "Lock when left for",
			help:   "Untouched this long, the screen locks. Super+L locks it at once.",
			key:    "power.lock_after",
			names:  []string{"Never", "5 min", "10 min", "15 min", "30 min", "1 hour"},
			values: []string{"", "5m", "10m", "15m", "30m", "1h"},
			use: func(t *Titanium, v string) {
				t.cfg.LockAfter = v
				t.relock()
			}},
		{section: "Power", label: "Dim when left for",
			help:   "The screen goes down to a third this long before anything else; a touch brings it back.",
			key:    "power.dim_after",
			names:  []string{"Never", "1 min", "2 min", "5 min", "10 min"},
			values: []string{"", "1m", "2m", "5m", "10m"},
			use: func(t *Titanium, v string) {
				t.cfg.DimAfter = v
				t.dimWhenIdle()
			}},
		{section: "Power", label: "When the lid closes", later: true,
			help:   "Hibernating keeps everything through a flat battery; it needs the swap the installer made.",
			key:    "power.lid",
			names:  []string{"Sleep", "Hibernate", "Nothing"},
			values: []string{"sleep", "hibernate", "nothing"}},

		{section: "Power", label: "Save power on battery", kind: draw.Switch, later: true,
			help:  "On battery, the processor and firmware lean towards lasting longer; plugged in, they balance it with speed.",
			key:   "power.saving",
			names: []string{"Off", "On"}, values: []string{"False", "True"}},

		{section: "Packages", label: "Leave out anything needing systemd", kind: draw.Switch, later: true,
			help:  "Some programs from Arch and Chaotic-AUR need systemd's library or commands, which Escapement stands in for. On, they're left out, and the system has no systemd code at all.",
			key:   "system.systemd_free",
			names: []string{"Off", "On"}, values: []string{"False", "True"}},

		{section: "Companion", label: "Companion", kind: draw.Switch,
			help:  "Lives in the minimap and the bar and grows with how this machine is used. Off, it keeps its life for later.",
			key:   "companion.enable",
			names: []string{"Off", "On"}, values: []string{"False", "True"},
			use: func(t *Titanium, v string) { t.setCompanion(v == "True") }},
		{section: "Companion", label: "Voice", later: true,
			help:   "A model that runs on this machine. 3B is quick anywhere; 14B talks best but wants a lot of memory.",
			key:    "companion.model",
			names:  []string{"None", "3B", "8B", "14B"},
			values: []string{"None", "companion-3b", "companion-8b", "companion-14b"}},
		{section: "Companion", label: "Voice stays loaded",
			help:   "Started when talked to and rested when quiet, or kept ready (faster to answer, holds its memory).",
			key:    "companion.loading",
			names:  []string{"When talked to", "Always"},
			values: []string{"on_demand", "always"},
			use: func(t *Titanium, v string) {
				if t.panel.voice != nil {
					t.panel.voice.Always = v == "always"
				}
			}},
		{section: "Companion", label: "Voice rests after",
			help:   "How long a quiet voice stays loaded before it's put away.",
			key:    "companion.unload_after",
			names:  []string{"2 min", "5 min", "10 min", "30 min"},
			values: []string{"2m", "5m", "10m", "30m"},
			use: func(t *Titanium, v string) {
				if d, err := time.ParseDuration(v); err == nil && t.panel.voice != nil {
					t.panel.voice.UnloadAfter = d
				}
			}},
	}
	p := settingsPanel{list: list}
	for _, s := range list {
		if n := len(p.sections); n == 0 || p.sections[n-1] != s.section {
			p.sections = append(p.sections, s.section)
		}
	}
	// Until config.star is read, everything is at the design's defaults.
	p.readConfig(nil)
	for _, s := range list {
		s.now = s.saved
	}
	return p
}

// readConfig sets each setting's saved value from a loaded config.star
// (nil: the defaults, as a config with nothing set would give).
func (p *settingsPanel) readConfig(c *config.Config) {
	if c == nil {
		c, _ = config.LoadSource("defaults", []byte("system(hostname = \"x\", timezone = \"UTC\", keyboard = \"us\")\nuser(\"x\", password_hash = \"!\")\n"))
		if c == nil {
			return
		}
	}
	value := map[string]string{
		"desktop.scale":          strconv.FormatFloat(c.Desktop.Scale, 'g', -1, 64),
		"look.mode":              c.Desktop.Look.Mode,
		"look.wallpaper":         c.Desktop.Look.Wallpaper,
		"look.motion":            map[bool]string{true: "True", false: "False"}[c.Desktop.Look.Motion],
		"plane.row_width":        strconv.Itoa(c.Desktop.Plane.RowWidth),
		"plane.gap":              strconv.Itoa(c.Desktop.Plane.Gap),
		"plane.centre_focus":     map[bool]string{true: "True", false: "False"}[c.Desktop.Plane.CentreFocus],
		"power.lock_after":       c.Power.LockAfter,
		"power.lid":              c.Power.Lid,
		"power.dim_after":        c.Power.DimAfter,
		"power.saving":           map[bool]string{true: "True", false: "False"}[c.Power.Saving],
		"system.systemd_free":    map[bool]string{true: "True", false: "False"}[c.System.SystemdFree],
		"companion.enable":       map[bool]string{true: "True", false: "False"}[c.Companion.Enable],
		"companion.model":        c.Companion.Model,
		"companion.loading":      c.Companion.Load,
		"companion.unload_after": c.Companion.UnloadAfter,
	}
	if value["desktop.scale"] == "0" {
		value["desktop.scale"] = "auto"
	}
	if value["companion.model"] == "" {
		value["companion.model"] = "None"
	}
	for _, s := range p.list {
		// A picture of one's own is a third choice, by its path.
		if s.key == "look.wallpaper" {
			s.names, s.values = s.names[:2], s.values[:2]
			if w := value[s.key]; w != "movement" && w != "plain" && w != "" {
				s.names = append(s.names, "Your picture")
				s.values = append(s.values, w)
			}
		}
		s.saved = nearest(s, value[s.key])
	}
}

// nearest finds a value among a setting's choices. A value written by
// hand that isn't one of them (lock_after = "7m") shows as the nearest
// choice by duration or number, or the first.
func nearest(s *setting, v string) int {
	for i, x := range s.values {
		if x == v {
			return i
		}
	}
	num := func(x string) (float64, bool) {
		if d, err := time.ParseDuration(x); err == nil {
			return d.Seconds(), true
		}
		f, err := strconv.ParseFloat(x, 64)
		return f, err == nil
	}
	want, ok := num(v)
	best, bestD := 0, -1.0
	if ok {
		for i, x := range s.values {
			if f, ok := num(x); ok {
				if d := abs(f - want); bestD < 0 || d < bestD {
					best, bestD = i, d
				}
			}
		}
	}
	return best
}

func abs(f float64) float64 {
	if f < 0 {
		return -f
	}
	return f
}

// openSettings opens the panel, reading config.star afresh: a generation
// made since it last opened has the changes in it now.
func (t *Titanium) openSettings() {
	p := &t.settings
	c, err := config.Load(configPath)
	if err != nil {
		log.Printf("Settings can't read config.star: %v", err)
		p.note = "config.star can't be read, so changes can't be kept"
	} else {
		p.note = ""
		first := !p.read
		p.readConfig(c)
		if first {
			// The first time, what's in use is what config.star says.
			for _, s := range p.list {
				s.now = s.saved
			}
			p.read = true
		}
	}
	p.open, p.dirty = true, true
	t.search.open, t.search.dirty = false, true
	t.panel.open, t.panel.dirty = false, true
	if t.controls.open {
		t.closeControls()
	}
}

// shown is the settings of the section on show.
func (p *settingsPanel) shown() []*setting {
	var out []*setting
	for _, s := range p.list {
		if s.section == p.sections[p.section] {
			out = append(out, s)
		}
	}
	return out
}

// choose sets a setting to its i-th value, and uses it now if it can be.
func (t *Titanium) setTo(s *setting, i int) {
	if i < 0 || i >= len(s.values) || i == s.now {
		return
	}
	s.now = i
	if s.use != nil {
		s.use(t, s.values[i])
	}
	t.settings.dirty = true
	t.wm.ManageDirty()
}

// settingsKey handles a key pressed while Settings is open.
func (t *Titanium) settingsKey(key uint32) {
	p := &t.settings
	km := t.search.keymap
	rows := p.shown()
	switch km.Sym(key, t.search.mods) {
	case symEscape:
		p.open = false
	case symUp:
		p.row = max(0, p.row-1)
	case symDown:
		p.row = min(len(rows)-1, p.row+1)
	case symTab:
		p.section = (p.section + 1) % len(p.sections)
		p.row = 0
	case symISOLeftTab: // Shift+Tab
		p.section = (p.section + len(p.sections) - 1) % len(p.sections)
		p.row = 0
	case symLeft:
		if p.row < len(rows) {
			t.setTo(rows[p.row], rows[p.row].now-1)
		}
	case symRight:
		if p.row < len(rows) {
			t.setTo(rows[p.row], rows[p.row].now+1)
		}
	case symSpace, symReturn, symKPEnter:
		// A switch flips; a choice moves on, wrapping round.
		if p.row < len(rows) {
			s := rows[p.row]
			t.setTo(s, (s.now+1)%len(s.values))
		}
	default:
		if r := km.Rune(key, t.search.mods); r == 'g' || r == 'G' {
			t.makeGeneration()
		}
	}
	p.dirty = true
	t.wm.ManageDirty()
}

// clickSettings does what a click at (x, y) on the panel lands on.
func (t *Titanium) clickSettings(x, y int) {
	p := &t.settings
	fx, fy := float64(x), float64(y)
	for _, h := range p.hits {
		if fx < h.X || fx >= h.X+h.W || fy < h.Y || fy >= h.Y+h.H {
			continue
		}
		switch {
		case h.Apply:
			t.makeGeneration()
		case h.Section >= 0:
			p.section, p.row = h.Section, 0
		case h.Row >= 0:
			if rows := p.shown(); h.Row < len(rows) {
				p.row = h.Row
				t.setTo(rows[h.Row], h.Option)
			}
		}
		p.dirty = true
		t.wm.ManageDirty()
		return
	}
}

// pending is the changes not yet in config.star, as wind set's arguments.
func (p *settingsPanel) pending() []string {
	var args []string
	for _, s := range p.list {
		if s.now != s.saved {
			args = append(args, s.key+"="+s.values[s.now])
		}
	}
	return args
}

// makeGeneration writes the changes into config.star and makes the next
// generation from it: `doas wind set --switch …` in a Crystal window, where
// doas asks for the password and wind shows what will change and asks
// before switching (y/n). The window stays until a key is pressed, so its
// last words can be read.
func (t *Titanium) makeGeneration() {
	p := &t.settings
	args := p.pending()
	if len(args) == 0 || p.note != "" {
		return
	}
	quoted := make([]string, len(args))
	for i, a := range args {
		quoted[i] = "'" + strings.ReplaceAll(a, "'", `'\''`) + "'"
	}
	script := "doas wind set --switch " + strings.Join(quoted, " ") +
		`; echo; printf 'Press any key to close.'; stty -icanon -echo; dd bs=1 count=1 >/dev/null 2>&1`
	spawn("crystal sh -c " + "'" + strings.ReplaceAll(script, "'", `'\''`) + "'")
	p.open = false // the next look reads config.star again
}

// settingsState is what the panel draws.
func (t *Titanium) settingsState() draw.SettingsState {
	p := &t.settings
	st := draw.SettingsState{Sections: p.sections, Section: p.section, Row: p.row,
		Generation: sysinfo.Generation(), Pending: len(p.pending()), Note: p.note}
	for _, s := range p.shown() {
		st.Rows = append(st.Rows, draw.SettingRow{Label: s.label, Help: s.help, Kind: s.kind,
			Options: s.names, Value: s.now, Later: s.later, Changed: s.now != s.saved})
	}
	return st
}

// placeSettings draws and places the panel in a render step.
func (t *Titanium) placeSettings() {
	p := &t.settings
	if p.surface == nil {
		if !p.open {
			return
		}
		p.surface = newSurface(t)
	}
	if p.dirty {
		p.dirty = false
		if p.open {
			c, hits := draw.Settings(t.outW, t.outH, t.scale, t.fonts, t.settingsState())
			p.surface.paint(t, c)
			p.hits = hits
		} else {
			p.surface.clear()
			p.hits = nil
		}
	}
	if p.open {
		p.surface.node.SetPosition(0, 0)
		p.surface.node.PlaceTop()
	}
}

// setCompanion turns the companion on or off for this session. Off, it's
// only hidden: its life is saved, and it carries on from there when it's
// back.
func (t *Titanium) setCompanion(on bool) {
	if on == t.petOn {
		return
	}
	if on {
		t.petOn = true
		t.pet, _ = companion.Load()
		t.companionTick()
	} else {
		t.pet.Save()
		t.petOn = false
		t.panel.open, t.panel.dirty = false, true
	}
	t.statusChanged = true
}
