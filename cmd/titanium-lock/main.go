// titanium-lock is Titanium's lock screen (the Lock board).
//
// It locks with ext-session-lock: once river says the session is locked,
// nothing but this program's lock surface is shown or gets input, and if
// this program dies without unlocking, river keeps the session locked
// (titanium starts the lock again; nothing is ever shown unlocked). It is
// a program of its own, not part of titanium, so a fault in the window
// manager can't open the lock, and a fault here can't take the desktop
// down with it.
//
// The password is checked by PAM's unix_chkpwd, the small setuid helper
// made for exactly this: it reads the password on its input and answers
// with its exit status, so titanium-lock never sees a password hash.
//
// It exits 0 once unlocked, and 2 if river wouldn't lock (another locker
// has the screen); anything else means it failed while locked.
package main

import (
	"bytes"
	"log"
	"os"
	"os/exec"
	"os/user"
	"strings"
	"time"
	"unicode/utf8"

	"golang.org/x/sys/unix"

	"github.com/factionparadox/EscapementLinux/internal/titanium/companion"
	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
	"github.com/factionparadox/EscapementLinux/internal/titanium/portal"
	"github.com/factionparadox/EscapementLinux/internal/titanium/shm"
	"github.com/factionparadox/EscapementLinux/internal/titanium/sysinfo"
	"github.com/factionparadox/EscapementLinux/internal/titanium/wl"
	"github.com/factionparadox/EscapementLinux/internal/titanium/wp"
	"github.com/factionparadox/EscapementLinux/internal/titanium/xkb"
)

// locker is the lock's whole state.
type locker struct {
	display    *wl.Display
	compositor *wl.Compositor
	shm        *wl.Shm
	output     *wl.Output
	manager    *wp.SessionLockManager
	viewporter *wp.Viewporter
	fractional *wp.FractionalScaleManager

	lock     *wp.SessionLock
	surf     *wl.Surface
	lockSurf *wp.SessionLockSurface
	viewport *wp.Viewport
	w, h     int     // the lock surface's size in points, from configure
	scale    float64 // from fractional scale
	buf      *wl.Buffer

	fonts    *draw.Fonts
	keymap   *xkb.Keymap
	mods     uint32
	password []byte // what's been typed; wiped after each try
	message  string
	user     string
	pet      companion.State

	locked, done bool
	refused      bool // river wouldn't lock (exit 2)
}

func main() {
	log.SetFlags(0)
	log.SetPrefix("titanium-lock: ")

	l := &locker{scale: 1}
	u, err := user.Current()
	if err != nil {
		log.Fatal(err)
	}
	l.user = u.Username
	if l.fonts, err = draw.LoadFonts(); err != nil {
		log.Fatal(err)
	}
	portal.Apply()              // light or dark, as the desktop is
	l.pet, _ = companion.Load() // asleep on the lock screen, if there is one

	if l.display, err = wl.Connect(""); err != nil {
		log.Fatal(err)
	}
	l.display.SetErrorHandler(func(e wl.DisplayErrorEvent) {
		log.Fatalf("river refused a request: %T#%d, error %d: %s", e.ObjectId, e.ObjectId.ID(), e.Code, e.Message)
	})
	l.bind()
	if l.manager == nil || l.output == nil {
		log.Fatal("river has no ext-session-lock, or no screen")
	}

	// Lock, and give the screen its lock surface straight away (the
	// protocol wants one per screen before it shows anything).
	if l.lock, err = l.manager.Lock(); err != nil {
		log.Fatal(err)
	}
	l.lock.SetLockedHandler(func(wp.SessionLockLockedEvent) { l.locked = true })
	l.lock.SetFinishedHandler(func(wp.SessionLockFinishedEvent) {
		if !l.locked {
			l.refused = true // never locked: another locker has it
		}
		l.done = true
	})
	l.surf, _ = l.compositor.CreateSurface()
	if l.viewporter != nil {
		l.viewport, _ = l.viewporter.GetViewport(l.surf)
	}
	if l.fractional != nil {
		if fs, err := l.fractional.GetFractionalScale(l.surf); err == nil {
			fs.SetPreferredScaleHandler(func(e wp.FractionalScalePreferredScaleEvent) {
				l.scale = float64(e.Scale) / 120
				l.draw()
			})
		}
	}
	if l.lockSurf, err = l.lock.GetLockSurface(l.surf, l.output); err != nil {
		log.Fatal(err)
	}
	l.lockSurf.SetConfigureHandler(func(e wp.SessionLockSurfaceConfigureEvent) {
		l.lockSurf.AckConfigure(e.Serial)
		l.w, l.h = int(e.Width), int(e.Height)
		l.draw()
	})

	l.run()
	if l.refused {
		os.Exit(2)
	}
}

// bind finds the globals the lock needs.
func (l *locker) bind() {
	reg, err := l.display.GetRegistry()
	if err != nil {
		log.Fatal(err)
	}
	ctx := l.display.Context()
	reg.SetGlobalHandler(func(e wl.RegistryGlobalEvent) {
		switch e.Interface {
		case "wl_compositor":
			l.compositor = wl.NewCompositor(ctx)
			reg.Bind(e.Name, e.Interface, min(e.Version, 4), l.compositor)
		case "wl_shm":
			l.shm = wl.NewShm(ctx)
			reg.Bind(e.Name, e.Interface, 1, l.shm)
			shm.Watch(l.shm) // which pixel layouts it takes (shm.Show)
		case "wl_output":
			if l.output == nil { // one screen
				l.output = wl.NewOutput(ctx)
				reg.Bind(e.Name, e.Interface, min(e.Version, 4), l.output)
			}
		case "wl_seat":
			seat := wl.NewSeat(ctx)
			reg.Bind(e.Name, e.Interface, min(e.Version, 5), seat)
			l.watchSeat(seat)
		case "ext_session_lock_manager_v1":
			l.manager = wp.NewSessionLockManager(ctx)
			reg.Bind(e.Name, e.Interface, 1, l.manager)
		case "wp_viewporter":
			l.viewporter = wp.NewViewporter(ctx)
			reg.Bind(e.Name, e.Interface, 1, l.viewporter)
		case "wp_fractional_scale_manager_v1":
			l.fractional = wp.NewFractionalScaleManager(ctx)
			reg.Bind(e.Name, e.Interface, 1, l.fractional)
		}
	})
	if err := l.display.RoundTrip(); err != nil {
		log.Fatal(err)
	}
}

