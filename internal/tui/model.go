// Package tui is the Escapement installer's terminal interface, built on
// Bubble Tea (the Elm architecture: one Model, an Update that returns a new
// Model for each event, and a View that draws it).
//
// The installer is a fixed sequence of pages. Each page fills in part of
// install.Choices; nothing touches a disk until the summary page's "y".
// After that the page switches to a progress view that runs the install
// plan one step at a time.
//
// House rules for the interface, which every page follows:
//   - yes/no questions take a single keypress (y or n), never a typed word;
//   - esc always goes back one page, and never loses what was typed;
//   - the disk is only ever erased after two separate y presses, one on the
//     disk page and one on the summary;
//   - language and keyboard come before anything is typed, and the keyboard
//     takes effect as it's chosen, so passwords are typed with the layout
//     they'll be typed with at login.
//
// Files: model.go has the flow, the shared drawing and the original pages;
// pages.go has the language and network pages; picker.go the searchable
// list they use.
package tui

import (
	"fmt"
	"io"
	"os"
	"strings"
	"time"

	"github.com/charmbracelet/bubbles/spinner"
	"github.com/charmbracelet/bubbles/textinput"
	tea "github.com/charmbracelet/bubbletea"
	"github.com/charmbracelet/lipgloss"

	"github.com/factionparadox/EscapementLinux/internal/install"
)

// screen is which page is showing. The order of the constants is the order
// of the pages, which the sidebar and "step N of 6" rely on.
type screen int

const (
	scWelcome screen = iota
	scRegion
	scNetwork
	scDisk
	scEncryption
	scYou
	scCompanion
	scConfig  // "Your config.star" (learn.go)
	scHaveAGo // "Have a go" (learn.go)
	scGoLesson
	scGoHaveAGo
	scSummary
	scInstalling
	scDone
	scFailed
)

// stepNames label the question pages in the sidebar. Installing, Done and
// Failed aren't questions, so they share a last "Install" entry.
var stepNames = []string{"Welcome", "Language", "Network", "Disk", "Encryption", "You", "Companion", "Your config", "Have a go", "A little Go", "Go: have a go", "Summary"}

// Fields on the "You" page, in the order tab moves through them.
const (
	fFullName = iota
	fUsername
	fHostname
	fPassword
	fPassword2
	nYouFields
)

var youLabels = [nYouFields]string{"Your name", "User name", "Computer name", "Password", "Password again"}

// Options configures a new installer session. Everything read from the
// machine is passed in rather than read here, so tests can run the whole
// installer with made-up disks and a fixed clock.
type Options struct {
	Disks  []install.Disk   // from install.ListDisks
	DryRun bool             // show every step, change nothing
	RAMGB  int              // from install.MemoryGB; sizes swap and the voice
	Log    io.Writer        // where the runner logs each step
	Now    func() time.Time // the date written into config.star

	Firmware install.Firmware // from install.CheckFirmware
	Hardware install.Hardware // from install.DetectHardware

	// The lists the language page offers (install.Languages, Timezones,
	// Keyboards), and the live system's layout setter (ApplyKeyboard).
	Languages, Timezones, Keyboards []install.Option
	ApplyKeyboard                   func(layout string) error

	// The network page's view of the world (install.Online, WifiDevice,
	// Scan, Connect). Nil Online means "offline, no Wi-Fi".
	Online     func() bool
	WifiDevice string
	Scan       func(dev string) ([]install.Network, error)
	Connect    func(dev string, n install.Network, passphrase string) error

	// LogFile is the install log, which the progress page can show.
	LogFile string

	// CheckConfig checks config.star as edited on the summary page (see
	// editconfig.go): its Starlark, and that every package exists. Nil
	// skips the check.
	CheckConfig func(path string) error
}

// Model is the whole installer state. Bubble Tea passes it by value, so
// every Update returns a changed copy rather than mutating in place.
type Model struct {
	opt    Options
	w, h   int    // terminal size, from WindowSizeMsg
	screen screen // which page is showing
	err    string // a problem to show under the current page, cleared on the next key

	c install.Choices // filled in as the pages are answered

	// Language page: language, time zone and keyboard, one open at a time.
	region    [3]picker
	regionIdx int

	// Network page (see pages.go).
	net      netState
	networks []install.Network
	netIdx   int             // highlighted network
	netPass  textinput.Model // the Wi-Fi passphrase field
	netVia   string          // how the machine is online, for the summary

	// Disk page.
	diskIdx      int  // highlighted disk
	askMode      bool // the "which partitions, beside, or erase?" question is open
	confirmErase bool // the "Erase …? y/n" box is open
	smallSwap    bool // s on the disk page: 4 GB swap rather than hibernation-sized
	// Choosing partitions (diskpick.go): which list is showing, the row
	// highlighted in it, and what's been chosen so far.
	pickStage pickStage
	pickIdx   int
	pick      install.Picked

	// Encryption page: first the y/n question, then two passphrase fields.
	encAsked bool // y was pressed, so the fields are showing
	pass     [2]textinput.Model
	passIdx  int // which passphrase field has focus

	// "You" page.
	you    [nYouFields]textinput.Model
	youIdx int // which field has focus
	// userTouched stops the user name being re-suggested from the full name
	// once the person has typed in the user name field themselves.
	userTouched bool

	// Companion page: 0 = no companion; i > 0 = CompanionModels[i-1].
	compIdx int

	// config.star edited on the summary page (editconfig.go): whether it
	// has been, and what the check found wrong with it, if anything.
	configEdited bool
	configBad    string

	// "Have a go" and the Go pages (learn.go).
	goTry    goState
	goLesson goLessonState

	// Install progress.
	steps   []install.Step // the plan, built when y is pressed on the summary
	cur     int            // index of the step running (or that failed)
	runner  install.Runner
	spin    spinner.Model
	lastOut string // last line of output from the most recent step
	reboot  bool   // person pressed r on the finished page
	showLog bool   // l on the progress page: the log's last lines instead of the step list
}

