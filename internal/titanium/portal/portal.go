// Package portal tells programs whether Titanium is light or dark, and its
// accent colour, the freedesktop way: the Settings interface of the desktop
// portal (org.freedesktop.portal.Desktop), namespace
// org.freedesktop.appearance. kitty (so Crystal), GTK, libadwaita, Firefox,
// Chromium and Qt all read it at start and follow its SettingChanged signal,
// so changing the look in Settings changes them at once.
//
// Titanium serves it (Serve, then Set when the look changes); Scrape and
// the lock screen read it (Read) and follow it (Watch) like any program.
//
// Only the Settings interface is served. Escapement has no Flatpak, so the
// portal's other interfaces (file choosers for sandboxed programs, screen
// sharing…) aren't needed; programs that look for one find it missing and
// use their own, as they would on a desktop without a portal.
//
// Files: portal.go only.
package portal

import (
	"encoding/json"
	"os"
	"sync"

	"github.com/godbus/dbus/v5"
	"github.com/godbus/dbus/v5/introspect"
	"github.com/godbus/dbus/v5/prop"

	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
)

const (
	busName   = "org.freedesktop.portal.Desktop"
	path      = dbus.ObjectPath("/org/freedesktop/portal/desktop")
	iface     = "org.freedesktop.portal.Settings"
	namespace = "org.freedesktop.appearance"
)

// The color-scheme values the specification gives.
const (
	noPreference uint32 = 0
	preferDark   uint32 = 1
	preferLight  uint32 = 2
)

// Look is what's served: "light" or "dark", and the accent as "#RRGGBB".
type Look struct {
	Mode   string `json:"mode"`
	Accent string `json:"accent"`
}

// Service is the served portal. Its methods are safe from any goroutine:
// godbus calls them on its own.
type Service struct {
	mu   sync.Mutex
	look Look
	conn *dbus.Conn
}

// Serve claims the portal's name on the session bus and serves look. It
// fails if something else (xdg-desktop-portal, if someone installed it)
// already has the name; programs then get their answer from that instead.
func Serve(look Look) (*Service, error) {
	conn, err := dbus.ConnectSessionBus()
	if err != nil {
		return nil, err
	}
	s := &Service{look: look, conn: conn}
	if err := conn.ExportMethodTable(map[string]any{
		"Read":    s.read,
		"ReadOne": s.readOne,
		"ReadAll": s.readAll,
	}, path, iface); err != nil {
		conn.Close()
		return nil, err
	}
	// The interface's version, which programs ask for before anything
	// else. 2 is the one with ReadOne.
	if _, err := prop.Export(conn, path, prop.Map{iface: {
		"version": {Value: uint32(2), Emit: prop.EmitFalse},
	}}); err != nil {
		conn.Close()
		return nil, err
	}
	// Introspection, which GTK and Qt use to see what's there.
	node := &introspect.Node{
		Name: string(path),
		Interfaces: []introspect.Interface{
			introspect.IntrospectData,
			prop.IntrospectData,
			{
				Name: iface,
				Methods: []introspect.Method{
					{Name: "ReadAll", Args: []introspect.Arg{
						{Name: "namespaces", Type: "as", Direction: "in"},
						{Name: "value", Type: "a{sa{sv}}", Direction: "out"}}},
					{Name: "Read", Args: []introspect.Arg{
						{Name: "namespace", Type: "s", Direction: "in"},
						{Name: "key", Type: "s", Direction: "in"},
						{Name: "value", Type: "v", Direction: "out"}}},
					{Name: "ReadOne", Args: []introspect.Arg{
						{Name: "namespace", Type: "s", Direction: "in"},
						{Name: "key", Type: "s", Direction: "in"},
						{Name: "value", Type: "v", Direction: "out"}}},
				},
				Signals: []introspect.Signal{{Name: "SettingChanged", Args: []introspect.Arg{
					{Name: "namespace", Type: "s"}, {Name: "key", Type: "s"}, {Name: "value", Type: "v"}}}},
				Properties: []introspect.Property{{Name: "version", Type: "u", Access: "read"}},
			},
		},
	}
	if err := conn.Export(introspect.NewIntrospectable(node), path, "org.freedesktop.DBus.Introspectable"); err != nil {
		conn.Close()
		return nil, err
	}
	reply, err := conn.RequestName(busName, dbus.NameFlagDoNotQueue)
	if err != nil || reply != dbus.RequestNameReplyPrimaryOwner {
		conn.Close()
		if err == nil {
			err = dbus.ErrMsgNoObject // the name is someone else's
		}
		return nil, err
	}
	return s, nil
}

// Set changes what's served, and tells every program listening.
func (s *Service) Set(look Look) {
	s.mu.Lock()
	old := s.look
	s.look = look
	s.mu.Unlock()
	if look.Mode != old.Mode {
		s.conn.Emit(path, iface+".SettingChanged", namespace, "color-scheme", dbus.MakeVariant(scheme(look.Mode)))
	}
	if look.Accent != old.Accent {
		s.conn.Emit(path, iface+".SettingChanged", namespace, "accent-color", dbus.MakeVariant(accent(look.Accent)))
	}
}

// values is the namespace's settings as served now.
func (s *Service) values() map[string]dbus.Variant {
	s.mu.Lock()
	defer s.mu.Unlock()
	return map[string]dbus.Variant{
		"color-scheme": dbus.MakeVariant(scheme(s.look.Mode)),
		"accent-color": dbus.MakeVariant(accent(s.look.Accent)),
		"contrast":     dbus.MakeVariant(uint32(0)), // normal contrast
	}
}

