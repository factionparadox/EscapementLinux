# What's in it

Every part of Escapement, what state it's in, and how the pieces fit
together. The other manuals teach each part from the start; this one is
the overview, for someone who wants the whole picture at once.

## Status

Escapement is early. It builds, installs and boots end to end in a
virtual machine (QEMU, UEFI): `wind iso` builds the live image, it starts
into the installer, the installer puts Escapement on a disk with no
network, and the installed system starts through the Chronograph and
lets its person log in. The first install on real hardware, a Framework
13 Pro, is under way.

| Part | What it is |
|---|---|
| `wind` | Builds generations from `config.star` as ZFS boot environments, switches, goes back, restores state; installs (`wind add`), removes, updates and searches for packages; builds the live image (`wind iso`). `wind set` changes values in config.star without touching anything else in it |
| The package store | Starlark recipes, verified downloads, a read-only `/store`, one merged profile per generation, binary caches, garbage collection. Builds run in a jail of their dependencies with the network cut off |
| Recipes | All of Artix's ~9,700 packages as prebuilt binaries; ~10,500 more from Arch's own repositories and Chaotic-AUR, prebuilt; the rest of the AUR through `aur2star`; Escapement's own: the kernel, OpenZFS and the Chronograph |
| The kernel | CachyOS's BORE kernel (7.3.9, 1000 Hz, full preemption), built generic for any x86-64 PC; ZFS's module is rebuilt to match each new version |
| `lark-init` | Process 1: boots, mounts, unlocks swap, starts and supervises services, gives login prompts, shuts down cleanly; sleeps, hibernates, restarts and shuts down for the desktop |
| The Chronograph | The boot menu (ZFSBootMenu, renamed), listing every generation |
| The installer | A text installer, run in a window on the live desktop: erases a disk, goes beside another system, or uses partitions you choose; encryption; detects the hardware and what it needs; needs no network |
| The live image | Starts into Titanium with the installer open, so everything can be tried first; carries every package the installer needs |
| Titanium | The desktop: a window manager in Go for river 0.5, with its own Wayland client. One plane of cells with no edge, rows and columns that can be named, a minimap, an overview, search, notifications, a lock screen, Settings, HiDPI scaling, and a wallpaper of a watch's movement that runs, beat by beat, under the plane |
| Controls | The bar's top-left corner (Super+B): the battery and time left, power saving, Wi-Fi (through NetworkManager or iwd), brightness, volume, Lock, Sleep, Hibernate, Restart, Shut down |
| The theme | GTK 3, GTK 4, libadwaita and Qt (qt6ct) themes, the Titanium icons (with a tile for any app without one) and cursors, all from the desktop's palette, light and dark |
| Crystal | The terminal: kitty underneath, IBM Plex Mono, Titanium's light and dark themes |
| Scrape | The file manager (Super+E): folders are nests, files are eggs, what you pick out is a clutch, the bin is Shells. Keyboard first, drawn by Titanium's own code |
| Jewel | The text editor and `$EDITOR`: Neovim's way of editing in a native window, starting ready to type. Panes, a fuzzy palette, checks for config.star on saving, gopls for Go. Also runs in a terminal |
| The companion | A creature of 38 forms living in the bar and minimap, growing from how the machine is used, keeping a diary. It can talk through a model run on the machine by llama.cpp, listening only to Titanium |
| Networking | NetworkManager, with iwd for Wi-Fi; joined networks and VPNs are kept across generations. Proton VPN's app works, without systemd |
| `aur2star` | Writes a recipe for an AUR package, its PKGBUILD unchanged, finding its dependencies in Artix, the AUR and Arch; picks variants without systemd |
| `systemd-compat` | For packages built for systemd: `systemctl`, `journalctl`, `systemd-run` and the rest, answered by lark-init. Comes only with a package needing it; `system(systemd_free = True)` leaves it, systemd's library and everything needing either out altogether |
| The archive | `storage(archive = …)`: every generation's packages and config kept on a drive as it's made, fingerprinted; `wind archive restore N` makes any of them again, anywhere, from the drive alone |
| Services from units | `service("x", unit = "x.service")` turns a package's systemd service file into a lark-init service; the folders such services and every package ask for (tmpfiles.d) are made at boot |
| Not planned | More than one screen |

## Titanium

