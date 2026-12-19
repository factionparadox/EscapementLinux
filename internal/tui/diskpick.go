package tui

// diskpick.go is the disk page's "choose partitions" path: installing onto
// partitions the person picks one by one, keeping everything else on the
// disk exactly as it is. It asks three things in turn, each a list:
//
//	which partition Escapement goes on (erased),
//	which partition it starts from (an EFI partition is shared, not erased),
//	which partition is swap, or none,
//
// and then shows what will happen to every partition on the disk before
// anything is done, with y/n to agree.

import (
	"fmt"
	"strings"

	tea "github.com/charmbracelet/bubbletea"
	"github.com/charmbracelet/lipgloss"

	"github.com/factionparadox/EscapementLinux/internal/install"
)

// pickStage is where the person is in choosing partitions.
type pickStage int

const (
	pickNone    pickStage = iota // not choosing partitions
	pickPool                     // which partition Escapement goes on
	pickBoot                     // which it starts from
	pickSwap                     // which is swap, or none
	pickConfirm                  // the y/n over what will happen
)

// canPick reports whether partitions can be chosen on a disk: it needs a
// GPT table (sgdisk would otherwise convert it) and something on it.
func canPick(d install.Disk) bool { return d.Table == "gpt" && len(d.Parts) > 0 }

// pickRows are the choices in the current list. In the swap list the
// first row is "no swap", shown as a Part with no path.
func (m Model) pickRows() []install.Part {
	d := m.opt.Disks[m.diskIdx]
	var rows []install.Part
	if m.pickStage == pickSwap {
		rows = append(rows, install.Part{})
	}
	for _, p := range d.Parts {
		switch {
		case m.pickStage >= pickBoot && p.Path == m.pick.Pool.Path:
		case m.pickStage >= pickSwap && p.Path == m.pick.Boot.Path:
		default:
			rows = append(rows, p)
		}
	}
	return rows
}

// startPick opens the first list, on the disk's first partition: nothing
// is suggested for erasing.
func (m *Model) startPick() {
	m.pick = install.Picked{}
	m.pickStage, m.pickIdx = pickPool, 0
}

// enterStage moves to a list, starting on the likeliest row: the disk's
// EFI partition to start from, its existing swap for swap.
func (m *Model) enterStage(st pickStage) {
	m.pickStage, m.pickIdx = st, 0
	for i, p := range m.pickRows() {
		if (st == pickBoot && p.ESP) || (st == pickSwap && p.FSType == "swap") {
			m.pickIdx = i
			break
		}
	}
}

// pickKey handles keys while partitions are being chosen.
func (m Model) pickKey(key string) (tea.Model, tea.Cmd) {
	d := m.opt.Disks[m.diskIdx]
	if m.pickStage == pickConfirm {
		switch key {
		case "y", "Y":
			p := m.pick
			m.c.Disk, m.c.Picked, m.c.Alongside = d, &p, false
			// Swap is as big as the partition chosen, in whole GiB so the
			// hibernation check never overstates it.
			m.c.SwapGB = int(p.Swap.Size >> 30)
			m.pickStage = pickNone
			m.screen = scEncryption
		case "n", "N":
			m.enterStage(pickSwap)
		}
		return m, nil
	}
	rows := m.pickRows()
	switch key {
	case "up", "k":
		if m.pickIdx > 0 {
			m.pickIdx--
		}
	case "down", "j":
		if m.pickIdx < len(rows)-1 {
			m.pickIdx++
		}
	case "enter":
		if m.pickIdx >= len(rows) {
			return m, nil
		}
		row := rows[m.pickIdx]
		switch m.pickStage {
		case pickPool:
			if row.Size < install.MinPoolBytes {
				m.err = fmt.Sprintf("%s is too small for Escapement: it needs at least %s.", short(row.Path), install.HumanSize(install.MinPoolBytes))
				return m, nil
			}
			m.pick.Pool = row
			m.enterStage(pickBoot)
		case pickBoot:
			if row.Size < install.MinBootBytes {
				m.err = fmt.Sprintf("%s is too small to start from: it needs at least %s.", short(row.Path), install.HumanSize(install.MinBootBytes))
				return m, nil
			}
			m.pick.Boot = row
			m.enterStage(pickSwap)
		case pickSwap:
			m.pick.Swap = row
			if err := d.CheckPick(m.pick); err != nil {
				m.err = err.Error()
				return m, nil
			}
			m.pickStage = pickConfirm
		}
	}
	return m, nil
}

// pickBack is esc while choosing: one list back, or out of choosing.
func (m *Model) pickBack() {
	switch m.pickStage {
	case pickPool:
		m.pickStage = pickNone
	case pickBoot:
		m.enterStage(pickPool)
	case pickSwap:
		m.enterStage(pickBoot)
	case pickConfirm:
		m.enterStage(pickSwap)
	}
}

