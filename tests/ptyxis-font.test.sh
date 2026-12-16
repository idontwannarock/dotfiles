#!/bin/sh
# Black-box tests for the rendered Ptyxis font script (native Linux desktop only).
#
# The subject renders to an empty string everywhere else, so the first group asserts
# the guard line itself: widening it is the one edit that would reach WSL, Windows or
# macOS, and nothing else in the script can tell you so. The rest drive the rendered
# body with stubbed fc-cache / fc-list / gsettings / pgrep / pkill, covering every
# soft-landing path: each must exit 0 and none may write when it should not.

set -u

self_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
repo_root=$(dirname "$self_dir")
template="$repo_root/home/run_onchange_after_configure-ptyxis-font.sh.tmpl"
log_fragment="$repo_root/home/.chezmoitemplates/scripts/log.sh"
guard='{{- if and (eq .chezmoi.os "linux") (not .isWSL) (lookPath "ptyxis") -}}'

command -v bash >/dev/null 2>&1 || { printf 'FATAL: bash is required\n' >&2; exit 1; }
[ -f "$template" ] || { printf 'FAIL: missing %s\n' "$template" >&2; exit 1; }
[ -f "$log_fragment" ] || { printf 'FAIL: missing %s\n' "$log_fragment" >&2; exit 1; }

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT INT TERM
rendered="$tmp/ptyxis-font.sh"

failures=0
fail() {
    printf 'FAIL: %s\n' "$1" >&2
    failures=$((failures + 1))
}

# --- guard: first line must be exactly the native-Linux condition, last line closes it
[ "$(head -n 1 "$template")" = "$guard" ] || fail "first line is not the native-Linux guard: $guard"
[ "$(tail -n 1 "$template")" = '{{ end -}}' ] || fail "last line does not close the guard"

# --- the real chezmoi engine, where there is one -------------------------------
# The Render templates workflow does NOT cover this script's body: no GitHub runner has
# a ptyxis binary, so `lookPath "ptyxis"` is false there and the body renders empty in
# all three cells. Only this section and the hand-render below exercise the guard and
# the body. It needs a Linux host and chezmoi, so it is skipped (and says so) elsewhere.
if [ "$(uname -s)" = Linux ] && command -v chezmoi >/dev/null 2>&1; then
    stub_bin="$tmp/ptyxis-bin"
    mkdir -p "$stub_bin"
    printf '#!/bin/sh\nexit 0\n' >"$stub_bin/ptyxis"
    chmod +x "$stub_bin/ptyxis"
    # engine <dir prepended to PATH> <isWSL true|false> <template file>
    engine() {
        PATH="$1:$PATH" chezmoi --config "$tmp/no-config.toml" --source "$repo_root/home" execute-template \
            --override-data "{\"isWSL\":$2}" <"$3"
    }
    native=$(engine "$stub_bin" false "$template" 2>&1) || fail "engine: native-Linux render failed: $native"
    [ -n "$native" ] || fail "engine: renders empty on native Linux with ptyxis on PATH"
    printf '%s\n' "$native" >"$tmp/engine.sh"
    bash -n "$tmp/engine.sh" || fail "engine: native-Linux render is not valid bash"
    [ -z "$(engine "$stub_bin" true "$template" 2>&1)" ] || fail "engine: renders on WSL (isWSL=true); the guard leaked"
    if ! command -v ptyxis >/dev/null 2>&1; then
        [ -z "$(engine "$tmp/none" false "$template" 2>&1)" ] || fail "engine: renders without a ptyxis binary on PATH"
    fi

    # The font externals carry the same gate as the script; nothing else keeps the two in step.
    externals="$repo_root/home/.chezmoiexternal.toml"
    font_entry='.local/share/fonts/cascadiacode-nf-mono'
    engine "$stub_bin" false "$externals" 2>&1 | grep -qF "$font_entry" \
        || fail "externals: no font entry on native Linux with ptyxis on PATH"
    ! engine "$stub_bin" true "$externals" 2>&1 | grep -qF "$font_entry" \
        || fail "externals: font entry rendered on WSL (isWSL=true)"
    if ! command -v ptyxis >/dev/null 2>&1; then
        ! engine "$tmp/none" false "$externals" 2>&1 | grep -qF "$font_entry" \
            || fail "externals: font entry rendered without a ptyxis binary on PATH"
    fi
    # validate-externals renders this file with no chezmoi.toml, so no isWSL key exists.
    # A bare `.isWSL` there fails the render ("map has no entry for key"); CI caught it once.
    PATH="$stub_bin:$PATH" chezmoi --config "$tmp/no-config.toml" --source "$repo_root/home" \
        execute-template <"$externals" >/dev/null 2>"$tmp/nodata.err" \
        || fail "externals: does not render without chezmoi data: $(cat "$tmp/nodata.err")"
