#!/usr/bin/env bash
# Common functions for the entry script. Names start with a dot.
# Bash and zsh use the same behavior.

__LS_EXIT_ARMED=0
__LS_CLEANUPS=""
__LS_RM_DIRS=""
__LS_RM_FILES=""

function .die() {
  printf '%s\n' "$*" >&2
  exit 1
}

function .warn() {
  printf '%s\n' "$*" >&2
}

function .have() {
  command -v "$1" >/dev/null 2>&1
}

function .need() {
  if .have "$1"; then
    return 0
  fi
  printf '%s\n' "missing command: $1" >&2
  exit 1
}

function .need_file() {
  if [ -f "$1" ]; then
    return 0
  fi
  printf '%s\n' "missing file: $1" >&2
  exit 1
}

function .need_dir() {
  if [ -d "$1" ]; then
    return 0
  fi
  printf '%s\n' "missing directory: $1" >&2
  exit 1
}

function .strict() {
  set -euo pipefail
}

function .quiet() {
  "$@" >/dev/null 2>&1
}

function __ls_in_subshell() {
  if [ -n "${ZSH_VERSION-}" ]; then
    [ "${ZSH_SUBSHELL:-0}" -gt 0 ]
  else
    [ "${BASH_SUBSHELL:-0}" -gt 0 ]
  fi
}

function __ls_require_parent() {
  if __ls_in_subshell; then
    printf '%s\n' "exit cleanup must run in the script, not in a substitution" >&2
    return 1
  fi
  return 0
}

function __ls_arm_exit() {
  # The EXIT trap is installed when this file is sourced. Setting it
  # inside a function is local to that function on zsh.
  __ls_require_parent || return 1
  __LS_EXIT_ARMED=1
}

function __ls_run_cleanups() {
  # zsh runs an EXIT trap when a substitution ends. Clean only the script.
  if __ls_in_subshell; then
    return 0
  fi
  local line dirs files cmds
  dirs="$__LS_RM_DIRS"
  files="$__LS_RM_FILES"
  cmds="$__LS_CLEANUPS"
  __LS_RM_DIRS=""
  __LS_RM_FILES=""
  __LS_CLEANUPS=""
  while IFS= read -r line || [ -n "$line" ]; do
    [ -n "$line" ] || continue
    rm -rf -- "$line" || true
  done <<EOF
$dirs
EOF
  while IFS= read -r line || [ -n "$line" ]; do
    [ -n "$line" ] || continue
    rm -f -- "$line" || true
  done <<EOF
$files
EOF
  while IFS= read -r line || [ -n "$line" ]; do
    [ -n "$line" ] || continue
    eval "$line" || true
  done <<EOF
$cmds
EOF
}

function .on_exit() {
  if [ -n "$__LS_CLEANUPS" ]; then
    __LS_CLEANUPS="$1
$__LS_CLEANUPS"
  else
    __LS_CLEANUPS="$1"
  fi
  __ls_arm_exit
}

function .cleanup() {
  __ls_run_cleanups
}

function __ls_set() {
  local name="$1" value="$2" quoted
  case "$name" in
    [A-Za-z_][A-Za-z0-9_]*) ;;
    *) return 1 ;;
  esac
  quoted=$(printf '%q' "$value")
  eval "$name=$quoted"
}

function .tmpdir() {
  local name="${1-}" dir
  [ -n "$name" ] || return 1
  __ls_require_parent || return 1
  dir=$(mktemp -d) || return 1
  if [ -n "$__LS_RM_DIRS" ]; then
    __LS_RM_DIRS="$dir
$__LS_RM_DIRS"
  else
    __LS_RM_DIRS="$dir"
  fi
  __ls_arm_exit || return 1
  __ls_set "$name" "$dir" || return 1
}

function .tmpfile() {
  local name="${1-}" file
  [ -n "$name" ] || return 1
  __ls_require_parent || return 1
  file=$(mktemp) || return 1
  if [ -n "$__LS_RM_FILES" ]; then
    __LS_RM_FILES="$file
$__LS_RM_FILES"
  else
    __LS_RM_FILES="$file"
  fi
  __ls_arm_exit || return 1
  __ls_set "$name" "$file" || return 1
}

function .trim() {
  local s="${1-}"
  while [ "${s#[[:space:]]}" != "$s" ]; do
    s="${s#[[:space:]]}"
  done
  while [ "${s%[[:space:]]}" != "$s" ]; do
    s="${s%[[:space:]]}"
  done
  printf '%s\n' "$s"
}

