package main

import (
	"fmt"
	"strings"
	"sync"
	"sync/atomic"
	"time"
	"unicode/utf8"

	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
	"github.com/factionparadox/EscapementLinux/internal/titanium/sysinfo"
	"github.com/factionparadox/EscapementLinux/internal/titanium/wifi"
)

// controls is the bar's top-left corner: the battery, Wi-Fi and power,
// and the panel that drops from it (Super+B, or a click) with the
// battery and power saving, the networks in range, brightness and volume,
// and Lock, Sleep, Restart and Shut down (see draw.Controls).
type controls struct {
	open, dirty bool
	surface     *surface
	hits        []draw.ControlsHit
	sel         int // the item the keyboard is on

	// What the machine said last (read off the main loop by readControls).
	reading
	wifiErr error // why there's no Wi-Fi to show, if there isn't

	asking   int    // a network whose passphrase is being typed, or -1
	pass     string // what's been typed
	message  string // under the networks
	question string // waiting for Y or N…
	onYes    func() // …and what Y does
	joining  bool
}

// reading is one look at the machine's state.
type reading struct {
	power  sysinfo.PowerInfo
	saving int // -1: can't be switched here (no init answering), 0 off, 1 on
	wifiOn int // -1: no Wi-Fi, 0 off, 1 on
	nets   []wifi.Network
	bright int // -1: no backlight
	vol    int // -1: no PipeWire
	muted  bool
	// The machine can hibernate and come back (Hibernate is offered).
	hibernate bool
	// How the machine is connected, as sysinfo.Network says it: asked off
	// the main loop, because asking NetworkManager can take a moment and
	// the bar is drawn often.
	net  string
	read bool // read at least once
}

// controlsOpen mirrors controls.open for watchControls, which runs off
// the main loop and only uses it to set its pace.
var controlsOpen atomic.Bool

// readMu keeps two readings from running at once (the slow tick and one
// asked for after a change can cross).
var readMu sync.Mutex

// ctl is one item in the panel, with what it does.
type ctl struct {
	draw.ControlItem
	do  string // "saving", "wifi", "net", "bright", "vol", "lock", "sleep", "restart", "poweroff"
	net int    // for "net": which of reading.nets
}

// watchControls reads the machine's state now and then: every few seconds
// while the panel is open, less often while it's shut (the bar's Wi-Fi
// bars and battery need it too). It runs on its own goroutine.
func (t *Titanium) watchControls() {
	for {
		t.readControls(false)
		wait := 10 * time.Second
		if controlsOpen.Load() {
			wait = 3 * time.Second
		}
		time.Sleep(wait)
	}
}

// readControls reads everything (off the main loop: D-Bus and commands
// take time) and hands it to the main loop. scan asks the Wi-Fi card to
// look for networks first.
func (t *Titanium) readControls(scan bool) {
	readMu.Lock()
	defer readMu.Unlock()
	r := reading{power: sysinfo.Power(), saving: -1, wifiOn: -1, read: true, net: sysinfo.Network()}
	if reply, err := askPower("saving"); err == nil {
		switch strings.TrimSpace(reply) {
		case "on":
			r.saving = 1
		case "off":
			r.saving = 0
		}
	}
	r.hibernate = sysinfo.CanHibernate()
	r.bright = sysinfo.Brightness()
	r.vol, r.muted = sysinfo.Volume()

	client, cerr := t.wifiClient()
	if client != nil {
		if on, err := client.Enabled(); err == nil {
			r.wifiOn = 0
			if on {
				r.wifiOn = 1
				if scan {
					client.Scan()
					time.Sleep(2 * time.Second) // long enough for most of what's near
				}
				r.nets, _ = client.Networks()
			}
		}
	}
	t.later(func() {
		c := &t.controls
		c.reading, c.wifiErr = r, cerr
		if c.asking >= len(c.nets) {
			c.asking = -1
		}
		c.dirty, t.statusChanged = true, true
		t.wm.ManageDirty()
	})
}

// wifiClient connects to NetworkManager or iwd, once it can.
var wifiOnce struct {
	sync.Mutex
	client *wifi.Client
}

func (t *Titanium) wifiClient() (*wifi.Client, error) {
	wifiOnce.Lock()
	defer wifiOnce.Unlock()
	if wifiOnce.client != nil {
		return wifiOnce.client, nil
	}
	c, err := wifi.Open()
	if err == nil {
		wifiOnce.client = c
	}
	return c, err
}

