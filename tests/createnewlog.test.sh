#!/bin/bash
# createnewlog.test.sh — guard for the `gh run watch` failure handling in the
# POSIX createnewlog (home/.chezmoitemplates/shell-common/base).
#
# `gh run watch --exit-status` exits non-zero both when the run failed and when
# the GitHub API failed (HTTP 502). 2026-12-04: a run that succeeded was reported
# as failed because the jobs API returned 502 for ~5 minutes. createnewlog must
# tell the two apart with `gh run view` and retry the API case.
#
# A fake `gh` and a fake `sleep` sit first on PATH. The fake `gh` reads, per
# call, one line from $WATCH_SEQ (exit code of `run watch`) and one line from
# $VIEW_SEQ (stdout of `run view`, or FAIL to exit 1). The last line repeats.

set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BASE="$ROOT/home/.chezmoitemplates/shell-common/base"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/bin"

cat >"$TMP/bin/gh" <<'EOF'
#!/bin/bash
next() { # next <seq-file> <counter-file>: print line N of seq, last line repeats
    local n=0
    [ -f "$2" ] && n=$(cat "$2")
    n=$((n + 1))
    echo "$n" >"$2"
    local total
    total=$(wc -l <"$1")
    [ "$n" -gt "$total" ] && n=$total
    sed -n "${n}p" "$1"
}
case "$*" in
*"run list"*)
    c=0
    [ -f "$STATE/list" ] && c=$(cat "$STATE/list")
    echo $((c + 1)) >"$STATE/list"
    [ "$c" -eq 0 ] && echo 100 || echo 101
    ;;
*"workflow run"*) exit 0 ;;
*"run watch"*)
    echo x >>"$STATE/watch_calls"
    exit "$(next "$WATCH_SEQ" "$STATE/watch_n")"
    ;;
*"run view"*)
    out="$(next "$VIEW_SEQ" "$STATE/view_n")"
    [ "$out" = FAIL ] && exit 1
    echo "$out"
    ;;
esac
EOF
printf '#!/bin/sh\nexit 0\n' >"$TMP/bin/sleep"
chmod +x "$TMP/bin/gh" "$TMP/bin/sleep"

# Load only the createnewlog function from the template.
eval "$(sed -n '/^createnewlog() {/,/^}/p' "$BASE")"

FAILED=0
# run_case <name> <watch-seq> <view-seq> <expect-rc: zero|nonzero> <expect-watch-calls|-> <expect-stderr-substring|->
run_case() {
    local name="$1" watch="$2" view="$3" want_rc="$4" want_calls="$5" want_err="$6"
    export STATE="$TMP/state-$name"
    mkdir -p "$STATE"
    export WATCH_SEQ="$STATE/watch_seq" VIEW_SEQ="$STATE/view_seq"
    printf '%b\n' "$watch" >"$WATCH_SEQ"
    printf '%b\n' "$view" >"$VIEW_SEQ"
    local rc err
    err="$(PATH="$TMP/bin:$PATH" createnewlog 2>&1 >/dev/null)"
    rc=$?
    local ok=1
    if [ "$want_rc" = zero ] && [ "$rc" -ne 0 ]; then ok=0; fi
    if [ "$want_rc" = nonzero ] && [ "$rc" -eq 0 ]; then ok=0; fi
    if [ "$want_calls" != - ]; then
        local calls
        calls=$(wc -l <"$STATE/watch_calls")
        [ "$calls" -eq "$want_calls" ] || ok=0
    fi
    if [ "$want_err" != - ]; then
        case "$err" in *"$want_err"*) ;; *) ok=0 ;; esac
    fi
    if [ "$ok" -eq 1 ]; then
        echo "PASS  $name"
    else
        echo "FAIL  $name (rc=$rc, stderr=$err)"
        FAILED=1
    fi
}

URL='https://github.com/idontwannarock/worklogs/actions/runs/101'

run_case run-failed '1' 'completed/failure' nonzero 1 "$URL"
run_case watch-502-then-ok '1\n0' 'FAIL' zero 2 -
run_case watch-nonzero-run-succeeded '1' 'completed/success' zero 1 -
run_case never-completes '1' 'in_progress/' nonzero 120 "$URL"

exit "$FAILED"
