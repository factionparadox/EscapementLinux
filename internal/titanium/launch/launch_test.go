package launch

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func write(t *testing.T, dir, name, body string) {
	os.MkdirAll(dir, 0o755)
	if err := os.WriteFile(filepath.Join(dir, name), []byte(body), 0o644); err != nil {
		t.Fatal(err)
	}
}

func TestApps(t *testing.T) {
	sys, mine := t.TempDir(), t.TempDir()
	write(t, sys, "firefox.desktop", "[Desktop Entry]\nType=Application\nName=Firefox\nGenericName=Web Browser\nExec=/usr/lib/firefox/firefox %u\n\n[Desktop Action new-window]\nName=New Window\nExec=firefox --new-window %u\n")
	write(t, sys, "htop.desktop", "[Desktop Entry]\nType=Application\nName=htop\nExec=htop\nTerminal=true\nKeywords=system;process;\n")
	write(t, sys, "hidden.desktop", "[Desktop Entry]\nType=Application\nName=Helper\nExec=helper\nNoDisplay=true\n")
	write(t, sys, "crystal.desktop", "[Desktop Entry]\nType=Application\nName=Crystal\nExec=crystal\n")
	// The person's own copy replaces the system's.
	write(t, mine, "crystal.desktop", "[Desktop Entry]\nType=Application\nName=Crystal (mine)\nExec=crystal --single-instance\n")

	apps := Apps([]string{mine, sys})
	var names []string
	for _, a := range apps {
		names = append(names, a.Name)
	}
	if got := len(apps); got != 3 {
		t.Fatalf("apps: %v", names)
	}
	if apps[0].Name != "Crystal (mine)" || apps[1].Exec != "/usr/lib/firefox/firefox" {
		t.Errorf("apps: %+v", apps)
	}
	if apps[2].Command() != "crystal -e htop" {
		t.Errorf("a terminal app runs as %q", apps[2].Command())
	}

	// "fire" finds Firefox by name, marked at the start; "browser" by what
	// it is; "process" by a keyword.
	r := SearchApps(apps, "fire")
	if len(r) != 1 || r[0].Match.Start != 0 || r[0].Match.End != 4 {
		t.Errorf("fire: %+v", r)
	}
	if r := SearchApps(apps, "browser"); len(r) != 1 || r[0].App.Name != "Firefox" {
		t.Errorf("browser: %+v", r)
	}
	if r := SearchApps(apps, "process"); len(r) != 1 || r[0].App.Name != "htop" {
		t.Errorf("process: %+v", r)
	}
}

func TestMatchOrder(t *testing.T) {
	if !(MatchText("fire", "Firefox").Score > MatchText("fire", "Bon fire").Score &&
		MatchText("fire", "Bon fire").Score > MatchText("fire", "campfire").Score &&
		MatchText("fire", "water").Score == 0) {
		t.Error("start of text, then start of a word, then anywhere")
	}
}

// Opening a file puts it where the Exec line's field code says, keeps
// quoted arguments whole, and leaves out the codes that mean nothing here.
func TestOpenCommand(t *testing.T) {
	a := App{RawExec: `mpv --player-operation-mode=pseudo-gui -- %U`}
	if got := a.OpenCommand("/m/a b.mkv"); strings.Join(got, "|") != "mpv|--player-operation-mode=pseudo-gui|--|/m/a b.mkv" {
		t.Errorf("%q", got)
	}
	a = App{RawExec: `"/opt/My App/run" --icon %i`, Terminal: true}
	if got := a.OpenCommand("/x"); strings.Join(got, "|") != "crystal|-e|/opt/My App/run|--icon|/x" {
		t.Errorf("%q", got)
	}
}
