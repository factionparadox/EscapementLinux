package main

import (
	"log"
	"os"
	"os/exec"
	"syscall"

	"github.com/factionparadox/EscapementLinux/internal/titanium/plane"
	"github.com/factionparadox/EscapementLinux/internal/titanium/river"
	"github.com/factionparadox/EscapementLinux/internal/titanium/sysinfo"
)

// Modifiers, as river numbers them (river_seat_v1.modifiers).
const (
	modShift = 1
	modCtrl  = 4
	modAlt   = 8
	modSuper = 64
)

// The xkbcommon keysyms the bindings use.
const (
	keyReturn = 0xff0d
	keyTab    = 0xff09
	keyLeft   = 0xff51
	keyUp     = 0xff52
	keyRight  = 0xff53
	keyDown   = 0xff54
	keyEsc    = 0xff1b
	keySpace  = 0x20
	keyComma  = 0x2c
	key1      = 0x31 // 2 to 9 follow

	// The media keys (XF86…).
	keyVolumeUp       = 0x1008ff13
	keyVolumeDown     = 0x1008ff11
	keyVolumeMute     = 0x1008ff12
	keyMicMute        = 0x1008ffb2
	keyBrightnessUp   = 0x1008ff02
	keyBrightnessDown = 0x1008ff03
)

// letter is a letter key's keysym.
func letter(r rune) uint32 { return uint32(r) }

// binding is one key combination and what it does. Actions run inside a
// manage step, where changing windows is allowed.
type binding struct {
	mods, key uint32
	action    func(t *Titanium)
}

// keyBindings are Titanium's keys, niri's where they have one:
//
//	Super+1…9           go to row 1…9 of the plane (with Shift: take the window)
//	Super+Tab           the whole plane at once
//	Super+W T D V E A P Firefox, Crystal, Discord, VLC, Scrape, ani-cli, Proton VPN
//	Super+Return        Crystal, as before
//	Super+Space         search (apps, windows, Settings)
//	Super+Q             close the window
//	Super+F             fullscreen
//	Super+R             the window one cell wide or two
//	Super+Shift+Space   float the window, or put it back on the plane
//	Super+drag          move a window; Super+right-drag resizes it
//	Super+arrows        move around (with Shift: take the window)
//	Super+X, Super+L    lock;  Super+Z  sleep
//	Super+Shift+S       screenshot a region
//	Super+C             the companion;  Super+,  Settings;  Super+N  dismiss
//	Super+Shift+Esc     log out
//	Alt+Shift           next keyboard layout (done by xkb itself)
//	media keys          volume, microphone, brightness
var keyBindings = func() []binding {
	b := []binding{
		{modSuper, keyReturn, func(t *Titanium) { appCrystal.open(t) }},
		{modSuper, letter('t'), func(t *Titanium) { appCrystal.open(t) }},
		{modSuper, letter('w'), func(t *Titanium) { appFirefox.open(t) }},
		{modSuper, letter('d'), func(t *Titanium) { appDiscord.open(t) }},
		{modSuper, letter('v'), func(t *Titanium) { appVLC.open(t) }},
		{modSuper, letter('e'), func(t *Titanium) { appFiles.open(t) }},
		{modSuper, letter('a'), func(t *Titanium) { appAniCLI.open(t) }},
		{modSuper, letter('p'), func(t *Titanium) { appProton.open(t) }},

		{modSuper, letter('q'), func(t *Titanium) { t.closeFocused() }},
		{modSuper, keySpace, func(t *Titanium) {
			if t.search.open {
				t.closeSearch()
			} else {
				t.openSearch()
			}
		}},
		{modSuper, keyTab, func(t *Titanium) { t.toggleOverview() }},
		{modSuper, letter('b'), func(t *Titanium) { t.toggleControls() }},
		{modSuper, letter('f'), func(t *Titanium) {
			if w := t.focusedWindow(); w != nil {
				t.setFullscreen(w, !w.fullscreen)
			}
		}},
		{modSuper, letter('r'), func(t *Titanium) {
			if id := t.plane.Focused(); id != 0 && t.floatFocus == 0 {
				if t.plane.SetWide(id, t.plane.Span(id) == 1) {
					t.focusChanged = true
				}
			}
		}},
		{modSuper | modShift, keySpace, func(t *Titanium) { t.toggleFloat() }},

		{modSuper, letter('x'), func(t *Titanium) { lockScreen() }},
		{modSuper, letter('l'), func(t *Titanium) { lockScreen() }},
		{modSuper, letter('z'), func(t *Titanium) { t.sleepNow() }},
		{modSuper | modShift, letter('z'), func(t *Titanium) {
			if sysinfo.CanHibernate() {
				t.hibernateNow()
			} else {
				t.note("Can't hibernate", "There's no swap to come back from, so hibernating would lose what's open. Super+Z sleeps instead.", nil)
			}
		}},
		{modSuper | modShift, letter('s'), func(t *Titanium) { t.screenshot() }},
		{modSuper | modShift, keyEsc, func(t *Titanium) { t.wm.ExitSession() }},

		{modSuper, letter('n'), func(t *Titanium) { t.dismissNewest() }},
		{modSuper, letter('c'), func(t *Titanium) { t.togglePanel() }},
		{modSuper, keyComma, func(t *Titanium) {
			if t.settings.open {
				t.settings.open, t.settings.dirty = false, true
			} else {
				t.openSettings()
			}
		}},

		{modSuper, keyLeft, moveFocus(plane.Left)},
		{modSuper, keyRight, moveFocus(plane.Right)},
		{modSuper, keyUp, moveFocus(plane.Up)},
		{modSuper, keyDown, moveFocus(plane.Down)},
		{modSuper | modShift, keyLeft, moveWindow(plane.Left)},
		{modSuper | modShift, keyRight, moveWindow(plane.Right)},
		{modSuper | modShift, keyUp, moveWindow(plane.Up)},
		{modSuper | modShift, keyDown, moveWindow(plane.Down)},

		{0, keyVolumeUp, func(t *Titanium) { t.media(volumeUp) }},
		{0, keyVolumeDown, func(t *Titanium) { t.media(volumeDown) }},
		{0, keyVolumeMute, func(t *Titanium) { t.media(volumeMute) }},
		{0, keyMicMute, func(t *Titanium) { t.media(micMute) }},
		{0, keyBrightnessUp, func(t *Titanium) { t.media(brightnessUp) }},
		{0, keyBrightnessDown, func(t *Titanium) { t.media(brightnessDown) }},
	}
	// Super+1…9 and Super+Shift+1…9: rows (ranks). Super+Alt+1…9: columns,
	// staying in the rank. (river matches Super+Shift+1 against the 1 key as
	// well as against "!", so this works on any layout.)
	for n := 0; n < 9; n++ {
		row, col := n, n
		b = append(b,
			binding{modSuper | modAlt, key1 + uint32(n), func(t *Titanium) {
				t.floatFocus = 0
				t.plane.GoToColumn(col)
				t.focusChanged = true
			}},
			binding{modSuper, key1 + uint32(n), func(t *Titanium) {
				t.floatFocus = 0
				t.plane.GoToRow(row)
				t.focusChanged = true
			}},
			binding{modSuper | modShift, key1 + uint32(n), func(t *Titanium) {
				if t.floatFocus == 0 && t.plane.SendToRow(row) {
					t.focusChanged = true
				}
			}})
	}
	return b
}()

