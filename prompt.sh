#!/usr/bin/env bash
# Two-line bash prompt with time and directory.
# Sourced from .bashrc; reads a small YAML file.

PROMPT_CFG_TIME_FORMAT='%H:%M'
PROMPT_CFG_TIME_COLOR='36'
PROMPT_CFG_DIR_COLOR='34'
PROMPT_CFG_MAX_DIR_LENGTH='40'
PROMPT_CFG_SHOW_STATUS='true'

__prompt_defaults() {
  PROMPT_CFG_TIME_FORMAT='%H:%M'
  PROMPT_CFG_TIME_COLOR='36'
  PROMPT_CFG_DIR_COLOR='34'
  PROMPT_CFG_MAX_DIR_LENGTH='40'
  PROMPT_CFG_SHOW_STATUS='true'
}

__prompt_trim() {
  local value=$1
  value=${value#"${value%%[![:space:]]*}"}
  value=${value%"${value##*[![:space:]]}"}
  printf '%s' "$value"
}

__prompt_unquote() {
  local value=$1
  if [[ $value == \"*\" && $value == *\" ]]; then
    value=${value:1:${#value}-2}
  elif [[ $value == \'*\' && $value == *\' ]]; then
    value=${value:1:${#value}-2}
  fi
  printf '%s' "$value"
}

__prompt_load_config() {
  local file=${1:-${PROMPT_CONFIG_FILE:-}}
  local line key value
  __prompt_defaults
  [[ -n $file && -r $file ]] || return 0
  while IFS= read -r line || [[ -n $line ]]; do
    line=${line%$'\r'}
    [[ $line =~ ^[[:space:]]*# ]] && continue
    [[ $line =~ ^[[:space:]]*$ ]] && continue
    if [[ $line =~ ^([a-z_]+):[[:space:]]*(.*)$ ]]; then
      key=${BASH_REMATCH[1]}
      value=$(__prompt_unquote "$(__prompt_trim "${BASH_REMATCH[2]}")")
      case $key in
        time_format) PROMPT_CFG_TIME_FORMAT=$value ;;
        time_color)
          [[ $value =~ ^[0-9]+$ ]] && PROMPT_CFG_TIME_COLOR=$value
          ;;
        dir_color)
          [[ $value =~ ^[0-9]+$ ]] && PROMPT_CFG_DIR_COLOR=$value
          ;;
        max_dir_length)
          if [[ $value =~ ^[0-9]+$ ]] && (( value >= 8 && value <= 200 )); then
            PROMPT_CFG_MAX_DIR_LENGTH=$value
          fi
          ;;
        show_status)
          [[ $value == true || $value == false ]] && PROMPT_CFG_SHOW_STATUS=$value
          ;;
      esac
    fi
  done < "$file"
}

__prompt_time() {
  date +"$PROMPT_CFG_TIME_FORMAT"
}

__prompt_dir() {
  local dir=${PWD:-?}
  local limit=${PROMPT_CFG_MAX_DIR_LENGTH:-40}
  local home=${HOME:-}
  local keep
  if [[ -n $home && $dir == "$home" ]]; then
    dir='~'
  elif [[ -n $home && $dir == "$home"/* ]]; then
    dir="~${dir#"$home"}"
  fi
  if (( ${#dir} > limit )); then
    keep=$((limit - 3))
    dir="...${dir:${#dir}-keep}"
  fi
  printf '%s' "$dir"
}

__prompt_build() {
  local status_code=${1:-$?}
  local time_str dir_str status=''
  time_str=$(__prompt_time)
  dir_str=$(__prompt_dir)
  if [[ $PROMPT_CFG_SHOW_STATUS == true && $status_code -ne 0 ]]; then
    status=" [$status_code]"
  fi
  PS1="\[\e[${PROMPT_CFG_TIME_COLOR}m\]${time_str}${status}\[\e[0m\]\n\[\e[${PROMPT_CFG_DIR_COLOR}m\]${dir_str}\[\e[0m\] \$ "
}

prompt_enable() {
  __prompt_load_config "${PROMPT_CONFIG_FILE:-}"
  if [[ ${PROMPT_COMMAND:-} != *__prompt_build* ]]; then
    PROMPT_COMMAND="__prompt_build${PROMPT_COMMAND:+;$PROMPT_COMMAND}"
  fi
  __prompt_build 0
}

if [[ ${PROMPT_AUTO_ENABLE:-1} == 1 ]]; then
  prompt_enable
fi
