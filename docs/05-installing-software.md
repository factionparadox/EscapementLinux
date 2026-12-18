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
● vlc                                3.0.24-5         Artix   Free and open source cross-platform multimedia player and f…
  libvlc                             3.0.24-5         Artix   Free and open source cross-platform multimedia player and f…
  vlc-cli                            3.0.24-5         Artix   Free and open source cross-platform multimedia player and f…
```

Several words find what has all of them: `wind search video player`.

The columns are the name (the thing to write in your config), its
version, where it comes from, and what it is. **●** marks what your config
already has. `wind search --all …` shows every match rather than the
first 40.

## Adding it

1. Open your config: `doas nano /etc/escapement/config.star`
2. Add the name to `packages(…)`, or add a new line:

   ```python
   packages("vlc")
   ```

3. Save (Ctrl+O, Enter) and leave (Ctrl+X).
4. Make the generation:

   ```
   doas wind switch
   ```

   It works out everything the package needs, downloads it, shows what
   will change, and asks **y** or **n**.
5. Restart the computer to start the new generation (manual 6 explains
   why it waits for a restart).

Several at once is the same: `packages("vlc", "gimp", "strawberry")`.

## Taking it away

Delete its name from `packages(…)` and `doas wind switch` again. The
package stays in the store, unused, until `doas wind gc` clears out
everything no generation uses.

## Where packages come from

Every package comes from a **recipe**: a few lines saying where to get it
and how to install it (manual 9). There are three kinds, and `wind
search` says which each is:

- **Artix**: about 9,700 ready-built packages from Artix Linux. Artix is
  Arch Linux without systemd, which suits Escapement exactly. Almost
  everything is here.
- **Arch**: a few packages Artix doesn't carry, ready-built from Arch
  Linux itself (Proton VPN, for one). Never ones that need systemd.
- **AUR**: packages from the Arch User Repository, which anyone can add
  to, built on your machine from the instructions their maintainers
  wrote (Vesktop, ani-cli).
- **own**: Escapement's own recipes: Escapement itself, the kernel,
  OpenZFS, the Chronograph, the companion's voices.

Every download is checked against the fingerprint (SHA-256) written in
its recipe, so a tampered download is refused.

## Something that isn't there

If `wind search` finds nothing, the AUR may have it. Look on
[aur.archlinux.org](https://aur.archlinux.org), then:

```
doas aur2star NAME
```

`aur2star` writes a recipe for it into `/etc/escapement/recipes/`,
beside your config, and recipes for anything it needs that Escapement
doesn't have, from the AUR or from Arch. It says what it wrote, and what
it couldn't find. Then add the name to `packages(…)` and switch as usual.
AUR packages are built on your machine, which can take a while for big
ones.

`wind update` (below) brings these recipes up to date along with
everything else.

## Updating

```
doas wind update
```

A package's version is fixed by its recipe, so updating means newer
recipes. `wind update` reads Artix's package lists and writes recipes
for the newest of everything into `/etc/escapement/recipes/artix`, which
`wind` reads before the recipes Escapement came with. It brings the AUR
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

How often is up to you. Artix publishes changes every day; once a week
is plenty for most people, and before installing something new is a good
habit.

## What there isn't

- **No Flatpak or Snap.** Everything is a package from a recipe.
- **No pacman.** Escapement uses Artix's packages, but its own way:
  `wind` installs them into the store, where they can't be changed.
- **No updates behind your back.** Nothing changes until you run `wind
  update` and say y.

## Two commands for looking around

```
wind packages     everything your config comes to, and why each is there
wind current      the running generation, and how many packages it has
```
