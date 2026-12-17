// Package notify is Titanium's notification service: the desktop's
// org.freedesktop.Notifications on the session bus, which programs call to
// say something ("Download finished", "3 new messages"). It keeps the
// notifications showing, expires them, and tells programs when one is
// closed or its action chosen. Drawing them is cmd/titanium's job; this
// package only keeps the list, so it can be tested without a screen.
package notify

import (
	"html"
	"regexp"
	"sort"
	"strings"
	"sync"
	"time"

	"github.com/godbus/dbus/v5"
)

// Urgency, as the specification numbers it.
const (
	Low      = 0
	Normal   = 1
	Critical = 2 // stays until dismissed
)

// Why a notification closed (the specification's reasons).
const (
	Expired   = 1
	Dismissed = 2
	Closed    = 3 // the program asked
)

// DefaultTimeout is how long a notification shows when the program
// leaves it to the server.
const DefaultTimeout = 6 * time.Second

// Notification is one notification.
type Notification struct {
	ID      uint32
	App     string
	Summary string
	Body    string // markup removed
	Urgency byte
	Actions []Action
	Arrived time.Time
	Expires time.Time // zero: until dismissed
}

// Action is a choice a notification offers; "default" is clicking it.
type Action struct{ Key, Label string }

// Center is the service: the notifications showing, and the bus they came
// over. Its methods are safe to call from any goroutine; D-Bus calls
// arrive on godbus's own.
type Center struct {
	mu      sync.Mutex
	list    []*Notification
	nextID  uint32
	changed func() // called (without the lock) when the list changes
	conn    *dbus.Conn
	now     func() time.Time
}

const (
	busName = "org.freedesktop.Notifications"
	path    = dbus.ObjectPath("/org/freedesktop/Notifications")
)

// NewCenter makes a center; changed is called whenever what's showing
// changes, so the screen can be drawn again.
func NewCenter(changed func()) *Center {
	return &Center{changed: changed, now: time.Now}
}

// Serve claims the notification service on the session bus. It fails if
// another notification daemon has it.
func (c *Center) Serve() error {
	conn, err := dbus.ConnectSessionBus()
	if err != nil {
		return err
	}
	if err := conn.Export(&service{c}, path, busName); err != nil {
		conn.Close()
		return err
	}
	reply, err := conn.RequestName(busName, dbus.NameFlagDoNotQueue)
	if err != nil || reply != dbus.RequestNameReplyPrimaryOwner {
		conn.Close()
		if err == nil {
			err = errAlreadyServed
		}
		return err
	}
	c.conn = conn
	return nil
}

type serveError string

func (e serveError) Error() string { return string(e) }

const errAlreadyServed = serveError("another program is already the notification service")

// Add takes a notification as Notify does, and returns its ID: the one it
// replaces, if replaces names one still showing.
func (c *Center) Add(app string, replaces uint32, summary, body string, actions []string, hints map[string]dbus.Variant, timeout int32) uint32 {
	n := &Notification{App: app, Summary: summary, Body: cleanBody(body), Urgency: Normal, Arrived: c.now()}
	if v, ok := hints["urgency"]; ok {
		if u, ok := v.Value().(byte); ok {
			n.Urgency = u
		}
	}
	for i := 0; i+1 < len(actions); i += 2 {
		n.Actions = append(n.Actions, Action{actions[i], actions[i+1]})
	}
	switch {
	case n.Urgency == Critical || timeout == 0:
		// until dismissed
	case timeout < 0:
		n.Expires = n.Arrived.Add(DefaultTimeout)
	default:
		n.Expires = n.Arrived.Add(time.Duration(timeout) * time.Millisecond)
	}

	c.mu.Lock()
	n.ID = 0
	if replaces != 0 {
		for i, old := range c.list {
			if old.ID == replaces {
				n.ID = replaces
				c.list[i] = n
				break
			}
		}
	}
	if n.ID == 0 {
		c.nextID++
		n.ID = c.nextID
		c.list = append(c.list, n)
	}
	id := n.ID
	c.mu.Unlock()
	c.notifyChanged()
	return id
}

// Showing is what to draw: newest first, critical ones above the rest.
func (c *Center) Showing() []Notification {
	c.mu.Lock()
	defer c.mu.Unlock()
	out := make([]Notification, len(c.list))
	for i, n := range c.list {
		out[len(c.list)-1-i] = *n
	}
	sort.SliceStable(out, func(i, j int) bool {
		return out[i].Urgency == Critical && out[j].Urgency != Critical
	})
	return out
}

// Close removes a notification, telling its program why.
func (c *Center) Close(id uint32, reason uint32) {
	c.mu.Lock()
	found := false
	for i, n := range c.list {
		if n.ID == id {
			c.list = append(c.list[:i], c.list[i+1:]...)
			found = true
			break
		}
	}
	c.mu.Unlock()
	if !found {
		return
	}
	c.signal("NotificationClosed", id, reason)
	c.notifyChanged()
}

// Invoke chooses one of a notification's actions (key "default" is
// clicking it): the program is told, and the notification closes.
func (c *Center) Invoke(id uint32, key string) {
	c.signal("ActionInvoked", id, key)
	c.Close(id, Dismissed)
}

// HasAction reports whether a notification offers an action.
func (n Notification) HasAction(key string) bool {
	for _, a := range n.Actions {
		if a.Key == key {
			return true
		}
	}
	return false
}

// Expire closes the notifications whose time is up, and returns when the
// next one will be (zero if none will).
func (c *Center) Expire() time.Time {
	now := c.now()
	var due []uint32
	var next time.Time
	c.mu.Lock()
	for _, n := range c.list {
		switch {
		case n.Expires.IsZero():
		case !n.Expires.After(now):
			due = append(due, n.ID)
		case next.IsZero() || n.Expires.Before(next):
			next = n.Expires
		}
	}
	c.mu.Unlock()
	for _, id := range due {
		c.Close(id, Expired)
	}
	return next
}

func (c *Center) notifyChanged() {
	if c.changed != nil {
		c.changed()
	}
}

func (c *Center) signal(name string, args ...any) {
	if c.conn != nil {
		c.conn.Emit(path, busName+"."+name, args...)
	}
}

// cleanBody turns a body's markup (the specification allows <b>, <i>,
// <a> and a few more) into plain text, since Titanium sets its own type.
var tag = regexp.MustCompile(`<[^>]*>`)

func cleanBody(s string) string {
	s = tag.ReplaceAllString(s, "")
	return strings.TrimSpace(html.UnescapeString(s))
}

// service is what's exported on the bus: the specification's methods,
// with the exact names and types D-Bus calls them by.
type service struct{ c *Center }

func (s *service) Notify(app string, replaces uint32, icon, summary, body string, actions []string, hints map[string]dbus.Variant, timeout int32) (uint32, *dbus.Error) {
	return s.c.Add(app, replaces, summary, body, actions, hints, timeout), nil
}

func (s *service) CloseNotification(id uint32) *dbus.Error {
	s.c.Close(id, Closed)
	return nil
}

func (s *service) GetCapabilities() ([]string, *dbus.Error) {
	return []string{"body", "actions"}, nil
}

func (s *service) GetServerInformation() (string, string, string, string, *dbus.Error) {
	return "Titanium", "Escapement", "1", "1.2", nil
}
