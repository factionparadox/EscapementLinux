package tui

import "github.com/charmbracelet/lipgloss"

// styles.go holds every colour and text style the installer uses, so the
// look can be changed in one place. Colours are adaptive: the first value
// is for light terminals, the second for dark ones, and lipgloss picks by
// asking the terminal its background colour.

// The installer's look follows the desktop: titanium greys, near-black ink,
// one Swiss red, flush-left text, no boxes for the sake of boxes.
var (
	red   = lipgloss.Color("#E2231A")
	ink   = lipgloss.AdaptiveColor{Light: "#141517", Dark: "#E8EAEC"}
	muted = lipgloss.AdaptiveColor{Light: "#4A4E53", Dark: "#A3A8AD"}
	rule  = lipgloss.AdaptiveColor{Light: "#9EA3A8", Dark: "#3E4247"}
	lcd   = lipgloss.AdaptiveColor{Light: "#2B2F26", Dark: "#C7CFB7"}
	white = lipgloss.Color("#FFFFFF")

	sTitle    = lipgloss.NewStyle().Bold(true).Foreground(ink)
	sHeading  = lipgloss.NewStyle().Bold(true).Foreground(ink)
	sText     = lipgloss.NewStyle().Foreground(ink)
	sMuted    = lipgloss.NewStyle().Foreground(muted)
	sRule     = lipgloss.NewStyle().Foreground(rule)
	sRed      = lipgloss.NewStyle().Foreground(red).Bold(true)
	sCurrent  = lipgloss.NewStyle().Background(red).Foreground(white).Bold(true).Padding(0, 1)
	sSelected = lipgloss.NewStyle().Background(ink).Foreground(lipgloss.AdaptiveColor{Light: "#FFFFFF", Dark: "#141517"}).Bold(true)
	sKey      = lipgloss.NewStyle().Background(ink).Foreground(lipgloss.AdaptiveColor{Light: "#FFFFFF", Dark: "#141517"}).Bold(true).Padding(0, 1)
	sKeyOut   = lipgloss.NewStyle().Border(lipgloss.NormalBorder(), false, true).BorderForeground(ink).Foreground(ink).Padding(0, 0)
	sWarnBox  = lipgloss.NewStyle().Border(lipgloss.NormalBorder()).BorderForeground(red).Padding(0, 2)
	sPet      = lipgloss.NewStyle().Foreground(lcd)
	sErr      = lipgloss.NewStyle().Foreground(red)
)
