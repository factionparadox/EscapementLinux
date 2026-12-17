package store

import (
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"

	"github.com/factionparadox/EscapementLinux/internal/recipe"
)

// A git source is fetched at its tag, without history, and only if the
// tag is still the commit the recipe pins.
func TestFetchGit(t *testing.T) {
	if _, err := exec.LookPath("git"); err != nil {
		t.Skip("no git")
	}
	repo := t.TempDir()
	git := func(args ...string) string {
		cmd := exec.Command("git", append([]string{"-C", repo}, args...)...)
		cmd.Env = append(os.Environ(), "GIT_AUTHOR_NAME=t", "GIT_AUTHOR_EMAIL=t@t", "GIT_COMMITTER_NAME=t", "GIT_COMMITTER_EMAIL=t@t")
		out, err := cmd.CombinedOutput()
		if err != nil {
			t.Fatalf("git %v: %v %s", args, err, out)
		}
		return strings.TrimSpace(string(out))
	}
	git("init", "-q")
	os.WriteFile(filepath.Join(repo, "README"), []byte("v1\n"), 0o644)
	git("add", ".")
	git("commit", "-qm", "one")
	git("tag", "v1")
	commit := git("rev-parse", "HEAD")

	dir := filepath.Join(t.TempDir(), "src")
	if err := fetchGit(recipe.Source{Git: repo, Ref: "v1", Commit: commit}, dir); err != nil {
		t.Fatal(err)
	}
	if b, _ := os.ReadFile(filepath.Join(dir, "README")); string(b) != "v1\n" {
		t.Errorf("README: %q", b)
	}
	if _, err := os.Stat(filepath.Join(dir, ".git")); err == nil {
		t.Error("the history was kept")
	}

	// Someone moves the tag: refused.
	other := strings.Repeat("0", 40)
	if err := fetchGit(recipe.Source{Git: repo, Ref: "v1", Commit: other}, filepath.Join(t.TempDir(), "src")); err == nil || !strings.Contains(err.Error(), "refusing") {
		t.Errorf("a different commit was accepted: %v", err)
	}
}
