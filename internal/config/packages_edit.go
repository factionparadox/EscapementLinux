package config

import (
	"bytes"
	"regexp"
	"strconv"

	"go.starlark.net/syntax"
)

// packages_edit.go adds names to config.star's packages(…) and takes them
// out, for `wind add` and `wind remove`, touching nothing else: comments,
// groups and layout stay as the person wrote them.
//
// Names that wind add adds go in one packages(…) of its own, under a
// comment saying so, at the end of the file (made the first time). The
// person can move them into a group of their own whenever they like;
// wind remove finds a name in any packages(…) call.

// addedMark is the comment above wind add's packages(…).
const addedMark = "# Added with wind add (move them anywhere you like)"

// pkgCall is one packages(…) call and the names in it.
type pkgCall struct {
	call  *syntax.CallExpr
	names map[string]*syntax.Literal
}

// packageCalls finds every packages(…) statement.
func packageCalls(f *syntax.File) []pkgCall {
	var out []pkgCall
	for _, st := range f.Stmts {
		e, ok := st.(*syntax.ExprStmt)
		if !ok {
			continue
		}
		c, ok := e.X.(*syntax.CallExpr)
		if !ok {
			continue
		}
		if id, ok := c.Fn.(*syntax.Ident); !ok || id.Name != "packages" {
			continue
		}
		pc := pkgCall{call: c, names: map[string]*syntax.Literal{}}
		for _, a := range c.Args {
			if lit, ok := a.(*syntax.Literal); ok && lit.Token == syntax.STRING {
				pc.names[lit.Value.(string)] = lit
			}
		}
		out = append(out, pc)
	}
	return out
}

// AddPackages adds names to config.star's source. Names already in a
// packages(…) are left as they are and not returned in added.
func AddPackages(name string, src []byte, names []string) (out []byte, added []string, err error) {
	f, err := fileOpts.Parse(name, src, syntax.RetainComments)
	if err != nil {
		return nil, nil, err
	}
	calls := packageCalls(f)
	listed := map[string]bool{}
	for _, c := range calls {
		for n := range c.names {
			listed[n] = true
		}
	}
	for _, n := range names {
		if !listed[n] {
			added = append(added, n)
			listed[n] = true
		}
	}
	if len(added) == 0 {
		return src, nil, nil
	}

	// wind add's own call: the packages(…) right under its comment.
	lines := lineStarts(src)
	var mine *syntax.CallExpr
	for _, c := range calls {
		start, _ := c.call.Span()
		at := offset(src, lines, start)
		if bytes.HasSuffix(bytes.TrimRight(src[:at], " \t\n"), []byte(addedMark)) {
			mine = c.call
		}
	}
	if mine == nil {
		var b bytes.Buffer
		b.Write(src)
		if len(src) > 0 && !bytes.HasSuffix(src, []byte("\n")) {
			b.WriteByte('\n')
		}
		b.WriteString("\n" + addedMark + "\npackages(")
		for i, n := range added {
			if i > 0 {
				b.WriteString(", ")
			}
			b.WriteString(strconv.Quote(n))
		}
		b.WriteString(")\n")
		return b.Bytes(), added, nil
	}

	// Into it, after its last name, in its own style.
	quoted := make([]string, len(added))
	for i, n := range added {
		quoted[i] = strconv.Quote(n)
	}
	rparen := offset(src, lines, mine.Rparen)
	if len(mine.Args) == 0 {
		return splice(src, rparen, rparen, joinComma(quoted)), added, nil
	}
	_, lastEnd := mine.Args[len(mine.Args)-1].Span()
	end := offset(src, lines, lastEnd)
	lineStart := bytes.LastIndexByte(src[:rparen], '\n') + 1
	if len(bytes.TrimSpace(src[lineStart:rparen])) == 0 {
		// One name to a line: a line each, indented like the last.
		lastLine := bytes.LastIndexByte(src[:end], '\n') + 1
		indent := src[lastLine : lastLine+len(src[lastLine:end])-len(bytes.TrimLeft(src[lastLine:end], " \t"))]
		var ins bytes.Buffer
		for _, q := range quoted {
			ins.Write(indent)
			ins.WriteString(q + ",\n")
		}
		out := splice(src, lineStart, lineStart, ins.String())
		if !followedByComma(src, end) {
			out = splice(out, end, end, ",")
		}
		return out, added, nil
	}
	return splice(src, end, end, ", "+joinComma(quoted)), added, nil
}

