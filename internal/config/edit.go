package config

// edit.go changes settings in a config.star in place, the way a person
// would: only the value being changed is rewritten, so their comments,
// layout and everything else in the file stay exactly as they were. Titanium's
// Settings uses it (through `wind set`) so that a setting changed there is a
// change to config.star, and so to the next generation, like any other.

import (
	"bytes"
	"fmt"
	"strconv"
	"strings"
	"unicode/utf8"

	"go.starlark.net/syntax"
)

// fileOpts are the language options config.star is read with: Starlark's
// defaults (see load.go), so the editor parses exactly what the loader does.
var fileOpts = &syntax.FileOptions{}

// Setting is one change: a keyword argument of one of config.star's
// functions, and its new value as Starlark source ("1.5", `"15m"`, "True").
type Setting struct {
	Func  string // "system", "desktop", "plane", "look", "power" or "companion"
	Key   string // the keyword, e.g. "scale"
	Value string // Starlark source for the value
}

// settable are the functions Set can change, and for those that are only
// ever written as an argument of another (plane(…) and look(…) go inside
// desktop(…)), where they go. The others are statements of their own.
var settable = map[string]string{
	"system":    "",
	"desktop":   "",
	"power":     "",
	"companion": "",
	"plane":     "desktop.plane",
	"look":      "desktop.look",
}

// ParseSetting reads "func.key=value", as `wind set` is given it. The value
// is taken as the person would mean it: a number, True, False or None as
// themselves, and anything else as a string, so `power.lock_after=15m`
// works without shell-quoting quotes. An empty value is the empty string
// (lock_after= is "never").
func ParseSetting(arg string) (Setting, error) {
	path, value, ok := strings.Cut(arg, "=")
	fn, key, ok2 := strings.Cut(path, ".")
	if !ok || !ok2 || fn == "" || key == "" {
		return Setting{}, fmt.Errorf("%q should look like desktop.scale=1.5", arg)
	}
	if _, ok := settable[fn]; !ok {
		return Setting{}, fmt.Errorf("%s(…) can't be set this way (only system, desktop, plane, look, power and companion)", fn)
	}
	if !syntaxIdent(key) {
		return Setting{}, fmt.Errorf("%q isn't a setting name", key)
	}
	return Setting{Func: fn, Key: key, Value: literal(value)}, nil
}

// literal turns what was typed into Starlark source.
func literal(v string) string {
	switch v {
	case "True", "False", "None":
		return v
	}
	if _, err := strconv.ParseFloat(v, 64); err == nil && v != "" {
		return v
	}
	return strconv.Quote(v)
}

// syntaxIdent reports whether s is a plain name.
func syntaxIdent(s string) bool {
	for i, r := range s {
		if !(r == '_' || r >= 'a' && r <= 'z' || r >= 'A' && r <= 'Z' || i > 0 && r >= '0' && r <= '9') {
			return false
		}
	}
	return s != ""
}

// Set applies settings to config.star's source and returns the new source.
// A keyword already given has its value replaced; one that isn't is added
// to the call; a call that isn't there at all is added (plane(…) and
// look(…) inside desktop(…), the others as a new line at the end). The
// result isn't checked here; the caller loads it before saving it.
func Set(name string, src []byte, settings []Setting) ([]byte, error) {
	for _, s := range settings {
		var err error
		if src, err = setOne(name, src, s); err != nil {
			return nil, err
		}
	}
	return src, nil
}

func setOne(name string, src []byte, s Setting) ([]byte, error) {
	f, err := fileOpts.Parse(name, src, syntax.RetainComments)
	if err != nil {
		return nil, err
	}
	// The value must itself be one expression, so nothing else can be
	// slipped into the file through it.
	if _, err := fileOpts.ParseExpr("value", s.Value, 0); err != nil {
		return nil, fmt.Errorf("%s.%s: %q isn't a value: %v", s.Func, s.Key, s.Value, err)
	}
	lines := lineStarts(src)

	call := findCall(f, s.Func)
	if call != nil {
		// Replace the keyword's value if it's there.
		for _, a := range call.Args {
			b, ok := a.(*syntax.BinaryExpr)
			if !ok || b.Op != syntax.EQ {
				continue
			}
			if id, ok := b.X.(*syntax.Ident); ok && id.Name == s.Key {
				start, end := b.Y.Span()
				return splice(src, offset(src, lines, start), offset(src, lines, end), s.Value), nil
			}
		}
		// Otherwise add it before the closing bracket.
		return addArg(src, offset(src, lines, call.Rparen), len(call.Args) > 0, s.Key+" = "+s.Value), nil
	}

	// No such call. plane(…) and look(…) are added inside desktop(…)
	// (adding desktop(…) first if need be).
	if parent := settable[s.Func]; parent != "" {
		pf, pk, _ := strings.Cut(parent, ".")
		return setOne(name, src, Setting{Func: pf, Key: pk, Value: s.Func + "(" + s.Key + " = " + s.Value + ")"})
	}
	// The others go at the end as statements of their own.
	var b bytes.Buffer
	b.Write(src)
	if len(src) > 0 && !bytes.HasSuffix(src, []byte("\n")) {
		b.WriteByte('\n')
	}
	fmt.Fprintf(&b, "\n%s(%s = %s)\n", s.Func, s.Key, s.Value)
	return b.Bytes(), nil
}

