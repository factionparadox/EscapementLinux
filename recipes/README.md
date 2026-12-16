# Recipes

Each `.star` file declares packages with `package(…)`. `sys` reads these
from `/etc/escapement/recipes` (yours, which win) and
`/usr/share/escapement/recipes` (these, shipped with the system).

To add a package, find its release archive, get its checksum with
`sys hash URL`, and write a recipe like the ones here. A package is either
built from `source` or unpacked from an upstream `binary` release.
