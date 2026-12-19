// Package gtktheme writes Titanium as a theme for other people's
// programs: GTK 3, GTK 4 (plain and libadwaita) and Qt, light and dark,
// from the same palette the desktop draws itself with (internal/titanium/
// draw), so an app's window reads as part of the desktop around it.
//
// It doesn't start from nothing. Each GTK theme loads GTK's own default
// (Adwaita for GTK 3, Default for GTK 4) and lays Titanium over it: every
// widget then still works and has all its states, and what Titanium
// changes is how they look:
//
//   - colours: the titanium greys, white (light) or graphite (dark) where
//     you read and type, ink for text;
//   - buttons are keys, as Titanium's own: a face, a darker lower edge,
//     and pressed in dark when on;
//   - switches are slide switches with a square ridged knob, progress is a
//     segmented meter, sliders have square knobs: Rams, not a phone;
//   - red only marks where the keyboard is (the focus ring, the chosen row
//     in a sidebar or menu, the open tab) and the one thing to do (a
//     suggested action);
//   - square corners, no drop shadows: windows sit on the plane under
//     Titanium's own title bars.
//
// libadwaita apps take no theme, but do read the person's own gtk.css:
// libadwaita.css is written for that, and Titanium points each person's
// ~/.config/gtk-4.0/gtk.css at it.
package gtktheme

import (
	"fmt"
	"image/color"
	"os"
	"path/filepath"
	"strings"
)

// Palette is the desktop's colours, as "#rrggbb".
type Palette struct {
	Plane, Panel, PanelEdge, PanelRule string
	Cellbg, Face, Field, Rule          string
	Ink, Muted, Paper, Red, MarkRed    string
	Dark                               bool
}

// Hex is a colour as "#rrggbb".
func Hex(c color.RGBA) string { return fmt.Sprintf("#%02x%02x%02x", c.R, c.G, c.B) }

// Write writes the theme into dir (usr/share/themes/Titanium): index.theme,
// gtk-3.0 and gtk-4.0, each with gtk.css (light) and gtk-dark.css, and
// gtk-4.0/libadwaita.css (both looks, by the system's preference).
func Write(dir string, light, dark Palette) error {
	files := map[string]string{
		"index.theme": indexTheme,
		"gtk-3.0/gtk.css": head("GTK 3, light") +
			`@import url("resource:///org/gtk/libgtk/theme/Adwaita/gtk-contained.css");` + "\n" + Widgets(light, gtk3),
		"gtk-3.0/gtk-dark.css": head("GTK 3, dark") +
			`@import url("resource:///org/gtk/libgtk/theme/Adwaita/gtk-contained-dark.css");` + "\n" + Widgets(dark, gtk3),
		"gtk-4.0/gtk.css": head("GTK 4, light") +
			`@import url("resource:///org/gtk/libgtk/theme/Default/Default-light.css");` + "\n" + Widgets(light, gtk4),
		"gtk-4.0/gtk-dark.css": head("GTK 4, dark") +
			`@import url("resource:///org/gtk/libgtk/theme/Default/Default-dark.css");` + "\n" + Widgets(dark, gtk4),
		"gtk-4.0/libadwaita.css": head("libadwaita, both looks; ~/.config/gtk-4.0/gtk.css imports it") +
			adwaitaColours(light) + Widgets(light, adw) +
			"\n@media (prefers-color-scheme: dark) {\n" + adwaitaColours(dark) + Widgets(dark, adw) + "}\n",
	}
	for name, text := range files {
		p := filepath.Join(dir, name)
		if err := os.MkdirAll(filepath.Dir(p), 0o755); err != nil {
			return err
		}
		if err := os.WriteFile(p, []byte(text), 0o644); err != nil {
			return err
		}
	}
	return nil
}

func head(what string) string {
	return "/* Titanium, Escapement's theme: " + what + ".\n * Written by titanium-icons gtk from the desktop's palette; don't edit,\n * it's made afresh with each escapement package. */\n\n"
}

const indexTheme = `[Desktop Entry]
Type=X-GNOME-Metatheme
Name=Titanium
Comment=Escapement's theme: titanium greys, keys for buttons, one red

[X-GNOME-Metatheme]
GtkTheme=Titanium
IconTheme=Titanium
CursorTheme=Titanium
`

// Which GTK a stylesheet is for: the selectors differ a little.
type toolkit int

