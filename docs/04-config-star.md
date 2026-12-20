# 4. config.star

Everything about your system is in one file:

```
/etc/escapement/config.star
```

Your computer's name, the people who log in, the programs installed, the
desktop's settings, the services that run: all of it is written here, and
nothing else decides what the system is. To change the system, you change
this file and make a new **generation** from it (manual 6). The old
generation stays, so a change that goes wrong is undone by starting the
old one.

It's written in Starlark, a small language that reads much like a list
of settings. Manual 8 explains it from nothing; this manual only needs
you to know that `name(setting = value, …)` sets things, `#` starts a
note to yourself, and text goes in quotes.

## Changing it

```
doas jewel /etc/escapement/config.star
```

`doas` runs a command as root (manual 7), which you need to change the
system; `jewel` is the text editor (manual 13). It opens ready to type:
Ctrl+S saves, Ctrl+Q leaves, F1 shows every key. Saving also checks the
file, and marks any line that has a problem.

Then:

```
wind check          is it right? (a mistake is shown with its line number)
wind diff           what would change?
doas wind switch    make the new generation (it shows the changes and asks y or n)
```

The new generation starts the next time the computer does. Some settings
can also be changed with `wind set` without opening the file
(`doas wind set desktop.scale=1.5`), which is what Settings does for you.

## A whole config.star

This is the one the installer writes, with comments:

```python
# Escapement system config
# Written by the installer on 18 December 2026.

system(
    hostname = "framework",
    timezone = "Europe/London",
    keyboard = "gb",
    locale = "en_GB.UTF-8",
)

user("stephen",
    full_name = "Stephen MacDonald",
    groups = ["wheel", "audio", "video", "input", "seat"],
    password_hash = "$6$…",
)

storage(pool = "rpool", encrypted = True, swap = "32G")

power(saving = True, dim_after = "5m", lid = "sleep")

desktop(
    compositor = "river",
    plane = plane(row_width = 5, gap = 40, centre_focus = False),
    look = look(mode = "light", accent = "#E2231A"),
)

companion(enable = True, model = "companion-8b", loading = "on_demand",
          unload_after = "5m", diary = True)

packages("firefox", "vlc")
```

Every section is optional except `system(…)` and at least one `user(…)`;
one left out takes its defaults. Each of `system`, `storage`, `power`,
`network`, `desktop` and `companion` can appear only once.

## The sections

### system(…): the computer itself

| Setting | Default | What it is |
|---|---|---|
| `hostname` | (must be given) | The computer's name on the network: letters, digits and hyphens |
| `timezone` | `"UTC"` | Where you are, as a zone name: `"Europe/London"` |
| `keyboard` | `"us"` | The keyboard layout: `"gb"`, `"fr"`, `"de"`… Two or more, `"gb,ru"`, are switched between with Alt+Shift on the desktop; the text consoles use the first |
| `locale` | `"en_GB.UTF-8"` | Language and the way dates and numbers are written |
| `systemd_free` | `False` | `True` leaves out every package needing systemd's library or commands (about 400 of some 20,000), so there's no systemd code on the machine at all. Off, they come with what needs them, and no systemd ever runs either way (manual 5) |

### user(…): someone who logs in

One `user(…)` for each person. The name comes first, without `=`.

| Setting | Default | What it is |
|---|---|---|
| (first) | (must be given) | The name you log in with: `user("stephen", …)` |
| `full_name` | `""` | Your name, shown on the lock screen |
| `groups` | `[]` | What you're allowed: `wheel` lets you use doas; `seat` lets you use the desktop; `audio`, `video` and `input` the sound, screen brightness and input devices |
| `password_hash` | (must be given) | Your password, scrambled so it can't be read back. The installer writes it, and `passwd` (which runs `doas wind password`) changes it here and on the running system at once. `"!"` locks the account |
| `shell` | `"/bin/bash"` | The program you type commands into |
| `uid` | from 1000 | Your account's number. Leave it unless you remove or reorder users, then give each one its number so nobody's files change hands |

### storage(…): the disk

Written by the installer, describing what it made; changing them doesn't
change the disk.

