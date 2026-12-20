package main

import (
	"reflect"
	"testing"

	"github.com/factionparadox/EscapementLinux/internal/config"
)

// Settings reads config.star's values, shows hand-written ones as the
// nearest choice, and gives wind set exactly what changed.
func TestSettingsFromConfig(t *testing.T) {
	p := newSettings()
	c, err := config.LoadSource("config.star", []byte(`system(hostname = "x", timezone = "UTC", keyboard = "us")
user("x", password_hash = "!")
power(lock_after = "7m", lid = "hibernate")
desktop(scale = 1.5, plane = plane(row_width = 4, gap = 40))
companion(enable = True, model = "companion-8b")
`))
	if err != nil {
		t.Fatal(err)
	}
	p.readConfig(c)
	got := map[string]string{}
	for _, s := range p.list {
		got[s.key] = s.values[s.saved]
		s.now = s.saved
	}
	want := map[string]string{
		"desktop.scale": "1.5", "plane.row_width": "4", "plane.gap": "40",
		"plane.centre_focus": "False", "power.lock_after": "5m", // 7m: nearest is 5m
		"power.lid": "hibernate", "companion.enable": "True",
		"companion.model": "companion-8b", "companion.loading": "on_demand",
		"companion.unload_after": "5m",
		"look.mode":              "light", "power.dim_after": "5m", "power.saving": "True", // defaults
		"system.systemd_free": "False",
		"look.wallpaper":      "movement", "look.motion": "True",
	}
	if !reflect.DeepEqual(got, want) {
		t.Errorf("read\n%v\nwant\n%v", got, want)
	}
	if n := len(p.pending()); n != 0 {
		t.Errorf("%d pending before any change", n)
	}
	for _, s := range p.list {
		if s.key == "power.lock_after" {
			s.now = 0 // Never
		}
	}
	if got := p.pending(); !reflect.DeepEqual(got, []string{"power.lock_after="}) {
		t.Errorf("pending %q", got)
	}
}

// A picture named in config.star is offered as a third wallpaper, by its
// path, so choosing it again writes the same path back.
func TestSettingsOwnPicture(t *testing.T) {
	p := newSettings()
	c, err := config.LoadSource("config.star", []byte(`system(hostname = "x", timezone = "UTC", keyboard = "us")
user("x", password_hash = "!")
desktop(look = look(wallpaper = "~/Pictures/sea.jpg", motion = False))
`))
	if err != nil {
		t.Fatal(err)
	}
	p.readConfig(c)
	for _, s := range p.list {
		switch s.key {
		case "look.wallpaper":
			if len(s.names) != 3 || s.values[s.saved] != "~/Pictures/sea.jpg" {
				t.Errorf("wallpaper %q %q at %d", s.names, s.values, s.saved)
			}
		case "look.motion":
			if s.values[s.saved] != "False" {
				t.Errorf("motion %q", s.values[s.saved])
			}
		}
	}
	// Read again with the default: the picture's gone from the choices.
	p.readConfig(nil)
	for _, s := range p.list {
		if s.key == "look.wallpaper" && len(s.values) != 2 {
			t.Errorf("after default: %q", s.values)
		}
	}
}
