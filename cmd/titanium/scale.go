package main

import (
	"log"
	"math"

	"github.com/factionparadox/EscapementLinux/internal/titanium/wp"
)

// HiDPI. Titanium sets the screen's scale itself (river leaves it to a
// program speaking wlr-output-management), and draws its own surfaces at
// whatever scale river then reports for them (wp-fractional-scale), shown
// through a viewport at their size in points, so they're sharp at 1.5 as
// at 2.

// autoScale picks a scale for a screen from its resolution and size: the
// pixel density over 120 (a comfortable density for one point on a desk
// or lap), rounded down to a quarter, but never so large that fewer than
// 1280 points fit across (the plane needs that for two cells side by
// side). A Framework 13 Pro (2880 pixels, 285 mm) gets 2, so 1440 points
// across, the width the designs were drawn at. A screen that doesn't say
// how big it is, or says something absurd (virtual machines), gets 1.
func autoScale(widthPx, widthMM int) float64 {
	if widthPx <= 0 || widthMM < 100 || widthMM > 2000 {
		return 1
	}
	dpi := float64(widthPx) / (float64(widthMM) / 25.4)
	s := math.Floor(dpi/120*4) / 4
	for s > 1 && float64(widthPx)/s < 1280 {
		s -= 0.25
	}
	return math.Max(1, math.Min(s, 4))
}

// screen is what wlr-output-management says about the one screen.
type screen struct {
	head    *wp.OutputHead
	modes   map[*wp.OutputMode][2]int32 // each mode's size in pixels
	current *wp.OutputMode
	widthMM int32
	scale   float64 // as it is now
	enabled bool
	applied bool // titanium has set its scale once
	manager *wp.OutputManager
	serial  uint32 // of the last done event: a change must name it
}

// watchOutputs listens to wlr-output-management, and sets the screen's
// scale once its details are in (see applyScale). Only once by itself: if
// someone changes it later, with wlr-randr say, Titanium leaves their
// choice alone unless it's changed in Settings.
func (t *Titanium) watchOutputs(m *wp.OutputManager) {
	m.SetHeadHandler(func(e wp.OutputManagerHeadEvent) {
		if t.screen != nil {
			return // one screen
		}
		sc := &screen{head: e.Head, modes: map[*wp.OutputMode][2]int32{}, manager: m}
		t.screen = sc
		h := e.Head
		h.SetPhysicalSizeHandler(func(e wp.OutputHeadPhysicalSizeEvent) { sc.widthMM = e.Width })
		h.SetScaleHandler(func(e wp.OutputHeadScaleEvent) { sc.scale = e.Scale })
		h.SetEnabledHandler(func(e wp.OutputHeadEnabledEvent) { sc.enabled = e.Enabled != 0 })
		h.SetModeHandler(func(e wp.OutputHeadModeEvent) {
			mode := e.Mode
			mode.SetSizeHandler(func(e wp.OutputModeSizeEvent) { sc.modes[mode] = [2]int32{e.Width, e.Height} })
		})
		h.SetCurrentModeHandler(func(e wp.OutputHeadCurrentModeEvent) { sc.current = e.Mode })
	})
	m.SetDoneHandler(func(e wp.OutputManagerDoneEvent) {
		sc := t.screen
		if sc == nil {
			return
		}
		sc.serial = e.Serial
		if sc.applied || !sc.enabled || sc.current == nil {
			return
		}
		sc.applied = true
		t.applyScale()
	})
}

// applyScale sets the screen's scale to config.star's desktop(scale = …),
// or the one chosen from the screen, if it isn't that already. It runs once
// the screen's details are in, and again when Settings changes the scale.
func (t *Titanium) applyScale() {
	sc := t.screen
	if sc == nil || !sc.enabled || sc.current == nil {
		return
	}
	want := t.cfg.Scale
	if want <= 0 {
		want = autoScale(int(sc.modes[sc.current][0]), int(sc.widthMM))
	}
	if math.Abs(want-sc.scale) < 0.01 {
		return
	}
	cfg, err := sc.manager.CreateConfiguration(sc.serial)
	if err != nil {
		log.Print(err)
		return
	}
	ch, err := cfg.EnableHead(sc.head)
	if err != nil {
		log.Print(err)
		return
	}
	ch.SetScale(want)
	cfg.SetFailedHandler(func(wp.OutputConfigurationFailedEvent) {
		log.Printf("river wouldn't set the screen's scale to %g", want)
		cfg.Destroy()
	})
	cfg.SetSucceededHandler(func(wp.OutputConfigurationSucceededEvent) { cfg.Destroy() })
	cfg.SetCancelledHandler(func(wp.OutputConfigurationCancelledEvent) { cfg.Destroy() })
	cfg.Apply()
}

// scaleSurface ties a surface to the scale river wants it drawn at, and
// gives it a viewport to show its buffer at its size in points. onScale
// runs when river says the scale has changed.
func (t *Titanium) scaleSurface(s *surface) {
	if t.viewporter != nil {
		if vp, err := t.viewporter.GetViewport(s.wls); err == nil {
			s.viewport = vp
		}
	}
	if t.fractional != nil {
		if fs, err := t.fractional.GetFractionalScale(s.wls); err == nil {
			fs.SetPreferredScaleHandler(func(e wp.FractionalScalePreferredScaleEvent) {
				t.setScale(float64(e.Scale) / 120)
			})
		}
	}
}

// setScale is river's word on how finely to draw. Everything is drawn
// again at the new scale.
func (t *Titanium) setScale(s float64) {
	if s <= 0 || math.Abs(s-t.scale) < 0.001 {
		return
	}
	t.scale = s
	t.statusChanged = true
	if t.shell != nil {
		t.shell.bgW = 0 // the background too
	}
	t.search.dirty = true
	if t.wm != nil {
		t.wm.ManageDirty()
	}
}