// RemovePackages takes names out of every packages(…) they're in. A call
// left empty goes too, with wind add's comment if it was that one.
// missing are the names no packages(…) had.
func RemovePackages(name string, src []byte, names []string) (out []byte, removed, missing []string, err error) {
	out = src
	for _, n := range names {
		var ok bool
		if out, ok, err = removeOne(name, out, n); err != nil {
			return nil, nil, nil, err
		}
		if ok {
			removed = append(removed, n)
		} else {
			missing = append(missing, n)
		}
	}
	return out, removed, missing, nil
}

// removeOne takes one name out of the first packages(…) that has it.
func removeOne(name string, src []byte, n string) ([]byte, bool, error) {
	f, err := fileOpts.Parse(name, src, syntax.RetainComments)
	if err != nil {
		return nil, false, err
	}
	lines := lineStarts(src)
	for _, c := range packageCalls(f) {
		lit, ok := c.names[n]
		if !ok {
			continue
		}
		if len(c.call.Args) == 1 {
			// The call's only name: the whole statement goes, and wind
			// add's comment above it if it's that one.
			start, end := c.call.Span()
			s, e := offset(src, lines, start), offset(src, lines, end)
			s = bytes.LastIndexByte(src[:s], '\n') + 1
			if nl := bytes.IndexByte(src[e:], '\n'); nl >= 0 {
				e += nl + 1
			} else {
				e = len(src)
			}
			before := bytes.TrimRight(src[:s], "\n")
			if bytes.HasSuffix(before, []byte(addedMark)) {
				// The mark too, and the blank line wind add put above it.
				s = len(before) - len(addedMark)
				if kept := bytes.TrimRight(src[:s], "\n"); len(kept) < s {
					s = len(kept) + 1
				}
			}
			return splice(src, s, e, ""), true, nil
		}
		start, end := lit.Span()
		s, e := offset(src, lines, start), offset(src, lines, end)
		lineStart := bytes.LastIndexByte(src[:s], '\n') + 1
		lineEnd := len(src)
		if nl := bytes.IndexByte(src[e:], '\n'); nl >= 0 {
			lineEnd = e + nl + 1
		}
		if len(bytes.TrimSpace(src[lineStart:s])) == 0 && ownLineRest.Match(src[e:lineEnd]) {
			// On a line of its own (with its comma and comment, if any):
			// the line goes.
			return splice(src, lineStart, lineEnd, ""), true, nil
		}
		// Among others on a line: the name and one comma beside it.
		if j := skipSpace(src, e); j < len(src) && src[j] == ',' {
			return splice(src, s, skipSpace(src, j+1), ""), true, nil
		}
		k := s
		for k > 0 && (src[k-1] == ' ' || src[k-1] == '\t') {
			k--
		}
		if k > 0 && src[k-1] == ',' {
			return splice(src, k-1, e, ""), true, nil
		}
		return splice(src, s, e, ""), true, nil
	}
	return src, false, nil
}

// ownLineRest is what may follow a name alone on its line: its comma and
// a comment, either or both.
var ownLineRest = regexp.MustCompile(`^[ \t]*,?[ \t]*(#.*)?\n?$`)

// followedByComma reports whether the next thing after i, past spaces,
// is a comma.
func followedByComma(src []byte, i int) bool {
	j := skipSpace(src, i)
	return j < len(src) && src[j] == ','
}

// skipSpace moves past spaces and tabs (not newlines).
func skipSpace(src []byte, i int) int {
	for i < len(src) && (src[i] == ' ' || src[i] == '\t') {
		i++
	}
	return i
}

func joinComma(q []string) string {
	var b bytes.Buffer
	for i, s := range q {
		if i > 0 {
			b.WriteString(", ")
		}
		b.WriteString(s)
	}
	return b.String()
}
