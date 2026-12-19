# 3. Scrape, the file manager

A skylark builds its nest on the ground, in a shallow hollow it scrapes
out, so Escapement's file manager is Scrape, and in it:

- a folder is a **nest**,
- a file is an **egg**,
- the eggs you pick out to do something with are a **clutch**,
- and the bin is **Shells**.

The words are only Scrape's. Your files keep their ordinary names and
places, and every other program sees them as usual.

**Super+E** opens Scrape, or type "scrape" in the search.

## The window

- **Down the left**, the places: Home, your Documents, Downloads, Music,
  Pictures and Videos folders (those you have), Root (the whole system),
  and Shells, with how many are in it.
- **Across the top**, where you are, nest by nest. The nest you're in is
  in bold; click an earlier one to go back up to it.
- **The list**: nests first, then eggs, in the order you'd expect
  ("Chapter 2" before "Chapter 10"), with what each is, its size (for a
  nest, how many things are in it) and when it last changed.
- **Along the foot**: details of the egg you're on, or of the clutch, and
  the keys you're most likely to want.

The row the keyboard's on has a red mark. Eggs in the clutch are drawn
dark. Changes made elsewhere (a download arriving, a file saved) show at
once.

## Keys

| Keys | What they do |
|---|---|
| Up, Down, Page Up, Page Down, Home, End | Move |
| Enter, Right, double click | Open: go into a nest, or open an egg in its app |
| Backspace, Left, Alt+Up | Up to the nest this one is in |
| Alt+Left, Alt+Right | Back and forward through where you've been |
| typing a name | Jump to it (pause for a second to start a new one) |
| Space | Put the egg in the clutch, or take it out, and move on |
| Shift+Up, Shift+Down | Add the eggs you move over to the clutch |
| Ctrl+A | Everything into the clutch |
| right click, Ctrl+click | Put an egg in the clutch, or take it out |
| Esc | Let the clutch go |
| Ctrl+C | Carry (copy) the clutch, or the egg you're on |
| Ctrl+X | Cut it, to move it |
| Ctrl+V | Put down what you carried or cut, in the nest you're in |
| Delete | Throw it into Shells |
| Ctrl+Z | Put back what you last threw |
| Shift+Delete | Delete for good (it asks y or n first) |
| F2 | Rename |
| Ctrl+N | A new nest |
| Ctrl+L, or typing / or ~ | Go to a place by typing its path; Tab finishes a name |
| Ctrl+H | Show hidden eggs (names starting with a dot), or hide them |
| F5 | Look again |
| Tab | Between the places and the list |
| Ctrl+W, Ctrl+Q | Close |

Nothing is ever replaced: carrying an egg into a nest with one of the
same name names the new one "name (2)".

## Opening eggs

Enter opens an egg in the app chosen for that kind of file. Scrape works
out what kind of file it is from its name (or, if the name doesn't say,
from what's in it), then uses the app you've chosen for that kind (in
`~/.config/mimeapps.list`), or else an installed app that says it opens
it. Text of any kind opens in a text editor, or in Jewel (manual
13) in Crystal if there's no other.

If nothing opens it, the foot says so: install an app that does
(manual 5).

## Shells

Delete throws eggs into Shells rather than deleting them, so a mistake
can be undone. Ctrl+Z puts back the last ones thrown. In Shells itself:

| Keys | What they do |
|---|---|
| Enter | Put back where it came from |
| Delete | Delete for good (asks y or n) |
| E | Empty Shells, deleting everything in it for good (asks y or n) |

Shells is the same bin other programs use (the freedesktop.org standard,
in `~/.local/share/Trash`), so things thrown away from elsewhere are in
it too.

## Carrying

Carrying or moving a lot shows its progress along the foot; **Esc**
stops it after the egg it's on. Moving within one disk is instant (the
eggs are only renamed); between disks they're carried and then removed.
