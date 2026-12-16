#!/bin/bash
# shellcheck disable=SC2034,SC2154 # globals for the tour code eval loads
# Visited chapters persist across launches, and Begin resumes at the first one
# not yet visited. Loads the tour's state block and its progress functions with
# HOME pointed at a scratch directory, once per case, as a launch would.
set -u
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
tour=$here/../.discobox/scripts/pre-harness
work=$(mktemp -d); trap 'rm -rf -- "$work"' EXIT
fails=0
fail() { echo "FAIL: $*"; fails=$((fails + 1)); }

# launch: a fresh tour state, read from $work/state as a new launch reads it.
launch() {
  state_dir=$work/state
  eval "$(sed -n '/^# ── Tour state/,/^# ── Terminal/p' "$tour")"
  eval "$(sed -n '/^visited_count() {/,/^}/p; /^first_unvisited() {/,/^}/p; /^show_item() {/,/^}/p; /^begin() {/p' "$tour")"
}
# slug_at <slug>: the chapter number of a slug. Sets REPLY.
slug_at() { local i; for (( i = 1; i <= NCH; i++ )); do [[ ${slugs[i]} == "$1" ]] && REPLY=$i; done; }

# 1. A first launch has no progress: Begin opens chapter 1 and records it.
rm -rf -- "$work/state"; launch
begin
(( sel == 1 )) || fail "first launch began at chapter $sel, want 1"
[[ $(cat "$work/state/visited" 2>/dev/null) == "${slugs[1]}" ]] ||
  fail "visited file after Begin: $(cat "$work/state/visited" 2>/dev/null), want ${slugs[1]}"

# 2. The next launch resumes at the first chapter not yet visited, skipping
#    ones visited out of order.
show_item 2; show_item 3                   # chapters 1, 3 and 4 visited
launch
visited_count
(( REPLY == 3 )) || fail "relaunch counts $REPLY visited, want 3"
begin
(( sel == 2 )) || fail "relaunch resumed at chapter $sel, want 2"

# 3. A chapter is recorded once, however often it is shown.
show_item 1; show_item 1; show_item 0
n=$(grep -c . "$work/state/visited")
(( n == 4 )) || fail "visited file has $n lines after repeats, want 4"

# 4. The file names chapters by slug, so it holds when the order changes, and
#    a slug the tour no longer has is ignored.
printf '%s\n' audit gone-chapter box > "$work/state/visited"
launch
visited_count
(( REPLY == 2 )) || fail "slugs audit, box and an unknown one count $REPLY, want 2"
slug_at audit; (( visited[REPLY] )) || fail "audit is not marked visited"

# 5. Once every chapter is visited, Begin opens chapter 1 again.
printf '%s\n' "${slugs[@]:1}" > "$work/state/visited"
launch
begin
(( sel == 1 )) || fail "all visited began at chapter $sel, want 1"

# 6. Continue and Exit are not chapters and are not recorded.
rm -rf -- "$work/state"; launch
show_item $(( ${#items[@]} - 2 )); show_item $(( ${#items[@]} - 1 ))
[[ -e $work/state/visited ]] && fail "showing Continue or Exit recorded progress"

(( fails == 0 )) && echo PASS
exit $(( fails > 0 ))
