# Titanium starts when you log in on the first console. The other consoles
# (Ctrl+Alt+F2, F3) stay plain shells, for when something needs fixing
# outside the desktop. TITANIUM_NO_START=1 skips it.
if [ "$(tty)" = /dev/tty1 ] && [ -z "$WAYLAND_DISPLAY" ] && [ -z "$TITANIUM_NO_START" ] &&
	command -v titanium-session >/dev/null 2>&1; then
	exec titanium-session
fi
