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
| `escapement-install` | Working TUI installer: partitions, creates the pool and datasets, writes the first `config.star`, builds generation 1 with `sys` |
| `sys` | Working: reads `config.star`, builds generations as ZFS boot environments, pairs state snapshots, switches, goes back, restores state |
| package store | Working: Starlark recipes, verified downloads, network-off builds, read-only `/store`, per-generation profiles with their caches built in, USE flags, binary caches, garbage collection |
| recipes | 257 of Platinum's Pkgfiles translated, with checksums; 58 in `recipes/pending/` (mostly GitHub downloads to checksum on a real machine). They build only inside a build root, which comes next |
| `escapement-init` | Working PID 1: boots, mounts, unlocks swap, starts and supervises services, login prompts, clean shutdown. Not yet booted on hardware |
| desktop, companion | Designed, not written. `sys` already writes the `desktop.json` and `companion.json` they will read |

## sys

```
sys check                 is config.star valid? (errors give the line)
sys diff                  what would the next generation change?
sys build [DIR]           write the next generation's files into DIR to look at
sys switch                make the next generation; it starts at the next boot
sys list                  every generation; ● running and default, → starts next
sys back [N]              start generation N next boot (default: the previous one)
sys back N --with-state   …and bring /var back as it was in generation N
```

Everything that changes the system takes `--dry-run`. Questions are
answered with a single **y** or **n**.

A switch makes a fresh boot environment, writes the generation's files into
it, labels it with its number, date and a one-line summary, snapshots
`/var` and `/home` as `@gen-N`, and only then points the pool's `bootfs` at
it. If any step fails, the half-made generation is removed and the machine
still boots what it did before.

Going back with `--with-state` never destroys anything: today's `/var` is
snapshotted and moved to `rpool/retired/`, and a clone of `var@gen-N`
takes its place. Your home is never rolled back by `sys back`.

## Packages

Every package comes from a recipe in Starlark, in `recipes/`. A package is
either built from its upstream **source**, or, for big applications, the
vendor's official **binary** release is unpacked as it is. There is no
Flatpak and no other distribution underneath.

```python
package(
    name = "zstd",
    version = "1.5.7",
    source = "https://github.com/facebook/zstd/releases/download/v1.5.7/zstd-1.5.7.tar.gz",
    sha256 = "eb33e51f…",
    build = make(),
)
```

Build helpers: `configure()`, `meson()`, `cmake()`, `make()`, `go_build()`,
`unpack()` for binary releases, `script()` for anything else, and
`pkgfile()` for the base system translated from Platinum Linux's Pkgfiles
(about 260 of them so far; see `recipes/README.md`). Optional features are
USE flags: `use("nls", "wayland")` in config.star, or
`use("vulkan", package = "mesa")` for one package. Every
download is checked against its `sha256` (`sys hash URL` prints it), and
builds of downloaded source run with the network cut off.

Where a package's files come from, in order:

1. already in `/store`;
2. a binary cache listed in `storage(caches = […])`: prebuilt entries,
   published with `sys cache export DIR` and uploaded anywhere that serves
   files;
3. built on the machine from its recipe.

Each package lands read-only in `/store/<hash>-<name>-<version>`, where the
hash covers its recipe and all its dependencies, so changing anything makes
a new entry and never touches one a generation is using. A generation's
`/usr` is its *profile*: one merged view of exactly its packages. Two
packages providing the same file is an error naming both. `sys gc` removes
entries no generation uses; `sys forget N` deletes an old generation.

## The init

`escapement-init` is process 1. It reads only what `sys` wrote
(`/etc/escapement/rc.conf` and one rc script per service) and carries it
out: mount the basics, set the hostname, start the device manager, restore
state if `sys back --with-state` asked, mount the ZFS datasets, unlock and
turn on swap, set the keymap, start services in order, put login prompts on
tty1 to tty3.

Each service runs as its own user, in its own session, with output in
`/var/log/services/NAME.log`. Its restart policy (`no`, `on-failure`,
`always`) is followed, and one that has to be restarted 5 times in a minute
is given up on rather than left to crash-loop.

```
escapement-init status          every service, its state, pid and last exit
escapement-init restart NAME    also start, stop
reboot / poweroff / halt        stop services last-first, then shut down
```

Control goes through a root-only socket at `/run/escapement/init.sock`.
If booting fails, the init drops to an emergency shell where `sys back`
returns to the previous generation.

### config.star

```python
system(hostname = "engine", timezone = "Europe/London", keyboard = "gb")

user("ada",
    full_name = "Ada Lovelace",
    groups = ["wheel", "audio", "video"],
    password_hash = "$6$…",
)

packages("firefox", "vesktop")

service("syncthing", ["syncthing", "serve"], user = "ada", after = ["network"])
timer("backup", "daily", "zfs snapshot rpool/home@daily")

power(dim_after = "3m", lid = "hibernate")
desktop(plane = plane(row_width = 5), look = look(mode = "dark"))
companion(model = "companion-8b", loading = "on_demand", unload_after = "5m")
```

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
