package jewel

// syntax.go colours the text. It is a small hand-written lexer per language
// rather than a general grammar engine: Jewel only needs to tell keywords,
// strings, comments, numbers and calls apart, and to know, at the start of
// each line, whether it's still inside something that spans lines (a Go
// raw string or block comment, a Starlark triple-quoted string).

import (
	"path/filepath"
	"strings"
	"unicode"
)

// Lang is the language a file is coloured as.
type Lang int

const (
	Plain Lang = iota
	Go
	Starlark // also Python, which it is a dialect of
	Shell
)

// Name is shown in the title bar.
func (l Lang) Name() string {
	return [...]string{"Text", "Go", "Starlark", "Shell"}[l]
}

// LangFor picks a language from a file's name, or, with no telling
// extension, from a #! line at its top.
func LangFor(path, firstLine string) Lang {
	switch strings.ToLower(filepath.Ext(path)) {
	case ".go":
		return Go
	case ".star", ".bzl", ".sky", ".py":
		return Starlark
	case ".sh", ".bash", ".ksh":
		return Shell
	}
	switch filepath.Base(path) {
	case "BUILD", "WORKSPACE":
		return Starlark
	case ".bashrc", ".profile", ".bash_profile", "PKGBUILD":
		return Shell
	}
	if strings.HasPrefix(firstLine, "#!") {
		switch {
		case strings.Contains(firstLine, "python"):
			return Starlark
		case strings.Contains(firstLine, "sh"):
			return Shell
		}
	}
	return Plain
}

// Class is what a character is, for colouring.
type Class uint8

const (
	cText Class = iota
	cKeyword
	cString
	cComment
	cNumber // also true, false, nil, None and the like
	cCall   // a name followed by "(": in config.star, every section
)

// lexState is what's still open at the end of a line.
type lexState uint8

const (
	open0       lexState = iota // nothing
	openBlock                   // Go /* … */
	openRaw                     // Go `…`
	openTriple2                 // Starlark """…"""
	openTriple1                 // Starlark '''…'''
)

var keywords = map[Lang]map[string]bool{
	Go: set("break case chan const continue default defer else fallthrough for func go goto if import interface map package range return select struct switch type var"),
	Starlark: set("and break continue def elif else for if in lambda load not or pass return while " +
		"class except finally from global import is nonlocal raise try with yield async await"),
	Shell: set("if then else elif fi case esac for while until do done in function select time return exit export local readonly set unset shift break continue exec eval source trap"),
}

var literals = map[Lang]map[string]bool{
	Go:       set("true false nil iota"),
	Starlark: set("True False None"),
	Shell:    set("true false"),
}

func set(words string) map[string]bool {
	m := map[string]bool{}
	for _, w := range strings.Fields(words) {
		m[w] = true
	}
	return m
}

// Highlighter colours one buffer, keeping the state at the start of each
// line so drawing a screenful only means lexing from the first changed
// line, not from the top every time.
type Highlighter struct {
	Lang  Lang
	start []lexState // start[i]: what's open as line i begins
}

// Line returns a class for every character of line i.
func (h *Highlighter) Line(b *Buffer, i int) []Class {
	h.update(b, i)
	cls, _ := lexLine(h.Lang, []rune(b.Lines[i]), h.start[i])
	return cls
}

// update makes start valid up to line i, from the first line edited.
func (h *Highlighter) update(b *Buffer, i int) {
	if b.dirtyFrom < len(h.start) {
		h.start = h.start[:max(b.dirtyFrom, 0)]
	}
	if len(h.start) == 0 {
		h.start = append(h.start, open0)
	}
	for len(h.start) <= i {
		l := len(h.start) - 1
		_, end := lexLine(h.Lang, []rune(b.Lines[l]), h.start[l])
		h.start = append(h.start, end)
	}
	b.dirtyFrom = len(h.start)
}

