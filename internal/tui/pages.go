package tui

import (
	"fmt"
	"strings"

	tea "github.com/charmbracelet/bubbletea"
	"github.com/charmbracelet/lipgloss"

	"github.com/factionparadox/EscapementLinux/internal/install"
)

// pages.go holds the language page and the network page.

// ── Language: language, time zone, keyboard ─────────────────────────────

// regionKey handles keys on the language page. Its three lists are open
// one at a time; enter chooses in the open one and opens the next, and
// after the keyboard, moves on. tab and shift+tab move between them
// without choosing. Choosing a keyboard sets it on the live system at
// once, so everything typed from here on uses it.
func (m Model) regionKey(k tea.KeyMsg) (tea.Model, tea.Cmd) {
	switch k.String() {
	case "tab":
		m.region[m.regionIdx].blur()
		m.regionIdx = (m.regionIdx + 1) % len(m.region)
		return m, m.region[m.regionIdx].focus()
	case "shift+tab":
		m.region[m.regionIdx].blur()
		m.regionIdx = (m.regionIdx + len(m.region) - 1) % len(m.region)
		return m, m.region[m.regionIdx].focus()
	}
	p := &m.region[m.regionIdx]
	cmd, done := p.key(k)
	if !done {
		return m, cmd
	}
	if m.regionIdx == 2 && m.opt.ApplyKeyboard != nil && !m.opt.DryRun {
		if err := m.opt.ApplyKeyboard(p.value()); err != nil {
			m.err = "Couldn't switch this keyboard to " + p.label() + " yet; it will be set on the installed system."
		}
	}
	p.blur()
	if m.regionIdx < len(m.region)-1 {
		m.regionIdx++
		return m, m.region[m.regionIdx].focus()
	}
	// All three chosen.
	m.c.Locale = m.region[0].value()
	m.c.Timezone = m.region[1].value()
	m.c.Keyboard = m.region[2].value()
	if m.c.Locale == "" || m.c.Timezone == "" || m.c.Keyboard == "" {
		m.err = "Choose a language, a time zone and a keyboard."
		m.regionIdx = 0
		return m, m.region[0].focus()
	}
	m.screen = scNetwork
	return m, m.startNetwork()
}

func (m Model) viewRegion(w int) string {
	// Draw the page with the open list's rows left out, measure it, and give
	// the list whatever height the window has left (up to 8 rows, never
	// fewer than 3), so a short window never pushes the header off the top.
	draw := func(rows int) string {
		lines := []string{
			sHeading.Render("Language, time and keyboard"),
			"",
			para(w, "The keyboard changes as soon as you choose it, so your passwords are typed the way you'll type them when you log in."),
			"",
		}
		for i, p := range m.region {
			lines = append(lines, p.view(w, rows, i == m.regionIdx), "")
		}
		return strings.Join(lines, "\n")
	}
	rows := 8
	if room := m.bodyHeight(); room > 0 {
		rows = max(3, min(8, room-lipgloss.Height(draw(0))))
	}
	return draw(rows)
}

// ── Network ─────────────────────────────────────────────────────────────

// netState is where the network page is.
type netState int

const (
	netOnline     netState = iota // already online (a cable, or Wi-Fi joined)
	netNone                       // offline, and no Wi-Fi to join
	netScanning                   // looking for Wi-Fi networks
	netList                       // choosing a network
	netPassphrase                 // typing its passphrase
	netJoining                    // joining it
)

// scanMsg and joinMsg report back from scanning and joining, which run in
// the background so the page stays responsive.
type scanMsg struct {
	nets []install.Network
	err  error
}
type joinMsg struct{ err error }

// startNetwork works out where the network page starts: online already,
// no way to get online, or looking for Wi-Fi.
func (m *Model) startNetwork() tea.Cmd {
	switch {
	case m.opt.Online != nil && m.opt.Online():
		m.net = netOnline
		if m.netVia == "" {
			m.netVia = "cable"
		}
		return nil
	case m.opt.WifiDevice == "" || m.opt.Scan == nil:
		m.net = netNone
		return nil
	}
	m.net = netScanning
	return tea.Batch(m.spin.Tick, m.scan())
}

// scan looks for Wi-Fi networks in the background.
func (m Model) scan() tea.Cmd {
	dev, scan := m.opt.WifiDevice, m.opt.Scan
	return func() tea.Msg {
		nets, err := scan(dev)
		return scanMsg{nets, err}
	}
}

// join joins the highlighted network in the background.
func (m Model) join() tea.Cmd {
	dev, connect := m.opt.WifiDevice, m.opt.Connect
	n, pass := m.networks[m.netIdx], m.netPass.Value()
	return func() tea.Msg { return joinMsg{connect(dev, n, pass)} }
}

// afterScan and afterJoin take in the background work's results.
func (m Model) afterScan(msg scanMsg) (tea.Model, tea.Cmd) {
	m.net = netList
	m.networks = nil
	for _, n := range msg.nets {
		// Enterprise (802.1X) networks need more than a passphrase.
		if n.Security != "8021x" {
			m.networks = append(m.networks, n)
		}
	}
	m.netIdx = 0
	if msg.err != nil {
		m.err = msg.err.Error()
	}
	return m, nil
}

