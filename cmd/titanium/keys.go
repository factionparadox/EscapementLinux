package main

import (
	"log"
	"os"
	"os/exec"
	"syscall"

	"github.com/factionparadox/EscapementLinux/internal/titanium/plane"
	"github.com/factionparadox/EscapementLinux/internal/titanium/river"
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
	keyLeft   = 0xff51
	keyUp     = 0xff52
	keyRight  = 0xff53
	keyDown   = 0xff54
	keyL      = 0x6c
	keyQ      = 0x71
	keyEsc    = 0xff1b
	keySpace  = 0x20
	keyN      = 0x6e
	keyC      = 0x63
	keyComma  = 0x2c
)

// binding is one key combination and what it does. Actions run inside a
// manage step, where changing windows is allowed.
type binding struct {
	mods, key uint32
	action    func(t *Titanium)
}

// keyBindings are Titanium's keys. Super with the arrows moves around the
// plane; with Shift too it carries the focused window along. Super+L
// locks, as on most desktops.
var keyBindings = []binding{
	{modSuper, keyReturn, func(t *Titanium) { spawn("crystal") }},
	{modSuper, keyQ, func(t *Titanium) { t.closeFocused() }},
	{modSuper, keySpace, func(t *Titanium) {
		if t.search.open {
			t.closeSearch()
		} else {
			t.openSearch()
		}
	}},
	{modSuper | modShift, keyEsc, func(t *Titanium) { t.wm.ExitSession() }},
	{modSuper, keyN, func(t *Titanium) { t.dismissNewest() }},
	{modSuper, keyL, func(t *Titanium) { lockScreen() }},
	{modSuper, keyC, func(t *Titanium) { t.togglePanel() }},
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
}

func moveFocus(d plane.Direction) func(*Titanium) {
	return func(t *Titanium) {
		if t.plane.MoveFocus(d) {
			t.focusChanged = true
		}
	}
}

func moveWindow(d plane.Direction) func(*Titanium) {
	return func(t *Titanium) {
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
		kb.SetPressedHandler(func(river.XkbBindingPressedEvent) {
			t.actions = append(t.actions, func() { b.action(t) })
			t.wm.ManageDirty()
		})
		kb.Enable()
	}
}

// closeFocused asks the focused window to close (it may ask to save first).
func (t *Titanium) closeFocused() {
	if w := t.windows[t.plane.Focused()]; w != nil {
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
