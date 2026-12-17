package main

import (
	"encoding/json"
	"errors"
	"fmt"
	"os"
	"path/filepath"

	"github.com/factionparadox/EscapementLinux/internal/generation"
	"github.com/factionparadox/EscapementLinux/internal/store"
)

// wind current [generation|packages]: what the running system is, quickly.
//
// With no argument it prints a line for people:
//
//	generation 44, 412 packages
//
// With one, it prints just that number, for other programs: fastfetch's
// "Gen" and "Pkgs" lines run `wind current generation` and `wind current
// packages`. Neither touches ZFS, the recipes or the network, so it is
// fast enough to run every time a terminal opens.
//
// The generation number comes from the running generation's manifest
// (/etc/escapement/generation.json). The package count comes from the
// profile /usr belongs to: each profile's info file lists every store
// entry in it, which is every package installed, not only the ones
// config.star names.
func cmdCurrent(args []string) error {
	if len(args) > 1 {
		return errors.New("usage: wind current [generation|packages]")
	}

	gen := 0
	if _, m, err := generation.Read("/"); err == nil {
		gen = m.Generation
	}
	pkgs, pkgErr := profilePackages("/usr")

	what := ""
	if len(args) == 1 {
		what = args[0]
	}
	switch what {
	case "":
		if pkgErr != nil {
			fmt.Printf("generation %d\n", gen)
			return nil
		}
		fmt.Printf("generation %d, %d packages\n", gen, pkgs)
	case "generation":
		fmt.Println(gen)
	case "packages":
		if pkgErr != nil {
			return pkgErr
		}
		fmt.Println(pkgs)
	default:
		return fmt.Errorf("wind current: %q is neither generation nor packages", what)
	}
	return nil
}

// profilePackages counts the packages in the profile that usr (normally
// /usr, a link to <profile>/usr in the store) belongs to.
func profilePackages(usr string) (int, error) {
	real, err := filepath.EvalSymlinks(usr)
	if err != nil {
		return 0, err
	}
	data, err := os.ReadFile(filepath.Join(filepath.Dir(real), store.InfoFile))
	if err != nil {
		return 0, fmt.Errorf("%s isn't part of a profile: %w", usr, err)
	}
	var info store.Info
	if err := json.Unmarshal(data, &info); err != nil {
		return 0, err
	}
	if info.Kind != "profile" {
		return 0, fmt.Errorf("%s isn't part of a profile", usr)
	}
	return len(info.Deps), nil
}
