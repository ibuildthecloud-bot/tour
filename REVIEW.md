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
- Check a change to the chapter list or the welcome screen against the
  minimum window size `draw_small` names (40×19), in both layouts. The list
  must fit its frame: below 21 rows it drops the gap and band before
  Continue. The welcome button must sit on a row inside the window, or its
  click target is off screen while the terminal still draws it on the last
  row: in a short window the welcome drops paragraphs first. Why: nothing
  scrolls, and the quick start's text once pushed the button off a 19-row
  window.
- Record a chapter as visited only where the user opens it (`visit`), never
  in `show_item`. Why: the wide layout's cursor shows every chapter it
  crosses, and recording those made Resume skip chapters nobody read.
- Keep chapter slugs stable, and rename one only with a mapping from the old
  slug. Why: `~/.local/state/discobox-tour/visited` names chapters by slug,
  and it outlives the script version that wrote it.
- Check every key the tour tells the user to press against the current
  console keymap, as someone on their first and only box. The tour runs on a
  new box, so a key that needs a second box to show up (the actions menu's
  `l`, all discoboxes) does nothing for most readers; give the key that always
  works first. The tour has twice named the wrong key for the box list.