func (m Model) afterJoin(msg joinMsg) (tea.Model, tea.Cmd) {
	if msg.err != nil {
		m.err = msg.err.Error()
		m.net = netList
		return m, nil
	}
	n := m.networks[m.netIdx]
	m.c.Wifi = &n
	m.c.WifiPassphrase = m.netPass.Value()
	m.netVia = "Wi-Fi: " + n.SSID
	m.net = netOnline
	return m, nil
}

// networkKey handles keys on the network page.
func (m Model) networkKey(k tea.KeyMsg) (tea.Model, tea.Cmd) {
	key := k.String()
	switch m.net {
	case netOnline, netNone:
		if key == "enter" {
			m.screen = scDisk
		}
	case netList:
		switch key {
		case "up":
			if m.netIdx > 0 {
				m.netIdx--
			}
		case "down":
			if m.netIdx < len(m.networks)-1 {
				m.netIdx++
			}
		case "r":
			m.net = netScanning
			return m, tea.Batch(m.spin.Tick, m.scan())
		case "s":
			// Carry on offline: everything Escapement needs to install is
			// on the stick; only extra packages would need the network.
			m.screen = scDisk
		case "enter":
			if len(m.networks) == 0 {
				return m, nil
			}
			if m.networks[m.netIdx].Secured() {
				m.net = netPassphrase
				m.netPass.SetValue("")
				return m, m.netPass.Focus()
			}
			m.net = netJoining
			return m, tea.Batch(m.spin.Tick, m.join())
		}
	case netPassphrase:
		if key == "enter" {
			if len(m.netPass.Value()) < 8 {
				m.err = "Wi-Fi passphrases are at least 8 characters."
				return m, nil
			}
			m.netPass.Blur()
			m.net = netJoining
			return m, tea.Batch(m.spin.Tick, m.join())
		}
		var cmd tea.Cmd
		m.netPass, cmd = m.netPass.Update(k)
		return m, cmd
	}
	return m, nil
}

func (m Model) viewNetwork(w int) string {
	lines := []string{sHeading.Render("Getting online"), ""}
	switch m.net {
	case netOnline:
		lines = append(lines,
			sText.Render("■ ")+sHeading.Render("Connected")+sMuted.Render("  "+m.netVia),
			"",
			para(w, "Anything not on the stick can be fetched during the install. A Wi-Fi network you join here is remembered, so the new system joins it by itself."))
	case netNone:
		lines = append(lines,
			para(w, "This computer isn't online, and has no Wi-Fi to join. That's fine: everything Escapement needs to install is on the stick. Plug in a cable at any time to get online."))
	case netScanning:
		lines = append(lines, m.spin.View()+" "+sText.Render("Looking for Wi-Fi networks…"))
	case netJoining:
		lines = append(lines, m.spin.View()+" "+sText.Render("Joining "+m.networks[m.netIdx].SSID+"…"))
	case netList, netPassphrase:
		lines = append(lines, para(w, "Join a Wi-Fi network to fetch anything not on the stick. It's optional: s carries on without one."), "")
		if len(m.networks) == 0 {
			lines = append(lines, sMuted.Render("No networks found. r looks again."))
		}
		for i, n := range m.networks {
			bars := strings.Repeat("▮", n.Signal) + strings.Repeat("▯", max(0, 4-n.Signal))
			lock := "open"
			if n.Secured() {
				lock = "passphrase"
			}
			row := fmt.Sprintf(" %-2s %-32s %-12s %s", " ", trunc(n.SSID, 32), lock, bars)
			if i == m.netIdx {
				row = fmt.Sprintf(" %-2s %-32s %-12s %s", "›", trunc(n.SSID, 32), lock, bars)
				lines = append(lines, sSelected.Width(w).Render(row))
			} else {
				lines = append(lines, sText.Render(row))
			}
		}
		if m.net == netPassphrase {
			lines = append(lines, "",
				sHeading.Render("Passphrase for "+m.networks[m.netIdx].SSID),
				m.netPass.View(),
				sRule.Render(strings.Repeat("─", min(44, w))))
		}
	}
	return strings.Join(lines, "\n")
}

// ── Welcome, with the firmware checks ───────────────────────────────────

func (m Model) viewWelcome(w int) string {
	lines := []string{
		sHeading.Render("Welcome to Escapement."),
		"",
		para(w, "Hello. This puts Escapement on this computer. It takes a few minutes, and we'll go through it together, one question at a time."),
		"",
		para(w, "There's no wrong answer here that can't be put right later. Your whole system will be described in one readable file, and every change to it can be undone from the boot menu. Before we finish, you'll see that file and have a go at changing it yourself."),
		"",
	}
	f := m.opt.Firmware
	switch {
	case !f.UEFI && !m.opt.DryRun:
		lines = append(lines, sWarnBox.Width(w-2).Render(
			sErr.Render("This computer was started in legacy (BIOS) mode.")+"\n\n"+
				sText.Render("Escapement starts through UEFI. Open the firmware settings (often F2 or Del at power-on), turn on UEFI boot, and start from the stick again.")))
	case f.SecureBoot:
		lines = append(lines, sWarnBox.Width(w-2).Render(
			sHeading.Render("Secure Boot is on.")+"\n\n"+
				sText.Render("Escapement's boot menu isn't signed with a key your firmware trusts, so it won't start while Secure Boot is on. You can install now; before restarting into Escapement, turn Secure Boot off in the firmware settings.")))
	default:
		lines = append(lines, sMuted.Render("Nothing on this computer changes until you say yes on the last page."))
	}
	return strings.Join(lines, "\n")
}
