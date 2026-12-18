package tui

import (
	"strings"
	"testing"
)

// Titanium's own line checks and runs: a third, never below a twentieth.
func TestLessonAsTitaniumHasIt(t *testing.T) {
	if msg := checkGo(lessonLine); msg != "" {
		t.Fatalf("Titanium's own line doesn't check: %s", msg)
	}
	res, err := RunGo(lessonLine)
	if err != nil {
		t.Fatal(err)
	}
	want := []goResult{{100, 33, true}, {40, 13, true}, {4, 5, false}}
	for i := range want {
		if res[i] != want[i] {
			t.Errorf("%d: got %+v, want %+v", i, res[i], want[i])
		}
		if to, ok := titaniumDim(want[i].Cur, 100); to != want[i].To || ok != want[i].OK {
			t.Errorf("titaniumDim(%d) = %d %v, not the lesson's", want[i].Cur, to, ok)
		}
	}
}

// What people will type: half, a mistake of each common kind, a loop that
// never ends, and an attempt to reach outside.
func TestLessonLines(t *testing.T) {
	res, err := RunGo("to = cur / 2")
	if err != nil || res[0].To != 50 {
		t.Fatalf("half: %+v %v", res, err)
	}
	for line, want := range map[string]string{
		"to = cur / 2.5": "your line: ",                    // a float in int sums
		"to = curr / 2":  "your line: undefined: curr",     // a typo
		"to := cur / 2":  "your line: ",                    // := where = is meant (no new variable)
		"to = cur /":     "the end of your line: ",         // unfinished
		`to = "half"`:    "your line: cannot use \"half\"", // the wrong type
		`import "os"`:    "your line: ",                    // nothing to import
		"x := 2":         "your line: declared and not used: x",
	} {
		if got := checkGo(line); !strings.HasPrefix(got, want) || got == "" {
			t.Errorf("%q: got %q, want it to start %q", line, got, want)
		}
	}
	if _, err := RunGo("for { to++ }"); err != errTooLong {
		t.Errorf("an endless loop: %v", err)
	}
}