| Setting | Default | What it is |
|---|---|---|
| `pool` | `"rpool"` | The ZFS pool's name |
| `encrypted` | `False` | Whether the installer encrypted it |
| `swap` | | The swap's size (a note, set when installing) |
| `caches` | `[]` | Places to download ready-built packages from before building them (manual 9): web addresses, or folders |
| `archive` | `""` | A folder, usually on an external drive, where every generation's packages and the config they were made from are kept, so any of them can be made again years later from it alone (manual 6) |

### power(…): battery and sleep

| Setting | Default | What it is |
|---|---|---|
| `lid` | `"sleep"` | What closing the lid does: `"sleep"`, `"hibernate"` (saves everything to disk and turns off, so even a flat battery loses nothing) or `"nothing"` |
| `lock_after` | `"10m"` | How long without use before the screen locks: `"5m"`, `"1h"`, at least a minute. `""` never locks by itself |
| `dim_after` | `"5m"` | How long without use before the screen dims to a third (a touch brings it back). `""` never dims. Machines without a backlight don't dim |
| `saving` | `True` | On battery, asks the processor and firmware to save power (on a Framework: the efficient cores, lower clocks, the "low-power" profile); plugged in, to balance it with speed. `False` leaves the kernel's own settings |

Times are written like `"30s"`, `"5m"`, `"1h"`, `"1h30m"`.

### network(…): getting online

Both Wi-Fi and wired networking are on unless this says otherwise.

| Setting | Default | What it is |
|---|---|---|
| `wifi` | `True` | Wi-Fi |
| `wired` | `True` | Network cables |
| `manager` | `"networkmanager"` | What runs the network. `"networkmanager"` handles Wi-Fi, cables and VPNs (Proton VPN needs it). `"iwd"` is a smaller setup, Wi-Fi and cables only |

### desktop(…): Titanium

| Setting | Default | What it is |
|---|---|---|
| `scale` | `"auto"` | How large everything is drawn: `1`, `1.25`, `1.5`, `2` … up to `4`. `"auto"` works it out from the screen |
| `plane` | see below | The plane's shape: `plane = plane(…)` |
| `look` | see below | `look = look(…)` |
| `compositor` | `"river"` | The program that puts windows on the screen; leave it |

`plane(…)`, written inside `desktop(…)`:

| Setting | Default | What it is |
|---|---|---|
| `row_width` | `5` | Cells new windows fill along a row before starting the next. The plane itself has no edge |
| `gap` | `40` | Space around windows, in points |
| `centre_focus` | `False` | Keep the focused window in the middle of the screen as you move |
| `ranks` | `[]` | Names for the rows, from the top: `["Escapement", "Writing"]`. `""` leaves one unnamed |
| `columns` | `[]` | Names for the columns, from the left: `["Code", "Docs"]` |

`look(…)`, written inside `desktop(…)`:

| Setting | Default | What it is |
|---|---|---|
| `mode` | `"light"` | `"light"` or `"dark"`. Programs that follow the desktop (Crystal, Scrape, GTK, Qt, Firefox) follow it |
| `accent` | `"#E2231A"` | Titanium's one colour: focus, the cursor, marks. Any `"#RRGGBB"`; programs that use an accent colour are told it too |
| `wallpaper` | `"movement"` | Under the plane: `"movement"` (a watch's works, running; see manual 2), `"plain"` (the grey), or a PNG or JPEG's path, `"~/Pictures/sea.jpg"`, which fills the screen |
| `motion` | `True` | Whether the movement runs. `False` leaves it still |

### companion(…): the creature

| Setting | Default | What it is |
|---|---|---|
| `enable` | `False` (the installer writes `True`) | Whether it lives on the desktop |
| `model` | `None` | Its voice: `"companion-3b"` (quick), `"companion-8b"` (natural), `"companion-14b"` (richest, needs a lot of memory), or `None` for a companion that doesn't talk |
| `loading` | `"on_demand"` | `"on_demand"` starts the voice when you talk and puts it away when you're quiet; `"always"` keeps it ready (quicker to answer, holds its memory) |
| `unload_after` | `"5m"` | How long a quiet voice stays loaded |
| `diary` | `True` | Whether it keeps its diary |

### packages(…): programs

```python
packages("firefox", "vlc", "proton-vpn-gtk-app")
```

The names of the packages to install. It can appear any number of
times, so you can group them with comments:

```python
# writing
packages("libreoffice-fresh", "hunspell-en_gb")

# listening
packages("strawberry")
```

Escapement's own essentials (the desktop, the init, the network, Crystal,
Scrape…) are always there and don't need listing. Manual 5 is about
finding names.

