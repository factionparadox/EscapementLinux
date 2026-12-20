package config

import (
	"errors"
	"fmt"
	"os"
	"sort"
	"strings"
	"time"

	"go.starlark.net/starlark"
	"go.starlark.net/starlarkstruct"
	"go.starlark.net/syntax"
)

// Load reads and runs the config.star at path and returns the system it
// describes, or an error that names the line at fault.
func Load(path string) (*Config, error) {
	src, err := os.ReadFile(path)
	if err != nil {
		return nil, err
	}
	return LoadSource(path, src)
}

// LoadSource is Load for a config already in memory. name is used in error
// messages as the file name.
func LoadSource(name string, src []byte) (*Config, error) {
	l := newLoader()

	// print() in a config goes nowhere rather than to the terminal, so a
	// stray debugging print can't garble wind's own output.
	thread := &starlark.Thread{Name: name, Print: func(*starlark.Thread, string) {}}

	// These are the only names a config can call. Anything else is an
	// "undefined" error from Starlark itself, with the line number.
	predeclared := starlark.StringDict{
		"system":    starlark.NewBuiltin("system", l.system),
		"user":      starlark.NewBuiltin("user", l.user),
		"storage":   starlark.NewBuiltin("storage", l.storage),
		"power":     starlark.NewBuiltin("power", l.power),
		"desktop":   starlark.NewBuiltin("desktop", l.desktop),
		"plane":     starlark.NewBuiltin("plane", l.plane),
		"look":      starlark.NewBuiltin("look", l.look),
		"companion": starlark.NewBuiltin("companion", l.companion),
		"packages":  starlark.NewBuiltin("packages", l.packages),
		"carry":     starlark.NewBuiltin("carry", l.carry),
		"use":       starlark.NewBuiltin("use", l.use),
		"service":   starlark.NewBuiltin("service", l.service),
		"timer":     starlark.NewBuiltin("timer", l.timer),
		"network":   starlark.NewBuiltin("network", l.network),
	}

	if _, err := starlark.ExecFileOptions(&syntax.FileOptions{}, thread, name, src, predeclared); err != nil {
		return nil, friendly(err)
	}
	if !l.calledSystem {
		return nil, fmt.Errorf("%s: system() is never called; every config needs one, with at least a hostname", name)
	}
	l.cfg.Lines = l.sections
	l.cfg.Services = append(l.cfg.Services, l.cfg.networkServices()...)
	l.cfg.Services = append(l.cfg.Services, l.cfg.desktopServices()...)
	assignUIDs(l.cfg.Users)
	sortServiceEnv(l.cfg.Services)
	if err := l.cfg.Check(); err != nil {
		return nil, err
	}
	return &l.cfg, nil
}

// loader collects what config.star's calls describe. One loader is used for
// one run of one file.
type loader struct {
	cfg Config

	// sections remembers where each once-only function (system, power, …)
	// was first called, so a second call can say where the first one was.
	sections     map[string]string
	calledSystem bool
	pkgSeen      map[string]bool
}

// newLoader starts from Escapement's defaults, so a section left out of
// config.star means "the usual", not "nothing".
func newLoader() *loader {
	l := &loader{sections: map[string]string{}, pkgSeen: map[string]bool{}}
	l.cfg.Storage = Storage{Pool: "rpool"}
	l.cfg.Power = Power{Saving: true, DimAfter: "5m", Lid: "sleep", LockAfter: "10m"}
	l.cfg.Desktop = Desktop{
		Compositor: "river",
		Plane:      Plane{RowWidth: 5, Gap: 40, CentreFocus: false},
		Look:       Look{Mode: "light", Accent: "#E2231A", Wallpaper: "movement", Motion: true},
	}
	l.cfg.Companion = Companion{Load: "on_demand", UnloadAfter: "5m", Diary: true}
	l.cfg.Network = Network{Wifi: true, Wired: true}
	return l
}

