# 7. The running system

## Being root: doas

Some things change the whole system, and only root (the system's
administrator account) may do them. You become root for one command by
putting `doas` in front of it, and typing your own password:

```
doas wind switch
```

People in the `wheel` group may use doas (the installer puts you in it).
It remembers your password for a few minutes, so a run of commands only
asks once. Escapement uses doas rather than the more common sudo because
it's far smaller, so there's less to go wrong.

## Services: lark-init

`lark-init` is the first program that runs when the computer starts, and
it starts everything else: it mounts the disks, starts the services (the
programs that run all the time in the background, like the network), and
puts the login prompts up. Then it watches the services, and starts any
that stop.

```
doas lark-init status          every service, and whether it's running
doas lark-init restart NAME    stop a service and start it again
doas lark-init stop NAME       stop it (it stays stopped until started)
doas lark-init start NAME
```

The services on a normal system:

| Service | What it does |
|---|---|
| `dbus` | Lets programs talk to each other and to the system |
| `iwd` | Drives the Wi-Fi card |
| `networkmanager` | Gets you online: Wi-Fi, cables, VPNs |
| `seatd` | Lets your desktop use the screen, keyboard and mouse without being root |

and any you add with `service(…)` in your config (manual 4).

A service that keeps crashing (five times in a minute) is given up on
rather than restarted forever; `doas lark-init status` shows it, and its log
says why.

A program from Arch's repositories usually comes with a systemd service
file. `service("NAME", unit = "NAME.service")` in config.star makes a
lark-init service from it (manual 4).

### systemd's commands

Escapement has no systemd, but programs from Arch and Chaotic-AUR may
call its commands. When one of them needs systemd, `systemd-compat`
comes with it and answers them on lark-init:

| Command | Here |
|---|---|
| `systemctl start/stop/restart/status NAME` | lark-init's service of that name (`NetworkManager.service` is `networkmanager`) |
| `systemctl enable/disable NAME` | Says where that's done: config.star's `service(…)`. Succeeds, so installers carry on |
| `systemctl suspend/hibernate/reboot/poweroff` | The same as the desktop's Sleep, Hibernate, Restart and Shut down |
| `systemctl cat NAME` | The package's service file |
| `journalctl -u NAME` (`-f`, `-n 50`) | `/var/log/services/NAME.log`; `-k` is the kernel's messages |
| `systemd-run COMMAND` | Runs it (no transient units); timers are refused, being config.star's |
| `systemd-inhibit COMMAND` | Runs it (there are no inhibitor locks) |
| `systemd-detect-virt` | Whether this is a virtual machine or container, and which |
| `systemd-notify`, `systemd-cat`, `systemd-escape` | What they'd do, as far as it means anything here |
| `systemd-tmpfiles` | Artix's `etmpfiles`, the same program alone |

Anything else systemd does, they say they can't, on standard error.
With `system(systemd_free = True)`, none of this is ever installed
(manual 5).

### Folders made at boot

Packages say which folders their programs need (`/var/lib/NAME`,
`/run/NAME`) in `tmpfiles.d` files. The init makes them at every boot,
before any service starts, with `etmpfiles` (systemd-tmpfiles on its
own). Nothing in `/etc`, `/usr` or `/boot` is touched: those are the
generation's. Anything it couldn't make is listed in
`/var/log/tmpfiles.log`.

`reboot`, `poweroff` and `halt` do what they say, stopping the services
in turn first.

## Logs

Each service writes to its own log:

```
/var/log/services/NAME.log
```

`less /var/log/services/networkmanager.log` reads one (q leaves; G jumps
to the end, where the newest lines are). A log past 4 MB is moved to
`NAME.log.1`, replacing the one before, and started again. Titanium's own log is
`~/.local/state/titanium/log`.

## The network

NetworkManager gets you online. Wi-Fi networks you join are remembered.

```
nmtui          menus in the terminal: join Wi-Fi, edit connections
nmcli device wifi list
nmcli device wifi connect "Network name" --ask
```

The bar shows what you're connected to, and "· VPN" while a VPN's on.

## Sound

Sound runs through PipeWire, started with your desktop. The volume keys
work; so does:

```
wpctl status             every output and input, and which is used
wpctl set-volume @DEFAULT_AUDIO_SINK@ 50%
```

## Sleep and hibernation

- **Sleep** keeps everything in memory, using a little battery: Super+Z,
  Sleep in Controls (Super+B), or closing the lid.
- **Hibernation** saves everything to the disk and turns off, so nothing
  is lost even if the battery runs flat: Super+Shift+Z, Hibernate in
  Controls (Super+B), or `power(lid = "hibernate")` for the lid. It needs
  swap as big as your memory, which the installer makes unless you chose
  the small swap. When the machine starts again, the boot image finds
  the saved memory in swap before anything else touches the disk, and
  you're back at the lock screen with everything as it was. (Encrypted
  swap asks for its passphrase first.) With no swap, there'd be nothing
  to come back from, so Escapement won't hibernate: Hibernate isn't
  offered, and a lid set to hibernate sleeps instead.

The screen locks first either way.

## Battery

With `power(saving = True)`, the default, lark-init watches the charger.
On battery it asks the processor to favour its efficient cores and low
clocks, and the firmware for its low-power profile (fans and power limits
too, on a Framework); plugged in, it asks both to balance power with
speed. It only uses what the machine offers, so on a machine without
these it does nothing. To see what's in use now:

```
cat /sys/firmware/acpi/platform_profile
cat /sys/devices/system/cpu/cpu0/cpufreq/energy_performance_preference
```

Controls (Super+B, manual 2) has a switch for it, which holds until
the next boot; config.star says what each boot starts with.

The screen dims after `power(dim_after = …)`, five minutes unless
changed, and locks after `lock_after`.

## Where things live

| Where | What's there | Belongs to |
|---|---|---|
| `/home/you` | Your files | You; never touched by generations |
| `/etc/escapement/config.star` | Your system's description (manual 4) | You, through doas |
| `/etc/escapement/recipes/` | Your own recipes (manual 9) | You |
| `/etc/escapement/etc/` | Your own files for `/etc` (manual 12) | You |
| `/etc` | The rest of the system's settings | The generation: written from `/etc/escapement`, so changes made here by hand are gone at the next switch |
| `/usr` | The programs, as links into the store | The generation |
| `/store` | Every package, each in its own read-only folder | wind |
| `/var` | The system's state: logs, services' data | The system; snapshotted with each generation |
| `/usr/share/escapement/src` | Escapement's own source, recipes included | The generation |
| `/usr/share/doc/escapement` | These manuals | The generation |

The one rule worth remembering: **to change the system, change
`/etc/escapement`**: config.star, or your own copy of a file in its
`etc/` folder. Anything changed by hand elsewhere in `/etc`, or in
`/usr`, is replaced at the next switch (manual 12).

## When something goes wrong

- **A program misbehaves after a switch**: go back (manual 6):
  `doas wind back`, restart.
- **The desktop won't start**: Ctrl+Alt+F2 gives a text login. From there,
  `doas wind back` and `reboot`.
- **The system won't start at all**: in the Chronograph, choose an earlier
  generation (Esc, arrows, Enter). If it got far enough to fail while
  starting, the init offers an emergency shell, where `wind back` works.
- **A service has stopped**: `doas lark-init status`, then its log in
  `/var/log/services/`.
