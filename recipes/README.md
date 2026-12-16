# Recipes

Each `.star` file declares packages with `package(…)`. `sys` reads every
`.star` file under `/etc/escapement/recipes` (yours, which win) and
`/usr/share/escapement/recipes` (these, shipped with the system),
folders included, except anything in a `pending/` folder.

| Folder      | What's in it                                                   |
| ----------- | -------------------------------------------------------------- |
| `.`         | written for Escapement: Go (official binary), Escapement itself |
| `core/`     | the base system, translated from Platinum Linux                |
| `desktop/`  | libraries and programs, translated from Platinum Linux         |
| `lib32/`    | 32-bit libraries for Steam, translated from Platinum Linux     |
| `platinum/` | Platinum's own programs, theme, fonts and the CachyOS kernel   |
| `pending/`  | translated, but waiting on a fix; see `pending/REPORT.md`      |

## Translated from Platinum

`tools/pkgfile2star` turned Platinum's Pkgfiles into these recipes. Each
keeps its Pkgfile's `build()` exactly as Platinum wrote it, inside
`pkgfile(r"""…""")`, which gives it what pkgmk gave it: `$SRC`, `$PKG`,
`$name`, `$version`, Platinum's compiler flags, the USE helpers (`use`,
`use_enable`, `use_with`, `meson_use`, `meson_bool`, `cmake_use`), and
pkgmk's tidying and stripping afterwards. Patches and configs that lived
in a port's folder sit in a folder of the recipe's name beside it.

Pkgfiles expect to run inside the system they're building (glibc's moves
gcc's headers about, for one), so `sys` only builds them inside an
Escapement build root, never straight on your machine.

To translate again (after changing Platinum, or to fill in the checksums
of anything in `pending/`), with PlatinumLinux cloned beside this
repository:

    go run ./tools/pkgfile2star

Checksums already worked out are kept in `.sums` and not fetched again.
A recipe you've fixed by hand is left alone if you add the line
`# edited by hand` to it.

## Writing one

Find the release archive, get its checksum with `sys hash URL`, and write
a recipe like the ones here: built from `source` (or several `sources`),
or unpacked from an upstream `binary` release. Optional features are
`flags = […]`, turned on in config.star with `use(…)`. A `post_install`
script runs in each generation's profile that includes the package; the
usual caches (GLib schemas, icons, MIME, image loaders, input methods,
the hardware database) are rebuilt there without one.
