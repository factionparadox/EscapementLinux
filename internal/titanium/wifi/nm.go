package wifi

import (
	"errors"

	"github.com/godbus/dbus/v5"
)

// NetworkManager's names on the bus.
const (
	nmService      = "org.freedesktop.NetworkManager"
	nmPath         = "/org/freedesktop/NetworkManager"
	nmSettingsPath = "/org/freedesktop/NetworkManager/Settings"
	nmDevice       = nmService + ".Device"
	nmWireless     = nmService + ".Device.Wireless"
	nmAP           = nmService + ".AccessPoint"
	nmWifiType     = 2 // NM_DEVICE_TYPE_WIFI
)

func (c *Client) nmEnabled() (bool, error) {
	v, err := c.conn.Object(nmService, nmPath).GetProperty(nmService + ".WirelessEnabled")
	if err != nil {
		return false, err
	}
	on, _ := v.Value().(bool)
	return on, nil
}

// nmDevice is the first Wi-Fi card NetworkManager has.
func (c *Client) nmDevice() (dbus.ObjectPath, error) {
	var devs []dbus.ObjectPath
	if err := c.conn.Object(nmService, nmPath).Call(nmService+".GetDevices", 0).Store(&devs); err != nil {
		return "", err
	}
	for _, d := range devs {
		v, err := c.conn.Object(nmService, d).GetProperty(nmDevice + ".DeviceType")
		if err == nil {
			if t, _ := v.Value().(uint32); t == nmWifiType {
				return d, nil
			}
		}
	}
	return "", ErrNoWifi
}

func (c *Client) nmScan() error {
	dev, err := c.nmDevice()
	if err != nil {
		return err
	}
	// NetworkManager refuses a scan asked for too soon after the last; the
	// list it has is recent enough then.
	_ = c.conn.Object(nmService, dev).Call(nmWireless+".RequestScan", 0, map[string]dbus.Variant{}).Err
	return nil
}

func (c *Client) nmNetworks() ([]Network, error) {
	dev, err := c.nmDevice()
	if err != nil {
		return nil, err
	}
	d := c.conn.Object(nmService, dev)
	var aps []dbus.ObjectPath
	if err := d.Call(nmWireless+".GetAllAccessPoints", 0).Store(&aps); err != nil {
		return nil, err
	}
	var active dbus.ObjectPath
	if v, err := d.GetProperty(nmWireless + ".ActiveAccessPoint"); err == nil {
		active, _ = v.Value().(dbus.ObjectPath)
	}
	known := c.nmKnown()
	var ns []Network
	for _, ap := range aps {
		a := c.conn.Object(nmService, ap)
		props := map[string]dbus.Variant{}
		if err := a.Call("org.freedesktop.DBus.Properties.GetAll", 0, nmAP).Store(&props); err != nil {
			continue
		}
		ssid, _ := props["Ssid"].Value().([]byte)
		strength, _ := props["Strength"].Value().(byte)
		flags, _ := props["Flags"].Value().(uint32)
		wpa, _ := props["WpaFlags"].Value().(uint32)
		rsn, _ := props["RsnFlags"].Value().(uint32)
		name := string(ssid)
		ns = append(ns, Network{
			Name:      name,
			Strength:  int(strength),
			Secured:   flags&1 != 0 || wpa != 0 || rsn != 0, // 1: privacy (WEP)
			Known:     known[name] != "",
			Connected: ap == active,
			path:      ap,
		})
	}
	return ns, nil
}

// nmKnown maps the names of Wi-Fi networks NetworkManager has kept to the
// connection kept for each.
func (c *Client) nmKnown() map[string]dbus.ObjectPath {
	known := map[string]dbus.ObjectPath{}
	var conns []dbus.ObjectPath
	if err := c.conn.Object(nmService, nmSettingsPath).Call(nmService+".Settings.ListConnections", 0).Store(&conns); err != nil {
		return known
	}
	for _, p := range conns {
		var s map[string]map[string]dbus.Variant
		if err := c.conn.Object(nmService, p).Call(nmService+".Settings.Connection.GetSettings", 0).Store(&s); err != nil {
			continue
		}
		if w, ok := s["802-11-wireless"]; ok {
			if ssid, ok := w["ssid"].Value().([]byte); ok {
				known[string(ssid)] = p
			}
		}
	}
	return known
}

func (c *Client) nmConnect(n Network, passphrase string) error {
	dev, err := c.nmDevice()
	if err != nil {
		return err
	}
	root := c.conn.Object(nmService, nmPath)
	if conn := c.nmKnown()[n.Name]; conn != "" {
		return root.Call(nmService+".ActivateConnection", 0, conn, dev, n.path).Err
	}
	// A new one: NetworkManager fills in the rest from the access point,
	// given the passphrase for a secured one. The kind of security
	// (WPA2's wpa-psk, WPA3's sae) is left for it to choose from what the
	// access point offers.
	settings := map[string]map[string]dbus.Variant{}
	if n.Secured {
		if passphrase == "" {
			return errors.New("this network needs its passphrase")
		}
		settings["802-11-wireless-security"] = map[string]dbus.Variant{
			"psk": dbus.MakeVariant(passphrase),
		}
	}
	return root.Call(nmService+".AddAndActivateConnection", 0, settings, dev, n.path).Err
}

func (c *Client) nmDisconnect() error {
	dev, err := c.nmDevice()
	if err != nil {
		return err
	}
	return c.conn.Object(nmService, dev).Call(nmDevice+".Disconnect", 0).Err
}