const (
	gtk3 toolkit = iota
	gtk4
	adw
)

// adwaitaColours sets libadwaita's named colours (its CSS variables, from
// libadwaita 1.6) to the palette's. The accent is left to the portal,
// which Titanium serves from config.star's look(accent = …).
func adwaitaColours(p Palette) string {
	v := map[string]string{
		"window-bg-color":            p.Panel,
		"window-fg-color":            p.Ink,
		"view-bg-color":              p.Field,
		"view-fg-color":              p.Ink,
		"headerbar-bg-color":         p.Face,
		"headerbar-fg-color":         p.Ink,
		"headerbar-border-color":     p.Rule,
		"headerbar-backdrop-color":   p.Face,
		"headerbar-shade-color":      "transparent",
		"sidebar-bg-color":           p.Panel,
		"sidebar-fg-color":           p.Ink,
		"sidebar-backdrop-color":     p.Panel,
		"sidebar-border-color":       p.Rule,
		"sidebar-shade-color":        "transparent",
		"secondary-sidebar-bg-color": p.Cellbg,
		"secondary-sidebar-fg-color": p.Ink,
		"card-bg-color":              p.Face,
		"card-fg-color":              p.Ink,
		"card-shade-color":           p.Rule,
		"dialog-bg-color":            p.Panel,
		"dialog-fg-color":            p.Ink,
		"popover-bg-color":           p.Panel,
		"popover-fg-color":           p.Ink,
		"popover-shade-color":        "transparent",
		"thumbnail-bg-color":         p.Face,
		"thumbnail-fg-color":         p.Ink,
		"shade-color":                "transparent",
		"scrollbar-outline-color":    "transparent",
		"destructive-bg-color":       p.MarkRed,
		"destructive-fg-color":       "#ffffff",
		"destructive-color":          p.MarkRed,
	}
	var b strings.Builder
	b.WriteString(":root {\n")
	for _, k := range sortedKeys(v) {
		fmt.Fprintf(&b, "  --%s: %s;\n", k, v[k])
	}
	b.WriteString("}\n")
	return b.String()
}

func sortedKeys(m map[string]string) []string {
	keys := make([]string, 0, len(m))
	for k := range m {
		keys = append(keys, k)
	}
	for i := 1; i < len(keys); i++ { // insertion sort: a few dozen keys
		for j := i; j > 0 && keys[j] < keys[j-1]; j-- {
			keys[j], keys[j-1] = keys[j-1], keys[j]
		}
	}
	return keys
}

// Widgets is the stylesheet laid over GTK's own: Titanium's widgets in a
// palette. Selectors that only one GTK has are harmless in the other.
func Widgets(p Palette, tk toolkit) string {
	r := strings.NewReplacer(
		"{plane}", p.Plane, "{panel}", p.Panel, "{edge}", p.PanelEdge, "{panelrule}", p.PanelRule,
		"{cell}", p.Cellbg, "{face}", p.Face, "{field}", p.Field, "{rule}", p.Rule,
		"{ink}", p.Ink, "{muted}", p.Muted, "{paper}", p.Paper, "{red}", p.Red, "{markred}", p.MarkRed,
	)
	css := common
	switch tk {
	case gtk3:
		css += only3
	default:
		css += only4
	}
	return r.Replace(css)
}

