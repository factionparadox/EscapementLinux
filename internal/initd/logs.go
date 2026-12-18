package initd

import (
	"io"
	"os"
	"path/filepath"
	"time"
)

// logs.go keeps services' logs from filling the disk. Each service writes
// to /var/log/services/NAME.log for as long as it runs, so a log is never
// reopened: once one passes MaxLog, it's copied to NAME.log.1 (replacing
// the one before) and emptied in place. The service keeps writing to the
// same file, from the start, since every log is opened for appending. So
// each service keeps between one and two MaxLog of history.

// MaxLog is how large a service's log grows before it's set aside.
const MaxLog = 4 << 20 // 4 MiB

// KeepLogsSmall looks at the logs every ten minutes, for as long as the
// system runs.
func (in *Init) KeepLogsSmall() {
	for {
		TrimLogs(in.LogDir, MaxLog)
		time.Sleep(10 * time.Minute)
	}
}

// TrimLogs sets aside every log in dir larger than max.
func TrimLogs(dir string, max int64) {
	logs, _ := filepath.Glob(filepath.Join(dir, "*.log"))
	for _, l := range logs {
		if fi, err := os.Stat(l); err == nil && fi.Size() > max {
			setAside(l)
		}
	}
}

// setAside copies a log to NAME.log.1 and empties it. A few lines written
// between the copy and the emptying are lost; nothing else is.
func setAside(path string) error {
	src, err := os.Open(path)
	if err != nil {
		return err
	}
	defer src.Close()
	tmp := path + ".1.new"
	dst, err := os.OpenFile(tmp, os.O_CREATE|os.O_WRONLY|os.O_TRUNC, 0o640)
	if err != nil {
		return err
	}
	if _, err := io.Copy(dst, src); err != nil {
		dst.Close()
		os.Remove(tmp)
		return err
	}
	dst.Close()
	if err := os.Rename(tmp, path+".1"); err != nil {
		return err
	}
	return os.Truncate(path, 0)
}