// findCall finds the first call of fn anywhere in the file: as a statement,
// or as an argument of another call (plane(…) inside desktop(…)).
func findCall(f *syntax.File, fn string) *syntax.CallExpr {
	var found *syntax.CallExpr
	syntax.Walk(f, func(n syntax.Node) bool {
		if found != nil {
			return false
		}
		if c, ok := n.(*syntax.CallExpr); ok {
			if id, ok := c.Fn.(*syntax.Ident); ok && id.Name == fn {
				found = c
				return false
			}
		}
		return true
	})
	return found
}

// addArg adds an argument just before a call's closing bracket at rparen,
// in the call's own style: on a line of its own, indented like the line
// above, when the call is spread over lines (as the installer writes them),
// or after a comma on the same line when it isn't.
func addArg(src []byte, rparen int, hasArgs bool, arg string) []byte {
	lineStart := bytes.LastIndexByte(src[:rparen], '\n') + 1
	before := src[lineStart:rparen]
	if len(bytes.TrimSpace(before)) == 0 && lineStart > 0 {
		// ")" on its own line: the arguments are one to a line, each ending
		// in a comma. Indent like the previous line.
		prevStart := bytes.LastIndexByte(src[:lineStart-1], '\n') + 1
		prev := src[prevStart : lineStart-1]
		indent := prev[:len(prev)-len(bytes.TrimLeft(prev, " \t"))]
		ins := string(indent) + arg + ",\n"
		if !hasArgs {
			ins = "    " + arg + ",\n"
		}
		// A last argument without its trailing comma gets one.
		trimmed := bytes.TrimRight(src[:lineStart-1], " \t")
		if hasArgs && len(trimmed) > 0 && trimmed[len(trimmed)-1] != ',' && trimmed[len(trimmed)-1] != '(' {
			return splice(splice(src, lineStart, lineStart, ins), len(trimmed), len(trimmed), ",")
		}
		return splice(src, lineStart, lineStart, ins)
	}
	// All on one line.
	trimmed := bytes.TrimRight(src[:rparen], " \t\n")
	switch {
	case !hasArgs:
		return splice(src, rparen, rparen, arg)
	case trimmed[len(trimmed)-1] == ',':
		return splice(src, rparen, rparen, " "+arg)
	default:
		return splice(src, len(trimmed), len(trimmed), ", "+arg)
	}
}

// lineStarts are the byte offsets where each line begins.
func lineStarts(src []byte) []int {
	starts := []int{0}
	for i, c := range src {
		if c == '\n' {
			starts = append(starts, i+1)
		}
	}
	return starts
}

// offset turns a parser position (line, and column counted in runes) into
// a byte offset in src.
func offset(src []byte, lines []int, p syntax.Position) int {
	i := lines[p.Line-1]
	for col := int32(1); col < p.Col && i < len(src); col++ {
		_, n := utf8.DecodeRune(src[i:])
		i += n
	}
	return i
}

// splice replaces src[start:end] with s.
func splice(src []byte, start, end int, s string) []byte {
	out := make([]byte, 0, len(src)-(end-start)+len(s))
	out = append(out, src[:start]...)
	out = append(out, s...)
	return append(out, src[end:]...)
}

// SetPassword sets one person's password_hash in config.star's source: in
// the user(…) call whose first argument is their name, replacing the value
// if it's there and adding it if not. The rest of the file is untouched.
// The hash is written as a string, so nothing else can be slipped in.
func SetPassword(name string, src []byte, user, hash string) ([]byte, error) {
	f, err := fileOpts.Parse(name, src, syntax.RetainComments)
	if err != nil {
		return nil, err
	}
	var call *syntax.CallExpr
	syntax.Walk(f, func(n syntax.Node) bool {
		c, ok := n.(*syntax.CallExpr)
		if call != nil || !ok {
			return call == nil
		}
		if id, ok := c.Fn.(*syntax.Ident); ok && id.Name == "user" && len(c.Args) > 0 {
			if lit, ok := c.Args[0].(*syntax.Literal); ok && lit.Value == user {
				call = c
			}
		}
		return true
	})
	if call == nil {
		return nil, fmt.Errorf("config.star has no user(%q)", user)
	}
	value := strconv.Quote(hash)
	lines := lineStarts(src)
	for _, a := range call.Args {
		b, ok := a.(*syntax.BinaryExpr)
		if !ok || b.Op != syntax.EQ {
			continue
		}
		if id, ok := b.X.(*syntax.Ident); ok && id.Name == "password_hash" {
			start, end := b.Y.Span()
			return splice(src, offset(src, lines, start), offset(src, lines, end), value), nil
		}
	}
	return addArg(src, offset(src, lines, call.Rparen), true, "password_hash = "+value), nil
}