function .blank() {
  local t
  t=$(.trim "${1-}")
  [ -z "$t" ]
}

function .lower() {
  printf '%s\n' "${1-}" | LC_ALL=C tr '[:upper:]' '[:lower:]'
}

function .upper() {
  printf '%s\n' "${1-}" | LC_ALL=C tr '[:lower:]' '[:upper:]'
}

function .len() {
  local s="${1-}"
  printf '%s\n' "${#s}"
}

function .contains() {
  case "${1-}" in
    *"${2-}"*) return 0 ;;
    *) return 1 ;;
  esac
}

function .prefix() {
  case "${1-}" in
    "${2-}"*) return 0 ;;
    *) return 1 ;;
  esac
}

function .suffix() {
  case "${1-}" in
    *"${2-}") return 0 ;;
    *) return 1 ;;
  esac
}

function .strip_prefix() {
  local s="${1-}" p="${2-}"
  if .prefix "$s" "$p"; then
    printf '%s\n' "${s#"$p"}"
    return 0
  fi
  printf '%s\n' "$s"
  return 1
}

function .strip_suffix() {
  local s="${1-}" p="${2-}"
  if .suffix "$s" "$p"; then
    printf '%s\n' "${s%"$p"}"
    return 0
  fi
  printf '%s\n' "$s"
  return 1
}

function .replace() {
  local s="${1-}" old="${2-}" new="${3-}" out="" head
  if [ -z "$old" ]; then
    printf '%s\n' "$s"
    return 1
  fi
  while case "$s" in *"$old"*) true ;; *) false ;; esac; do
    head=${s%%"$old"*}
    out="${out}${head}${new}"
    s=${s#*"$old"}
  done
  printf '%s\n' "${out}${s}"
}

function .join() {
  local sep="${1-}" out="" first=1 item
  shift
  for item in "$@"; do
    if [ "$first" -eq 1 ]; then
      out="$item"
      first=0
    else
      out="${out}${sep}${item}"
    fi
  done
  printf '%s\n' "$out"
}

function .repeat() {
  local s="${1-}" n="${2-}" i=0 out=""
  case "$n" in
    ''|*[!0-9]*) return 1 ;;
  esac
  while [ "$i" -lt "$n" ]; do
    out="${out}${s}"
    i=$((i + 1))
  done
  printf '%s\n' "$out"
}

function .contains_word() {
  printf '%s\n' "${1-}" | tr ' \t' '\n\n' | grep -Fx -q -- "${2-}"
}

function .matches() {
  local s="${1-}" pat="${2-}"
  if [ -n "${ZSH_VERSION-}" ]; then
    eval '[[ "$s" == ${~pat} ]]'
  else
    [[ "$s" == $pat ]]
  fi
}

function .foreach() {
  local file="$1" line
  shift
  [ -r "$file" ] || return 1
  while IFS= read -r line || [ -n "$line" ]; do
    "$@" "$line" || return $?
  done < "$file"
}

function .count_lines() {
  local file="$1" line n=0
  [ -r "$file" ] || return 1
  while IFS= read -r line || [ -n "$line" ]; do
    n=$((n + 1))
  done < "$file"
  printf '%s\n' "$n"
}

function .first_line() {
  local file="$1" line
  [ -r "$file" ] || return 1
  if IFS= read -r line < "$file" || [ -n "$line" ]; then
    printf '%s\n' "$line"
    return 0
  fi
  return 1
}

function .last_line() {
  local file="$1" line last="" seen=0
  [ -r "$file" ] || return 1
  while IFS= read -r line || [ -n "$line" ]; do
    last="$line"
    seen=1
  done < "$file"
  [ "$seen" -eq 1 ] || return 1
  printf '%s\n' "$last"
}

function .indent() {
  local n="${1-}" text="${2-}" pad="" i=0 line
  case "$n" in
    ''|*[!0-9]*) return 1 ;;
  esac
  while [ "$i" -lt "$n" ]; do
    pad="${pad} "
    i=$((i + 1))
  done
  printf '%s\n' "$text" | while IFS= read -r line || [ -n "$line" ]; do
    printf '%s%s\n' "$pad" "$line"
  done
}

function .unique_lines() {
  [ -r "$1" ] || return 1
  awk '!seen[$0]++' "$1"
}

function .sort_lines() {
  [ -r "$1" ] || return 1
  LC_ALL=C sort -- "$1"
}

