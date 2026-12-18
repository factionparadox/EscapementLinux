# Crystal's readout: each new Crystal window opens with fastfetch, the
# skylark drawn as a picture through kitty's image protocol (fastfetch's
# escapement-image preset). Installed as /etc/bash/bashrc.d/crystal.bashrc,
# which Artix's /etc/bash/bashrc reads for every interactive shell.
#
# Only in Crystal (the crystal command sets CRYSTAL), and only once per
# window: shells started inside it don't repeat it.
#
# It also loads kitty's shell integration, which kitty.conf asks kitty
# not to inject (shell_integration no-rc) so that bash reads its own
# startup files normally; this is kitty's documented way to load it by
# hand.
if [[ -n ${CRYSTAL:-} && -n ${KITTY_INSTALLATION_DIR:-} && -r $KITTY_INSTALLATION_DIR/shell-integration/bash/kitty.bash ]]; then
    export KITTY_SHELL_INTEGRATION="enabled"
    builtin source "$KITTY_INSTALLATION_DIR/shell-integration/bash/kitty.bash"
fi

if [[ -n ${CRYSTAL:-} && -z ${CRYSTAL_READOUT:-} ]]; then
    export CRYSTAL_READOUT=1
    # The skylark on Crystal's own ground: graphite when the desktop is
    # dark (asked of the desktop portal, which Titanium serves), paper
    # otherwise.
    _skylark=/usr/share/escapement/brand/skylark-crystal.png
    if dbus-send --session --print-reply=literal --reply-timeout=300 \
        --dest=org.freedesktop.portal.Desktop /org/freedesktop/portal/desktop \
        org.freedesktop.portal.Settings.ReadOne \
        string:org.freedesktop.appearance string:color-scheme 2>/dev/null |
        grep -q 'uint32 1'; then
        _skylark=/usr/share/escapement/brand/skylark-crystal-dark.png
    fi
    # Once the picture is named on the command line, fastfetch no longer
    # takes its type from the preset (it would draw its own ASCII art), so
    # the type, and the preset's box and padding with it, are given here.
    command -v fastfetch >/dev/null && fastfetch -c escapement-image \
        --logo "$_skylark" --logo-type kitty-direct --logo-width 16 --logo-height 7 \
        --logo-padding-top 0 --logo-padding-left 1 --logo-padding-right 3
    unset _skylark
fi
