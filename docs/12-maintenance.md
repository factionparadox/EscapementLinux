# 12. Looking after the system: maintenance

Escapement needs less looking after than most systems: nothing changes
unless you change it, every change can be undone, and the disk checks
itself. What's left is this manual: how to change config.star safely,
what to do now and then, and what to do when something's wrong. It
assumes manuals 4 to 7.

## The one rule

**Change the system through `/etc/escapement`, never by editing files
elsewhere in `/etc`.** Each generation's `/etc` is built fresh from
`/etc/escapement`, so a hand edit anywhere else is gone at the next
switch, however carefully it was made.

Most things are a setting in config.star (manual 4). For a file
config.star has no setting for, put your own copy in
`/etc/escapement/etc/`, and every generation from the next has it in
`/etc`:

```
doas mkdir -p /etc/escapement/etc
doas cp /etc/hosts /etc/escapement/etc/hosts
doas jewel /etc/escapement/etc/hosts
doas wind switch
```

That works for a file the packages already have (yours takes its place)
and for a new one beside theirs (`/etc/escapement/etc/sysctl.d/99-mine.conf`
sits in `/etc/sysctl.d` with theirs). The few files wind writes from
config.star (the accounts, the hostname, the time zone) can't be replaced
this way: `wind switch` says so, and which setting to change instead.

Everything in `/etc/escapement` travels into every generation: config.star,
the files beside it, your recipes, your `etc/` folder, any notes you keep
there. So going back to a generation goes back to its `/etc/escapement`
too. What's kept apart from generations, and never goes back unless you
ask, is your home (`/home`), the system's state (`/var`: Wi-Fi networks,
logs, the companion's life) and the store of packages.

## Changing config.star

Every change goes the same way:

```
doas jewel /etc/escapement/config.star
wind check
wind diff
doas wind switch
```

1. **Edit it.** In Jewel (manual 13), Ctrl+S saves and Ctrl+Q leaves;
   saving checks it too, and marks a line with a problem. Keep the
   comments: a line starting `#` is for you, and a note saying *why*
   something's there ("# the printer at work needs this") saves
   wondering in a year.
2. **`wind check`** reads it and says whether it's right, and if not,
   which line is wrong and why (manual 4, "Mistakes"). Nothing changes.
3. **`wind diff`** shows what the next generation would change compared
   with the running one: packages added and removed, files changed.
   Nothing changes.
4. **`doas wind switch`** makes the new generation. It shows the same
   changes and asks **y** or **n**. It checks the file again itself, so a
   mistake can't get through even if you skip step 2.
5. **Restart** to use it.

Installing and removing programs has a command of its own that edits
config.star and switches in one go: `doas wind add NAME`, `doas wind
remove NAME` (manual 5).

Settings that Titanium's Settings has (the scale, the look, the plane,
power, the companion) can be changed there, or with one line:

```
doas wind set power.lock_after=15m desktop.scale=1.5
```

which changes just those values and leaves the rest of the file, comments
included, as it was.

### Passwords

Each generation's accounts come from config.star, passwords too, so
change yours with:

```
passwd
```

which on Escapement runs `doas wind password`: it asks for the new
password twice, keeps it (scrambled) in your `user(…)` line, and sets it
straight away. Someone else's: `doas wind password NAME`.

### Small steps

Make one change at a time and switch after each, rather than ten at once.
If something then goes wrong, you know which change did it, and going
back undoes only that.

## Now and then

**Every week or so: update.**

```
doas wind update
```

