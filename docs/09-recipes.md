# 9. Recipes

Every package Escapement can install has a **recipe**: a few lines of
Starlark (manual 8) saying what the package is, where to download it,
how to check the download is the right one, and how to install it. wind
reads recipes, never anything else, so a package without a recipe can't
be installed, and every package that is installed can be traced back to
the lines that put it there.

## Where they are

| Folder | What's in it |
|---|---|
| `recipes/artix/` | About 9,700 packages from Artix Linux, written by `tools/artix2star` |
| `recipes/arch/` | Packages from Arch Linux that Artix doesn't carry, written by `tools/aur2star` |
| `recipes/more/` | About 10,500 ready-built packages from beyond Artix: what Arch's core, extra and multilib have that Artix doesn't, and Chaotic-AUR's builds of AUR packages. Written by `tools/artix2star`; fallbacks, so any other recipe of the same name wins |
| `recipes/aur/` | Packages from the AUR, written by `tools/aur2star` |
| `recipes/*.star` | Escapement's own: Escapement itself, the kernel, OpenZFS, the Chronograph, Go, the companion, systemd-compat |
| `/etc/escapement/recipes/` | Your own, on your machine. They win over the system's: a recipe here called `vlc` replaces Escapement's `vlc` |

`recipes/` here means `/usr/share/escapement/src/recipes` on an installed
system, or the `recipes` folder in the source.

## Reading one

An Artix package:

```python
artix("river", "0.5.2-1", "bea57cc0…",
    needs = ["glibc", "libevdev", "libinput", "libxkbcommon", "pixman", "wayland", "wlroots0.20", "xorg-xwayland"],
    description = "a non-monolithic Wayland compositor")
```

`artix(…)` is a short way of writing a whole recipe, defined at the top of
each Artix file: the package's name, its version, and the fingerprint
(SHA-256) of Artix's download, then what it needs and what it is.

The same thing written out in full is a `package(…)`:

```python
package(
    name = "go",
    version = "1.25.5",
    binary = "https://go.dev/dl/go1.25.5.linux-amd64.tar.gz",
    sha256 = "9e9b755d63b36acf30c12a9a3fc379243714c1c6d3dd72861da637f336ebb35b",
    build = unpack(
        to = "lib/go",
        link = {
            "bin/go": "lib/go/bin/go",
            "bin/gofmt": "lib/go/bin/gofmt",
        },
    ),
)
```

That's Escapement's real recipe for Go: download Go's own release, check
it, unpack it into `/usr/lib/go`, and put `go` and `gofmt` in `/usr/bin`.

## Everything package(…) takes

| Setting | What it is |
|---|---|
| `name` | Lower-case letters, digits and `+ . _ -` |
| `version` | Any text: `"1.25.5"`, `"3.0.24-5"` |
| `release` | Starts at 1; raise it to rebuild the same version (after changing how it's built) |
| `description`, `homepage` | What it is, and where it's from |
| `binary` | A download that's already built (a release archive, a package) |
| `source` | A download of source code, to build here; or `local("dir")`, a folder beside the recipe |
| `sources` | Several downloads instead: `[fetch(…), git(…), file(…)]` |
| `sha256` | The download's fingerprint. A download that doesn't match is refused |
| `mirrors` | Other places to download it from, if the first fails |
| `needs` | Packages it needs to run. They go into every generation with it |
| `deps` | Packages needed only to build it (a compiler). They don't go into generations |
| `build` | How to install it: one of the helpers below |
| `flags` | Optional features it understands (`use(…)`, manual 4) |
| `post_install` | Commands run once a generation's programs are all in place |
| `fallback` | `True` makes it give way to any other recipe of the same name, wherever that's written, instead of clashing with it. The recipes in `recipes/more/` are fallbacks |

Only one of `binary`, `source` and `sources`.

### Sources

| Helper | What it is |
|---|---|
| `fetch(url, sha256 = "…")` | One download. `name = "…"` saves it under another name; `extract = False` leaves an archive packed |
| `git(url, ref = "v1.2", commit = "…")` | A git repository, at a tag or branch, checked to be exactly that commit (its full 40-character id) |
| `file("name")` | A file kept beside the recipe: a patch, a config |
| `local("dir")` | A folder beside the recipe, to build from (Escapement itself is built this way) |

`wind hash URL` downloads something and prints its SHA-256, to put in the
recipe.

### Building

| Helper | For |
|---|---|
| `pacman()` | A package from Artix or Arch: its files, as they are |
| `unpack(to = "…", link = {…})` | A ready-built release archive: unpacked into `/usr/<to>`, with links into `/usr/bin` |
| `configure(args = […])` | Source with a `./configure` script |
| `meson(options = {…})` | Source built with Meson |
| `cmake(options = {…})` | Source built with CMake |
| `make(args = […])` | Source with a plain Makefile |
| `go_build(packages = ["./cmd/…"])` | Go programs |
| `pkgbuild(r"""…""")` | An Arch PKGBUILD, as the AUR has them, run as makepkg would |
| `script("…")` | Shell commands written by hand, for anything else. `script(build_root = True, body = "…")` runs them sealed in a build root made of the recipe's `deps`, which any script running the store's own tools (its bash, cmake, gcc) needs |

Build scripts install into `$OUT` (with `/usr` as the prefix), may use
`$JOBS` (the number of processors) and run with the network cut off, so a
build can only use what the recipe downloaded and checked.

## How a recipe becomes a package

1. wind works out a **hash** of the recipe: its name, version, downloads,
   build script, and the hashes of everything it's built with. Change any
   of it and the hash changes.
2. If `/store/<hash>-<name>-<version>` already exists, that's it: done.
3. If a binary cache has it (`storage(caches = […])`), it's downloaded
   from there.
4. Otherwise its downloads are fetched and checked, and it's built (or,
   for a binary, unpacked) inside a build root holding exactly its
   `deps` and `needs`, and nothing else.
5. The result goes into `/store` and is made read-only. Nothing ever
   changes it after that.

A generation's `/usr` is a merge of its packages' store folders. If two
packages have the same file, wind refuses, naming both.

## Writing your own

Most of the time, let a tool write it:

```
doas aur2star NAME
```

writes a recipe for an AUR package (and for whatever it needs) into
`/etc/escapement/recipes/` (manual 5).

To write one by hand, for a program that publishes ready-built Linux
releases, make a file in `/etc/escapement/recipes/`, say `mytool.star`:

```python
package(
    name = "mytool",
    version = "2.1.0",
    description = "what it does",
    binary = "https://example.org/releases/mytool-2.1.0-linux-x86_64.tar.gz",
    sha256 = "…",
    build = unpack(to = "lib/mytool", link = {"bin/mytool": "lib/mytool/mytool"}),
)
```

Get the `sha256` with `wind hash` and the release's address, add
`"mytool"` to `packages(…)`, and `doas wind switch`.

A recipe whose file contains the line `# edited by hand` is never
overwritten by aur2star, so you can change one it wrote and keep your
change.
