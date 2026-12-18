package main

import "testing"

func TestDimTarget(t *testing.T) {
	for _, c := range []struct {
		cur, max, to int
		ok           bool
	}{
		{96000, 96000, 32000, true}, // full: a third
		{9000, 96000, 4800, true},   // low: no lower than a twentieth
		{4800, 96000, 4800, false},  // at the floor already
		{100, 96000, 4800, false},   // below it: left alone
		{255, 255, 85, true},
	} {
		to, ok := dimTarget(c.cur, c.max)
		if to != c.to || ok != c.ok {
			t.Errorf("dimTarget(%d, %d) = %d %v, want %d %v", c.cur, c.max, to, ok, c.to, c.ok)
		}
	}
}
