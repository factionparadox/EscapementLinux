package generation

// units.go: rc scripts made from systemd unit files.
//
// Many of Arch's packages (and Chaotic-AUR's) come with their daemon's
// systemd unit, /usr/lib/systemd/system/NAME.service, and no other way to
// start it. config.star can name one:
//
//	service("supergfxd", unit = "supergfxd.service")
//
// Render writes a placeholder rc script for it, holding the unit's name
// and whatever config.star set, since the unit is in a package and the
// packages aren't known yet. Once the generation's profile is, WithUnits
// reads the unit (and any drop-ins beside it, NAME.service.d/*.conf) and
// writes the real script, as renderService would have:
//
//	[Service] key                           in the rc script
//	ExecStart= (Type=simple, exec, notify,  exec, run in the foreground,
//	  notify-reload, dbus, idle)            as lark-init supervises it
//	Type=oneshot                            each ExecStart= in turn, restart=no
//	ExecStartPre=                           run first; "-" lets one fail
//	User=                                   user= (config.star's wins)
//	Restart=, RestartSec=                   restart=, restart_delay= (likewise)
//	Environment=, EnvironmentFile=          export, and the file read in
//	WorkingDirectory=, UMask=               cd, umask
//	RuntimeDirectory=, StateDirectory=,     tmpfiles.d lines, so etmpfiles
//	  CacheDirectory=, LogsDirectory=         makes them at boot (in /run,
//	  (and their …Mode=)                      /var/lib, …), owned by the
//	                                          service's account
//	LimitNOFILE=                            ulimit -n
//
// %-specifiers (%i, %n, %h, %t, %S, …) are filled in, and $VAR and ${VAR}
// in commands are left for the shell, as systemd expands them. What it
// can't carry out it says, in a comment at the top of the script and,
// where the service couldn't work at all, by failing with the reason
// when started:
//
//   - Type=forking: the daemon puts itself in the background, which
//     lark-init can't supervise. Most have a foreground option; write
//     service(…, command = […]) with it.
//   - DynamicUser=yes without User=: give it an account with
//     service(…, user = …).
//   - a unit that isn't in any package of the generation.
//
// systemd's sandboxing (ProtectSystem=, PrivateTmp=, …), ExecStop= and
// ExecReload= aren't carried over: lark-init stops a service with SIGTERM.

import (
	"fmt"
	"regexp"
	"sort"
	"strings"
)

// unitDirs are where packages put system units, in the profile.
var unitDirs = []string{"usr/lib/systemd/system", "etc/systemd/system"}

// unitSettings are what config.star set on a unit's service, as Render
// writes them into its placeholder script.
type unitSettings struct {
	name, unit, line     string
	user, restart, delay string
	after                string
	exports              []string // config.star's env, as export lines
}

// renderUnitPlaceholder writes the script Render puts in place for a
// service made from a unit, until WithUnits replaces it. Started as it
// is (the unit was in no package), it fails, saying why.
func renderUnitPlaceholder(name, unit, line, user, restart, delay string, after []string, env []string) string {
	var b strings.Builder
	b.WriteString("#!/bin/sh\n")
	fmt.Fprintf(&b, "# Service %s, from %s: made from the unit %s.\n", name, line, unit)
	b.WriteString(header)
	fmt.Fprintf(&b, "unit=%s\n", shq(unit))
	fmt.Fprintf(&b, "line=%s\n", shq(line))
	if user != "" {
		fmt.Fprintf(&b, "user=%s\n", shq(user))
	}
	if restart != "" {
		fmt.Fprintf(&b, "restart=%s\n", shq(restart))
	}
	if delay != "" {
		fmt.Fprintf(&b, "restart_delay=%s\n", shq(delay))
	}
	fmt.Fprintf(&b, "after=%s\n", shq(strings.Join(after, " ")))
	b.WriteString("\n")
	for _, kv := range env {
		k, v, _ := strings.Cut(kv, "=")
		fmt.Fprintf(&b, "export %s=%s\n", k, shq(v))
	}
	fmt.Fprintf(&b, "echo %s >&2\nexit 1\n", shq(fmt.Sprintf("%s: no package in this generation has the unit %s (wind search finds the package; add it to packages(…))", name, unit)))
	return b.String()
}

