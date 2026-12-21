#!/bin/bash
# shellcheck disable=SC2034,SC2154,SC2317,SC2329 # globals and stubs for the tour code eval loads
# Visited chapters persist across launches, and Begin resumes at the first one
# not yet visited. Only opening a chapter records it, not moving the cursor
# over it. Loads the tour's state block and its progress and navigation
# functions, with the state in a scratch directory, once per case, as a
# launch would.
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
  eval "$(sed -n '/^visited_count() {/,/^}/p; /^first_unvisited() {/,/^}/p; /^show_item() {/,/^}/p
    /^visit() {/,/^}/p; /^open_item() {/,/^}/p; /^begin() {/p; /^focus_content() {/,/^}/p
    /^focus_list() {/p; /^move_cursor() {/,/^}/p; /^item_index() {/p' "$tour")"
}
build_content() { BL=(); }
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
open_item 2; open_item 3                   # chapters 1, 3 and 4 visited
launch
visited_count
(( REPLY == 3 )) || fail "relaunch counts $REPLY visited, want 3"
begin
(( sel == 2 )) || fail "relaunch resumed at chapter $sel, want 2"

# 3. A chapter is recorded once, however often it is shown.
open_item 1; open_item 1; focus_content; open_item 0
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
open_item $(( ${#items[@]} - 2 )); open_item $(( ${#items[@]} - 1 ))
[[ -e $work/state/visited ]] && fail "showing Continue or Exit recorded progress"

# 7. In the wide layout the cursor shows each chapter it crosses. Moving it
#    from chapter 1 down to Continue records none of them; opening one does.
rm -rf -- "$work/state"; launch
begin
for (( i = 0; i < NCH; i++ )); do move_cursor 1; done
[[ $sel == c ]] || fail "after $NCH moves the cursor is on $sel, want c"
[[ $(cat "$work/state/visited") == "${slugs[1]}" ]] ||
  fail "moving the cursor recorded: $(tr '\n' ' ' < "$work/state/visited"), want only ${slugs[1]}"
visited_count; (( REPLY == 1 )) || fail "moving the cursor counts $REPLY visited, want 1"
move_cursor -1; focus_content
[[ $(tail -n 1 "$work/state/visited") == "${slugs[NCH]}" ]] ||
  fail "Enter into chapter $NCH did not record ${slugs[NCH]}"

# 8. In the narrow layout, Begin (or Resume) and the number keys open the
#    chapter's text, so the chapter they record is the one the user sees.
rm -rf -- "$work/state"; launch
narrow=1
begin
[[ $view == content && $focus == content ]] || fail "narrow Begin left view=$view focus=$focus, want content"
focus_list; item_index 3; open_item "$REPLY"
[[ $sel == 3 && $view == content ]] || fail "narrow number key 3 left sel=$sel view=$view, want 3 and content"
focus_list; move_cursor 1
visited_count; (( REPLY == 2 )) || fail "narrow cursor move counts $REPLY visited, want 2"

(( fails == 0 )) && echo PASS
exit $(( fails > 0 ))
