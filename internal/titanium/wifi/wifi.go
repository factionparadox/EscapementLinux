// Package wifi lists, joins and switches Wi-Fi networks for Titanium's
// Controls, over the system bus. An installed Escapement runs
// NetworkManager (with iwd underneath driving the card), and the live
// image runs iwd alone, so there are two ways of asking, behind one Client:
// NetworkManager's when it's there, iwd's otherwise.
//
// NetworkManager lets the person's own programs change the network because
// Escapement writes auth-polkit=false into its configuration (there is no
// polkit); iwd lets the wheel group in by its own D-Bus policy.
package wifi

import (
	"errors"
	"sort"

	"github.com/godbus/dbus/v5"
)

// Network is one Wi-Fi network in range.
type Network struct {
	Name      string
	Strength  int  // 0 to 100
	Secured   bool // needs a passphrase (WPA or WEP)
	Known     bool // joined before, so its passphrase is kept
	Connected bool

	path dbus.ObjectPath // iwd's network, or NetworkManager's access point
}

// Bars is how many of four bars the strength lights.
func (n Network) Bars() int {
	switch {
	case n.Strength >= 75:
		return 4
	case n.Strength >= 50:
		return 3
	case n.Strength >= 25:
		return 2
	}
	return 1
}

// ErrNoWifi is when the machine has no Wi-Fi card, or nothing running it.
var ErrNoWifi = errors.New("no Wi-Fi here")

// Client is a connection to whichever of NetworkManager or iwd runs Wi-Fi.
type Client struct {
	conn *dbus.Conn
	nm   bool // NetworkManager; otherwise iwd
}

// Open connects to the system bus and finds which is running Wi-Fi.
func Open() (*Client, error) {
	conn, err := dbus.SystemBus()
	if err != nil {
		return nil, err
	}
	c := &Client{conn: conn}
	if _, err := conn.Object(nmService, nmPath).GetProperty(nmService + ".WirelessEnabled"); err == nil {
		c.nm = true
		return c, nil
	}
	if _, err := c.iwdObjects(); err == nil {
		return c, nil
	}
	return nil, ErrNoWifi
}

// Manager says which is running Wi-Fi, for messages.
func (c *Client) Manager() string {
	if c.nm {
		return "NetworkManager"
	}
	return "iwd"
}

// Enabled reports whether Wi-Fi is switched on.
func (c *Client) Enabled() (bool, error) {
	if c.nm {
		return c.nmEnabled()
	}
	return c.iwdEnabled()
}

// SetEnabled switches Wi-Fi on or off.
func (c *Client) SetEnabled(on bool) error {
	if c.nm {
		return c.conn.Object(nmService, nmPath).SetProperty(nmService+".WirelessEnabled", dbus.MakeVariant(on))
	}
	return c.iwdSetEnabled(on)
}

// Scan asks the card to look for networks. It returns at once; Networks
// has the results a few seconds later.
func (c *Client) Scan() error {
	if c.nm {
		return c.nmScan()
	}
	return c.iwdScan()
}

// Networks lists the networks in range: the connected one first, then the
// strongest. A name broadcast by several access points is listed once.
func (c *Client) Networks() ([]Network, error) {
	var ns []Network
	var err error
	if c.nm {
		ns, err = c.nmNetworks()
	} else {
		ns, err = c.iwdNetworks()
	}
	return tidy(ns), err
}

// Connect joins a network. passphrase is used only for a secured network
// not joined before; it's kept by NetworkManager or iwd for next time. It
// blocks until the network is joined or it fails, which can take a while.
func (c *Client) Connect(n Network, passphrase string) error {
	if c.nm {
		return c.nmConnect(n, passphrase)
	}
	return c.iwdConnect(n, passphrase)
}

// Disconnect leaves the network joined now.
func (c *Client) Disconnect() error {
	if c.nm {
		return c.nmDisconnect()
	}
	return c.iwdDisconnect()
}

// tidy keeps the strongest of each name (hidden networks, which have
// none, are left out) and sorts: connected, then strength, then name.
func tidy(ns []Network) []Network {
	best := map[string]int{}
	var out []Network
	for _, n := range ns {
		if n.Name == "" {
			continue
		}
		if i, ok := best[n.Name]; ok {
			if n.Connected || (!out[i].Connected && n.Strength > out[i].Strength) {
				n.Known = n.Known || out[i].Known
				out[i] = n
			}
			continue
		}
		best[n.Name] = len(out)
		out = append(out, n)
	}
	sort.SliceStable(out, func(i, j int) bool {
		a, b := out[i], out[j]
		if a.Connected != b.Connected {
			return a.Connected
		}
		if a.Strength != b.Strength {
			return a.Strength > b.Strength
		}
		return a.Name < b.Name
	})
	return out
}
