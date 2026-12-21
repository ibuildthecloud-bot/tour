---
name: verify-recipes
description: How to run and drive the tour (.discobox/scripts/pre-harness, a full-screen TUI) to observe a change, in tmux, and screenshot it.
---

# Verify the tour

The tour is one Bash script, `.discobox/scripts/pre-harness`, a full-screen
TUI. Run it in its own tmux server, with `HOME` pointed at a scratch
directory so its state (`~/.local/state/discobox-tour`) and the completion
marker don't touch the box's own:

```sh
V=<scratch dir>; mkdir -p "$V/home"
tmux -L tourv new-session -d -x 110 -y 34 \
  "env HOME=$V/home TERM=xterm-256color COLORTERM=truecolor \
   $PWD/.discobox/scripts/pre-harness --replay; sleep 600"
tmux -L tourv send-keys Enter          # Begin (or Resume) the tour
tmux -L tourv send-keys Down           # move in the chapter list (10 × Down from 1: Audit)
tmux -L tourv send-keys Enter          # open the chapter; Enter again presses its focused button
tmux -L tourv capture-pane -p          # text; -e keeps the colours
tmux -L tourv kill-server
```

- `--replay` shows the tour even after a completion marker exists.
- Chapters you open are saved in `$HOME/.local/state/discobox-tour/visited`,
  and Begin opens the first one not in it: a reused scratch `HOME` resumes
  where the last run left off. Start from an empty `HOME` to see chapter 1
  and the first-launch welcome text, or delete `visited`.
- The audit chapter makes real requests through the box's egress and reads
  them back with `discobox-access audit`. It sends four in turn, each up to
  8 s, then waits 1 s: up to ~33 s, plus any delay a shim adds. Capture only
  once the pane no longer shows "making requests…".
- To make curl in the box fail one way or another, put a `curl` shim first
  in `PATH` in the `env` above (run `/usr/bin/curl` for the rest).
- Screenshot: `capture-pane -e -p`, convert the ANSI to HTML (a few lines
  of Python handle SGR 0/1/7, 38;5, 48;5, 38;2), then
  `chromium --headless --no-sandbox --screenshot=out.png --window-size=1010,740 file://…html`.
  The box has `chromium`, no `freeze`/`termshot`.
- Before/after: `git show main:.discobox/scripts/pre-harness` into a scratch
  copy and drive that the same way.

## Driving it

- `c` (Continue) writes `$HOME/.local/state/discobox-tour/completed` even on
  a replay, which is why `HOME` must be a scratch directory: in the box's own
  `HOME` it would make the box's launch skip the tour.
- `1`–`9` open that chapter (10–12 have no number key). In the wide layout
  the focus stays on the chapter list, and in the narrow one the chapter's
  text shows. `Down`/`Up` move in the list. In the wide layout, moving shows
  each chapter but does not mark it visited: only opening one does.
- From the chapter list, `Enter` or `Tab` focuses the chapter's first
  button. In the chapter, `Tab` moves to the next button (in the wide layout,
  past the last one back to the list), and `Enter` presses the focused button,
  or first scrolls it into view if it is not.
- The first button is not always "Next". Ports ("Start a website") starts a
  web server that outlives the tour, Secrets and requests ("Create the demo
  request") files a real credential request in the owner's inbox, and Audit
  ("Make 4 requests") sends requests. The scratch `HOME` contains none of
  these. In those chapters, once the first button is focused, press `Tab`
  once more to reach "Next" before `Enter`, unless you mean to drive that
  action. "Next" lands with the next chapter's first button focused, so a run
  of `Enter`s from chapter 2 presses "Start a website". Chapter 4, the end of
  the quick start, has "Ready? Continue" first and "Next" second. Deny a
  stray demo request in the host's inbox.
- `q` exits with status 1; `c` with 0. Add `; echo EXIT=\$?` after the
  script in the tmux command to see it.
- `tmux -L tourv resize-window -x 60 -y 34` checks the narrow layout. Below
  78 columns only the focused pane shows: press `Enter` on the list first to
  see the chapter text rewrapped.
- Key text in prose is `{ctrl+a_h}` markup: `_` becomes a space and the key is
  drawn gold. Check a changed key renders gold, not literal braces.
- The keys the tour names can only be checked against a real console window
  (the host's), not in this pane: the tour draws text, it doesn't bind keys.