// caller returns "file:line" for the config line that called the builtin
// currently running. Frame 0 is the builtin itself; frame 1 is the caller.
func caller(t *starlark.Thread) string {
	pos := t.CallFrame(1).Pos
	return fmt.Sprintf("%s:%d", pos.Filename(), pos.Line)
}

// once enforces that a section is only described once. Two system() calls
// would otherwise silently let the second win, which is the kind of thing
// that goes unnoticed until the wrong hostname appears.
func (l *loader) once(t *starlark.Thread, section string) error {
	if where, ok := l.sections[section]; ok {
		return fmt.Errorf("%s() was already called at %s", section, where)
	}
	l.sections[section] = caller(t)
	return nil
}

// ── system ─────────────────────────────────────────────────────────────

func (l *loader) system(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	s := System{Timezone: "UTC", Keyboard: "us", Locale: "en_GB.UTF-8"}
	if err := starlark.UnpackArgs(b.Name(), args, kwargs,
		"hostname", &s.Hostname,
		"timezone?", &s.Timezone,
		"keyboard?", &s.Keyboard,
		"locale?", &s.Locale,
		"live?", &s.Live,
		"systemd_free?", &s.SystemdFree,
	); err != nil {
		return nil, err
	}
	if err := l.once(t, "system"); err != nil {
		return nil, err
	}
	l.cfg.System = s
	l.calledSystem = true
	return starlark.None, nil
}

// ── user ───────────────────────────────────────────────────────────────

// user can be called once per person.
func (l *loader) user(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	var u User
	var groups *starlark.List
	if err := starlark.UnpackArgs(b.Name(), args, kwargs,
		"name", &u.Name,
		"full_name?", &u.FullName,
		"groups?", &groups,
		"password_hash?", &u.PasswordHash,
		"shell?", &u.Shell,
		"uid?", &u.UID,
	); err != nil {
		return nil, err
	}
	var err error
	if u.Groups, err = strings_(groups, "groups"); err != nil {
		return nil, err
	}
	// bash, called by its own name: started as sh it stays in POSIX mode
	// and reads none of bash's startup files, so there would be no
	// completion, no prompt colours and no Crystal readout.
	if u.Shell == "" {
		u.Shell = "/bin/bash"
	}
	u.Line = caller(t)
	l.cfg.Users = append(l.cfg.Users, u)
	return starlark.None, nil
}

// assignUIDs numbers users without an explicit uid from 1000 upwards,
// skipping any number another user has claimed explicitly.
func assignUIDs(users []User) {
	taken := map[int]bool{}
	for _, u := range users {
		if u.UID != 0 {
			taken[u.UID] = true
		}
	}
	next := 1000
	for i := range users {
		if users[i].UID != 0 {
			continue
		}
		for taken[next] {
			next++
		}
		users[i].UID = next
		taken[next] = true
	}
}

// ── storage, power ─────────────────────────────────────────────────────

func (l *loader) storage(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	s := l.cfg.Storage
	var caches *starlark.List
	if err := starlark.UnpackArgs(b.Name(), args, kwargs,
		"pool?", &s.Pool,
		"encrypted?", &s.Encrypted,
		"swap?", &s.Swap,
		"caches?", &caches,
		"archive?", &s.Archive,
	); err != nil {
		return nil, err
	}
	var err error
	if s.Caches, err = strings_(caches, "caches"); err != nil {
		return nil, err
	}
	if err := l.once(t, "storage"); err != nil {
		return nil, err
	}
	l.cfg.Storage = s
	return starlark.None, nil
}

func (l *loader) power(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	p := l.cfg.Power
	if err := starlark.UnpackArgs(b.Name(), args, kwargs,
		"saving?", &p.Saving,
		"dim_after?", &p.DimAfter,
		"lid?", &p.Lid,
		"lock_after?", &p.LockAfter,
	); err != nil {
		return nil, err
	}
	if p.LockAfter != "" {
		if d, err := time.ParseDuration(p.LockAfter); err != nil || d < time.Minute {
			return nil, fmt.Errorf("power: lock_after %q isn't a time of a minute or more, like \"10m\"", p.LockAfter)
		}
	}
	if err := l.once(t, "power"); err != nil {
		return nil, err
	}
	l.cfg.Power = p
	return starlark.None, nil
}

