package config

import "testing"

// The installer's layout: a name to a line, each with a comment.
const installerStyle = `# Escapement system config
# For this Framework's hardware:
packages(
    "amd-ucode",  # processor microcode
    "mesa",  # graphics
)

# writing
packages("libreoffice-fresh", "hunspell-en_gb")  # the office
`

func TestAddPackages(t *testing.T) {
	out, added, err := AddPackages("config.star", []byte(installerStyle), []string{"vlc", "mesa"})
	if err != nil {
		t.Fatal(err)
	}
	if len(added) != 1 || added[0] != "vlc" {
		t.Fatalf("added %v (mesa is already there)", added)
	}
	want := installerStyle + "\n" + addedMark + "\npackages(\"vlc\")\n"
	if string(out) != want {
		t.Fatalf("got\n%s", out)
	}
	// A second add goes into the same call.
	out, _, _ = AddPackages("config.star", out, []string{"gimp", "firefox"})
	want = installerStyle + "\n" + addedMark + "\npackages(\"vlc\", \"gimp\", \"firefox\")\n"
	if string(out) != want {
		t.Fatalf("second add:\n%s", out)
	}
	if _, err := LoadSource("c", append([]byte("system(hostname = \"x\", timezone = \"UTC\", keyboard = \"gb\")\nuser(\"x\", password_hash = \"!\")\n"), out...)); err != nil {
		t.Fatalf("result doesn't load: %v", err)
	}
}

// Moved by hand into a one-to-a-line call under the mark, adds follow
// that style, and a comment after the last name doesn't get a comma.
func TestAddPackagesOneToALine(t *testing.T) {
	src := addedMark + "\npackages(\n    \"vlc\"  # video\n)\n"
	out, _, err := AddPackages("config.star", []byte(src), []string{"gimp"})
	if err != nil {
		t.Fatal(err)
	}
	want := addedMark + "\npackages(\n    \"vlc\",  # video\n    \"gimp\",\n)\n"
	if string(out) != want {
		t.Fatalf("got\n%q\nwant\n%q", out, want)
	}
}

func TestRemovePackages(t *testing.T) {
	src := installerStyle + "\n" + addedMark + "\npackages(\"vlc\")\n"
	cases := []struct {
		names []string
		want  string
	}{
		// A line of its own goes, comment and all.
		{[]string{"mesa"}, "# Escapement system config\n# For this Framework's hardware:\npackages(\n    \"amd-ucode\",  # processor microcode\n)\n\n# writing\npackages(\"libreoffice-fresh\", \"hunspell-en_gb\")  # the office\n\n" + addedMark + "\npackages(\"vlc\")\n"},
		// Among others: the name and a comma.
		{[]string{"libreoffice-fresh"}, "# Escapement system config\n# For this Framework's hardware:\npackages(\n    \"amd-ucode\",  # processor microcode\n    \"mesa\",  # graphics\n)\n\n# writing\npackages(\"hunspell-en_gb\")  # the office\n\n" + addedMark + "\npackages(\"vlc\")\n"},
		{[]string{"hunspell-en_gb"}, "# Escapement system config\n# For this Framework's hardware:\npackages(\n    \"amd-ucode\",  # processor microcode\n    \"mesa\",  # graphics\n)\n\n# writing\npackages(\"libreoffice-fresh\")  # the office\n\n" + addedMark + "\npackages(\"vlc\")\n"},
		// The last in wind add's call: the call and its mark go.
		{[]string{"vlc"}, installerStyle},
	}
	for _, c := range cases {
		out, removed, missing, err := RemovePackages("config.star", []byte(src), c.names)
		if err != nil {
			t.Fatal(err)
		}
		if len(removed) != 1 || len(missing) != 0 {
			t.Errorf("%v: removed %v, missing %v", c.names, removed, missing)
		}
		if string(out) != c.want {
			t.Errorf("%v: got\n%q\nwant\n%q", c.names, out, c.want)
		}
	}
	if _, _, missing, _ := RemovePackages("config.star", []byte(src), []string{"emacs"}); len(missing) != 1 {
		t.Error("a name nowhere in the file wasn't reported missing")
	}
}