// lexLine classes one line's characters, starting in state st, and
// returns the state at its end.
func lexLine(lang Lang, s []rune, st lexState) ([]Class, lexState) {
	cls := make([]Class, len(s))
	if lang == Plain {
		return cls, open0
	}
	fill := func(from, to int, c Class) {
		for k := from; k < to && k < len(cls); k++ {
			cls[k] = c
		}
	}
	at := func(k int, lit string) bool { return strings.HasPrefix(string(s[k:min(len(s), k+len(lit))]), lit) }

	i := 0
	// Finish whatever the line began inside.
	switch st {
	case openBlock, openRaw, openTriple2, openTriple1:
		end := map[lexState]string{openBlock: "*/", openRaw: "`", openTriple2: `"""`, openTriple1: "'''"}[st]
		c := cString
		if st == openBlock {
			c = cComment
		}
		j := indexFrom(s, end, 0)
		if j < 0 {
			fill(0, len(s), c)
			return cls, st
		}
		fill(0, j+len([]rune(end)), c)
		i = j + len([]rune(end))
	}

	for i < len(s) {
		r := s[i]
		switch {
		// Comments to the end of the line.
		case (lang == Go && at(i, "//")) || (lang != Go && r == '#' && (lang != Shell || i == 0 || !wordRune(s[i-1]) && s[i-1] != '$')):
			fill(i, len(s), cComment)
			return cls, open0
		case lang == Go && at(i, "/*"):
			j := indexFrom(s, "*/", i+2)
			if j < 0 {
				fill(i, len(s), cComment)
				return cls, openBlock
			}
			fill(i, j+2, cComment)
			i = j + 2
		case lang == Go && r == '`':
			j := indexFrom(s, "`", i+1)
			if j < 0 {
				fill(i, len(s), cString)
				return cls, openRaw
			}
			fill(i, j+1, cString)
			i = j + 1
		case lang == Starlark && (at(i, `"""`) || at(i, "'''")):
			q := string(s[i : i+3])
			j := indexFrom(s, q, i+3)
			if j < 0 {
				fill(i, len(s), cString)
				if q == `"""` {
					return cls, openTriple2
				}
				return cls, openTriple1
			}
			fill(i, j+3, cString)
			i = j + 3
		case r == '"' || r == '\'':
			// A one-line string, with backslash escapes. (In Go a single
			// quote is a rune literal, coloured the same.) In shell, a
			// single-quoted string has no escapes.
			j := i + 1
			for j < len(s) && s[j] != r {
				if s[j] == '\\' && !(lang == Shell && r == '\'') {
					j++
				}
				j++
			}
			fill(i, min(j+1, len(s)), cString)
			i = j + 1
		case lang == Shell && r == '$':
			// A variable: $name, ${…}, $1, $?.
			j := i + 1
			if j < len(s) && s[j] == '{' {
				for j < len(s) && s[j] != '}' {
					j++
				}
				j++
			} else {
				for j < len(s) && (wordRune(s[j]) || (j == i+1 && strings.ContainsRune("?@#*!$-", s[j]))) {
					j++
				}
			}
			fill(i, min(j, len(s)), cNumber)
			i = max(j, i+1)
		case unicode.IsDigit(r) && (i == 0 || !wordRune(s[i-1])):
			j := i
			for j < len(s) && (wordRune(s[j]) || s[j] == '.') {
				j++
			}
			fill(i, j, cNumber)
			i = j
		case wordRune(r):
			j := i
			for j < len(s) && (wordRune(s[j]) || (lang == Shell && s[j] == '-')) {
				j++
			}
			w := string(s[i:j])
			switch {
			case keywords[lang][w]:
				fill(i, j, cKeyword)
			case literals[lang][w]:
				fill(i, j, cNumber)
			case lang == Starlark && j < len(s) && s[j] == '(':
				fill(i, j, cCall)
			}
			i = j
		default:
			i++
		}
	}
	return cls, open0
}

// wordRune is a character a name can contain.
func wordRune(r rune) bool { return r == '_' || unicode.IsLetter(r) || unicode.IsDigit(r) }

// indexFrom finds lit in s at or after from, as a rune index, or -1.
func indexFrom(s []rune, lit string, from int) int {
	if from > len(s) {
		return -1
	}
	j := strings.Index(string(s[from:]), lit)
	if j < 0 {
		return -1
	}
	return from + len([]rune(string(s[from:])[:j]))
}