### use(…): optional features

Some packages built from source have optional features, called USE flags
(a word borrowed from Gentoo). Most packages come ready-built and have
none, so you'll rarely need this.

```python
use("wayland")                     # for every package that has it
use("vulkan", package = "mesa")    # for one package
use("-nls", package = "glibc")     # a minus turns one off
```

### service(…): programs that run all the time

```python
service("syncthing", ["syncthing", "serve"], user = "stephen", after = ["networkmanager"])
```

A service starts at boot and is restarted if it stops. Manual 7 has the
commands for seeing and controlling them.

| Setting | Default | What it is |
|---|---|---|
| (first) | (must be given) | Its name |
| (second), or `command` | (this or `unit`) | The command, as a list: `["program", "argument", …]`. One string, `"program argument"`, works too if no argument has a space in it |
| `unit` | (this or a command) | A package's own systemd service file, `"supergfxd.service"`, to make the service from: below |
| `user` | root | Whose account it runs as |
| `restart` | `"on-failure"` | When it's restarted: `"on-failure"` (only if it went wrong), `"always"` or `"no"` |
| `restart_delay` | `"1s"` | How long to wait first |
| `after` | `[]` | Services that must start before it |
| `env` | `{}` | Settings handed to it: `env = {"LANG": "en_GB.UTF-8"}` |

Packages from Arch (and Chaotic-AUR) usually come with a systemd service
file for their program and nothing else to start it. Name the file
instead of a command and wind writes the service from it:

```python
packages("ollama")
service("ollama", unit = "ollama.service")
```

The command, the account it runs as, its environment, its working
folder, its restart policy and the folders it asks for are all taken from
the file; anything set here (`user`, `restart`, `env`, …) wins. A program
that puts itself in the background (`Type=forking`) can't be watched this
way: the service says so when it starts, and the program's own
foreground option, in `command`, is the way. The script it writes is
`/etc/escapement/services/NAME`, and `systemctl cat NAME` shows the file
it came from (manual 7).

### timer(…): things run on a schedule

```python
timer("backup", "daily", "zfs snapshot rpool/home@daily", user = "root")
```

| Setting | What it is |
|---|---|
| (first) | Its name |
| (second) | When: `"hourly"`, `"daily"`, `"weekly"`, `"monthly"`, `"reboot"` (at each start), or a cron line, `"30 3 * * *"` (03:30 every day) |
| (third) | The command |
| `user` | Whose account it runs as (root if not given) |

## Mistakes

`wind check` and `wind switch` refuse a config with a mistake in it, and
say which line and what's wrong:

```
/etc/escapement/config.star:14: power: lock_after "30" isn't a time of a minute or more, like "10m"
```

Since a new generation is only made from a config that's right, and the
old generation stays either way, there's nothing you can break here that
can't be undone (manual 6).

## Other files beside it

Everything in `/etc/escapement/` travels with the config into every
generation: files config.star loads, a folder of your own recipes
(`/etc/escapement/recipes/`, manual 9), notes, anything. Two folders in it
are special:

- **`recipes/`**: your own recipes, which `wind` reads before the ones
  Escapement came with (manual 9).
- **`etc/`**: files for `/etc`. `/etc/escapement/etc/hosts` becomes
  `/etc/hosts`, and `/etc/escapement/etc/sysctl.d/99-mine.conf` sits in
  `/etc/sysctl.d` beside the packages' files. It's how a file in `/etc`
  that config.star has no setting for is changed for good (manual 12).
