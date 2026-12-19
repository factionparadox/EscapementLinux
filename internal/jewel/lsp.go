package jewel

// lsp.go speaks the Language Server Protocol to gopls, Go's own language
// server: problems shown as you type, suggestions after a ".", gd to go to
// where something is defined, K for what something is, and gofmt's layout
// on saving.
//
// One server runs per Go module (the folder with go.mod), started when the
// first file in it opens. It's JSON-RPC over the server's stdin and stdout,
// each message preceded by a Content-Length header. The whole text is sent
// on each change (simple, and quick enough for source files).
//
// Positions in the protocol count UTF-16 code units; Jewel counts
// characters, so columns are converted both ways.

import (
	"bufio"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/url"
	"os"
	"os/exec"
	"path/filepath"
	"strconv"
	"strings"
	"sync"
	"time"
	"unicode/utf16"
)

// server is one running language server.
type server struct {
	root string
	cmd  *exec.Cmd
	in   io.WriteCloser
	e    *Editor

	mu      sync.Mutex
	nextID  int
	waiting map[int]chan reply
	ready   bool
	queue   []*Doc // opened before the server was ready
	open    map[*Doc]bool
	dead    bool
}

type reply struct {
	result json.RawMessage
	err    error
}

// lspPos is a protocol position.
type lspPos struct {
	Line      int `json:"line"`
	Character int `json:"character"`
}

type lspRange struct {
	Start lspPos `json:"start"`
	End   lspPos `json:"end"`
}

// rootFor is the folder a Go file's server serves: its module's.
func rootFor(path string) string {
	dir := filepath.Dir(path)
	for d := dir; ; d = filepath.Dir(d) {
		if _, err := os.Stat(filepath.Join(d, "go.mod")); err == nil {
			return d
		}
		if d == filepath.Dir(d) {
			return dir
		}
	}
}

// serverFor is the running server for a document, or nil.
func (e *Editor) serverFor(d *Doc) *server {
	if d.HL.Lang != Go || d.Path == "" {
		return nil
	}
	s := e.servers[rootFor(d.Path)]
	if s == nil || s.dead {
		return nil
	}
	return s
}

// lspOpen tells the document's server (starting one if needed) that it's
// open.
func (e *Editor) lspOpen(d *Doc) {
	if d.HL.Lang != Go || d.Path == "" {
		return
	}
	root := rootFor(d.Path)
	s := e.servers[root]
	if s == nil {
		gopls, err := exec.LookPath("gopls")
		if err != nil {
			return // no gopls: Go is still coloured and checked on saving
		}
		s = &server{root: root, e: e, waiting: map[int]chan reply{}, open: map[*Doc]bool{}}
		if err := s.start(gopls); err != nil {
			e.say(true, "gopls didn't start: %v", err)
			return
		}
		e.servers[root] = s
	}
	s.mu.Lock()
	ready := s.ready
	if !ready {
		s.queue = append(s.queue, d)
	}
	s.mu.Unlock()
	if ready {
		s.didOpen(d)
	}
}

// lspClose tells the server a document is closed.
func (e *Editor) lspClose(d *Doc) {
	if s := e.serverFor(d); s != nil && s.open[d] {
		s.notify("textDocument/didClose", map[string]any{"textDocument": map[string]string{"uri": uri(d.Path)}})
		delete(s.open, d)
	}
}

// lspSync sends a document's text if it's changed since the server saw it.
func (e *Editor) lspSync(d *Doc) {
	s := e.serverFor(d)
	if s == nil || !s.open[d] || sameLines(d.sent, d.Buf.Lines) {
		return
	}
	d.version++
	d.sent = d.Buf.Lines
	s.notify("textDocument/didChange", map[string]any{
		"textDocument":   map[string]any{"uri": uri(d.Path), "version": d.version},
		"contentChanges": []map[string]string{{"text": d.Buf.Text()}},
	})
}

// sameLines reports whether two line slices are the very same (an edit
// always makes a new one).
func sameLines(a, b []string) bool {
	return len(a) == len(b) && (len(a) == 0 || &a[0] == &b[0])
}

// lspSaved tells the server a document was saved.
func (e *Editor) lspSaved(d *Doc) {
	if s := e.serverFor(d); s != nil && s.open[d] {
		e.lspSync(d)
		s.notify("textDocument/didSave", map[string]any{"textDocument": map[string]string{"uri": uri(d.Path)}})
	}
}