// ── desktop, plane, look ───────────────────────────────────────────────
//
// plane() and look() don't record anything themselves: they return a value
// that is passed to desktop(). That keeps related settings visibly nested
// in the config, the way the person reads them:
//
//	desktop(
//	    plane = plane(row_width = 4, ranks = ["Escapement", "Writing"]),
//	    look = look(mode = "dark"),
//	)

func (l *loader) plane(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	p := Plane{RowWidth: 5, Gap: 40, CentreFocus: false}
	ranks, columns := starlark.NewList(nil), starlark.NewList(nil)
	if err := starlark.UnpackArgs(b.Name(), args, kwargs,
		"row_width?", &p.RowWidth,
		"gap?", &p.Gap,
		"centre_focus?", &p.CentreFocus,
		"ranks?", &ranks,
		"columns?", &columns,
	); err != nil {
		return nil, err
	}
	// The names must be text; they're checked here, where the line is.
	for _, l := range []*starlark.List{ranks, columns} {
		if _, err := strings_(l, "plane: ranks and columns"); err != nil {
			return nil, err
		}
	}
	return starlarkstruct.FromStringDict(starlark.String("plane"), starlark.StringDict{
		"row_width":    starlark.MakeInt(p.RowWidth),
		"gap":          starlark.MakeInt(p.Gap),
		"centre_focus": starlark.Bool(p.CentreFocus),
		"ranks":        ranks,
		"columns":      columns,
	}), nil
}

func (l *loader) look(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	k := Look{Mode: "light", Accent: "#E2231A", Wallpaper: "movement", Motion: true}
	if err := starlark.UnpackArgs(b.Name(), args, kwargs,
		"mode?", &k.Mode,
		"accent?", &k.Accent,
		"wallpaper?", &k.Wallpaper,
		"motion?", &k.Motion,
	); err != nil {
		return nil, err
	}
	return starlarkstruct.FromStringDict(starlark.String("look"), starlark.StringDict{
		"mode":      starlark.String(k.Mode),
		"accent":    starlark.String(k.Accent),
		"wallpaper": starlark.String(k.Wallpaper),
		"motion":    starlark.Bool(k.Motion),
	}), nil
}

func (l *loader) desktop(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	d := l.cfg.Desktop
	var plane, look *starlarkstruct.Struct
	var scale starlark.Value = starlark.None
	if err := starlark.UnpackArgs(b.Name(), args, kwargs,
		"compositor?", &d.Compositor,
		"plane?", &plane,
		"look?", &look,
		"scale?", &scale,
	); err != nil {
		return nil, err
	}
	// scale = 1.5 (or 2) fixes the screen's scale; left out, or "auto",
	// Titanium works it out from the screen's size and resolution.
	switch v := scale.(type) {
	case starlark.NoneType:
	case starlark.String:
		if v != "auto" {
			return nil, fmt.Errorf("desktop: scale is a number or \"auto\", not %q", string(v))
		}
		d.Scale = 0
	case starlark.Int, starlark.Float:
		f, _ := starlark.AsFloat(v)
		if f < 1 || f > 4 {
			return nil, fmt.Errorf("desktop: scale %g is out of range (1 to 4)", f)
		}
		d.Scale = f
	default:
		return nil, fmt.Errorf("desktop: scale is a number or \"auto\", not %s", scale.Type())
	}
	if err := l.once(t, "desktop"); err != nil {
		return nil, err
	}
	// A plain struct would also unpack here, so check it came from the
	// right function rather than trusting the field names.
	if plane != nil {
		if plane.Constructor() != starlark.String("plane") {
			return nil, errors.New("desktop: plane must be made with plane(…)")
		}
		d.Plane.RowWidth = attrInt(plane, "row_width")
		d.Plane.Gap = attrInt(plane, "gap")
		d.Plane.CentreFocus = attrBool(plane, "centre_focus")
		d.Plane.Ranks = attrStrings(plane, "ranks")
		d.Plane.Columns = attrStrings(plane, "columns")
	}
	if look != nil {
		if look.Constructor() != starlark.String("look") {
			return nil, errors.New("desktop: look must be made with look(…)")
		}
		d.Look.Mode = attrString(look, "mode")
		d.Look.Accent = attrString(look, "accent")
		d.Look.Wallpaper = attrString(look, "wallpaper")
		d.Look.Motion = attrBool(look, "motion")
	}
	l.cfg.Desktop = d
	return starlark.None, nil
}