function .abspath() {
  local target="${1-}" dir base
  [ -n "$target" ] || return 1
  if [ "$target" = "/" ]; then
    printf '%s\n' "/"
    return 0
  fi
  if [ -d "$target" ]; then
    (CDPATH= cd -- "$target" && pwd -P) || return 1
    return 0
  fi
  dir=$(dirname -- "$target") || return 1
  base=$(basename -- "$target") || return 1
  if [ -d "$dir" ]; then
    printf '%s/%s\n' "$(CDPATH= cd -- "$dir" && pwd -P)" "$base"
    return 0
  fi
  case "$target" in
    /*) printf '%s\n' "$target" ;;
    *) printf '%s/%s\n' "$(pwd -P)" "$target" ;;
  esac
}

function .ensure_dir() {
  mkdir -p -- "$1" || return 1
  printf '%s\n' "$1"
}

function .exists() {
  [ -e "$1" ] || [ -L "$1" ]
}

function .readable() {
  [ -r "$1" ]
}

function .writable() {
  [ -w "$1" ]
}

function .backup() {
  local src="$1" dest n=1
  [ -e "$src" ] || return 1
  dest="${src}.bak"
  if [ -e "$dest" ]; then
    while [ -e "${src}.bak.${n}" ]; do
      n=$((n + 1))
    done
    dest="${src}.bak.${n}"
  fi
  cp -p -- "$src" "$dest" || return 1
  printf '%s\n' "$dest"
}

function .extension() {
  local base
  base=$(basename -- "$1") || return 1
  case "$base" in
    .*.*) printf '%s\n' "${base##*.}" ;;
    *.*)
      case "$base" in
        .*) printf '\n' ;;
        *) printf '%s\n' "${base##*.}" ;;
      esac
      ;;
    *) printf '\n' ;;
  esac
}

function .stripext() {
  local dir base stripped
  dir=$(dirname -- "$1") || return 1
  base=$(basename -- "$1") || return 1
  case "$base" in
    .*.*) stripped="${base%.*}" ;;
    .*) stripped="$base" ;;
    *.*) stripped="${base%.*}" ;;
    *) stripped="$base" ;;
  esac
  if [ "$dir" = "." ]; then
    printf '%s\n' "$stripped"
  else
    printf '%s/%s\n' "$dir" "$stripped"
  fi
}

function .empty_dir() {
  local dir="$1" any
  [ -d "$dir" ] || return 1
  any=$(find "$dir" -mindepth 1 -maxdepth 1 -print 2>/dev/null | head -n 1)
  [ -z "$any" ]
}

function .is_int() {
  local s="${1-}"
  case "$s" in
    [+-]*) s="${s#?}" ;;
  esac
  [ -n "$s" ] || return 1
  case "$s" in
    *[!0-9]*) return 1 ;;
  esac
  return 0
}

function __ls_dec() {
  local s="$1" sign=""
  case "$s" in
    -*) sign="-"; s="${s#-}" ;;
    +*) s="${s#+}" ;;
  esac
  while [ "${s#0}" != "$s" ]; do
    s="${s#0}"
  done
  [ -n "$s" ] || s=0
  printf '%s%s\n' "$sign" "$s"
}

function .least() {
  local a="${1-}" b="${2-}" ad bd
  .is_int "$a" || return 1
  .is_int "$b" || return 1
  ad=$(__ls_dec "$a")
  bd=$(__ls_dec "$b")
  if [ "$ad" -le "$bd" ]; then
    printf '%s\n' "$ad"
  else
    printf '%s\n' "$bd"
  fi
}

function .greatest() {
  local a="${1-}" b="${2-}" ad bd
  .is_int "$a" || return 1
  .is_int "$b" || return 1
  ad=$(__ls_dec "$a")
  bd=$(__ls_dec "$b")
  if [ "$ad" -ge "$bd" ]; then
    printf '%s\n' "$ad"
  else
    printf '%s\n' "$bd"
  fi
}

function .clamp() {
  local v="${1-}" lo="${2-}" hi="${3-}" vd lod hid
  .is_int "$v" || return 1
  .is_int "$lo" || return 1
  .is_int "$hi" || return 1
  vd=$(__ls_dec "$v")
  lod=$(__ls_dec "$lo")
  hid=$(__ls_dec "$hi")
  if [ "$lod" -gt "$hid" ]; then
    return 1
  fi
  if [ "$vd" -lt "$lod" ]; then
    printf '%s\n' "$lod"
  elif [ "$vd" -gt "$hid" ]; then
    printf '%s\n' "$hid"
  else
    printf '%s\n' "$vd"
  fi
}

function .retry() {
  local __ls_n="${1-}" __ls_i=1 __ls_rc=1
  shift || return 1
  case "$__ls_n" in
    ''|*[!0-9]*) return 1 ;;
  esac
  [ "$__ls_n" -ge 1 ] || return 1
  while [ "$__ls_i" -le "$__ls_n" ]; do
    __ls_rc=0
    "$@" || __ls_rc=$?
    if [ "$__ls_rc" -eq 0 ]; then
      return 0
    fi
    __ls_i=$((__ls_i + 1))
  done
  return "$__ls_rc"
}

function .lock() {
  local dir="${1-}"
  [ -n "$dir" ] || return 1
  __ls_require_parent || return 1
  if mkdir -- "$dir" 2>/dev/null; then
    if [ -n "$__LS_RM_DIRS" ]; then
      __LS_RM_DIRS="$dir
$__LS_RM_DIRS"
    else
      __LS_RM_DIRS="$dir"
    fi
    __ls_arm_exit
    return 0
  fi
  if [ -d "$dir" ]; then
    printf '%s\n' "locked: $dir" >&2
    return 1
  fi
  printf '%s\n' "lock failed: $dir" >&2
  return 1
}

function .quote() {
  printf '%q\n' "${1-}"
}

function .confirm() {
  local prompt="${1-Proceed?}" reply
  printf '%s [y/N] ' "$prompt" >&2
  IFS= read -r reply || return 1
  case "$reply" in
    y|Y|yes|YES|Yes) return 0 ;;
    *) return 1 ;;
  esac
}

function .urlencode() {
  local rest="${1-}" c out="" code
  while [ -n "$rest" ]; do
    c=${rest%"${rest#?}"}
    rest=${rest#?}
    case "$c" in
      [A-Za-z0-9.~_-]) out="${out}${c}" ;;
      *)
        code=$(printf '%02X' "'$c")
        out="${out}%${code}"
        ;;
    esac
  done
  printf '%s\n' "$out"
}

function .urldecode() {
  local rest="${1-}" c hex out="" oct
  while [ -n "$rest" ]; do
    c=${rest%"${rest#?}"}
    rest=${rest#?}
    if [ "$c" = "%" ]; then
      hex=${rest%"${rest#??}"}
      case "$hex" in
        [0-9A-Fa-f][0-9A-Fa-f])
          rest=${rest#??}
          oct=$(printf '%03o' "$((16#$hex))")
          c=$(printf '%b' "\\${oct}")
          ;;
      esac
    fi
    out="${out}${c}"
  done
  printf '%s\n' "$out"
}

function .is_file() {
  [ -f "$1" ]
}

function .is_dir() {
  [ -d "$1" ]
}

function .is_link() {
  [ -L "$1" ]
}

function .is_exec() {
  [ -x "$1" ]
}

function .basename() {
  [ -n "${1-}" ] || return 1
  basename -- "$1"
}

function .dirname() {
  [ -n "${1-}" ] || return 1
  dirname -- "$1"
}

function .list_dir() {
  local dir="${1-}" __ls_entry
  [ -d "$dir" ] || return 1
  find "$dir" -mindepth 1 -maxdepth 1 -print | LC_ALL=C sort | while IFS= read -r __ls_entry || [ -n "$__ls_entry" ]; do
    basename -- "$__ls_entry"
  done
}

function .same() {
  [ -f "$1" ] || return 1
  [ -f "$2" ] || return 1
  cmp -s -- "$1" "$2"
}

function .filesize() {
  local n
  [ -f "$1" ] || return 1
  n=$(wc -c < "$1" | tr -d '[:space:]') || return 1
  printf '%s\n' "$n"
}

function .sha256() {
  local out
  [ -f "$1" ] || return 1
  if command -v sha256sum >/dev/null 2>&1; then
    out=$(sha256sum -- "$1") || return 1
  elif command -v shasum >/dev/null 2>&1; then
    out=$(shasum -a 256 -- "$1") || return 1
  else
    printf '%s\n' "missing command: sha256sum" >&2
    return 1
  fi
  printf '%s\n' "${out%% *}"
}

# Installed at source time so zsh keeps it for the whole script.
trap __ls_run_cleanups EXIT
