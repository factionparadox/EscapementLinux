package store

import (
	"os"
	"regexp"
	"strings"
)

// upstream.go keeps Artix's name out of an Escapement system.
//
// Escapement installs Artix's binary packages as they are, and a few of
// them carry Artix's identity: release files, logos, configuration named
// after it, and one that points debugging tools at Artix's own server.
// As a profile is assembled, those paths in downloaded binary packages
// are left out or renamed here. What the renamed files do is kept (they
// set the boot image's modules, kernel limits, the system's groups); only
// the name changes. Escapement's own package supplies the replacements
// that matter: /usr/lib/os-release, and the shell prompt.
//
// Packages Escapement builds (its own, the AUR's) aren't touched. The
// packages' licence files aren't either: they stay as the licences require.

// upstreamPath says what becomes of one path from a binary package: Drop
// leaves it out; otherwise it's linked at To, and with Comments its "#"
// lines are rewritten to say Escapement (the file is copied, not linked).
type upstreamPath struct {
	Drop     bool
	To       string
	Comments bool
}

var upstreamPaths = map[string]upstreamPath{
	// Debugging tools ask the servers in DEBUGINFOD_URLS for symbols,
	// sending the IDs of the programs being debugged. Artix's is set for
	// every login shell; Escapement sets none.
	"etc/debuginfod/artixlinux.urls": {Drop: true},

	// Artix's identity. Escapement's os-release is /etc/os-release
	// (wind writes it) and /usr/lib/os-release (the escapement package).
	"usr/lib/os-release":                              {Drop: true},
	"etc/artix-release":                               {Drop: true},
	"usr/share/factory/etc/artix-release":             {Drop: true},
	"usr/share/pixmaps/artixlinux-logo.png":           {Drop: true},
	"usr/share/pixmaps/artixlinux-logo.svg":           {Drop: true},
	"usr/share/pixmaps/artixlinux-logo-text.svg":      {Drop: true},
	"usr/share/pixmaps/artixlinux-logo-text-dark.svg": {Drop: true},

	// Artix's bash colours and prompt; Escapement's own is in the
	// escapement package (brand/escapement.bashrc).
	"etc/bash/bashrc.d/artix.bashrc": {Drop: true},

	// Only systemd-tmpfiles reads these, and Escapement has none: this one
	// restores Artix's /etc from a factory copy, which wind does instead.
	"usr/lib/tmpfiles.d/artix.conf": {Drop: true},

	// Configuration that does something, under Escapement's name.
	"etc/dracut.conf.d/01-artix.conf": {To: "etc/dracut.conf.d/01-escapement.conf"},               // no systemd in the boot image
	"usr/lib/sysctl.d/10-artix.conf":  {To: "usr/lib/sysctl.d/10-escapement.conf"},                // inotify and memory-map limits
	"usr/lib/sysusers.d/artix.conf":   {To: "usr/lib/sysusers.d/escapement.conf", Comments: true}, // the system's groups
}

// upstreamRename is where rel from a binary package goes in a profile:
// to, or nothing if dropped, and whether its comments are rewritten.
func upstreamRename(rel string) (to string, comments, keep bool) {
	u, ok := upstreamPaths[rel]
	switch {
	case !ok:
		return rel, false, true
	case u.Drop:
		return "", false, false
	}
	return u.To, u.Comments, true
}

var artixWord = regexp.MustCompile(`(?i)artix(\s*linux)?`)

// copyRewritingComments copies a configuration file, rewriting "Artix" to
// "Escapement" in its comment lines. Lines that aren't comments are kept
// exactly: they're what the file does.
func copyRewritingComments(from, to string) error {
	b, err := os.ReadFile(from)
	if err != nil {
		return err
	}
	lines := strings.SplitAfter(string(b), "\n")
	for i, l := range lines {
		if strings.HasPrefix(strings.TrimSpace(l), "#") {
			lines[i] = artixWord.ReplaceAllStringFunc(l, func(w string) string {
				if w[0] == 'A' {
					return "Escapement"
				}
				return "escapement"
			})
		}
	}
	return os.WriteFile(to, []byte(strings.Join(lines, "")), 0o644)
}