// ── companion ──────────────────────────────────────────────────────────

func (l *loader) companion(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	c := l.cfg.Companion
	c.Enable = true
	// model is a string or None, so it is unpacked as a plain Value and
	// checked by hand.
	var model starlark.Value = starlark.None
	if err := starlark.UnpackArgs(b.Name(), args, kwargs,
		"enable?", &c.Enable,
		"model?", &model,
		"loading?", &c.Load,
		"unload_after?", &c.UnloadAfter,
		"diary?", &c.Diary,
	); err != nil {
		return nil, err
	}
	switch m := model.(type) {
	case starlark.NoneType:
		c.Model = ""
	case starlark.String:
		c.Model = string(m)
	default:
		return nil, fmt.Errorf("companion: model must be a package name or None, not %s", model.Type())
	}
	if err := l.once(t, "companion"); err != nil {
		return nil, err
	}
	l.cfg.Companion = c
	return starlark.None, nil
}

// ── packages ───────────────────────────────────────────────────────────

// packages can be called any number of times, and takes either a list or
// the names directly, so both of these work:
//
//	packages(["firefox", "vesktop"])
//	packages("firefox", "vesktop")
//
// Listing a package twice is harmless; it is only installed once.
func (l *loader) packages(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	names, err := packageNames("packages", args, kwargs)
	if err != nil {
		return nil, err
	}
	for _, n := range names {
		if !l.pkgSeen[n] {
			l.pkgSeen[n] = true
			l.cfg.Packages = append(l.cfg.Packages, n)
		}
	}
	return starlark.None, nil
}

// carry(…) names packages to put in a live image's store without putting
// them in its profile, for the installer to copy (see Config.Carry). It only
// means something with system(live = True).
func (l *loader) carry(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	names, err := packageNames("carry", args, kwargs)
	if err != nil {
		return nil, err
	}
	seen := map[string]bool{}
	for _, n := range l.cfg.Carry {
		seen[n] = true
	}
	for _, n := range names {
		if !seen[n] {
			seen[n] = true
			l.cfg.Carry = append(l.cfg.Carry, n)
		}
	}
	return starlark.None, nil
}

// packageNames reads the arguments of packages(…) and carry(…): names, or
// lists of names, and nothing given as name = value.
func packageNames(fn string, args starlark.Tuple, kwargs []starlark.Tuple) ([]string, error) {
	if len(kwargs) > 0 {
		return nil, fmt.Errorf("%s: takes package names, not name = value", fn)
	}
	var names []string
	for _, a := range args {
		switch v := a.(type) {
		case starlark.String:
			names = append(names, string(v))
		case *starlark.List:
			got, err := strings_(v, fn)
			if err != nil {
				return nil, err
			}
			names = append(names, got...)
		default:
			return nil, fmt.Errorf("%s: expected names, got %s", fn, a.Type())
		}
	}
	return names, nil
}