// New builds the installer with sensible defaults filled in: encryption on,
// swap sized for hibernation, time zone and keyboard from the live system,
// and the companion's voice chosen to suit the machine's RAM.
func New(opt Options) Model {
	if opt.Now == nil {
		opt.Now = time.Now
	}
	m := Model{opt: opt, w: 100, h: 32}
	m.runner = install.Runner{DryRun: opt.DryRun, Log: opt.Log}

	for i := range m.pass {
		t := textinput.New()
		t.Prompt = ""
		t.EchoMode = textinput.EchoPassword
		t.EchoCharacter = '■' // a square, as everywhere in Titanium: no dots
		t.CharLimit = 128
		t.Width = 40
		m.pass[i] = t
	}
	for i := range m.you {
		t := textinput.New()
		t.Prompt = ""
		t.CharLimit = 64
		t.Width = 40
		if i == fPassword || i == fPassword2 {
			t.EchoMode = textinput.EchoPassword
			t.EchoCharacter = '■'
		}
		m.you[i] = t
	}

	// The language page's three lists, each starting on the live system's
	// own setting (or British English, Escapement's default).
	lang := os.Getenv("LANG")
	if lang == "" || lang == "C" || lang == "C.UTF-8" {
		lang = "en_GB.UTF-8"
	}
	m.region[0] = newPicker("Language", opt.Languages, lang)
	m.region[0].codes = true
	m.region[1] = newPicker("Time zone", opt.Timezones, install.LocalTimezone())
	m.region[2] = newPicker("Keyboard", opt.Keyboards, defaultKeyboard(lang, opt.Keyboards))
	m.region[2].codes = true

	p := textinput.New()
	p.Prompt = ""
	p.EchoMode = textinput.EchoPassword
	p.EchoCharacter = '■'
	p.CharLimit = 128
	p.Width = 40
	m.netPass = p

	m.c.Hardware = opt.Hardware

	m.c.Encrypt = true
	m.c.SwapGB = install.SwapForHibernation(opt.RAMGB)
	m.c.Companion = true
	rec := install.DefaultVoice(opt.RAMGB)
	m.goTry.input = newGoInput()
	m.goLesson.input = newGoLessonInput()
	m.compIdx = 1 // no voice, but a companion
	for i, cm := range install.CompanionModels {
		if cm.ID == rec {
			m.compIdx = i + 1
		}
	}

	m.spin = spinner.New()
	// A small square stepping round its four corners, like an escape
	// wheel ticking: squares, not dots (Titanium has no dot motifs).
	m.spin.Spinner = spinner.Spinner{Frames: []string{"▘", "▝", "▗", "▖"}, FPS: time.Second / 4}
	m.spin.Style = sRed
	return m
}

// defaultKeyboard guesses the layout the keyboard list starts on: an
// explicit XKB layout if the session sets one, otherwise the one named
// for the default language's country. It's only where the list starts.
func defaultKeyboard(lang string, opts []install.Option) string {
	if l := os.Getenv("XKB_DEFAULT_LAYOUT"); l != "" {
		return l
	}
	// The language's country, as a layout: en_GB → gb, fr_FR → fr,
	// de_AT → at. Most countries' layouts are named this way; where one
	// isn't in the list, US it is.
	if i := strings.IndexByte(lang, '_'); i >= 0 && len(lang) >= i+3 {
		want := strings.ToLower(lang[i+1 : i+3])
		for _, o := range opts {
			if o.Value == want {
				return want
			}
		}
	}
	return "us"
}

// Choices returns what has been chosen so far (used by tests).
func (m Model) Choices() install.Choices { return m.c }

func (m Model) Init() tea.Cmd { return nil }

// stepMsg reports that step i of the plan has finished.
type stepMsg struct {
	i   int
	out string
	err error
}

// runStep returns a command that runs step i in the background and reports
// back with a stepMsg. Bubble Tea runs commands off the UI goroutine, so the
// spinner keeps turning while a slow step (like building a generation) runs.
// In a dry run each step pauses briefly so the progress is watchable.
func (m Model) runStep(i int) tea.Cmd {
	s := m.steps[i]
	r := m.runner
	dry := m.opt.DryRun
	return func() tea.Msg {
		if dry {
			time.Sleep(120 * time.Millisecond)
		}
		out, err := r.Do(s)
		return stepMsg{i: i, out: out, err: err}
	}
}

func (m Model) Update(msg tea.Msg) (tea.Model, tea.Cmd) {
	switch msg := msg.(type) {
	case tea.WindowSizeMsg:
		m.w, m.h = msg.Width, msg.Height
		return m, nil
	case spinner.TickMsg:
		busy := m.screen == scInstalling || (m.screen == scNetwork && (m.net == netScanning || m.net == netJoining))
		if !busy {
			return m, nil
		}
		var cmd tea.Cmd
		m.spin, cmd = m.spin.Update(msg)
		return m, cmd
	case stepMsg:
		return m.afterStep(msg)
	case scanMsg:
		return m.afterScan(msg)
	case joinMsg:
		return m.afterJoin(msg)
	case editedMsg:
		return m.afterEdit(msg)
	case tea.KeyMsg:
		// ctrl+c leaves from any page except mid-install, where quitting
		// would leave a half-made disk. Failures stop the install instead,
		// and the failure page offers q.
		if msg.String() == "ctrl+c" && m.screen != scInstalling {
			return m, tea.Quit
		}
		return m.key(msg)
	}
	return m, nil
}

// afterStep moves the install on after a step finishes: to the next step,
// to the finished page after the last one, or to the failure page, where
// the failed step can be retried with r.
func (m Model) afterStep(msg stepMsg) (tea.Model, tea.Cmd) {
	m.lastOut = lastLine(msg.out)
	if msg.err != nil {
		m.err = msg.err.Error()
		m.screen = scFailed
		return m, nil
	}
	m.cur = msg.i + 1
	if m.cur >= len(m.steps) {
		m.screen = scDone
		return m, nil
	}
	return m, m.runStep(m.cur)
}

// lastLine returns the final line of a command's output, which is usually
// the most useful one to show while it runs.
func lastLine(s string) string {
	s = strings.TrimSpace(s)
	if i := strings.LastIndex(s, "\n"); i >= 0 {
		s = s[i+1:]
	}
	return s
}