// readAll answers ReadAll: every setting in the namespaces asked for. An
// empty list, or a pattern ending in "*", asks for everything that matches.
func (s *Service) readAll(namespaces []string) (map[string]map[string]dbus.Variant, *dbus.Error) {
	out := map[string]map[string]dbus.Variant{}
	want := len(namespaces) == 0
	for _, ns := range namespaces {
		want = want || matches(ns)
	}
	if want {
		out[namespace] = s.values()
	}
	return out, nil
}

// matches is whether a ReadAll pattern takes in org.freedesktop.appearance.
func matches(pattern string) bool {
	if pattern == "" || pattern == namespace {
		return true
	}
	n := len(pattern)
	return n > 0 && pattern[n-1] == '*' && len(namespace) >= n-1 && namespace[:n-1] == pattern[:n-1]
}

// readOne answers ReadOne: one setting, as a variant.
func (s *Service) readOne(ns, key string) (dbus.Variant, *dbus.Error) {
	if ns == namespace {
		if v, ok := s.values()[key]; ok {
			return v, nil
		}
	}
	return dbus.Variant{}, dbus.NewError("org.freedesktop.portal.Error.NotFound", []any{"Requested setting not found"})
}

// read answers Read, the older form of ReadOne, which wraps the value in a
// second variant (programs written for it expect that).
func (s *Service) read(ns, key string) (dbus.Variant, *dbus.Error) {
	v, err := s.readOne(ns, key)
	if err != nil {
		return v, err
	}
	return dbus.MakeVariant(v), nil
}

// scheme is a mode as the specification's number.
func scheme(mode string) uint32 {
	switch mode {
	case "dark":
		return preferDark
	case "light":
		return preferLight
	}
	return noPreference
}

// rgbTriple is the accent-color value: red, green and blue from 0 to 1.
type rgbTriple struct{ R, G, B float64 }

// accent is "#RRGGBB" as the specification's triple. One that can't be
// read is outside 0–1, which the specification says means "not set".
func accent(hex string) rgbTriple {
	c, ok := draw.ParseHex(hex)
	if !ok {
		return rgbTriple{-1, -1, -1}
	}
	return rgbTriple{float64(c.R) / 255, float64(c.G) / 255, float64(c.B) / 255}
}

// hexOf turns a triple back into "#RRGGBB", or "" for "not set".
func hexOf(t rgbTriple) string {
	if t.R < 0 || t.R > 1 || t.G < 0 || t.G > 1 || t.B < 0 || t.B > 1 {
		return ""
	}
	b := func(f float64) int { return int(f*255 + 0.5) }
	const digits = "0123456789ABCDEF"
	out := []byte{'#'}
	for _, v := range []int{b(t.R), b(t.G), b(t.B)} {
		out = append(out, digits[v>>4], digits[v&15])
	}
	return string(out)
}

// ── Reading it, as a program ─────────────────────────────────────────────

// Read asks the portal for the look now. ok is false if there's no portal
// (not in a Titanium session), and the caller keeps its own default.
func Read() (look Look, ok bool) {
	conn, err := dbus.ConnectSessionBus()
	if err != nil {
		return Look{}, false
	}
	defer conn.Close()
	return readFrom(conn)
}

// readFrom reads both settings over conn.
func readFrom(conn *dbus.Conn) (Look, bool) {
	obj := conn.Object(busName, path)
	var mode dbus.Variant
	if err := obj.Call(iface+".ReadOne", 0, namespace, "color-scheme").Store(&mode); err != nil {
		return Look{}, false
	}
	look := Look{Mode: "light"}
	if n, _ := mode.Value().(uint32); n == preferDark {
		look.Mode = "dark"
	}
	var acc dbus.Variant
	if err := obj.Call(iface+".ReadOne", 0, namespace, "accent-color").Store(&acc); err == nil {
		var t rgbTriple
		if dbus.Store([]any{acc.Value()}, &t) == nil {
			look.Accent = hexOf(t)
		}
	}
	return look, true
}

// Apply sets draw's palette for a program of Titanium's own (Scrape, the
// lock screen) from the portal, or, with no portal to ask, from
// /etc/escapement/desktop.json as wind wrote it.
func Apply() {
	look, ok := Read()
	if !ok {
		var c struct {
			Look Look `json:"look"`
		}
		if b, err := os.ReadFile("/etc/escapement/desktop.json"); err == nil {
			json.Unmarshal(b, &c)
		}
		look = c.Look
	}
	draw.ApplyLook(look.Mode, look.Accent)
}

// Watch calls changed, from its own goroutine, with the whole look each
// time either setting changes, until the session ends. It returns at once;
// an error means there's no session bus to watch.
func Watch(changed func(Look)) error {
	conn, err := dbus.ConnectSessionBus()
	if err != nil {
		return err
	}
	if err := conn.AddMatchSignal(
		dbus.WithMatchInterface(iface),
		dbus.WithMatchMember("SettingChanged"),
		dbus.WithMatchArg(0, namespace),
	); err != nil {
		conn.Close()
		return err
	}
	ch := make(chan *dbus.Signal, 8)
	conn.Signal(ch)
	go func() {
		for range ch {
			// Read both afresh rather than piecing the signal's value in:
			// one change can come as two signals.
			if look, ok := readFrom(conn); ok {
				changed(look)
			}
		}
	}()
	return nil
}