// formatOnSave lays a Go file out as gofmt would, just before saving, as
// one undo step. It waits a moment for the server; if it's slow, the file
// is saved as it is.
func (e *Editor) formatOnSave(d *Doc) {
	s := e.serverFor(d)
	if s == nil || !s.open[d] {
		return
	}
	e.lspSync(d)
	res, err := s.wait("textDocument/formatting", map[string]any{
		"textDocument": map[string]string{"uri": uri(d.Path)},
		"options":      map[string]any{"tabSize": TabWidth, "insertSpaces": false},
	}, 1500*time.Millisecond)
	if err != nil {
		return
	}
	var edits []struct {
		Range   lspRange `json:"range"`
		NewText string   `json:"newText"`
	}
	if json.Unmarshal(res, &edits) != nil || len(edits) == 0 {
		return
	}
	w := e.Win
	d.Hist.Save(d.Buf, w.Cur, "")
	// From the last to the first, so earlier positions stay right.
	for i := len(edits) - 1; i >= 0; i-- {
		a, b := d.fromLSP(edits[i].Range.Start), d.fromLSP(edits[i].Range.End)
		d.Buf.Delete(a, b)
		d.Buf.Insert(a, edits[i].NewText)
	}
	d.Hist.Break()
	for _, x := range e.Windows() {
		if x.Doc == d {
			x.Cur = d.Buf.Clamp(x.Cur)
		}
	}
}

// lspComplete asks for suggestions at the cursor.
func (e *Editor) lspComplete(d *Doc, from Pos) {
	s := e.serverFor(d)
	if s == nil {
		return
	}
	e.lspSync(d)
	s.request("textDocument/completion", e.docPos(d, e.Win.Cur), func(res json.RawMessage) {
		var list struct {
			Items []json.RawMessage `json:"items"`
		}
		var raw []json.RawMessage
		if json.Unmarshal(res, &list) == nil && list.Items != nil {
			raw = list.Items
		} else {
			json.Unmarshal(res, &raw)
		}
		var items []CompItem
		for _, r := range raw {
			var it struct {
				Label      string `json:"label"`
				Detail     string `json:"detail"`
				InsertText string `json:"insertText"`
				TextEdit   *struct {
					NewText string `json:"newText"`
				} `json:"textEdit"`
			}
			if json.Unmarshal(r, &it) != nil {
				continue
			}
			text := it.InsertText
			if it.TextEdit != nil {
				text = it.TextEdit.NewText
			}
			items = append(items, CompItem{Label: it.Label, Detail: it.Detail, Text: text})
		}
		if len(items) > 0 && e.Win.Doc == d && e.Win.Cur.Line == from.Line {
			e.showCompletion(items, from, "lsp")
		}
	})
}

// definition is gd: go to where the thing under the cursor is defined.
func (e *Editor) definition() {
	d := e.Win.Doc
	s := e.serverFor(d)
	if s == nil {
		e.say(false, "gd needs a language server: gopls, for Go files.")
		return
	}
	e.lspSync(d)
	s.request("textDocument/definition", e.docPos(d, e.Win.Cur), func(res json.RawMessage) {
		var locs []struct {
			URI       string    `json:"uri"`
			Range     lspRange  `json:"range"`
			TargetURI string    `json:"targetUri"`
			Target    *lspRange `json:"targetSelectionRange"`
		}
		if json.Unmarshal(res, &locs) != nil {
			var one struct {
				URI   string   `json:"uri"`
				Range lspRange `json:"range"`
			}
			if json.Unmarshal(res, &one) != nil || one.URI == "" {
				e.say(false, "Not found.")
				return
			}
			locs = append(locs, struct {
				URI       string    `json:"uri"`
				Range     lspRange  `json:"range"`
				TargetURI string    `json:"targetUri"`
				Target    *lspRange `json:"targetSelectionRange"`
			}{URI: one.URI, Range: one.Range})
		}
		if len(locs) == 0 {
			e.say(false, "Not found.")
			return
		}
		l := locs[0]
		u, r := l.URI, l.Range
		if l.TargetURI != "" && l.Target != nil {
			u, r = l.TargetURI, *l.Target
		}
		path := fromURI(u)
		e.Win.Doc.Marks['\''] = e.Win.Cur
		if err := e.open(path); err != nil {
			e.say(true, "%v", err)
			return
		}
		e.jump(e.Win.Doc, e.Win.Doc.fromLSP(r.Start))
	})
}

// Hover is what K shows: a few lines about the thing under the cursor.
type Hover struct {
	Lines []string
	At    Pos
}