// key handles a keypress for whichever page is showing.
func (m Model) key(k tea.KeyMsg) (tea.Model, tea.Cmd) {
	m.err = ""
	key := k.String()

	if key == "esc" {
		return m.back()
	}

	switch m.screen {
	case scWelcome:
		// Without UEFI nothing Escapement installs could start, so the
		// welcome page says so and goes no further.
		if key == "enter" && (m.opt.Firmware.UEFI || m.opt.DryRun) {
			m.screen = scRegion
			return m, m.region[m.regionIdx].focus()
		}

	case scRegion:
		return m.regionKey(k)

	case scNetwork:
		return m.networkKey(k)

	case scDisk:
		// Enter on a disk with anything on it opens a question: choose
		// which partitions to use, install into its free space (when there
		// is room), or erase it all; then a y/n confirmation. The disk is
		// recorded as chosen only on y, and n closes the box without
		// moving on.
		if m.pickStage != pickNone {
			return m.pickKey(key)
		}
		if m.askMode {
			d := m.opt.Disks[m.diskIdx]
			switch key {
			case "p", "P":
				if canPick(d) {
					m.askMode = false
					m.c.Picked = nil
					m.startPick()
				}
			case "e", "E":
				m.c.Alongside, m.c.Picked = false, nil
				m.askMode, m.confirmErase = false, true
			case "b", "B":
				if d.CanGoAlongside() {
					m.c.Alongside, m.c.Picked = true, nil
					m.askMode, m.confirmErase = false, true
				}
			}
			return m, nil
		}
		if m.confirmErase {
			switch key {
			case "y", "Y":
				m.c.Disk = m.opt.Disks[m.diskIdx]
				m.c.SwapGB = m.swapGB()
				m.confirmErase = false
				m.screen = scEncryption
			case "n", "N":
				m.confirmErase = false
			}
			return m, nil
		}
		switch key {
		case "s", "S":
			m.smallSwap = !m.smallSwap
		case "up", "k":
			if m.diskIdx > 0 {
				m.diskIdx--
			}
		case "down", "j":
			if m.diskIdx < len(m.opt.Disks)-1 {
				m.diskIdx++
			}
		case "enter":
			if len(m.opt.Disks) > 0 {
				if d := m.opt.Disks[m.diskIdx]; canPick(d) || d.CanGoAlongside() {
					m.askMode = true
				} else {
					m.c.Alongside, m.c.Picked = false, nil
					m.confirmErase = true
				}
			}
		}

	case scEncryption:
		// y/n answers the question in one keypress. y then shows the
		// passphrase fields, which take over the keys until they're filled.
		if !m.encAsked {
			switch key {
			case "y", "Y":
				m.c.Encrypt = true
				m.encAsked = true
				m.passIdx = 0
				return m, m.focusPass()
			case "n", "N":
				m.c.Encrypt = false
				m.c.Passphrase = ""
				m.screen = scYou
				return m, m.focusYou()
			}
			return m, nil
		}
		return m.passKey(k)

	case scYou:
		return m.youKey(k)

	case scCompanion:
		n := len(install.CompanionModels) + 1
		switch key {
		case "up", "k":
			if m.compIdx > 0 {
				m.compIdx--
			}
		case "down", "j":
			if m.compIdx < n-1 {
				m.compIdx++
			}
		case "enter":
			m.applyCompanion()
			m.screen = scConfig
		}

	case scConfig:
		return m.configKey(k)

	case scHaveAGo:
		return m.haveAGoKey(k)

	case scGoLesson:
		if key == "enter" {
			m.screen = scGoHaveAGo
			return m, m.goLesson.input.Focus()
		}

	case scGoHaveAGo:
		return m.goLessonKey(k)

	case scSummary:
		switch key {
		case "e", "E":
			return m.editConfig()
		case "r", "R":
			if m.configEdited {
				m.freshConfig()
			}
		case "y", "Y":
			if m.configBad != "" {
				m.err = "config.star needs fixing first: e to open it, or r to start it afresh."
				return m, nil
			}
			// This is the point of no return. The plan is built now, from
			// the final choices, and the first step starts at once.
			steps, err := install.Plan(m.c, m.opt.Now())
			if err != nil {
				m.err = err.Error()
				return m, nil
			}
			m.steps = steps
			m.cur = 0
			m.screen = scInstalling
			return m, tea.Batch(m.spin.Tick, m.runStep(0))
		case "n", "N":
			m.screen = scGoHaveAGo
			return m, m.goLesson.input.Focus()
		}

	case scDone:
		switch key {
		case "r":
			if !m.opt.DryRun {
				m.reboot = true
				return m, tea.Quit
			}
		case "q", "enter":
			return m, tea.Quit
		}

	case scInstalling:
		// l swaps the list of steps for the log's last lines, and back.
		if key == "l" {
			m.showLog = !m.showLog
		}

	case scFailed:
		switch key {
		case "r":
			m.screen = scInstalling
			m.showLog = false
			return m, tea.Batch(m.spin.Tick, m.runStep(m.cur))
		case "q":
			return m, tea.Quit
		}
	}
	return m, nil
}

// swapGB is the swap size the disk page has settled on: enough to hold all
// of RAM, so the machine can hibernate, or a small 4 GB that can't.
func (m Model) swapGB() int {
	if m.smallSwap {
		return 4
	}
	return install.SwapForHibernation(m.opt.RAMGB)
}

// WantsReboot and Reboot exist because a TUI can't restart the machine
// from inside itself: the screen has to be handed back first. So r on the
// finished page sets a flag and quits, and the command reboots afterwards.

// WantsReboot reports whether the person asked to restart at the end.
func (m Model) WantsReboot() bool { return m.reboot }

// Reboot restarts the machine; the command calls it after the TUI has closed.
func Reboot() error { return execReboot() }

// applyCompanion copies the companion page's highlighted row into Choices.
func (m *Model) applyCompanion() {
	if m.compIdx == 0 {
		m.c.Companion = false
		m.c.CompanionModel = ""
		return
	}
	m.c.Companion = true
	m.c.CompanionModel = install.CompanionModels[m.compIdx-1].ID
	m.c.CompanionLater = ""
	// A voice that isn't on the stick has to be downloaded. With no
	// network, install the stick's voice now and write the chosen one in,
	// ready to switch to once online.
	if id := m.c.CompanionModel; id != "" && !install.OnStick(id) && m.netVia == "" && !m.opt.DryRun {
		m.c.CompanionLater = id
		m.c.CompanionModel = ""
		for _, cm := range install.CompanionModels {
			if install.OnStick(cm.ID) {
				m.c.CompanionModel = cm.ID
				break
			}
		}
	}
}

// back handles esc: one page back, or out of a sub-step (the erase box, the
// passphrase fields) to the question that opened it. Typed values are kept.
func (m Model) back() (tea.Model, tea.Cmd) {
	switch m.screen {
	case scRegion:
		m.region[m.regionIdx].blur()
		m.screen = scWelcome
	case scNetwork:
		if m.net == netPassphrase {
			m.net = netList
			m.netPass.Blur()
			return m, nil
		}
		m.screen = scRegion
		return m, m.region[m.regionIdx].focus()
	case scDisk:
		switch {
		case m.pickStage != pickNone:
			m.pickBack()
		case m.askMode:
			m.askMode = false
		case m.confirmErase:
			m.confirmErase = false
		default:
			m.screen = scNetwork
		}
	case scEncryption:
		if m.encAsked {
			m.encAsked = false
			m.pass[0].Blur()
			m.pass[1].Blur()
		} else {
			m.screen = scDisk
		}
	case scYou:
		m.screen = scEncryption
		m.encAsked = false
	case scCompanion:
		m.screen = scYou
		return m, m.focusYou()
	case scConfig:
		m.screen = scCompanion
	case scHaveAGo:
		m.goTry.input.Blur()
		m.screen = scConfig
	case scGoLesson:
		m.screen = scHaveAGo
		return m, m.goTry.input.Focus()
	case scGoHaveAGo:
		m.goLesson.input.Blur()
		m.screen = scGoLesson
	case scSummary:
		m.screen = scGoHaveAGo
		return m, m.goLesson.input.Focus()
	}
	return m, nil
}

