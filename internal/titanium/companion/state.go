package companion

import (
	"encoding/json"
	"os"
	"path/filepath"
	"time"
)

// State is the companion's life so far, kept in the person's state folder
// (not in a generation: going back to an old generation doesn't make it
// younger; it remembers the trip instead).
type State struct {
	Form  string     `json:"form"`  // its current form's ID
	Born  time.Time  `json:"born"`  // when it hatched
	Diary []Entry    `json:"diary"` // what happened, oldest first
	Talk  []TalkLine `json:"talk"`  // the conversation, its last few dozen lines
	Life             // what it's been through (life.go)
}

// Entry is one line of the diary ("Gen 12: Became Scrib").
type Entry struct {
	When       time.Time `json:"when"`
	Generation int       `json:"generation"`
	Text       string    `json:"text"`
}

// Name is what the companion is called: its form's name.
func (s State) Name() string {
	if f, ok := Forms[s.Form]; ok {
		return f.Name
	}
	return ""
}

// Path is where the state is kept.
func Path() string {
	dir := os.Getenv("XDG_STATE_HOME")
	if dir == "" {
		home, _ := os.UserHomeDir()
		dir = filepath.Join(home, ".local", "state")
	}
	return filepath.Join(dir, "escapement", "companion.json")
}

// Load reads the state; with none yet, the zero State (no companion).
func Load() (State, error) {
	var s State
	b, err := os.ReadFile(Path())
	if err != nil {
		return s, err
	}
	return s, json.Unmarshal(b, &s)
}

// Save writes the state, replacing the file whole (written beside it,
// then renamed) so a crash never leaves half a companion.
func (s State) Save() error {
	p := Path()
	if err := os.MkdirAll(filepath.Dir(p), 0o755); err != nil {
		return err
	}
	b, err := json.MarshalIndent(s, "", "  ")
	if err != nil {
		return err
	}
	tmp := p + ".new"
	if err := os.WriteFile(tmp, b, 0o644); err != nil {
		return err
	}
	return os.Rename(tmp, p)
}
