package main

import (
	"bytes"
	"errors"
	"flag"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"strings"

	"golang.org/x/term"

	"github.com/factionparadox/EscapementLinux/internal/config"
	"github.com/factionparadox/EscapementLinux/internal/install"
)

// wind password: change someone's password, for good.
//
// Every generation's /etc/shadow is written from config.star, so a
// password changed only with passwd comes undone at the next switch. This
// asks for the new one twice, writes its hash into the person's user(…)
// in config.star, and sets it on the running system too, so it works at
// once and in every generation from now on.
//
//	doas wind password          your own (the person who ran doas)
//	doas wind password guest    someone else's
//	wind password --root /mnt stephen
//	                            from the USB stick, for a forgotten one: the
//	                            system mounted at /mnt (manual 12)
func cmdPassword(args []string) error {
	fs := flag.NewFlagSet("password", flag.ExitOnError)
	path := fs.String("config", DefaultConfig, "config file")
	root := fs.String("root", "", "a system mounted here rather than the running one")
	fs.Parse(args)
	if *root != "" {
		*path = filepath.Join(*root, "etc/escapement/config.star")
	}
	if os.Geteuid() != 0 {
		return errors.New("changing a password writes config.star: run it with doas")
	}
	who := fs.Arg(0)
	if who == "" {
		who = os.Getenv("DOAS_USER") // doas says who ran it
	}
	if who == "" {
		return errors.New("whose password? e.g. doas wind password stephen")
	}
	src, err := os.ReadFile(*path)
	if err != nil {
		return err
	}

	fd := int(os.Stdin.Fd())
	if !term.IsTerminal(fd) {
		return errors.New("wind password asks for the password at a terminal")
	}
	fmt.Printf("New password for %s: ", who)
	first, err := term.ReadPassword(fd)
	fmt.Println()
	if err != nil {
		return err
	}
	if len(first) == 0 {
		return errors.New("no password given; nothing changed")
	}
	fmt.Print("Again, to be sure: ")
	second, err := term.ReadPassword(fd)
	fmt.Println()
	if err != nil {
		return err
	}
	if !bytes.Equal(first, second) {
		return errors.New("the two didn't match; nothing changed")
	}
	hash, err := install.HashPassword(string(first))
	if err != nil {
		return err
	}

	out, err := config.SetPassword(*path, src, who, hash)
	if err != nil {
		return err
	}
	if _, err := config.LoadSource(*path, out); err != nil {
		return fmt.Errorf("config.star would be wrong, so it's unchanged: %v", err)
	}
	if err := replaceFile(*path, out); err != nil {
		return err
	}
	// A mounted system: its own /etc/shadow, so it can be logged into.
	if *root != "" {
		if err := setShadow(filepath.Join(*root, "etc/shadow"), who, hash); err != nil {
			return fmt.Errorf("kept in its config.star, but its /etc/shadow: %w", err)
		}
		fmt.Printf("%s's password is changed in the system at %s.\n", who, *root)
		return nil
	}
	// Now, on the running system: chpasswd -e takes "name:hash".
	cmd := exec.Command("chpasswd", "-e")
	cmd.Stdin = bytes.NewBufferString(who + ":" + hash + "\n")
	if msg, err := cmd.CombinedOutput(); err != nil {
		fmt.Printf("Kept in config.star, but couldn't set it now (%v: %s); it takes effect at the next switch.\n", err, bytes.TrimSpace(msg))
		return nil
	}
	fmt.Printf("%s's password is changed, now and in config.star.\n", who)
	return nil
}

// setShadow puts hash in who's line of a shadow file, keeping the rest.
func setShadow(path, who, hash string) error {
	b, err := os.ReadFile(path)
	if err != nil {
		return err
	}
	lines := strings.Split(string(b), "\n")
	found := false
	for i, l := range lines {
		f := strings.Split(l, ":")
		if len(f) > 2 && f[0] == who {
			f[1] = hash
			lines[i] = strings.Join(f, ":")
			found = true
		}
	}
	if !found {
		return fmt.Errorf("no account called %s", who)
	}
	return os.WriteFile(path, []byte(strings.Join(lines, "\n")), 0o600)
}
