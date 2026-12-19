package companion

import (
	"strings"
	"testing"
	"time"
)

// A writer's companion: hatches, is a teen at day 3, a Quill at day 10,
// and further along the writing line after 120 more hours of writing.
func TestAWritersLife(t *testing.T) {
	var s State
	now := time.Date(2026, 10, 2, 10, 0, 0, 0, time.UTC)
	s.Tick(now, Activity{Generation: 1})
	if s.Form != "pip" { // 10 o'clock: children[10 % 4]
		t.Fatalf("hatched as %q", s.Form)
	}
	write := Activity{App: "org.gnome.TextEditor", Title: "chapter-two.md", Generation: 1}
	// Three days of writing, two hours a day.
	for day := 0; day < 3; day++ {
		for m := 0; m < 120; m++ {
			s.Tick(now.Add(time.Duration(day*24*60+m)*time.Minute), write)
		}
	}
	s.Tick(now.Add(72*time.Hour+time.Minute), write)
	if s.Form != "scrib" {
		t.Fatalf("at day 3: %q, want scrib", s.Form)
	}
	s.Tick(now.Add(10*24*time.Hour+time.Minute), write)
	if s.Form != "quill" || s.Stage() != "adult" {
		t.Fatalf("at day 10: %q", s.Form)
	}
	// 120 hours more writing: Inkwell.
	t0 := now.Add(11 * 24 * time.Hour)
	for m := 0; m <= 120*60; m++ {
		s.Tick(t0.Add(time.Duration(m)*time.Second), write) // compressed time; minutes still count
	}
	if s.Form != "inkwell" {
		t.Errorf("after 120 hours: %q, want inkwell", s.Form)
	}
	if len(s.Diary) < 4 || s.Diary[0].Text != "Hatched as Pip" {
		t.Errorf("diary: %+v", s.Diary)
	}
}

// Going back a generation is a trip back in time, and the diary says so.
func TestRollback(t *testing.T) {
	var s State
	now := time.Date(2026, 10, 2, 10, 0, 0, 0, time.UTC)
	s.Tick(now, Activity{Generation: 5})
	s.Tick(now.Add(time.Minute), Activity{Generation: 6})
	s.Tick(now.Add(2*time.Minute), Activity{Generation: 5})
	if s.Rollbacks != 1 || s.Said != "We went back in time. I remember the future." {
		t.Errorf("rollbacks %d, said %q", s.Rollbacks, s.Said)
	}
	found := false
	for _, e := range s.Diary {
		found = found || e.Text == "First trip back in time"
	}
	if !found {
		t.Errorf("diary: %+v", s.Diary)
	}
	// Generation 100 brings Centen, once.
	s.Tick(now.Add(3*time.Minute), Activity{Generation: 100})
	if s.Form != "centen" || !s.CentenDone {
		t.Errorf("at generation 100: %q", s.Form)
	}
}

func TestClassify(t *testing.T) {
	for _, c := range []struct {
		a    Activity
		want string
	}{
		{Activity{App: "steam"}, LineGaming},
		{Activity{App: "crystal", Title: "nvim chapter.md"}, LineWriting},
		{Activity{App: "crystal", Title: "doas wind switch"}, LineTinkering},
		{Activity{App: "org.strawberrymusicplayer.strawberry"}, LineMusic},
		{Activity{App: "firefox"}, ""},
		{Activity{Idle: true}, LineCalm},
	} {
		if got := classify(c.a); got != c.want {
			t.Errorf("%+v: %q, want %q", c.a, got, c.want)
		}
	}
}

// Its sense of itself, for the model, says who it is and how to speak.
func TestSystemPrompt(t *testing.T) {
	s := State{Form: "quill", Born: time.Date(2026, 10, 2, 10, 0, 0, 0, time.UTC),
		Diary: []Entry{{Generation: 30, Text: "Became Quill"}}}
	p := s.SystemPrompt(time.Date(2026, 12, 16, 16, 47, 0, 0, time.UTC), "Crystal")
	for _, want := range []string{"You are Quill", "bird with a pen", "75 days old", "writing line", "Became Quill (generation 30)", "using Crystal", "No emoji"} {
		if !strings.Contains(p, want) {
			t.Errorf("prompt lacks %q:\n%s", want, p)
		}
	}
}

func TestNotice(t *testing.T) {
	var s State
	now := time.Date(2026, 12, 19, 14, 0, 0, 0, time.UTC)
	if !s.Notice(now, "jewel.problem", "31") || !strings.Contains(s.Said, "31") {
		t.Fatalf("said %q", s.Said)
	}
	if s.Notice(now.Add(time.Minute), "jewel.fixed", "") {
		t.Fatal("a second remark a minute later")
	}
	if !s.Notice(now.Add(2*time.Minute), "jewel.fixed", "") {
		t.Fatal("no remark after the gap")
	}
	if s.Notice(now.Add(10*time.Minute), "something.else", "") {
		t.Fatal("a remark about an unknown moment")
	}
}
