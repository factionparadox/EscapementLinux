# 13. Jewel, the text editor

Jewel is Escapement's text editor. It's what you change config.star with,
and what opens whenever a program needs you to write something: git asks
for a commit message, Scrape opens a text file, and the installer's **e**
shows your config before it's installed.

In a watch, a jewel is the small, hard bearing a moving part turns on,
made to take wear. The editor is meant the same way: small, on every
system, and taking the work.

It edits the way **Neovim** does: modes, and keys that combine (`d` for
delete, then `w` for a word: `dw`). That's worth learning, and this
manual teaches it. But Jewel starts the easy way: **ready to type**, with
a bar along the bottom saying how to save and leave, and **Ctrl+S**
(save), **Ctrl+Q** (leave), **Ctrl+P** (find a file) and **F1** (every
key) working whatever mode it's in.

## Opening a file

```
jewel notes.txt
doas jewel /etc/escapement/config.star
jewel +40 main.go
jewel main.go config.star
```

On the desktop Jewel opens a window of its own, and the command waits
until you close it. That's what lets git and the installer use it. A
file that doesn't exist yet is made when you first save it. `+40` starts
at line 40; `jewel main.go:40` does the same, so a line number copied
from an error message works as it is. Several files open together.

Files that belong to the system need `doas` to change; Jewel still opens
its window on your desktop. Without `doas` it opens them read-only, and
says so.

Where there's no desktop (the console, Ctrl+Alt+F2, or over ssh) the same
Jewel runs in the terminal, with the same keys. `jewel -t` runs it in the
terminal even on the desktop.

## The window

```
■ Jewel   config.star ■   main.go
┌──────────────────────────────────┬──────────────────────────────────┐
│  31  # image.                    │  10  func greet(names []string)… │
│  32  packages("device-mapper",   │  11      var b strings.Builder   │
│        "squashfs-tools")         │  12      for i, n := range names │
├──────────────────────────────────┼──────────────────────────────────┤
│ config.star ■ changed  Starlark  │ main.go             Go   11:5    │
└──────────────────────────────────┴──────────────────────────────────┘
 NORMAL   i to type · : for commands · Space for the palette · Ctrl+S saves
```

- **Along the top**, the files open. The one shown is underlined; a red
  square means unsaved changes. Click one to show it.
- **The panes**: each shows a file, with line numbers on the left. Long
  lines wrap between words (`:set nowrap` stops that).
- **Under each pane**, its file, whether it's changed, the language, and
  where the cursor is: line and column.
- **The bar at the bottom**: the mode in a block (red while you're
  typing), then what to do next: help for the mode you're in, a message,
  a question, or the command you're typing.

The cursor is the red block, or a red bar while typing. A problem in the
text has a red square by its line number, a red line under it, and what's
wrong written after the line.

It follows the desktop's light or dark look, changing as you switch it.

## Modes