// common is every GTK's: colours and shapes on the widgets they share.
const common = `
/* ── The window: the metal, with white (or graphite) where you read ── */
window, .background, dialog, messagedialog .dialog-vbox {
  background-color: {panel};
  color: {ink};
}
window.csd, window.csd > .titlebar, decoration, window.csd decoration,
window.solid-csd, window.maximized, window.tiled {
  /* Square: Titanium's title bar sits square over every window. */
  border-radius: 0;
  box-shadow: none;
}
.view, textview text, iconview, treeview.view, list, listview, columnview,
gridview, .content-view, scrolledwindow > viewport > list {
  background-color: {field};
  color: {ink};
}
label.dim-label, .dim-label, .subtitle, label.caption, .caption {
  color: {muted};
  opacity: 1;
}
separator {
  background-color: {rule};
  min-width: 1px;
  min-height: 1px;
}
*:selected, selection, textview text selection, entry selection, label selection {
  background-color: {ink};
  color: {paper};
}
/* The keyboard is where the red is. */
*:focus-visible, *:focus {
  outline-color: alpha({red}, 0.9);
}

/* ── The header bar: a title bar's face, ruled off ── */
headerbar, .titlebar:not(headerbar) {
  background: {face};
  color: {ink};
  border: none;
  border-bottom: 1px solid {rule};
  box-shadow: none;
  border-radius: 0;
}
headerbar:backdrop, .titlebar:backdrop {
  background: {face};
  color: {muted};
}
headerbar .title, .titlebar .title, windowtitle .title {
  font-weight: bold;
}

/* ── Buttons are keys: a face, its lower edge darker, pressed in dark ── */
button {
  background: {panel};
  background-image: none;
  color: {ink};
  border: 1px solid {rule};
  border-radius: 4px;
  box-shadow: inset 0 -3px {edge};
  text-shadow: none;
  -gtk-icon-shadow: none;
}
button:hover {
  background: {face};
}
button:active, button:checked {
  background: {ink};
  color: {paper};
  box-shadow: none;
  border-color: {ink};
}
button:disabled {
  background: {cell};
  color: {rule};
  box-shadow: none;
}
button.flat, headerbar button.flat, button.image-button.flat {
  background: transparent;
  border-color: transparent;
  box-shadow: none;
}
button.flat:hover {
  background: {cell};
}
button.flat:checked, button.flat:active {
  background: {ink};
  color: {paper};
}
button.suggested-action, button.default {
  background: {red};
  color: #ffffff;
  border-color: {markred};
  box-shadow: inset 0 -3px {markred};
}
button.suggested-action:hover {
  background: shade({red}, 1.06);
}
button.destructive-action {
  background: {ink};
  color: {paper};
  border-color: {ink};
  box-shadow: inset 0 -3px {markred};
}
button.circular, button.pill {
  border-radius: 4px; /* no pills here */
}
button.titlebutton, windowcontrols button {
  background: transparent;
  border-color: transparent;
  box-shadow: none;
  border-radius: 3px;
}
button.titlebutton:hover, windowcontrols button:hover {
  background: {red};
  color: #ffffff;
}

/* ── Text boxes: white, ruled; red round the one being typed in ── */
entry, spinbutton:not(.vertical), searchbar entry {
  background: {field};
  color: {ink};
  border: 1px solid {rule};
  border-radius: 3px;
  box-shadow: none;
}
entry:focus, entry:focus-within, spinbutton:focus-within, spinbutton.vertical:focus-within {
  border-color: {red};
  box-shadow: inset 0 0 0 1px {red};
  outline: none;
}
entry:disabled {
  background: {cell};
  color: {muted};
}

/* ── The slide switch: a track, dark when on, with a square ridged knob ── */
switch {
  background: {cell};
  border: 1px solid {rule};
  border-radius: 4px;
  box-shadow: none;
  min-height: 22px;
}
switch:checked {
  background: {ink};
  border-color: {ink};
}
switch:checked slider, switch:checked:hover slider {
  border-color: {ink};
}
switch slider {
  margin: 0;
  background-color: {panel};
  background-image: linear-gradient(to right,
    transparent 38%, {panelrule} 38%, {panelrule} 42%, transparent 42%,
    transparent 48%, {panelrule} 48%, {panelrule} 52%, transparent 52%,
    transparent 58%, {panelrule} 58%, {panelrule} 62%, transparent 62%);
  border: 1px solid {rule};
  border-radius: 3px;
  box-shadow: inset 0 -3px {edge};
  min-width: 22px;
  min-height: 20px;
}

/* ── Ticks and choices: squares and rings, ink when on ── */
check, radio, checkbutton check, radiobutton radio {
  background: {field};
  background-image: none;
  border: 1px solid {muted};
  box-shadow: none;
  color: {paper};
}
check { border-radius: 2px; }
check:checked, radio:checked, check:indeterminate {
  background: {ink};
  border-color: {ink};
  color: {paper};
}

/* ── Levels: a meter of ink segments, a square knob ── */
progressbar trough, levelbar trough, scale trough {
  background: {cell};
  border: 1px solid {rule};
  border-radius: 2px;
  box-shadow: none;
}
/* Thick enough to read as a meter, not a hairline. */
progressbar.horizontal trough, progressbar.horizontal progress { min-height: 10px; }
progressbar.vertical trough, progressbar.vertical progress { min-width: 10px; }
scale.horizontal trough { min-height: 6px; }
scale.vertical trough { min-width: 6px; }
progressbar progress, levelbar block.filled, levelbar block.full, levelbar block.high {
  background-color: transparent;
  background-image: repeating-linear-gradient(to right, {ink} 0px, {ink} 10px, transparent 10px, transparent 13px);
  border: none;
  border-radius: 0;
  box-shadow: none;
}
levelbar block.low { background: {red}; }
levelbar block.empty { background: {cell}; }
scale highlight, scale trough highlight {
  background-color: {ink};
  background-image: none;
  border: none;
  border-radius: 2px;
}
scale slider {
  background: {panel};
  border: 1px solid {rule};
  border-radius: 3px;
  box-shadow: inset 0 -2px {edge};
  min-width: 16px;
  min-height: 16px;
}
scale slider:hover { background: {face}; }

/* ── Lists and sidebars: the chosen row marked as in Controls ── */
row:selected, .navigation-sidebar > row:selected, placessidebar row:selected,
list > row:selected, listview > row:selected {
  background-color: {face};
  color: {ink};
  box-shadow: inset 3px 0 {red};
}
row:selected label, row:selected image {
  color: {ink};
}
row:hover:not(:selected) {
  background-color: alpha({cell}, 0.7);
}
.sidebar, .navigation-sidebar, placessidebar, stacksidebar {
  background-color: {panel};
  border-color: {rule};
}

/* ── Menus and popovers: pressed metal, red at the row you're on ── */
popover, popover.background, popover > contents, menu, .menu, .context-menu {
  background-color: {panel};
  color: {ink};
  border: 1px solid {rule};
  border-radius: 8px;
  box-shadow: inset 0 -3px {edge};
}
popover > arrow { background-color: {panel}; border: 1px solid {rule}; }
menu menuitem:hover, .menu menuitem:hover, popover modelbutton:hover,
popover row:hover, popover.menu contents row:selected {
  background-color: {face};
  color: {ink};
  box-shadow: inset 3px 0 {red};
}
menubar {
  background: {panel};
  box-shadow: inset 0 -1px {rule};
}
menubar > menuitem:hover, menubar > item:hover {
  background: {ink};
  color: {paper};
}

/* ── Tooltips: the time block's ink ── */
tooltip, tooltip.background {
  background-color: {ink};
  color: {paper};
  border-radius: 3px;
  border: none;
  box-shadow: none;
}
tooltip * { color: {paper}; }

/* ── Scrollbars: plain bars, square-ended ── */
scrollbar {
  background: transparent;
  border: none;
}
scrollbar slider {
  /* Colour and corners only: each GTK sizes its own scrollbars, with
     negative margins balanced by a transparent border, so a size or a
     border set here would drive them below nothing. */
  background-color: {rule};
  border-radius: 2px;
}
scrollbar slider:hover { background-color: {muted}; }
scrollbar slider:active { background-color: {ink}; }

/* ── Tabs: the open one marked with a red strip, as a focused title bar ── */
notebook > header, tabbar .box {
  background: {panel};
  border-color: {rule};
}
notebook > header tab, tabbar tab {
  color: {muted};
  border-radius: 0;
}
notebook > header tab:checked, tabbar tab:selected,
notebook > header.top > tabs > tab:checked, notebook > header.bottom > tabs > tab:checked,
notebook > header.left > tabs > tab:checked, notebook > header.right > tabs > tab:checked {
  background: {face};
  color: {ink};
  box-shadow: inset 0 3px {red};
}
notebook > header.top > tabs > tab:hover:not(:checked), notebook > header.bottom > tabs > tab:hover:not(:checked),
notebook > header.left > tabs > tab:hover:not(:checked), notebook > header.right > tabs > tab:hover:not(:checked) {
  box-shadow: inset 0 3px {rule};
}
notebook > stack:not(:only-child) { background: {field}; }

/* ── An unfocused window ("backdrop"): the same, quieter, never GTK's
   own blue. GTK's own rules for it are more particular than the ones
   above, so each is matched here. ── */
button:backdrop, headerbar button:backdrop, .titlebar button:backdrop {
  background: {panel};
  color: {muted};
  border-color: {rule};
  box-shadow: inset 0 -3px {edge};
}
button:checked:backdrop, button:active:backdrop {
  background: {muted};
  color: {paper};
  border-color: {muted};
  box-shadow: none;
}
button.flat:backdrop, headerbar button.flat:backdrop, button.titlebutton:backdrop,
windowcontrols button:backdrop {
  background: transparent;
  border-color: transparent;
  box-shadow: none;
}
button:disabled:backdrop {
  background: {cell};
  color: {rule};
  box-shadow: none;
}
button.suggested-action:backdrop, headerbar button.suggested-action:backdrop,
.titlebar button.suggested-action:backdrop, button.default:backdrop {
  background: {red};
  color: #ffffff;
  border-color: {markred};
  box-shadow: inset 0 -3px {markred};
}
button.destructive-action:backdrop, headerbar button.destructive-action:backdrop {
  background: {ink};
  color: {paper};
  border-color: {ink};
  box-shadow: inset 0 -3px {markred};
}
entry:backdrop, spinbutton:backdrop {
  background: {field};
  color: {muted};
  border-color: {rule};
  box-shadow: none;
}
switch:backdrop {
  background: {cell};
  border-color: {rule};
}
switch:checked:backdrop {
  background: {muted};
  border-color: {muted};
}
switch:backdrop slider, switch slider:backdrop {
  background-color: {panel};
  border-color: {rule};
}
switch:checked:backdrop slider, switch:checked slider:backdrop {
  border-color: {muted};
}
check:backdrop, radio:backdrop {
  background: {field};
  background-image: none;
  border-color: {rule};
}
check:checked:backdrop, radio:checked:backdrop, check:indeterminate:backdrop {
  background: {muted};
  border-color: {muted};
  color: {paper};
}
scale highlight:backdrop, scale trough highlight:backdrop {
  background-color: {muted};
  background-image: none;
}
progressbar progress:backdrop {
  background-color: transparent;
  background-image: repeating-linear-gradient(to right, {muted} 0px, {muted} 10px, transparent 10px, transparent 13px);
}
*:selected:backdrop, selection:backdrop, entry selection:backdrop, textview text selection:backdrop {
  background-color: {muted};
  color: {paper};
}

/* ── Frames and cards ── */
frame > border, .frame, .card, list.boxed-list, .boxed-list {
  border: 1px solid {rule};
  border-radius: 4px;
  box-shadow: none;
}
`