else
    printf 'skip: engine render (needs Linux and chezmoi)\n'
fi

# Expand the one fixed fragment without chezmoi, so the scenarios below run anywhere.
while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
        "$guard"|'{{ end -}}') ;;
        '{{ template "scripts/log.sh" }}') cat "$log_fragment" ;;
        *) printf '%s\n' "$line" ;;
    esac
done <"$template" >"$rendered"
bash -n "$rendered" || { printf 'FAIL: rendered script has a syntax error\n' >&2; exit 1; }

# --- stubs --------------------------------------------------------------------
make_case() {
    case_dir="$tmp/$1"
    mkdir -p "$case_dir/bin" "$case_dir/state" "$case_dir/runtime" "$case_dir/home"
    : >"$case_dir/calls.log"
    printf 'true\n' >"$case_dir/state/default.use-system-font"
    printf "'Ubuntu Sans Mono 11'\n" >"$case_dir/state/default.font-name"
    : >"$case_dir/runtime/bus"

    cat >"$case_dir/bin/fc-cache" <<'STUB'
#!/bin/sh
printf 'fc-cache %s\n' "$*" >>"$CASE_DIR/calls.log"
[ "${FC_CACHE_FAILS:-0}" != 1 ] || exit 1
STUB
    cat >"$case_dir/bin/fc-list" <<'STUB'
#!/bin/sh
printf 'fc-list %s\n' "$*" >>"$CASE_DIR/calls.log"
[ "${FONT_MISSING:-0}" = 1 ] || printf 'CaskaydiaCove Nerd Font Mono,CaskaydiaCove NFM\n'
STUB
    cat >"$case_dir/bin/gsettings" <<'STUB'
#!/bin/sh
printf 'gsettings %s\n' "$*" >>"$CASE_DIR/calls.log"
case "$1" in
    list-schemas)
        [ "${SCHEMA_MISSING:-0}" = 1 ] || printf 'org.gnome.Ptyxis\n'
        printf 'org.gnome.Other\n'
        ;;
    get)
        if [ -f "$CASE_DIR/state/$3" ]; then cat "$CASE_DIR/state/$3"; else cat "$CASE_DIR/state/default.$3"; fi
        ;;
    set)
        [ "${SET_FAILS:-0}" != 1 ] || exit 1
        [ "${MEMORY_BACKEND:-0}" != 1 ] || exit 0
        case "$3" in
            font-name) printf "'%s'\n" "$4" >"$CASE_DIR/state/$3" ;;
            *) printf '%s\n' "$4" >"$CASE_DIR/state/$3" ;;
        esac
        ;;
esac
STUB
    cat >"$case_dir/bin/pgrep" <<'STUB'
#!/bin/sh
printf 'pgrep %s\n' "$*" >>"$CASE_DIR/calls.log"
[ "${PTYXIS_RUNNING:-0}" = 1 ]
STUB
    cat >"$case_dir/bin/pkill" <<'STUB'
#!/bin/sh
printf 'pkill %s\n' "$*" >>"$CASE_DIR/calls.log"
STUB
    chmod +x "$case_dir/bin/"*
}

# exec_case [VAR=value ...]  -> runs the subject once in $case_dir; sets $rc and $out.
# Split from make_case so a scenario can change the stubbed state BEFORE the one run:
# a scenario that ran the subject twice would see the first run's calls in its log.
exec_case() {
    out=$(env -i \
        PATH="$case_dir/bin:$PATH" HOME="$case_dir/home" CASE_DIR="$case_dir" \
        XDG_RUNTIME_DIR="$case_dir/runtime" "$@" \
        bash "$rendered" 2>&1)
    rc=$?
    calls="$case_dir/calls.log"
}

# run_case <name> [VAR=value ...]  -> default state, one run
run_case() {
    name=$1
    shift
    make_case "$name"
    exec_case "$@"
}

no_sets() { ! grep -q '^gsettings set' "$calls"; }
has_set() { grep -q "^gsettings set org.gnome.Ptyxis $1 " "$calls"; }