// hover is K.
func (e *Editor) hover() {
	d := e.Win.Doc
	s := e.serverFor(d)
	if s == nil {
		e.say(false, "K needs a language server: gopls, for Go files.")
		return
	}
	e.lspSync(d)
	at := e.Win.Cur
	s.request("textDocument/hover", e.docPos(d, at), func(res json.RawMessage) {
		var h struct {
			Contents json.RawMessage `json:"contents"`
		}
		if json.Unmarshal(res, &h) != nil || len(h.Contents) == 0 {
			e.say(false, "Nothing to say about that.")
			return
		}
		var mc struct {
			Value string `json:"value"`
		}
		text := ""
		if json.Unmarshal(h.Contents, &mc) == nil && mc.Value != "" {
			text = mc.Value
		} else {
			json.Unmarshal(h.Contents, &text)
		}
		var lines []string
		for _, l := range strings.Split(text, "\n") {
			if strings.HasPrefix(l, "```") {
				continue // the code fences of its Markdown
			}
			lines = append(lines, strings.TrimRight(l, " "))
		}
		for len(lines) > 0 && lines[len(lines)-1] == "" {
			lines = lines[:len(lines)-1]
		}
		if len(lines) == 0 {
			return
		}
		if len(lines) > 16 {
			lines = append(lines[:15], "…")
		}
		e.Hover = &Hover{Lines: lines, At: at}
	})
}

// docPos is the parameters naming a place in a document.
func (e *Editor) docPos(d *Doc, p Pos) map[string]any {
	return map[string]any{
		"textDocument": map[string]string{"uri": uri(d.Path)},
		"position":     d.toLSP(p),
	}
}

// toLSP and fromLSP convert between Jewel's columns (characters) and the
// protocol's (UTF-16 code units).
func (d *Doc) toLSP(p Pos) lspPos {
	p = d.Buf.Clamp(p)
	r := []rune(d.Buf.Lines[p.Line])[:p.Col]
	return lspPos{p.Line, len(utf16.Encode(r))}
}

func (d *Doc) fromLSP(p lspPos) Pos {
	if p.Line >= len(d.Buf.Lines) {
		return d.Buf.End()
	}
	units := 0
	col := 0
	for _, r := range d.Buf.Lines[p.Line] {
		if units >= p.Character {
			break
		}
		units += len(utf16.Encode([]rune{r}))
		col++
	}
	return Pos{p.Line, col}
}

func uri(path string) string { return (&url.URL{Scheme: "file", Path: path}).String() }

func fromURI(u string) string {
	if p, err := url.Parse(u); err == nil {
		return p.Path
	}
	return strings.TrimPrefix(u, "file://")
}

// ── The server process ───────────────────────────────────────────────────

// start runs the server and introduces Jewel to it.
func (s *server) start(path string) error {
	s.cmd = exec.Command(path)
	s.cmd.Dir = s.root
	var err error
	if s.in, err = s.cmd.StdinPipe(); err != nil {
		return err
	}
	out, err := s.cmd.StdoutPipe()
	if err != nil {
		return err
	}
	if err := s.cmd.Start(); err != nil {
		return err
	}
	go s.read(bufio.NewReader(out))
	s.request("initialize", map[string]any{
		"processId": os.Getpid(),
		"rootUri":   uri(s.root),
		"workspaceFolders": []map[string]string{
			{"uri": uri(s.root), "name": filepath.Base(s.root)},
		},
		"clientInfo": map[string]string{"name": "Jewel"},
		"capabilities": map[string]any{
			"textDocument": map[string]any{
				"publishDiagnostics": map[string]any{},
				"completion":         map[string]any{"completionItem": map[string]any{"snippetSupport": false}},
				"hover":              map[string]any{"contentFormat": []string{"plaintext", "markdown"}},
				"definition":         map[string]any{"linkSupport": true},
				"synchronization":    map[string]any{"didSave": true},
			},
			"workspace": map[string]any{"configuration": true, "workspaceFolders": true},
		},
	}, func(json.RawMessage) {
		s.notify("initialized", map[string]any{})
		s.mu.Lock()
		s.ready = true
		q := s.queue
		s.queue = nil
		s.mu.Unlock()
		for _, d := range q {
			s.didOpen(d)
		}
	})
	return nil
}

// didOpen sends a document's whole text.
func (s *server) didOpen(d *Doc) {
	d.version++
	d.sent = d.Buf.Lines
	s.open[d] = true
	s.notify("textDocument/didOpen", map[string]any{"textDocument": map[string]any{
		"uri": uri(d.Path), "languageId": "go", "version": d.version, "text": d.Buf.Text(),
	}})
}

// send writes one message.
func (s *server) send(msg map[string]any) {
	msg["jsonrpc"] = "2.0"
	b, _ := json.Marshal(msg)
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.dead {
		return
	}
	if _, err := fmt.Fprintf(s.in, "Content-Length: %d\r\n\r\n%s", len(b), b); err != nil {
		s.dead = true
	}
}

// notify sends a notification (no answer expected).
func (s *server) notify(method string, params any) {
	s.send(map[string]any{"method": method, "params": params})
}

