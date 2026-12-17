package main

import "testing"

func TestAutoScale(t *testing.T) {
	for _, c := range []struct {
		name   string
		px, mm int
		want   float64
	}{
		{"Framework 13 Pro, 2880 px across 285 mm", 2880, 285, 2},
		{"15.6-inch 1080p laptop", 1920, 344, 1},
		{"14-inch 1440p laptop (210 dpi)", 2560, 310, 1.5},
		{"27-inch 4K monitor", 3840, 597, 1.25},
		{"13-inch 1080p laptop (166 dpi)", 1920, 294, 1.25},
		{"a virtual machine's made-up size", 1280, 0, 1},
	} {
		if got := autoScale(c.px, c.mm); got != c.want {
			t.Errorf("%s: %g, want %g", c.name, got, c.want)
		}
	}
}

// A dense small screen is held to 1280 points across.
func TestAutoScaleKeepsWidth(t *testing.T) {
	// 1920 px across 200 mm is 244 dpi, which alone would be 2 (960
	// points); 1.5 gives 1280.
	if got := autoScale(1920, 200); got != 1.5 {
		t.Errorf("got %g, want 1.5", got)
	}
}
