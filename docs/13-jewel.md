# 13. Jewel, the text editor

Jewel is Escapement's text editor. It's what you change config.star with,
and what opens whenever a program needs you to write something: git asks
for a commit message, Scrape opens a text file with nothing else to open
it, and the installer's **e** shows your config before it's installed.

In a watch, a jewel is the tiny bearing a moving part turns on, small,
hard and made to take wear. The editor is meant the same way: small, there
on every system, and on hand whenever something needs changing.

It works like Midnight Commander's editor, with the function keys along
the bottom of the screen, and the shortcuts most editors share (Ctrl+S,
Ctrl+Z, Shift and the arrows) work too.

## Opening a file

```
jewel notes.txt
doas jewel /etc/escapement/config.star
jewel +40 main.go
```

A file that doesn't exist yet is made when you first save it. `+40` starts
at line 40; `jewel main.go:40` does the same, so a line number copied from
an error message works as it is.

Files that belong to the system need `doas` to change. Without it, Jewel
still opens them, and says *read-only* at the top; you can try things out,
but saving tells you to open it again with `doas`.

## The screen

```
■ JEWEL  /etc/escapement/config.star  ■ changed        Starlark  Ln 12, Col 5
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  10  desktop(
  11      look = look(mode = "light"),
  12      scale = 2,
  …
Saved, and wind is happy with it.
1Help  2Save  3Mark  4Replace  5Copy  6Move  7Search  8Delete  9Go to  10Quit
```

- The **top line** names the file. A red **■ changed** means there's
  something not yet saved. On the right are the language it's coloured as
  and where the cursor is.
- The **line numbers** run down the left. A line with a problem (found
  when you save) has a red square beside its number.
- The **cursor** is the red cell. Its line is on a pale band; a marked
  block is on a darker one.
- The **second line from the bottom** says what's happening: a message,
  a question, or what you're typing into a search.
- The **bottom line** is the function keys. You can click them too.

Go, Starlark (config.star, recipes) and shell scripts are coloured:
keywords in bold, text in quotes in a cool grey-blue, notes to yourself
(comments) in grey italics. Anything else is plain text.

It follows the desktop's light or dark look, changing as you switch it.
On the bare console (Ctrl+Alt+F2) it uses the console's own colours.

## Every key

### Moving

| Key | What it does |
|---|---|
| Arrows | Move a character or a line |
| Ctrl+Left, Ctrl+Right | A word at a time |
| Home | To the first character after the indent; again, to the very start |
| End | To the end of the line |
| PgUp, PgDn | A screen at a time |
| Ctrl+Home, Ctrl+End | The top, or the end |
| **F9**, Ctrl+L | Go to a line by its number |

The mouse works too: click to put the cursor there, drag to mark, and the
wheel scrolls.

### Typing

| Key | What it does |
|---|---|
| Enter | A new line at the same indent; one step further in after a line ending `:`, `(`, `[` or `{` |
| Tab | Indent: four spaces in Starlark and most files, a tab in Go and files already indented with tabs |
| Shift+Tab | Take out one step of indent |
| Backspace | Delete back; in an indent of spaces, a whole step at a time |
| Delete | Delete forward |
| Ctrl+Z, Ctrl+Y | Undo, redo. Typing is undone a run at a time, not a letter at a time |

### Marking, copying and moving

There are two ways to mark text.

**Shift and the arrows** (or dragging with the mouse) mark as you go, as
in most editors. Typing replaces what's marked; the next move without
Shift lets go of it.

**F3** marks a *block*, Midnight Commander's way. Press F3 at one end, move
to the other, and press F3 again. The block then stays marked while you
move elsewhere, so you can:

| Key | What it does |
|---|---|
| **F5** | Copy the block to where the cursor is |
| **F6** | Move it there |
| **F8** | Delete it (with nothing marked, F8 deletes the line) |
| Tab, Shift+Tab | Indent every line of it, or take an indent out |
| F3 (a third time), Esc | Let go of it |

And the clipboard:

| Key | What it does |
|---|---|
| Ctrl+C | Copy what's marked; with nothing marked, the whole line |
| Ctrl+X | Cut what's marked; with nothing marked, the whole line |
| Ctrl+K | Cut the line. Several Ctrl+K in a row collect the lines, to paste back together |
| Ctrl+V | Paste |
| Ctrl+A | Mark everything |

What you copy goes on the desktop's clipboard too, so it pastes into other
programs. Pasting from them into Jewel works with Crystal's own paste,
Ctrl+Shift+V.

### Finding and replacing

| Key | What it does |
|---|---|
| **F7**, Ctrl+F | Search. Type what to find and press Enter |
| Ctrl+G | Find the next one |
| **F4**, Ctrl+R | Replace: what to find, Enter, what to put instead, Enter |

A search in lower case ignores case (`go` finds *Go* and *GO*); put a
capital in it and it matches case exactly. Searching wraps round from the
end to the top, and says so.

Replacing goes through each match in turn and asks: **y** replaces it,
**n** skips it, **a** replaces it and all the rest, **Esc** stops. All the
rest is one step for Ctrl+Z, so it can all be undone at once.

### Saving and leaving

| Key | What it does |
|---|---|
| **F2**, Ctrl+S | Save |
| **F10**, Ctrl+Q | Leave. With unsaved changes it asks: **y** saves and leaves, **n** leaves without saving, **Esc** stays |
| **F1** | Every key, on one page |

Saving is safe: Jewel writes the new version beside the old and then
swaps it in, so a full disk or a power cut never leaves half a file. It
keeps the file's permissions, its owner, and its line endings as they
were.

## Saving checks the file

When you save, Jewel looks the file over:

- a Starlark file (config.star, a recipe) is read the way wind reads it;
- a Go file is read the way Go reads it;
- and a **config.star** is then handed to `wind check`, which reads it
  as a switch would and looks for every package in it.

If something's wrong, the line it's on gets a red square, and the bottom
says what's wrong, for example:

```
Saved, but wind found a problem: line 31: there is no recipe for package "audacty"
```

The file is saved either way. Fix the line, save again, and the bottom
says `Saved, and wind is happy with it.` Then `doas wind switch` makes it
the system (manual 12).

## Another editor instead

Jewel is what `$EDITOR` is unless you set it yourself. To use another,
install it (manual 5) and set it in `~/.bashrc`:

```
export EDITOR=vim
```

Programs that open an editor for you then open that one instead.