// only3 is GTK 3's: its own names for some of the same things.
const only3 = `
treeview.view:selected, treeview.view:selected:focus {
  background-color: {ink};
  color: {paper};
}
treeview.view header button {
  background: {panel};
  border-radius: 0;
  box-shadow: inset 0 -1px {rule};
}
.titlebar .title { font-weight: bold; }
`

// only4 is GTK 4's and libadwaita's.
const only4 = `
columnview > listview > row:selected, gridview > child:selected {
  background-color: {face};
  color: {ink};
  box-shadow: inset 3px 0 {red};
}
columnview > header > button {
  background: {panel};
  border-radius: 0;
  box-shadow: inset 0 -1px {rule};
}
toast {
  background-color: {ink};
  color: {paper};
  border-radius: 4px;
}
.osd, .app-notification {
  background-color: alpha({ink}, 0.92);
  color: {paper};
}
`

// QtScheme is a qt6ct colour scheme (usr/share/qt6ct/colors/NAME.conf):
// QPalette's colours in its role order, for active, inactive and disabled
// windows.
func QtScheme(p Palette) string {
	// WindowText, Button, Light, Midlight, Dark, Mid, Text, BrightText,
	// ButtonText, Base, Window, Shadow, Highlight, HighlightedText, Link,
	// LinkVisited, AlternateBase, NoRole, ToolTipBase, ToolTipText,
	// PlaceholderText, Accent.
	roles := func(text, muted string) string {
		return strings.Join([]string{
			text, p.Panel, p.Face, p.Cellbg, p.PanelEdge, p.Rule, text, "#ffffff",
			text, p.Field, p.Panel, p.PanelRule, p.Ink, p.Paper, p.Red,
			p.MarkRed, p.Cellbg, p.Panel, p.Ink, p.Paper,
			muted, p.Red,
		}, ", ")
	}
	return "[ColorScheme]\n" +
		"active_colors=" + roles(p.Ink, p.Muted) + "\n" +
		"inactive_colors=" + roles(p.Ink, p.Muted) + "\n" +
		"disabled_colors=" + roles(p.Muted, p.Rule) + "\n"
}
