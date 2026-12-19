package plane

import "testing"

func TestCellNames(t *testing.T) {
	for c, want := range map[Cell]string{{0, 0}: "A1", {1, 2}: "B3", {25, 0}: "Z1", {26, 9}: "AA10"} {
		if got := c.Name(); got != want {
			t.Errorf("%v: %s, want %s", c, got, want)
		}
	}
}

// New windows fill the row beside the focused one, then wrap.
func TestAddFillsBesideFocus(t *testing.T) {
	p := New(3)
	for id := uint32(1); id <= 4; id++ {
		p.Add(id)
	}
	want := map[uint32]string{1: "A1", 2: "B1", 3: "C1", 4: "A2"}
	for id, name := range want {
		if c, _ := p.CellOf(id); c.Name() != name {
			t.Errorf("window %d in %s, want %s", id, c.Name(), name)
		}
	}
	// Focus back on 1, and the next window takes the first gap after it.
	p.Remove(2)
	p.Focus(1)
	if p.NextFree().Name() != "B1" {
		t.Errorf("NextFree says %s, want B1", p.NextFree().Name())
	}
	if c := p.Add(5); c.Name() != "B1" {
		t.Errorf("new window went to %s, want the gap at B1", c.Name())
	}
	if p.Focused() != 5 {
		t.Error("a new window should take focus")
	}
}

func TestFocusMovesToNearest(t *testing.T) {
	p := New(3)
	for id := uint32(1); id <= 5; id++ {
		p.Add(id) // A1 B1 C1 / A2 B2
	}
	p.Focus(2) // B1
	steps := []struct {
		d    Direction
		want uint32
	}{{Down, 5}, {Left, 4}, {Up, 1}, {Right, 2}, {Right, 3}}
	for _, s := range steps {
		if !p.MoveFocus(s.d) || p.Focused() != s.want {
			t.Fatalf("moving %v: focus on %d, want %d", s.d, p.Focused(), s.want)
		}
	}
	if p.MoveFocus(Right) {
		t.Error("nothing to the right of C1, but focus moved")
	}
	// Down from C1: nothing straight below, so the nearest on that side (B2).
	if !p.MoveFocus(Down) || p.Focused() != 5 {
		t.Errorf("down from C1 went to %d, want 5", p.Focused())
	}
}

func TestMoveWindowSwaps(t *testing.T) {
	p := New(3)
	p.Add(1)
	p.Add(2)
	p.Focus(1)
	p.MoveWindow(Right) // swaps with 2
	if c, _ := p.CellOf(1); c.Name() != "B1" {
		t.Errorf("1 in %s, want B1", c.Name())
	}
	if c, _ := p.CellOf(2); c.Name() != "A1" {
		t.Errorf("2 in %s, want A1", c.Name())
	}
	p.MoveWindow(Down) // into an empty cell
	if c, _ := p.CellOf(1); c.Name() != "B2" || p.At(Cell{1, 0}) != 0 {
		t.Errorf("1 in %s; B1 should now be empty", c.Name())
	}
	if p.MoveWindow(Up); p.MoveWindow(Up) {
		t.Error("moved above row 1")
	}
}

func TestRemoveFocusesNeighbour(t *testing.T) {
	p := New(3)
	p.Add(1)
	p.Add(2)
	p.Add(3)
	p.Remove(3)
	if p.Focused() != 2 {
		t.Errorf("focus on %d after closing C1, want B1's 2", p.Focused())
	}
	p.Remove(2)
	p.Remove(1)
	if p.Focused() != 0 {
		t.Error("an empty plane has no focus")
	}
}