// barControls is what the bar's control block shows.
func (t *Titanium) barControls() draw.BarControls {
	c := &t.controls
	// From the last reading: nothing here waits on the machine.
	st := draw.BarControls{Battery: c.power.Percent, Open: c.open, Charging: c.power.State != "" && c.power.State != "discharging"}
	if !c.read {
		st.Battery = -1 // the first reading is moments away
	}
	net := c.net
	switch {
	case strings.HasPrefix(net, "Wi-Fi"):
		st.Net, st.Bars = "wifi", 4
		for _, n := range c.nets {
			if n.Connected {
				st.Bars = n.Bars()
			}
		}
	case strings.HasPrefix(net, "Wired"):
		st.Net = "wired"
	}
	return st
}

func (t *Titanium) toggleControls() {
	c := &t.controls
	if c.open {
		t.closeControls()
		return
	}
	c.open, c.dirty, c.asking, c.question, c.message = true, true, -1, "", ""
	controlsOpen.Store(true)
	t.search.open, t.search.dirty = false, true
	t.overview.open, t.overview.dirty = false, true
	t.settings.open, t.settings.dirty = false, true
	t.panel.open, t.panel.dirty = false, true
	t.statusChanged = true
	go t.readControls(true)
}

func (t *Titanium) closeControls() {
	c := &t.controls
	c.open, c.dirty, c.asking, c.pass, c.question = false, true, -1, "", ""
	controlsOpen.Store(false)
	t.statusChanged = true
}

// controlItems lists what's in the panel, in the order the keyboard goes
// through it.
func (t *Titanium) controlItems() []ctl {
	c := &t.controls
	var items []ctl
	if c.power.Percent >= 0 && c.saving >= 0 {
		items = append(items, ctl{ControlItem: draw.ControlItem{Kind: draw.CtlSwitch, Label: "Power saving", On: c.saving == 1}, do: "saving"})
	}
	if c.wifiOn >= 0 {
		items = append(items, ctl{ControlItem: draw.ControlItem{Section: "Wi-Fi", Kind: draw.CtlSwitch, Label: "Wi-Fi", On: c.wifiOn == 1}, do: "wifi"})
		for i, n := range c.nets {
			if i == 7 {
				break // the strongest seven; the rest are too faint to be much use
			}
			it := draw.ControlItem{Section: "Wi-Fi", Kind: draw.CtlNetwork, Label: n.Name, Bars: n.Bars(), Secured: n.Secured && !n.Known}
			switch {
			case n.Connected:
				it.Note, it.Strong = "Connected", true
			case n.Known:
				it.Note = "Saved"
			}
			items = append(items, ctl{ControlItem: it, do: "net", net: i})
		}
	}
	if c.bright >= 0 {
		items = append(items, ctl{ControlItem: draw.ControlItem{Section: "Screen and sound", Kind: draw.CtlLevel, Label: "Brightness", Value: c.bright}, do: "bright"})
	}
	if c.vol >= 0 {
		items = append(items, ctl{ControlItem: draw.ControlItem{Section: "Screen and sound", Kind: draw.CtlLevel, Label: "Volume", Value: c.vol, On: c.muted}, do: "vol"})
	}
	keys := [][2]string{{"Lock", "lock"}, {"Sleep", "sleep"}}
	if c.hibernate {
		keys = append(keys, [2]string{"Hibernate", "hibernate"})
	}
	keys = append(keys, [2]string{"Restart", "restart"}, [2]string{"Shut down", "poweroff"})
	for _, p := range keys {
		items = append(items, ctl{ControlItem: draw.ControlItem{Kind: draw.CtlPower, Label: p[0]}, do: p[1]})
	}
	return items
}

// controlsState is what the panel draws.
func (t *Titanium) controlsState() draw.ControlsState {
	c := &t.controls
	items := t.controlItems()
	st := draw.ControlsState{Battery: c.power.Percent, BatteryLine: batteryLine(c.power),
		Sel: c.sel, Asking: -1, Typed: utf8.RuneCountInString(c.pass), Message: c.message, Question: c.question}
	if !c.read {
		st.Battery = sysinfo.Battery() // the first look is on its way
	}
	for i, it := range items {
		st.Items = append(st.Items, it.ControlItem)
		if it.do == "net" && it.net == c.asking {
			st.Asking = i
		}
	}
	if c.wifiOn == 1 && len(c.nets) == 0 && c.message == "" {
		st.Message = "Looking for networks…"
	}
	return st
}

