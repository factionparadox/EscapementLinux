# 1. Installing Escapement

Escapement installs from a USB stick. The stick holds every package the
installed system needs, so installing needs no network at all; the
network is only for adding things afterwards.

## What you need

- A 64-bit Intel or AMD computer that starts the modern (UEFI) way. Any
  computer made since about 2012 does. Escapement is made on a Framework
  13 Pro, and that's what it's tested for first.
- 24 GB of free disk space at the least; much more is better, because old
  generations are kept (see manual 6).
- A USB stick of 8 GB or more. Everything on it will be erased.

## Making the stick

There are no ready-made images to download yet, so the image is built
from the source with `wind iso`, on any Linux machine with Go and git
installed (it needs root, for the sealed rooms packages are built in).
Go comes from your distribution: `sudo pacman -S go` on Arch and its
relatives, `sudo dnf install golang` on Fedora. Any Go from 1.21 on will
do; it fetches the version Escapement needs by itself.

```
git clone https://github.com/factionparadox/EscapementLinux
cd EscapementLinux
go build -o wind ./cmd/wind
sudo ./wind iso
```

That makes `escapement.iso` in the same folder. The first time, it
downloads a few gigabytes of packages and builds six itself: Escapement,
the kernel, OpenZFS and its kernel module, the Chronograph, and the
language files. The kernel takes longest, about half an hour on a
Framework 13 Pro and hours on a small machine. Everything is kept in
`/store`, so later builds take minutes.

Then write `escapement.iso` to the stick. **This erases the stick**; make
sure `/dev/sdX` really is the stick (`lsblk` lists disks with their
sizes) and not one of your disks.

```
sudo dd if=escapement.iso of=/dev/sdX bs=4M status=progress oflag=sync
```

On Windows, Rufus writes it: choose the ISO, and when it asks, choose
**DD image mode**.

## Starting from the stick

1. Put the stick in and turn the computer on, pressing the key that
   brings up its boot menu: **F12** on a Framework; Esc, F8, F9 or F11
   on others.
2. Choose the USB stick.

**Secure Boot**: Escapement's boot menu isn't signed yet, so a computer
with Secure Boot on won't start it. Turn Secure Boot off in the
firmware settings (on a Framework: F2 at power on, then Security). The
installer warns you if it's still on.

## Trying it first

The stick starts into Titanium, the desktop, with the installer open in
a window. Nothing is installed yet, and nothing on the computer changes
until you say so. So you can try Escapement before deciding: open
Crystal (Super+T), Scrape (Super+E), Settings (Super+,), search with
Super+Space, and talk to the companion in the corner (Super+C), whose
small voice is on the stick. Manual 2 has every key. If you close the
installer, **Install Escapement** in the search opens it again.

What you do here is forgotten when the computer restarts: changes are
kept in memory, never written to the stick or the computer's disk. On a computer whose graphics the stick can't drive, the
installer starts on its own, full screen, instead.

## The installer

The installer is a series of pages down the left. Every question that
can't be undone is answered with a single **y** or **n**: nothing is
written to any disk until you press **y** on the last page.

1. **Welcome** checks how the computer started. If it started the old
   (BIOS) way, it stops and says how to fix that.
2. **Language, time and keyboard**: three lists you can type into to
   search. Your keyboard layout takes effect at once, so the passwords
   you type later are typed the way they'll be at login.
3. **Network**: only for joining Wi-Fi so the new system remembers it.
   Skipped if a cable's plugged in. You can skip it: installing needs no
   network.
4. **Disk**: each disk and what's on it (Windows, another Linux, …).
   Press **enter** on a disk to say how Escapement goes on it:
   - **p** lets you choose the partitions, one at a time, and keeps
     every other partition exactly as it is:
     1. the partition for Escapement (20 GB or more). It is erased; it
        holds the system and your files.
     2. the partition it starts from. Choose your existing EFI partition
        (the small FAT one) to share it: the boot menu is added beside
        the other systems' boot files and nothing there is removed.
     3. swap: an existing swap partition, another partition, or none.
        A swap partition another system uses keeps working for it too,
        unless you encrypt.

     Before anything happens it lists every partition with **ERASE**,
     **share** or **keep** beside it, and waits for **y**. If another
     system mounts the partition you give Escapement (look in its
     `/etc/fstab`), remove that line first, or that system may stop at
     start-up looking for it.
   - **e** erases a whole disk for Escapement.
   - **b** installs *beside* what's there, using only free space (24 GB
     or more), and leaves Windows or anything else as it was. To make
     free space beside Windows, shrink its partition first in Windows'
     own Disk Management.
   - **s** makes the swap 4 GB instead of the size of your memory, if
     you'll never hibernate (see manual 7).
5. **Encryption**: a passphrase to encrypt everything (asked for each
   time the computer starts), or none. Encryption is strongly advised on
   a laptop. Forget the passphrase and nothing can be recovered.
6. **You**: your name, the name you log in with, your password, and the
   computer's name.
7. **Companion**: meet the creature that lives on the desktop (manual 2),
   and choose whether it talks: no voice, or a small, full or rich one. A
   voice is a language model that runs on your computer, never on the
   internet; the bigger ones need more memory, and the page shows how
   much. The small voice is on the stick; the others download, so with no
   internet the small one is installed now and yours is written into your
   config, ready to switch on once you're online.
8. **Your config.star**: the file your answers have made, part by part,
   in plain words, and the two commands that change it.
9. **Have a go**: a real line from that file for you to change (the
   desktop can be dark). It's checked just as Escapement checks your
   config, mistakes are explained, and what you write goes into your
   config.
10. **A little Go**: a real piece of Titanium (the function that decides
    how far the screen dims), read line by line, its comments explaining
    the parts of Go it uses.
11. **Go: have a go**: change that function's working line (half rather
    than a third, say) and run it. Go's own type checker checks it first,
    so a mistake gets Go's real message, with a hint; then it runs, and
    shows what your version does beside Titanium's. It can only compute:
    it can't reach the system, and a loop that never ends is stopped.
12. **Summary**: everything you chose. **y** installs; **n** goes back.

While it installs, **l** shows the log of every command it runs (never
your passwords). It takes a few minutes. When it's done, it asks to
restart; take the stick out when the screen goes dark.

The installer also looks at the hardware and adds what it needs to your
config: processor microcode, graphics drivers, sound firmware for
laptops, and on a Framework the fingerprint reader and light sensor.

## The first start

1. **The Chronograph**, the boot menu, shows for a moment, listing
   generation 1, then starts it. (Manual 6 is about what it's for.)
2. If you chose encryption, it asks for the passphrase.
3. Log in with your name and password. Titanium, the desktop, starts,
   and so does Crystal, the terminal.

Things to do next:

- Read manual 2, for the keys. **Super+Space** searches for anything.
- Open **Settings** (Super+,) for the screen's scale and the lock.
- Add your programs: `wind search` finds a name, `doas wind add NAME`
  installs it, and a restart starts it (manual 5).

## If something goes wrong

- **The computer doesn't offer the stick**: check it starts the UEFI way
  and Secure Boot is off.
- **The installer stops on a step**: it shows the step and the log.
  Nothing before the last page has touched a disk; after it, the disk
  may be half-made, and running the installer again starts it over.
- **Escapement doesn't start after installing**: in the Chronograph, an
  earlier generation can be chosen; with only one, start from the stick
  again and reinstall. If Windows is still there, it's untouched.
