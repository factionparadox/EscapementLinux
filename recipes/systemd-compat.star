# systemd-compat: systemd's commands, done Escapement's way, for packages
# from Arch and Chaotic-AUR that expect systemd (cmd/systemd-compat says
# what each command does here).
#
# Every package needing "systemd" needs this instead (tools/artix2star
# writes it so). It's only in a generation when one of those is: Escapement
# itself runs without it. Built from the source tree this recipe sits in,
# like the escapement package.
package(
    name = "systemd-compat",
    version = "dev",
    description = "systemd's commands (systemctl, journalctl, systemd-run, …) on lark-init, for packages that expect systemd",
    source = local(".."),
    deps = ["go"],
    needs = [
        # What a program needing systemd links against: libsystemd (Arch's,
        # cut down to the library alone, recipes/more/arch-core.star) and
        # libudev (Artix's).
        "systemd-libs",
        "libudev",
        # systemd-tmpfiles is etmpfiles under its other name.
        "etmpfiles",
    ],
    build = script("""
# No git stamp, as for the escapement package (recipes/escapement.star).
export GOFLAGS=-buildvcs=false
mkdir -p "$OUT/usr/bin"
CGO_ENABLED=0 go build -trimpath -ldflags='-s -w' -o "$OUT/usr/bin/systemd-compat" ./cmd/systemd-compat
# One program under each command's name: it acts on the name it's run as.
for n in systemctl journalctl systemd-run systemd-inhibit systemd-notify systemd-cat systemd-detect-virt systemd-escape systemd-tmpfiles systemd-sysusers; do
    ln -s systemd-compat "$OUT/usr/bin/$n"
done
"""),
)