// The design's numbers: 1440×960 gives 660×808 cells, two in view.
func TestLayoutMatchesDesign(t *testing.T) {
	l := NewLayout(1440, 960, 40)
	if l.CellW != 660 || l.CellH != 808 || l.PerScreen != 2 {
		t.Fatalf("got %+v", l)
	}
	if x, y := l.Origin(Cell{1, 0}); x != 740 || y != 72 {
		t.Errorf("B1 at %d,%d, want 740,72", x, y)
	}
	// Following D1 from the start scrolls two cells, keeping C1 and D1 on
	// screen; following B2 drops a row and keeps those columns.
	v := l.Follow(View{}, Cell{3, 0}, false)
	if x, _ := l.OnScreen(v, Cell{2, 0}); x != 40 {
		t.Errorf("C1 on screen at x=%d, want 40", x)
	}
	v = l.Follow(v, Cell{1, 1}, false)
	if x, y := l.OnScreen(v, Cell{1, 1}); x != 40 || y != 72 {
		t.Errorf("B2 on screen at %d,%d, want 40,72", x, y)
	}
	if small := NewLayout(1000, 700, 40); small.PerScreen != 1 || small.CellW != 920 {
		t.Errorf("a narrow screen: %+v", small)
	}
}

// The plane has no edge on the right: moving past the last column makes a
// new one, and the plane's size follows what's in use.
func TestUnbounded(t *testing.T) {
	p := New(2)
	p.Add(1)
	p.Add(2) // A1 B1
	if p.Cols() != 2 || p.Rows() != 1 {
		t.Fatalf("size %d×%d", p.Cols(), p.Rows())
	}
	for i := 0; i < 3; i++ {
		if !p.MoveWindow(Right) {
			t.Fatalf("move %d right refused", i+1)
		}
	}
	if c, _ := p.CellOf(2); c.Name() != "E1" || p.Cols() != 5 {
		t.Fatalf("window 2 at %s, %d columns", c.Name(), p.Cols())
	}
	// A new window beside one out there goes beside it, not back to row 2.
	if c := p.Add(3); c.Name() != "F1" {
		t.Fatalf("new window beside E1 went to %s", c.Name())
	}
	// Back within the width, new windows wrap as before.
	p.Focus(1)
	if c := p.Add(4); c.Name() != "B1" {
		t.Fatalf("new window went to %s", c.Name())
	}
	if c := p.Add(5); c.Name() != "A2" {
		t.Fatalf("after B1, a new window went to %s, want A2", c.Name())
	}
	// When windows leave, the far columns fold away.
	p.Remove(2)
	p.Remove(3)
	if p.Cols() != 2 {
		t.Fatalf("%d columns after the far ones emptied", p.Cols())
	}
	// Sending to a full row finds room further along it.
	q := New(2)
	q.Add(1)
	q.Add(2)
	q.Add(3) // A2
	if !q.SendToRow(0) {
		t.Fatal("no room in a full row")
	}
	if c, _ := q.CellOf(3); c.Name() != "C1" {
		t.Fatalf("sent to %s", c.Name())
	}
}

func TestNames(t *testing.T) {
	p := New(3)
	p.Ranks = []string{"Escapement", "", "Uni"}
	p.Columns = []string{"Code", "Docs"}
	cases := map[Cell]string{
		{0, 0}: "Escapement · Code",
		{2, 0}: "Escapement · C",
		{1, 1}: "Docs · 2",
		{2, 1}: "C2",
		{0, 2}: "Uni · Code",
	}
	for c, want := range cases {
		if got := p.Label(c); got != want {
			t.Errorf("%s: %q, want %q", c.Name(), got, want)
		}
	}
	if p.FindRank("uni") != 2 || p.FindColumn("docs") != 1 || p.FindRank("nothing") != -1 {
		t.Error("finding by name")
	}
	p.Add(1)
	p.GoToRow(2)
	p.GoToColumn(1)
	if p.Here() != (Cell{1, 2}) || p.Focused() != 0 {
		t.Fatalf("GoToColumn: here %s", p.Here().Name())
	}
	if c := p.Add(2); c != (Cell{1, 2}) {
		t.Fatalf("opened at %s", c.Name())
	}
}
