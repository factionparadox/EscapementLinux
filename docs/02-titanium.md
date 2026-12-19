# 2. Titanium, the desktop

Titanium is Escapement's desktop, and its only one. It's built around a
few ideas:

- **One plane.** Windows sit on a single big grid, the plane, which
  slides under the screen like a sheet of paper. There are no separate
  workspaces to lose things in; everything is somewhere on the plane,
  and the minimap in the corner shows where.
- **Windows don't overlap**, unless you ask one to float.
- **The keyboard first.** Everything can be done with keys, and most
  things with the mouse too.
- **One red.** The interface is titanium greys; red is kept for where the
  keyboard is (the focused window's title bar, the row you're on).

The **Super** key is the one with the Windows logo (or ⌘) on it.

## The plane

The plane has no edge: it goes on to the right and down as far as you
take it. The screen shows two cells side by side. New windows open in the
first free cell after the one you're in, along the row, and on to the
next row after the first 5 cells (see `plane(row_width = …)` in manual 4,
or Settings). That's only where new windows *fill*: carry a window right
with Super+Shift+Right and the row grows to hold it, and new windows
opened from out there stay along that row.

Cells are named like a spreadsheet's: columns are letters (A, B, … Z,
AA), rows numbers, so A1 is the top left.

**Ranks and columns.** Give the rows and columns names and they become
places for your ideas: a rank for each project, a column for each part
of it. In config.star:

```python
plane = plane(
    ranks = ["Escapement", "Writing", "Russian"],
    columns = ["Code", "Docs", "Build"],
),
```

Then the bar says *Escapement · Docs* rather than B1, the overview puts
the names in its margins, and Search everything finds them: type "writ"
and Enter goes to the Writing rank. A name left as `""` stays a number or
letter. This is the plane's answer to workspaces: nothing is hidden on
another desktop, everything is in one place you can see the whole of
with Super+Tab.

The **bar** along the top shows where you are, the focused window's
title, the network, the date and time, and the companion. The
**minimap** in the bottom right shows the part of the plane around you:
a cell with a window is labelled with its app, the red one is where you
are, and a short red mark at an edge says the plane goes on that way.

| Keys | What they do |
|---|---|
| Super+arrows | Move to the window that way |
| Super+Shift+arrows | Take the focused window a cell that way (it swaps with whatever's there) |
| Super+1 … 9 | Go to rank (row) 1 … 9. An empty one too: new windows then open there |
| Super+Shift+1 … 9 | Take the focused window to that rank |
| Super+Alt+1 … 9 | Go to column 1 … 9 (A … I), staying in your rank |
| Super+Tab | The overview: the whole plane at once. Arrows choose, Enter goes, Tab steps through windows, Esc closes; or click |
| Super+R | Make the window two cells wide (the whole screen), or one again |
| Super+F | Fullscreen, and back. Videos ask for it themselves |
| Super+Shift+Space | Float the window over the plane, or put it back |
| Super+drag | Move a window (it starts floating) |
| Super+right-drag | Resize a window (it starts floating) |
| Super+Q | Close the window (it may ask to save first) |
| click | Focus a window |

**Floating windows** sit over the plane at a place on the screen, and
stay there while the plane slides underneath. Dialogs (a "Save as" box,
a file picker) always float, over the window they belong to. Super+arrows
from a floating window go back to the plane.

## The wallpaper

Under the plane lies a watch's movement, drawn as a technical plan in
Titanium's greys: the barrel, the train of wheels, the escapement and
the balance, held by striped bridges and set with ruby jewels. It runs.
The balance swings once a second and its hairspring breathes; on each
beat the pallet fork flicks, the escape wheel steps half a tooth and the
fourth wheel moves on a second, as in a regulator clock. The fourth
wheel goes round once a minute, the third once every eight.

The movement lies deeper than the windows: it slides a third as far as
the plane, so moving down a rank or along a row pans across the works.
Dark mode draws it in the dark greys.

It's careful with the battery:

| | |
|---|---|
| Plugged in | 30 frames a second |
| On battery | 20 frames a second |
| Power saving on | It ticks: one frame a second, the balance caught at each end of its swing |
| Out of sight | It stops: under windows, under a fullscreen window or the overview, behind the lock, and when the machine's been left for `dim_after` |

Only the parts that moved are drawn again, and only where they can be
seen: with windows open, a frame costs just the gaps between them.

In Settings (Screen), **Wallpaper** chooses the movement or the plain
grey, and **Movement runs** stops it, leaving it still. A picture of your
own goes in config.star, and fills the screen:

```python
desktop(look = look(wallpaper = "~/Pictures/sea.jpg"))
```

## Controls

The block at the bar's left end shows the battery, the network (Wi-Fi's
bars, or a socket for a cable) and the power symbol. Click it, or press
**Super+B**, and Controls drop from it:

- **The battery**: its charge, and how long it has left (or how long to
  full, charging). **Power saving** switches lark-init's power saving
  (manual 7) on or off until you restart; `power(saving = …)` in
  config.star is what it starts as.
- **Wi-Fi**: on or off, and the networks in range, the strongest first.
  Choose one to join it. A new network with a lock asks for its
  passphrase there and then (it shows as squares, never the letters);
  NetworkManager keeps it, so next time it's marked *Saved* and joins
  straight away. Choosing the connected one asks whether to leave it.
- **Brightness** and **Volume**: Left and Right in steps of 5, or click
  along the meter. Enter on Volume mutes it.
- **Lock**, **Sleep**, **Hibernate**, **Restart**, **Shut down**.
  Restart and Shut down ask first: Y or N. Hibernate is there when the
  machine can come back from it (manual 7).

Up and Down go through them, Enter or Space uses one, Esc closes.
Restart and Shut down go to lark-init the same tidy way `doas reboot`
does: services stopped in order, disks synced.

## Starting things

| Keys | What they start |
|---|---|
| Super+Space | **Search**: type to find an app to open, a window to go to, or Settings. Enter opens the highlighted one |
| Super+T, Super+Return | Crystal, the terminal |
| Super+E | Scrape, the file manager (manual 3) |
| Super+W | Firefox |
| Super+D | Discord (or Vesktop) |
| Super+V | VLC |
| Super+A | ani-cli, in Crystal |
| Super+P | Proton VPN |
| Super+, | Settings |
| Super+C | The companion |

If an app isn't installed, a notification says so, with the package name
to add (manual 5).

## The session

| Keys | What they do |
|---|---|
| Super+X, Super+L | Lock the screen |
| Super+Z | Lock, and sleep |
| Super+Shift+Z | Lock, and hibernate: everything is saved to swap and the machine turns off, coming back exactly as it was |
| Super+B | Controls: battery, Wi-Fi, brightness, volume, power |
| Super+Shift+S | Screenshot: drag over a part of the screen. It's saved in Pictures/Screenshots and copied, ready to paste; clicking the notification opens it in swappy, if installed, to draw on |
| Super+N | Dismiss the newest notification |
| Super+Shift+Esc | Log out |
| Alt+Shift | The next keyboard layout, if you have two (`keyboard = "gb,ru"`, manual 4) |
| Volume, mute, microphone, brightness keys | As marked on the keyboard |
| Ctrl+Alt+F2, F3 | Plain text consoles, with a login prompt, if the desktop ever stops answering. Ctrl+Alt+F1 comes back |

Closing the lid locks the screen, then sleeps (or whatever
`power(lid = …)` says).

## Notifications

Programs' notifications appear under the bar on the right. Ordinary ones
go after six seconds; urgent ones (marked with a red edge) stay until
you dismiss them. Clicking one does what it offers (opens the message,
say); Super+N dismisses the newest.

