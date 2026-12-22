package main

import (
	"flag"
	"fmt"
	"strings"

	"github.com/factionparadox/EscapementLinux/internal/store"
)

// wind verify: check that the store is whole, every link into it leading
// to something. The installer runs it on the live image's store before it
// changes anything on the disk, since everything it installs comes from
// there.
func cmdVerify(args []string) error {
	fs := flag.NewFlagSet("verify", flag.ExitOnError)
	root := fs.String("store", "/store", "where the package store is")
	fs.Parse(args)
	if err := checkStore(*root, "/store"); err != nil {
		return err
	}
	fmt.Println("Nothing is missing.")
	return nil
}

// checkStore is an error naming the first few links in a store that lead
// nowhere, or nil if there are none.
func checkStore(root, logical string) error {
	broken, err := store.BrokenLinks(root, logical)
	if err != nil || len(broken) == 0 {
		return err
	}
	show := broken
	if len(show) > 5 {
		show = show[:5]
	}
	return fmt.Errorf("%d files are missing from %s:\n  %s", len(broken), root, strings.Join(show, "\n  "))
}
