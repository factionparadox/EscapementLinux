# 5. Installing software

On Escapement you don't install a program by running an installer or
typing `install`. You add its name to your config and make a new
generation. That sounds roundabout, but it means your config is always a
complete list of what's on the machine, and adding something that turns
out badly is undone by going back a generation (manual 6).

## Finding a package's name

```
wind search vlc
```

It looks through every package's name and description, and shows the
best matches first:

```
● vlc                                3.0.24-7         ready   Free and open source cross-platform multimedia player and f…
  libvlc                             3.0.24-7         ready   Free and open source cross-platform multimedia player and f…
  vlc-cli                            3.0.24-7         ready   Free and open source cross-platform multimedia player and f…
```

Several words find what has all of them: `wind search video player`.

The columns are the name (the thing to write in your config), its
version, how it arrives (below), and what it is. **●** marks what your config
already has. `wind search --all …` shows every match rather than the
first 40.

## Adding it

```
doas wind add vlc
```

It checks there's a package called that, adds the name to config.star,
works out everything it needs, shows what will change, and asks **y** or
**n**. **y** makes the new generation; restart the computer to start it
(manual 6 explains why it waits for a restart). **n** puts config.star
back as it was, so nothing has changed. Several at once:
`doas wind add vlc gimp strawberry`.

The names it adds go together at the end of config.star, under a comment
saying so:

```python
# Added with wind add (move them anywhere you like)
packages("vlc", "gimp", "strawberry")
```

You can move them into groups of your own whenever you like; config.star
is yours. Adding a name by hand to any `packages(…)` and running `doas
wind switch` does the same as `wind add`.

## Taking it away

```
doas wind remove gimp
```

takes the name out of whichever `packages(…)` it's in, and makes a
generation without it, asking first as `wind add` does. The package
stays in the store, unused, until `doas wind gc` clears out everything no
generation uses (manual 12). Escapement's own essentials can't be
removed, and `wind remove` says so.

## Where packages come from

Every package comes from a **recipe**: a few lines saying where to get it
and how to install it (manual 9). `wind search` says which of three
kinds each is:

- **ready**: ready-made packages, downloaded and unpacked in seconds:
  - about 9,700 of Artix Linux's builds, never built against systemd.
    Almost everything is here, 32-bit games included (Steam, Wine,
    Proton);
  - about 7,500 more from Arch Linux's own repositories, everything
    Artix doesn't carry, and the few 32-bit pieces its lib32 leaves out
    (MangoHud's 32-bit half, umu-launcher);
  - about 3,000 popular AUR packages that Chaotic-AUR has already built
    (Brave, Spotify, Visual Studio Code, Heroic, Zen Browser), so they
    don't compile on your machine.

  Where Artix has a package, Artix's is used, then Arch's, then
  Chaotic-AUR's. Arch's packages are built for a system with systemd;
  two things let them run here. Those linked against systemd's library
  get it (`systemd-libs`, the library alone: no systemd ever runs). Those
  that call systemd's commands get `systemd-compat`, which answers them
  the Escapement way: `systemctl restart x` restarts lark-init's service,
  `journalctl -u x` shows its log, and so on (manual 7). Both come along
  by themselves when a package needs them. systemd itself, and its
  parts, are never offered.

  To have no systemd code at all, set `system(…, systemd_free = True)`
  in config.star, or **Leave out anything needing systemd** in Settings.
  Then `systemd-libs`, `systemd-compat` and everything that needs them
  (about 400 packages, such as Chromium and Zen Browser) are left out:
  `wind search` doesn't offer them, and asking for one says which need
  leads to systemd.
- **AUR**: packages from the Arch User Repository, which anyone can add
  to, built on your machine from the instructions their maintainers
  wrote (Vesktop, ani-cli). These take longer.
- **own**: Escapement's own recipes: Escapement itself, the kernel,
  OpenZFS, the Chronograph, the companion's voices.

Every download is checked against the fingerprint (SHA-256) written in
its recipe, so a tampered download is refused.

## Something that isn't there

If `wind search` finds nothing, the AUR may have it (the ready-built
ones from Chaotic-AUR are already in the search). Look on
[aur.archlinux.org](https://aur.archlinux.org), then:

```
doas aur2star NAME
```

`aur2star` writes a recipe for it into `/etc/escapement/recipes/`,
beside your config, and recipes for anything it needs that Escapement
doesn't have, from the AUR or from Arch. It says what it wrote, and what
it couldn't find. Then `doas wind add NAME` as usual.
AUR packages are built on your machine, which can take a while for big
ones.

`wind update` (below) brings these recipes up to date along with
everything else.

## Updating

```
doas wind update
```

A package's version is fixed by its recipe, so updating means newer
recipes. `wind update` reads the package lists (Artix's, Arch's
multilib and Chaotic-AUR's) and writes recipes for the newest of
everything into `/etc/escapement/recipes/binary`, which `wind` reads
before the recipes Escapement came with. If Chaotic-AUR's servers are
down, its recipes stay as they were.

Chaotic-AUR keeps only the newest build of each package, so its recipes
go out of date faster than the others: if one fails to download, `doas
wind update` and try again. Generations already made aren't affected. It brings the AUR
recipes `aur2star` wrote up to date too. Then it lists what's changed for
your system, oldest version first:

```
4 of this system's packages have changed:

  krb5        1.22.2-2   → 1.22.4-1
  llvm-libs   23.1.7-1   → 23.1.7-3
  nano        9.3-1      → 9.4-1
  spandsp     3.1.1-1    → 3.1.2-1

Make a generation with them now? [y/n]
```

**y** makes a new generation with them, as `wind switch` would; restart
to use it. **n** leaves the new recipes in place for the next switch.
Either way the system you're running isn't touched, and if an update
breaks something, `doas wind back` starts the generation before it, with
the versions it had (manual 6). `doas wind update -y` updates without
asking.

How often is up to you. New versions arrive every day; once a week
is plenty for most people, and before installing something new is a good
habit.

## What there isn't

- **No Flatpak or Snap.** Everything is a package from a recipe.
- **No pacman.** `wind` installs every package into the store, where it
  can't be changed.
- **No updates behind your back.** Nothing changes until you run `wind
  update` and say y.

## Two commands for looking around

```
wind packages     everything your config comes to, and why each is there
wind current      the running generation, and how many packages it has
```
