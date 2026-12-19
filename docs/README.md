# The Escapement manuals

These are the manuals for Escapement: how to put it on a computer, how to
use it, how to change it, and how it's made. They come with the system,
so they're there without a network: type `manual` in Crystal to see the
list, and `manual config` (or any word from a title) to read one. In the
source they're the `docs/` folder.

Read them in order if you're new; each assumes only the ones before it.
Manual 12, on looking after the system, is worth reading after 7.

| | Manual | What's in it |
|---|---|---|
| 1 | [Installing Escapement](01-installing.md) | Making the USB stick, the installer's pages, the first boot |
| 2 | [Titanium, the desktop](02-titanium.md) | The plane, every key, search, notifications, the lock screen, Settings, the companion |
| 3 | [Scrape, the file manager](03-scrape.md) | Nests, eggs, clutches and Shells; every key |
| 4 | [config.star](04-config-star.md) | The file that says what your system is: every setting, what it does, its default |
| 5 | [Installing software](05-installing-software.md) | Finding a package, adding it, taking it away, and where packages come from |
| 6 | [Generations](06-generations.md) | How changes are made safely, going back, the Chronograph |
| 7 | [The running system](07-the-system.md) | The init and services, logs, root, the network, sound, sleep, where files live |
| 8 | [Reading Starlark](08-reading-starlark.md) | The language config.star and the recipes are written in, from nothing |
| 9 | [Recipes](09-recipes.md) | How a package is described, and writing one (or having aur2star write it) |
| 10 | [Reading Go](10-reading-go.md) | The language everything that runs is written in, from nothing, using Escapement's own code |
| 11 | [A map of the code](11-the-code.md) | Every folder and file in the source, and what happens when, from power on to the desktop |
| 12 | [Looking after the system](12-maintenance.md) | Changing config.star safely, files in /etc, passwords, updating and tidying, space, getting things back, when something's wrong |
| 13 | [Jewel, the text editor](13-jewel.md) | Neovim's way of editing, taught from the start: modes, operators and motions, panes, the palette, search and replace, the checks on saving, gopls |
| 14 | [What's in it](14-whats-in-it.md) | Every part of Escapement and its state, every key, wind, the package store, the init and the installer, in one place |

## Words Escapement uses

Escapement is named after the part of a mechanical watch that lets its
energy out one tick at a time, so a lot of its names come from watches,
and some from the skylark that's its mascot.

- **Generation**: one complete version of your system. Every change makes
  a new one; the old ones stay, and you can start any of them.
- **The Chronograph**: the boot menu, which lists the generations.
- **wind**: the program that builds generations and installs packages
  (you wind a watch to give it power).
- **lark-init**: the first program that runs at boot (the lark is the
  first bird up).
- **Titanium**: the desktop.
- **Jewel**: the text editor (a watch's jewels are the small, hard
  bearings its parts turn on).
- **Crystal**: the terminal (a watch's crystal is the glass you read it
  through).
- **Scrape**: the file manager (a lark's nest is a scrape in the ground).
- **The plane**: Titanium's one big grid that windows sit on.
- **The store**: `/store`, where every installed package lives, read-only.
- **A recipe**: a short file saying where a package comes from and how to
  install it.
