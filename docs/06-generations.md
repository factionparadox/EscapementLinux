# 6. Generations

A **generation** is one complete version of your system: every program,
every setting, built from your config.star as it was at that moment. The
generations are numbered: the installer makes generation 1, and every
`wind switch` makes the next.

The point of them is that nothing is ever changed in place. A new
generation is built beside the running one, and only takes over at the
next start; the old one stays exactly as it was. So if a change breaks
something (an update to the graphics driver, a setting that stops the
desktop starting), you start the generation before it, and you're back
where you were, whole.

Your own files (your home folder) aren't part of a generation: they're
the same whichever generation is running. Going back a generation never
loses your work.

## Making one

```
wind diff            what would change, without changing anything
doas wind switch     build the next generation
```

`wind switch` shows the changes (packages added and removed, settings
changed) and asks **y** or **n**. Then it:

1. checks your config, and stops if anything's wrong;
2. downloads and installs any packages it needs into the store;
3. makes a new boot environment (a copy-on-write copy, so it takes almost
   no space) and writes the generation's files into it;
4. takes a snapshot of your system's state (`/var`) and your home, labelled
   with the generation's number, so you can see later what they were;
5. marks it as the one to start next.

If anything fails on the way, the half-made generation is removed, and the
computer starts what it did before.

**Restart** to start the new generation. Until then, the old one goes on
running: nothing changes under your feet while you work.

## Looking at them

```
wind list
```

lists every generation: its number, when it was made, and a line saying
what changed. **●** marks the one running, **→** the one that starts next.
Each generation remembers which one it was made from, so the list shows
the system's history, branches and all.

```
wind current
```

says which is running and how many packages it has.

## Going back

```
doas wind back        start the previous generation next time
doas wind back 12     start generation 12 next time
```

Then restart. Going back doesn't delete anything: the later generations
are still there, and `doas wind back 14` goes forward again.

Your system's state (`/var`: logs, the services' data) normally stays as
it is now. To bring that back as it was too:

```
doas wind back 12 --with-state
```

Today's `/var` isn't deleted even then; it's put aside in
`rpool/retired/`. Your home is never rolled back by `wind back`.

## A generation on trial

A new generation starts **on trial**. When it starts, the Chronograph
marks it as starting, and the init clears the mark once everything's up.
If the generation never gets that far (it crashes while starting, say),
the next start finds the mark still there, says so, and starts the
generation it was made from instead. So a bad generation costs you one
restart, not an evening. It's still there to try again with `wind back N`.

## The Chronograph

The Chronograph is the boot menu: the first thing on screen when the
computer starts. It lists the generations, each with its number, date and
summary, and after a moment starts the default one.

To choose another, press **Esc** while it counts down, then the arrows
and **Enter**. Its other keys are listed along its foot. Choosing one
there starts it this once; `wind back` changes which starts every time.

If you chose encryption when installing, it asks for your passphrase
first.

## Tidying up

Generations take little space, since they share every file they have in
common, but packages no generation uses still sit in the store.

```
doas wind forget 3     delete generation 3 for good (not the running one)
doas wind gc           remove packages no generation uses any more
```

Both ask **y** or **n** first.

## Keeping them for good: the archive

Every generation is fixed by what it was made from: config.star, the
recipes beside it, and the recipes Escapement came with. Each recipe names
its package exactly (a version and a fingerprint), and Artix and Arch keep
every version they've ever published, so a generation made today can be
made again in years: the same packages, byte for byte.

What a recipe can't fix is the internet. Chaotic-AUR keeps only its
newest builds, and projects take old downloads down. NixOS and Guix
answer that with servers that keep everything they've ever built.
Escapement's answer is the **archive**, kept where you choose:

```python
storage(pool = "rpool", encrypted = True, swap = "32G",
        archive = "/run/media/stephen/Backup/escapement")
```

From then on, `wind switch` keeps each new generation in it: every
package the generation uses (packed once, with its fingerprint), and
what it was made from (config.star, the recipes, everything kept beside
them). It's also the first place wind looks for a package, before
downloading or building anything.

If the drive isn't plugged in, `wind switch` says so and carries on;
plug it in later and

```
doas wind archive              add whatever it's missing
wind archive list              the generations it can make again
```

To make a generation again, on this machine or a new one (after a dead
disk, say: install, plug the drive in):

```
doas wind archive restore 12 --from /run/media/stephen/Backup/escapement
```

It shows what it will put back, asks **y** or **n**, puts generation 12's
config.star and recipes in `/etc/escapement` (what was there is kept in a
hidden folder beside them, `.before-restore-…`), and makes a new
generation from them with the recipes Escapement shipped with then. Every
package comes from the drive; nothing needs downloading. Restart, and
it's generation 12 again.

A damaged file on the drive is noticed by its fingerprint and not used:
the package is downloaded or built from its recipe instead.

## How it works

The disk is one ZFS pool, `rpool`. ZFS can make an instant copy of a
dataset that only stores what changes afterwards, and that's what
generations are made of:

| Dataset | What it is |
|---|---|
| `rpool/ROOT/gen-N` | Generation N: its `/etc`, its `/usr` (links into the store), everything that makes it that generation |
| `rpool/store` | `/store`: every package, each in its own read-only folder, shared by all generations |
| `rpool/var` | `/var`, the system's state, snapshotted as `@gen-N` with each generation |
| `rpool/home` | Your home, snapshotted as `@gen-N` too |
| `rpool/retired/…` | State put aside by `wind back --with-state` |

The pool's `bootfs` setting says which generation starts; `wind switch`
and `wind back` change it, and the Chronograph reads it.
