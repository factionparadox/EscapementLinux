# 11. A map of the code

This is every folder in Escapement's source, what's in it, and how the
parts fit together, followed by what happens, part by part, from
pressing the power button to the desktop. On an installed system the
source is in `/usr/share/escapement/src`; online it's
[github.com/factionparadox/EscapementLinux](https://github.com/factionparadox/EscapementLinux).

Every Go file starts with a comment saying what it's for, and most
packages have a "Files:" list in their first file. Manual 10 explains how
to read Go.

## The top level

| | What it is |
|---|---|
| `README.md` | The overview, for people looking at the repository |
| `docs/` | These manuals |
| `cmd/` | The programs: each folder is one program |
| `internal/` | The code the programs share, in packages |
| `tools/` | Programs for working on Escapement itself (writing recipes, generating code) |
| `recipes/` | Every package's recipe (manual 9) |
| `live/` | The live USB image: its config.star and the installer's session |
| `titanium/` | The desktop session's start-up scripts |
| `crystal/` | Crystal, the terminal: its start script, settings and theme |
| `scrape/` | Scrape's menu entry |
| `brand/` | The skylark logo, the fastfetch logo, the fonts |
| `go.mod`, `go.sum` | Which outside Go packages Escapement uses, pinned to exact versions |

## The programs (`cmd/`)

| Program | What it is | Its files |
|---|---|---|
| `wind` | Builds generations and installs packages: every `wind …` command | `main.go` (the commands, switch, back, list), `packages.go` (search, gc, forget), `set.go` (wind set), `search.go`, `update.go` (wind update), `password.go` (wind password), `boot.go` (installing the Chronograph), `iso.go` (the live image), `current.go`, `term.go` (single-key y/n) |
| `lark-init` | The init: process 1 at boot, and `lark-init status` and friends after | `main.go` only; the init itself is `internal/initd` |
| `escapement-install` | The installer | `main.go` only; the pages are `internal/tui`, the work `internal/install` |
| `titanium` | The desktop: manages windows, draws the bar, minimap, search, notifications, Settings and the overview | `main.go` (start, the main loop), `wm.go` (windows: manage and render), `keys.go` (every key), `float.go` (floating, fullscreen, dragging), `overview.go`, `search.go`, `notes.go` (notifications), `settings.go`, `scale.go`, `look.go` (light or dark, and the portal), `keyboard.go` (changing layout while running), `live.go` (the live image), `dim.go` (dimming), `lock.go`, `companion.go`, `panel.go` (the companion's panel), `shell.go` (bar and minimap), `status.go`, `apps.go` (app keys, screenshots, media keys, sleep) |
| `titanium-lock` | The lock screen | `main.go` |
| `titanium-icons` | Writes Titanium's look for other programs: icons, cursors, the GTK and Qt themes | `main.go`; the drawings are `internal/titanium/icons`, `cursors` and `gtktheme` |
| `scrape` | The file manager's window | `main.go` (the window, the loop), `state.go` (what's shown, every action), `input.go` (keys and the pointer) |

## The shared code (`internal/`)

| Package | What it does |
|---|---|
| `config` | Reads config.star into Go values (`load.go`: every function config.star can call; `config.go`: the types; `check.go`: the rules; `edit.go`: wind set's careful editing) |
| `generation` | Turns a config into a generation's files (`/etc/passwd`, `rc.conf`, every service's script…), and compares two generations for `wind diff` |
| `zfsgen` | Generations on ZFS: making boot environments, snapshots, going back, listing |
| `recipe` | Reads recipes, and works out what a list of packages comes to with everything they need |
| `store` | `/store`: downloading and checking, building in a sealed build root, unpacking, profiles (a generation's merged `/usr`, with Artix's own name, release files and debug server left out: `upstream.go`), binary caches, gc |
| `initd` | The init: the boot steps (`boot.go`), services and restarting them (`supervisor.go`), the control socket (`control.go`), sleep and the lid (`power.go`), power saving on battery (`saving.go`), keeping logs small (`logs.go`), shutting down (`shutdown.go`) |
| `install` | The installer's work: disks, partitions, ZFS, the hardware, the config it writes, the steps it runs (`plan.go`) |
| `tui` | The installer's pages, in the terminal (`learn.go`: "Your config.star", "Have a go" and the Go lesson; `gorun.go`: checking the lesson's Go with Go's type checker and running it in yaegi, a Go interpreter, in a process of its own) |
| `scrape` | Scrape's knowledge of files: reading nests (`nest.go`), carrying, moving and Shells (`ops.go`), opening eggs (`open.go`), drawing the window (`view.go`) |
| `titanium/plane` | The plane: cells, windows' places, spans, moving, the view |
| `titanium/draw` | Drawing everything of Titanium's own: text, shapes, the bar, minimap, title bars, Settings, the overview, the companion |
| `titanium/companion` | The companion's life: its forms, growing, its diary, its voice |
| `titanium/notify` | The notification service programs talk to |
| `titanium/launch` | Finding installed apps (their `.desktop` files), matching searches, opening files with them |
| `titanium/sysinfo` | The battery (and how long it has), the network, brightness, volume, the running generation, for the bar and Controls |
| `titanium/wifi` | Wi-Fi for Controls: lists, joins and switches networks through NetworkManager or iwd, over D-Bus |
| `titanium/portal` | Tells every program whether the desktop is light or dark, and its accent (the freedesktop portal's Settings), and lets Scrape and the lock screen follow it |
| `titanium/icons` | The icon theme, drawn as SVG |
| `titanium/cursors`, `xcursor` | The cursor theme, drawn with `draw`, and the XCursor files it's written as |
| `titanium/gtktheme` | The GTK 3, GTK 4, libadwaita and Qt themes, from the palette |
| `titanium/wl` | Talking to the compositor (Wayland): the connection and the core protocol |
| `titanium/river`, `wp`, `xdg` | Generated code for the other Wayland protocols used: river's window management, scaling, locking, idle, outputs, ordinary windows |
| `titanium/xkb` | Reading the keyboard layout river sends, to turn keys into letters |
| `titanium/shm` | Getting drawings onto the screen through shared memory |

## Tools (`tools/`)

| Tool | What it does |
|---|---|
| `artix2star` | Writes `recipes/artix/` from Artix's package indexes, and `PROVIDES` (installed as `/usr/lib/escapement/lists`; `wind update` runs it) |
| `aur2star` | Writes recipes for AUR packages, and for Arch's packages Artix lacks (installed as `aur2star`) |
| `wlgen` | Generates Go from a Wayland protocol's XML |
| `keysyms` | Generates the table of keyboard symbols |
| `termlogo` | Draws the skylark for fastfetch in a terminal |

## From the power button to the desktop

1. **The firmware** starts the Chronograph, a program on the disk's small
   boot partition (`recipes/chronograph.star`; it's ZFSBootMenu, renamed).
2. **The Chronograph** opens the ZFS pool (asking for the passphrase if
   it's encrypted), lists the generations, and starts the default one, or
   the one you choose: it loads that generation's kernel and starts it,
   passing it a small starting system (the *initramfs*, made by dracut for
   each generation) and the options `wind` set (`cmd/wind/boot.go`).
3. **The kernel** starts, the initramfs mounts the generation as `/`, and
   the kernel runs `/sbin/init`, which is `lark-init`.
4. **lark-init** (`internal/initd/boot.go`) mounts `/proc`, `/sys`, `/dev`
   and `/run`, reads `/etc/escapement/rc.conf` (written by wind from your
   config), sets the hostname, mounts the store, starts the device manager
   (udev), restores state if `wind back --with-state` asked, mounts `/var`
   and `/home`, makes home folders, turns on swap, sets the keyboard
   layout, starts the services in order (`supervisor.go`), clears the
   generation's "on trial" mark, and puts login prompts on the first three
   consoles. From then on it watches the lid (`power.go`) and the charger
   (`saving.go`), keeps the logs small (`logs.go`), and restarts services
   that stop.
5. **You log in** on the first console. Your shell reads
   `/etc/profile.d/titanium.sh`, which starts `titanium-session`.
6. **titanium-session** (`titanium/titanium-session`) sets the keyboard
   layout for the desktop, and starts a message bus for your session,
   PipeWire (sound), and river, the compositor, telling river to use
   `titanium` as its window manager.
7. **Titanium** (`cmd/titanium/main.go`) connects to river, sets its look
   and starts telling programs about it (`look.go`), starts the
   notification service, the companion and its voice, and Crystal, and
   from then on decides where every window goes and draws everything
   that's its own.

## When you run `wind switch`

1. `internal/config` reads config.star and checks it.
2. `internal/recipe` works out every package it comes to, with everything
   they need.
3. `internal/store` gets each one into `/store` (already there, from a
   cache, downloaded, or built), then makes the profile: the merged `/usr`.
4. `internal/generation` writes the generation's files: users, groups,
   `rc.conf`, services, timers (with the monthly disk check), the
   desktop's settings; `wind` adds everything in `/etc/escapement`, and
   puts its `etc/` folder into `/etc`, so the generation carries what it
   was made from.
5. `internal/zfsgen` makes the new boot environment, writes the files into
   it, snapshots `/var` and `/home`, and makes it the default for the
   next start; if anything failed, it removes the half-made one.

## When you run `wind update`

1. `artix2star` (as `/usr/lib/escapement/lists`) reads Artix's package indexes and writes recipes for all
   of them into a hidden folder beside the system's own recipes.
2. `wind` checks the config still resolves with them, and only then moves
   them into `/etc/escapement/recipes/binary`, in place of the old ones.
3. `aur2star` brings the AUR recipes in `/etc/escapement/recipes/aur` up
   to date, matching their dependencies against the new Artix ones.
4. `wind` compares the packages the config came to before and after, lists
   what changed, and, if you say y, runs `wind switch`.
