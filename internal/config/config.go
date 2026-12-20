// Package config reads an Escapement system's config.star into plain Go
// values.
//
// config.star is a Starlark program. Running it calls a fixed set of
// functions (system, user, packages, service, …) that each record one part
// of the system; when the program finishes, those records are the Config.
// Starlark can't read files, use the network or run commands, so loading a
// config can never do anything except describe a system.
//
// Files:
//
//	config.go  the Config types: what a system is made of
//	load.go    running config.star and the functions it can call
//	check.go   rules a config must follow beyond its types
package config

import "strings"

// Config is a whole system, as described by config.star.
type Config struct {
	System    System
	Users     []User
	Storage   Storage
	Power     Power
	Desktop   Desktop
	Companion Companion
	Network   Network

	// Packages are names of packages to put in the generation's profile,
	// in the order they were listed. Duplicates are removed when loading.
	Packages []string

	// Carry are packages that go into the store but not the profile. Only a
	// live image uses it: the installer copies them from the stick's store,
	// so an install that adds them (a laptop's audio firmware, say) still
	// needs no network.
	Carry []string

	// Use holds the USE flags (optional build features) config.star turned
	// on or off with use(…): under "" for every package, under a package's
	// name for that package alone. "-x" turns x off again.
	Use map[string][]string

	// Services are long-running programs the init starts and supervises.
	Services []Service

	// Timers are scheduled jobs, written out as cron entries.
	Timers []Timer

	// Lines records where each once-only section (system, power, desktop,
	// companion, storage) was called in config.star, so a problem found
	// after loading can still point at the right line.
	Lines map[string]string
}

// at returns "file:line: " for a section, or "" if it was never called
// (its defaults were used), for the start of an error message.
func (c *Config) at(section string) string {
	if l, ok := c.Lines[section]; ok {
		return l + ": "
	}
	return ""
}

// System is machine-wide identity: name, clock, language and keys.
type System struct {
	Hostname string // one DNS label, e.g. "engine"
	Timezone string // an IANA zone, e.g. "Europe/London"
	Keyboard string // console/XKB layout, e.g. "gb"
	Locale   string // e.g. "en_GB.UTF-8"
	// Live marks the live image's system: it boots from the image with
	// no pool, starts the installer on the first console instead of a
	// login prompt, and needs no user() (nobody logs in to it).
	Live bool
	// SystemdFree leaves out every package needing systemd's code: its
	// library (systemd-libs), the stand-in for its commands
	// (systemd-compat), and whatever needs those, however indirectly
	// (recipe.Set.WithoutSystemd). Off, they come along when a package
	// needs them, and no systemd ever runs either way.
	SystemdFree bool
}

// User is a person who logs in. System accounts (root, daemons) are not
// declared in config.star; the generation builder adds those itself.
type User struct {
	Name     string   // login name, e.g. "ada"
	FullName string   // shown in the lock screen and passwd's GECOS field
	Groups   []string // extra groups, e.g. wheel for doas
	// PasswordHash is a crypt(3) hash ($6$… for SHA-512). "!" locks the
	// account; an empty hash is refused, so no account is ever passwordless
	// by accident.
	PasswordHash string
	Shell        string // login shell; defaults to /bin/sh
	// UID is the numeric user ID. If 0, users are numbered from 1000 in the
	// order they appear in config.star. Give one explicitly if you ever
	// reorder or remove users, so nobody's files change owner.
	UID int
	// Line is where user() was called in config.star, for error messages.
	Line string
}

// Storage describes the ZFS pool the system lives on.
type Storage struct {
	Pool      string // always "rpool" from the installer
	Encrypted bool
	Swap      string // size, e.g. "32G", set at install; "none" for no swap
	// Caches are binary caches to fetch prebuilt packages from before
	// building them, e.g. "https://github.com/me/cache/releases/download/v1",
	// or a folder ("/run/media/me/Backup/cache").
	Caches []string
	// Archive is a folder (an external drive's, usually) where every
	// package each generation uses, and the config and recipes it was made
	// from, are kept: wind switch adds to it, and any generation can be
	// rebuilt from it alone, years later, whatever has gone from the
	// internet by then. "" keeps none. It's a cache too, looked in first.
	Archive string
}