| Mode | For | How to get there |
|---|---|---|
| **INSERT** (red) | typing | **i**, and where Jewel starts |
| **NORMAL** | moving about, and commands that change text | **Esc** |
| **VISUAL** | selecting, then acting on the selection | **v** (characters) or **V** (whole lines) |
| **COMMAND** | typing a `:` command or a `/` search | **:** or **/** |

The rhythm is: **Esc**, move to where you want to change something, make
the change (which may start typing again), **Esc**.

## Typing (INSERT)

Everything you type goes in. Enter keeps the indent, and goes one step
further in after a line ending `:`, `(`, `[` or `{`. Tab indents (four
spaces, or a tab in Go and files already indented with tabs); Shift+Tab
takes one out; Backspace in an indent takes a whole step.

The arrows, Home, End, PgUp and PgDn move. Ctrl+W deletes the word before
the cursor, Ctrl+U back to the line's start. Ctrl+Z undoes, Ctrl+Y redoes.
Ctrl+V pastes from the desktop's clipboard.

**Suggestions**: Ctrl+Space shows words that could finish the one you're
typing. In Go, typing `.` offers what can follow, from gopls (below). In
a config.star, inside `packages("…")`, two letters offer Escapement's
package names, with what each is. Up and Down choose, Tab or Enter puts
one in, Esc closes the list.

## Moving (NORMAL)

| Keys | Where to |
|---|---|
| h j k l, or the arrows | left, down, up, right |
| w  b  e | the next word, back a word, the end of the word (W B E: words split only by spaces) |
| 0  ^  $ | the line's start, its first character, its end |
| gg  G  42G | the top, the end, line 42 |
| f x  t x | the next x on the line (t: just before it); ; again, , back |
| % | the bracket matching the one under the cursor |
| {  } | the blank line before, after (paragraphs) |
| Ctrl+D  Ctrl+U | half a screen down, up (Ctrl+F, Ctrl+B: a whole screen) |
| H  M  L | the top, middle, bottom of the pane |
| zz | scroll so the cursor's line is in the middle |
| ma  then `a | mark a place as a, go back to it |

Any of these takes a number first: `3w` is three words on, `5j` five lines
down.

## Changing (NORMAL)

The heart of it: an **operator**, then **what** to act on.

| Operator | Does |
|---|---|
| d | delete |
| c | change: delete, then start typing |
| y | copy ("yank") |
| > and < | indent, take an indent out |
| gu gU g~ | lower case, upper case, swap case |

What to act on is any movement above (`dw` deletes to the next word, `c$`
changes to the line's end, `y3j` copies this line and three below), or a
**text object**, which picks out the thing the cursor's inside:

| Text object | Is |
|---|---|
| iw  aw | the word (aw: and the space after it) |
| i"  a"  (and ' and `) | inside the quotes; the quotes and all |
| i(  a(  (and [ { <) | inside the brackets; the brackets and all |
| ip  ap | the paragraph |

So `ci"` changes what's in the quotes, `da(` deletes a pair of brackets
and what's in them, `yip` copies a paragraph. Typed twice, an operator
works on whole lines: `dd` deletes the line, `yy` copies it, `cc` changes
it, `>>` indents it; with a number, that many lines (`3dd`).

And the single keys:

| Keys | Does |
|---|---|
| x  X | delete the character under, before the cursor |
| p  P | paste after, before the cursor (whole lines: below, above) |
| u  Ctrl+R | undo, redo (Ctrl+Z undoes too) |
| . | do the last change again |
| i  a  I  A | start typing before, after the cursor; at the line's start, end |
| o  O | a new line below, above, and start typing |
| r x | replace the character with x |
| J | join the next line on to this one |
| ~ | swap the character's case |
| s  S  C  D  Y | change a character, change the line, change to the end, delete to the end, copy the line |
| Ctrl+A  Ctrl+X | add one to the number under the cursor, take one away |

**Registers**: what's deleted or copied goes into a register; `"a` before
a command uses register a instead (`"ayy` copies the line into a, `"ap`
pastes it). Copies also go on the desktop's clipboard, so they paste into
other programs, and what other programs copied is what `p` pastes.

**Macros**: `qa` starts recording keys into a, `q` stops; `@a` plays them
back, `@@` plays the last one again, `5@a` five times.

## Selecting (VISUAL)

**v** starts selecting characters, **V** whole lines. Move to stretch the
selection (any movement works, and text objects too: `viw` selects the
word), then:

| Keys | Does |
|---|---|
| d or x | delete it |
| c | change it |
| y | copy it |
| > < | indent it, take an indent out |
| ~  u  U | swap case, lower, upper |
| J | join its lines |
| p | replace it with what was copied |
| : | a command on its lines (`:'<,'>` is filled in) |
| o | jump to the other end |
| Esc | stop selecting |

Dragging with the mouse selects too, and a double click selects a word.

## Finding and replacing

`/word` and Enter finds the next *word*; `?word` the one before. `n` and
`N` go to the next and previous; `*` finds the word under the cursor.
Matches are underlined until `:noh`. Lower case ignores case; put a
capital in and it matches case exactly. The search is a regular
expression (Go's), so `/colou?r` finds colour and color.

Replacing is a command:

```
:s/old/new/          the first on this line
:s/old/new/g         all on this line
:%s/old/new/g        all in the file
:10,20s/old/new/g    lines 10 to 20
```

In the replacement, `\1` is what the first brackets found, and `&` the
whole match.

## Commands (:)

| Command | Does |
|---|---|
| :w | save (`:w name` saves as name) |
| :q | close the pane, or leave from the last one (refuses if anything's unsaved) |
| :wq  or  :x | save and close |
| :q! | leave without saving |
| :wa  :qa | save all, leave all |
| :e name | open a file (Tab completes the name) |
| :e! | throw away the changes: read the file again |
| :vs name  :sp name | a new pane beside, below (with a name: that file) |
| :bn  :bp  :b name | the next, previous open file; one by name or number |
| :bd | close the file |
| :42 | go to line 42 |
| :noh | stop underlining search matches |
| :set nonumber  :set relativenumber  :set nowrap | line numbers off, counted from the cursor, long lines not wrapped |
| :sort | sort the lines (or a range of them) |

Up brings back earlier commands; Tab completes a command's name or a
file's.

## Panes and files

`:vs` splits the pane in two side by side, `:sp` one above the other;
both start on the same file, and `:e` changes it. **Ctrl+W** then a
direction (h j k l, or the arrows) moves between panes; Ctrl+W w goes
round them; Ctrl+W q closes one; Ctrl+W o keeps only this one. Clicking
a pane moves to it.

Each pane shows one of the open files. `gt` and `gT` (or `:bn`, `:bp`)
go through them; clicking one at the top shows it.

## The palette: Space

In NORMAL mode, **Space** then a key opens the palette, a list to type
into and choose from. Type a few letters of anything; they don't have to
be next to each other (`cfst` finds config.star). Up and Down choose,
Enter opens, Esc closes.

| Keys | Finds |
|---|---|
| Space f (or Ctrl+P anywhere) | files in this project (the folder with .git or go.mod), leaving out what .gitignore does |
| Space b | the files open |
| Space / | lines in this file |
| Space d | problems found |
| Space c | every command, by name |
| Space ? (or F1) | every key, by what it does |
| Space w | save |
| Space q | close the pane |

## Saving, and the checks

**Ctrl+S** (or `:w`) saves. Saving is safe: Jewel writes the new version
beside the old and swaps it in, so a full disk or a power cut never leaves
half a file. It keeps the file's permissions, its owner, and its line
endings.

Then it looks the file over:

- a Starlark file (config.star, a recipe) is read the way wind reads it;
- a Go file is read the way Go reads it, and laid out as gofmt would;
- a **config.star** is handed to `wind check`, which reads it as a switch
  would and looks for every package in it.

A problem marks its line, and the bar says what's wrong:

```
Saved, but wind found a problem on line 31: there is no recipe for package "audacty"
```

The file is saved either way. Fix it and save again: `Saved, and wind is
happy with it.` Then `doas wind switch` makes it the system (manual 12).

## Go: gopls

With gopls installed (`doas wind add gopls`), Go files get Go's own
language server:

- problems shown **as you type**, not only on saving;
- suggestions after `.` (and Ctrl+Space);
- **gd** goes to where the thing under the cursor is defined;
- **K** shows what it is: its type and documentation;
- saving lays the file out as gofmt does.

## The companion

If you have the companion (config.star's `companion(enable = True)`), it
notices what happens in Jewel: a problem found on saving, a problem
fixed, wind happy with your config, a long stretch of writing. Now and
then it says something about it. Writing in Jewel counts towards its
writing line, too (manual 2).

## Another editor instead

Jewel is what `$EDITOR` is unless you set it yourself. To use another,
install it (manual 5) and set it in `~/.bashrc`:

```
export EDITOR=vim
```