// focusPass gives keyboard focus to the current passphrase field only.
// Returning Focus()'s command starts its cursor blinking.
func (m *Model) focusPass() tea.Cmd {
	for i := range m.pass {
		m.pass[i].Blur()
	}
	return m.pass[m.passIdx].Focus()
}

// passKey handles keys while the passphrase fields are showing. Enter on the
// first field moves to the second; enter on the second checks both.
func (m Model) passKey(k tea.KeyMsg) (tea.Model, tea.Cmd) {
	switch k.String() {
	case "tab", "down":
		m.passIdx = (m.passIdx + 1) % 2
		return m, m.focusPass()
	case "shift+tab", "up":
		m.passIdx = (m.passIdx + 1) % 2
		return m, m.focusPass()
	case "enter":
		if m.passIdx == 0 {
			m.passIdx = 1
			return m, m.focusPass()
		}
		p, p2 := m.pass[0].Value(), m.pass[1].Value()
		switch {
		case len(p) < 8:
			m.err = "The passphrase needs at least 8 characters."
			m.passIdx = 0
			return m, m.focusPass()
		case p != p2:
			m.err = "The two passphrases don't match."
			m.pass[1].SetValue("")
			return m, m.focusPass()
		}
		m.c.Passphrase = p
		m.screen = scYou
		return m, m.focusYou()
	}
	var cmd tea.Cmd
	m.pass[m.passIdx], cmd = m.pass[m.passIdx].Update(k)
	return m, cmd
}

// focusYou gives keyboard focus to the current field on the "You" page.
func (m *Model) focusYou() tea.Cmd {
	for i := range m.you {
		m.you[i].Blur()
	}
	return m.you[m.youIdx].Focus()
}

// youKey handles keys on the "You" page. Enter moves down the form like
// tab does, and on the last field checks everything and moves on.
func (m Model) youKey(k tea.KeyMsg) (tea.Model, tea.Cmd) {
	switch k.String() {
	case "tab", "down":
		m.youIdx = (m.youIdx + 1) % nYouFields
		return m, m.focusYou()
	case "shift+tab", "up":
		m.youIdx = (m.youIdx + nYouFields - 1) % nYouFields
		return m, m.focusYou()
	case "enter":
		if m.youIdx < nYouFields-1 {
			m.youIdx++
			return m, m.focusYou()
		}
		if bad, msg := m.checkYou(); msg != "" {
			m.err = msg
			m.youIdx = bad
			return m, m.focusYou()
		}
		m.c.FullName = strings.TrimSpace(m.you[fFullName].Value())
		m.c.Username = m.you[fUsername].Value()
		m.c.Hostname = m.you[fHostname].Value()
		m.c.Password = m.you[fPassword].Value()
		for i := range m.you {
			m.you[i].Blur()
		}
		m.screen = scCompanion
		return m, nil
	}
	if m.youIdx == fUsername {
		m.userTouched = true
	}
	// Anything else is typing into the focused field. While the person is
	// typing their full name, keep the suggested user name in step with it
	// until they edit the user name themselves.
	var cmd tea.Cmd
	m.you[m.youIdx], cmd = m.you[m.youIdx].Update(k)
	if m.youIdx == fFullName && !m.userTouched {
		m.you[fUsername].SetValue(install.SuggestUsername(m.you[fFullName].Value()))
	}
	return m, cmd
}

// checkYou validates the "You" page. It returns the field to put the
// cursor back on and a message, or (0, "") when everything is fine.
func (m Model) checkYou() (int, string) {
	if err := install.ValidUsername(m.you[fUsername].Value()); err != nil {
		return fUsername, "User name: " + err.Error() + "."
	}
	if err := install.ValidHostname(m.you[fHostname].Value()); err != nil {
		return fHostname, "Computer name: " + err.Error() + "."
	}
	if m.you[fPassword].Value() == "" {
		return fPassword, "Choose a password."
	}
	if m.you[fPassword].Value() != m.you[fPassword2].Value() {
		return fPassword2, "The two passwords don't match."
	}
	return 0, ""
}

// ---------- view ----------
//
// Layout, top to bottom: a title line with "step N of 6" on the right, a
// heavy rule, the sidebar of steps beside the current page, a light rule,
// and a footer with the keys on the left and the egg's line on the right.
// Width is clamped to 60–120 columns so the page reads well on anything
// from a VM console to a wide terminal.

// View draws the whole screen.
func (m Model) View() string {
	// A column at most 112 wide, centred, using the whole height: the
	// header at the top, the keys at the bottom, the page between, as a
	// Swiss poster sits its type on a grid with generous margins.
	w := m.w
	if w == 0 {
		w = 100
	}
	inner := min(112, w-8)
	if inner < 56 {
		inner = max(40, w-2)
	}
	left := max(1, (w-inner)/2)

	// ── Header: the name, and where you are ──
	stepN, total := m.stepNumber(), len(stepNames)
	right := fmt.Sprintf("%02d / %02d", stepN, total)
	sub := fmt.Sprintf("step %d of %d", stepN, total)
	switch m.screen {
	case scInstalling, scFailed:
		right, sub = "——", "installing"
	case scDone:
		right, sub = "■", "finished"
	}
	if m.opt.DryRun {
		sub = "dry run · " + sub
	}
	mark := sRed.Render("■") + " " + sTitle.Render("ESCAPEMENT") + "  " + sMuted.Render("Installer")
	rightBlock := sMuted.Render(sub) + "   " + sTitle.Render(right)
	head := mark + strings.Repeat(" ", max(1, inner-lipgloss.Width(mark)-lipgloss.Width(rightBlock))) + rightBlock
	heavy := lipgloss.NewStyle().Foreground(ink).Render(strings.Repeat("━", inner))

	// ── The page, beside the list of steps ──
	side := m.sidebar()
	gap := "    "
	divider := sRule.Render(strings.TrimRight(strings.Repeat("│\n", max(1, lipgloss.Height(side))), "\n"))
	bodyW := min(76, inner-lipgloss.Width(side)-2*len(gap)-1)
	body := lipgloss.NewStyle().Width(bodyW).Render(m.body(bodyW))
	if lipgloss.Height(body) > lipgloss.Height(side) {
		divider = sRule.Render(strings.TrimRight(strings.Repeat("│\n", lipgloss.Height(body)), "\n"))
	}
	main := lipgloss.JoinHorizontal(lipgloss.Top, side, gap, divider, gap, body)

	// ── Footer: the keys, and the egg ──
	keys := m.keys()
	pet := sPet.Render(m.petLine())
	foot := keys + strings.Repeat(" ", max(1, inner-lipgloss.Width(keys)-lipgloss.Width(pet))) + pet
	line := sRule.Render(strings.Repeat("─", inner))

	top := lipgloss.JoinVertical(lipgloss.Left, "", head, heavy, "", "", main)
	bottom := lipgloss.JoinVertical(lipgloss.Left, line, foot, "")
	// Push the footer to the bottom of the screen when there's room.
	fill := m.h - lipgloss.Height(top) - lipgloss.Height(bottom)
	page := top + "\n" + strings.Repeat("\n", max(1, fill)) + bottom
	return lipgloss.NewStyle().PaddingLeft(left).Render(page)
}

