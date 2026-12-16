package initd

import (
	"os"
	"os/signal"
	"sync"
	"syscall"
	"time"
)

// The reaper collects exited child processes.
//
// On Unix, a process that exits stays in the process table as a "zombie"
// until its parent collects its exit status with wait(). When a process's
// parent dies first, the kernel hands it to PID 1. So PID 1 has to call
// wait() for everything, forever, or zombies pile up until the process
// table is full.
//
// That creates a clash: Go's exec.Cmd.Wait waits for one specific child,
// and a reaper calling wait() for "any child" can collect that child first
// and steal its status. The fix is one rule for the whole init: only the
// reaper ever calls wait(). Anything the init starts goes through
// Reaper.Start, which registers interest in the child, and the reaper
// passes the exit status on.
type Reaper struct {
	mu      sync.Mutex
	waiters map[int]chan syscall.WaitStatus
}

// NewReaper starts reaping in the background and returns the reaper.
func NewReaper() *Reaper {
	r := &Reaper{waiters: map[int]chan syscall.WaitStatus{}}
	sig := make(chan os.Signal, 16)
	// SIGCHLD arrives whenever a child exits. Signals can be merged (two
	// exits, one signal), so each one triggers a loop that collects every
	// exited child, not just one. A slow tick is a safety net in case a
	// signal is ever missed.
	signal.Notify(sig, syscall.SIGCHLD)
	go func() {
		tick := time.NewTicker(5 * time.Second)
		for {
			select {
			case <-sig:
			case <-tick.C:
			}
			r.reapAll()
		}
	}()
	return r
}

// reapAll collects every child that has exited, without blocking.
func (r *Reaper) reapAll() {
	for {
		var ws syscall.WaitStatus
		pid, err := syscall.Wait4(-1, &ws, syscall.WNOHANG, nil)
		if pid <= 0 || err != nil {
			return // no more exited children right now
		}
		r.mu.Lock()
		ch, ok := r.waiters[pid]
		delete(r.waiters, pid)
		r.mu.Unlock()
		if ok {
			ch <- ws // buffered, so this never blocks
		}
		// A pid nobody registered is an orphan adopted by PID 1: reaping
		// it was the whole point, so its status is simply dropped.
	}
}

// Start runs start (which must start exactly one process and return its
// pid) and registers for that process's exit, returning a channel that
// receives its status once.
//
// The lock is held across start and the registration. If the process
// exits instantly, reapAll may collect it before start returns, but it then
// has to wait for the lock, by which time the pid is registered, so the
// status is never lost.
func (r *Reaper) Start(start func() (int, error)) (int, <-chan syscall.WaitStatus, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	pid, err := start()
	if err != nil {
		return 0, nil, err
	}
	ch := make(chan syscall.WaitStatus, 1)
	r.waiters[pid] = ch
	return pid, ch, nil
}

// Run starts a command, waits for it and returns its exit status. It is
// the init's replacement for exec.Command(...).Run(), which can't be used
// because it would race the reaper. stdio gives the command's stdin, stdout
// and stderr (nil entries become /dev/null).
func (r *Reaper) Run(argv []string, stdio [3]*os.File) (syscall.WaitStatus, error) {
	null, err := os.OpenFile(os.DevNull, os.O_RDWR, 0)
	if err != nil {
		return 0, err
	}
	defer null.Close()
	for i := range stdio {
		if stdio[i] == nil {
			stdio[i] = null
		}
	}
	path, err := lookPath(argv[0])
	if err != nil {
		return 0, err
	}
	_, ch, err := r.Start(func() (int, error) {
		p, err := os.StartProcess(path, argv, &os.ProcAttr{
			Env:   baseEnv(),
			Files: stdio[:],
		})
		if err != nil {
			return 0, err
		}
		return p.Pid, nil
	})
	if err != nil {
		return 0, err
	}
	return <-ch, nil
}

// searchPath is where the init looks for programs. /usr is the running
// generation's profile, so /usr/bin holds exactly the programs its config
// asked for; /sbin holds the init's own links (reboot and friends).
var searchPath = []string{"/usr/local/bin", "/usr/bin", "/usr/sbin", "/sbin"}

// lookPath finds a program the way a shell would, but without relying on
// the environment (PID 1 starts with almost none).
func lookPath(name string) (string, error) {
	if len(name) > 0 && name[0] == '/' {
		return name, nil
	}
	for _, d := range searchPath {
		p := d + "/" + name
		if fi, err := os.Stat(p); err == nil && !fi.IsDir() && fi.Mode()&0o111 != 0 {
			return p, nil
		}
	}
	return "", &os.PathError{Op: "find", Path: name, Err: os.ErrNotExist}
}

// have reports whether a program is installed.
func have(name string) bool {
	_, err := lookPath(name)
	return err == nil
}

// baseEnv is the environment every process the init starts begins with.
func baseEnv() []string {
	return []string{
		"PATH=" + joinPath(searchPath),
		"LANG=C.UTF-8",
		"TERM=linux",
	}
}

func joinPath(dirs []string) string {
	out := ""
	for i, d := range dirs {
		if i > 0 {
			out += ":"
		}
		out += d
	}
	return out
}
