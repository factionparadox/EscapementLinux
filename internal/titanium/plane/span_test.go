package plane

import "testing"

// grid draws the plane's first rows as text, a window's ID in each cell it
// covers, "." for empty, to compare against.
func grid(p *Plane, rows int) string {
	s := ""
	for r := 0; r < rows; r++ {
		for c := 0; c < p.RowWidth; c++ {
			if id := p.At(Cell{c, r}); id != 0 {
				s += string(rune('0' + id))
			} else {
				s += "."
			}
		}
		s += "\n"
	}
	return s
}

func check(t *testing.T, p *Plane, rows int, want string) {
	t.Helper()
	if got := grid(p, rows); got != want {
		t.Errorf("plane is\n%swant\n%s", got, want)
	}
}

func TestWideWindows(t *testing.T) {
	p := New(4)
	p.Add(1)
	p.Add(2)
	p.Add(3)
	p.Focus(1)
	// Widening 1 takes B1; 2 moves on to the next free cell.
	if !p.SetWide(1, true) {
		t.Fatal("couldn't widen")
	}
	check(t, p, 1, "1132\n")
	// At the end of a row it widens to the left.
	p.Focus(2)
	p.SetWide(2, true)
	check(t, p, 2, "1122\n3...\n")
	// New windows open after the wide one.
	p.Focus(1)
	if c := p.NextFree(); c != (Cell{1, 1}) {
		t.Errorf("next free %s", c.Name())
	}
	// Moving right, a wide window trades places with its wide neighbour.
	p.MoveWindow(Right)
	check(t, p, 2, "2211\n3...\n")
	// Down: 3 sits within the columns 1 leaves, so they trade rows.
	p.MoveWindow(Down)
	check(t, p, 2, "22..\n3.11\n")
	p.MoveWindow(Left)
	check(t, p, 2, "22..\n311.\n")
	// A one-cell window passes a two-cell one in one move.
	p.Focus(3)
	p.MoveWindow(Right)
	check(t, p, 2, "22..\n113.\n")
	// Back past 1 to A2 (the second move stops at the row's edge).
	p.MoveWindow(Left)
	p.MoveWindow(Left)
	check(t, p, 2, "22..\n311.\n")
	// Going up, 3 can't take half of 2's two cells: refused…
	if p.MoveWindow(Up) {
		t.Error("a one-cell window swapped with a two-cell one above it")
	}
	// …and narrowing gives the cell back.
	p.Focus(2)
	p.SetWide(2, false)
	check(t, p, 2, "2...\n311.\n")
	p.Remove(1)
	check(t, p, 2, "2...\n3...\n")
}

func TestRows(t *testing.T) {
	p := New(3)
	p.Add(1)
	p.Add(2)
	// An empty row is gone to: nothing focused, new windows open there.
	p.GoToRow(2)
	if p.Focused() != 0 || p.Here() != (Cell{0, 2}) {
		t.Errorf("focus %d here %s", p.Focused(), p.Here().Name())
	}
	if c := p.Add(3); c != (Cell{0, 2}) {
		t.Errorf("opened at %s", c.Name())
	}
	// Back to row 1: its first window.
	p.GoToRow(0)
	if p.Focused() != 1 {
		t.Errorf("focused %d", p.Focused())
	}
	// Sending 1 to row 3 puts it in the first free cell there.
	if !p.SendToRow(2) {
		t.Fatal("no room")
	}
	check(t, p, 3, ".2.\n...\n31.\n")
	// From an empty row the arrows still find windows.
	p.GoToRow(1)
	if !p.MoveFocus(Up) || p.Focused() != 2 {
		t.Errorf("up from an empty row focused %d", p.Focused())
	}
}