// chromeLines is how many lines View puts around the page: a blank line,
// the header and its rule, two blank lines above; the rule, the keys and a
// blank line below; and at least one line of space between.
const chromeLines = 9

// bodyHeight is how many lines the page itself can use before the screen
// scrolls, or 0 when the window's size isn't known yet.
func (m Model) bodyHeight() int {
	if m.h == 0 {
		return 0
	}
	return m.h - chromeLines
}

// stepNumber is the 1-based page number for the header.
func (m Model) stepNumber() int {
	if m.screen > scSummary {
		return len(stepNames)
	}
	return int(m.screen) + 1
}

// sidebar lists the pages as a numbered column: done ones muted with a
// tick, the current one marked with the red square, later ones plain.
// Once installing, a seventh entry appears.
func (m Model) sidebar() string {
	row := func(n int, name string, state int) string {
		num := fmt.Sprintf("%02d", n)
		switch state {
		case 0: // current
			return sRed.Render("■ ") + sTitle.Render(num+"  "+name)
		case 1: // done
			// Done: a grey square where the red one was.
			return sRule.Render("■ ") + sMuted.Render(num+"  "+name)
		}
		return sText.Render("  " + num + "  " + name)
	}
	var rows []string
	for i, name := range stepNames {
		state := 2
		switch {
		case m.screen < scInstalling && i == int(m.screen):
			state = 0
		case i < int(m.screen):
			state = 1
		}
		rows = append(rows, row(i+1, name, state))
	}
	if m.screen >= scInstalling {
		state := 0
		if m.screen == scDone {
			state = 1
		}
		rows = append(rows, "", row(len(stepNames)+1, "Install", state))
	}
	return lipgloss.NewStyle().Width(20).Render(lipgloss.JoinVertical(lipgloss.Left, rows...))
}

// keys draws the footer's keys as small labels, each key set in a solid
// block, as on a Rams control panel.
func (m Model) keys() string {
	var parts []string
	for _, k := range m.helpKeys() {
		if k[0] == "" {
			parts = append(parts, sMuted.Render(k[1]))
			continue
		}
		parts = append(parts, sKey.Render(k[0])+" "+sMuted.Render(k[1]))
	}
	return strings.Join(parts, "    ")
}

// helpKeys is the current page's keys: key, then what it does. A key of
// "" is a note rather than a key.
func (m Model) helpKeys() [][2]string {
	switch m.screen {
	case scWelcome:
		if !m.opt.Firmware.UEFI && !m.opt.DryRun {
			return [][2]string{{"ctrl+c", "leave"}}
		}
		return [][2]string{{"enter", "begin"}, {"ctrl+c", "leave"}}
	case scRegion:
		return [][2]string{{"type", "search"}, {"↑↓", "move"}, {"enter", "choose"}, {"tab", "next list"}, {"esc", "back"}}
	case scNetwork:
		switch m.net {
		case netList:
			return [][2]string{{"↑↓", "move"}, {"enter", "join"}, {"r", "look again"}, {"s", "skip"}, {"esc", "back"}}
		case netPassphrase:
			return [][2]string{{"enter", "join"}, {"esc", "back"}}
		case netScanning, netJoining:
			return [][2]string{{"", "a moment…"}}
		}
		return [][2]string{{"enter", "continue"}, {"esc", "back"}}
	case scDisk:
		if m.pickStage == pickConfirm {
			return [][2]string{{"y", "yes"}, {"n", "go back"}}
		}
		if m.pickStage != pickNone {
			return [][2]string{{"↑↓", "move"}, {"enter", "choose"}, {"esc", "back"}}
		}
		if m.askMode {
			keys := [][2]string{}
			d := m.opt.Disks[m.diskIdx]
			if canPick(d) {
				keys = append(keys, [2]string{"p", "choose partitions"})
			}
			if d.CanGoAlongside() {
				keys = append(keys, [2]string{"b", "free space"})
			}
			return append(keys, [2]string{"e", "erase it all"}, [2]string{"esc", "back"})
		}
		if m.confirmErase {
			return [][2]string{{"y", "yes"}, {"n", "keep looking"}}
		}
		return [][2]string{{"↑↓", "move"}, {"enter", "choose"}, {"s", "swap size"}, {"esc", "back"}}
	case scEncryption:
		if !m.encAsked {
			return [][2]string{{"y", "encrypt"}, {"n", "don't"}, {"esc", "back"}}
		}
		return [][2]string{{"tab", "next field"}, {"enter", "continue"}, {"esc", "back"}}
	case scYou:
		return [][2]string{{"tab", "next field"}, {"enter", "continue"}, {"esc", "back"}}
	case scCompanion:
		return [][2]string{{"↑↓", "move"}, {"enter", "choose"}, {"esc", "back"}}
	case scConfig:
		return [][2]string{{"enter", "have a go"}, {"esc", "back"}}
	case scHaveAGo:
		if m.goTry.ok && strings.TrimSpace(m.goTry.input.Value()) == m.goTry.checked {
			return [][2]string{{"enter", "continue"}, {"ctrl+r", "start again"}, {"esc", "back"}}
		}
		return [][2]string{{"type", "edit"}, {"enter", "check it"}, {"ctrl+r", "start again"}, {"esc", "back"}}
	case scGoLesson:
		return [][2]string{{"enter", "have a go"}, {"esc", "back"}}
	case scGoHaveAGo:
		if m.goLesson.results != nil && strings.TrimSpace(m.goLesson.input.Value()) == m.goLesson.ran {
			return [][2]string{{"enter", "continue"}, {"ctrl+r", "start again"}, {"esc", "back"}}
		}
		return [][2]string{{"type", "edit"}, {"enter", "run it"}, {"ctrl+r", "start again"}, {"esc", "back"}}
	case scSummary:
		if m.configEdited {
			return [][2]string{{"y", "install"}, {"e", "edit config.star"}, {"r", "start it afresh"}, {"n", "go back"}}
		}
		return [][2]string{{"y", "install"}, {"e", "edit config.star"}, {"n", "go back"}}
	case scInstalling:
		l := "show the log"
		if m.showLog {
			l = "show the steps"
		}
		return [][2]string{{"l", l}, {"", "please don't turn the computer off"}}
	case scDone:
		if m.opt.DryRun {
			return [][2]string{{"q", "leave"}}
		}
		return [][2]string{{"r", "restart"}, {"q", "stay here"}}
	case scFailed:
		return [][2]string{{"r", "try that step again"}, {"q", "leave"}}
	}
	return nil
}