func moveFocus(d plane.Direction) func(*Titanium) {
	return func(t *Titanium) {
		if t.floatFocus != 0 { // from a floating window, back to the plane
			t.floatFocus = 0
			t.focusChanged = true
			return
		}
		if t.plane.MoveFocus(d) {
			t.focusChanged = true
		}
	}
}

func moveWindow(d plane.Direction) func(*Titanium) {
	return func(t *Titanium) {
		if w := t.windows[t.floatFocus]; w != nil && w.floating {
			// A floating window is nudged 40 points instead.
			dx := map[plane.Direction][2]int{plane.Left: {-40, 0}, plane.Right: {40, 0}, plane.Up: {0, -40}, plane.Down: {0, 40}}[d]
			w.fx, w.fy = w.fx+dx[0], max(0, w.fy+dx[1])
			return
		}
		if t.plane.MoveWindow(d) {
			t.focusChanged = true
		}
	}
}

// bindKeys makes and enables every binding for a seat. A press queues the
// action and asks river for a manage step to run it in.
func (t *Titanium) bindKeys(s *seat) {
	for _, b := range keyBindings {
		b := b
		kb, err := t.xkb.GetXkbBinding(s.s, b.key, b.mods)
		if err != nil {
			log.Print(err)
			continue
		}
		// Keys mean the same in every layout: Super+Q is Q on the first
		// layout even while typing in a second (Cyrillic, say).
		kb.SetLayoutOverride(0)
		kb.SetPressedHandler(func(river.XkbBindingPressedEvent) {
			t.actions = append(t.actions, func() { b.action(t) })
			t.wm.ManageDirty()
		})
		kb.Enable()
	}
}

// closeFocused asks the focused window to close (it may ask to save first).
func (t *Titanium) closeFocused() {
	if w := t.focusedWindow(); w != nil {
		w.w.Close()
	}
}

// spawn starts a program in its own session, through the shell so a
// command line works, with titanium's environment (WAYLAND_DISPLAY and the
// rest, which river set). A goroutine waits for it, so it doesn't linger
// as a zombie once it exits. (Ignoring SIGCHLD instead would be inherited
// by every program started, and breaks those that wait for their own
// children: dbus-launch, and terminals' shells.)
func spawn(command string) {
	cmd := exec.Command("/bin/sh", "-c", command)
	cmd.SysProcAttr = &syscall.SysProcAttr{Setsid: true}
	cmd.Stdout, cmd.Stderr = os.Stderr, os.Stderr
	if err := cmd.Start(); err != nil {
		log.Printf("can't start %s: %v", command, err)
		return
	}
	go cmd.Wait()
}
