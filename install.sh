#!/usr/bin/env bash

################################################################################
# You can modify this file as much as you want. It will not be overwritten by
# the framework.
#
# By the time execution reaches your code, inputs are validated.
#
# # DEST_OPTION_CHOSEN
# DEST_ARG
# 
# 
# SKILL_ARGS
# SKILL_ARG_COUNT
# 
#
# .log writes a log line. The first argument is the level.
# --verbose raises the level.
# Common functions are sourced before your code. Names start with a dot.
#
# To run your script, execute
# install.sh
################################################################################

if [ -n "${LICKETY_SCRIPT_HOME+set}" ] && [ -d "$LICKETY_SCRIPT_HOME/scripts/install" ]; then
  . "$LICKETY_SCRIPT_HOME/scripts/install/common/ls-logging.sh"
  . "$LICKETY_SCRIPT_HOME/scripts/install/common/ls-functions.sh"
  . "$LICKETY_SCRIPT_HOME/scripts/install/lickety-install.sh" "$@"
else
  _ls_here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd) || exit 1
  . "$_ls_here/do-not-modify/common/ls-logging.sh"
  . "$_ls_here/do-not-modify/common/ls-functions.sh"
  . "$_ls_here/do-not-modify/lickety-install.sh" "$@"
  unset _ls_here
fi

# Your code goes below.
.strict
.need cp
root=$(CDPATH= cd -- "$(.dirname "$0")" && pwd) || .die "could not find this script"
src="$root/skills"
.need_dir "$src" || .die "missing skills directory: $src"
if [ "$DEST_OPTION_CHOSEN" -eq 1 ]; then
  dest="$DEST_ARG"
else
  dest="${HOME}/.grok/skills"
fi
.ensure_dir "$dest" >/dev/null || .die "could not create $dest"
copy_one() {
  name="$1"
  case "$name" in
    ""|*[!a-z0-9-]*|-*|*-|*--*) .die "skill name must be lowercase letters, numbers, and hyphens: $name" ;;
  esac
  case "$name" in
    easy-easy-sso|easy-easy-ui|leitz-voice|tailwind-ui|plainkit-private) .die "refusing private skill: $name" ;;
  esac
  .need_dir "$src/$name" || .die "no skill named $name"
  if [ -e "$dest/$name" ]; then
    rm -rf -- "$dest/$name" || .die "could not replace $dest/$name"
  fi
  cp -R -- "$src/$name" "$dest/$name" || .die "could not copy $name"
  printf '%s\n' "$dest/$name"
}
if [ "${SKILL_ARG_COUNT:-0}" -eq 0 ]; then
  found=0
  while IFS= read -r name; do
    [ -n "$name" ] || continue
    [ -d "$src/$name" ] || continue
    [ -f "$src/$name/SKILL.md" ] || continue
    copy_one "$name"
    found=1
  done <<LIST
$(.list_dir "$src")
LIST
  [ "$found" -eq 1 ] || .die "no skills to copy"
else
  for name in "${SKILL_ARGS[@]}"; do
    copy_one "$name"
  done
fi