// petLine is the companion's egg speaking in the footer. It hatches on the
// new system's first boot, so in the installer it is only ever an egg.
func (m Model) petLine() string {
	switch m.screen {
	case scInstalling:
		return "the egg is warm"
	case scDone:
		return "it will hatch on first boot"
	case scFailed:
		return "the egg is safe"
	}
	return "an egg is waiting"
}

// body draws the current page, w columns wide, with any error under it.
func (m Model) body(w int) string {
	var out string
	switch m.screen {
	case scWelcome:
		out = m.viewWelcome(w)
	case scRegion:
		out = m.viewRegion(w)
	case scNetwork:
		out = m.viewNetwork(w)
	case scDisk:
		out = m.viewDisk(w)
	case scEncryption:
		out = m.viewEncryption(w)
	case scYou:
		out = m.viewYou(w)
	case scCompanion:
		out = m.viewCompanion(w)
	case scConfig:
		out = m.viewConfig(w)
	case scHaveAGo:
		out = m.viewHaveAGo(w)
	case scGoLesson:
		out = m.viewGoLesson(w)
	case scGoHaveAGo:
		out = m.viewGoHaveAGo(w)
	case scSummary:
		out = m.viewSummary(w)
	case scInstalling, scDone, scFailed:
		out = m.viewInstalling(w)
	}
	if m.err != "" && m.screen != scFailed {
		out += "\n\n" + sErr.Render(m.err)
	}
	return out
}

// para wraps a paragraph of body text to w columns.
func para(w int, s string) string { return lipgloss.NewStyle().Width(w).Foreground(ink).Render(s) }

func (m Model) viewDisk(w int) string {
	lines := []string{
		sHeading.Render("Where should it go?"),
		"",
		para(w, "Your system and your files each get their own space, so later updates never touch your files."),
		"",
	}
	if len(m.opt.Disks) == 0 {
		lines = append(lines, sErr.Render("No suitable disk found. Disks need at least 16 GB, and the one this installer runs from is left out."))
		return strings.Join(lines, "\n")
	}
	for i, d := range m.opt.Disks {
		name := strings.TrimPrefix(d.Path, "/dev/")
		note := "empty"
		if len(d.Parts) > 0 {
			note = fmt.Sprintf("%d partitions", len(d.Parts))
		}
		if d.Systems == 1 {
			note = "1 system found"
		} else if d.Systems > 1 {
			note = fmt.Sprintf("%d systems found", d.Systems)
		}
		if d.Removable {
			note += " · removable"
		}
		mark := " "
		if i == m.diskIdx {
			mark = "›"
		}
		row := fmt.Sprintf(" %-2s %-10s %-22s %-9s %s", mark, name, trunc(d.Model, 22), d.SizeText(), note)
		if i == m.diskIdx {
			lines = append(lines, sSelected.Width(w).Render(row))
		} else {
			lines = append(lines, sText.Render(row))
		}
	}

	// Choosing partitions takes over the rest of the page.
	d := m.opt.Disks[m.diskIdx]
	if m.pickStage != pickNone {
		return strings.Join(append(append(lines, ""), m.viewPick(w)...), "\n")
	}

	// What's on the highlighted disk now, so nothing is erased unseen.
	lines = append(lines, "", sHeading.Render("On "+strings.TrimPrefix(d.Path, "/dev/")+" now"))
	if len(d.Parts) == 0 {
		lines = append(lines, sMuted.Render("Nothing: no partitions."))
	}
	for _, p := range d.Parts {
		lines = append(lines, sText.Render(fmt.Sprintf("   %-14s %-9s %s", strings.TrimPrefix(p.Path, "/dev/"), install.HumanSize(p.Size), trunc(p.What(), w-30))))
	}
	if d.FreeBytes >= 1e9 && len(d.Parts) > 0 {
		lines = append(lines, sMuted.Render(fmt.Sprintf("   %s not in any partition", install.HumanSize(d.FreeBytes))))
	}

	swap := fmt.Sprintf("%d GB swap, enough to hibernate", install.SwapForHibernation(m.opt.RAMGB))
	if m.smallSwap {
		swap = "4 GB swap, no hibernation"
	}
	lines = append(lines, "",
		sHeading.Render("What it will make"),
		sText.Render("rpool/store ─ ROOT/gen-1 ─ var ─ home ─ log"),
		sMuted.Render("512 MB boot · "+swap+" · the rest for ZFS"),
	)

	name := strings.TrimPrefix(d.Path, "/dev/")
	switch {
	case m.askMode:
		q := sHeading.Render("How should it go on " + name + "?")
		q += "\n"
		if canPick(d) {
			q += "\n" + sKey.Render("p") + "  " + sText.Render("Choose which partitions to use, keeping the rest")
		}
		if d.CanGoAlongside() {
			q += "\n" + sKey.Render("b") + "  " + sText.Render(fmt.Sprintf("Use the %s free, keeping everything", install.HumanSize(d.FreeBytes)))
		}
		q += "\n" + sKey.Render("e") + "  " + sText.Render("Erase the whole disk")
		lines = append(lines, "", sWarnBox.Width(w-2).Render(q))
	case m.confirmErase:
		q := fmt.Sprintf("Erase %s and continue?", name)
		if m.c.Alongside {
			q = fmt.Sprintf("Use the %s free on %s, keeping what's there?", install.HumanSize(d.FreeBytes), name)
		}
		keys := sKey.Render("y") + " yes   " + sKey.Render("n") + " go back"
		// The question and its keys share a line when they fit; otherwise
		// the keys go underneath rather than wrapping mid-phrase.
		box := sHeading.Render(q) + "\n\n" + keys
		if gap := w - 8 - lipgloss.Width(q) - lipgloss.Width(keys); gap >= 2 {
			box = sHeading.Render(q) + strings.Repeat(" ", gap) + keys
		}
		lines = append(lines, "", sWarnBox.Width(w-2).Render(box))
	}
	page := strings.Join(lines, "\n")
	// With a question open the page can outgrow a short window, pushing the
	// header off the top; the introduction goes first, as it's been read.
	if room := m.bodyHeight(); room > 0 && lipgloss.Height(page) > room {
		page = strings.Join(append(lines[:2:2], lines[4:]...), "\n")
	}
	return page
}

