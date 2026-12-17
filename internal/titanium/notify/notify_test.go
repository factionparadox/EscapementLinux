package notify

import (
	"testing"
	"time"

	"github.com/godbus/dbus/v5"
)

func TestCenter(t *testing.T) {
	clock := time.Date(2026, 12, 17, 12, 0, 0, 0, time.UTC)
	changes := 0
	c := NewCenter(func() { changes++ })
	c.now = func() time.Time { return clock }

	a := c.Add("Firefox", 0, "Download finished", "<b>report.pdf</b> &amp; more", []string{"default", "Open"}, nil, -1)
	b := c.Add("wind", 0, "Generation 44 failed", "", nil, map[string]dbus.Variant{"urgency": dbus.MakeVariant(byte(Critical))}, -1)
	if a != 1 || b != 2 || changes != 2 {
		t.Fatalf("ids %d %d, changes %d", a, b, changes)
	}
	s := c.Showing()
	if s[0].ID != b || s[1].Body != "report.pdf & more" || !s[1].HasAction("default") {
		t.Errorf("showing: %+v", s)
	}

	// Replacing keeps the ID and the place.
	if id := c.Add("Firefox", a, "Download finished (2)", "", nil, nil, -1); id != a || len(c.Showing()) != 2 {
		t.Errorf("replace gave %d", id)
	}

	// Six seconds on, the normal one has gone; the critical one stays.
	clock = clock.Add(DefaultTimeout)
	if next := c.Expire(); !next.IsZero() {
		t.Errorf("next expiry %v, want none", next)
	}
	if s := c.Showing(); len(s) != 1 || s[0].ID != b {
		t.Errorf("after expiry: %+v", s)
	}
	c.Invoke(b, "default")
	if len(c.Showing()) != 0 {
		t.Error("invoking didn't close it")
	}
}
