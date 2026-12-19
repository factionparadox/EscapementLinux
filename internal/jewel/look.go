package jewel

// look.go holds Jewel's colours. It looks like the rest of Escapement:
// titanium greys, near-black ink (or near-white, in the dark look), and one
// Swiss red, used only for what needs noticing: the cursor, unsaved
// changes, and a problem found on saving.

import (
	"os"

	"github.com/charmbracelet/lipgloss"

	"github.com/factionparadox/EscapementLinux/internal/titanium/portal"
)

// The palette. Adaptive colours take the first value on a light
// background and the second on a dark one.
var (
	red    lipgloss.TerminalColor = lipgloss.Color("#E2231A")
	white  lipgloss.TerminalColor = lipgloss.Color("#FFFFFF")
	ink    lipgloss.TerminalColor = lipgloss.AdaptiveColor{Light: "#141517", Dark: "#E8EAEC"}
	muted  lipgloss.TerminalColor = lipgloss.AdaptiveColor{Light: "#5A5F65", Dark: "#9A9FA5"}
	faint  lipgloss.TerminalColor = lipgloss.AdaptiveColor{Light: "#A9AEB3", Dark: "#4A4E53"}
	steel  lipgloss.TerminalColor = lipgloss.AdaptiveColor{Light: "#3F5466", Dark: "#A9BCCB"} // strings: a cool grey-blue
	band   lipgloss.TerminalColor = lipgloss.AdaptiveColor{Light: "#E6E8EA", Dark: "#202326"} // the cursor's line
	marked lipgloss.TerminalColor = lipgloss.AdaptiveColor{Light: "#C4C8CC", Dark: "#3A3E43"} // the marked block
	paper  lipgloss.TerminalColor = lipgloss.AdaptiveColor{Light: "#FFFFFF", Dark: "#141517"}
)

// styles is every style Jewel draws with, made from the palette.
type styles struct {
	text, keyword, str, comment, number, call lipgloss.Style
	gutter, gutterHere, gutterBad             lipgloss.Style
	title, titleDim, rule, status, statusBad  lipgloss.Style
	key, keyLabel, cursor, prompt             lipgloss.Style
}

var st styles

func init() { makeStyles() }

// makeStyles builds the styles from the palette as it is now. Every style
// paints Jewel's own paper behind it, so it looks the same in any terminal,
// whatever that terminal's own colours are.
func makeStyles() {
	n := func() lipgloss.Style { return lipgloss.NewStyle().Background(paper) }
	st = styles{
		text:       n().Foreground(ink),
		keyword:    n().Foreground(ink).Bold(true),
		str:        n().Foreground(steel),
		comment:    n().Foreground(muted).Italic(true),
		number:     n().Foreground(steel).Bold(true),
		call:       n().Foreground(ink).Bold(true),
		gutter:     n().Foreground(faint),
		gutterHere: n().Foreground(ink).Bold(true),
		gutterBad:  n().Foreground(red).Bold(true),
		title:      n().Foreground(ink).Bold(true),
		titleDim:   n().Foreground(muted),
		rule:       n().Foreground(ink),
		status:     n().Foreground(muted),
		statusBad:  n().Foreground(red).Bold(true),
		key:        n().Background(ink).Foreground(paper).Bold(true),
		keyLabel:   n().Foreground(ink),
		cursor:     n().Background(red).Foreground(white),
		prompt:     n().Foreground(ink).Bold(true),
	}
}

// classStyle is the style for a class of character.
func classStyle(c Class) lipgloss.Style {
	switch c {
	case cKeyword:
		return st.keyword
	case cString:
		return st.str
	case cComment:
		return st.comment
	case cNumber:
		return st.number
	case cCall:
		return st.call
	}
	return st.text
}

// ChooseLook settles light or dark before the first frame. On the Linux
// console it's the console's own sixteen colours (it can't show the
// greys, and is always light on black). Otherwise, in order: what the
// session says (ESCAPEMENT_BACKGROUND, set by the installer's window), the
// desktop's look from the portal, and last, the terminal's own answer.
func ChooseLook() {
	if os.Getenv("TERM") == "linux" {
		lipgloss.SetHasDarkBackground(true)
		red, white = lipgloss.Color("1"), lipgloss.Color("15")
		ink, muted, faint, steel = lipgloss.Color("15"), lipgloss.Color("7"), lipgloss.Color("8"), lipgloss.Color("14")
		band, marked, paper = lipgloss.Color("0"), lipgloss.Color("8"), lipgloss.Color("0")
		makeStyles()
		return
	}
	switch os.Getenv("ESCAPEMENT_BACKGROUND") {
	case "light":
		SetDark(false)
		return
	case "dark":
		SetDark(true)
		return
	}
	if look, ok := portal.Read(); ok {
		SetDark(look.Mode == "dark")
	}
}

// SetDark switches between the light and dark look.
func SetDark(dark bool) {
	lipgloss.SetHasDarkBackground(dark)
	makeStyles()
}

// LookMsg switches the terminal between the light and dark look while
// Jewel is running (the desktop's look changed).
type LookMsg struct{ Dark bool }