```
Super+1 … 9             go to row 1 … 9 of the plane (an empty one too: new windows open there)
Super+Shift+1 … 9       take the focused window to that row
Super+Alt+1 … 9         go to column A … I, staying in the row
Super+Tab               the whole plane at once; arrows choose, Enter goes
Super+arrows            focus the window that way on the plane
Super+Shift+arrows      move the focused window a cell that way (swapping)
Super+R                 the focused window one cell wide, or two
Super+F                 fullscreen (and back)
Super+Shift+Space       float the window over the plane, or put it back
Super+drag              move a window (it floats); Super+right-drag resizes it
Super+Q                 close the focused window

Super+T, Super+Return   Crystal, the terminal
Super+W                 Firefox
Super+D                 Discord (or Vesktop)
Super+V                 VLC
Super+E                 Scrape, the file manager
Super+A                 ani-cli, in Crystal
Super+P                 Proton VPN
Super+Space             search everything: apps to open, windows to go to, Settings

Super+X, Super+L        lock the screen
Super+Z                 lock, and sleep
Super+Shift+Z           lock, and hibernate
Super+B                 Controls: battery, Wi-Fi, brightness, volume, lock/sleep/restart/shut down
Super+Shift+S           screenshot a region: saved in Pictures/Screenshots and copied
Super+N                 dismiss the newest notification
Super+C                 the companion: its life, its diary, and talking to it
Super+,                 Settings
Super+Shift+Esc         log out
Alt+Shift               the next keyboard layout, with system(keyboard = "gb,us")
volume, mic, brightness the keys on the keyboard (PipeWire's wpctl, brightnessctl)
```

The screen's scale is chosen from its size and resolution (a Framework
13 Pro gets 2), or set with `desktop(scale = 1.5)`. Notifications stack
at the top right; urgent ones stay until dismissed. The lock screen
(`titanium-lock`) uses ext-session-lock, so nothing shows until the
password is right, checked by PAM's unix_chkpwd; it locks by itself
after `power(lock_after = "10m")`.

New windows open in the first free cell after the focused one, along the
row, then on to the next (they fill `plane(row_width = 5)` cells of a row;
the plane itself has no edge). Rows and columns can be named — ranks for
projects, columns for their parts — with `plane(ranks = […], columns = […])`.
Clicking a window focuses it. Ctrl+Alt+F2 and F3 are plain consoles.

## wind

```
wind check                 is config.star valid? (errors give the line)
wind diff                  what would the next generation change?
wind build [DIR]           write the next generation's files into DIR to look at
wind switch                make the next generation; it starts at the next boot
wind list                  every generation; ● running and default, → starts next
wind back [N]              start generation N next boot (default: the previous one)
wind back N --with-state   …and bring /var back as it was in generation N
wind current               the running generation and how many packages it has
```

Everything that changes the system takes `--dry-run`. Questions are
answered with a single **y** or **n**.

A switch makes a fresh boot environment, writes the generation's files into
it, labels it with its number, date and a one-line summary, snapshots
`/var` and `/home` as `@gen-N`, and only then points the pool's `bootfs` at
it. If any step fails, the half-made generation is removed and the machine
still boots what it did before.

Each generation remembers the one it grew from (`escapement:parent`), so
`wind list` shows the system's history as branches. A new generation also
starts **on trial**: the Chronograph marks it as booting, and `lark-init`
clears the mark once its services are up. If it never gets that far, the
next boot finds the mark still there, says so, and starts the generation it
grew from instead. Nothing is deleted; `wind back N` tries the failed one
again. The config files (`config.star` and anything beside it) travel with
every generation, so a switch never loses them.

Going back with `--with-state` never destroys anything: today's `/var` is
snapshotted and moved to `rpool/retired/`, and a clone of `var@gen-N`
takes its place. Your home is never rolled back by `wind back`.

## Packages

Every package comes from a recipe in Starlark, in `recipes/`, and `wind`
installs it into `/store` itself. pacman, makepkg and Flatpak are never on
the system. Packages come from four places:

1. **Artix Linux's binaries** (`recipes/artix/`): every package in Artix's
   system, world, galaxy and lib32 repositories, about 9,700 of them,
   written out by `tools/artix2star` from Artix's own indexes. Each
   downloads Artix's package, checks it against the SHA-256 Artix
   published, and unpacks it. Artix is Arch without systemd, so nothing
   here is built against it. On an installed system, `doas wind update`
   runs artix2star for Artix's newest, into `/etc/escapement/recipes`,
   and offers a new generation with them.
2. **Beyond Artix, prebuilt** (`recipes/more/`): artix2star also reads
   Arch's own core, extra and multilib, and Chaotic-AUR (AUR packages it
   has already built), and writes recipes for what Artix doesn't have.
   They're fallbacks: Artix's package, or any other recipe of the same
   name, comes first. A need on systemd's library gets Arch's
   `systemd-libs` cut down to libsystemd alone; a need on systemd gets
   Escapement's `systemd-compat`. systemd itself, kernels, and anything
   needing a package that isn't there are left out, so everything
   offered installs; `recipes/more/REPORT.md` lists what was left out
   and why.
3. **The AUR** (`recipes/aur/`): `tools/aur2star NAME` writes a recipe
   that keeps the package's PKGBUILD exactly as its maintainer wrote it and
   runs it as makepkg would. Vesktop comes this way.
