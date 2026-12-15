#!/bin/sh
# Black-box tests for .claude/skills/retire-leftovers/scripts/retire.sh.
# Each case runs in a sandbox with HOME and RETIRE_DIR redirected.
# usage: sh tests/retire-leftovers.test.sh

set -u

self_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
repo_root=$(dirname "$self_dir")
SCRIPT="$repo_root/.claude/skills/retire-leftovers/scripts/retire.sh"

pass=0
fail=0
ok()  { pass=$((pass + 1)); printf 'ok: %s\n' "$1"; }
bad() { fail=$((fail + 1)); printf 'FAIL: %s\n' "$1"; }
check() { if [ "$2" = "$3" ]; then ok "$1"; else bad "$1 (want [$3], got [$2])"; fi; }

sandbox=$(mktemp -d)
trap 'rm -rf "$sandbox"' EXIT

new_home() {
  H=$sandbox/home-$1
  rm -rf "$H"
  mkdir -p "$H/.agent/local/retire"
  export HOME=$H RETIRE_DIR=$H/.agent/local/retire
}

run() { bash "$SCRIPT" "$@"; }

new_home skill
skill_dir=$sandbox/skill-copy
mkdir -p "$skill_dir/scripts" "$skill_dir/reference"
cp "$SCRIPT" "$skill_dir/scripts/retire.sh"
SCRIPT=$skill_dir/scripts/retire.sh
printf '%s\t%s\n' '# comment' '' 'AppData/Roaming/rtk' 'rtk retired' '.config/starship' 'old dir' 'missing/file' 'never created' >"$skill_dir/reference/removals.tsv"

new_home a
mkdir -p "$H/AppData/Roaming/rtk" "$H/.config/starship"
echo data >"$H/AppData/Roaming/rtk/state"
out=$(run list 2>/dev/null)
check "list shows existing targets only" "$(printf '%s\n' "$out" | cut -f1 | sort | tr '\n' ' ')" ".config/starship AppData/Roaming/rtk "
[ -e "$H/AppData/Roaming/rtk/state" ] && ok "list deletes nothing" || bad "list deleted a file"

run apply >/dev/null 2>&1; rc=$?
check "apply without arguments is refused" "$rc" "1"
[ -e "$H/.config/starship" ] && ok "refused apply left the target in place" || bad "refused apply removed the target"

run apply AppData/Roaming/rtk >/dev/null 2>&1
[ ! -e "$H/AppData/Roaming/rtk" ] && ok "apply moves the named target" || bad "target still in place"
[ -e "$H/.config/starship" ] && ok "apply leaves unnamed targets" || bad "unnamed target was moved"
moved=$(find "$RETIRE_DIR/trash" -name state 2>/dev/null | head -1)
check "trash keeps the content" "$(cat "$moved" 2>/dev/null)" "data"
check "done.tsv has one record" "$(wc -l <"$RETIRE_DIR/done.tsv" | tr -d ' ')" "1"
check "done.tsv names the path" "$(cut -f3 "$RETIRE_DIR/done.tsv")" "AppData/Roaming/rtk"

mkdir -p "$H/AppData/Roaming/rtk"
out=$(run list 2>/dev/null)
check "a recorded path is not offered again" "$(printf '%s\n' "$out" | cut -f1 | tr '\n' ' ')" ".config/starship "

run apply --all >/dev/null 2>&1
[ ! -e "$H/.config/starship" ] && ok "apply --all moves the rest" || bad "apply --all left a target"
[ -e "$H/AppData/Roaming/rtk" ] && ok "apply --all skips a recorded path" || bad "apply --all moved a recorded path"

new_home b
extra=$sandbox/extra.tsv
printf '%s\t%s\n' '.cache/private-thing' 'from another workspace' >"$extra"
mkdir -p "$H/.cache/private-thing"
printf '%s\n' '# extra lists' "$extra" "$sandbox/does-not-exist.tsv" >"$RETIRE_DIR/sources"
out=$(run list 2>"$sandbox/err")
check "sources file adds a list" "$(printf '%s\n' "$out" | cut -f1 | tr '\n' ' ')" ".cache/private-thing "
grep -q 'source list not found' "$sandbox/err" && ok "a missing source list is reported" || bad "missing source list was silent"
check "done.tsv records the extra list" "$(run apply --all >/dev/null 2>&1; cut -f2 "$RETIRE_DIR/done.tsv")" "$extra"

new_home c
mkdir -p "$sandbox/outside"
echo keep >"$sandbox/outside/file"
printf '%s\t%s\n' '../outside/file' 'traversal' "$sandbox/outside/file" 'absolute' '~/x' 'tilde' '.config/*' 'glob' '.agent/local/retire/done.tsv' 'own state' 'a\b' 'backslash' >"$skill_dir/reference/removals.tsv"
touch "$H/.agent/local/retire/done.tsv"
out=$(run list 2>"$sandbox/err")
check "unsafe paths are never listed" "$out" ""
check "each unsafe path is reported" "$(grep -c 'skipped unsafe path' "$sandbox/err" | tr -d ' ')" "6"
run apply --all >/dev/null 2>&1
check "unsafe paths touch nothing outside HOME" "$(cat "$sandbox/outside/file")" "keep"

new_home d
printf '%s\t%s\n' 'link-to-dir' 'a symlink' >"$skill_dir/reference/removals.tsv"
mkdir -p "$sandbox/target-dir"
echo precious >"$sandbox/target-dir/file"
ln -s "$sandbox/target-dir" "$H/link-to-dir"
run apply --all >/dev/null 2>&1
check "a symlink target keeps its content" "$(cat "$sandbox/target-dir/file")" "precious"
[ ! -L "$H/link-to-dir" ] && ok "the symlink itself is moved" || bad "the symlink is still in place"

printf '%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ] && echo "all retire-leftovers tests passed"
exit "$fail"
