package jewel

// check.go looks a file over when it's saved, so a mistake shows up while
// the file is still open rather than later, somewhere less helpful:
//
//   - Starlark files are parsed (go.starlark.net, as wind reads them);
//   - Go files are parsed (go/parser);
//   - an Escapement config.star is then also given to `wind check`, which
//     reads it exactly as a switch would and finds every package in it.
//
// A problem comes back with the line it's on, which the editor marks.

import (
	"errors"
	"fmt"
	"go/parser"
	"go/scanner"
	"go/token"
	"os/exec"
	"path/filepath"
	"regexp"
	"strconv"
	"strings"

	"go.starlark.net/syntax"
)

// Problem is something wrong with a saved file. Line is 1-based, or 0
// when the problem isn't on any one line.
type Problem struct {
	Line int
	Msg  string
}

func (p Problem) Error() string {
	if p.Line > 0 {
		return fmt.Sprintf("line %d: %s", p.Line, p.Msg)
	}
	return p.Msg
}

// Parse checks the text's syntax, in-process and at once. It returns nil
// for languages it doesn't check and for text that parses.
func Parse(lang Lang, path, text string) *Problem {
	switch lang {
	case Starlark:
		if strings.ToLower(filepath.Ext(path)) == ".py" {
			return nil // Python proper isn't Starlark: don't nag about it
		}
		_, err := (&syntax.FileOptions{Set: true, While: true, TopLevelControl: true, GlobalReassign: true, Recursion: true}).Parse(path, text, 0)
		var se syntax.Error
		if errors.As(err, &se) {
			return &Problem{Line: int(se.Pos.Line), Msg: se.Msg}
		}
		if err != nil {
			return &Problem{Msg: err.Error()}
		}
	case Go:
		_, err := parser.ParseFile(token.NewFileSet(), path, text, parser.AllErrors)
		var list scanner.ErrorList
		if errors.As(err, &list) && len(list) > 0 {
			return &Problem{Line: list[0].Pos.Line, Msg: list[0].Msg}
		}
		if err != nil {
			return &Problem{Msg: err.Error()}
		}
	}
	return nil
}

// IsConfig reports whether a file is an Escapement config: wind checks
// those properly once their syntax is right.
func IsConfig(path string) bool { return filepath.Base(path) == "config.star" }

// lineRe finds "config.star:12:5:" (or ":12:") in wind's messages.
var lineRe = regexp.MustCompile(`\.star:(\d+)(?::\d+)?:\s*`)

// WindCheck runs `wind check` on a saved config and returns its problem,
// or nil if wind is happy or isn't installed (a config edited on another
// system, say). It can take a moment, so the editor runs it in the
// background.
func WindCheck(path string) *Problem {
	wind, err := exec.LookPath("wind")
	if err != nil {
		return nil
	}
	out, err := exec.Command(wind, "check", "--config", path).CombinedOutput()
	if err == nil {
		return nil
	}
	msg := strings.TrimSpace(string(out))
	msg = strings.TrimPrefix(msg, "wind: ")
	if msg == "" {
		msg = err.Error()
	}
	// Only the first line: the rest is usually context the line says.
	if i := strings.IndexByte(msg, '\n'); i >= 0 {
		msg = msg[:i]
	}
	p := &Problem{Msg: msg}
	if m := lineRe.FindStringSubmatchIndex(msg); m != nil {
		p.Line, _ = strconv.Atoi(msg[m[2]:m[3]])
		p.Msg = msg[m[1]:]
	}
	return p
}