// call sends a request and returns where its answer will arrive.
func (s *server) call(method string, params any) chan reply {
	ch := make(chan reply, 1)
	s.mu.Lock()
	s.nextID++
	id := s.nextID
	s.waiting[id] = ch
	s.mu.Unlock()
	s.send(map[string]any{"id": id, "method": method, "params": params})
	return ch
}

// request sends a request and runs done on the editor's loop with the
// answer (not at all if it fails).
func (s *server) request(method string, params any, done func(json.RawMessage)) {
	ch := s.call(method, params)
	go func() {
		select {
		case r := <-ch:
			if r.err == nil {
				s.e.Post(func(*Editor) { done(r.result) })
			}
		case <-time.After(10 * time.Second):
		}
	}()
}

// wait sends a request and waits for its answer, for a moment at most.
func (s *server) wait(method string, params any, d time.Duration) (json.RawMessage, error) {
	select {
	case r := <-s.call(method, params):
		return r.result, r.err
	case <-time.After(d):
		return nil, errors.New("the language server is slow")
	}
}

// read reads the server's messages until it stops.
func (s *server) read(r *bufio.Reader) {
	for {
		n := 0
		for {
			line, err := r.ReadString('\n')
			if err != nil {
				s.mu.Lock()
				s.dead = true
				s.mu.Unlock()
				return
			}
			line = strings.TrimSpace(line)
			if line == "" {
				break
			}
			if v, ok := strings.CutPrefix(line, "Content-Length:"); ok {
				n, _ = strconv.Atoi(strings.TrimSpace(v))
			}
		}
		body := make([]byte, n)
		if _, err := io.ReadFull(r, body); err != nil {
			return
		}
		var m struct {
			ID     *json.RawMessage `json:"id"`
			Method string           `json:"method"`
			Params json.RawMessage  `json:"params"`
			Result json.RawMessage  `json:"result"`
			Error  *struct {
				Message string `json:"message"`
			} `json:"error"`
		}
		if json.Unmarshal(body, &m) != nil {
			continue
		}
		switch {
		case m.Method != "" && m.ID != nil:
			s.answer(*m.ID, m.Method, m.Params)
		case m.Method != "":
			s.notified(m.Method, m.Params)
		case m.ID != nil:
			id, _ := strconv.Atoi(string(*m.ID))
			s.mu.Lock()
			ch := s.waiting[id]
			delete(s.waiting, id)
			s.mu.Unlock()
			if ch != nil {
				var err error
				if m.Error != nil {
					err = errors.New(m.Error.Message)
				}
				ch <- reply{m.Result, err}
			}
		}
	}
}

// answer replies to the server's own requests: settings asked for get
// "nothing special", and everything else a plain yes.
func (s *server) answer(id json.RawMessage, method string, params json.RawMessage) {
	var result any
	if method == "workspace/configuration" {
		var p struct {
			Items []any `json:"items"`
		}
		json.Unmarshal(params, &p)
		result = make([]any, len(p.Items))
	}
	s.send(map[string]any{"id": id, "result": result})
}

// notified handles the server's notifications: problems in a file.
func (s *server) notified(method string, params json.RawMessage) {
	if method != "textDocument/publishDiagnostics" {
		return
	}
	var p struct {
		URI         string `json:"uri"`
		Diagnostics []struct {
			Range    lspRange `json:"range"`
			Severity int      `json:"severity"`
			Message  string   `json:"message"`
			Source   string   `json:"source"`
		} `json:"diagnostics"`
	}
	if json.Unmarshal(params, &p) != nil {
		return
	}
	path := fromURI(p.URI)
	s.e.Post(func(e *Editor) {
		for _, d := range e.Docs {
			if d.Path != path {
				continue
			}
			d.LSP = d.LSP[:0]
			for _, x := range p.Diagnostics {
				a, b := d.fromLSP(x.Range.Start), d.fromLSP(x.Range.End)
				sev := x.Severity
				if sev == 0 {
					sev = 1
				}
				d.LSP = append(d.LSP, Diag{Line: a.Line, Col: a.Col, EndLine: b.Line, EndCol: b.Col,
					Severity: sev, Msg: x.Message, Source: x.Source})
			}
		}
	})
}

// stop asks the server to finish, and makes sure it does.
func (s *server) stop() {
	if s.dead {
		return
	}
	s.wait("shutdown", nil, 500*time.Millisecond)
	s.notify("exit", nil)
	s.in.Close()
	done := make(chan struct{})
	go func() { s.cmd.Wait(); close(done) }()
	select {
	case <-done:
	case <-time.After(time.Second):
		s.cmd.Process.Kill()
	}
	s.dead = true
}
