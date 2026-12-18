# Escapement's shell prompt and colours, for every bash on the system
# (installed as /etc/bash/bashrc.d/escapement.bashrc; ~/.bashrc can change
# any of it). Crystal reads it too.
#
# The prompt is Titanium's: plain type, greys, and the one red used once,
# for root's #, so a shell that can change the system looks it:
#
#   stephen@talos ~/Documents $
#   root@talos /etc #            (the # in red)

# Colours only where the terminal has them (not a dumb terminal or a pipe).
if [[ -t 1 && ${TERM:-dumb} != dumb ]]; then
    # ls and grep in colour; dircolors' own table unless you have one
    if type -P dircolors >/dev/null; then
        if [[ -f ~/.dir_colors ]]; then
            eval "$(dircolors -b ~/.dir_colors)"
        else
            eval "$(dircolors -b)"
        fi
    fi
    alias ls='ls --color=auto'
    alias grep='grep --colour=auto'

    # user@host dimmed, the folder as it is, $ or a red #
    if [[ ${EUID} == 0 ]]; then
        PS1='\[\e[2m\]\u@\h\[\e[0m\] \w \[\e[1;31m\]#\[\e[0m\] '
    else
        PS1='\[\e[2m\]\u@\h\[\e[0m\] \w \$ '
    fi
else
    PS1='\u@\h \w \$ '
fi

# passwd on its own changes your own password, which on Escapement lives in
# config.star (each generation's /etc/shadow is written from it): plain
# passwd would come undone at the next switch. So it's wind password,
# which keeps it there and sets it now. passwd with anything after it
# (passwd -l guest) is the real one.
passwd() {
    if [[ $# -eq 0 ]]; then
        doas wind password
    else
        command passwd "$@"
    fi
}
