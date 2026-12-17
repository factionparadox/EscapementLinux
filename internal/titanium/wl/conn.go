// Package wl is Titanium's Wayland client: the connection to the
// compositor (this file and wire.go) and the generated protocol code for
// the core protocol (client.go) that the other generated packages build on.
//
// The generated code and the small helpers in common.go and util.go come
// from go-wayland (github.com/rajveermalviya/go-wayland, BSD-2-Clause, see
// LICENSE). The connection here is Escapement's own: it reads through a
// buffer, so a message split across reads is put back together, keeps file
// descriptors passed alongside messages in order, and lets objects the
// compositor creates itself (river's windows, outputs and seats) be
// registered under the IDs the compositor chose for them.
package wl

import (
	"errors"
	"fmt"
	"net"
	"os"
	"path/filepath"

	"golang.org/x/sys/unix"
)

// Context is one connection to a Wayland compositor and the objects on it.
// It isn't safe for use from more than one goroutine: Titanium runs its
// whole Wayland side on one.
type Context struct {
	conn    *net.UnixConn
	objects map[uint32]Proxy
	nextID  uint32 // the last ID this client gave out

	buf []byte // bytes read from the socket and not yet dispatched
	fds []int  // file descriptors received and not yet handed to a message
}

// serverIDStart is where the compositor's own object IDs begin; IDs below
// it are the client's to give out (wayland's WL_SERVER_ID_START).
const serverIDStart = 0xff000000

// Connect opens the compositor's socket: addr if given, otherwise
// $WAYLAND_DISPLAY (default "wayland-0") in $XDG_RUNTIME_DIR.
func Connect(addr string) (*Display, error) {
	if addr == "" {
		addr = os.Getenv("WAYLAND_DISPLAY")
		if addr == "" {
			addr = "wayland-0"
		}
	}
	if !filepath.IsAbs(addr) {
		dir := os.Getenv("XDG_RUNTIME_DIR")
		if dir == "" {
			return nil, errors.New("XDG_RUNTIME_DIR isn't set, so there's no Wayland socket to find")
		}
		addr = filepath.Join(dir, addr)
	}
	conn, err := net.DialUnix("unix", nil, &net.UnixAddr{Name: addr, Net: "unix"})
	if err != nil {
		return nil, err
	}
	ctx := &Context{conn: conn, objects: map[uint32]Proxy{}}
	d := NewDisplay(ctx) // the display is always object 1
	return d, nil
}

// Register gives a new client-created object the next free ID.
func (ctx *Context) Register(p Proxy) {
	ctx.nextID++
	p.SetID(ctx.nextID)
	p.SetContext(ctx)
	ctx.objects[ctx.nextID] = p
}

// RegisterAs adds an object the compositor created, under the ID it chose.
// Generated code calls it for events that carry a new_id.
func (ctx *Context) RegisterAs(p Proxy, id uint32) {
	p.SetID(id)
	p.SetContext(ctx)
	ctx.objects[id] = p
}

// Unregister forgets an object once it's destroyed.
func (ctx *Context) Unregister(p Proxy) { delete(ctx.objects, p.ID()) }

// GetProxy returns the object with the given ID, or nil.
func (ctx *Context) GetProxy(id uint32) Proxy { return ctx.objects[id] }

// Close closes the connection.
func (ctx *Context) Close() error { return ctx.conn.Close() }

// Fd is the socket's own file descriptor, for waiting on it with poll
// along with other things (timers). It isn't a duplicate (net.Conn's File
// makes one, which closes when the garbage collector frees its File, after
// which poll on it answers at once and never times out): it stays valid as
// long as the connection is open.
func (ctx *Context) Fd() int {
	fd := -1
	if rc, err := ctx.conn.SyscallConn(); err == nil {
		rc.Control(func(f uintptr) { fd = int(f) })
	}
	return fd
}

// Dispatch reads at least one message and hands every complete message
// it has to its object. It blocks until there is something to read.
func (ctx *Context) Dispatch() error {
	if err := ctx.fill(); err != nil {
		return err
	}
	return ctx.dispatchBuffered()
}

// DispatchPending hands on the complete messages already read, without
// reading more.
func (ctx *Context) DispatchPending() error { return ctx.dispatchBuffered() }

