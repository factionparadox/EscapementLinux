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
    command -v fastfetch >/dev/null && fastfetch -c escapement-image
fi
