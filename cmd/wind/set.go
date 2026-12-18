package main

import (
	"flag"
	"fmt"
	"os"
	"path/filepath"

	"github.com/factionparadox/EscapementLinux/internal/config"
)

// cmdSet changes settings in config.star: `wind set desktop.scale=1.5
// power.lock_after=15m`. Only the values change; the rest of the file,
// comments included, stays as the person wrote it (see config.Set). The
// new file is checked before it replaces the old one, so a bad value
// leaves config.star untouched. With --switch it then makes the next
// generation, which is what Titanium's Settings runs.
func cmdSet(args []string) error {
	fs := flag.NewFlagSet("set", flag.ExitOnError)
	path := fs.String("config", DefaultConfig, "config file")
	dry := fs.Bool("dry-run", false, "print the new config, change nothing")
	then := fs.Bool("switch", false, "make the next generation afterwards")
	fs.Parse(args)
	if fs.NArg() == 0 {
		return fmt.Errorf("set: what to set? e.g. wind set desktop.scale=1.5")
	}

	var settings []config.Setting
	for _, a := range fs.Args() {
		s, err := config.ParseSetting(a)
		if err != nil {
			return fmt.Errorf("set: %v", err)
		}
		settings = append(settings, s)
	}
	src, err := os.ReadFile(*path)
	if err != nil {
		return err
	}
	out, err := config.Set(*path, src, settings)
	if err != nil {
		return fmt.Errorf("set: %v", err)
	}
	if _, err := config.LoadSource(*path, out); err != nil {
		return fmt.Errorf("set: config.star would be wrong, so it's unchanged: %v", err)
	}
	if *dry {
		os.Stdout.Write(out)
		return nil
	}
	if err := replaceFile(*path, out); err != nil {
		return err
	}
	for _, s := range settings {
		fmt.Printf("  %s(%s = %s)\n", s.Func, s.Key, s.Value)
	}
	if *then {
		fmt.Println()
		return cmdSwitch([]string{"--config", *path})
	}
	fmt.Println("config.star changed; `wind switch` makes it the next generation.")
	return nil
}

// replaceFile writes a file whole or not at all: into a new file beside it,
// then renamed over it, keeping its permissions.
func replaceFile(path string, data []byte) error {
	mode := os.FileMode(0o644)
	if st, err := os.Stat(path); err == nil {
		mode = st.Mode().Perm()
	}
	tmp, err := os.CreateTemp(filepath.Dir(path), ".config.star.*")
	if err != nil {
		return err
	}
	defer os.Remove(tmp.Name()) // a no-op once renamed
	if _, err := tmp.Write(data); err != nil {
		tmp.Close()
		return err
	}
	if err := tmp.Chmod(mode); err != nil {
		tmp.Close()
		return err
	}
	if err := tmp.Sync(); err != nil {
		tmp.Close()
		return err
	}
	if err := tmp.Close(); err != nil {
		return err
	}
	return os.Rename(tmp.Name(), path)
}