// readPlaceholder reads back what renderUnitPlaceholder wrote: its
// settings, and its export lines. ok is false for any other script.
func readPlaceholder(name, script string) (u unitSettings, ok bool) {
	u.name = name
	for _, l := range strings.Split(script, "\n") {
		k, v, isSetting := strings.Cut(l, "=")
		switch {
		case strings.HasPrefix(l, "export "):
			u.exports = append(u.exports, l)
			continue
		case !isSetting || strings.HasPrefix(l, "#"):
			continue
		}
		val := unshq(v)
		switch k {
		case "unit":
			u.unit, ok = val, true
		case "line":
			u.line = val
		case "user":
			u.user = val
		case "restart":
			u.restart = val
		case "restart_delay":
			u.delay = val
		case "after":
			u.after = val
		}
	}
	return u, ok
}

// unshq undoes shq: a single-quoted word, with '\” for a quote inside.
func unshq(s string) string {
	s = strings.TrimSpace(s)
	if len(s) >= 2 && s[0] == '\'' && s[len(s)-1] == '\'' {
		return strings.ReplaceAll(s[1:len(s)-1], `'\''`, "'")
	}
	return s
}

// WithUnits writes the rc script of each service made from a unit, from
// the unit as the generation's packages have it. read gives a file of the
// profile by its path inside it ("usr/lib/systemd/system/x.service"), and
// list the names in one of its folders. A unit no package has keeps its
// placeholder, which fails saying so.
func (t Tree) WithUnits(read func(rel string) (string, bool), list func(dir string) []string) Tree {
	out := Tree{}
	for k, v := range t {
		out[k] = v
	}
	var folders []string
	for path, f := range t {
		name, isService := strings.CutPrefix(path, "etc/escapement/services/")
		if !isService || f.Link != "" {
			continue
		}
		u, ok := readPlaceholder(name, f.Contents)
		if !ok {
			continue
		}
		unit, found := loadUnit(u.unit, read, list)
		if !found {
			continue
		}
		out[path] = File{Contents: renderUnit(u, unit), Mode: 0o755}
		folders = append(folders, unitTmpfiles(u, unit)...)
	}
	if len(folders) > 0 {
		sort.Strings(folders)
		out[unitTmpfilesPath] = File{Contents: "# The folders services made from systemd units ask for (RuntimeDirectory= and\n# the like), made by etmpfiles at every boot.\n" + header + strings.Join(folders, "\n") + "\n", Mode: 0o644}
	}
	return out
}

// unitTmpfilesPath is where WithUnits writes the tmpfiles.d lines making
// unit services' folders.
const unitTmpfilesPath = "etc/tmpfiles.d/escapement-services.conf"

// unitFile is a unit read: each section's keys, each with its values in
// order (a key may be given more than once).
type unitFile struct {
	sections map[string]map[string][]string
	instance string // a template's instance: the X of NAME@X.service
	files    []string
}

func (u *unitFile) all(section, key string) []string { return u.sections[section][key] }

// get is a key's last value: later lines (and drop-ins) win.
func (u *unitFile) get(section, key string) string {
	v := u.sections[section][key]
	if len(v) == 0 {
		return ""
	}
	return v[len(v)-1]
}

// loadUnit reads a unit, or its template (NAME@.service for
// NAME@X.service), and its drop-ins, in systemd's order: the unit file,
// then NAME.service.d/*.conf sorted by name.
func loadUnit(name string, read func(string) (string, bool), list func(string) []string) (*unitFile, bool) {
	u := &unitFile{sections: map[string]map[string][]string{}}
	file := name
	if at := strings.Index(name, "@"); at >= 0 {
		u.instance = strings.TrimSuffix(name[at+1:], ".service")
		file = name[:at+1] + ".service"
	}
	found := false
	for _, dir := range unitDirs {
		for _, n := range []string{name, file} {
			if text, ok := read(dir + "/" + n); ok {
				u.parse(text)
				u.files = append(u.files, "/"+dir+"/"+n)
				found = true
				break
			}
		}
		if found {
			break
		}
	}
	if !found {
		return nil, false
	}
	for _, dir := range unitDirs {
		for _, base := range []string{file, name} {
			d := dir + "/" + base + ".d"
			names := list(d)
			sort.Strings(names)
			for _, n := range names {
				if !strings.HasSuffix(n, ".conf") {
					continue
				}
				if text, ok := read(d + "/" + n); ok {
					u.parse(text)
					u.files = append(u.files, "/"+d+"/"+n)
				}
			}
			if base == name {
				break // a unit that isn't a template has one name
			}
		}
	}
	return u, true
}

