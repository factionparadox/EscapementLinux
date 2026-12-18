package main

import "testing"

// The patterns aur2star adapts with: GitHub tag tarballs (pinned with git
// instead) and other inits' packages (left out).
func TestPatterns(t *testing.T) {
	m := githubArchive.FindStringSubmatch("https://github.com/ProtonVPN/proton-vpn-daemon/archive/refs/tags/v0.13.5.tar.gz")
	if m == nil || m[1] != "ProtonVPN" || m[2] != "proton-vpn-daemon" || m[3] != "v0.13.5" {
		t.Errorf("tag tarball: %q", m)
	}
	if githubArchive.MatchString("https://github.com/o/r/releases/download/v1/r.tar.gz") {
		t.Error("a release file isn't a tag's tarball")
	}
	for n, want := range map[string]bool{"openrc": true, "dbus-openrc": true, "systemd": true, "init-iwd": true,
		"python-dbus": false, "proton-vpn-daemon": false, "runit-rc": false} {
		if initRe.MatchString(n) != want {
			t.Errorf("%s: init? %v", n, !want)
		}
	}
	if m := vcsFragment.FindStringSubmatch("tag=v4.2"); m == nil || m[1] != "tag" || m[2] != "v4.2" {
		t.Errorf("fragment: %q", m)
	}
}
