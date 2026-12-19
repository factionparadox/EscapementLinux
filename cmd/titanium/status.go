package main

import (
	"encoding/json"
	"os"
	"time"

	"github.com/factionparadox/EscapementLinux/internal/titanium/draw"
)

// desktopConfig is /etc/escapement/desktop.json, which wind writes from
// config.star's desktop(…) (see internal/generation/render.go).
type desktopConfig struct {
	Plane struct {
		RowWidth    int      `json:"row_width"`
		Gap         int      `json:"gap"`
		CentreFocus bool     `json:"centre_focus"`
		Ranks       []string `json:"ranks"`   // the rows' names
		Columns     []string `json:"columns"` // the columns' names
	} `json:"plane"`
	Look struct {
		Mode      string `json:"mode"`
		Accent    string `json:"accent"`
		Wallpaper string `json:"wallpaper"` // "movement", "plain" or a picture
		Motion    *bool  `json:"motion"`    // nil (an older desktop.json): on
	} `json:"look"`
	Scale     float64 `json:"scale"`      // 0: chosen from the screen
	LockAfter string  `json:"lock_after"` // "": never by itself
	DimAfter  string  `json:"dim_after"`  // "": never dims
	Live      bool    `json:"live"`       // the live image (live.go)
}

// readDesktopConfig reads it, with the design's defaults for anything not
// set (or no file at all, as on a development machine).
func readDesktopConfig(path string) desktopConfig {
	var c desktopConfig
	if b, err := os.ReadFile(path); err == nil {
		json.Unmarshal(b, &c)
	}
	if c.Plane.RowWidth < 1 {
		c.Plane.RowWidth = 5
	}
	if c.Plane.Gap <= 0 {
		c.Plane.Gap = 40
	}
	return c
}

// barState gathers what the bar shows now: the focused window, the
// battery, the network, the date and time.
func (t *Titanium) barState() draw.BarState {
	now := time.Now()
	st := draw.BarState{
		Date:     now.Format("Mon 2 Jan"),
		Time:     now.Format("15:04"),
		Pet:      t.petForm(),
		Controls: t.barControls(),
	}
	if w := t.focusedWindow(); w != nil {
		if c, ok := t.plane.CellOf(w.id); ok {
			st.Cell = t.plane.Label(c)
		} else if w.floating {
			st.Cell = "Float"
		}
		st.App = draw.AppName(w.appID)
		st.Title = w.title
	} else {
		// An empty plane: say how to start.
		st.Title = "Super+T opens Crystal"
		if t.plane.Focused() == 0 {
			st.Cell = t.plane.Label(t.plane.Here()) // an empty row gone to
		}
	}
	return st
}
