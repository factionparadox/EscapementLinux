package wifi

import "testing"

// The same name from two access points is listed once, at its strongest;
// the connected network comes first; hidden ones are left out.
func TestTidy(t *testing.T) {
	got := tidy([]Network{
		{Name: "Cafe", Strength: 40},
		{Name: "Home", Strength: 30, Connected: true},
		{Name: "", Strength: 90},
		{Name: "Cafe", Strength: 70, Known: true},
		{Name: "Library", Strength: 70},
	})
	want := []string{"Home", "Cafe", "Library"}
	if len(got) != len(want) {
		t.Fatalf("got %+v", got)
	}
	for i, n := range got {
		if n.Name != want[i] {
			t.Errorf("%d: %s, want %s", i, n.Name, want[i])
		}
	}
	if got[1].Strength != 70 || !got[1].Known {
		t.Errorf("Cafe: %+v", got[1])
	}
}

func TestStrength(t *testing.T) {
	for signal, want := range map[int16]int{-4000: 100, -6500: 70, -9000: 20, -11000: 0} {
		if got := strength(signal); got != want {
			t.Errorf("strength(%d) = %d, want %d", signal, got, want)
		}
	}
	if b := (Network{Strength: 80}).Bars(); b != 4 {
		t.Errorf("bars %d", b)
	}
}
