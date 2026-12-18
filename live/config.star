# The live image: what the Escapement USB stick boots into. Built with
#
#     wind iso
#
# It is an ordinary generation, made from this file the way an installed
# system is made from its own config.star. live = True makes it boot from
# the image with no pool.
#
# It starts into Titanium, the desktop, as "live", with the installer open
# in a window: so you can try Escapement (Crystal, Scrape, Settings, the
# companion and its voice) before deciding, and install when you're ready
# ("Install Escapement" in the search opens it again). Ctrl+Alt+F2 and F3
# are root shells, for when something needs fixing. A machine with no
# graphics runs the installer on the console instead.
#
# Everything the installer installs by default comes with it, in its
# /store, so installing needs no network: the installer copies packages
# from there (wind install --seed /store) and only downloads what isn't.

system(
    hostname = "escapement",
    timezone = "Europe/London",
    keyboard = "gb",
    locale = "en_GB.UTF-8",
    live = True,
)

# Escapement itself, and the base every generation has (the kernel, ZFS,
# the boot menu and the tools the installer runs), come with it whatever
# is listed here. dracut's live module needs these to find and mount the
# image.
packages("device-mapper", "squashfs-tools")

# The person trying it: no password (the account is locked, and the first
# console logs it in by itself), and doas without asking, since there's
# no password to ask for. The screen never locks, for the same reason.
user("live", password_hash = "!", groups = ["wheel", "seat", "audio", "video", "input"])
power(lock_after = "", dim_after = "")

# The companion, with the smallest voice, which also rides along for the
# installer to copy if it's chosen there, so it works with no network.
companion(enable = True, model = "companion-3b")

# Terminus for the installer on the console, if there are no graphics;
# mesa to draw where there are.
packages("mesa", "terminus-font")

# What the installer adds for the hardware it finds (internal/install,
# hardware.go) rides along in the image's store, outside the live system,
# so installing on any of these machines needs no network either. Keep
# this list and hardware.go in step: a test checks they agree.
carry(
    "intel-ucode", "amd-ucode",                 # processor microcode
    "vulkan-intel", "intel-media-driver",       # Intel graphics
    "vulkan-radeon",                            # AMD graphics
    "sof-firmware", "alsa-ucm-conf",            # laptop sound
    "fprintd", "iio-sensor-proxy",              # Framework laptops
)
