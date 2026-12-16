// Package test smoke-tests the tour script's paths that need no terminal.
// The full-screen tour itself needs a TTY and is exercised by hand (see the
// verify notes in DESIGN.md).
package test

import (
	"bytes"
	"errors"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"
)

const script = "../.discobox/scripts/pre-harness"

// marker is where the tour records that the user chose Continue, under $HOME.
const marker = ".local/state/discobox-tour/completed"

// runTour runs the script, with --replay when replay is set, HOME set to home
// and stdin and stdout not a terminal, and returns its exit status and stderr.
func runTour(t *testing.T, home string, replay bool) (int, string) {
	t.Helper()
	cmd := exec.CommandContext(t.Context(), "bash", script)
	if replay {
		cmd = exec.CommandContext(t.Context(), "bash", script, "--replay")
	}
	cmd.Env = append(os.Environ(), "HOME="+home)
	var stdout, stderr bytes.Buffer
	cmd.Stdout = &stdout
	cmd.Stderr = &stderr
	err := cmd.Run()
	var exit *exec.ExitError
	switch {
	case err == nil:
		return 0, stderr.String()
	case errors.As(err, &exit):
		return exit.ExitCode(), stderr.String()
	default:
		t.Fatalf("running %s: %v", script, err)
		return 0, ""
	}
}

func markComplete(t *testing.T, home string) {
	t.Helper()
	path := filepath.Join(home, marker)
	if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(path, nil, 0o644); err != nil {
		t.Fatal(err)
	}
}

func TestTheScriptParses(t *testing.T) {
	out, err := exec.CommandContext(t.Context(), "bash", "-n", script).CombinedOutput()
	if err != nil {
		t.Fatalf("bash -n: %v\n%s", err, out)
	}
}

func TestACompletedTourIsSkippedSoTheHarnessStarts(t *testing.T) {
	home := t.TempDir()
	markComplete(t, home)
	code, stderr := runTour(t, home, false)
	if code != 0 || stderr != "" {
		t.Fatalf("got exit %d, stderr %q; want exit 0 and no output", code, stderr)
	}
}

func TestWithoutATerminalTheTourRefusesAndRecordsNothing(t *testing.T) {
	home := t.TempDir()
	code, stderr := runTour(t, home, false)
	if code != 1 {
		t.Fatalf("got exit %d; want 1, so a shell is left and the harness does not start", code)
	}
	for _, want := range []string{"needs a terminal", "--replay"} {
		if !strings.Contains(stderr, want) {
			t.Errorf("stderr %q does not mention %q", stderr, want)
		}
	}
	// Nothing at all: no marker and no chapter progress.
	if _, err := os.Stat(filepath.Join(home, filepath.Dir(marker))); !errors.Is(err, os.ErrNotExist) {
		t.Errorf("tour state exists after a refusal (stat: %v)", err)
	}
}

func TestReplayShowsTheTourEvenWhenCompleted(t *testing.T) {
	home := t.TempDir()
	markComplete(t, home)
	// Without a terminal the replay reaches the terminal check and refuses,
	// which shows it did not stop at the completion marker.
	code, stderr := runTour(t, home, true)
	if code != 1 || !strings.Contains(stderr, "needs a terminal") {
		t.Fatalf("got exit %d, stderr %q; want exit 1 from the terminal check", code, stderr)
	}
}

// TestShellScripts runs each test/*_test.sh: each loads part of the tour with
// the outside world stubbed, and exits non-zero on a failure.
func TestShellScripts(t *testing.T) {
	scripts, err := filepath.Glob("*_test.sh")
	if err != nil {
		t.Fatal(err)
	}
	if len(scripts) == 0 {
		t.Fatal("no *_test.sh scripts found")
	}
	for _, s := range scripts {
		t.Run(strings.TrimSuffix(s, "_test.sh"), func(t *testing.T) {
			out, err := exec.CommandContext(t.Context(), "bash", s).CombinedOutput()
			if err != nil {
				t.Fatalf("%s: %v\n%s", s, err, out)
			}
		})
	}
}
