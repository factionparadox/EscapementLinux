package main

import (
	"errors"
	"flag"
	"fmt"
	"strings"

	"github.com/factionparadox/EscapementLinux/internal/config"
	"github.com/factionparadox/EscapementLinux/internal/recipe"
	"github.com/factionparadox/EscapementLinux/internal/store"
)

// wind prepare: get packages into the store, downloaded or built, without
// making a generation. For trying a recipe you've written (manual 9), or
// readying something big before switching to it:
//
//	doas wind prepare llama-server
//
// Exactly the packages named and what they need are prepared, not the
// essentials of a whole system. Each one's store folder is printed.
func cmdPrepare(args []string) error {
	fs := flag.NewFlagSet("prepare", flag.ExitOnError)
	sf := addStoreFlags(fs)
	fs.Parse(args)
	if fs.NArg() == 0 {
		return errors.New("prepare what? e.g. doas wind prepare llama-server")
	}
	if !store.CanJail() {
		return errors.New("preparing packages needs root (builds run in a sealed room): run it with doas")
	}
	set, err := recipe.LoadDirs(strings.Split(*sf.recipes, ":")...)
	if err != nil {
		return err
	}
	order, err := set.ResolveExact(fs.Args())
	if err != nil {
		return err
	}
	s, err := openStore(*sf.store, *sf.store, &config.Config{}, sf.seeds(*sf.store))
	if err != nil {
		return err
	}
	entries, err := s.Realise(order)
	if err != nil {
		return err
	}
	for _, n := range fs.Args() {
		fmt.Printf("%s: %s\n", n, s.Path(entries[n]))
	}
	return nil
}