// use turns optional build features (USE flags) on, for every package or
// for one:
//
//	use("nls", "wayland")              # every package that has them
//	use("vulkan", package = "mesa")    # mesa alone
//	use("-nls", package = "glibc")     # but not glibc
//
// A package only sees the flags its recipe lists, and changing them
// rebuilds the packages they affect.
func (l *loader) use(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	pkg := ""
	for _, kv := range kwargs {
		k, _ := starlark.AsString(kv[0])
		s, ok := starlark.AsString(kv[1])
		if k != "package" || !ok {
			return nil, errors.New(`use: the only setting is package = "name"`)
		}
		pkg = s
	}
	if l.cfg.Use == nil {
		l.cfg.Use = map[string][]string{}
	}
	for _, a := range args {
		s, ok := starlark.AsString(a)
		if !ok || strings.TrimPrefix(s, "-") == "" || strings.ContainsAny(s, " \t") {
			return nil, fmt.Errorf("use: %s isn't a flag name", a)
		}
		l.cfg.Use[pkg] = append(l.cfg.Use[pkg], s)
	}
	return starlark.None, nil
}

// ── service, timer ─────────────────────────────────────────────────────

func (l *loader) service(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	var s Service
	var command starlark.Value
	var after *starlark.List
	var env *starlark.Dict
	if err := starlark.UnpackArgs(b.Name(), args, kwargs,
		"name", &s.Name,
		"command?", &command,
		"unit?", &s.Unit,
		"user?", &s.User,
		"restart?", &s.Restart,
		"restart_delay?", &s.RestartDelay,
		"after?", &after,
		"env?", &env,
	); err != nil {
		return nil, err
	}
	var err error
	switch {
	case command != nil && s.Unit != "":
		return nil, fmt.Errorf("service %q: give a command or a unit, not both", s.Name)
	case command == nil && s.Unit == "":
		return nil, fmt.Errorf("service %q: what does it run? command = [\"program\", …], or unit = \"NAME.service\" for a package's own", s.Name)
	case command != nil:
		if s.Command, err = commandOf(command); err != nil {
			return nil, fmt.Errorf("service %q: %w", s.Name, err)
		}
		// A command's service restarts when it fails, after a second,
		// unless it says otherwise. A unit's takes the unit's own.
		if s.Restart == "" {
			s.Restart = RestartOnFailure
		}
		if s.RestartDelay == "" {
			s.RestartDelay = "1s"
		}
	}
	if s.After, err = strings_(after, "after"); err != nil {
		return nil, err
	}
	if env != nil {
		for _, item := range env.Items() {
			k, ok1 := item[0].(starlark.String)
			v, ok2 := item[1].(starlark.String)
			if !ok1 || !ok2 {
				return nil, fmt.Errorf("service %q: env must map names to strings", s.Name)
			}
			s.Env = append(s.Env, string(k)+"="+string(v))
		}
	}
	s.Line = caller(t)
	l.cfg.Services = append(l.cfg.Services, s)
	return starlark.None, nil
}

// sortServiceEnv puts each service's environment in a fixed order, so the
// same config always builds byte-for-byte the same generation.
func sortServiceEnv(ss []Service) {
	for i := range ss {
		sort.Strings(ss[i].Env)
	}
}

func (l *loader) timer(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	var tm Timer
	var command starlark.Value
	if err := starlark.UnpackArgs(b.Name(), args, kwargs,
		"name", &tm.Name,
		"schedule", &tm.Schedule,
		"command", &command,
		"user?", &tm.User,
	); err != nil {
		return nil, err
	}
	var err error
	if tm.Command, err = commandOf(command); err != nil {
		return nil, fmt.Errorf("timer %q: %w", tm.Name, err)
	}
	tm.Line = caller(t)
	l.cfg.Timers = append(l.cfg.Timers, tm)
	return starlark.None, nil
}

// ── helpers ────────────────────────────────────────────────────────────

