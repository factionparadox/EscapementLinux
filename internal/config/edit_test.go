package config

import (
	"strings"
	"testing"
)

// The config as the installer writes it, with a comment the person added.
const installed = `system(hostname = "engine", timezone = "Europe/London", keyboard = "gb")
user("ada", password_hash = "!")

power(
    saving = True,
    dim_after = "5m",
    lid = "sleep",
)

# my desktop
desktop(
    compositor = "river",
    plane = plane(row_width = 5, gap = 40, centre_focus = False),
    look = look(mode = "light", accent = "#E2231A"),
)

companion(
    enable = True,
    model = "companion-3b",
    loading = "on_demand",
    unload_after = "5m",
    diary = True,
)
`

func set(t *testing.T, src string, args ...string) string {
	t.Helper()
	var ss []Setting
	for _, a := range args {
		s, err := ParseSetting(a)
		if err != nil {
			t.Fatal(err)
		}
		ss = append(ss, s)
	}
	out, err := Set("config.star", []byte(src), ss)
	if err != nil {
		t.Fatal(err)
	}
	// Whatever Set makes must still be a config wind accepts.
	if _, err := LoadSource("config.star", out); err != nil {
		t.Fatalf("result doesn't load: %v\n%s", err, out)
	}
	return string(out)
}

func TestSetReplacesAndAdds(t *testing.T) {
	out := set(t, installed,
		"plane.row_width=7",
		"plane.centre_focus=True",
		"companion.model=None",
		"power.lock_after=15m", // not there yet: added on its own line
		"desktop.scale=1.5",
	)
	for _, want := range []string{
		"plane = plane(row_width = 7, gap = 40, centre_focus = True),",
		"    model = None,\n",
		"    lid = \"sleep\",\n    lock_after = \"15m\",\n)",
		"    look = look(mode = \"light\", accent = \"#E2231A\"),\n    scale = 1.5,\n)",
		"# my desktop\n", // the person's comment survives
	} {
		if !strings.Contains(out, want) {
			t.Errorf("missing %q in:\n%s", want, out)
		}
	}
	c, _ := LoadSource("config.star", []byte(out))
	if c.Desktop.Scale != 1.5 || c.Desktop.Plane.RowWidth != 7 || c.Power.LockAfter != "15m" || c.Companion.Model != "" {
		t.Errorf("loaded %+v %+v %+v", c.Desktop, c.Power, c.Companion)
	}
}

func TestSetAddsMissingCalls(t *testing.T) {
	src := "system(hostname = \"dev\", timezone = \"Europe/London\", keyboard = \"gb\")\nuser(\"ada\", password_hash = \"!\")\n"
	out := set(t, src, "plane.row_width=3", "power.lock_after=", "desktop.scale=auto")
	c, err := LoadSource("config.star", []byte(out))
	if err != nil {
		t.Fatal(err)
	}
	if c.Desktop.Plane.RowWidth != 3 || c.Power.LockAfter != "" || c.Desktop.Scale != 0 {
		t.Errorf("got %+v %+v\n%s", c.Desktop, c.Power, out)
	}
}

func TestSetRefusesCode(t *testing.T) {
	// A value is always one plain value: anything else is quoted as text,
	// which the config's own checks then refuse.
	s, err := ParseSetting(`power.lid=sleep") ; system(hostname = "x`)
	if err != nil {
		t.Fatal(err)
	}
	out, err := Set("config.star", []byte(installed), []Setting{s})
	if err != nil {
		t.Fatal(err)
	}
	if !strings.Contains(string(out), `lid = "sleep\") ; system(hostname = \"x"`) {
		t.Errorf("not quoted:\n%s", out)
	}
	if _, err := LoadSource("config.star", out); err == nil {
		t.Error("a nonsense lid was accepted")
	}
	if _, err := ParseSetting("users.name=x"); err == nil {
		t.Error("users.name accepted")
	}
}

// A password change touches only that person's password_hash.
func TestSetPassword(t *testing.T) {
	src := []byte(`# people
user("stephen", password_hash = "$6$old", groups = ["wheel"])  # me
user("guest", password_hash = "$6$guest")
`)
	out, err := SetPassword("config.star", src, "stephen", "$6$new")
	if err != nil {
		t.Fatal(err)
	}
	want := `# people
user("stephen", password_hash = "$6$new", groups = ["wheel"])  # me
user("guest", password_hash = "$6$guest")
`
	if string(out) != want {
		t.Fatalf("got\n%s", out)
	}
	if _, err := SetPassword("config.star", src, "nobody", "$6$x"); err == nil {
		t.Fatal("set a password for someone not in the config")
	}
}

// Named ranks and columns load, and Settings changing row_width leaves them
// alone.
func TestPlaneNames(t *testing.T) {
	src := strings.Replace(installed, "plane(row_width = 5, gap = 40, centre_focus = False)",
		`plane(row_width = 5, gap = 40, centre_focus = False, ranks = ["Escapement", "Writing"], columns = ["Code", "", "Docs"])`, 1)
	out := set(t, src, "plane.row_width=4")
	c, err := LoadSource("config.star", []byte(out))
	if err != nil {
		t.Fatal(err)
	}
	p := c.Desktop.Plane
	if p.RowWidth != 4 || strings.Join(p.Ranks, ",") != "Escapement,Writing" || strings.Join(p.Columns, ",") != "Code,,Docs" {
		t.Errorf("plane %+v from:\n%s", p, out)
	}
	bad := strings.Replace(installed, "centre_focus = False)", "centre_focus = False, ranks = [1])", 1)
	if _, err := LoadSource("config.star", []byte(bad)); err == nil || !strings.Contains(err.Error(), "ranks") {
		t.Errorf("a number as a rank name: %v", err)
	}
}

// The wallpaper and its motion can be set, a picture by its path.
func TestSetWallpaper(t *testing.T) {
	out := set(t, installed, "look.wallpaper=~/Pictures/sea.jpg", "look.motion=False")
	c, _ := LoadSource("config.star", []byte(out))
	if c.Desktop.Look.Wallpaper != "~/Pictures/sea.jpg" || c.Desktop.Look.Motion {
		t.Errorf("loaded %+v from:\n%s", c.Desktop.Look, out)
	}
	c, _ = LoadSource("config.star", []byte(installed))
	if c.Desktop.Look.Wallpaper != "movement" || !c.Desktop.Look.Motion {
		t.Errorf("defaults %+v", c.Desktop.Look)
	}
}

// The systemd switch can be set, and read back.
func TestSetSystemdFree(t *testing.T) {
	out := set(t, installed, "system.systemd_free=True")
	c, err := LoadSource("config.star", []byte(out))
	if err != nil || !c.System.SystemdFree {
		t.Errorf("loaded %+v (%v) from:\n%s", c.System, err, out)
	}
}
