package runner

import (
	"os/exec"
	"strconv"
)

// credential is never set on Windows: running as another user needs the root
// daemon (Euid 0), which Windows does not have.
type credential struct{}

func newCredential(uint32, uint32, []uint32) *credential { return &credential{} }

// procAttr makes a timeout end the job's children too: Windows has no process
// groups to signal, taskkill /T walks the tree instead.
func procAttr(cmd *exec.Cmd, _ *credential) {
	cmd.Cancel = func() error {
		if exec.Command("taskkill", "/T", "/F", "/PID", strconv.Itoa(cmd.Process.Pid)).Run() != nil {
			return cmd.Process.Kill()
		}
		return nil
	}
}
