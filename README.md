# EscapementLinux
Experimental Linux Distribution designed to be Immutable/Atomic/Declarative, written exclusively in Starlark and Go with OpenZFS to make other parts of the system also immutable for metastability, running Titanium, a Swiss Style Wayland Compositor desktop with Rams-inspired controls: grid, type and titanium, one red, nothing ornamental.

- **No systemd.** Its own init with readable rc scripts and service supervision.
- **One config, in Starlark.** The whole system is described in `config.star`.
  Change it, run `wind switch`, and a new generation is built.
- **Generations are ZFS boot environments,** each paired with a snapshot of
  system state, so going back restores the system *and* the data it had.
  Your home and your logs are never rolled back without asking.
- **A desktop on a plane.** No workspaces: windows sit on a scrollable grid,
  with a minimap. Built in Go on the river compositor.
- **A companion.** A small pixel creature that grows from how the machine is
  used, keeps the system's diary, and can talk through a local model that never
  leaves the computer.

The name comes from the part of a clock that lets time move forward one exact
step at a time. Its mark is a skylark standing on an escape wheel
(`brand/`); the init, `lark-init`, is named after it, and `wind`, the tool
that builds the system, after what winds a watch and what a lark flies on.

## Status

Early. What exists so far:

| Part | State |
|---|---|
| `escapement-install` | TUI installer: loads ZFS, partitions, creates the pool and datasets, writes the first `config.star`, builds generation 1 with `wind` (copying packages from the live image's store, so no network is needed), installs the boot menu |
| `wind` | Reads `config.star`, builds generations as ZFS boot environments, pairs state snapshots, switches, goes back, restores state; `wind iso` builds the live image |
| package store | Starlark recipes, verified downloads, read-only `/store`, per-generation profiles with their caches built in (icons, module lists, the initramfs), binary caches, seed stores, garbage collection. Builds that need one run in a build root: a jail made of their dependencies, network off |
| recipes | All of Artix's ~9,700 packages as prebuilt binaries; Vesktop from the AUR; as our own: the kernel, OpenZFS (programs and kernel module) and the Chronograph (the boot menu: ZFSBootMenu, renamed) |
| kernel | Our own: CachyOS's BORE kernel (their 7.3.9 tree plus the BORE scheduler, 1000 Hz, full preemption, -O3), built generic for any x86-64 PC (`recipes/kernel.star`, `recipes/kernel/config`). A new version is one block of values; ZFS's module is rebuilt to match |
| `lark-init` | PID 1: boots, mounts, unlocks swap, starts and supervises services, login prompts, clean shutdown; on the live image, starts the installer |
| the Chronograph | The boot menu: ZFSBootMenu's release image, renamed inside, listing every generation |
| live image | `wind iso` from `live/config.star`: squashfs of the live generation and its store, dracut live initramfs, GRUB, hybrid UEFI image; the installer runs full screen in Crystal. `carry(…)` puts packages in the image's store without putting them in the live system, for the installer to copy (the hardware packages), so no install needs the network |
| the skylark | The mark (`brand/`), and fastfetch's logo: the picture in Crystal, block characters in any other terminal; fastfetch shows the running generation and package count through `wind current` |
| Crystal | Titanium's terminal (`crystal/`): kitty underneath, its own name, IBM Plex Mono, Titanium's light and dark themes (picked by the desktop), red only for the cursor. Each new window opens with fastfetch's skylark as a picture. The live image's installer runs in it. Your own settings go in `~/.config/crystal/crystal.conf` |
| Titanium icons | Swiss-style icon theme (`cmd/titanium-icons`), with a tile for every app it has no icon for |
| desktop, companion | Designed, not written. `wind` already writes the `desktop.json` and `companion.json` they will read |

Tested end to end in a virtual machine (QEMU, UEFI): `wind iso` builds the
live image, it boots into the installer, the installer puts Escapement on
a disk with no network (every package copied from the image), and the
installed system starts through the Chronograph, mounts its datasets and
lets its person log in, with `wind list` showing generation 1. Not yet
tried on real hardware.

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
the system. Packages come from three places:

1. **Artix Linux's binaries** (`recipes/artix/`): every package in Artix's
   system, world, galaxy and lib32 repositories, about 9,700 of them,
   written out by `tools/artix2star` from Artix's own indexes. Each
   downloads Artix's package, checks it against the SHA-256 Artix
   published, and unpacks it. Artix is Arch without systemd, so nothing
   here is built against it.
2. **The AUR** (`recipes/aur/`): `tools/aur2star NAME` writes a recipe
   that keeps the package's PKGBUILD exactly as its maintainer wrote it and
   runs it as makepkg would. Vesktop comes this way.
3. **Our own recipes** (`recipes/`): Escapement itself, Go's official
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
   Linux, another system's boot files). When there are 24 GB or more free
   on a GPT disk, it offers to install **beside** what's there, using only
   the free space, or to erase the whole disk. **s** halves the swap to 4 GB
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
