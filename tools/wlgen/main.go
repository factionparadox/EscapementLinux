// wlgen generates Titanium's Go code for a Wayland protocol: it runs
// go-wayland-scanner on the protocol's XML, then corrects what the scanner
// gets wrong for a window manager, and points the code at Titanium's own
// Wayland client (internal/titanium/wl).
//
//	go install github.com/rajveermalviya/go-wayland/cmd/go-wayland-scanner@latest
//	go run ./tools/wlgen -i internal/titanium/river/protocols/river-window-management-v1.xml \
//	    -o internal/titanium/river/wm.go -pkg river -prefix river_ -suffix _v1
//
// The corrections:
//
//   - Object arguments in events are looked up with wl.Object, which
//     returns nil for a null object (the scanner's code panics on one) and
//     creates the object for a new_id the compositor chose (river creates
//     every window, output and seat itself; the scanner assumes the client
//     made them all).
//   - Each type says which of its events carry a file descriptor
//     (EventTakesFd), so the connection hands one over only to those.
package main

import (
	"encoding/xml"
	"flag"
	"fmt"
	"go/format"
	"log"
	"os"
	"os/exec"
	"regexp"
	"strings"
)

// The protocol XML, as much of it as wlgen needs.
type protocol struct {
	Interfaces []struct {
		Name   string `xml:"name,attr"`
		Events []struct {
			Args []struct {
				Type string `xml:"type,attr"`
			} `xml:"arg"`
		} `xml:"event"`
	} `xml:"interface"`
}

const wlImport = "github.com/factionparadox/EscapementLinux/internal/titanium/wl"

func main() {
	in := flag.String("i", "", "the protocol's XML file")
	out := flag.String("o", "", "the Go file to write")
	pkg := flag.String("pkg", "", "the Go package name")
	prefix := flag.String("prefix", "", "interface-name prefix to drop (river_)")
	suffix := flag.String("suffix", "", "interface-name suffix to drop (_v1)")
	flag.Parse()
	if *in == "" || *out == "" || *pkg == "" {
		flag.Usage()
		os.Exit(2)
	}

	// The scanner's own output first.
	args := []string{"-i", *in, "-o", *out, "-pkg", *pkg, "-prefix", *prefix}
	if *suffix != "" {
		args = append(args, "-suffix", *suffix)
	}
	if b, err := exec.Command("go-wayland-scanner", args...).CombinedOutput(); err != nil {
		log.Fatalf("go-wayland-scanner: %v\n%s", err, b)
	}
	src, err := os.ReadFile(*out)
	if err != nil {
		log.Fatal(err)
	}
	code := string(src)

	// Titanium's client, not go-wayland's. The core protocol's own package
	// is wl itself, so there the qualifier goes entirely.
	core := *pkg == "wl"
	code = strings.Replace(code, `"github.com/rajveermalviya/go-wayland/wayland/client"`, `"`+wlImport+`"`, 1)
	if core {
		code = strings.Replace(code, `import "`+wlImport+`"`, "", 1)
		code = strings.ReplaceAll(code, "client.", "")
	} else {
		code = strings.ReplaceAll(code, "client.", "wl.")
	}

	// Object arguments in events, through wl.Object.
	q := "wl."
	if core {
		q = ""
	}
	lookup := regexp.MustCompile(`(\w+(?:\.\w+)?) = i\.Context\(\)\.GetProxy\(` + regexp.QuoteMeta(q) + `Uint32\(data\[l : l\+4\]\)\)\.\(\*(\w+)\)`)
	code = lookup.ReplaceAllString(code, `$1 = `+q+`Object(i.Context(), `+q+`Uint32(data[l:l+4]), func() *$2 { return &$2{} })`)

	// Which events carry a file descriptor.
	raw, err := os.ReadFile(*in)
	if err != nil {
		log.Fatal(err)
	}
	var p protocol
	if err := xml.Unmarshal(raw, &p); err != nil {
		log.Fatal(err)
	}
	var b strings.Builder
	b.WriteString("\n// EventTakesFd methods: which events carry a file descriptor (see\n// wl.FdEvents). Written by tools/wlgen.\n")
	for _, iface := range p.Interfaces {
		var ops []string
		for op, ev := range iface.Events {
			for _, a := range ev.Args {
				if a.Type == "fd" {
					ops = append(ops, fmt.Sprint(op))
				}
			}
		}
		name := goName(iface.Name, *prefix, *suffix)
		cond := "false"
		if len(ops) > 0 {
			cond = "op == " + strings.Join(ops, " || op == ")
		}
		fmt.Fprintf(&b, "\nfunc (i *%s) EventTakesFd(op uint32) bool { return %s }\n", name, cond)
	}
	code += b.String()

	formatted, err := format.Source([]byte(code))
	if err != nil {
		log.Fatalf("formatting the result: %v", err)
	}
	if err := os.WriteFile(*out, formatted, 0o644); err != nil {
		log.Fatal(err)
	}
}

// goName is the scanner's Go name for an interface: the prefix and suffix
// dropped, the rest in CamelCase (river_window_v1 → Window).
func goName(name, prefix, suffix string) string {
	name = strings.TrimSuffix(strings.TrimPrefix(name, prefix), suffix)
	var b strings.Builder
	for _, part := range strings.Split(name, "_") {
		if part != "" {
			b.WriteString(strings.ToUpper(part[:1]) + part[1:])
		}
	}
	return b.String()
}