// short is a device path without /dev/.
func short(path string) string { return strings.TrimPrefix(path, "/dev/") }

// partRow lays out one partition the way every list on the disk page does.
func partRow(p install.Part, w int) string {
	return fmt.Sprintf("%-14s %-9s %s", short(p.Path), install.HumanSize(p.Size), trunc(p.What(), max(10, w-28)))
}

// bootNote says, in a few words, what will happen to a partition chosen
// to start from.
func bootNote(p install.Part) string {
	if (install.Picked{Boot: p}).SharedBoot() {
		return "shared, nothing removed"
	}
	return "erased, made boot"
}

// swapNote says, in a few words, what will happen to a partition chosen
// as swap.
func swapNote(p install.Part) string {
	if p.FSType == "swap" {
		return "reused as swap"
	}
	return "erased, made swap"
}

// noteRow lays out a partition with a note in a column of its own, the
// description cut short to make room for it.
func noteRow(p install.Part, note string, w int) string {
	what := max(10, w-28-26)
	return fmt.Sprintf("%-14s %-9s %-*s  %s", short(p.Path), install.HumanSize(p.Size), what, trunc(p.What(), what), note)
}

// viewPick draws the current list, or the summary of what will happen.
func (m Model) viewPick(w int) []string {
	d := m.opt.Disks[m.diskIdx]
	if m.pickStage == pickConfirm {
		return m.viewPickConfirm(w)
	}
	var lines []string
	switch m.pickStage {
	case pickPool:
		lines = append(lines, sHeading.Render("Which partition should Escapement go on?"),
			sMuted.Render("Everything on it will be erased. Nothing else on "+short(d.Path)+" is touched."))
	case pickBoot:
		lines = append(lines, sHeading.Render("Which partition should it start from?"),
			sMuted.Render("Your EFI partition can be shared: the boot menu goes in beside the others."))
	case pickSwap:
		lines = append(lines, sHeading.Render("Which partition should be swap?"),
			sMuted.Render("Swap as big as your memory lets it hibernate. A shared one keeps working for other systems unless you encrypt."))
	}
	lines = append(lines, "")
	for i, p := range m.pickRows() {
		row := partRow(p, w)
		switch {
		case m.pickStage == pickSwap && p.Path == "":
			row = "No swap"
		case m.pickStage == pickBoot:
			row = noteRow(p, bootNote(p), w)
		case m.pickStage == pickSwap:
			row = noteRow(p, swapNote(p), w)
		}
		row = " " + trunc(row, w-2)
		if i == m.pickIdx {
			lines = append(lines, sSelected.Width(w).Render(row))
		} else {
			lines = append(lines, sText.Render(row))
		}
	}
	// What's been chosen so far, under the list.
	if m.pickStage > pickPool {
		lines = append(lines, "", sMuted.Render("Escapement: "+short(m.pick.Pool.Path)))
	}
	if m.pickStage > pickBoot {
		lines = append(lines, sMuted.Render("Starts from: "+short(m.pick.Boot.Path)))
	}
	return lines
}

// viewPickConfirm shows what will happen to every partition on the disk,
// erased or kept, before y.
func (m Model) viewPickConfirm(w int) []string {
	d := m.opt.Disks[m.diskIdx]
	p := m.pick
	var rows []string
	row := func(what, path, note string) {
		rows = append(rows, fmt.Sprintf("%-8s %-14s %s", what, short(path), trunc(note, max(10, w-34))))
	}
	row("ERASE", p.Pool.Path, install.HumanSize(p.Pool.Size)+" · "+p.Pool.What())
	if p.SharedBoot() {
		row("share", p.Boot.Path, "boot menu added beside what's there")
	} else {
		row("ERASE", p.Boot.Path, install.HumanSize(p.Boot.Size)+" · "+p.Boot.What()+" → boot")
	}
	if p.Swap.Path != "" {
		verb := "ERASE"
		if p.Swap.FSType == "swap" {
			verb = "swap"
		}
		row(verb, p.Swap.Path, install.HumanSize(p.Swap.Size)+" · "+swapNote(p.Swap))
	} else {
		row("swap", "", "none, so no hibernation")
	}
	for _, x := range d.Parts {
		if x.Path != p.Pool.Path && x.Path != p.Boot.Path && x.Path != p.Swap.Path {
			row("keep", x.Path, x.What())
		}
	}
	q := sHeading.Render("Erase "+short(p.Pool.Path)+" and install there?") + "\n\n" +
		sText.Render(strings.Join(rows, "\n")) + "\n\n" +
		sMuted.Render("If another system mounts "+short(p.Pool.Path)+" at start-up, take it out of that system's /etc/fstab first.") + "\n\n" +
		sKey.Render("y") + " yes   " + sKey.Render("n") + " go back"
	return []string{sWarnBox.Width(w - 2).Render(lipgloss.NewStyle().Width(w - 8).Render(q))}
}
