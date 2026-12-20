<p align="center"><img src="brand/skylark.svg" width="88" alt="The skylark on an escape wheel"></p>

<h1 align="center">Escapement</h1>

<p align="center">An immutable, declarative Linux distribution with a desktop of its own.<br>
No systemd. One config file. Every change a generation you can boot back into.</p>

![Titanium, Escapement's desktop: Jewel, the editor, and a GTK app side by side on the plane](docs/images/titanium-light.png)

> **Status: early.** It builds, installs and boots end to end in a virtual
> machine. The first install on real hardware (a Framework 13 Pro) is under
> way. Expect rough edges, and keep backups.

## What's different

- **One file describes the system.** `config.star` says what's installed,
  who the users are, which services run and how the desktop behaves. It's
  Starlark, a small Python-like language. `wind switch` turns it into a new
  generation.
- **Generations are ZFS boot environments.** Each one is paired with a
  snapshot of system state, and every one is on the boot menu. A generation
  that fails to start falls back to the one before it by itself. Your home
  is never rolled back unless you ask.
- **Reproducible.** Every recipe names its package by version and
  fingerprint, and each generation keeps the recipes it was made from.
  With `storage(archive = …)` on a drive, every generation's packages and
  config are kept as it's made, and `wind archive restore N` makes it
  again, years later, on any machine, from the drive alone.
- **No systemd.** `lark-init` is process 1: plain rc scripts, supervised
  services, readable logs.
- **No package manager on the system.** Artix's ~9,700 binary packages,
  ~7,500 more from Arch's own repositories, ~3,000 AUR packages already
  built by Chaotic-AUR, the rest of the AUR (through `aur2star`) and
  Escapement's own recipes are all installed by `wind` into a read-only
  store. No pacman, no Flatpak. Programs built for systemd get its
  library and `systemd-compat`, which answers `systemctl` and the rest
  from lark-init; a package's systemd service becomes a lark-init one with
  `service("x", unit = "x.service")`. Or `system(systemd_free = True)`
  leaves out all of it, and the ~400 packages that need it: no systemd
  code at all.
- **Titanium, its own desktop.** A window manager on river, in the Swiss
  style. Instead of workspaces there's one plane of cells with no edge,
  whose rows and columns you can name: a rank for each project, a column
  for each part of it. There's a minimap, an overview of everything, and
  battery, Wi-Fi and power in the bar's corner. Underneath lies a watch's
  movement, drawn as a technical plan with ruby jewels, beating once a
  second (and stopping when it's out of sight, for the battery).
- **Its own apps.** Crystal (the terminal), Scrape (the file manager),
  Jewel (a Neovim-style editor that looks native), and the companion: a
  small pixel creature that grows from how the machine is used, and can
  talk through a model that runs on the machine itself.
- **Everything else matches.** GTK 3, GTK 4, libadwaita and Qt programs,
  the icons and the cursors are all themed from the desktop's own palette,
  light and dark.
- **All Go.** Everything Escapement itself runs, from the init to the
  desktop, is written in Go; the system is described in Starlark.

<table>
<tr>
<td width="50%"><img src="docs/images/titanium-dark.png" alt="The same desktop, dark"></td>
<td width="50%"><img src="docs/images/overview.png" alt="The overview: the whole plane, with named ranks and columns"></td>
</tr>
<tr>
<td align="center">Dark</td>
<td align="center">The whole plane at once (Super+Tab), ranks and columns named</td>
</tr>
<tr>
<td width="50%"><img src="docs/images/movement-light.png" alt="An empty rank: the watch movement under the plane, its balance, hairspring, pallet fork and escape wheel, with ruby jewels"></td>
<td width="50%"><img src="docs/images/movement-dark.png" alt="The same movement, dark"></td>
</tr>
<tr>
<td align="center">Under the plane, a movement beating once a second</td>
<td align="center">Dark</td>
</tr>
<tr>
<td colspan="2"><img src="docs/images/controls.png" alt="Controls: the battery, power saving, Wi-Fi networks, brightness, volume, and Lock, Sleep, Hibernate, Restart, Shut down"></td>
</tr>
<tr>
<td colspan="2" align="center">Controls (Super+B): the battery, Wi-Fi, brightness, volume and power</td>
</tr>
</table>

## Try it

You need a 64-bit PC that starts the UEFI way, and a USB stick of 8 GB or
more. There are no ready-made images yet, so build one on any Linux
machine with Go and git:

```sh
git clone https://github.com/factionparadox/EscapementLinux
cd EscapementLinux
go build -o wind ./cmd/wind
sudo ./wind iso
```

The first build downloads a few gigabytes and compiles the kernel, so it
takes a while; later ones take minutes. Write `escapement.iso` to the stick
(this erases it), then start the computer from it:

```sh
sudo dd if=escapement.iso of=/dev/sdX bs=4M status=progress oflag=sync
```

The stick starts into the desktop with the installer open, so you can try
everything first. Installing needs no network: every package is on the
stick. It can erase the disk, go beside another system, or use partitions
you choose. [Manual 1](docs/01-installing.md) goes through every step.

## Manuals

[`docs/`](docs/README.md) has the manuals, written for someone new to
Linux, Starlark and Go. They cover installing, the desktop, config.star line
by line, installing software, generations, looking after the system, and
reading and changing the code. On an installed system, type `manual` in
Crystal to read them.

[What's in it](docs/14-whats-in-it.md) lists every part, what state it's
in, and how the pieces fit together.

## Building and testing

```sh
go test ./...                                  # everything
go run ./cmd/escapement-install --dry-run      # the installer, touching nothing
go run ./cmd/wind check -config live/config.star
```

## The name

An escapement is the part of a mechanical watch that lets its energy out
one exact tick at a time, as the system moves one generation at a time.
Its mark is a skylark standing on an escape wheel; `lark-init` is named
after the lark, and `wind`, the tool that builds the system, after what
winds a watch.
