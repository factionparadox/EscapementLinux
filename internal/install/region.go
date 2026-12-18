package install

import (
	"bufio"
	"os"
	"os/exec"
	"path/filepath"
	"sort"
	"strings"
)

// region.go lists the languages, time zones and keyboard layouts the
// installer offers, read from the live system's own data so the lists are
// exactly what the installed system will understand, and sets a keyboard
// layout on the live system as it is chosen, so the person types their
// password with the layout they'll log in with.

// Option is one row of a list the person picks from: Value is what goes
// into config.star, Label what they read.
type Option struct {
	Value string
	Label string
}

// Where the live system keeps the data the lists come from. Variables, so
// tests can point them at made-up files.
var (
	SupportedLocales = "/usr/share/i18n/SUPPORTED"
	LocaleSources    = "/usr/share/i18n/locales"
	ZoneTable        = "/usr/share/zoneinfo/zone1970.tab"
	XKBRules         = []string{
		"/usr/share/xkeyboard-config-2/rules/base.lst",
		"/usr/share/X11/xkb/rules/base.lst",
	}
	ConsoleKeymaps = "/usr/share/kbd/keymaps"
)

// Languages lists every UTF-8 locale glibc supports, labelled with the
// title glibc's own source gives it ("English locale for Britain" becomes
// "English, Britain"). Each has a package of its own in
// recipes/locales.star; wind adds the chosen one.
func Languages() []Option {
	f, err := os.Open(SupportedLocales)
	if err != nil {
		return []Option{{Value: "en_GB.UTF-8", Label: "English, Britain"}, {Value: "en_US.UTF-8", Label: "English, USA"}}
	}
	defer f.Close()
	var out []Option
	sc := bufio.NewScanner(f)
	for sc.Scan() {
		fields := strings.Fields(sc.Text())
		if len(fields) != 2 || fields[1] != "UTF-8" {
			continue
		}
		name := fields[0]
		out = append(out, Option{Value: name, Label: localeTitle(name)})
	}
	sort.SliceStable(out, func(i, j int) bool { return out[i].Label < out[j].Label })
	return out
}

// localeTitle reads a locale's title from its glibc source and makes it
// read like a place: "French locale for Canada" → "French, Canada". If the
// source can't be read, the locale's own name is the label.
func localeTitle(name string) string {
	src := strings.Replace(name, ".UTF-8", "", 1)
	f, err := os.Open(filepath.Join(LocaleSources, src))
	if err != nil {
		return name
	}
	defer f.Close()
	sc := bufio.NewScanner(f)
	for sc.Scan() {
		line := strings.TrimSpace(sc.Text())
		if !strings.HasPrefix(line, "title") {
			continue
		}
		t := strings.Trim(strings.TrimSpace(strings.TrimPrefix(line, "title")), `"`)
		t = strings.Replace(t, " locale for ", ", ", 1)
		t = strings.TrimSuffix(t, " locale")
		// Some titles say "English language locale for Philippines" or end
		// in a full stop; tidy them to match the rest ("English, Philippines").
		t = strings.TrimSuffix(strings.TrimSpace(t), ".")
		t = strings.Replace(t, " language, ", ", ", 1)
		t = strings.TrimSuffix(t, " language")
		if t == "" {
			return name
		}
		return t
	}
	return name
}

// Timezones lists the zones in tzdata's zone1970.tab, one per place people
// live, sorted, plus UTC first. The label is the zone with its region
// spelled out readably ("America/New_York" → "America / New York").
func Timezones() []Option {
	out := []Option{{Value: "UTC", Label: "UTC (no time zone)"}}
	f, err := os.Open(ZoneTable)
	if err != nil {
		return append(out, Option{Value: "Europe/London", Label: "Europe / London"})
	}
	defer f.Close()
	var zones []string
	sc := bufio.NewScanner(f)
	for sc.Scan() {
		line := sc.Text()
		if strings.HasPrefix(line, "#") {
			continue
		}
		fields := strings.Split(line, "\t")
		if len(fields) >= 3 {
			zones = append(zones, fields[2])
		}
	}
	sort.Strings(zones)
	for _, z := range zones {
		out = append(out, Option{Value: z, Label: strings.ReplaceAll(strings.ReplaceAll(z, "/", " / "), "_", " ")})
	}
	return out
}

// Keyboards lists the keyboard layouts XKB knows (what config.star's
// keyboard and the desktop use), labelled by name: "gb" is "English (UK)".
func Keyboards() []Option {
	for _, path := range XKBRules {
		f, err := os.Open(path)
		if err != nil {
			continue
		}
		defer f.Close()
		var out []Option
		in := false
		sc := bufio.NewScanner(f)
		for sc.Scan() {
			line := sc.Text()
			if strings.HasPrefix(line, "!") {
				in = strings.TrimSpace(line) == "! layout"
				continue
			}
			if !in || strings.TrimSpace(line) == "" {
				continue
			}
			code, label, ok := strings.Cut(strings.TrimSpace(line), " ")
			if !ok {
				continue
			}
			out = append(out, Option{Value: code, Label: strings.TrimSpace(label)})
		}
		sort.SliceStable(out, func(i, j int) bool { return out[i].Label < out[j].Label })
		if len(out) > 0 {
			return out
		}
	}
	return []Option{{Value: "gb", Label: "English (UK)"}, {Value: "us", Label: "English (US)"}}
}

// consoleNames are the XKB layouts whose Linux console keymap has another
// name; everything else is tried under its own name. It must match
// generation.ConsoleKeymaps, which sets the installed system's console
// (this package can't import that one: config imports this package), and
// a test checks that they do.
var consoleNames = map[string]string{
	"gb":    "uk",
	"se":    "sv-latin1",
	"dk":    "dk-latin1",
	"no":    "no-latin1",
	"ch":    "fr_CH",
	"latam": "la-latin1",
	"br":    "br-abnt2",
	"pt":    "pt-latin1",
	"jp":    "jp106",
}

// ConsoleKeymap is the console keymap for an XKB layout: its known console
// name, else its own name if the console has a keymap by that name, else
// "us", so the console always has a usable layout.
func ConsoleKeymap(layout string) string {
	if k, ok := consoleNames[layout]; ok {
		return k
	}
	found := ""
	_ = filepath.WalkDir(ConsoleKeymaps, func(p string, d os.DirEntry, err error) error {
		if err == nil && !d.IsDir() && strings.TrimSuffix(d.Name(), ".map.gz") == layout {
			found = layout
			return filepath.SkipAll
		}
		return nil
	})
	if found != "" {
		return found
	}
	return "us"
}

// ApplyKeyboard sets the live system's layout as it is chosen, so the
// password typed for the new system is typed on the layout it will be
// typed on afterwards. On the live desktop it asks Titanium (which
// watches KeyboardRequest; see cmd/titanium/keyboard.go); on the bare
// console, where there are no graphics, loadkeys does it. A failure only
// means typing keeps the old layout, so it is reported but nothing
// depends on it.
func ApplyKeyboard(layout string) error {
	if _, err := os.Stat(filepath.Dir(KeyboardRequest)); err == nil && os.Getenv("ESCAPEMENT_DESKTOP") != "" {
		return os.WriteFile(KeyboardRequest, []byte(layout+"\n"), 0o644)
	}
	return exec.Command("loadkeys", ConsoleKeymap(layout)).Run()
}

// KeyboardRequest is where Titanium takes a layout to switch to.
const KeyboardRequest = "/run/escapement/keyboard-now"