// fill reads what the socket has (at least one byte, blocking until there
// is), with any file descriptors sent alongside.
func (ctx *Context) fill() error {
	data := make([]byte, 64*1024)
	oob := make([]byte, unix.CmsgSpace(28*4)) // libwayland sends at most 28 fds at once
	n, oobn, _, _, err := ctx.conn.ReadMsgUnix(data, oob)
	if err != nil {
		return err
	}
	if n == 0 {
		return errors.New("the compositor closed the connection")
	}
	ctx.buf = append(ctx.buf, data[:n]...)
	if oobn > 0 {
		msgs, err := unix.ParseSocketControlMessage(oob[:oobn])
		if err != nil {
			return fmt.Errorf("reading passed file descriptors: %w", err)
		}
		for i := range msgs {
			fds, err := unix.ParseUnixRights(&msgs[i])
			if err == nil {
				ctx.fds = append(ctx.fds, fds...)
			}
		}
	}
	return nil
}

// dispatchBuffered hands on every complete message in the buffer.
func (ctx *Context) dispatchBuffered() error {
	for len(ctx.buf) >= 8 {
		sender := Uint32(ctx.buf[0:4])
		opSize := Uint32(ctx.buf[4:8])
		opcode, size := opSize&0xffff, int(opSize>>16)
		if size < 8 {
			return fmt.Errorf("a message of %d bytes is shorter than its own header", size)
		}
		if len(ctx.buf) < size {
			return nil // the rest of it hasn't arrived yet
		}
		body := make([]byte, size-8)
		copy(body, ctx.buf[8:size])
		ctx.buf = ctx.buf[size:]

		obj, ok := ctx.objects[sender]
		if !ok {
			// An event for an object already destroyed on our side: the
			// protocol allows these in flight, so they're dropped.
			continue
		}
		if debug {
			debugMsg("<-", obj, sender, opcode, size)
		}
		d, ok := obj.(Dispatcher)
		if !ok {
			return fmt.Errorf("object %d can't receive events", sender)
		}
		// A message carries at most one fd in the protocols Titanium uses
		// (keymaps); hand the oldest one over if the message expects it.
		// The generated Dispatch only reads fd for fd-typed arguments.
		fd := -1
		if len(ctx.fds) > 0 && takesFd(obj, opcode) {
			fd, ctx.fds = ctx.fds[0], ctx.fds[1:]
		}
		d.Dispatch(opcode, fd, body)
	}
	return nil
}

// FdEvents is implemented by generated types (in fdevents.go) to say which
// of their events carry a file descriptor, so dispatching hands one over
// only to those.
type FdEvents interface {
	EventTakesFd(opcode uint32) bool
}

func takesFd(obj Proxy, opcode uint32) bool {
	f, ok := obj.(FdEvents)
	return ok && f.EventTakesFd(opcode)
}

// debug, from $TITANIUM_WAYLAND_DEBUG, logs every message both ways (as
// $WAYLAND_DEBUG does for libwayland's clients), for finding which one a
// compositor objects to.
var debug = os.Getenv("TITANIUM_WAYLAND_DEBUG") != ""

func debugMsg(dir string, obj Proxy, id, opcode uint32, n int) {
	fmt.Fprintf(os.Stderr, "wl %s %T#%d.%d (%d bytes)\n", dir, obj, id, opcode, n)
}

// WriteMsg sends a request, with file descriptors in oob if it has any.
func (ctx *Context) WriteMsg(b []byte, oob []byte) error {
	if debug && len(b) >= 8 {
		id := Uint32(b[0:4])
		debugMsg("->", ctx.objects[id], id, Uint32(b[4:8])&0xffff, len(b))
	}
	n, oobn, err := ctx.conn.WriteMsgUnix(b, oob, nil)
	if err != nil {
		return err
	}
	if n != len(b) || oobn != len(oob) {
		return fmt.Errorf("sent %d of %d bytes", n, len(b))
	}
	return nil
}

// RoundTrip sends a sync request and dispatches until the compositor
// answers it, so everything asked before it has been answered too.
func (d *Display) RoundTrip() error {
	cb, err := d.Sync()
	if err != nil {
		return err
	}
	done := false
	cb.SetDoneHandler(func(CallbackDoneEvent) { done = true })
	for !done {
		if err := d.Context().Dispatch(); err != nil {
			return err
		}
	}
	d.Context().Unregister(cb)
	return nil
}

// Object returns the object an event's argument names: nil for a null
// object (ID 0), the known object for an ID already registered, or, for an
// ID the compositor has just chosen (a new_id), a new object made by
// newObj and registered under that ID. tools/wlgen makes the generated
// code use it for every object argument.
func Object[T Proxy](ctx *Context, id uint32, newObj func() T) T {
	var none T
	if id == 0 {
		return none
	}
	if p, ok := ctx.objects[id]; ok {
		if t, ok := p.(T); ok {
			return t
		}
		return none
	}
	t := newObj()
	ctx.RegisterAs(t, id)
	return t
}
