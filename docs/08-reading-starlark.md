# 8. Reading Starlark

config.star and every recipe are written in **Starlark**, a small
language made by Google for exactly this job: describing things. It looks
like Python (it's a trimmed-down cousin of it), but it can't do anything
except describe: a Starlark file can't read your files, use the network
or run programs. So a config.star can never *do* anything to your
computer; it can only say what the computer should be, and wind does the
rest.

You don't need to know any programming to read and change config.star.
This manual starts from nothing, and every example in it is checked
against Escapement's own Starlark reader.

## A line at a time

```python
# The computer
system(hostname = "framework", timezone = "Europe/London", keyboard = "gb")
```

- **`#` starts a comment**: a note for people. Starlark ignores everything
  from `#` to the end of the line.
- **`system(…)` is a call**: it asks for something to be done, here "set
  the system up like this". The word before the bracket is the function's
  name; what's inside the brackets are its **arguments**.
- **`hostname = "framework"` is a named argument**: the setting's name, an
  equals sign, its value. Spaces round the `=` are optional; Escapement's
  files put them in to make them easier to read.
- **Arguments are separated by commas.**

## Values

| Kind | Looks like | Notes |
|---|---|---|
| Text (a *string*) | `"Europe/London"` | Always in quotes, double `"` or single `'`. `"10m"` is text, not a number |
| Number | `5`, `1.5` | No quotes. `"5"` would be text, and refused where a number's wanted |
| Yes or no | `True`, `False` | Capital first letter, no quotes |
| Nothing | `None` | "No value": `companion(model = None)` means no voice |
| List | `["wheel", "seat", "audio"]` | Square brackets, commas between |
| Dictionary | `{"LANG": "en_GB.UTF-8"}` | Curly brackets: a name, a colon, its value |

## Arguments without names

Some arguments go first, without a name, because there's no doubt what
they are:

```python
user("stephen", groups = ["wheel", "seat", "audio", "video", "input"], password_hash = "!")
```

`"stephen"` is the login name. Unnamed arguments always come before named
ones, in the order the function expects (manual 4 says the order for
each).

## Spreading over lines

Inside brackets, line breaks and indentation don't matter, so a long call
can be written one setting to a line, which is easier to read and to
change:

```python
desktop(
    scale = 1.5,
    plane = plane(
        row_width = 4,
        centre_focus = True,
    ),
)
```

A comma after the last item is allowed, and it means you can add a line
at the end without touching the one above. Every opening bracket needs
its closing one: `desktop(` is closed by the `)` on the last line.

That example also shows a **call inside a call**: `plane(…)` makes a value
that's handed to `desktop(…)` as its `plane` setting.

## Naming things

You can give a value a name, and use the name after:

```python
writing = ["libreoffice-fresh", "hunspell-en_gb"]
listening = ["strawberry", "picard"]
packages(writing + listening)
```

`+` joins two lists (or two strings). A name can only be given once in a
file; giving it a second value is an error.

## Functions of your own

`def` makes a function, for when you want to work something out. The
lines that belong to it are indented (four spaces is usual), and `return`
says what it comes to:

```python
def browsers(with_chromium):
    out = ["firefox"]
    if with_chromium:
        out.append("chromium")
    return out

packages(browsers(False))
```

- **`if`** does the indented lines below it only when the condition is
  true. `else:` can follow, for when it isn't.
- **`for`** goes through a list one item at a time.
- `out.append("chromium")` adds to the end of a list.

`if` and `for` only work inside a `def`; that's a Starlark rule, which
keeps files simple to read from top to bottom. A list can also be worked
out in one line:

```python
def games(names):
    return [n for n in names if n != "steam"]
```

reads as "every `n` from `names`, if `n` isn't `"steam"`".

You'll rarely need any of this in a config.star. It's there for when you
do: one list of packages for two machines, say.

## When it goes wrong

Mistakes are caught before anything happens, and the message names the
file, the line and (for mistakes in how it's written) the column:

| Message | What it means |
|---|---|
| `config.star:2:5: got identifier, want ','` | A comma or a closing bracket is missing just before line 2, column 5 |
| `config.star:3:31: got identifier, want ','` | The same, in the middle of a line: `lid = "sleep" lock_after = "5m"` needs a comma between |
| `config.star:3: power(): lid must be "sleep", "hibernate" or "nothing", not "slep"` | Written properly, but not a value that setting accepts |
| `config.star:3:1: for loop not within a function` | `for` (or `if`) outside a `def` |
| `config.star:3:19: unexpected newline in string` | A quote opened and never closed: `"Europe/London` |
| `config.star:4:1: cannot reassign global x declared at config.star:3:1` | A name given a value twice |
| `there is no recipe for package "supertuxkart"` | A name in `packages(…)` that doesn't exist: `wind search` finds the right one |

The commonest by far are a missing comma, a missing closing bracket, and
a missing quote.

## Recipes

Recipes (manual 9) are written the same way: one call to `package(…)`
(or `artix(…)`) with named arguments. A long piece of text, like a build
script, is written between triple quotes, `"""` … `"""`, and can then
spread over many lines; `r"""` before it means backslashes in it are kept
as they are.

## Further

Starlark's full description is at
[github.com/bazelbuild/starlark](https://github.com/bazelbuild/starlark/blob/master/spec.md).
Escapement uses the Go version of it, with its standard settings.