// Power is how the laptop saves battery.
type Power struct {
	Saving   bool   // prefer the efficiency cores
	DimAfter string // idle time before dimming, e.g. "5m"; "" never dims
	Lid      string // what closing the lid does: "sleep", "hibernate" or "nothing"
	// LockAfter is idle time before Titanium locks the screen, e.g.
	// "10m"; "" never locks by itself (Super+L still does).
	LockAfter string
}

// Desktop is Titanium's settings, read by the window manager at start.
type Desktop struct {
	Compositor string // "river"
	Plane      Plane
	Look       Look
	// Scale is the screen's scale (2 draws everything twice as large, in
	// as many more pixels); 0 means Titanium chooses it from the screen.
	Scale float64
}

// Plane is the scrollable grid windows sit on.
type Plane struct {
	RowWidth    int  // cells new windows fill along a row before the next (the plane itself has no edge)
	Gap         int  // pixels between cells
	CentreFocus bool // keep the focused window centred as you move
	// Ranks and Columns name the plane's rows and columns, from the first:
	// a rank for a project, a column for a part of it. "" leaves one
	// unnamed.
	Ranks, Columns []string
}

// Look is colour and mode.
type Look struct {
	Mode   string // "light" or "dark"
	Accent string // hex colour, e.g. "#E2231A"
	// Wallpaper is what lies under the plane: "movement" (the inside of a
	// watch, drawn by Titanium), "plain" (the titanium grey alone), or a
	// picture's path (PNG or JPEG), filled to the screen.
	Wallpaper string
	// Motion lets the movement run: the balance swinging, a beat a second.
	// Off, it stands still.
	Motion bool
}

// Companion is the desktop creature and its voice.
type Companion struct {
	Enable bool
	// Model is the voice's package name, or "" for a companion that
	// doesn't talk.
	Model string
	// Load is when the voice's model is in memory: "on_demand" (only while
	// talking) or "always". It is spelled `loading` in config.star because
	// `load` is a reserved word in Starlark.
	Load        string
	UnloadAfter string // idle time before unloading the voice, e.g. "5m"
	Diary       bool   // keep the companion's diary of the system's life
}

// Restart policies for services, matching systemd's names so units
// converted from elsewhere keep their meaning.
const (
	RestartNo        = "no"
	RestartOnFailure = "on-failure"
	RestartAlways    = "always"
)

// Service is a long-running program, started at boot and watched by the
// init, which restarts it according to Restart.
type Service struct {
	Name    string   // also the rc script's file name
	Command []string // program and arguments; run directly, not via a shell
	User    string   // account to run as; "" means root
	Restart string   // RestartNo, RestartOnFailure or RestartAlways
	// RestartDelay is how long to wait before restarting, e.g. "1s".
	RestartDelay string
	// After names services that must be started first.
	After []string
	// Env is extra environment, as NAME=value strings, sorted.
	Env []string
	// Unit, instead of Command, names a systemd unit file a package ships
	// ("supergfxd.service"): wind writes the service's rc script from it
	// (internal/generation/units.go). Settings given here win over the
	// unit's; Restart and RestartDelay are "" until one of them sets them.
	Unit string
	Line string // where service() was called, for error messages
}

// Timer is a job run on a schedule, written out as a crontab line.
type Timer struct {
	Name string
	// Schedule is either a word (hourly, daily, weekly, monthly, reboot) or
	// a five-field cron expression, e.g. "30 3 * * *".
	Schedule string
	Command  []string
	User     string // "" means root
	Line     string
}

// UseFor is the USE flags on for one package: the ones turned on for every
// package, then that package's own, with "-x" turning x off again.
// Recipes ignore flags they don't list, so this can be generous.
func (c *Config) UseFor(pkg string) []string {
	on := map[string]bool{}
	var order []string
	for _, list := range [][]string{c.Use[""], c.Use[pkg]} {
		for _, f := range list {
			if strings.HasPrefix(f, "-") {
				delete(on, f[1:])
				continue
			}
			if !on[f] {
				order = append(order, f)
			}
			on[f] = true
		}
	}
	var out []string
	for _, f := range order {
		if on[f] {
			out = append(out, f)
		}
	}
	return out
}