## The lock screen

Locked, only the lock screen shows, with the time and the companion.
Type your password and press Enter. Left alone for 5 minutes the screen
dims to a third; any key or movement brings it back. After 10 minutes it
locks. Settings, or `power(dim_after = …, lock_after = …)`, changes both.

## Settings

**Super+,** opens Settings: the screen's scale, look (light or dark) and
wallpaper,
the plane (cells in a row, the space between them, keeping the focused
window centred), power (dimming, locking, what the lid does, saving power
on battery), and the companion.

Dark turns Titanium's greys over, and everything that follows the desktop
goes dark with it at once: Crystal, Scrape, the lock screen, and most
programs (GTK and Qt ones, Firefox). Titanium tells them through the
freedesktop "appearance" setting, the same way GNOME and KDE do.

### Other people's programs

Programs that aren't Titanium's own are dressed in Titanium too, from the
same palette the desktop is drawn with, so a window reads as part of the
plane rather than a visitor from GNOME:

- **GTK 3 and GTK 4** programs use the Titanium theme: buttons are keys
  (a face with a darker lower edge, pressed in dark when on), switches
  are slide switches with a square ridged knob, progress is a meter of
  segments, corners are square. Red only marks where the keyboard is (the
  focus, the chosen row in a sidebar or menu, the open tab) and the one
  thing to do (a Save, say).
- **libadwaita** programs (most new GNOME apps) take no theme, but read
  your own `~/.config/gtk-4.0/gtk.css`: Titanium writes one that loads
  Titanium's colours and widgets, and keeps it up to date. Delete its
  first lines and write your own, and it's left alone.
- **Qt** programs use Titanium's colours, icons and typeface through
  qt6ct (`~/.config/qt6ct/qt6ct.conf`, kept the same way).
- **Icons**: Titanium's own, flat and Swiss, for folders, devices, file
  types and the small symbolic ones programs draw their buttons with;
  Adwaita's for anything it doesn't draw; a titanium tile with the app's
  initials for any app it has no icon for.
- **Cursors**: Titanium's, in ink with a paper edge, red only for what
  matters (the spinner while you wait, the bar across what you can't
  do), drawn at every size a scaled screen wants.

Header bars get only a close button: there's nothing to minimise to on
the plane, and a window's size is its cell. Programs that ask the window
manager to draw their title bar get Titanium's instead.

Arrows choose, Left and Right change, Tab moves between sections, Esc
closes; or click. A change is used straight away and lasts until you log
out. To keep it, press **G** (Make generation): it writes the change into
your config and makes a new generation, in a Crystal window that asks for
your password and then asks y or n. (Manual 6 explains generations; the
point is that your settings live in one file, and every change to it is
kept and can be undone.) A few settings say "next generation": those only
change when the new generation starts.

## The companion

The companion is a creature that lives in the corner of the bar and the
minimap. It hatches the first time you log in, and grows from how the
computer is used: time spent writing, gaming, late nights, trying new
generations, music, going back to old ones. There are 38 forms it can
grow into, some rare. It keeps a diary, says something now and then, and
never dies; going back to an earlier generation doesn't make it younger.

**Super+C** opens its panel: its form, age and mood, its diary, and, if
it has a voice, a place to talk to it. Type and press Enter. Its voice is
a language model running on your own computer (chosen when installing,
or `companion(model = …)`), started when you talk and put away when
you're quiet; nothing you say leaves the machine, and nothing else on it
can listen in: the voice answers only Titanium. The first reply after a
quiet spell takes a few seconds longer, while the voice wakes up.

Turn it off in Settings or with `companion(enable = False)`; it keeps its
life for when it's back.

## Scale

On a high-resolution screen everything is drawn larger so it's
comfortable to read. Titanium works out the scale from the screen's size
and resolution (2 on a Framework 13 Pro). Settings or
`desktop(scale = 1.5)` sets it yourself.
