package generation

import (
	"strings"
	"testing"
)

// Packages' sysusers.d accounts are added with stable numbers, without
// touching the accounts already there.
func TestSysusers(t *testing.T) {
	tree := Tree{
		"etc/passwd": {Contents: "root:x:0:0:root:/root:/bin/bash\n", Mode: 0o644},
		"etc/group":  {Contents: "root:x:0:\naudio:x:11:\n", Mode: 0o644},
		"etc/shadow": {Contents: "root:!:1::::::\n", Mode: 0o600},
	}
	out := tree.WithSysusers(map[string]string{
		"dbus.conf":  `u dbus 81 "System Message Bus"` + "\n",
		"rtkit.conf": "u rtkit - \"RealtimeKit\" /proc\nm rtkit audio\n",
		"root.conf":  "u root 0 \"Super User\" /root\n",
	})
	pw := out["etc/passwd"].Contents
	for _, want := range []string{"root:x:0:0:root:/root:/bin/bash", "dbus:x:81:81:System Message Bus:/:/usr/bin/nologin", "rtkit:x:999:999:RealtimeKit:/proc:"} {
		if !strings.Contains(pw, want) {
			t.Errorf("passwd lacks %q:\n%s", want, pw)
		}
	}
	if !strings.Contains(out["etc/group"].Contents, "audio:x:11:rtkit") {
		t.Errorf("rtkit isn't in audio:\n%s", out["etc/group"].Contents)
	}
	if !strings.Contains(out["etc/shadow"].Contents, "dbus:!:") {
		t.Error("dbus isn't locked in shadow")
	}
	if out["etc/shadow"].Mode != 0o600 {
		t.Error("shadow lost its mode")
	}
}
