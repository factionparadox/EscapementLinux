# Escapement itself: sys, the init and the installer, plus these recipes.
#
# It is built from the source tree this recipe sits in (local("..") is the
# repository's top directory). Escapement's programs are Go and built
# static, so this package needs nothing at run time.
#
# essential: every generation includes it, listed in config.star or not,
# because the init, sys and the boot menu's restore step all live here.
package(
    name = "escapement",
    version = "dev",
    source = local(".."),
    deps = ["go"],
    essential = True,
    build = script("""
mkdir -p "$OUT/usr/bin" "$OUT/usr/share/escapement"
CGO_ENABLED=0 go build -trimpath -ldflags='-s -w' -o "$OUT/usr/bin/" ./cmd/sys ./cmd/escapement-init ./cmd/escapement-install
# The recipes travel with the system, so a running machine can build and
# switch generations without a copy of the repository.
cp -a recipes "$OUT/usr/share/escapement/recipes"
"""),
)