// commandOf accepts a command as a list of strings (exact arguments) or as
// one string, which is split on spaces. The string form has no quoting
// rules at all, so an argument containing a space needs the list form.
func commandOf(v starlark.Value) ([]string, error) {
	switch c := v.(type) {
	case starlark.String:
		f := strings.Fields(string(c))
		if len(f) == 0 {
			return nil, errors.New("command is empty")
		}
		return f, nil
	case *starlark.List:
		f, err := strings_(c, "command")
		if err != nil {
			return nil, err
		}
		if len(f) == 0 {
			return nil, errors.New("command is empty")
		}
		return f, nil
	}
	return nil, fmt.Errorf("command must be a string or a list of strings, not %s", v.Type())
}

// strings_ turns a Starlark list of strings into a Go slice. A nil list
// (argument left out) gives nil. The trailing underscore avoids clashing
// with the strings package.
func strings_(l *starlark.List, what string) ([]string, error) {
	if l == nil {
		return nil, nil
	}
	out := make([]string, 0, l.Len())
	for i := 0; i < l.Len(); i++ {
		s, ok := l.Index(i).(starlark.String)
		if !ok {
			return nil, fmt.Errorf("%s: item %d is %s, not a string", what, i+1, l.Index(i).Type())
		}
		out = append(out, string(s))
	}
	return out, nil
}

// attrInt, attrBool and attrString read a field that plane() or look() is
// known to have set, so a missing field can't happen and isn't checked.
func attrInt(s *starlarkstruct.Struct, name string) int {
	v, _ := s.Attr(name)
	n, _ := starlark.AsInt32(v)
	return n
}

func attrBool(s *starlarkstruct.Struct, name string) bool {
	v, _ := s.Attr(name)
	return bool(v.Truth())
}

// attrStrings reads a list of names plane() checked.
func attrStrings(s *starlarkstruct.Struct, name string) []string {
	v, _ := s.Attr(name)
	l, _ := v.(*starlark.List)
	out, _ := strings_(l, name)
	return out
}

func attrString(s *starlarkstruct.Struct, name string) string {
	v, _ := s.Attr(name)
	str, _ := starlark.AsString(v)
	return str
}

// friendly rewrites a Starlark error as "file:line: message". Starlark's own
// error carries a full backtrace, which is noise for a config file: the
// person only needs the line in config.star that went wrong.
func friendly(err error) error {
	var ee *starlark.EvalError
	if errors.As(err, &ee) {
		// Walk out from the innermost frame to the first one that is a line
		// of the config. Builtins (system, user, …) appear in the stack as
		// "<builtin>", which isn't somewhere the person can look.
		for i := len(ee.CallStack) - 1; i >= 0; i-- {
			if pos := ee.CallStack[i].Pos; pos.IsValid() && pos.Filename() != "<builtin>" {
				return fmt.Errorf("%s:%d: %s", pos.Filename(), pos.Line, ee.Msg)
			}
		}
		return errors.New(ee.Msg)
	}
	// Syntax errors already read "file:line:col: message".
	return err
}

// network turns Wi-Fi or wired networking off (both are on otherwise):
//
//	network(wifi = False)    # a desktop on a cable
//	network(manager = "iwd") # iwd and dhcpcd rather than NetworkManager
func (l *loader) network(t *starlark.Thread, b *starlark.Builtin, args starlark.Tuple, kwargs []starlark.Tuple) (starlark.Value, error) {
	n := Network{Wifi: true, Wired: true}
	if err := starlark.UnpackArgs(b.Name(), args, kwargs, "wifi?", &n.Wifi, "wired?", &n.Wired, "manager?", &n.Manager); err != nil {
		return nil, err
	}
	if n.Manager != "" && n.Manager != "networkmanager" && n.Manager != "iwd" {
		return nil, fmt.Errorf("network: manager must be \"networkmanager\" or \"iwd\", not %q", n.Manager)
	}
	if err := l.once(t, "network"); err != nil {
		return nil, err
	}
	l.cfg.Network = n
	return starlark.None, nil
}
