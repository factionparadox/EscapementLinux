package main

import "testing"

// Plain swap is resumed from by its label, encrypted swap after the boot
// image unlocks it, and anything else not at all.
func TestResumeFor(t *testing.T) {
	cases := map[string]string{
		"DEVNAME=/dev/nvme0n1p2\nUUID=1111\nTYPE=swap\nPARTLABEL=escapement-swap\n": " resume=PARTLABEL=escapement-swap",
		"DEVNAME=/dev/nvme0n1p2\nUUID=2222\nTYPE=crypto_LUKS\n":                     " rd.luks.uuid=2222 resume=/dev/mapper/luks-2222",
		"DEVNAME=/dev/nvme0n1p2\nTYPE=ext4\n":                                       "",
		"":                                                                          "",
	}
	for in, want := range cases {
		if got := resumeFor(in); got != want {
			t.Errorf("resumeFor(%q) = %q, want %q", in, got, want)
		}
	}
}
