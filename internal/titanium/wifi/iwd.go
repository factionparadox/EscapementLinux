package wifi

import (
	"errors"
	"sync"

	"github.com/godbus/dbus/v5"
)

// iwd's names on the bus.
const (
	iwdService      = "net.connman.iwd"
	iwdDevice       = iwdService + ".Device"
	iwdStation      = iwdService + ".Station"
	iwdNetwork      = iwdService + ".Network"
	iwdAgentManager = iwdService + ".AgentManager"
	iwdAgentIface   = iwdService + ".Agent"
	iwdAgentPath    = dbus.ObjectPath("/escapement/titanium/wifi")
)

type objects = map[dbus.ObjectPath]map[string]map[string]dbus.Variant

func (c *Client) iwdObjects() (objects, error) {
	var objs objects
	err := c.conn.Object(iwdService, "/").Call("org.freedesktop.DBus.ObjectManager.GetManagedObjects", 0).Store(&objs)
	return objs, err
}

// iwdFind is the first object with an interface.
func (c *Client) iwdFind(iface string) (dbus.ObjectPath, map[string]dbus.Variant, error) {
	objs, err := c.iwdObjects()
	if err != nil {
		return "", nil, err
	}
	for p, ifaces := range objs {
		if props, ok := ifaces[iface]; ok {
			return p, props, nil
		}
	}
	return "", nil, ErrNoWifi
}

func (c *Client) iwdEnabled() (bool, error) {
	_, props, err := c.iwdFind(iwdDevice)
	if err != nil {
		return false, err
	}
	on, _ := props["Powered"].Value().(bool)
	return on, nil
}

func (c *Client) iwdSetEnabled(on bool) error {
	dev, _, err := c.iwdFind(iwdDevice)
	if err != nil {
		return err
	}
	return c.conn.Object(iwdService, dev).SetProperty(iwdDevice+".Powered", dbus.MakeVariant(on))
}

func (c *Client) iwdScan() error {
	st, _, err := c.iwdFind(iwdStation)
	if err != nil {
		return err
	}
	// "Busy" when a scan is already going: that one will do.
	_ = c.conn.Object(iwdService, st).Call(iwdStation+".Scan", 0).Err
	return nil
}

func (c *Client) iwdNetworks() ([]Network, error) {
	objs, err := c.iwdObjects()
	if err != nil {
		return nil, err
	}
	var st dbus.ObjectPath
	for p, ifaces := range objs {
		if _, ok := ifaces[iwdStation]; ok {
			st = p
			break
		}
	}
	if st == "" {
		return nil, ErrNoWifi
	}
	// Each network and its signal, in iwd's order (strongest first).
	var ordered []struct {
		Path   dbus.ObjectPath
		Signal int16 // dBm × 100
	}
	if err := c.conn.Object(iwdService, st).Call(iwdStation+".GetOrderedNetworks", 0).Store(&ordered); err != nil {
		return nil, err
	}
	var ns []Network
	for _, o := range ordered {
		props := objs[o.Path][iwdNetwork]
		name, _ := props["Name"].Value().(string)
		kind, _ := props["Type"].Value().(string)
		connected, _ := props["Connected"].Value().(bool)
		_, known := props["KnownNetwork"]
		ns = append(ns, Network{
			Name:      name,
			Strength:  strength(o.Signal),
			Secured:   kind != "open",
			Known:     known,
			Connected: connected,
			path:      o.Path,
		})
	}
	return ns, nil
}

// strength turns iwd's signal (hundredths of a dBm) into 0 to 100: -100
// dBm and below is nothing, -50 and above is full.
func strength(signal int16) int {
	dbm := int(signal) / 100
	return min(100, max(0, 2*(dbm+100)))
}

// agent answers iwd's request for the passphrase of the network being
// joined. iwd asks a registered agent rather than taking a passphrase with
// Connect, so one is registered for the length of each join.
type agent struct {
	mu         sync.Mutex
	passphrase string
}

func (a *agent) RequestPassphrase(network dbus.ObjectPath) (string, *dbus.Error) {
	a.mu.Lock()
	defer a.mu.Unlock()
	if a.passphrase == "" {
		return "", dbus.NewError(iwdAgentIface+".Error.Canceled", nil)
	}
	p := a.passphrase
	a.passphrase = "" // once: a wrong one isn't offered again
	return p, nil
}

func (a *agent) Release() *dbus.Error      { return nil }
func (a *agent) Cancel(string) *dbus.Error { return nil }

// The enterprise requests aren't answered: those networks need more than a
// passphrase, and are set up with iwctl or NetworkManager's tools.
func (a *agent) RequestPrivateKeyPassphrase(dbus.ObjectPath) (string, *dbus.Error) {
	return "", dbus.NewError(iwdAgentIface+".Error.Canceled", nil)
}
func (a *agent) RequestUserNameAndPassword(dbus.ObjectPath) (string, string, *dbus.Error) {
	return "", "", dbus.NewError(iwdAgentIface+".Error.Canceled", nil)
}
func (a *agent) RequestUserPassword(dbus.ObjectPath, string) (string, *dbus.Error) {
	return "", dbus.NewError(iwdAgentIface+".Error.Canceled", nil)
}

func (c *Client) iwdConnect(n Network, passphrase string) error {
	if n.Secured && !n.Known && passphrase == "" {
		return errors.New("this network needs its passphrase")
	}
	a := &agent{passphrase: passphrase}
	if err := c.conn.Export(a, iwdAgentPath, iwdAgentIface); err != nil {
		return err
	}
	defer c.conn.Export(nil, iwdAgentPath, iwdAgentIface)
	mgr := c.conn.Object(iwdService, "/net/connman/iwd")
	if err := mgr.Call(iwdAgentManager+".RegisterAgent", 0, iwdAgentPath).Err; err != nil {
		return err
	}
	defer mgr.Call(iwdAgentManager+".UnregisterAgent", 0, iwdAgentPath)
	err := c.conn.Object(iwdService, n.path).Call(iwdNetwork+".Connect", 0).Err
	var de dbus.Error
	if errors.As(err, &de) && de.Name == iwdService+".Failed" && n.Secured && !n.Known {
		return errors.New("couldn't join: is the passphrase right?")
	}
	return err
}

func (c *Client) iwdDisconnect() error {
	st, _, err := c.iwdFind(iwdStation)
	if err != nil {
		return err
	}
	return c.conn.Object(iwdService, st).Call(iwdStation+".Disconnect", 0).Err
}