// batteryLine says what the battery is doing, and for how long.
func batteryLine(p sysinfo.PowerInfo) string {
	switch p.State {
	case "charging":
		if p.Minutes > 0 {
			return "Charging · full in " + duration(p.Minutes)
		}
		return "Charging"
	case "full":
		return "Plugged in · full"
	case "plugged":
		return "Plugged in · held below full to look after it"
	}
	if p.Minutes > 0 {
		return "On battery · " + duration(p.Minutes) + " left"
	}
	return "On battery"
}

func duration(m int) string {
	if m < 60 {
		return fmt.Sprintf("%d min", m)
	}
	return fmt.Sprintf("%d h %d min", m/60, m%60)
}

// placeControls draws and places the panel in a render step: under the
// bar's left end while open.
func (t *Titanium) placeControls() {
	c := &t.controls
	if c.surface == nil {
		if !c.open {
			return
		}
		c.surface = newSurface(t)
	}
	if c.dirty {
		c.dirty = false
		if c.open {
			items := t.controlItems()
			c.sel = min(max(c.sel, 0), len(items)-1)
			canvas, hits := draw.Controls(t.scale, t.fonts, t.controlsState())
			c.surface.paint(t, canvas)
			c.hits = hits
		} else {
			c.surface.clear()
		}
	}
	if c.open {
		c.surface.node.SetPosition(draw.BarInset, draw.BarTop+draw.BarHeight+8)
		c.surface.node.PlaceTop()
	}
}

// controlsKey handles a key while the panel is open.
func (t *Titanium) controlsKey(key uint32) {
	c := &t.controls
	km, mods := t.search.keymap, t.search.mods
	sym := km.Sym(key, mods)
	defer func() {
		c.dirty = true
		t.wm.ManageDirty()
	}()

	// A question takes Y or N, and nothing else.
	if c.question != "" {
		switch km.Rune(key, mods) {
		case 'y', 'Y':
			f := c.onYes
			c.question, c.onYes = "", nil
			if f != nil {
				f()
			}
		case 'n', 'N':
			c.question, c.onYes = "", nil
		default:
			if sym == symEscape {
				c.question, c.onYes = "", nil
			}
		}
		return
	}

	// A passphrase being typed takes every key.
	if c.asking >= 0 {
		switch sym {
		case symEscape:
			c.asking, c.pass = -1, ""
		case symReturn, symKPEnter:
			if c.pass != "" {
				t.join(c.asking, c.pass)
			}
		case symBackSpace:
			if c.pass != "" {
				_, n := utf8.DecodeLastRuneInString(c.pass)
				c.pass = c.pass[:len(c.pass)-n]
			}
		default:
			if r := km.Rune(key, mods); r >= ' ' {
				c.pass += string(r)
			}
		}
		return
	}

	items := t.controlItems()
	if len(items) == 0 {
		return
	}
	c.sel = min(max(c.sel, 0), len(items)-1)
	it := items[c.sel]
	switch sym {
	case symEscape:
		t.closeControls()
	case symUp:
		c.sel = t.controlStep(items, -1)
	case symDown, symTab:
		c.sel = t.controlStep(items, 1)
	case symLeft, symRight:
		d := 1
		if sym == symLeft {
			d = -1
		}
		switch it.Kind {
		case draw.CtlPower: // along the row of keys
			if n := c.sel + d; n >= 0 && n < len(items) && items[n].Kind == draw.CtlPower {
				c.sel = n
			}
		case draw.CtlLevel:
			t.setLevel(it.do, it.Value+5*d)
		case draw.CtlSwitch:
			if (d > 0) != it.On {
				t.useControl(it)
			}
		}
	case symReturn, symKPEnter, symSpace:
		t.useControl(it)
	}
}

// controlStep moves up or down a line: the power keys are one line, so
// going down onto them lands on the first, and up from any leaves them.
func (t *Titanium) controlStep(items []ctl, d int) int {
	s := t.controls.sel
	if d < 0 && items[s].Kind == draw.CtlPower {
		for s > 0 && items[s].Kind == draw.CtlPower {
			s--
		}
		return s
	}
	return min(max(s+d, 0), len(items)-1)
}