// parse reads a unit file's lines into its sections. An empty value
// clears the key's list (ExecStart= then ExecStart=x replaces, as in a
// drop-in); a line ending in a backslash continues on the next.
func (u *unitFile) parse(text string) {
	section := ""
	lines := strings.Split(text, "\n")
	for i := 0; i < len(lines); i++ {
		l := strings.TrimSpace(lines[i])
		for strings.HasSuffix(l, `\`) && i+1 < len(lines) {
			i++
			l = strings.TrimSuffix(l, `\`) + " " + strings.TrimSpace(lines[i])
		}
		switch {
		case l == "" || l[0] == '#' || l[0] == ';':
			continue
		case l[0] == '[' && strings.HasSuffix(l, "]"):
			section = l[1 : len(l)-1]
			if u.sections[section] == nil {
				u.sections[section] = map[string][]string{}
			}
			continue
		}
		k, v, ok := strings.Cut(l, "=")
		if !ok || section == "" {
			continue
		}
		k, v = strings.TrimSpace(k), strings.TrimSpace(v)
		if v == "" {
			delete(u.sections[section], k)
			continue
		}
		u.sections[section][k] = append(u.sections[section][k], v)
	}
}

// unitFolders are the folders a unit can ask systemd to make for it, and
// where each kind goes.
var unitFolders = []struct{ key, base string }{
	{"RuntimeDirectory", "/run"}, {"StateDirectory", "/var/lib"},
	{"CacheDirectory", "/var/cache"}, {"LogsDirectory", "/var/log"},
}

// unitTmpfiles is the tmpfiles.d lines that make a unit's folders
// (RuntimeDirectory= and the rest, with their …Mode=), owned by the
// account it runs as. The script can't make them itself: it runs as that
// account, which can't write in /run or /var/lib. etmpfiles, run by the
// init at every boot before any service starts, makes them as root.
func unitTmpfiles(cfg unitSettings, u *unitFile) []string {
	svc := func(k string) string { return u.get("Service", k) }
	user := cfg.user
	if user == "" {
		user = svc("User")
	}
	if user == "" {
		user = "root"
	}
	group := svc("Group")
	if group == "" || cfg.user != "" {
		group = "-" // the account's own group
	}
	var lines []string
	for _, d := range unitFolders {
		mode := svc(d.key + "Mode") // RuntimeDirectoryMode=0700 and so on
		if mode == "" {
			mode = "0755"
		}
		for _, v := range u.all("Service", d.key) {
			for _, n := range strings.Fields(specifiers(v, cfg.unit, u.instance, user)) {
				lines = append(lines, fmt.Sprintf("d /%s/%s %s %s %s -", strings.Trim(d.base, "/"), strings.Trim(n, "/"), mode, user, group))
			}
		}
	}
	return lines
}

// renderUnit writes the rc script for a service made from a unit.
func renderUnit(cfg unitSettings, u *unitFile) string {
	svc := func(k string) string { return u.get("Service", k) }
	var notes []string // what couldn't be carried over, for the top
	fail := ""         // why it can't run at all, if it can't

	user := cfg.user
	if user == "" {
		user = svc("User")
	}
	if user == "" && isYes(svc("DynamicUser")) {
		fail = fmt.Sprintf("%s runs as an account made for it each time (DynamicUser=), which Escapement doesn't do: give it one with service(%q, unit = %q, user = \"…\")", cfg.unit, cfg.name, cfg.unit)
	}
	if user == "" {
		user = "root"
	}

	typ := svc("Type")
	switch typ {
	case "", "simple", "exec", "notify", "notify-reload", "dbus", "idle", "oneshot":
	case "forking":
		fail = fmt.Sprintf("%s puts itself in the background (Type=forking), where lark-init can't watch it: most programs have an option to stay in the foreground; use it in service(%q, command = […])", cfg.unit, cfg.name)
	default:
		notes = append(notes, fmt.Sprintf("Type=%s is run like Type=simple.", typ))
	}

	restart := cfg.restart
	if restart == "" {
		switch svc("Restart") {
		case "always":
			restart = "always"
		case "", "no", "on-success":
			restart = "no"
		default: // on-failure, on-abnormal, on-abort, on-watchdog
			restart = "on-failure"
		}
		if typ == "oneshot" {
			restart = "no"
		}
	}
	delay := cfg.delay
	if delay == "" {
		delay = timespan(svc("RestartSec"), "1s")
	}

	spec := func(s string) string { return specifiers(s, cfg.unit, u.instance, user) }
	starts := u.all("Service", "ExecStart")
	if len(starts) == 0 && fail == "" {
		fail = fmt.Sprintf("%s has no ExecStart=: nothing to run", cfg.unit)
	}
	if len(starts) > 1 && typ != "oneshot" {
		starts = starts[len(starts)-1:] // only a oneshot may have several
	}

	var b strings.Builder
	b.WriteString("#!/bin/sh\n")
	desc := u.get("Unit", "Description")
	fmt.Fprintf(&b, "# Service %s, from %s: made from the unit %s", cfg.name, cfg.line, cfg.unit)
	if desc != "" {
		fmt.Fprintf(&b, " (%s)", desc)
	}
	b.WriteString(".\n")
	for _, f := range u.files {
		fmt.Fprintf(&b, "# Read from %s.\n", f)
	}
	sandbox := []string{}
	for _, k := range []string{"ProtectSystem", "ProtectHome", "PrivateTmp", "PrivateDevices", "PrivateNetwork", "NoNewPrivileges", "CapabilityBoundingSet", "AmbientCapabilities", "ReadWritePaths", "ReadOnlyPaths", "SystemCallFilter", "RestrictAddressFamilies"} {
		if svc(k) != "" {
			sandbox = append(sandbox, k)
		}
	}
	if len(sandbox) > 0 {
		notes = append(notes, "systemd's sandboxing ("+strings.Join(sandbox, ", ")+") isn't applied: lark-init has none.")
	}
	if len(u.all("Service", "ExecStartPost")) > 0 || svc("ExecStop") != "" || svc("ExecStopPost") != "" || svc("ExecReload") != "" {
		notes = append(notes, "ExecStartPost=, ExecStop=, ExecStopPost= and ExecReload= aren't run: lark-init stops a service with SIGTERM.")
	}
	if len(unitTmpfiles(cfg, u)) > 0 {
		notes = append(notes, "Its folders (RuntimeDirectory= and the like) are made at boot: /etc/tmpfiles.d/escapement-services.conf.")
	}
	if svc("ConfigurationDirectory") != "" {
		notes = append(notes, "ConfigurationDirectory= isn't made: /etc is the generation's.")
	}
	for _, n := range notes {
		fmt.Fprintf(&b, "# %s\n", n)
	}
	b.WriteString(header)
	fmt.Fprintf(&b, "user=%s\n", shq(user))
	fmt.Fprintf(&b, "restart=%s\n", shq(restart))
	fmt.Fprintf(&b, "restart_delay=%s\n", shq(delay))
	fmt.Fprintf(&b, "after=%s\n", shq(cfg.after))
	b.WriteString("\n")

	if fail != "" {
		fmt.Fprintf(&b, "echo %s >&2\nexit 1\n", shq(cfg.name+": "+fail))
		return b.String()
	}

	// The environment: the unit's, then its files', then config.star's,
	// which win.
	for _, e := range u.all("Service", "Environment") {
		for _, kv := range unitWords(spec(e)) {
			if k, v, ok := strings.Cut(kv, "="); ok && envNameRe.MatchString(k) {
				fmt.Fprintf(&b, "export %s=%s\n", k, shq(v))
			}
		}
	}
	for _, f := range u.all("Service", "EnvironmentFile") {
		optional := strings.HasPrefix(f, "-")
		f = spec(strings.TrimPrefix(f, "-"))
		if optional {
			fmt.Fprintf(&b, "if [ -r %s ]; then set -a; . %s; set +a; fi\n", shq(f), shq(f))
		} else {
			fmt.Fprintf(&b, "set -a; . %s; set +a\n", shq(f))
		}
	}
	for _, e := range cfg.exports {
		b.WriteString(e + "\n")
	}

	if m := svc("UMask"); m != "" {
		fmt.Fprintf(&b, "umask %s\n", shq(m))
	}
	if n := svc("LimitNOFILE"); n != "" {
		if hard := strings.SplitN(n, ":", 2); len(hard) > 0 && hard[0] != "infinity" {
			fmt.Fprintf(&b, "ulimit -n %s 2>/dev/null\n", shq(hard[0]))
		}
	}
	if wd := svc("WorkingDirectory"); wd != "" {
		optional := strings.HasPrefix(wd, "-")
		wd = spec(strings.TrimPrefix(wd, "-"))
		cd := "cd " + shq(wd)
		if wd == "~" {
			cd = "cd \"$HOME\""
		}
		if optional {
			cd += " 2>/dev/null"
		} else {
			cd += " || exit 1"
		}
		b.WriteString(cd + "\n")
	}

	// ExecStartPre= lines run first; one marked "-" may fail.
	for _, c := range u.all("Service", "ExecStartPre") {
		line, ignore := execLine(spec(c))
		if ignore {
			fmt.Fprintf(&b, "%s || true\n", line)
		} else {
			fmt.Fprintf(&b, "%s || exit 1\n", line)
		}
	}
	// The program itself. exec, so lark-init watches it, not a shell; a
	// oneshot's several commands run in turn, the last one exec'd.
	for i, c := range starts {
		line, ignore := execLine(spec(c))
		switch {
		case i < len(starts)-1 && ignore:
			fmt.Fprintf(&b, "%s || true\n", line)
		case i < len(starts)-1:
			fmt.Fprintf(&b, "%s || exit 1\n", line)
		default:
			fmt.Fprintf(&b, "exec %s\n", line)
		}
	}
	return b.String()
}

var envNameRe = regexp.MustCompile(`^[A-Za-z_][A-Za-z0-9_]*$`)

// execLine turns an Exec*= value into a shell command: its prefixes read
// ("-" may fail; "@", "+", "!", ":" change nothing lark-init can do, and
// "@"'s second word, a name for the program, is dropped), its words quoted
// so the shell sees them as systemd would, $VAR and ${VAR} left to expand.
func execLine(v string) (line string, ignoreFailure bool) {
	argv0 := false
	for len(v) > 0 && strings.ContainsRune("-@+!:|", rune(v[0])) {
		switch v[0] {
		case '-':
			ignoreFailure = true
		case '@':
			argv0 = true
		}
		v = v[1:]
	}
	words := unitWords(v)
	if argv0 && len(words) > 1 {
		words = append(words[:1], words[2:]...)
	}
	q := make([]string, len(words))
	for i, w := range words {
		q[i] = shellWord(w)
	}
	return strings.Join(q, " "), ignoreFailure
}

// varRe finds $NAME and ${NAME} in a command's word.
var varRe = regexp.MustCompile(`\$(\{[A-Za-z_][A-Za-z0-9_]*\}|[A-Za-z_][A-Za-z0-9_]*)`)

// shellWord quotes a word for the shell. A word that is just $NAME is
// left bare, so the shell splits it into words, as systemd does; ${NAME},
// or a variable inside a longer word, is put in double quotes, kept as
// one word. Anything else is single-quoted, exactly as it is.
func shellWord(w string) string {
	if !strings.Contains(w, "$") {
		return shq(w)
	}
	if m := varRe.FindString(w); m == w && !strings.HasPrefix(w, "${") {
		return w
	}
	var b strings.Builder
	b.WriteByte('"')
	last := 0
	for _, loc := range varRe.FindAllStringIndex(w, -1) {
		b.WriteString(dq(w[last:loc[0]]))
		v := w[loc[0]:loc[1]]
		if !strings.HasPrefix(v, "${") {
			v = "${" + v[1:] + "}"
		}
		b.WriteString(v)
		last = loc[1]
	}
	b.WriteString(dq(w[last:]))
	b.WriteByte('"')
	return b.String()
}

// dq escapes text for inside double quotes; "$$" (systemd's for a plain
// "$") becomes a plain dollar.
func dq(s string) string {
	s = strings.ReplaceAll(s, "$$", "\x00")
	r := strings.NewReplacer(`\`, `\\`, `"`, `\"`, "`", "\\`", "$", `\$`, "\x00", `\$`)
	return r.Replace(s)
}

// unitWords splits a unit's value into words as systemd does: on spaces,
// with "double" and 'single' quotes keeping spaces in, and backslash
// escapes (\n, \t, \\, \", \', \x41).
func unitWords(s string) []string {
	var words []string
	var cur strings.Builder
	inWord, quote := false, byte(0)
	for i := 0; i < len(s); i++ {
		c := s[i]
		switch {
		case c == '\\' && i+1 < len(s):
			i++
			switch s[i] {
			case 'n':
				cur.WriteByte('\n')
			case 't':
				cur.WriteByte('\t')
			case 'x':
				if i+2 < len(s) {
					var n byte
					if _, err := fmt.Sscanf(s[i+1:i+3], "%02x", &n); err == nil {
						cur.WriteByte(n)
						i += 2
						break
					}
				}
				cur.WriteByte('x')
			default:
				cur.WriteByte(s[i])
			}
			inWord = true
		case quote != 0:
			if c == quote {
				quote = 0
			} else {
				cur.WriteByte(c)
			}
		case c == '"' || c == '\'':
			quote, inWord = c, true
		case c == ' ' || c == '\t':
			if inWord {
				words = append(words, cur.String())
				cur.Reset()
				inWord = false
			}
		default:
			cur.WriteByte(c)
			inWord = true
		}
	}
	if inWord {
		words = append(words, cur.String())
	}
	return words
}

// specifiers fills in a unit's %-specifiers (systemd.unit(5)) that mean
// something here.
func specifiers(s, unit, instance, user string) string {
	if !strings.Contains(s, "%") {
		return s
	}
	home := "/home/" + user
	if user == "root" {
		home = "/root"
	}
	prefix := strings.TrimSuffix(unit, ".service")
	if at := strings.Index(prefix, "@"); at >= 0 {
		prefix = prefix[:at]
	}
	r := strings.NewReplacer(
		"%%", "%", "%n", unit, "%N", strings.TrimSuffix(unit, ".service"),
		"%p", prefix, "%P", prefix, "%i", instance, "%I", instance,
		"%j", prefix, "%J", prefix,
		"%u", user, "%h", home, "%t", "/run", "%S", "/var/lib", "%C", "/var/cache",
		"%L", "/var/log", "%E", "/etc", "%T", "/tmp", "%V", "/var/tmp",
	)
	return r.Replace(s)
}

// timespan turns a systemd time span ("5", "5s", "500ms", "1min 30s")
// into Go's ("5s", "500ms", "1m30s"). Plain numbers are seconds. What it
// can't read gives def.
func timespan(s, def string) string {
	s = strings.ReplaceAll(strings.TrimSpace(s), " ", "")
	if s == "" {
		return def
	}
	units := map[string]string{
		"": "s", "s": "s", "sec": "s", "second": "s", "seconds": "s",
		"ms": "ms", "msec": "ms", "us": "us", "usec": "us",
		"m": "m", "min": "m", "minute": "m", "minutes": "m",
		"h": "h", "hr": "h", "hour": "h", "hours": "h",
	}
	var out strings.Builder
	for _, m := range spanRe.FindAllStringSubmatch(s, -1) {
		u, ok := units[m[2]]
		if !ok {
			return def
		}
		out.WriteString(m[1] + u)
	}
	if out.Len() == 0 || spanRe.ReplaceAllString(s, "") != "" {
		return def
	}
	return out.String()
}

var spanRe = regexp.MustCompile(`(\d+)([a-z]*)`)

// isYes reads a unit's boolean.
func isYes(s string) bool {
	switch strings.ToLower(s) {
	case "yes", "true", "1", "on":
		return true
	}
	return false
}
