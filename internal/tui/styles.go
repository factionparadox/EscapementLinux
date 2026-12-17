package tui

import "github.com/charmbracelet/lipgloss"

// styles.go holds every colour and text style the installer uses, so the
// look can be changed in one place. Colours are adaptive: the first value
// is for light terminals, the second for dark ones, and lipgloss picks by
// asking the terminal its background colour.

// The installer's look follows the desktop: titanium greys, near-black ink,
// one Swiss red, flush-left text, no boxes for the sake of boxes.
var (
	red   lipgloss.TerminalColor = lipgloss.Color("#E2231A")
	ink   lipgloss.TerminalColor = lipgloss.AdaptiveColor{Light: "#141517", Dark: "#E8EAEC"}
	muted lipgloss.TerminalColor = lipgloss.AdaptiveColor{Light: "#4A4E53", Dark: "#A3A8AD"}
	rule  lipgloss.TerminalColor = lipgloss.AdaptiveColor{Light: "#9EA3A8", Dark: "#3E4247"}
	// track is the unfilled part of the progress bar: a pale step off the
	// paper, so the bar reads as one solid object.
	track lipgloss.TerminalColor = lipgloss.AdaptiveColor{Light: "#D7DADD", Dark: "#2B2E32"}
	lcd   lipgloss.TerminalColor = lipgloss.AdaptiveColor{Light: "#2B2F26", Dark: "#C7CFB7"}
	white lipgloss.TerminalColor = lipgloss.Color("#FFFFFF")
	paper lipgloss.TerminalColor = lipgloss.AdaptiveColor{Light: "#FFFFFF", Dark: "#141517"}

	sTitle, sHeading, sText, sMuted, sRule, sRed, sCurrent, sSelected, sKey, sKeyOut, sWarnBox, sPet, sErr lipgloss.Style
)

func init() { makeStyles() }

// makeStyles builds every style from the colours above.
func makeStyles() {
	sTitle = lipgloss.NewStyle().Bold(true).Foreground(ink)
	sHeading = lipgloss.NewStyle().Bold(true).Foreground(ink)
	sText = lipgloss.NewStyle().Foreground(ink)
	sMuted = lipgloss.NewStyle().Foreground(muted)
	sRule = lipgloss.NewStyle().Foreground(rule)
	sRed = lipgloss.NewStyle().Foreground(red).Bold(true)
	sCurrent = lipgloss.NewStyle().Background(red).Foreground(white).Bold(true).Padding(0, 1)
	sSelected = lipgloss.NewStyle().Background(ink).Foreground(paper).Bold(true)
	sKey = lipgloss.NewStyle().Background(ink).Foreground(paper).Bold(true).Padding(0, 1)
	sKeyOut = lipgloss.NewStyle().Border(lipgloss.NormalBorder(), false, true).BorderForeground(ink).Foreground(ink).Padding(0, 0)
	sWarnBox = lipgloss.NewStyle().Border(lipgloss.NormalBorder()).BorderForeground(red).Padding(0, 2)
	sPet = lipgloss.NewStyle().Foreground(lcd)
	sErr = lipgloss.NewStyle().Foreground(red)
}

// UseConsoleColours switches to the Linux console's own sixteen colours.
// The live image runs the installer on the bare console, which can't
// answer the "light or dark?" question and has no true colour, so the
// greys would otherwise be rounded to whatever is nearest (magenta, as
// it turns out). The console is always light text on black: titanium
// becomes its white and greys, and the red stays red.
func UseConsoleColours() {
	lipgloss.SetHasDarkBackground(true)
	red = lipgloss.Color("1")
	ink = lipgloss.Color("15")
	muted = lipgloss.Color("7")
	rule = lipgloss.Color("8")
	track = lipgloss.Color("8")
	lcd = lipgloss.Color("7")
	white = lipgloss.Color("15")
	paper = lipgloss.Color("0")
	makeStyles()
}

// UseBackground tells the installer whether the terminal's background is
// light or dark, instead of asking the terminal. Asking means sending a
// query and waiting for the reply, and a slow machine (a virtual machine
// without acceleration, say) can miss the wait and be taken for dark, which
// on Crystal's titanium paper turns the text nearly white. The live image's
// session knows its background is light and says so through
// ESCAPEMENT_BACKGROUND (see live/session/sway.conf).
func UseBackground(dark bool) {
	lipgloss.SetHasDarkBackground(dark)
	makeStyles()
}
