#!/usr/bin/env bash
set -u

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
export PROMPT_AUTO_ENABLE=0
# shellcheck source=../prompt.sh
. "$ROOT/prompt.sh"

cat > "$TMP/prompt.yml" <<'YAML'
max_dir_length: 8
YAML
__prompt_load_config "$TMP/prompt.yml"

if [[ $PROMPT_CFG_MAX_DIR_LENGTH != '8' ]]; then
  printf 'expected lower bound to load\n' >&2
  exit 1
fi

mkdir -p "$TMP/alpha-beta-gamma"
cd "$TMP/alpha-beta-gamma" || exit 1
value=$(__prompt_dir)
if (( ${#value} > 8 )); then
  printf 'directory not truncated: %s\n' "$value" >&2
  exit 1
fi
printf 'max dir guard ok\n'
