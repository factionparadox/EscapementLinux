# The skylark

Escapement's mark: a skylark standing on an escape wheel.

The skylark rises almost straight up as it sings, which is Escapement's
Z axis of time, and its name is the end of Starlark, the language
`config.star` is written in. The escape wheel is the part of a watch that
lets the movement go one tick at a time. Three greys and one red, as
Titanium: the red squares are the lark's eye and the wheel's arbor. The
init, `lark-init`, is named after it.

| File | What it is | Made from |
|---|---|---|
| `skylark.svg` | the master drawing, on its titanium-paper tile | drawn by hand |
| `skylark.png` | 512 × 512, for anything wanting a bitmap | `rsvg-convert -w 512 -h 512 skylark.svg -o skylark.png` |
| `skylark-crystal.png` | 320 × 320, cropped to the drawing: fastfetch's picture in Crystal (a 16 × 7 cell box, at twice its size) | `rsvg-convert -w 1024 -h 1024 skylark.svg -o big.png && convert big.png -crop 922x922+51+58 +repage -filter Lanczos -resize 320x320 PNG24:skylark-crystal.png` |
| `skylark-crystal-dark.png` | The same on Crystal's dark ground, for the dark look (the graphite lifted a step to show on it) | `sed 's/fill="#EEEFF0"/fill="#1C1D1F"/g; s/fill="#3A3E42"/fill="#585D62"/g' skylark.svg > dark.svg`, then as above from dark.svg |
| `skylark.ansi` | the terminal version: 36 columns by 18 rows of coloured half-blocks | `go run ./tools/termlogo -in brand/skylark.png -size 36 -out brand/skylark.ansi` |
| `fastfetch/config.jsonc` | fastfetch's system-wide config, with the block-character skylark | written by hand |
| `fastfetch/escapement-image.jsonc` | `fastfetch -c escapement-image`: the picture, through kitty's image protocol; Crystal opens with it | written by hand |

After changing the drawing, remake the PNG and then the terminal version
from it, in that order. `tools/termlogo -preview FILE.png` draws what a
terminal will show, for checking it without one.

## Palette

| | |
|---|---|
| `#EEEFF0` | titanium paper (the tile) |
| `#C2C6CA` | light grey: the breast |
| `#8A8F94` | mid grey: the wheel |
| `#6E7378` | dark grey: head, wing coverts, streaks, hub |
| `#3A3E42` | graphite: back, tail, crest, beak, legs |
| `#E2231A` | red: eye and arbor, nothing else |

## Rules

Edges are straight and corners square; nothing is a dot or a pill (the
breast streaks are dashes). Red appears only as the two squares.
