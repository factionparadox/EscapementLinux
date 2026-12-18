package generation

import "testing"

// A file of the person's inside a folder the packages fill sits beside
// theirs; one in place of a package's replaces it.
func TestProfileFilesMerge(t *testing.T) {
	profile := map[string][]string{
		"etc":          {"hosts", "sysctl.d", "pam.d"},
		"etc/sysctl.d": {"10-escapement.conf", "50-default.conf"},
	}
	dirs := map[string]bool{"etc/sysctl.d": true, "etc/pam.d": true}
	tree := Tree{
		"etc/hosts":                 {Contents: "mine\n"},
		"etc/sysctl.d/99-mine.conf": {Contents: "vm.swappiness = 10\n"},
	}
	out := tree.WithProfileFiles("/store/p", func(s string) []string { return profile[s] },
		func(s string) bool { return dirs[s] }, []string{"modprobe"})
	want := map[string]string{
		"etc/hosts":                       "", // mine, not a link
		"etc/sysctl.d/10-escapement.conf": "/store/p/etc/sysctl.d/10-escapement.conf",
		"etc/sysctl.d/50-default.conf":    "/store/p/etc/sysctl.d/50-default.conf",
		"etc/pam.d":                       "/store/p/etc/pam.d", // untouched: one link
		"sbin/modprobe":                   "/usr/bin/modprobe",
	}
	for p, link := range want {
		if out[p].Link != link {
			t.Errorf("%s → %q, want %q", p, out[p].Link, link)
		}
	}
	if out["etc/hosts"].Contents != "mine\n" || out["etc/sysctl.d/99-mine.conf"].Contents == "" {
		t.Error("the person's files were lost")
	}
	if _, ok := out["etc/sysctl.d"]; ok {
		t.Error("etc/sysctl.d linked whole, hiding the person's file")
	}
}
