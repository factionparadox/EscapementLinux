package main

import (
	"log"
	"os/exec"
	"sync"
	"time"

	"github.com/factionparadox/EscapementLinux/internal/titanium/wl"
	"github.com/factionparadox/EscapementLinux/internal/titanium/wp"
)

// The lock screen is titanium-lock, a program of its own (see its doc).
// titanium starts it (Super+L, or after power(lock_after = …) idle), and
// starts it again if it ends any way but unlocking: river keeps the
// session locked when a locker dies, and someone has to be there to take
// the password.

var lockRunning sync.Mutex // held while a titanium-lock is running

// lockScreen starts titanium-lock unless one is already running.
func lockScreen() {
	if neverLock {
		return
	}
	if !lockRunning.TryLock() {
		return
	}
	screenLocked.Store(true) // the wallpaper stops behind the lock
	go func() {
		defer lockRunning.Unlock()
		defer screenLocked.Store(false)
		for tries := 0; tries < 5; tries++ {
			err := exec.Command("titanium-lock").Run()
			if err == nil {
				return // unlocked
			}
			if ee, ok := err.(*exec.ExitError); ok && ee.ExitCode() == 2 {
				return // river wouldn't lock: another locker has the screen
			}
			log.Printf("titanium-lock ended while locked (%v); starting it again", err)
			time.Sleep(time.Second)
		}
		log.Print("titanium-lock keeps failing; the screen stays locked. Unlock from another console with: pkill -x river")
	}()
}

// neverLock is set on the live image, whose person has no password: a
// locked screen there could never be unlocked. (The lid still sleeps.)
var neverLock bool

// lockWhenIdle asks river to say when the seat has been idle for the
// configured time, and locks then.
func (t *Titanium) lockWhenIdle(n *wp.IdleNotifier, seat *wl.Seat) {
	if t.lockIdle != nil {
		t.lockIdle.Destroy()
		t.lockIdle = nil
	}
	d, err := time.ParseDuration(t.cfg.LockAfter)
	if err != nil || d <= 0 {
		return // never by itself
	}
	idle, err := n.GetIdleNotification(uint32(d.Milliseconds()), seat)
	if err != nil {
		log.Print(err)
		return
	}
	idle.SetIdledHandler(func(wp.IdleNotificationIdledEvent) { lockScreen() })
	t.lockIdle = idle
}

// relock starts the idle lock over with the current lock_after (Settings).
func (t *Titanium) relock() {
	if t.idle != nil && t.wlSeat != nil {
		t.lockWhenIdle(t.idle, t.wlSeat)
	}
}
