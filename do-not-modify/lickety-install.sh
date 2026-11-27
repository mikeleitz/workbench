#!/usr/bin/env bash

function .printHelp() {
  echo "Uses Lickety Script Framework v3.3.3 <https://licketyscript.app>"
  echo "Framework by mleitz1 <https://x.com/mleitz1>"
  echo "install.sh (November 23, 2026)"
  echo "Copyright (c) 2026 Leitz"
  echo "MIT License"
  echo ""
  echo "Usage:"
  echo "install [-options] SKILL..."
  echo "Help:"
  echo "      -h, --help           give this help list"
  echo "      -v, --verbose        verbose operation"
  echo "      -d, --dest directory that receives the skill copies (string, default '')"

  echo "      SKILL... skill to copy. Repeat for several. Omit to copy every skill."

  exit 0
}

DEST_OPTION_CHOSEN=0
DEST_ARG=''


_ls_positionals=()
while [ $# -gt 0 ]; do
  case "$1" in
  -h | --help)
    .printHelp
    ;;
  -v | --verbose)
    __VERBOSE=7
    ;;
  -d | --dest)
    if [ $# -lt 2 ]; then
      echo "dest is invalid: value is required" >&2
      exit 1
    fi
    DEST_OPTION_CHOSEN=1
    DEST_ARG="$2"
    shift
    ;;

  --)
    shift
    break
    ;;
  -*)
    echo "unknown option: $1" >&2
    exit 3
    ;;
  *)
    _ls_positionals[${#_ls_positionals[@]}]="$1"
    ;;
  esac
  shift
done

while [ $# -gt 0 ]; do
  _ls_positionals[${#_ls_positionals[@]}]="$1"
  shift
done

_ls_i=0
SKILL_ARGS=()
SKILL_ARG_COUNT=0
while [ "$_ls_i" -lt "${#_ls_positionals[@]}" ]; do
  SKILL_ARGS["${SKILL_ARG_COUNT}"]="${_ls_positionals[$_ls_i]}"
  SKILL_ARG_COUNT=$(( SKILL_ARG_COUNT + 1 ))
  _ls_i=$(( _ls_i + 1 ))
done

if [ "$_ls_i" -lt "${#_ls_positionals[@]}" ]; then
  echo "unexpected positional: ${_ls_positionals[$_ls_i]}" >&2
  exit 3
fi

# No per-skill checks. An empty for/do/done loop is a syntax error on bash 3.2.
unset _ls_pat

function .logAllVariables() {
  :
  .log 7 'DEST_OPTION_CHOSEN: ' "$DEST_OPTION_CHOSEN"
  .log 7 'DEST_ARG: ' "$DEST_ARG"

  .log 7 'SKILL_ARG_COUNT: ' "$SKILL_ARG_COUNT"

}

.logAllVariables
