# EscapementLinux
Experimental Linux Distribution designed to be Immutable/Atomic/Declarative, written exclusively in Starlark and Go with OpenZFS to make other parts of the system also immutable for metastability, running Titanium, a Swiss Style Wayland Compositor desktop with Rams-inspired controls: grid, type and titanium, one red, nothing ornamental.

- **No systemd.** Its own init with readable rc scripts and service supervision.
- **One config, in Starlark.** The whole system is described in `config.star`.
  Change it, run `sys switch`, and a new generation is built.
- **Generations are ZFS boot environments,** each paired with a snapshot of
  system state, so going back restores the system *and* the data it had.
  Your home and your logs are never rolled back without asking.
- **A desktop on a plane.** No workspaces: windows sit on a scrollable grid,
  with a minimap. Built in Go on the river compositor.
- **A companion.** A small pixel creature that grows from how the machine is
  used, keeps the system's diary, and can talk through a local model that never
  leaves the computer.

The name comes from the part of a clock that lets time move forward one exact
step at a time.

## Status

Early. What exists so far:

| Part | State |
|---|---|
| `escapement-install` | Working TUI installer; partitions, creates the pool and datasets, writes the first `config.star` |
| `sys` (builder, generations, boot menu) | Not written yet: the installer's "Building generation 1" step calls it |
| init, desktop, companion | Designed, not written |

Until `sys` exists, a real install stops at **Building generation 1**. Use
`--dry-run` to walk through everything safely.

## The installer

```
go build ./cmd/escapement-install
./escapement-install --dry-run
```

It is a dry run unless started as root. Nothing on disk changes until you
press **y** on the final summary, and the disk you erase is confirmed with
**y** on its own page first. Every command it runs is written to
`/tmp/escapement-install.log`; passphrases and passwords never are.

What it makes on the chosen disk:

```
p1  512 MB   EFI boot partition
p2  = RAM    swap, sized for hibernation (LUKS-encrypted when the pool is)
p3  rest     ZFS pool "rpool"
              ├─ ROOT/gen-1   boot environment for generation 1
              ├─ store        the package store, shared by all generations
              ├─ var          system state, snapshotted per generation
              ├─ log          /var/log, never rolled back
              └─ home         your files
```

Run the tests with `go test ./...`. The TUI tests walk through every screen
and save what each one looks like to `internal/tui/testdata/`.