It lists what's newer and asks before making a generation (manual 5).
Restart afterwards. If something's wrong after an update, `doas wind
back` and restart, and you're where you were.

**Every month or so: tidy.**

```
wind list
doas wind forget 3
doas wind gc
```

`wind list` shows every generation. Keep the last few that worked, and
forget older ones: each forgotten generation's snapshots of `/var` and
`/home` go with it, which frees the space deleted files were still taking
(see below). Then `wind gc` removes packages no remaining generation
uses. Both ask first, and neither can touch the generation that's
running.

**Never: checking the disk.** Once a month the system reads every block
on the disk and checks it against its checksum (a ZFS *scrub*), in the
background. To see how the last one went:

```
zpool status
```

`errors: No known data errors` is what you want to read. Anything else
means the disk is failing: copy your files off it (below) and replace it.
`doas zpool scrub rpool` runs one now.

**Never: logs.** Each service's log is set aside when it passes 4 MB
(`/var/log/services/NAME.log.1` holds the one before), so logs can't
fill the disk.

## Space

```
zfs list -o name,used,avail
```

shows how much each part of the disk uses: `rpool/home` your files,
`rpool/store` the packages, `rpool/ROOT/gen-N` each generation (small:
they're mostly links into the store), `rpool/var` the system's state.

Deleting a large file doesn't always free its space at once: every
switch snapshots your home, and a snapshot keeps every file that was there
when it was taken. The space comes back when the last generation whose
snapshot holds the file is forgotten. To see what the snapshots hold:

```
zfs list -t snapshot -o name,used
```

## Getting things back

**A file you deleted, or changed and wish you hadn't**: every switch
snapshotted your home, and the snapshots can be read like folders:

```
ls /home/.zfs/snapshot/
ls /home/.zfs/snapshot/gen-12/stephen/Documents
cp /home/.zfs/snapshot/gen-12/stephen/Documents/plan.md ~/Documents/
```

(The `.zfs` folder doesn't show in `ls /home`; it's there when named.)
Things thrown out in Scrape are in Shells first (manual 3).

**The whole system as it was**: `doas wind back N`, restart (manual 6).
`--with-state` brings `/var` back too.

**One setting from an old config.star**: each generation carries the
`/etc/escapement` it was made from. To read generation 12's:

```
doas mount -t zfs -o ro,zfsutil rpool/ROOT/gen-12 /mnt
less /mnt/etc/escapement/config.star
doas umount /mnt
```

Copy what you need into the current one, then check, diff and switch as
usual.

## Keeping a copy off the machine

Generations protect against mistakes, not against the disk dying or the
laptop being lost. Keep a copy of two things somewhere else (a USB disk,
cloud storage):

- **The system**: set `storage(archive = …)` to a folder on the drive
  (manual 6) and every generation is kept there as it's made, packages
  and all. After a dead disk, the installer and `doas wind archive
  restore N` give you exactly that system back; only your files are
  missing.
- **Your files**: your home, or the folders in it that matter. Copy them
  in Scrape, or with `cp -a ~/Documents /run/media/…`.

## When something's wrong

| What you see | What to do |
|---|---|
| `wind check` or `wind switch` names a line | Fix that line; nothing has changed yet (manual 4, "Mistakes") |
| Something misbehaves after a switch or update | `doas wind back`, restart. Then change one thing at a time to find which did it |
| The desktop doesn't start | Ctrl+Alt+F2 for a text login, then `doas wind back` and `reboot` |
| The system doesn't start | Choose an earlier generation in the Chronograph (Esc, arrows, Enter). A generation that never finishes starting is given up on by itself: the next start is the one before (manual 6) |
| A service has stopped | `doas lark-init status`, then its log: `less /var/log/services/NAME.log` |
| The disk is full | `doas wind forget` old generations, then `doas wind gc` (see Space) |
| `zpool status` shows errors | Copy your files off and replace the disk |
| You've forgotten your password | See below |

### A forgotten password

Start from the Escapement USB stick, press Ctrl+Alt+F2 for a root shell,
and type, with your own login in place of `stephen`:

```
zpool import -f -N rpool
zfs load-key rpool
zfs list -r rpool/ROOT
```

(`zfs load-key` asks for the disk's passphrase; skip it if you didn't
encrypt the disk.) The list ends with the newest generation, say
`rpool/ROOT/gen-14`. Then:

```
mount -t zfs -o zfsutil rpool/ROOT/gen-14 /mnt
wind password --root /mnt stephen
umount /mnt
zpool export rpool
reboot
```

Take the stick out as it restarts. The new password works in that
generation and every one made after it. A written-down password in a
drawer saves all of this.
