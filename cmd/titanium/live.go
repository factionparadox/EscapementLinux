package main

import (
	"github.com/factionparadox/EscapementLinux/internal/titanium/launch"
)

// The live image (system(live = True) in its config.star): the person
// trying Escapement gets the whole desktop, with the installer open in a
// window two cells wide, and "Install Escapement" in the search to open
// it again. The screen doesn't lock (there's no password to unlock it
// with; the live config says lock_after = "").

// installerID is the installer window's app ID (crystal --class).
const installerID = "escapement-installer"

// startLive lists the live-only apps and opens the installer.
func (t *Titanium) startLive() {
	launch.Live = true
	neverLock = true
	spawn("escapement-install-window")
}