func (m Model) viewEncryption(w int) string {
	lines := []string{
		sHeading.Render("Lock it with a passphrase?"),
		"",
		para(w, "Encryption keeps your files unreadable if the laptop is lost or stolen. You type the passphrase once when it starts. Swap is locked with it too, so hibernation stays private."),
		"",
	}
	if !m.encAsked {
		lines = append(lines,
			sKey.Render("y")+"  "+sHeading.Render("Encrypt")+sMuted.Render("   recommended for a laptop"),
			"",
			sKey.Render("n")+"  "+sText.Render("Don't encrypt"),
		)
		return strings.Join(lines, "\n")
	}
	labels := []string{"Passphrase", "Passphrase again"}
	for i := range m.pass {
		l := sMuted.Render(labels[i])
		if i == m.passIdx {
			l = sHeading.Render(labels[i])
		}
		lines = append(lines, l, m.pass[i].View(), sRule.Render(strings.Repeat("─", min(44, w))), "")
	}
	lines = append(lines, sMuted.Render("At least 8 characters. A few unrelated words works well, and there is no way to recover it."))
	return strings.Join(lines, "\n")
}

func (m Model) viewYou(w int) string {
	lines := []string{sHeading.Render("Who is this computer for?"), ""}
	for i := range m.you {
		l := sMuted.Width(18).Render(youLabels[i])
		if i == m.youIdx {
			l = sHeading.Width(18).Render(youLabels[i])
		}
		lines = append(lines, l+m.you[i].View())
	}
	lines = append(lines, "", sMuted.Render("The user name is made from your name; change it if you like."))
	return strings.Join(lines, "\n")
}

func (m Model) viewCompanion(w int) string {
	lines := []string{
		sHeading.Render("Meet your companion"),
		"",
		para(w, "Escapement comes with a small creature that lives in the corner of your desktop. It starts as an egg and hatches the first time you start up. Then it grows into one of its forms from how you use the computer (writing, making, watching), keeps a diary of the system's life, and never dies."),
		"",
		para(w, "With a voice it can talk back, a little. The voice runs only on this computer: nothing it hears ever leaves it. Choose one below, or none; you can change your mind later in Settings."),
		"",
	}
	opts := []struct{ label, note string }{{"No companion", "A plain desktop"}}
	rec := install.DefaultVoice(m.opt.RAMGB)
	for _, cm := range install.CompanionModels {
		note := cm.Note
		if cm.RAMGB > 0 {
			note = fmt.Sprintf("%s · %d GB", cm.Note, cm.RAMGB)
		}
		if cm.ID != "" && cm.ID == rec {
			note += " · recommended"
		}
		if cm.ID != "" && !m.opt.DryRun {
			if install.OnStick(cm.ID) {
				note += " · on the stick"
			} else {
				note += " · downloads"
			}
		}
		opts = append(opts, struct{ label, note string }{"Companion · " + cm.Label, note})
	}
	for i, o := range opts {
		row := fmt.Sprintf(" %-2s %-30s %s", " ", o.label, o.note)
		if i == m.compIdx {
			row = fmt.Sprintf(" %-2s %-30s %s", "›", o.label, o.note)
			lines = append(lines, sSelected.Width(w).Render(row))
		} else {
			lines = append(lines, sText.Render(row))
		}
	}
	if m.opt.RAMGB > 0 {
		lines = append(lines, "", sMuted.Render(fmt.Sprintf("This computer has %d GB of RAM. The GB figure is what a voice uses while you talk; it unloads afterwards.", m.opt.RAMGB)))
	}
	return strings.Join(lines, "\n")
}

func (m Model) viewSummary(w int) string {
	c := m.c
	enc := "No"
	if c.Encrypt {
		enc = "Yes, with your passphrase"
	}
	comp := "None"
	if c.Companion {
		comp = "Yes, no voice"
		for _, cm := range install.CompanionModels {
			if cm.ID != "" && cm.ID == c.CompanionModel {
				comp = "Yes · " + cm.Label
			}
		}
		for _, cm := range install.CompanionModels {
			if cm.ID != "" && cm.ID == c.CompanionLater {
				comp += " for now; " + cm.Label + " once online"
			}
		}
	}
	name := c.FullName
	if name == "" {
		name = c.Username
	} else {
		name += " (" + c.Username + ")"
	}
	disk := fmt.Sprintf("%s · %s · %s · will be erased", strings.TrimPrefix(c.Disk.Path, "/dev/"), c.Disk.Model, c.Disk.SizeText())
	if c.Alongside {
		disk = fmt.Sprintf("%s · %s · %s free used, the rest kept", strings.TrimPrefix(c.Disk.Path, "/dev/"), c.Disk.Model, install.HumanSize(c.Disk.FreeBytes))
	}
	if p := c.Picked; p != nil {
		boot := short(p.Boot.Path) + " erased for boot"
		if p.SharedBoot() {
			boot = "starts from " + short(p.Boot.Path) + ", shared"
		}
		disk = fmt.Sprintf("%s erased for Escapement · %s · the rest kept", short(p.Pool.Path), boot)
	}
	swap := fmt.Sprintf("%d GB, enough to hibernate", c.SwapGB)
	if c.SwapGB < install.SwapForHibernation(m.opt.RAMGB) {
		swap = fmt.Sprintf("%d GB, no hibernation", c.SwapGB)
	}
	if !c.HasSwap() {
		swap = "none, so no hibernation"
	} else if p := c.Picked; p != nil {
		swap = short(p.Swap.Path) + " · " + swap
		if p.Swap.FSType == "swap" && c.Encrypt {
			swap += " · encrypted, so other systems can't use it"
		}
	}
	network := "none; everything comes from the stick"
	if m.netVia != "" {
		network = m.netVia
		if c.Wifi != nil {
			network += ", remembered"
		}
	}
	machine := c.Hardware.Machine
	if machine == "" {
		machine = "this computer"
	}
	if len(c.Hardware.Parts) > 0 {
		machine += " · " + strings.Join(c.Hardware.Parts, " · ")
	}
	var extra, later []string
	for _, p := range c.Hardware.Packages {
		if p.Later {
			later = append(later, p.Name)
		} else {
			extra = append(extra, p.Name)
		}
	}
	rows := [][2]string{
		{"Disk", disk},
		{"Encryption", enc},
		{"You", name},
		{"Computer", c.Hostname},
		{"Language", m.region[0].label()},
		{"Time and keys", c.Timezone + " · " + m.region[2].label()},
		{"Network", network},
		{"Hardware", machine},
		{"Companion", comp},
		{"Swap", swap},
		{"config.star", m.configRow()},
	}
	if len(extra) > 0 {
		rows = append(rows, [2]string{"For it", strings.Join(extra, ", ")})
	}
	if len(later) > 0 {
		rows = append(rows, [2]string{"Once online", strings.Join(later, ", ") + " (not on this stick; ready to add in config.star)"})
	}
	lines := []string{sHeading.Render("Ready when you are"), ""}
	for _, r := range rows {
		// A long value (a machine's full name, say) wraps inside its own
		// column, so it never runs back under the labels.
		value := sText.Width(max(10, w-16)).Render(r[1])
		lines = append(lines, lipgloss.JoinHorizontal(lipgloss.Top, sMuted.Width(16).Render(r[0]), value))
	}
	if m.configBad != "" {
		lines = append(lines, "", sErr.Render(trunc("config.star: "+m.configBad, w)))
	}
	q := "Install Escapement now?"
	keys := sKey.Render("y") + " yes   " + sKey.Render("n") + " go back"
	gap := max(2, w-6-lipgloss.Width(q)-lipgloss.Width(keys))
	lines = append(lines, "", sWarnBox.Width(w-2).Render(sHeading.Render(q)+strings.Repeat(" ", gap)+keys))
	return strings.Join(lines, "\n")
}

