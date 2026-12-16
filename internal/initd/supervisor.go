package initd

import (
	"fmt"
	"os"
	"os/user"
	"path/filepath"
	"strconv"
	"sync"
	"syscall"
	"time"
)

// Service states, as shown by `status`.
const (
	StateStopped    = "stopped"    // not running, and not meant to be
	StateRunning    = "running"    // the process is up
	StateRestarting = "restarting" // it exited and will be started again shortly
	StateFinished   = "finished"   // it exited cleanly and its policy says leave it
	StateFailed     = "failed"     // it couldn't start, or kept crashing and was given up on
	StateStopping   = "stopping"   // asked to stop; waiting for it to exit
)

// GiveUp is the crash limit: a service that has to be restarted this many
// times within GiveUpWindow is left stopped and marked failed, rather than
// crash-looping forever and draining the battery.
const (
	GiveUp       = 5
	GiveUpWindow = time.Minute
)

// StopTimeout is how long a service gets to exit after SIGTERM before it
// is sent SIGKILL, which can't be ignored.
const StopTimeout = 10 * time.Second

// Service runs one service and keeps it running according to its restart
// policy. All its fields are guarded by mu; Status gives a safe copy.
type Service struct {
	Spec   ServiceSpec
	reaper *Reaper
	logDir string

	mu       sync.Mutex
	state    string
	pid      int
	since    time.Time   // when the current state began
	crashes  []time.Time // restarts within the last GiveUpWindow
	lastExit string      // how it last ended, in words
	stop     chan struct{}
	done     chan struct{}
}

// NewService prepares a service without starting it. Its output goes to
// logDir/<name>.log.
func NewService(spec ServiceSpec, r *Reaper, logDir string) *Service {
	return &Service{Spec: spec, reaper: r, logDir: logDir, state: StateStopped, since: time.Now()}
}

// Status is a snapshot of a service, for `status`.
type Status struct {
	Name     string
	State    string
	PID      int
	Since    time.Time
	LastExit string
}

// Status returns the service's current state.
func (s *Service) Status() Status {
	s.mu.Lock()
	defer s.mu.Unlock()
	return Status{Name: s.Spec.Name, State: s.state, PID: s.pid, Since: s.since, LastExit: s.lastExit}
}

func (s *Service) set(state string) {
	s.state = state
	s.since = time.Now()
}

// Start starts the service if it isn't already running, and returns at
// once; the service is watched in the background from then on.
func (s *Service) Start() {
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.done != nil {
		select {
		case <-s.done:
			// The previous run has ended; a new one can begin.
		default:
			return // already running or restarting
		}
	}
	s.crashes = nil
	s.stop = make(chan struct{})
	s.done = make(chan struct{})
	go s.watch(s.stop, s.done)
}

// Stop asks the service to stop and waits until it has: SIGTERM to its
// whole process group, then SIGKILL after StopTimeout. Its restart policy
// is ignored while stopping, so it isn't started again.
func (s *Service) Stop() {
	s.mu.Lock()
	stop, done := s.stop, s.done
	s.mu.Unlock()
	if stop == nil {
		return // never started
	}
	select {
	case <-stop:
	default:
		close(stop)
	}
	<-done
}

// watch is the life of one service: start it, wait for it to exit, and
// decide by its policy whether to start it again. It runs in its own
// goroutine until the service stops for good.
func (s *Service) watch(stop, done chan struct{}) {
	defer close(done)
	delay, err := time.ParseDuration(s.Spec.RestartDelay)
	if err != nil {
		delay = time.Second
	}

	for {
		pid, exited, err := s.spawn()
		if err != nil {
			s.mu.Lock()
			s.set(StateFailed)
			s.lastExit = "couldn't start: " + err.Error()
			s.mu.Unlock()
			return
		}
		s.mu.Lock()
		s.pid = pid
		s.set(StateRunning)
		s.mu.Unlock()

		var ws syscall.WaitStatus
		select {
		case ws = <-exited:
		case <-stop:
			s.terminate(pid, exited)
			return
		}

		// It exited on its own. Work out how, and what its policy says.
		crashed := !ws.Exited() || ws.ExitStatus() != 0
		s.mu.Lock()
		s.pid = 0
		s.lastExit = describeExit(ws)
		switch {
		case s.Spec.Restart == "no":
			// Never restarted: it either finished or failed, and stays so.
			if crashed {
				s.set(StateFailed)
			} else {
				s.set(StateFinished)
			}
			s.mu.Unlock()
			return
		case s.Spec.Restart == "on-failure" && !crashed:
			s.set(StateFinished)
			s.mu.Unlock()
			return
		}

		// It is to be restarted. Forget crashes older than the window,
		// and give up if there have been too many inside it.
		now := time.Now()
		recent := s.crashes[:0]
		for _, t := range s.crashes {
			if now.Sub(t) < GiveUpWindow {
				recent = append(recent, t)
			}
		}
		s.crashes = append(recent, now)
		if len(s.crashes) >= GiveUp {
			s.set(StateFailed)
			s.lastExit = fmt.Sprintf("%s; gave up after %d restarts in %s", s.lastExit, GiveUp, GiveUpWindow)
			s.mu.Unlock()
			return
		}
		s.set(StateRestarting)
		s.mu.Unlock()

		// Wait before restarting, unless told to stop meanwhile.
		select {
		case <-time.After(delay):
		case <-stop:
			s.mu.Lock()
			s.set(StateStopped)
			s.mu.Unlock()
			return
		}
	}
}

