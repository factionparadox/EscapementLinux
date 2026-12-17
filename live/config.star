# The live image: what the Escapement USB stick boots into. Built with
#
#     wind iso
#
# It is an ordinary generation, made from this file the way an installed
# system is made from its own config.star. live = True makes it boot from
# the image with no pool, and puts the installer on the first console
# (ctrl+alt+F2 and F3 are root shells).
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

# The installer's screen: sway and foot to show it full screen, seatd to
# hand them the screen, mesa to draw, IBM Plex Mono to set it in, and
# Terminus for the console if there are no graphics.
packages("sway", "foot", "seatd", "mesa", "ttf-ibmplex-mono-nerd", "terminus-font")