// useControl does what an item is for (Enter, Space, or a click).
func (t *Titanium) useControl(it ctl) {
	c := &t.controls
	switch it.do {
	case "saving":
		want := "saving on"
		if it.On {
			want = "saving off"
		}
		go func() {
			reply, err := askPower(want)
			t.later(func() {
				if err != nil || strings.HasPrefix(reply, "error") {
					c.message = "Can't change power saving: " + errText(reply, err)
				}
				go t.readControls(false)
			})
		}()
	case "wifi":
		on := !it.On
		go func() {
			client, err := t.wifiClient()
			if client != nil {
				err = client.SetEnabled(on)
			}
			t.later(func() {
				if err != nil {
					c.message = "Can't switch Wi-Fi: " + err.Error()
				}
				go t.readControls(on)
			})
		}()
	case "net":
		if it.net >= len(c.nets) {
			return
		}
		n := c.nets[it.net]
		switch {
		case n.Connected:
			c.question = "Leave " + n.Name + "?"
			c.onYes = func() {
				go func() {
					err := t.wifiDisconnect()
					t.later(func() {
						if err != nil {
							c.message = "Can't leave " + n.Name + ": " + err.Error()
						}
						go t.readControls(false)
					})
				}()
			}
		case n.Secured && !n.Known:
			c.asking, c.pass = it.net, ""
		default:
			t.join(it.net, "")
		}
	case "vol":
		t.media(volumeMute)
		go t.readControls(false)
	case "lock":
		t.closeControls()
		lockScreen()
	case "sleep":
		t.closeControls()
		t.sleepNow()
	case "hibernate":
		t.closeControls()
		t.hibernateNow()
	case "restart":
		c.question, c.onYes = "Restart now?", func() { t.shutDown("restart") }
	case "poweroff":
		c.question, c.onYes = "Shut down now?", func() { t.shutDown("poweroff") }
	}
}

// join joins one of the networks listed, with a passphrase for a new
// secured one.
func (t *Titanium) join(i int, pass string) {
	c := &t.controls
	if i >= len(c.nets) || c.joining {
		return
	}
	n := c.nets[i]
	client, _ := t.wifiClient()
	if client == nil {
		return
	}
	c.asking, c.pass, c.joining = -1, "", true
	c.message = "Joining " + n.Name + "…"
	go func() {
		err := client.Connect(n, pass)
		t.later(func() {
			c.joining = false
			if err != nil {
				c.message = "Couldn't join " + n.Name + ": " + err.Error()
			} else {
				c.message = ""
			}
			c.dirty = true
			t.wm.ManageDirty()
			go t.readControls(false)
		})
	}()
}

func (t *Titanium) wifiDisconnect() error {
	client, err := t.wifiClient()
	if client == nil {
		return err
	}
	return client.Disconnect()
}

// setLevel sets the brightness or volume, as a percent.
func (t *Titanium) setLevel(what string, v int) {
	c := &t.controls
	v = min(max(v, 0), 100)
	switch what {
	case "bright":
		v = max(v, 5) // never quite dark: a black screen looks broken
		c.bright = v
		t.media(fmt.Sprintf("brightnessctl -q -c backlight set %d%%", v))
	case "vol":
		c.vol = v
		t.media(fmt.Sprintf("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ %d%%", v))
	}
	c.dirty = true
}

// shutDown asks the init to restart or power off.
func (t *Titanium) shutDown(how string) {
	c := &t.controls
	c.message = map[string]string{"restart": "Restarting…", "poweroff": "Shutting down…"}[how]
	go func() {
		reply, err := askPower(how)
		if err != nil || strings.HasPrefix(reply, "error") {
			t.later(func() {
				c.message = "Can't " + map[string]string{"restart": "restart", "poweroff": "shut down"}[how] + ": " + errText(reply, err)
				c.dirty = true
				t.wm.ManageDirty()
			})
		}
	}()
}

func errText(reply string, err error) string {
	if err != nil {
		return err.Error()
	}
	return strings.TrimSpace(strings.TrimPrefix(reply, "error: "))
}

// clickControls handles a click on the panel, at x, y on the screen.
func (t *Titanium) clickControls(x, y int) {
	c := &t.controls
	if c.question != "" {
		return // Y or N first
	}
	px, py := float64(x-draw.BarInset), float64(y-draw.BarTop-draw.BarHeight-8)
	items := t.controlItems()
	for _, h := range c.hits {
		if px < h.X || px >= h.X+h.W || py < h.Y || py >= h.Y+h.H || h.Item >= len(items) {
			continue
		}
		c.sel = h.Item
		if h.Level {
			t.setLevel(items[h.Item].do, int((px-h.X)/h.W*100+5)/10*10)
		} else {
			t.useControl(items[h.Item])
		}
		break
	}
	c.dirty = true
	t.wm.ManageDirty()
}
