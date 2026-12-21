# tour design

The tour is one Bash script, `.discobox/scripts/pre-harness`. Discobox runs a
repository's `pre-harness` in a box's primary terminal before the harness, so
`discobox run discobox-ai/tour` opens the tour first.

```mermaid
flowchart LR
  start[primary launch] --> marker{completed marker?}
  marker -- yes --> harness[harness starts]
  marker -- no --> tty{terminal?}
  tty -- no --> refuse[message, exit 1: shell, no harness]
  tty -- yes --> tour[full-screen tour]
  tour -- Continue --> write[write marker] --> harness
  tour -- Exit / Ctrl-C --> shell[exit non-zero: shell, no harness]
```

- **Exit status is the contract** with discobox: 0 starts the harness,
  anything else leaves a shell. The script's header lists the codes.
- **The marker** is `~/.local/state/discobox-tour/completed`, written only by
  Continue. `--replay` ignores it.
- **Chapters.** The first `QUICK` chapters are the quick start, a first
  sitting of 10–15 minutes that ends with Continue as its first button; the
  rest are optional. The README states both lengths, so it changes with them.
- **Progress** is `~/.local/state/discobox-tour/visited`: one chapter slug a
  line, appended the first time a chapter is opened: by Begin or Resume, a
  click, its number key, Next, or Enter or Tab into it from the list. Moving
  the cursor over a chapter in the wide layout shows it but records nothing,
  or moving down to Continue would mark every chapter. Slugs, not numbers, so
  reordering chapters keeps a user's progress; a slug the tour no longer has
  is ignored. Begin opens the first chapter not yet visited (Resume, once some
  are). A failed write is ignored: progress is a convenience, never a reason
  to stop the tour. Continue does not touch it: after Continue the tour
  resumes only through `--replay` (owner's decision on #3).
- **Bash draws it; the box's tools do the rest.** No TUI library: the script
  draws with ANSI escapes and reads raw keys and SGR mouse events itself
  (`stty` sets the terminal up), in the discobox design language
  (`brand/LANGUAGE.md` in discobox-ai/discobox). Chapters call the box's own
  tools, and each shows a failure state in the tour when its tool is missing
  or refused:
  - Ports: `setsid python3 -m http.server`, with its own message when
    `python3` is not installed.
  - Audit: `curl`, then `discobox-access audit`.
  - Secrets and requests: `discobox-access request` and `wait`.
- **The whole checkout is in every tour box.** `discobox run
  discobox-ai/tour` puts this repository in the user's box, and the tour
  shows it as the checkout their agent works in. So:
  - nothing that *runs* on its own goes in `.discobox/`: no hooks, no
    services (the waivers in `.repocheck.yaml`), only the tour;
  - what a user's agent *reads* here (`AGENTS.md`, `CLAUDE.md`, the skills
    under `.agents/skills/`: the standard's, and any of the repository's
    own for working on the tour) says truthfully that this
    is the tour's source, and is accepted in front of a user's agent.
    Anything added to it is read by every tour user's agent too.

## Checks

- `go tool task check:shell` runs ShellCheck over the script.
- `go tool task test` runs `test/`: the script parses, a completed tour is
  skipped, and without a terminal it refuses and records nothing, `--replay`
  included. It also runs each `test/*_test.sh`, which loads part of the
  script with `sed` and `eval` and stubs the rest: the audit chapter, and
  progress and resume. Renaming a function they load breaks them.
- The full-screen tour needs a TTY; nothing automated drives it. Run it with
  `--replay` after changing it.