// viewInstalling draws the progress page, and also the finished and failed
// pages, which are the same list with a different heading. It shows a
// progress bar and a window of about nine steps around the current one.
func (m Model) viewInstalling(w int) string {
	// fit gives a log view as many lines as the window has left once the
	// rest of the page (drawn by page with the log left out) is in place:
	// between 3 and most, so the header never scrolls off the top.
	fit := func(most int, page func(logLines int) string) string {
		n := most
		if room := m.bodyHeight(); room > 0 {
			n = max(3, min(most, room-lipgloss.Height(page(0))))
		}
		return page(n)
	}

	total := len(m.steps)
	done := m.cur
	barW := min(48, w)
	filled := 0
	if total > 0 {
		filled = barW * done / total
	}
	// The bar: ink for what's done, a solid pale track for what isn't (a
	// flat tone, not a dotted shade: no dot motifs).
	bar := lipgloss.NewStyle().Foreground(ink).Render(strings.Repeat("█", filled)) + lipgloss.NewStyle().Foreground(track).Render(strings.Repeat("█", barW-filled))
	progress := bar + sMuted.Render(fmt.Sprintf("  %d of %d", done, total))

	switch {
	case m.screen == scFailed:
		// What failed, in its own words: the step, the error, the log's
		// last lines and what to do. The list of other steps is left out;
		// the log is what's worth the room.
		failed := ""
		if m.cur < total {
			failed = sErr.Render("■ " + m.steps[m.cur].Title)
		}
		return fit(10, func(n int) string {
			lines := []string{
				sErr.Render("That step didn't work."), "",
				failed, para(w, m.err), "",
				sMuted.Render("The log's last lines (" + logPath + "):"),
			}
			if n > 0 {
				lines = append(lines, sText.Render(m.logTail(n, w)))
			}
			return strings.Join(append(lines, "",
				para(w, "Nothing has been half-installed that can't be redone: r tries that step again, after you've fixed what it says (a cable, say). q leaves."),
				"", progress), "\n")
		})
	case m.showLog && m.screen == scInstalling:
		return fit(14, func(n int) string {
			lines := []string{sHeading.Render("Installing"), "", progress, "", sMuted.Render("The log, as it's written (" + logPath + "):")}
			if n > 0 {
				lines = append(lines, sText.Render(m.logTail(n, w)))
			}
			return strings.Join(lines, "\n")
		})
	}

	var head string
	if m.screen == scDone {
		if m.opt.DryRun {
			head = sHeading.Render("Dry run finished. Nothing was changed.")
		} else {
			head = sHeading.Render("Escapement is installed. Well done.") + "\n\n" + para(w, "Take out the USB stick, then restart. Generation 1 is waiting in the boot menu, and your companion's egg will hatch when you log in. If you're ever unsure, type manual in Crystal: the manuals are on the system, no internet needed.")
		}
	} else {
		head = sHeading.Render("Installing")
	}
	lines := []string{head, "", progress, ""}

	// A window of steps around the current one.
	start := max(0, m.cur-4)
	end := min(total, start+9)
	for i := start; i < end; i++ {
		t := m.steps[i].Title
		switch {
		case i < m.cur:
			lines = append(lines, sRule.Render("■ ")+sMuted.Render(t))
		case i == m.cur && m.screen == scInstalling:
			lines = append(lines, m.spin.View()+" "+sHeading.Render(t))
		default:
			lines = append(lines, sText.Render("  "+t))
		}
	}
	if m.lastOut != "" && m.screen == scInstalling {
		lines = append(lines, "", sMuted.Render(trunc(m.lastOut, w)))
	}
	return strings.Join(lines, "\n")
}

// logTail returns the install log's last n lines, each cut to w columns.
// It's read when the screen is drawn, which is when the spinner ticks (four
// times a second) and when each step ends.
func (m Model) logTail(n, w int) string {
	path := m.opt.LogFile
	if path == "" {
		path = logPath
	}
	b, err := os.ReadFile(path)
	if err != nil {
		return "(no log yet)"
	}
	all := strings.Split(strings.TrimRight(string(b), "\n"), "\n")
	all = all[max(0, len(all)-n):]
	for i := range all {
		all[i] = trunc(all[i], w)
	}
	return strings.Join(all, "\n")
}

// trunc shortens s to n characters (not bytes), ending with "…" if cut.
func trunc(s string, n int) string {
	r := []rune(s)
	if len(r) <= n {
		return s
	}
	if n <= 1 {
		return string(r[:n])
	}
	return string(r[:n-1]) + "…"
}

// logPath is where the installer writes everything it ran.
const logPath = "/tmp/escapement-install.log"

// LogPath is exported for the command.
func LogPath() string { return logPath }