// watchSeat listens to the keyboard once the seat has one.
func (l *locker) watchSeat(seat *wl.Seat) {
	listening := false
	seat.SetCapabilitiesHandler(func(e wl.SeatCapabilitiesEvent) {
		if e.Capabilities&2 == 0 || listening {
			return
		}
		listening = true
		kb, err := seat.GetKeyboard()
		if err != nil {
			return
		}
		kb.SetKeymapHandler(func(e wl.KeyboardKeymapEvent) {
			defer unix.Close(e.Fd)
			mem, err := unix.Mmap(e.Fd, 0, int(e.Size), unix.PROT_READ, unix.MAP_PRIVATE)
			if err != nil {
				return
			}
			if km, err := xkb.Parse(strings.TrimRight(string(mem), "\x00")); err == nil {
				l.keymap = km
			}
			unix.Munmap(mem)
		})
		kb.SetModifiersHandler(func(e wl.KeyboardModifiersEvent) {
			l.mods = e.ModsDepressed | e.ModsLatched | e.ModsLocked
		})
		kb.SetKeyHandler(func(e wl.KeyboardKeyEvent) {
			if e.State == 1 && l.keymap != nil {
				l.key(e.Key)
			}
		})
	})
}

// Keysyms the lock acts on.
const (
	symBackSpace = 0xff08
	symReturn    = 0xff0d
	symEscape    = 0xff1b
	symKPEnter   = 0xff8d
)

// maxPassword is as long as a typed password may get; past it, keys are
// ignored (unix_chkpwd's own limit is 512).
const maxPassword = 256

// key handles a key pressed on the lock screen.
func (l *locker) key(key uint32) {
	switch l.keymap.Sym(key, l.mods) {
	case symReturn, symKPEnter:
		l.tryPassword()
		return
	case symEscape:
		l.wipe()
	case symBackSpace:
		if len(l.password) > 0 {
			_, n := utf8.DecodeLastRune(l.password)
			for i := len(l.password) - n; i < len(l.password); i++ {
				l.password[i] = 0
			}
			l.password = l.password[:len(l.password)-n]
		}
	default:
		if r := l.keymap.Rune(key, l.mods); r != 0 && len(l.password) < maxPassword {
			l.password = utf8.AppendRune(l.password, r)
			l.message = ""
		}
	}
	l.draw()
}

// tryPassword checks the password with unix_chkpwd and unlocks if it's
// right. The screen says "Checking…" first, since a wrong password makes
// the helper wait a moment before answering (to slow down guessing).
func (l *locker) tryPassword() {
	if len(l.password) == 0 {
		return
	}
	l.message = "Checking…"
	l.draw()
	cmd := exec.Command("unix_chkpwd", l.user, "nullok")
	in := append(append([]byte(nil), l.password...), 0)
	cmd.Stdin = bytes.NewReader(in)
	err := cmd.Run()
	for i := range in {
		in[i] = 0
	}
	l.wipe()
	if err == nil {
		l.lock.UnlockAndDestroy()
		l.display.RoundTrip()
		l.done = true
		return
	}
	l.message = "That isn't the password."
	l.draw()
}

// wipe clears what's been typed, overwriting it first.
func (l *locker) wipe() {
	for i := range l.password {
		l.password[i] = 0
	}
	l.password = l.password[:0]
}

// draw draws the lock screen on its surface.
func (l *locker) draw() {
	if l.w == 0 || l.shm == nil {
		return
	}
	now := time.Now()
	st := draw.LockState{
		Time: now.Format("15:04"), Date: now.Format("Monday 2 January"),
		User: l.user, Typed: utf8.RuneCount(l.password), Message: l.message,
		Battery: sysinfo.Battery(), Network: sysinfo.Network(), Generation: sysinfo.Generation(),
	}
	if l.pet.Form != "" {
		st.Pet, st.PetName = l.pet.Form, l.pet.Name()
	}
	c := draw.Lock(l.w, l.h, l.scale, l.fonts, st)
	if buf := shm.Show(l.shm, l.surf, l.viewport, c, func() {}); buf != nil {
		l.buf = buf
	}
}

// run dispatches until unlocked, redrawing on the minute for the clock.
func (l *locker) run() {
	ctx := l.display.Context()
	fd := ctx.Fd()
	shown := time.Now().Truncate(time.Minute)
	for !l.done {
		if m := time.Now().Truncate(time.Minute); m.After(shown) {
			shown = m
			l.draw()
		}
		fds := []unix.PollFd{{Fd: int32(fd), Events: unix.POLLIN}}
		n, err := unix.Poll(fds, int(time.Until(shown.Add(time.Minute)).Milliseconds())+1)
		if err != nil && err != unix.EINTR {
			log.Fatal(err)
		}
		if n > 0 {
			if err := ctx.Dispatch(); err != nil {
				log.Fatal(err)
			}
		}
	}
}
