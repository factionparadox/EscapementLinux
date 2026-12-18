package install

import (
	"strings"
	"testing"
)


// The installed system's NetworkManager gets the network the installer
// joined, its odd characters kept as NetworkManager reads them back.
func TestNetworkManagerFile(t *testing.T) {
	name, f := NetworkManagerFile(Network{SSID: "Home", Security: "psk"}, `pa\ss `)
	if name != "Home.nmconnection" || !strings.Contains(f, "ssid=Home\n") ||
		!strings.Contains(f, "key-mgmt=wpa-psk\npsk=pa\\\\ss\\s\n") {
		t.Errorf("%s:\n%s", name, f)
	}
	name, f = NetworkManagerFile(Network{SSID: "Café", Security: "open"}, "")
	if name != "wifi-436166c3a9.nmconnection" || !strings.Contains(f, "ssid=67;97;102;195;169;\n") || strings.Contains(f, "wifi-security") {
		t.Errorf("%s:\n%s", name, f)
	}
}