// terminate stops a running service: SIGTERM to its process group, then
// SIGKILL if it hasn't gone within StopTimeout.
func (s *Service) terminate(pid int, exited <-chan syscall.WaitStatus) {
	s.mu.Lock()
	s.set(StateStopping)
	s.mu.Unlock()

	// The service runs in its own session (Setsid), so its process group
	// ID is its pid, and -pid signals it and everything it started.
	_ = syscall.Kill(-pid, syscall.SIGTERM)
	var ws syscall.WaitStatus
	select {
	case ws = <-exited:
	case <-time.After(StopTimeout):
		_ = syscall.Kill(-pid, syscall.SIGKILL)
		ws = <-exited
	}

	s.mu.Lock()
	s.pid = 0
	s.lastExit = describeExit(ws)
	s.set(StateStopped)
	s.mu.Unlock()
}

// spawn starts the service's rc script once, as its user, with output
// going to its log, and returns the pid and the channel that reports its
// exit.
func (s *Service) spawn() (int, <-chan syscall.WaitStatus, error) {
	cred, home, err := credentialsFor(s.Spec.User)
	if err != nil {
		return 0, nil, err
	}
	if err := os.MkdirAll(s.logDir, 0o755); err != nil {
		return 0, nil, err
	}
	logf, err := os.OpenFile(filepath.Join(s.logDir, s.Spec.Name+".log"), os.O_CREATE|os.O_WRONLY|os.O_APPEND, 0o640)
	if err != nil {
		return 0, nil, err
	}
	// The child gets its own copy of the log file; the init's copy can be
	// closed as soon as the child has started.
	defer logf.Close()
	null, err := os.Open(os.DevNull)
	if err != nil {
		return 0, nil, err
	}
	defer null.Close()

	fmt.Fprintf(logf, "── started %s ──\n", time.Now().Format(time.RFC3339))

	env := append(baseEnv(), "HOME="+home, "USER="+s.Spec.User, "LOGNAME="+s.Spec.User)
	return s.reaper.Start(func() (int, error) {
		argv := append([]string{s.Spec.Script}, s.Spec.Args...)
		p, err := os.StartProcess(s.Spec.Script, argv, &os.ProcAttr{
			Dir:   home,
			Env:   env,
			Files: []*os.File{null, logf, logf},
			Sys: &syscall.SysProcAttr{
				// Its own session: no controlling terminal, and its own
				// process group, so stopping it stops its children too.
				Setsid:     true,
				Credential: cred,
			},
		})
		if err != nil {
			return 0, err
		}
		return p.Pid, nil
	})
}

// credentialsFor looks up the account a service runs as. It returns no
// credential (run as the init's own user) when that's already the right
// user, which is always the case for root services, and is what lets the
// tests run services without being root.
func credentialsFor(name string) (*syscall.Credential, string, error) {
	u, err := user.Lookup(name)
	if err != nil {
		return nil, "", fmt.Errorf("no such user %q", name)
	}
	uid, _ := strconv.Atoi(u.Uid)
	gid, _ := strconv.Atoi(u.Gid)
	if uid == os.Getuid() {
		return nil, u.HomeDir, nil
	}
	var groups []uint32
	if ids, err := u.GroupIds(); err == nil {
		for _, g := range ids {
			if n, err := strconv.Atoi(g); err == nil {
				groups = append(groups, uint32(n))
			}
		}
	}
	return &syscall.Credential{Uid: uint32(uid), Gid: uint32(gid), Groups: groups}, u.HomeDir, nil
}

// describeExit puts an exit status into words.
func describeExit(ws syscall.WaitStatus) string {
	switch {
	case ws.Exited() && ws.ExitStatus() == 0:
		return "exited cleanly"
	case ws.Exited():
		return fmt.Sprintf("exited with code %d", ws.ExitStatus())
	case ws.Signaled():
		return "killed by " + ws.Signal().String()
	}
	return "ended"
}
