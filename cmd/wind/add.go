package main

import (
	"errors"
	"flag"
	"fmt"
	"os"
	"strings"

	"github.com/factionparadox/EscapementLinux/internal/config"
)

// wind add and wind remove: installing and uninstalling in one command.
//
//	doas wind add vlc gimp
//	doas wind remove gimp
//
// Each changes packages(…) in config.star (see config.AddPackages: names
// added go in a group of their own, which can be moved anywhere), then
// makes a generation as wind switch does: the changes are shown, and y
// makes it. n puts config.star back exactly as it was, so nothing has
// changed at all. Either way the system you're running isn't touched;
// the new generation starts at the next boot.

func cmdAdd(args []string) error {
	return changePackages("add", args)
}

func cmdRemove(args []string) error {
	return changePackages("remove", args)
}

func changePackages(verb string, args []string) error {
	fs := flag.NewFlagSet(verb, flag.ExitOnError)
	path := fs.String("config", DefaultConfig, "config file")
	yes := fs.Bool("y", false, "make the generation without asking")
	sf := addStoreFlags(fs)
	fs.Parse(args)
	names := fs.Args()
	if len(names) == 0 {
		return fmt.Errorf("%s what? e.g. doas wind %s vlc", verb, verb)
	}
	if os.Geteuid() != 0 {
		return fmt.Errorf("wind %s changes config.star: run it with doas", verb)
	}
	cfg, err := config.Load(*path)
	if err != nil {
		cfg = nil // config.star is wrong: wind switch will say so; every recipe counts
	}
	set, why, err := loadRecipes(*sf.recipes, cfg)
	if err != nil {
		return err
	}
	orig, err := os.ReadFile(*path)
	if err != nil {
		return err
	}

	var out []byte
	switch verb {
	case "add":
		// Every name must be a package, or nothing is added.
		var unknown []string
		for _, n := range names {
			if chain, out := why[n]; out {
				return fmt.Errorf("%v, so nothing was added", systemdLeftOut(n, chain))
			}
			if _, ok := set[n]; !ok {
				unknown = append(unknown, n)
			}
		}
		if len(unknown) > 0 {
			return fmt.Errorf("there's no package called %s, so nothing was added.\n"+
				"  wind search %s finds the right name; if it's on the AUR, doas aur2star %s first (manual 5)",
				strings.Join(unknown, " or "), unknown[0], unknown[0])
		}
		var added []string
		if out, added, err = config.AddPackages(*path, orig, names); err != nil {
			return err
		}
		if len(added) == 0 {
			fmt.Println("config.star already has them; nothing to do.")
			return nil
		}
		fmt.Printf("Adding %s to config.star.\n\n", strings.Join(added, ", "))
	case "remove":
		var removed, missing []string
		if out, removed, missing, err = config.RemovePackages(*path, orig, names); err != nil {
			return err
		}
		for _, n := range missing {
			if r, ok := set[n]; ok && r.Essential {
				fmt.Printf("%s is part of Escapement itself, and stays.\n", n)
			} else {
				fmt.Printf("%s isn't in config.star's packages(…). (If it's installed, something else needs it: wind packages says what.)\n", n)
			}
		}
		if len(removed) == 0 {
			return nil
		}
		fmt.Printf("Taking %s out of config.star.\n\n", strings.Join(removed, ", "))
	}

	if _, err := config.LoadSource(*path, out); err != nil {
		return fmt.Errorf("config.star would be wrong, so it's unchanged: %v", err)
	}
	if err := replaceFile(*path, out); err != nil {
		return err
	}
	switchArgs := []string{"--config", *path, "--store", *sf.store, "--recipes", *sf.recipes}
	if *yes {
		switchArgs = append(switchArgs, "-y")
	}
	if err := cmdSwitch(switchArgs); err != nil {
		// Said n, or it failed: config.star as it was, so nothing changed.
		if rerr := replaceFile(*path, orig); rerr != nil {
			return fmt.Errorf("%v; and config.star couldn't be put back: %v", err, rerr)
		}
		if errors.Is(err, errStopped) {
			return errors.New("stopped; config.star is as it was")
		}
		return fmt.Errorf("%v\nconfig.star is as it was", err)
	}
	return nil
}
