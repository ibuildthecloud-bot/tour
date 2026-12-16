# Review notes

- When `.discobox/scripts/pre-harness` changes anything the tour tells the
  user (a key, a button label, the completion marker, the replay flag, a
  `discobox` command it shows, or what it says about signing in), check every
  section of the README and change it with it. The README repeats what the
  tour shows, and nothing else keeps the two in step.
- Everything in this repository is in every tour user's box, in front of
  their agent. Check what a new top-level file, `.discobox/` entry or agent
  config (`AGENTS.md`, `.agents/skills/`) does or tells a user's agent:
  nothing in `.discobox/` may run on its own (no hooks or services). Why:
  bringing the repository to the standard (#8) generated a dev service and
  hooks that would have run Go tooling in every user's box.
- Check a change to the chapter list against the minimum window size: the
  list must fit its frame at the size `draw_small` names (40×21), in both
  layouts. Why: the list has no scrolling, and its section bands take rows.
- Keep chapter slugs stable, and rename one only with a mapping from the old
  slug. Why: `~/.local/state/discobox-tour/visited` names chapters by slug,
  and it outlives the script version that wrote it.
- Check every key the tour tells the user to press against the current
  console keymap, as someone on their first and only box. The tour runs on a
  new box, so a key that needs a second box to show up (the actions menu's
  `l`, all discoboxes) does nothing for most readers; give the key that always
  works first. The tour has twice named the wrong key for the box list.
