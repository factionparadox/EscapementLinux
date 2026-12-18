package tui

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"go/ast"
	"go/parser"
	"go/scanner"
	"go/token"
	"go/types"
	"os"
	"os/exec"
	"reflect"
	"strings"
	"time"

	"github.com/traefik/yaegi/interp"
)

// gorun.go checks and runs the Go lesson's function (learn.go), with the
// person's own line in it.
//
// Checking is Go's own type checker (go/types, the front end the compiler
// is built on), so a mistake gets the message Go itself would give.
// Running is yaegi, a Go interpreter, with nothing to import (no standard
// library is given to it, and it has no Go source to find), so the code
// can only compute: it can't touch files, the network or anything else,
// even though the installer runs as root. It runs in a process of its own
// (RunGo, set by escapement-install), killed if it takes too long, so an
// endless loop or a crash in the interpreter costs the installer nothing.

// lessonFunc is the real function from Titanium (cmd/titanium/dim.go),
// with the line the person changes marked. Keep the two in step.
const lessonFunc = `func dimTarget(cur, max int) (to int, ok bool) {
	%s
	if floor := max / 20; to < floor {
		to = floor
	}
	return to, to < cur
}`

// titaniumDim is dimTarget as Titanium has it, compiled in, for showing
// beside the person's version (gorun_test.go checks they agree).
func titaniumDim(cur, max int) (to int, ok bool) {
	to = cur / 3
	if floor := max / 20; to < floor {
		to = floor
	}
	return to, to < cur
}

// lessonLine is the line as Titanium has it.
const lessonLine = "to = cur / 3"

// lessonCases are the brightnesses the function is run on, out of 100.
var lessonCases = []int{100, 40, 4}

// lessonFirstLine is the line the person's line is on, counted in the
// source the checker sees (a package clause and a blank line come first).
const lessonFirstLine = 4

// lessonSource is the function with the person's line in it.
func lessonSource(line string) string {
	return fmt.Sprintf(lessonFunc, strings.TrimSpace(line))
}

// goResult is one run of the function: given cur (out of 100), it said
// to and ok.
type goResult struct {
	Cur int  `json:"cur"`
	To  int  `json:"to"`
	OK  bool `json:"ok"`
}

// checkGo type-checks the function with the line in it, as the Go
// compiler would. It returns Go's first complaint, with where it is said
// in words ("your line", "line 3 of the function"), or "".
func checkGo(line string) string {
	src := "package lesson\n\n" + lessonSource(line) + "\n"
	fset := token.NewFileSet()
	f, err := parser.ParseFile(fset, "lesson.go", src, 0)
	if err != nil {
		// The parser lists everything; the first is the one to fix.
		if el, ok := err.(scanner.ErrorList); ok && len(el) > 0 {
			return where(el[0].Error(), true)
		}
		return where(err.Error(), true)
	}
	if len(f.Imports) > 0 {
		return "your line: there's nothing to import here"
	}
	var first error
	conf := types.Config{Error: func(err error) {
		if first == nil {
			first = err
		}
	}}
	conf.Check("lesson", fset, []*ast.File{f}, nil)
	if first != nil {
		return where(first.Error(), false)
	}
	return ""
}

// where turns "lesson.go:4:7: message" into "your line: message", or
// "line N of the function: message". The parser notices an unfinished
// line only when the next one starts, so for parsing, a complaint about
// the line after theirs is about the end of theirs.
func where(msg string, parsing bool) string {
	msg = strings.TrimPrefix(msg, "lesson.go:")
	var line, col int
	if n, _ := fmt.Sscanf(msg, "%d:%d:", &line, &col); n == 2 {
		msg = msg[strings.Index(msg, ": ")+2:]
		switch {
		case line == lessonFirstLine:
			return "your line: " + msg
		case parsing && line == lessonFirstLine+1:
			return "the end of your line: " + msg
		}
		return fmt.Sprintf("line %d of the function: %s", line-lessonFirstLine+2, msg)
	}
	return msg
}

// RunGo runs the function with the line in it on each of lessonCases.
// escapement-install points it at RunGoProcess; the default runs it here,
// which tests use.
var RunGo = runGoHere

// runGoHere runs it in this process, for at most a second.
func runGoHere(line string) ([]goResult, error) {
	ctx, cancel := context.WithTimeout(context.Background(), time.Second)
	defer cancel()
	type answer struct {
		res []goResult
		err error
	}
	ch := make(chan answer, 1)
	go func() {
		defer func() {
			if p := recover(); p != nil {
				ch <- answer{nil, fmt.Errorf("it stopped: %v", p)}
			}
		}()
		res, err := interpret(ctx, line)
		ch <- answer{res, err}
	}()
	select {
	case a := <-ch:
		return a.res, a.err
	case <-ctx.Done():
		return nil, errTooLong
	}
}

// errTooLong is a run that didn't finish in time.
var errTooLong = errors.New("it took too long, and was stopped: is there a loop that never ends?")

// interpret runs the function in yaegi, with nothing it can import.
func interpret(ctx context.Context, line string) ([]goResult, error) {
	i := interp.New(interp.Options{GoPath: "/nonexistent", Env: []string{}})
	if _, err := i.EvalWithContext(ctx, lessonSource(line)); err != nil {
		return nil, err
	}
	f, err := i.EvalWithContext(ctx, "dimTarget")
	if err != nil {
		return nil, err
	}
	var out []goResult
	for _, cur := range lessonCases {
		r := f.Call([]reflect.Value{reflect.ValueOf(cur), reflect.ValueOf(100)})
		out = append(out, goResult{Cur: cur, To: int(r[0].Int()), OK: r[1].Bool()})
	}
	return out, nil
}

// RunGoProcess is RunGo in a process of its own: exe (escapement-install)
// run with --run-lesson, the line on its standard input, the results as
// JSON on its output. It's killed after two seconds.
func RunGoProcess(exe string) func(string) ([]goResult, error) {
	return func(line string) ([]goResult, error) {
		ctx, cancel := context.WithTimeout(context.Background(), 2*time.Second)
		defer cancel()
		cmd := exec.CommandContext(ctx, exe, "--run-lesson")
		cmd.Stdin = strings.NewReader(line)
		cmd.Env = []string{} // nothing of the installer's to see
		out, err := cmd.Output()
		if ctx.Err() != nil {
			return nil, errTooLong
		}
		var a struct {
			Results []goResult `json:"results"`
			Error   string     `json:"error"`
		}
		if json.Unmarshal(out, &a) != nil {
			if err == nil {
				err = errors.New("it stopped without an answer")
			}
			return nil, fmt.Errorf("it stopped: %v", err)
		}
		if a.Error != "" {
			return nil, errors.New(a.Error)
		}
		return a.Results, nil
	}
}

// ServeLesson is escapement-install --run-lesson: run the line read from
// standard input, write the results (or what went wrong) as JSON.
func ServeLesson() {
	b := make([]byte, 4096)
	n, _ := os.Stdin.Read(b)
	res, err := runGoHere(string(b[:n]))
	a := map[string]any{"results": res}
	if err != nil {
		a["error"] = err.Error()
	}
	json.NewEncoder(os.Stdout).Encode(a)
	os.Exit(0)
}
