package main

// systemd-escape: turning any text into something usable in a unit's
// name, and back. Scripts use it to build names like
// "mnt-my\x20disk.mount" from a path. It follows systemd.unit(5)'s rules:
//
//   - "/" becomes "-";
//   - letters, digits, ":", "_" and "." are kept, except a "." at the start;
//   - anything else, "-" included, becomes \xNN for each of its bytes.
//
// --path first tidies a path (no slashes at either end, none doubled;
// "/" alone is "-"); --unescape reverses the escaping; --suffix=S and
// --template=T@.S add a unit's kind or put the result in a template.

import (
	"fmt"
	"os"
	"strconv"
	"strings"
)

func systemdEscape(args []string) int {
	path, unescape, mangle := false, false, false
	suffix, template := "", ""
	var words []string
	for i := 0; i < len(args); i++ {
		s := args[i]
		switch {
		case s == "-p" || s == "--path":
			path = true
		case s == "-u" || s == "--unescape":
			unescape = true
		case s == "-m" || s == "--mangle":
			mangle = true
		case strings.HasPrefix(s, "--suffix="):
			suffix = strings.TrimPrefix(s, "--suffix=")
		case s == "--suffix" && i+1 < len(args):
			i++
			suffix = args[i]
		case strings.HasPrefix(s, "--template="):
			template = strings.TrimPrefix(s, "--template=")
		case s == "--template" && i+1 < len(args):
			i++
			template = args[i]
		case s == "--":
			words = append(words, args[i+1:]...)
			i = len(args)
		default:
			words = append(words, s)
		}
	}
	if len(words) == 0 {
		fmt.Fprintln(os.Stderr, "systemd-escape: what to escape? systemd-escape [OPTIONS] TEXT…")
		return 1
	}
	out := make([]string, len(words))
	for i, w := range words {
		switch {
		case unescape:
			u, err := unescapeUnit(w, path)
			if err != nil {
				fmt.Fprintf(os.Stderr, "systemd-escape: %q: %v\n", w, err)
				return 1
			}
			out[i] = u
		case mangle:
			out[i] = w // already a unit's name: left as it is
			if !strings.Contains(w, ".") {
				out[i] += ".service"
			}
		default:
			if path {
				w = tidyPath(w)
			}
			e := escapeUnit(w)
			switch {
			case template != "":
				at := strings.Index(template, "@")
				if at < 0 {
					fmt.Fprintf(os.Stderr, "systemd-escape: %q isn't a template (NAME@.KIND)\n", template)
					return 1
				}
				e = template[:at+1] + e + template[at+1:]
			case suffix != "":
				e += "." + suffix
			}
			out[i] = e
		}
	}
	fmt.Println(strings.Join(out, " "))
	return 0
}

// tidyPath makes a path ready to escape: "/" alone becomes "", slashes
// at either end are dropped, and doubled slashes made single.
func tidyPath(p string) string {
	parts := strings.FieldsFunc(p, func(r rune) bool { return r == '/' })
	return strings.Join(parts, "/")
}

// escapeUnit escapes text by systemd's rules (see the top of the file).
func escapeUnit(s string) string {
	if s == "" {
		return "-" // the root, "/", as a path
	}
	var b strings.Builder
	for i := 0; i < len(s); i++ {
		c := s[i]
		switch {
		case c == '/':
			b.WriteByte('-')
		case c == '.' && i == 0:
			fmt.Fprintf(&b, `\x%02x`, c)
		case c >= 'a' && c <= 'z', c >= 'A' && c <= 'Z', c >= '0' && c <= '9', c == ':', c == '_', c == '.':
			b.WriteByte(c)
		default:
			fmt.Fprintf(&b, `\x%02x`, c)
		}
	}
	return b.String()
}

// unescapeUnit reverses escapeUnit; with path, it gives back a path
// starting with "/".
func unescapeUnit(s string, path bool) (string, error) {
	var b strings.Builder
	for i := 0; i < len(s); i++ {
		c := s[i]
		switch {
		case c == '-':
			b.WriteByte('/')
		case c == '\\' && i+3 < len(s) && s[i+1] == 'x':
			n, err := strconv.ParseUint(s[i+2:i+4], 16, 8)
			if err != nil {
				return "", fmt.Errorf(`a bad \x escape`)
			}
			b.WriteByte(byte(n))
			i += 3
		default:
			b.WriteByte(c)
		}
	}
	u := b.String()
	if path {
		if u == "/" {
			return "/", nil
		}
		u = "/" + u
	}
	return u, nil
}
