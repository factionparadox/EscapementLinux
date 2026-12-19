package main

import (
	"log"
	"os"
	"path/filepath"
	"strings"
)

// applook.go points other people's programs at Titanium's theme where they
// only read the person's own settings, not the system's:
//
//   - libadwaita apps take no theme at all, but load ~/.config/gtk-4.0/
//     gtk.css, so that imports Titanium's libadwaita.css (which follows
//     light and dark itself, through the portal);
//   - qt6ct reads only ~/.config/qt6ct/qt6ct.conf, so that names Titanium's
//     colour scheme for the look in use, and Titanium's icons.
//
// Each file is written only if it isn't there, or is still Titanium's: a
// gtk.css or qt6ct.conf the person has made their own is left alone.
// (GTK 3, GTK 4 and the cursors are set for everyone, in /etc/gtk-*/
// settings.ini and titanium-session.)

// Where the theme is installed (the escapement package).
const (
	adwaitaCSS = "/usr/share/themes/Titanium/gtk-4.0/libadwaita.css"
	qtColours  = "/usr/share/qt6ct/colors"
)

// gtkCSS is what a person's gtk.css holds while it's Titanium's.
const gtkCSS = `/* Titanium's look for libadwaita apps. Titanium wrote this file and keeps
 * it; to make it your own, delete these lines and write what you like. */
@import url("file://` + adwaitaCSS + `");
`

// keepAppLook writes the person's files for the look (mode "light" or
// "dark") where they're missing or still Titanium's.
func keepAppLook(mode string) {
	home, err := os.UserConfigDir()
	if err != nil {
		return
	}
	if _, err := os.Stat(adwaitaCSS); err == nil {
		ours(filepath.Join(home, "gtk-4.0/gtk.css"), "Titanium wrote this file", gtkCSS)
	}
	if mode != "dark" {
		mode = "light"
	}
	if _, err := os.Stat(qtColours); err == nil {
		ours(filepath.Join(home, "qt6ct/qt6ct.conf"), "colors/Titanium-", qtConf(mode))
	}
}

// ours writes text to path if there's nothing there, or what's there
// carries mark (it's Titanium's own, so kept up to date).
func ours(path, mark, text string) {
	b, err := os.ReadFile(path)
	if err == nil && (!strings.Contains(string(b), mark) || string(b) == text) {
		return // the person's own, or already right
	}
	if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
		log.Print(err)
		return
	}
	if err := os.WriteFile(path, []byte(text), 0o644); err != nil {
		log.Print(err)
	}
}

// qtConf is qt6ct's settings: Titanium's colours for the look, its icons,
// Fusion (Qt's own plain style, which takes the colours whole), and the
// system typeface.
func qtConf(mode string) string {
	return `[Appearance]
color_scheme_path=` + qtColours + `/Titanium-` + mode + `.conf
custom_palette=true
icon_theme=Titanium
standard_dialogs=default
style=Fusion

[Fonts]
fixed="BlexMono Nerd Font Mono,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
general="TeX Gyre Heros,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
`
}
