package config

import (
	"fmt"
	"path/filepath"
	"regexp"
	"strings"

	"github.com/factionparadox/EscapementLinux/internal/install"
)

// check.go holds the rules a config must follow beyond having the right
// types. Every rule here exists so that a mistake is caught by `wind check`
// with a line number, rather than by a generation that won't boot.

var (
	// durationRe matches the simple durations used throughout the config:
	// a whole number then s, m or h ("30s", "5m", "1h").
	durationRe = regexp.MustCompile(`^[0-9]+[smh]$`)
	// nameRe is what service and timer names may look like. They become
	// file names, so no slashes, spaces or leading dots.
	nameRe = regexp.MustCompile(`^[a-z0-9][a-z0-9._-]{0,63}$`)
	// hexColourRe is a #RRGGBB colour.
	hexColourRe = regexp.MustCompile(`^#[0-9A-Fa-f]{6}$`)
	// cronFieldRe is one cron field: *, a number, a range, a list or a
	// step, e.g. "*", "5", "1-5", "1,15", "*/10".
	cronFieldRe = regexp.MustCompile(`^(\*|[0-9]+(-[0-9]+)?)(/[0-9]+)?(,(\*|[0-9]+(-[0-9]+)?)(/[0-9]+)?)*$`)
)

// scheduleWords are the cron shorthands a timer may use instead of five
// fields. "reboot" runs the job once at every boot.
var scheduleWords = map[string]bool{
	"hourly": true, "daily": true, "weekly": true, "monthly": true, "yearly": true, "reboot": true,
}

// Check reports the first thing wrong with the config, or nil.
func (c *Config) Check() error {
	if err := install.ValidHostname(c.System.Hostname); err != nil {
		return fmt.Errorf("%ssystem(): hostname %q: %w", c.at("system"), c.System.Hostname, err)
	}
	if c.System.Timezone == "" || strings.Contains(c.System.Timezone, "..") || strings.HasPrefix(c.System.Timezone, "/") {
		return fmt.Errorf("%ssystem(): timezone %q isn't a zone name like \"Europe/London\"", c.at("system"), c.System.Timezone)
	}

	if err := c.checkUsers(); err != nil {
		return err
	}

	if a := c.Storage.Archive; a != "" && (!strings.HasPrefix(a, "/") || strings.Contains(a, "..")) {
		return fmt.Errorf("%sstorage(): archive %q should be a folder's full path, like \"/run/media/you/Backup/escapement\"", c.at("storage"), a)
	}
	for _, cache := range c.Storage.Caches {
		if !strings.HasPrefix(cache, "/") && !strings.HasPrefix(cache, "https://") && !strings.HasPrefix(cache, "http://") && !strings.HasPrefix(cache, "file://") {
			return fmt.Errorf("%sstorage(): cache %q should be a web address or a folder's full path", c.at("storage"), cache)
		}
	}

	if c.Power.DimAfter != "" && !durationRe.MatchString(c.Power.DimAfter) {
		return fmt.Errorf("%spower(): dim_after %q should look like \"5m\" or \"30s\"", c.at("power"), c.Power.DimAfter)
	}
	switch c.Power.Lid {
	case "sleep", "hibernate", "nothing":
	default:
		return fmt.Errorf("%spower(): lid must be \"sleep\", \"hibernate\" or \"nothing\", not %q", c.at("power"), c.Power.Lid)
	}

	if c.Desktop.Compositor != "river" {
		return fmt.Errorf("%sdesktop(): only \"river\" is supported as the compositor, not %q", c.at("desktop"), c.Desktop.Compositor)
	}
	if c.Desktop.Plane.RowWidth < 1 || c.Desktop.Plane.RowWidth > 64 {
		return fmt.Errorf("%splane(): row_width must be between 1 and 64, not %d", c.at("desktop"), c.Desktop.Plane.RowWidth)
	}
	if c.Desktop.Plane.Gap < 0 || c.Desktop.Plane.Gap > 200 {
		return fmt.Errorf("%splane(): gap must be between 0 and 200 pixels, not %d", c.at("desktop"), c.Desktop.Plane.Gap)
	}
	if c.Desktop.Look.Mode != "light" && c.Desktop.Look.Mode != "dark" {
		return fmt.Errorf("%slook(): mode must be \"light\" or \"dark\", not %q", c.at("desktop"), c.Desktop.Look.Mode)
	}
	if !hexColourRe.MatchString(c.Desktop.Look.Accent) {
		return fmt.Errorf("%slook(): accent %q should be a colour like \"#E2231A\"", c.at("desktop"), c.Desktop.Look.Accent)
	}
	switch w := c.Desktop.Look.Wallpaper; {
	case w == "movement", w == "plain":
	case strings.HasPrefix(w, "/") || strings.HasPrefix(w, "~/"):
		if ext := strings.ToLower(filepath.Ext(w)); ext != ".png" && ext != ".jpg" && ext != ".jpeg" {
			return fmt.Errorf("%slook(): a wallpaper picture should be a PNG or JPEG, not %q", c.at("desktop"), w)
		}
	default:
		return fmt.Errorf("%slook(): wallpaper is \"movement\", \"plain\" or a picture's path (\"~/Pictures/sea.jpg\"), not %q", c.at("desktop"), w)
	}

	if c.Companion.Load != "on_demand" && c.Companion.Load != "always" {
		return fmt.Errorf("%scompanion(): loading must be \"on_demand\" or \"always\", not %q", c.at("companion"), c.Companion.Load)
	}
	if !durationRe.MatchString(c.Companion.UnloadAfter) {
		return fmt.Errorf("%scompanion(): unload_after %q should look like \"5m\"", c.at("companion"), c.Companion.UnloadAfter)
	}

	if err := c.checkServices(); err != nil {
		return err
	}
	return c.checkTimers()
}