# --- 1. happy path: both keys written, read back, no process killed -------------
run_case happy
[ "$rc" -eq 0 ] || fail "happy: exit $rc"
has_set use-system-font || fail "happy: use-system-font not set"
has_set font-name || fail "happy: font-name not set"
grep -q '^gsettings set org.gnome.Ptyxis font-name CaskaydiaCove Nerd Font Mono 13$' "$calls" \
    || fail "happy: font-name value is not 'CaskaydiaCove Nerd Font Mono 13'"
[ "$(cat "$case_dir/state/use-system-font")" = false ] || fail "happy: use-system-font not false"
printf '%s' "$out" | grep -q 'font set to CaskaydiaCove Nerd Font Mono 13' || fail "happy: no confirmation line"
grep -q '^fc-cache ' "$calls" || fail "happy: fc-cache not run"

# --- 2. already configured: nothing written -------------------------------------
make_case already
printf 'false\n' >"$case_dir/state/use-system-font"
printf "'CaskaydiaCove Nerd Font Mono 13'\n" >"$case_dir/state/font-name"
exec_case
[ "$rc" -eq 0 ] || fail "already: exit $rc"
no_sets || fail "already: wrote although the values already match"

# --- 3. Ptyxis not installed ----------------------------------------------------
run_case no-schema SCHEMA_MISSING=1
[ "$rc" -eq 0 ] || fail "no-schema: exit $rc"
no_sets || fail "no-schema: wrote without the schema"

# --- 4. no user session bus: must not call gsettings set ------------------------
make_case no-bus
rm -f "$case_dir/runtime/bus"
exec_case
[ "$rc" -eq 0 ] || fail "no-bus: exit $rc"
no_sets || fail "no-bus: called gsettings set without a bus (memory-backend false success)"
printf '%s' "$out" | grep -q 'no user session bus' || fail "no-bus: no warning printed"

# --- 5. font not installed: do not select it ------------------------------------
run_case no-font FONT_MISSING=1
[ "$rc" -eq 0 ] || fail "no-font: exit $rc"
no_sets || fail "no-font: selected a font fontconfig cannot find"
printf '%s' "$out" | grep -q 'not found by fontconfig' || fail "no-font: no warning printed"
# run_onchange_ will not retry on a plain apply, so the warning must carry the commands.
printf '%s' "$out" | grep -q "gsettings set org.gnome.Ptyxis font-name" || fail "no-font: no manual command printed"
printf '%s' "$out" | grep -q "again" && fail "no-font: tells the user to apply again, which will not re-run the script"

# --- 5b. no Ptyxis schema AND no font: a box with nothing to configure must stay quiet
run_case no-schema-no-font SCHEMA_MISSING=1 FONT_MISSING=1
[ "$rc" -eq 0 ] || fail "no-schema-no-font: exit $rc"
no_sets || fail "no-schema-no-font: wrote"
printf '%s' "$out" | grep -q '!!' && fail "no-schema-no-font: warned on a machine with nothing to configure"

# --- 6. gsettings set fails: warn, exit 0 ---------------------------------------
run_case set-fails SET_FAILS=1
[ "$rc" -eq 0 ] || fail "set-fails: exit $rc"
printf '%s' "$out" | grep -q 'gsettings set failed' || fail "set-fails: no warning printed"
printf '%s' "$out" | grep -q "gsettings set org.gnome.Ptyxis font-name" || fail "set-fails: no manual command printed"

# --- 7. memory backend: set "succeeds" but nothing persists ----------------------
run_case memory MEMORY_BACKEND=1
[ "$rc" -eq 0 ] || fail "memory: exit $rc"
printf '%s' "$out" | grep -q 'did not stick' || fail "memory: read-back mismatch not reported"

# --- 8. running Ptyxis: warn, never kill ----------------------------------------
run_case running PTYXIS_RUNNING=1
[ "$rc" -eq 0 ] || fail "running: exit $rc"
printf '%s' "$out" | grep -q 'keeps its old font list until it restarts' || fail "running: no restart warning"
! grep -q '^pkill' "$calls" || fail "running: the script killed Ptyxis"

# --- 9. fc-cache failure is a warning, not an abort -----------------------------
run_case fc-fails FC_CACHE_FAILS=1
[ "$rc" -eq 0 ] || fail "fc-fails: exit $rc"
printf '%s' "$out" | grep -q 'fc-cache.*failed' || fail "fc-fails: no warning printed"

if [ "$failures" -ne 0 ]; then
    printf '%d failure(s)\n' "$failures" >&2
    exit 1
fi
printf 'ok: ptyxis-font (10 scenarios + guard)\n'
