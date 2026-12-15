#!/usr/bin/env bash
# Usage: retire.sh list | apply (--all | <path>...) | sources
set -u

skill_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
state_dir=${RETIRE_DIR:-$HOME/.agent/local/retire}
done_file=$state_dir/done.tsv
sources_file=$state_dir/sources
trash_root=$state_dir/trash

die() { printf 'retire: %s\n' "$*" >&2; exit 1; }

safe_path() {
  local p=$1
  case $p in
    ''|/*|~*|*\\*|*'*'*|*'?'*|*'['*|.|..|../*|*/..|*/../*) return 1 ;;
    .agent/local/retire|.agent/local/retire/*) return 1 ;;
  esac
  return 0
}

source_files() {
  printf '%s\n' "$skill_dir/reference/removals.tsv"
  [ -f "$sources_file" ] || return 0
  local line
  while IFS= read -r line || [ -n "$line" ]; do
    line=${line%$'\r'}
    case $line in ''|'#'*) continue ;; '~/'*) line=$HOME/${line#\~/} ;; esac
    if [ -f "$line" ]; then printf '%s\n' "$line"
    else printf 'retire: source list not found: %s\n' "$line" >&2; fi
  done <"$sources_file"
}

is_done() {
  [ -f "$done_file" ] || return 1
  awk -F'\t' -v p="$1" '$3 == p { found = 1 } END { exit !found }' "$done_file"
}

pending() {
  local src line path reason
  while IFS= read -r src; do
    while IFS= read -r line || [ -n "$line" ]; do
      line=${line%$'\r'}
      case $line in ''|'#'*) continue ;; esac
      path=${line%%$'\t'*}
      reason=
      case $line in *$'\t'*) reason=${line#*$'\t'} ;; esac
      safe_path "$path" || { printf 'retire: skipped unsafe path in %s: %s\n' "$src" "$path" >&2; continue; }
      [ -e "$HOME/$path" ] || [ -L "$HOME/$path" ] || continue
      is_done "$path" && continue
      printf '%s\t%s\t%s\n' "$src" "$path" "$reason"
    done <"$src"
  done < <(source_files)
}

cmd_list() {
  local n=0 src path reason size
  while IFS=$'\t' read -r src path reason; do
    size=$(du -sk "$HOME/$path" 2>/dev/null | cut -f1)
    printf '%s\t%s KB\t%s\n' "$path" "${size:-?}" "$reason"
    n=$((n + 1))
  done < <(pending)
  printf '%d pending\n' "$n" >&2
}

cmd_apply() {
  [ $# -gt 0 ] || die "apply needs --all or one or more paths"
  local want_all=0 src path reason n=0 stamp dest
  if [ "$1" = --all ]; then want_all=1; shift; fi
  stamp=$(date +%Y%m%d-%H%M%S)
  mkdir -p "$state_dir" || die "cannot create $state_dir"
  while IFS=$'\t' read -r src path reason; do
    if [ "$want_all" = 0 ]; then
      case " $* " in *" $path "*) ;; *) continue ;; esac
    fi
    dest=$trash_root/$stamp/$path
    mkdir -p "$(dirname "$dest")" && mv "$HOME/$path" "$dest" || { printf 'retire: failed to move %s\n' "$path" >&2; continue; }
    printf '%s\t%s\t%s\t%s\n' "$(date +%Y-%m-%d)" "$src" "$path" "$dest" >>"$done_file"
    printf 'moved %s -> %s\n' "$path" "$dest"
    n=$((n + 1))
  done < <(pending)
  printf '%d moved\n' "$n" >&2
}

case ${1:-} in
  list) cmd_list ;;
  apply) shift; cmd_apply "$@" ;;
  sources) source_files ;;
  *) die "usage: retire.sh list | apply (--all | <path>...) | sources" ;;
esac
