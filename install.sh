#!/usr/bin/env bash
set -euo pipefail

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/bash-prompt"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/bash-prompt"
BASHRC="${HOME}/.bashrc"

if [[ ! -f "$ROOT/prompt.sh" || ! -f "$ROOT/config/prompt.yml" ]]; then
  printf 'source files missing\n' >&2
  exit 1
fi

if ! mkdir -p "$DATA_DIR" "$CONFIG_DIR"; then
  printf 'cannot create install directories\n' >&2
  exit 2
fi

cp "$ROOT/prompt.sh" "$DATA_DIR/prompt.sh"
if [[ ! -f "$CONFIG_DIR/prompt.yml" ]]; then
  cp "$ROOT/config/prompt.yml" "$CONFIG_DIR/prompt.yml"
fi

if [[ ! -f "$BASHRC" ]]; then
  : > "$BASHRC"
fi

if ! grep -Fq '# bash-prompt: begin' "$BASHRC"; then
  {
    printf '\n%s\n' '# bash-prompt: begin'
    printf 'export PROMPT_CONFIG_FILE="%s"\n' "$CONFIG_DIR/prompt.yml"
    printf 'source "%s"\n' "$DATA_DIR/prompt.sh"
    printf '%s\n' '# bash-prompt: end'
  } >> "$BASHRC"
fi

printf 'installed bash prompt in %s\n' "$DATA_DIR"
