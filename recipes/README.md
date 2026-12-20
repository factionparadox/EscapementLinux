# Recipes

Each `.star` file declares packages with `package(…)`. `wind` reads every
`.star` file under `/etc/escapement/recipes` (yours, which win) and
`/usr/share/escapement/src/recipes` (these, shipped with the system), folders
included, except anything in a `pending/` folder.

| Where             | What                                                          |
| ----------------- | ------------------------------------------------------------- |
| `artix/`          | every Artix package, as prebuilt binaries (`tools/artix2star`) |
| `more/`           | ready-built packages from beyond Artix: Arch's core, extra and multilib, and Chaotic-AUR (`tools/artix2star`); fallbacks |
| `systemd-compat.star` | systemd's commands on lark-init, for packages needing systemd |
| `aur/`            | packages from the AUR, PKGBUILDs unchanged (`tools/aur2star`) |
| `escapement.star` | Escapement itself, and the base every generation gets         |
| `go.star`         | Go, from its official binary release                          |
| `zfs.star`        | OpenZFS's programs and kernel module, built from source       |

## Artix

    go run ./tools/artix2star

reads Artix's system, world, galaxy and lib32 indexes and writes one file
per repository. Each package downloads from an Artix mirror, or from
Artix's archive once the mirrors have moved on, so an old generation can
always be rebuilt. `artix/REPORT.md` lists dependencies nothing provides,
which virtual names went to which package, and the init-specific service
packages left out (Escapement has its own init). Run it again to update.

## Beyond Artix

The same run of `tools/artix2star` then reads Arch's core, extra and
multilib, and Chaotic-AUR, and writes `more/arch-core.star`,
`more/arch-extra.star`, `more/multilib.star` and `more/chaotic-aur.star`
for the packages Artix doesn't have. They're fallbacks
(`package(…, fallback = True)`): a package of the same name anywhere else,
Artix's or an AUR recipe, is used instead. A need on systemd goes to
`systemd-compat`; Arch's `systemd-libs` is cut down to libsystemd alone.
systemd itself, kernels, and packages needing something nothing here
provides are left out, so everything written installs; `more/REPORT.md` lists them. Arch's
archive keeps every multilib version; Chaotic-AUR keeps only the newest,
so its recipes need `wind update` to stay downloadable.

## The AUR

    go run ./tools/aur2star vesktop-bin

writes `aur/vesktop-bin.star` with the PKGBUILD exactly as it is on the
AUR, its downloads pinned by SHA-256, and the snapshot's own files beside
it. With no names it updates every AUR recipe. Add the line
`# edited by hand` to a recipe to keep your changes when it runs again.
PKGBUILDs only build inside an Escapement build root.

## Writing one

Find the release archive, get its checksum with `wind hash URL`, and write a
recipe like `zfs.star`. `deps` are what it builds with; `needs` are what it
needs to run, which go into the generation with it. Optional features are
`flags = […]`, turned on in config.star with `use(…)`. The caches that span
packages (GLib schemas, icons, MIME, image loaders, input methods, kernel
module lists, the hardware database) are rebuilt in each generation; a
`post_install` script covers anything else.
