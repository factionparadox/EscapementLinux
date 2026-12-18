# Titanium starts when you log in on the first console. The other consoles
# (Ctrl+Alt+F2, F3) stay plain shells, for when something needs fixing
# outside the desktop. TITANIUM_NO_START=1 skips it.
#
# On the live image with no graphics to draw on (no GPU driver for this
# machine), there's no desktop to start: the installer runs on the console
# instead (escapement-live).
if [ "$(tty)" = /dev/tty1 ] && [ -z "$WAYLAND_DISPLAY" ] && [ -z "$TITANIUM_NO_START" ]; then
	if grep -qx 'live=yes' /etc/escapement/rc.conf 2>/dev/null && ! ls /dev/dri/card* >/dev/null 2>&1; then
		exec doas escapement-live
	fi
	if command -v titanium-session >/dev/null 2>&1; then
		exec titanium-session
	fi
fi
