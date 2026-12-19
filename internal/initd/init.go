package initd

import (
	"fmt"
	"io"
	"sync"
	"sync/atomic"
)

// Init is the running init: its reaper and every service it manages, in
// the order they were started (which is the reverse of the order they are
// stopped in).
type Init struct {
	Reaper  *Reaper
	Console io.Writer // where boot and shutdown progress is printed
	LogDir  string    // where service logs go, normally /var/log/services
	Lid     string    // rc.conf's lid: "sleep", "hibernate" or "nothing"
	Saving  bool      // rc.conf's power_saving: lean on battery (saving.go)

	// savingNow is whether power saving is on now: Saving at boot, then
	// as the desktop's Controls switch it (power.go).
	savingNow atomic.Bool
	// shutdown takes reboot and poweroff requests from the power socket,
	// as it does from the control socket (pid1.go makes it).
	shutdown chan<- string
	// What checkSaving last applied (saving.go).
	savingMu      sync.Mutex
	savingApplied bool
	savingMains   bool

	mu       sync.Mutex
	services []*Service
	byName   map[string]*Service
}

// New makes an Init with nothing running yet.
func New(console io.Writer, logDir string) *Init {
	return &Init{Reaper: NewReaper(), Console: console, LogDir: logDir, byName: map[string]*Service{}}
}

// Add registers a service and starts it. Services are added in start
// order, so the order of calls to Add is the order of the system coming up.
func (in *Init) Add(spec ServiceSpec) *Service {
	in.mu.Lock()
	s := NewService(spec, in.Reaper, in.LogDir)
	in.services = append(in.services, s)
	in.byName[spec.Name] = s
	in.mu.Unlock()
	s.Start()
	return s
}

// Get returns a service by name.
func (in *Init) Get(name string) (*Service, error) {
	in.mu.Lock()
	defer in.mu.Unlock()
	s, ok := in.byName[name]
	if !ok {
		return nil, fmt.Errorf("there is no service called %q", name)
	}
	return s, nil
}

// Statuses lists every service in start order.
func (in *Init) Statuses() []Status {
	in.mu.Lock()
	list := append([]*Service(nil), in.services...)
	in.mu.Unlock()
	out := make([]Status, len(list))
	for i, s := range list {
		out[i] = s.Status()
	}
	return out
}

// StopAll stops every service, last started first, so nothing is stopped
// while something that depends on it is still running.
func (in *Init) StopAll() {
	in.mu.Lock()
	list := append([]*Service(nil), in.services...)
	in.mu.Unlock()
	for i := len(list) - 1; i >= 0; i-- {
		s := list[i]
		if st := s.Status().State; st == StateRunning || st == StateRestarting {
			fmt.Fprintf(in.Console, "  Stopping %s\n", s.Spec.Name)
		}
		s.Stop()
	}
}