// Network is how the system gets online. Both are on unless network()
// turns one off.
type Network struct {
	// Wifi runs iwd, which finds and joins wireless networks (iwctl, or
	// Titanium's settings, tell it which) and gets an address on them.
	Wifi bool
	// Wired runs dhcpcd for every wired interface (not the wireless ones,
	// which are iwd's), when Manager is "iwd".
	Wired bool
	// Manager is what runs the network:
	//
	//   "networkmanager"  NetworkManager, with iwd underneath for Wi-Fi. It
	//                     gets addresses on cables and Wi-Fi itself, and VPNs
	//                     go through it (Proton VPN's app needs it). The
	//                     default on an installed system.
	//   "iwd"             iwd for Wi-Fi and dhcpcd for cables, nothing else:
	//                     the live image's, where the installer drives iwd.
	//
	// "" means the default for the system: iwd on the live image,
	// NetworkManager otherwise (see NetworkManager).
	Manager string
}

// NetworkManager is the network's manager in effect: network(manager =
// …), or the system's default.
func (c *Config) NetworkManager() string {
	switch {
	case c.Network.Manager != "":
		return c.Network.Manager
	case c.System.Live:
		return "iwd"
	}
	return "networkmanager"
}

// desktopServices are what the desktop needs running: seatd, which gives
// the person's session (river, and so Titanium) the screen, keyboard and
// mouse without root, for members of the seat group. The live image has
// it too: it starts into the desktop.
func (c *Config) desktopServices() []Service {
	if c.Desktop.Compositor == "" {
		return nil
	}
	for _, s := range c.Services {
		if s.Name == "seatd" {
			return nil // config.star's own replaces it
		}
	}
	return []Service{{Name: "seatd", Command: []string{"/usr/bin/seatd", "-g", "seat"},
		Restart: RestartAlways, RestartDelay: "2s", Line: "desktop()"}}
}

// networkServices are the services network() comes to: the system message
// bus (iwd talks to its clients over it), iwd and dhcpcd. A service of
// the same name in config.star replaces the built-in one.
func (c *Config) networkServices() []Service {
	if !c.Network.Wifi && !c.Network.Wired {
		return nil
	}
	have := map[string]bool{}
	for _, s := range c.Services {
		have[s.Name] = true
	}
	var out []Service
	add := func(s Service) {
		if !have[s.Name] {
			s.Restart, s.RestartDelay, s.Line = RestartAlways, "2s", "network()"
			out = append(out, s)
		}
	}
	if c.NetworkManager() == "networkmanager" {
		// NetworkManager does both, with iwd driving the Wi-Fi card for
		// it (iwd's own address-getting stays off; see render.go).
		add(Service{Name: "dbus", Command: []string{"/usr/bin/sh", "-c",
			"mkdir -p /run/dbus /var/lib/dbus && dbus-uuidgen --ensure && exec dbus-daemon --system --nofork --nopidfile"}})
		if c.Network.Wifi {
			add(Service{Name: "iwd", Command: []string{"/usr/lib/iwd/iwd"}, After: []string{"dbus"}})
		}
		after := []string{"dbus"}
		if c.Network.Wifi {
			after = append(after, "iwd")
		}
		add(Service{Name: "networkmanager", Command: []string{"/usr/bin/NetworkManager", "--no-daemon"}, After: after})
		return out
	}
	if c.Network.Wifi {
		add(Service{Name: "dbus", Command: []string{"/usr/bin/sh", "-c",
			// /run/dbus is in RAM, so it is made each boot; the machine ID
			// is made once, in /var, which every generation shares.
			"mkdir -p /run/dbus /var/lib/dbus && dbus-uuidgen --ensure && exec dbus-daemon --system --nofork --nopidfile"}})
		add(Service{Name: "iwd", Command: []string{"/usr/lib/iwd/iwd"}, After: []string{"dbus"}})
	}
	if c.Network.Wired {
		// -B stays in the foreground, to be supervised; wl* are the
		// wireless interfaces, iwd's.
		add(Service{Name: "dhcpcd", Command: []string{"/usr/bin/dhcpcd", "-B", "-q", "--denyinterfaces", "wl*"}})
	}
	return out
}