// checkUsers: at least one person, no clashes, every account protected.
func (c *Config) checkUsers() error {
	if len(c.Users) == 0 && !c.System.Live {
		return fmt.Errorf("no user() in the config: nobody would be able to log in")
	}
	names := map[string]string{}
	uids := map[int]string{}
	for _, u := range c.Users {
		if err := install.ValidUsername(u.Name); err != nil {
			return fmt.Errorf("%s: user %q: %w", u.Line, u.Name, err)
		}
		if prev, ok := names[u.Name]; ok {
			return fmt.Errorf("%s: user %q is already declared at %s", u.Line, u.Name, prev)
		}
		names[u.Name] = u.Line
		if u.UID < 1000 || u.UID > 59999 {
			return fmt.Errorf("%s: user %q: uid %d is outside 1000–59999, the range for people", u.Line, u.Name, u.UID)
		}
		if prev, ok := uids[u.UID]; ok {
			return fmt.Errorf("%s: user %q has uid %d, already used by %s", u.Line, u.Name, u.UID, prev)
		}
		uids[u.UID] = u.Name
		// An empty hash would mean "no password" to most login tools. Make
		// that impossible to do by accident: use "!" to lock an account.
		h := u.PasswordHash
		if h == "" {
			return fmt.Errorf("%s: user %q has no password_hash; use \"!\" to lock the account instead", u.Line, u.Name)
		}
		if !strings.HasPrefix(h, "$") && h != "!" && h != "*" {
			return fmt.Errorf("%s: user %q: password_hash should be a crypt hash ($6$…), not a plain password", u.Line, u.Name)
		}
		if !strings.HasPrefix(u.Shell, "/") {
			return fmt.Errorf("%s: user %q: shell must be a full path like /bin/sh", u.Line, u.Name)
		}
	}
	return nil
}