4. **Our own recipes** (`recipes/`): Escapement itself, Go's official
   release, and OpenZFS (programs and kernel module), which Artix doesn't
   carry.

```python
artix("river", "0.5.2-1", "bea57cc0…",
    needs = ["glibc", "libevdev", "libinput", "libxkbcommon", "pixman", "wayland", "wlroots0.20", "xorg-xwayland"],
    description = "a non-monolithic Wayland compositor")
```

A recipe's `needs` go into the generation with it; its `deps` are only for
building it. Build helpers for our own recipes: `configure()`, `meson()`,
`cmake()`, `make()`, `go_build()`, `unpack()` for binary releases,
`pkgbuild()` for PKGBUILDs, and `script()` for anything else. Optional
features are USE flags: `use("nls", "wayland")` in config.star, or
`use("vulkan", package = "mesa")` for one package. Every download is
checked against its `sha256` (`wind hash URL` prints it), and builds of
downloaded source run with the network cut off. PKGBUILDs were written to
run inside an Arch system and can reach outside the package they build,
so they only build inside an Escapement build root, never straight on your
machine.

Where a package's files come from, in order:

1. already in `/store`;
2. a binary cache listed in `storage(caches = […])`: prebuilt entries,
   published with `wind cache export DIR` and uploaded anywhere that serves
   files;
3. downloaded (prebuilt packages) or built on the machine from its recipe.
   A package only used to build another (gcc, for zfs-kmod) is fetched
   only if that other package has to be built.

Each package lands read-only in `/store/<hash>-<name>-<version>`, where the
hash covers its recipe and everything it was built with, so changing anything makes
a new entry and never touches one a generation is using. A generation's
`/usr` is its *profile*: one merged view of exactly its packages. Two
packages providing the same file is an error naming both. `wind gc` removes
entries no generation uses; `wind forget N` deletes an old generation.

## The init

`lark-init` is process 1. It reads only what `wind` wrote
(`/etc/escapement/rc.conf` and one rc script per service) and carries it
out: mount the basics, set the hostname, start the device manager, restore
state if `wind back --with-state` asked, mount the ZFS datasets, unlock and
turn on swap, set the keymap, start services in order, put login prompts on
tty1 to tty3.

Each service runs as its own user, in its own session, with output in
`/var/log/services/NAME.log`. Its restart policy (`no`, `on-failure`,
`always`) is followed, and one that has to be restarted 5 times in a minute
is given up on rather than left to crash-loop.

```
lark-init status          every service, its state, pid and last exit
lark-init restart NAME    also start, stop
reboot / poweroff / halt        stop services last-first, then shut down
```

Control goes through a root-only socket at `/run/escapement/init.sock`.
If booting fails, the init drops to an emergency shell where `wind back`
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

service("syncthing", ["syncthing", "serve"], user = "ada", after = ["networkmanager"])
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
press **y** on the final summary, and the disk is confirmed with **y** on
its own page first. Every command it runs is written to
`/tmp/escapement-install.log`; passphrases and passwords never are.

There is no desktop to choose: Titanium is Escapement's desktop, as
Pantheon is elementary OS's. The pages:

1. **Welcome** checks the firmware. A machine booted the legacy BIOS way is
   stopped with how to fix it; Secure Boot being on is a warning, since the
   Chronograph isn't signed.
2. **Language, time and keyboard**: three searchable lists from glibc,
   tzdata and xkeyboard-config. The keyboard changes as soon as it's
   chosen, so passwords are typed the way they will be at login.
3. **Network**: skipped when a cable is plugged in; otherwise a Wi-Fi list
   with signal bars and a passphrase. The network is saved into the new
   system. It can be skipped: the install itself needs no network.
4. **Disk** lists each disk's partitions and what is on them (Windows,
   Linux, another system's boot files). On a GPT disk you can **choose the
   partitions**: one for Escapement (erased), one to start from (an
   existing EFI partition is shared, not erased) and one for swap, or
   none; everything else is kept. When there are 24 GB or more free, it
   also offers to install **beside** what's there, using only the free
   space. Or it erases the whole disk. **s** halves the swap to 4 GB
   for anyone who never hibernates.
5. **Encryption**, 6. **You**, 7. **Companion**, 8. **Summary**.

The hardware is detected along the way (processor microcode, graphics
drivers, laptop audio firmware, Framework's fingerprint reader and light
sensor), and what it needs goes into `config.star` under a comment naming
the machine. Those packages come on the stick; anything that didn't is
written in commented out, ready to add with a switch once online, so the
install never stops for the network. While installing, **l** shows the log; if a step fails, its
error and the end of the log are shown with what to do next. The firmware
gets a boot entry named Escapement.

What it makes on the chosen disk (erasing it; beside another system, the
same three partitions go in the free space):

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
