//go:build unix

package runner

import (
	"os/exec"
	"syscall"
)

type credential = syscall.Credential

func newCredential(uid, gid uint32, groups []uint32) *credential {
	return &credential{Uid: uid, Gid: gid, Groups: groups}
}

// procAttr runs the job in its own process group, as cred when set, so that a
// timeout kills the whole group.
func procAttr(cmd *exec.Cmd, cred *credential) {
	cmd.SysProcAttr = &syscall.SysProcAttr{Setpgid: true, Credential: cred}
	cmd.Cancel = func() error { return syscall.Kill(-cmd.Process.Pid, syscall.SIGKILL) }
}