// checkServices: valid names, known restart policies, and an "after" order
// that refers to real services and has no loops (a loop would mean neither
// service could ever start first).
func (c *Config) checkServices() error {
	byName := map[string]*Service{}
	for i := range c.Services {
		s := &c.Services[i]
		if !nameRe.MatchString(s.Name) {
			return fmt.Errorf("%s: service name %q: use lower-case letters, digits, '.', '-' or '_'", s.Line, s.Name)
		}
		if _, dup := byName[s.Name]; dup {
			return fmt.Errorf("%s: service %q is declared twice", s.Line, s.Name)
		}
		byName[s.Name] = s
		switch s.Restart {
		case RestartNo, RestartOnFailure, RestartAlways:
		case "":
			if s.Unit == "" {
				return fmt.Errorf("%s: service %q has no restart policy", s.Line, s.Name)
			}
		default:
			return fmt.Errorf("%s: service %q: restart must be \"no\", \"on-failure\" or \"always\"", s.Line, s.Name)
		}
		if s.Unit != "" && !unitRe.MatchString(s.Unit) {
			return fmt.Errorf("%s: service %q: unit %q should be a service's file name, like \"supergfxd.service\"", s.Line, s.Name, s.Unit)
		}
		if s.RestartDelay == "" && s.Unit != "" {
			continue // the unit's RestartSec=, or a second
		}
		if !durationRe.MatchString(s.RestartDelay) {
			return fmt.Errorf("%s: service %q: restart_delay %q should look like \"1s\"", s.Line, s.Name, s.RestartDelay)
		}
	}
	for _, s := range c.Services {
		for _, a := range s.After {
			if _, ok := byName[a]; !ok {
				return fmt.Errorf("%s: service %q starts after %q, which isn't declared", s.Line, s.Name, a)
			}
		}
	}
	if _, err := ServiceOrder(c.Services); err != nil {
		return err
	}
	return nil
}

// ServiceOrder returns the services in an order where each one comes after
// everything in its After list, keeping config order wherever After doesn't
// say otherwise. It fails if After has a loop.
func ServiceOrder(ss []Service) ([]Service, error) {
	index := map[string]int{}
	for i, s := range ss {
		index[s.Name] = i
	}
	const (
		unvisited = iota
		visiting
		done
	)
	state := make([]int, len(ss))
	var out []Service
	var visit func(i int, path []string) error
	visit = func(i int, path []string) error {
		switch state[i] {
		case done:
			return nil
		case visiting:
			return fmt.Errorf("%s: services wait for each other in a loop: %s → %s",
				ss[i].Line, strings.Join(path, " → "), ss[i].Name)
		}
		state[i] = visiting
		for _, a := range ss[i].After {
			if j, ok := index[a]; ok {
				if err := visit(j, append(path, ss[i].Name)); err != nil {
					return err
				}
			}
		}
		state[i] = done
		out = append(out, ss[i])
		return nil
	}
	for i := range ss {
		if err := visit(i, nil); err != nil {
			return nil, err
		}
	}
	return out, nil
}

// checkTimers: valid names and schedules cron will accept.
func (c *Config) checkTimers() error {
	seen := map[string]bool{}
	for _, t := range c.Timers {
		if !nameRe.MatchString(t.Name) {
			return fmt.Errorf("%s: timer name %q: use lower-case letters, digits, '.', '-' or '_'", t.Line, t.Name)
		}
		if seen[t.Name] {
			return fmt.Errorf("%s: timer %q is declared twice", t.Line, t.Name)
		}
		seen[t.Name] = true
		if scheduleWords[t.Schedule] {
			continue
		}
		fields := strings.Fields(t.Schedule)
		if len(fields) != 5 {
			return fmt.Errorf("%s: timer %q: schedule %q should be a word like \"daily\" or five cron fields like \"30 3 * * *\"", t.Line, t.Name, t.Schedule)
		}
		for _, f := range fields {
			if !cronFieldRe.MatchString(f) {
				return fmt.Errorf("%s: timer %q: %q isn't a valid cron field", t.Line, t.Name, f)
			}
		}
	}
	return nil
}

// unitRe is a systemd service unit's file name: NAME.service, or a
// template's instance, NAME@INSTANCE.service.
var unitRe = regexp.MustCompile(`^[A-Za-z0-9:_.\\-]+(@[A-Za-z0-9:_.\\-]*)?\.service$`)
