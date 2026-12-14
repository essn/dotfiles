#!/usr/bin/env bash
# Rewrite tool versions in the mise config to the versions `mise ls` reports as installed.
# Entries set to "latest" are pinned to the installed version; "lts" is left alone.
# Usage: ./update-mise-versions.sh [config.toml]
set -euo pipefail

file=${1:-modules/home/programs/mise/config.toml}

in_tools=0
while IFS= read -r line; do
  if [[ $line == \[* ]]; then
    [[ $line == "[tools]" ]] && in_tools=1 || in_tools=0
    continue
  fi
  ((in_tools)) || continue
  [[ $line =~ ^\"?([^\"=[:space:]]+)\"?[[:space:]]*=[[:space:]]*\"([^\"]*)\" ]] || continue
  tool=${BASH_REMATCH[1]}
  current=${BASH_REMATCH[2]}

  if [[ $current == lts ]]; then
    continue
  fi

  installed=$(mise ls --json "$tool" | jq -r '
    (if type == "object" then [.[][]] else . end)
    | map(select(.installed))
    | (map(select(.active))[0] // .[-1]).version // empty')

  if [[ -z $installed ]]; then
    echo "skip   $tool: not installed" >&2
    continue
  fi
  if [[ $installed == "$current" ]]; then
    echo "same   $tool $current"
    continue
  fi

  tool=$tool new=$installed perl -pi -e '
    s/(=\s*")[^"]*(")/$1$ENV{new}$2/ if /^"?\Q$ENV{tool}\E"?\s*=\s*"/' "$file"
  echo "update $tool $current -> $installed"
done <"$file"
