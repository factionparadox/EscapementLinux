# 10. Reading Go

If you did the installer's Go lesson, you've already read and run one
real Go function: `dimTarget`, in `cmd/titanium/dim.go`. This manual
goes on from there.

Everything in Escapement that runs is written in **Go**: wind, the init,
the installer, Titanium, Scrape, the lock screen. Go is a language from
Google, designed to be plain to read: there's usually one obvious way to
write a thing, and every Go program is laid out the same way, by the same
tool (`gofmt`). This manual teaches enough Go to read Escapement's code
and make small changes to it, using Escapement's own code as the
examples.

Every file in Escapement is commented in plain English, so the comments
alone tell you a lot; this manual is for the code between them.

## A file

```go
package scrape

import (
	"os"
	"path/filepath"
	"strings"
)
```

- **`package scrape`**: every file belongs to a *package*, a folder of
  files that work together. `internal/scrape/` is the package `scrape`.
- **`import`** lists the other packages this file uses: `os` (the
  operating system: files, folders), `path/filepath` (file paths),
  `strings` (working with text). These three come with Go. Escapement's
  own are imported by their full name,
  `github.com/factionparadox/EscapementLinux/internal/scrape`.

A package called `main` is a program: `cmd/scrape/` is package `main`,
and its `func main()` is where Scrape starts.

## Functions

```go
// Span is how many cells wide a window is: 1, or 2.
func (p *Plane) Span(id uint32) int {
	if p.span[id] == 2 {
		return 2
	}
	return 1
}
```

- The comment above says what it does. Every function in Escapement has
  one; they start with the function's name, which is the Go custom.
- **`func Span(id uint32) int`**: a function called `Span`, taking one
  argument called `id` of type `uint32` (a whole number that can't be
  negative), and giving back an `int` (a whole number).
- **`(p *Plane)`** before the name makes it a *method*: something a
  `Plane` can do. It's called as `plane.Span(id)`, and inside it, `p` is
  the plane.
- **Braces `{ }`** hold the lines that belong together, where Starlark
  uses indentation. **`if`** works as anywhere; there are no brackets
  round its condition.
- **`return`** gives the answer back.

A name starting with a capital letter (`Span`) can be used from other
packages; a small letter (`span`) keeps it private to its own package.

## Values and types

Go always knows what kind of value something is: its **type**.

| Type | What it holds | Looks like |
|---|---|---|
| `string` | Text | `"Shells is empty"` |
| `int`, `int64`, `uint32` | Whole numbers (of different sizes) | `40` |
| `float64` | Numbers with a point | `1.5` |
| `bool` | Yes or no | `true`, `false` |
| `[]string` | A list (a *slice*) of strings | `[]string{"wheel", "seat"}` |
| `map[string]bool` | A dictionary from strings to bools | `map[string]bool{"a": true}` |
| `time.Duration` | A length of time | `6 * time.Second` |
| `error` | Something that went wrong, or `nil` if nothing did | |

Making a value with a name:

```go
to := filepath.Join(filepath.Dir(path), name)   // := makes a new name, its type worked out
var hidden bool                                  // var makes one with no value yet (false)
const DefaultTimeout = 6 * time.Second           // const: a value that never changes
```

`nil` means "nothing here": no list, no error, no value.

## Structs: things with parts

```go
// Power is how the laptop saves battery.
type Power struct {
	Saving    bool   // prefer the efficiency cores
	DimAfter  string // idle time before dimming, e.g. "5m"; "" never dims
	Lid       string // what closing the lid does: "sleep", "hibernate" or "nothing"
	LockAfter string
}
```

A **struct** groups named parts (*fields*) together. This is how
`power(…)` in config.star is held inside wind: `cfg.Power.Lid` is
`"sleep"`. Each field has a name, a type, and (in Escapement) a comment
saying what it means.

## Errors

Go has no exceptions: a function that can fail gives back an `error` as
its last answer, and the code that called it checks:

```go
// Rename gives an egg a new name in the same nest. It won't replace
// anything already called that.
func Rename(path, name string) (string, error) {
	if err := checkName(name); err != nil {
		return "", err
	}
	to := filepath.Join(filepath.Dir(path), name)
	if to == path {
		return path, nil
	}
	if _, err := os.Lstat(to); err == nil && !strings.EqualFold(to, path) {
		return "", fmt.Errorf("there's already something called %s here", name)
	}
	return to, os.Rename(path, to)
}
```

- It gives back two things, `(string, error)`: the new path, and an error
  (or `nil` if all went well).
- **`if err := checkName(name); err != nil`** means "check the name, and
  if that went wrong, stop and pass the problem back". You'll see
  `if err != nil` everywhere in Go; it's how every failure is handled
  right where it happens.
- `_` throws away an answer that isn't needed.
- `fmt.Errorf` makes an error with a message. Escapement's messages are
  written to be read by people: they say what was wrong, plainly.

## Loops and lists

```go
for i, e := range eggs {
	if e.Name == land {
		a.cursor = i
	}
}
```

`for … range` goes through a list: `i` is the position (from 0), `e` the
item. `for` is Go's only loop; `for x < 10 { … }` loops while something's
true.

`append(list, item)` gives back the list with an item added at the end.

## Doing several things at once

Some of Escapement does work in the background (carrying files in Scrape,
talking to the companion's voice) while the window stays responsive:

```go
go func() {
	done, err := run(ctx, report)
	a.soon(func() { … })
}()
```

**`go`** starts a function running alongside everything else (a
*goroutine*). Background work never touches the window directly; it hands
a small function back to the main loop (`a.soon(…)`), which runs it
between drawing. You'll see this pattern wherever something slow happens.

## Tests

Files ending `_test.go` hold tests: small programs that check the code
does what it says. For example `internal/scrape/scrape_test.go` makes a
folder, throws a file into Shells, and checks it can be put back.

## Building, running, checking

In the source folder (with Go installed: `packages("go")`):

```
go build ./...        does everything compile?
go test ./...         do all the tests pass?
go vet ./...          anything suspicious?
gofmt -w FILE.go      lay a file out the standard way
go run ./cmd/scrape   build and run Scrape
```

## Making a small change

Say you want notifications to stay for ten seconds rather than six. The
notification service is `internal/titanium/notify/notify.go`, and in it:

```go
const DefaultTimeout = 6 * time.Second
```

Change the `6` to `10`, run `go test ./internal/titanium/notify`, and
it's done. To get it into your system, the change goes into Escapement's
source (a commit to the repository), and the next generation built from
that source has it.

Most things are like that: find the file (manual 11 says which), read
its comments, change the line, test.

## Further

[go.dev/tour](https://go.dev/tour) is Go's own short interactive course.
[Effective Go](https://go.dev/doc/effective_go) explains the customs
Escapement's code follows.
