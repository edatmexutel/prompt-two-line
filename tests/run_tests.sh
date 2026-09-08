#!/usr/bin/env bash
set -u

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
PASS=0
FAIL=0

export PROMPT_AUTO_ENABLE=0
# shellcheck source=../prompt.sh
. "$ROOT/prompt.sh"

ok() {
  PASS=$((PASS + 1))
  printf 'ok %s\n' "$1"
}

bad() {
  FAIL=$((FAIL + 1))
  printf 'not ok %s: %s\n' "$1" "$2"
}

assert_eq() {
  local name=$1 expected=$2 actual=$3
  if [[ $actual == "$expected" ]]; then
    ok "$name"
  else
    bad "$name" "expected [$expected], got [$actual]"
  fi
}

test_defaults() {
  __prompt_defaults
  assert_eq 'default time format' '%H:%M' "$PROMPT_CFG_TIME_FORMAT"
  assert_eq 'default max length' '40' "$PROMPT_CFG_MAX_DIR_LENGTH"
}

test_yaml() {
  local cfg=$TMP/prompt.yml
  cat > "$cfg" <<'YAML'
time_format: '%H'
time_color: '33'
dir_color: '32'
max_dir_length: 12
show_status: false
YAML
  __prompt_load_config "$cfg"
  assert_eq 'yaml time format' '%H' "$PROMPT_CFG_TIME_FORMAT"
  assert_eq 'yaml max length' '12' "$PROMPT_CFG_MAX_DIR_LENGTH"
  assert_eq 'yaml status flag' 'false' "$PROMPT_CFG_SHOW_STATUS"
}

test_invalid_values() {
  local cfg=$TMP/bad.yml
  cat > "$cfg" <<'YAML'
max_dir_length: 2
dir_color: red
show_status: maybe
YAML
  __prompt_defaults
  __prompt_load_config "$cfg"
  assert_eq 'reject short length' '40' "$PROMPT_CFG_MAX_DIR_LENGTH"
  assert_eq 'reject color word' '34' "$PROMPT_CFG_DIR_COLOR"
  assert_eq 'reject status word' 'true' "$PROMPT_CFG_SHOW_STATUS"
}

test_time() {
  PROMPT_CFG_TIME_FORMAT='%H'
  local value
  value=$(__prompt_time)
  if [[ $value =~ ^[0-9]{2}$ ]]; then
    ok 'time format'
  else
    bad 'time format' "$value"
  fi
}

test_dir_truncation() {
  local old=$PWD
  mkdir -p "$TMP/alpha-beta-gamma-delta"
  cd "$TMP/alpha-beta-gamma-delta" || exit 1
  PROMPT_CFG_MAX_DIR_LENGTH=14
  local value
  value=$(__prompt_dir)
  cd "$old" || exit 1
  if (( ${#value} <= 14 )) && [[ $value == ...* ]]; then
    ok 'directory truncation'
  else
    bad 'directory truncation' "$value"
  fi
}

test_build() {
  PROMPT_CFG_TIME_FORMAT='%H:%M'
  __prompt_build 0
  if [[ $PS1 == *'\n'* ]]; then
    ok 'two-line ps1'
  else
    bad 'two-line ps1' 'missing newline'
  fi
  if [[ $PS1 == *'$ ' ]]; then
    ok 'ps1 prompt marker'
  else
    bad 'ps1 prompt marker' "$PS1"
  fi
}

test_defaults
test_yaml
test_invalid_values
test_time
test_dir_truncation
test_build

printf '%s passed, %s failed\n' "$PASS" "$FAIL"
[[ $FAIL -eq 0 ]]
