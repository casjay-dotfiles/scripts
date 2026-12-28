#!/usr/bin/env bash
# shellcheck shell=bash
# - - - - - - - - - - - - - - - - - - - - - - - - -
##@Version           :  202612281200-git
# @@Author           :  GEN_SCRIPT_REPLACE_AUTHOR
# @@Contact          :  GEN_SCRIPT_REPLACE_EMAIL
# @@License          :  GEN_SCRIPT_REPLACE_LICENSE
# @@ReadME           :  GEN_SCRIPT_REPLACE_FILENAME --help
# @@Copyright        :  GEN_SCRIPT_REPLACE_COPYRIGHT
# @@Created          :  GEN_SCRIPT_REPLACE_DATE
# @@File             :  GEN_SCRIPT_REPLACE_FILENAME
# @@Description      :  GEN_SCRIPT_REPLACE_DESC
# @@Changelog        :  GEN_SCRIPT_REPLACE_CHANGELOG
# @@TODO             :  GEN_SCRIPT_REPLACE_TODO
# @@Other            :  GEN_SCRIPT_REPLACE_OTHER
# @@Resource         :  GEN_SCRIPT_REPLACE_RES
# @@Terminal App     :  GEN_SCRIPT_REPLACE_TERMINAL
# @@sudo/root        :  yes
# @@Template         :  installers/mgr-script.system
# - - - - - - - - - - - - - - - - - - - - - - - - -
# shellcheck disable=SC1001,SC1003,SC2001,SC2003,SC2016,SC2031,SC2090,SC2115,SC2120,SC2155,SC2199,SC2229,SC2317,SC2329
# - - - - - - - - - - - - - - - - - - - - - - - - -
# set pipefail and error exit options
set -eo pipefail
# - - - - - - - - - - - - - - - - - - - - - - - - -
__is_true() {
  local value="${1:-}"
  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"
  case "${value,,}" in
  1|y|t|yes|true|on|ok|okay|enable|enabled|yep|yup|yeah|ja|aye|si|oui|da|hai|affirmative|accept|allow|grant|agree|approve|confirm|permit|\
  include|active|sure|totally|always) return 0 ;;
  *) return 1 ;;
  esac
}
__is_false() {
  local value="${1:-}"
  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"
  case "${value,,}" in
  0|n|f|no|false|off|disable|disabled|nope|nah|nay|nee|nix|nein|non|niet|iie|lie|negative|reject|\
  block|revoke|deny|disagree|decline|cancel|forbid|exclude|inactive|noway|never|none) return 0 ;;
  *) return 1 ;;
  esac
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Reopen in a terminal
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Set script title
[ -n "${CASJAYSDEV_TITLE_PREV+x}" ] || [ -n "${CASJAYSDEV_TITLE_SET+x}" ] || {
  if [ -t 1 ]; then
    printf '\033[21t' >/dev/tty
    IFS= read -rs -d $'\033' -t 0.5 _t </dev/tty 2>/dev/null || true
    _t="${_t#]l}"
    [ -n "$_t" ] && CASJAYSDEV_TITLE_PREV="$_t"
    unset _t
  fi
}
export CASJAYSDEV_TITLE_PREV="${CASJAYSDEV_TITLE_PREV:-${CASJAYSDEV_TITLE_SET:-${0##*/}}}" CASJAYSDEV_TITLE_SET
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Initial debugging
if [ "$1" = "--debug" ]; then
  set -x
  export SCRIPT_OPTS="--debug"
  export _DEBUG="on"
fi
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Disables colorization
SCRIPT_COLOR_MODE="${SCRIPT_COLOR_MODE:-auto}"
for ((COLOR_ARG_INDEX = 1; COLOR_ARG_INDEX <= $#; COLOR_ARG_INDEX++)); do
  COLOR_ARG_VALUE="${!COLOR_ARG_INDEX}"
  case "$COLOR_ARG_VALUE" in
  --) break ;;
  --no-color | --raw) SCRIPT_COLOR_MODE="no" ;;
  --color)
    COLOR_NEXT_INDEX=$((COLOR_ARG_INDEX + 1))
    SCRIPT_COLOR_MODE="${!COLOR_NEXT_INDEX:-auto}"
    ;;
  --color=*) SCRIPT_COLOR_MODE="${COLOR_ARG_VALUE#*=}" ;;
  esac
done
[ -n "${NO_COLOR+x}" ] && SCRIPT_COLOR_MODE="no"
[ "$SCRIPT_COLOR_MODE" = "no" ] && export SHOW_RAW="true"
# - - - - - - - - - - - - - - - - - - - - - - - - -
# script variables
APPNAME="${0##*/}"
VERSION="202612281200-git"
USER="${SUDO_USER:-$USER}"
RUN_USER="${RUN_USER:-$USER}"
USER_HOME="${USER_HOME:-$HOME}"
SCRIPT_SRC_DIR="${BASH_SOURCE%/*}"
GEN_SCRIPT_REPLACE_ENV_REQUIRE_SUDO="${GEN_SCRIPT_REPLACE_ENV_REQUIRE_SUDO:-yes}"
GEN_SCRIPT_REPLACE_ENV_SCRIPTS_PREFIX="${APPNAME:-GEN_SCRIPT_REPLACE_FILENAME}"
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Import config
[ -f "$GEN_SCRIPT_REPLACE_ENV_CONFIG_DIR/$GEN_SCRIPT_REPLACE_ENV_CONFIG_FILE" ] && . "$GEN_SCRIPT_REPLACE_ENV_CONFIG_DIR/$GEN_SCRIPT_REPLACE_ENV_CONFIG_FILE"
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Define color variables
PRINTF_SET_BLACK='\e[1;30m'
PRINTF_SET_RED='\e[0;31m'
PRINTF_SET_GREEN='\e[0;32m'
PRINTF_SET_YELLOW='\e[1;33m'
PRINTF_SET_BLUE='\e[1;34m'
PRINTF_SET_PURPLE='\e[0;35m'
PRINTF_SET_CYAN='\e[0;36m'
PRINTF_SET_WHITE='\e[1;37m'
PRINTF_SET_RESET='\e[0m'
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Default variables
GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=0
GEN_SCRIPT_REPLACE_ENV_USER_DIR="${GEN_SCRIPT_REPLACE_ENV_USER_DIR:-$USRUPDATEDIR}"
GEN_SCRIPT_REPLACE_ENV_SYSTEM_DIR="${GEN_SCRIPT_REPLACE_ENV_SYSTEM_DIR:-$SYSUPDATEDIR}"
GEN_SCRIPT_REPLACE_ENV_INSTALL_DIR="${GEN_SCRIPT_REPLACE_ENV_INSTALL_DIR:-$SHARE/CasjaysDev/$GEN_SCRIPT_REPLACE_ENV_SCRIPTS_PREFIX}"
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Application Folders
GEN_SCRIPT_REPLACE_ENV_LOG_DIR="${GEN_SCRIPT_REPLACE_ENV_LOG_DIR:-$HOME/.local/log/$GEN_SCRIPT_REPLACE_ENV_SCRIPTS_PREFIX}"
GEN_SCRIPT_REPLACE_ENV_CACHE_DIR="${GEN_SCRIPT_REPLACE_ENV_CACHE_DIR:-$HOME/.cache/$GEN_SCRIPT_REPLACE_ENV_SCRIPTS_PREFIX}"
GEN_SCRIPT_REPLACE_ENV_CONFIG_DIR="${GEN_SCRIPT_REPLACE_ENV_CONFIG_DIR:-$HOME/.config/myscripts/$GEN_SCRIPT_REPLACE_ENV_SCRIPTS_PREFIX}"
GEN_SCRIPT_REPLACE_ENV_CONFIG_BACKUP_DIR="${GEN_SCRIPT_REPLACE_ENV_CONFIG_BACKUP_DIR:-$HOME/.local/share/myscripts/$GEN_SCRIPT_REPLACE_ENV_SCRIPTS_PREFIX/backups}"
GEN_SCRIPT_REPLACE_ENV_RUN_DIR="${GEN_SCRIPT_REPLACE_ENV_RUN_DIR:-$HOME/.local/run/system_scripts/$GEN_SCRIPT_REPLACE_ENV_SCRIPTS_PREFIX}"
GEN_SCRIPT_REPLACE_ENV_TEMP_DIR="${GEN_SCRIPT_REPLACE_ENV_TEMP_DIR:-$HOME/.local/tmp/system_scripts/$GEN_SCRIPT_REPLACE_ENV_SCRIPTS_PREFIX}"
# - - - - - - - - - - - - - - - - - - - - - - - - -
# File settings
GEN_SCRIPT_REPLACE_ENV_CONFIG_FILE="${GEN_SCRIPT_REPLACE_ENV_CONFIG_FILE:-settings.conf}"
GEN_SCRIPT_REPLACE_ENV_LOG_ERROR_FILE="${GEN_SCRIPT_REPLACE_ENV_LOG_ERROR_FILE:-$GEN_SCRIPT_REPLACE_ENV_LOG_DIR/error.log}"
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Color Settings
GEN_SCRIPT_REPLACE_ENV_OUTPUT_COLOR_1="${GEN_SCRIPT_REPLACE_ENV_OUTPUT_COLOR_1:-33}"
GEN_SCRIPT_REPLACE_ENV_OUTPUT_COLOR_2="${GEN_SCRIPT_REPLACE_ENV_OUTPUT_COLOR_2:-6}"
GEN_SCRIPT_REPLACE_ENV_OUTPUT_COLOR_GOOD="${GEN_SCRIPT_REPLACE_ENV_OUTPUT_COLOR_GOOD:-2}"
GEN_SCRIPT_REPLACE_ENV_OUTPUT_COLOR_ERROR="${GEN_SCRIPT_REPLACE_ENV_OUTPUT_COLOR_ERROR:-1}"
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Notification Settings
GEN_SCRIPT_REPLACE_ENV_REMOTE_NOTIFY_ENABLED="${GEN_SCRIPT_REPLACE_ENV_REMOTE_NOTIFY_ENABLED:-yes}"
GEN_SCRIPT_REPLACE_ENV_REMOTE_NOTIFY_COMMAND="${GEN_SCRIPT_REPLACE_ENV_REMOTE_NOTIFY_COMMAND:-web-notify telegram}"
# System
GEN_SCRIPT_REPLACE_ENV_SYSTEM_NOTIFY_ENABLED="${GEN_SCRIPT_REPLACE_ENV_SYSTEM_NOTIFY_ENABLED:-yes}"
GEN_SCRIPT_REPLACE_ENV_GOOD_NAME="${GEN_SCRIPT_REPLACE_ENV_GOOD_NAME:-Great:}"
GEN_SCRIPT_REPLACE_ENV_ERROR_NAME="${GEN_SCRIPT_REPLACE_ENV_ERROR_NAME:-Error:}"
GEN_SCRIPT_REPLACE_ENV_GOOD_MESSAGE="${GEN_SCRIPT_REPLACE_ENV_GOOD_MESSAGE:-No errors reported}"
GEN_SCRIPT_REPLACE_ENV_ERROR_MESSAGE="${GEN_SCRIPT_REPLACE_ENV_ERROR_MESSAGE:-Errors were reported}"
GEN_SCRIPT_REPLACE_ENV_NOTIFY_CLIENT_NAME="${GEN_SCRIPT_REPLACE_ENV_NOTIFY_CLIENT_NAME:-$APPNAME}"
GEN_SCRIPT_REPLACE_ENV_NOTIFY_CLIENT_ICON="${GEN_SCRIPT_REPLACE_ENV_NOTIFY_CLIENT_ICON:-notification-new}"
GEN_SCRIPT_REPLACE_ENV_NOTIFY_CLIENT_URGENCY="${GEN_SCRIPT_REPLACE_ENV_NOTIFY_CLIENT_URGENCY:-normal}"
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Additional Variables
GEN_SCRIPT_REPLACE_ENV_DIR_USER="${GEN_SCRIPT_REPLACE_ENV_DIR_USER:-$USRUPDATEDIR}"
GEN_SCRIPT_REPLACE_ENV_DIR_SYSTEM="${GEN_SCRIPT_REPLACE_ENV_DIR_SYSTEM:-$SYSUPDATEDIR}"
GEN_SCRIPT_REPLACE_ENV_FORCE_INSTALL="${GEN_SCRIPT_REPLACE_ENV_FORCE_INSTALL:-false}"
GEN_SCRIPT_REPLACE_ENV_GIT_REPO_BRANCH="${GEN_SCRIPT_REPLACE_ENV_GIT_REPO_BRANCH:-main}"
GEN_SCRIPT_REPLACE_ENV_REPO_API_PER_PAGE="${GEN_SCRIPT_REPLACE_ENV_REPO_API_PER_PAGE:-1000}"
GEN_SCRIPT_REPLACE_ENV_REPO_RAW="${GEN_SCRIPT_REPLACE_ENV_REPO_RAW:-raw/$GEN_SCRIPT_REPLACE_ENV_GIT_REPO_BRANCH}"
GEN_SCRIPT_REPLACE_ENV_APP_DIR="${GEN_SCRIPT_REPLACE_ENV_APP_DIR:-$SHARE/CasjaysDev/$GEN_SCRIPT_REPLACE_ENV_SCRIPTS_PREFIX}"
GEN_SCRIPT_REPLACE_ENV_INSTALL_DIR="${GEN_SCRIPT_REPLACE_ENV_INSTALL_DIR:-$SHARE/CasjaysDev/$GEN_SCRIPT_REPLACE_ENV_SCRIPTS_PREFIX}"
GEN_SCRIPT_REPLACE_ENV_CLONE_DIR="${GEN_SCRIPT_REPLACE_ENV_CLONE_DIR:-$HOME/Projects/github/$GEN_SCRIPT_REPLACE_ENV_SCRIPTS_PREFIX}"
GEN_SCRIPT_REPLACE_ENV_TEMPLATE_NAME="${GEN_SCRIPT_REPLACE_ENV_TEMPLATE_NAME:-installers/$GEN_SCRIPT_REPLACE_ENV_SCRIPTS_PREFIX.sh}"
GEN_SCRIPT_REPLACE_ENV_REPO_URL="${GEN_SCRIPT_REPLACE_ENV_REPO_URL:-https://github.com/$GEN_SCRIPT_REPLACE_ENV_SCRIPTS_PREFIX}"
GEN_SCRIPT_REPLACE_ENV_REPO_API_URL="${GEN_SCRIPT_REPLACE_ENV_REPO_API_URL:-https://api.github.com/orgs/$GEN_SCRIPT_REPLACE_ENV_SCRIPTS_PREFIX/repos}"
# - - - - - - - - - - - - - - - - - - - - - - - - -
# start timer
GEN_SCRIPT_REPLACE_ENV_START_TIMER="${GEN_SCRIPT_REPLACE_ENV_START_TIMER:-$(date +%s.%N)}"
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Import functions
CASJAYSDEVDIR="${CASJAYSDEVDIR:-/usr/local/share/CasjaysDev/scripts}"
SCRIPTSFUNCTDIR="${CASJAYSDEVDIR:-/usr/local/share/CasjaysDev/scripts}/functions"
SCRIPTSFUNCTFILE="${SCRIPTSAPPFUNCTFILE:-managers.bash}"
SCRIPTSFUNCTURL="${SCRIPTSAPPFUNCTURL:-https://github.com/$GEN_SCRIPT_REPLACE_ENV_SCRIPTS_PREFIX/installer/raw/main/functions}"
# - - - - - - - - - - - - - - - - - - - - - - - - -
if [ -f "$PWD/$SCRIPTSFUNCTFILE" ]; then
  . "$PWD/$SCRIPTSFUNCTFILE"
elif [ -f "$SCRIPTSFUNCTDIR/$SCRIPTSFUNCTFILE" ]; then
  . "$SCRIPTSFUNCTDIR/$SCRIPTSFUNCTFILE"
else
  echo "Can not load the functions file: $SCRIPTSFUNCTDIR/$SCRIPTSFUNCTFILE" 1>&2
  exit 90
fi
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Options are: *_install
# system user desktopmgr devenvmgr dfmgr dockermgr fontmgr iconmgr pkmgr systemmgr thememgr wallpapermgr
GEN_SCRIPT_REPLACE_FILENAME_install && __options "$@"
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Export variables
export SCRIPTS_PREFIX="$GEN_SCRIPT_REPLACE_ENV_SCRIPTS_PREFIX"
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Send all output to /dev/null
__devnull() {
  if tee &>/dev/null; then
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=0
  else
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=1
  fi
  return ${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS:-0}
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Send errors to /dev/null
__devnull2() {
  if [ -n "$1" ]; then
    local cmd="$1"
    shift 1
  else
    return 1
  fi
  if "$cmd" "$@" 2>/dev/null; then
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=0
  else
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=1
  fi
  return ${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS:-0}
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
# See if the executable exists
__cmd_exists() {
  GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=0
  if [ -n "$1" ]; then
    local GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=""
  else
    return 0
  fi
  for cmd in "$@"; do
    if builtin command -v "$cmd" &>/dev/null; then
      GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS+=$(($GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS + 0))
    else
      GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS+=$(($GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS + 1))
    fi
  done
  [ $GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS -eq 0 ] || GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=3
  return ${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS:-0}
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Check for a valid internet connection
__am_i_online() {
  local GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=0
  local fallback_host
  curl -q -LSsfI --max-time 1 --retry 0 "${1:-https://1.1.1.1}" 2>&1 | grep -qi 'server:.*cloudflare' || GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=4
  # a blocked default address must not report the whole network offline, so try fallback hosts when no url was given
  if [ "$GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS" = 4 ] && [ -z "$1" ]; then
    for fallback_host in 1.0.0.1 8.8.8.8 9.9.9.9; do
      if curl -q -sk -o /dev/null --connect-timeout 1 --max-time 2 --retry 0 "https://$fallback_host" 2>/dev/null; then
        GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=0
        break
      fi
    done
  fi
  return ${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS:-0}
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
# script functions
# __printf_color "text" "$PRINTF_SET_COLOR"
if [ -n "${NO_COLOR+x}" ] || __is_true "${SHOW_RAW:-}"; then
  NC=""
  RESET=""
  BLACK=""
  RED=""
  GREEN=""
  YELLOW=""
  BLUE=""
  PURPLE=""
  CYAN=""
  WHITE=""
  ORANGE=""
  LIGHTRED=""
  BG_GREEN=""
  BG_RED=""
  ICON_INFO="[ info ]"
  ICON_GOOD="[ ok ]"
  ICON_WARN="[ warn ]"
  ICON_ERROR="[ error ]"
  ICON_QUESTION="[ ? ]"
  printf_column() { tee | grep '^'; }
  __printf_color() { printf '%s\n' "$1"; }
else
  __printf_color() {
    if [[ "$SCRIPT_COLOR_MODE" == "yes" || -t 1 ]]; then
      printf '%b%s%b\n' "${2:-$PRINTF_SET_RESET}" "$1" "$PRINTF_SET_RESET"
    else
      printf '%s\n' "$1"
    fi
  }
fi
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Additional printf_ colors
__printf_head() { __printf_color "$1" "$PRINTF_SET_PURPLE"; }
__printf_opts() { __printf_color "$1" "$PRINTF_SET_CYAN"; }
__printf_line() { __printf_color "$1" "$PRINTF_SET_BLUE"; }
# - - - - - - - - - - - - - - - - - - - - - - - - -
# list all packages
__list_available() { echo -e "${1:-$LIST}" | tr ',' ' ' | tr ' ' '\n' && exit 0; }
# - - - - - - - - - - - - - - - - - - - - - - - - -
# list options
__list_options() {
  printf_custom "5" "$1: $(echo ${2:-$ARRAY} | __sed 's|:||g;s|'$3'| '$4'|g' 2>/dev/null | tr '\n' ' ')"
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
# create the config file
__gen_config() {
  local NOTIFY_CLIENT_NAME=""
  [ "$INIT_CONFIG" = "TRUE" ] || printf_green "Generating the config file in"
  [ "$INIT_CONFIG" = "TRUE" ] || printf_green "$GEN_SCRIPT_REPLACE_ENV_CONFIG_DIR/$GEN_SCRIPT_REPLACE_ENV_CONFIG_FILE"
  [ -d "$GEN_SCRIPT_REPLACE_ENV_CONFIG_DIR" ] || mkdir -p "$GEN_SCRIPT_REPLACE_ENV_CONFIG_DIR"
  [ -d "$GEN_SCRIPT_REPLACE_ENV_CONFIG_BACKUP_DIR" ] || mkdir -p "$GEN_SCRIPT_REPLACE_ENV_CONFIG_BACKUP_DIR"
  [ -f "$GEN_SCRIPT_REPLACE_ENV_CONFIG_DIR/$GEN_SCRIPT_REPLACE_ENV_CONFIG_FILE" ] &&
    cp -Rf "$GEN_SCRIPT_REPLACE_ENV_CONFIG_DIR/$GEN_SCRIPT_REPLACE_ENV_CONFIG_FILE" "$GEN_SCRIPT_REPLACE_ENV_CONFIG_BACKUP_DIR/$GEN_SCRIPT_REPLACE_ENV_CONFIG_FILE.$$"
  cat <<EOF >"$GEN_SCRIPT_REPLACE_ENV_CONFIG_DIR/$GEN_SCRIPT_REPLACE_ENV_CONFIG_FILE"
# Settings for GEN_SCRIPT_REPLACE_FILENAME
GEN_SCRIPT_REPLACE_ENV_GIT_REPO_BRANCH="${GEN_SCRIPT_REPLACE_ENV_GIT_REPO_BRANCH:-}"
GEN_SCRIPT_REPLACE_ENV_APP_DIR="${GEN_SCRIPT_REPLACE_ENV_APP_DIR:-}"
GEN_SCRIPT_REPLACE_ENV_INSTALL_DIR="${GEN_SCRIPT_REPLACE_ENV_INSTALL_DIR:-}"
GEN_SCRIPT_REPLACE_ENV_CLONE_DIR="${GEN_SCRIPT_REPLACE_ENV_CLONE_DIR:-}"
GEN_SCRIPT_REPLACE_ENV_REPO_URL="${GEN_SCRIPT_REPLACE_ENV_REPO_URL:-}"
GEN_SCRIPT_REPLACE_ENV_REPO_RAW="${GEN_SCRIPT_REPLACE_ENV_REPO_RAW:-}"
GEN_SCRIPT_REPLACE_ENV_REPO_API_URL="${GEN_SCRIPT_REPLACE_ENV_REPO_API_URL:-}"
GEN_SCRIPT_REPLACE_ENV_REPO_API_PER_PAGE="${GEN_SCRIPT_REPLACE_ENV_REPO_API_PER_PAGE:-}"
GEN_SCRIPT_REPLACE_ENV_FORCE_INSTALL="${GEN_SCRIPT_REPLACE_ENV_FORCE_INSTALL:-}"
GEN_SCRIPT_REPLACE_ENV_TEMPLATE_NAME="${GEN_SCRIPT_REPLACE_ENV_TEMPLATE_NAME:-installers/$GEN_SCRIPT_REPLACE_ENV_SCRIPTS_PREFIX.sh}"
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Color Settings
GEN_SCRIPT_REPLACE_ENV_OUTPUT_COLOR_1="${GEN_SCRIPT_REPLACE_ENV_OUTPUT_COLOR_1:-}"
GEN_SCRIPT_REPLACE_ENV_OUTPUT_COLOR_2="${GEN_SCRIPT_REPLACE_ENV_OUTPUT_COLOR_2:-}"
GEN_SCRIPT_REPLACE_ENV_OUTPUT_COLOR_GOOD="${GEN_SCRIPT_REPLACE_ENV_OUTPUT_COLOR_GOOD:-}"
GEN_SCRIPT_REPLACE_ENV_OUTPUT_COLOR_ERROR="${GEN_SCRIPT_REPLACE_ENV_OUTPUT_COLOR_ERROR:-}"
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Notification Settings
GEN_SCRIPT_REPLACE_ENV_REMOTE_NOTIFY_ENABLED="${GEN_SCRIPT_REPLACE_ENV_REMOTE_NOTIFY_ENABLED:-}"
GEN_SCRIPT_REPLACE_ENV_REMOTE_NOTIFY_COMMAND="${GEN_SCRIPT_REPLACE_ENV_REMOTE_NOTIFY_COMMAND:-}"
# System
GEN_SCRIPT_REPLACE_ENV_SYSTEM_NOTIFY_ENABLED="${GEN_SCRIPT_REPLACE_ENV_SYSTEM_NOTIFY_ENABLED:-}"
GEN_SCRIPT_REPLACE_ENV_GOOD_NAME="${GEN_SCRIPT_REPLACE_ENV_GOOD_NAME:-}"
GEN_SCRIPT_REPLACE_ENV_ERROR_NAME="${GEN_SCRIPT_REPLACE_ENV_ERROR_NAME:-}"
GEN_SCRIPT_REPLACE_ENV_GOOD_MESSAGE="${GEN_SCRIPT_REPLACE_ENV_GOOD_MESSAGE:-}"
GEN_SCRIPT_REPLACE_ENV_ERROR_MESSAGE="${GEN_SCRIPT_REPLACE_ENV_ERROR_MESSAGE:-}"
GEN_SCRIPT_REPLACE_ENV_NOTIFY_CLIENT_NAME="${GEN_SCRIPT_REPLACE_ENV_NOTIFY_CLIENT_NAME:-}"
GEN_SCRIPT_REPLACE_ENV_NOTIFY_CLIENT_ICON="${GEN_SCRIPT_REPLACE_ENV_NOTIFY_CLIENT_ICON:-}"
GEN_SCRIPT_REPLACE_ENV_NOTIFY_CLIENT_URGENCY="${GEN_SCRIPT_REPLACE_ENV_NOTIFY_CLIENT_URGENCY:-}"

EOF
  if builtin type -t __gen_config_local | grep -q 'function'; then __gen_config_local; fi
  if [ -f "$GEN_SCRIPT_REPLACE_ENV_CONFIG_DIR/$GEN_SCRIPT_REPLACE_ENV_CONFIG_FILE" ]; then
    [ "$INIT_CONFIG" = "TRUE" ] || printf_green "Your config file for $APPNAME has been created"
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=0
  else
    printf_red "Failed to create the config file"
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=11
  fi
  return ${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS:-0}
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Help function - Align to 50
__help() {
  __printf_head "- - - - - - - - - - - - - - - - - - - - - - - - -"
  __printf_opts "GEN_SCRIPT_REPLACE_FILENAME: GEN_SCRIPT_REPLACE_DESC - $VERSION"
  __printf_head "- - - - - - - - - - - - - - - - - - - - - - - - -"
  __printf_line "Usage: $GEN_SCRIPT_REPLACE_ENV_SCRIPTS_PREFIX [options] [packageName]"
  __printf_line "available                              - List all available packages"
  __printf_line "list                                   - List installed packages"
  __printf_line "search    [package]                    - Search for a package"
  __printf_line "install   [package]                    - Install a package"
  __printf_line "update    [package]                    - Update a package"
  __printf_line "download  [package]                    - Downloads the source"
  __printf_line "remove    [package]                    - Remove a package"
  __printf_line "cron      [package]                    - Enables the use of cron to update packages on a schedule"
  __printf_line "version   [package]                    - Shows the version of an installed package"
  __printf_head "- - - - - - - - - - - - - - - - - - - - - - - - -"
  __printf_opts "Other Options"
  __printf_head "- - - - - - - - - - - - - - - - - - - - - - - - -"
  __printf_line "--debug                                - enable debugging"
  __printf_line "--config                               - Generate user config file"
  __printf_line "--version                              - Show script version"
  __printf_line "--help                                 - Shows this message"
  __printf_line "--options                              - Shows all available options"
  __printf_line "--no-color                             - Disable ANSI color output"
  __printf_line "--no                                   - No options"
  __printf_line "--yes                                  - Yes options"
  __printf_head "- - - - - - - - - - - - - - - - - - - - - - - - -"
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
__grep() { grep "$@" 2>/dev/null; }
# - - - - - - - - - - - - - - - - - - - - - - - - -
__broken_symlinks() { find "$*" -xtype l -exec rm {} \; &>/dev/null; }
# - - - - - - - - - - - - - - - - - - - - - - - - -
__rm_rf() { if [ -e "$1" ]; then rm -Rf "$@" &>/dev/null; else return 0; fi; }
# - - - - - - - - - - - - - - - - - - - - - - - - -
__run_container() {
  local docker_bin="$(type -P docker || type -P podman)"
  [ -n "$docker_bin" ] || printf_exit "This feature requires docker/podman"
  eval $docker_bin "$*"
  return $?
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
__run_install_version() {
  local upd file GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=0
  if [ -d "$GEN_SCRIPT_REPLACE_ENV_DIR_SYSTEM" ] && ls -A "$GEN_SCRIPT_REPLACE_ENV_DIR_SYSTEM" 2>&1 | grep -q '^'; then
    file="$(ls -A "$GEN_SCRIPT_REPLACE_ENV_DIR_SYSTEM/$1" 2>/dev/null)"
    export file
    if [ -f "$file" ]; then
      appname="$(__basename "$file")"
      eval "$file" "--version $appname"
      GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=$?
    fi
  fi
  if [ "$GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS" = 0 ]; then
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=0
  else
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=1
  fi
  return ${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS:-0}
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
__cron_updater() {
  local upd file GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=0
  if [ -z "$1" ] && [ -d "$GEN_SCRIPT_REPLACE_ENV_DIR_SYSTEM" ] && ls -A "$GEN_SCRIPT_REPLACE_ENV_DIR_SYSTEM" 2>&1 | grep -q '^'; then
    for upd in $(ls -A "$GEN_SCRIPT_REPLACE_ENV_DIR_SYSTEM"); do
      file="$(ls -A "$GEN_SCRIPT_REPLACE_ENV_DIR_SYSTEM/$upd" 2>/dev/null)"
      export file
      if [ -f "$file" ]; then
        appname="$(__basename "$file")"
        eval "$file" "--cron $appname"
        GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=$(($GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS + $?))
      fi
    done
  else
    if [ -d "$GEN_SCRIPT_REPLACE_ENV_DIR_SYSTEM" ] && ls -A "$GEN_SCRIPT_REPLACE_ENV_DIR_SYSTEM" 2>&1 | grep -q '^'; then
      file="$(ls -A "$GEN_SCRIPT_REPLACE_ENV_DIR_SYSTEM/$1" 2>/dev/null)"
      export file
      if [ -f "$file" ]; then
        appname="$(__basename "$file")"
        bash -c "$file --cron $appname"
        GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=$(($GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS + $?))
      fi
    fi
  fi
  if [ "$GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS" = 0 ]; then
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=0
  else
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=1
  fi
  return ${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS:-0}
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
__installer_delete() {
  local app="${1:-}"
  local GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=0
  local APP_DIR_NAME="$GEN_SCRIPT_REPLACE_ENV_APP_DIR"
  local INSTALL_DIR_NAME="$GEN_SCRIPT_REPLACE_ENV_INSTALL_DIR"
  local MESSAGE="${MESSAGE:-Removing $app from ${msg:-your system}}"
  [ -n "$app" ] || printf_exit "Please specify the name to delete"
  [ "$INSTALL_DIR_NAME/$app" == "$INSTALL_DIR_NAME/" ] && return
  if [ -d "$APP_DIR_NAME/$app" ] || [ -d "$INSTALL_DIR_NAME/$app" ]; then
    printf_yellow "$MESSAGE"
    if [ -e "$APP_DIR_NAME/$app" ]; then
      printf_blue "Deleting the files from $APP_DIR_NAME/$app"
      __rm_rf "$APP_DIR_NAME/$app"
    fi
    if [ -e "$INSTALL_DIR_NAME/$app" ]; then
      printf_blue "Deleting the files from $APP_DIR_NAME/$app"
      __rm_rf "$INSTALL_DIR_NAME/$app"
    fi
    if [ -e "$GEN_SCRIPT_REPLACE_ENV_VERSION_DIR_USER/$app" ]; then
      printf_blue "Deleting the files from $APP_DIR_NAME/$app"
      __rm_rf "$GEN_SCRIPT_REPLACE_ENV_VERSION_DIR_USER/$app"
    fi
    printf_yellow "Removing any broken symlinks"
    __broken_symlinks "$BIN" "$SHARE" "$COMPDIR" "$CONF" "$THEMEDIR" "$FONTDIR" "$ICONDIR"
    if [ -e "$GEN_SCRIPT_REPLACE_ENV_VERSION_DIR_USER/$app" ] || [ -d "$INSTALL_DIR_NAME/$app" ] || [ -d "$APP_DIR_NAME/$app" ]; then
      GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=1
    else
      GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=0
    fi
    [ $GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS = 0 ] && printf_cyan "$app has been removed"
    return $GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS
  else
    printf_error "$app doesn't seem to be installed"
  fi
  return ${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS}
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
__run_install_init() {
  local app="$1"
  local GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=0
  local INSTALL_DIR_NAME="$GEN_SCRIPT_REPLACE_ENV_INSTALL_DIR"
  local install_url script_body
  export SUDO_USER
  # fetch from raw.githubusercontent.com directly when the repo base is a github.com url, otherwise keep the configured layout
  if [[ "$GEN_SCRIPT_REPLACE_ENV_REPO_URL" == https://github.com/* ]] && [[ "$GEN_SCRIPT_REPLACE_ENV_REPO_RAW" == raw/* ]]; then
    install_url="https://raw.githubusercontent.com/${GEN_SCRIPT_REPLACE_ENV_REPO_URL#https://github.com/}/$app/${GEN_SCRIPT_REPLACE_ENV_REPO_RAW#raw/}/install.sh"
  else
    install_url="$GEN_SCRIPT_REPLACE_ENV_REPO_URL/$app/$GEN_SCRIPT_REPLACE_ENV_REPO_RAW/install.sh"
  fi
  if script_body="$(curl -q --connect-timeout 10 --max-time 60 -LSsf --retry 3 --retry-delay 5 --retry-all-errors "$install_url" 2>/dev/null)" && [ -n "$script_body" ]; then
    export FORCE_INSTALL="$FORCE_INSTALL"
    if ! command -v timeout >/dev/null 2>&1; then
      printf_error "The timeout command is required to run an installer safely.\n"
      return 1
    fi
    timeout --signal=TERM --kill-after=30s 1800s bash -c "$script_body" 2>/dev/null
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=$?
  else
    printf_error "Failed to initialize the installer for $app from: $install_url\n"
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=1
  fi
  if [ "$GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS" = 0 ]; then
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=0
  else
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=1
  fi
  return ${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS:-0}
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
__run_install_update() {
  local app APPNAME GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=0
  local USER_SHARE_DIR="$SYSSHARE/CasjaysDev/$GEN_SCRIPT_REPLACE_ENV_SCRIPTS_PREFIX"
  local SYSTEM_SHARE_DIR="$SYSSHARE/CasjaysDev/$GEN_SCRIPT_REPLACE_ENV_SCRIPTS_PREFIX"
  local USRUPDATEDIR="$GEN_SCRIPT_REPLACE_ENV_DIR_SYSTEM"
  local SYSUPDATEDIR="$GEN_SCRIPT_REPLACE_ENV_DIR_SYSTEM"
  local NOTIFY_CLIENT_NAME="${NOTIFY_CLIENT_NAME}"
  local NOTIFY_CLIENT_ICON="${NOTIFY_CLIENT_ICON}"
  export NOTIFY_CLIENT_NAME NOTIFY_CLIENT_ICON
  if __run_install_init "$1"; then
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=0
  else
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=1
  fi
  return ${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS:-0}
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
__run_download() {
  local REPO_NAME="$1"
  local DIR_NAME="${2:-$GEN_SCRIPT_REPLACE_ENV_CLONE_DIR/$REPO_NAME}"
  local REPO_URL="$GEN_SCRIPT_REPLACE_ENV_REPO_URL"
  local REPO_CHECK="${REPO_URL//*:\/\/https:\/\//}"
  local ERROR_CODE="$(curl -q --connect-timeout 10 --max-time 60 -LSsfI "$REPO_CHECK" && echo '')"
  local GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=0
  if [ -n "$REPO_CHECK" ]; then
    printf_cyan "The requested URL returned error: $ERROR_CODE"
    printf_exit 3 3 "$REPO_URL/$REPO_NAME"
  fi
  if __cmd_exists gitadmin; then
    if [ -d "$DIR_NAME/.git" ]; then
      gitadmin pull "$DIR_NAME"
      GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=$?
    else
      gitadmin clone "$REPO_URL/$REPO_NAME" "$DIR_NAME"
      GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=$?
    fi
  else
    if [ -d "$DIR_NAME/.git" ]; then
      git -C "$DIR_NAME" pull
      GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=$?
    else
      git clone "$REPO_URL/$REPO_NAME" "$DIR_NAME"
      GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=$?
    fi
  fi
  if [ -d "$DIR_NAME/.git" ]; then
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=0
  fi
  if [ "$GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS" = 0 ]; then
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=0
  else
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=1
  fi
  return ${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS:-0}
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
__api_list() {
  local GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=0
  local api_call=""
  local prefix="$GEN_SCRIPT_REPLACE_ENV_SCRIPTS_PREFIX"
  local per_page="${GEN_SCRIPT_REPLACE_ENV_REPO_API_PER_PAGE:-1000}"
  local api_url="${GEN_SCRIPT_REPLACE_ENV_REPO_API_URL:-https://api.github.com/orgs/$prefix/repos}"
  if __urlcheck "$api_url"; then
    api_call="$(curl -q --connect-timeout 10 --max-time 60 -LSsf -H "Accept: application/vnd.github.v3+json" "$api_url?per_page=$per_page" 2>/dev/null | jq '.[].name' 2>/dev/null | sed 's#"##g' | grep -Ev '.github|template|^null$' | grep '^')"
    if [ -n "$api_call" ]; then
      printf '%s\n' "$api_call"
    else
      __list_available "$LIST"
    fi
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=$?
  else
    __list_available "$LIST"
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=$?
  fi
  if [ "$GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS" = 0 ]; then
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=0
  else
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=1
  fi
  return ${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS:-0}
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
__run_search() {
  local -a results=""
  local LIST="${LIST:-$(__api_list)}"
  [ -n "$LIST" ] || printf_exit "The environment variable LIST does not exist"
  for app in "$@"; do
    result+="$(echo -e "$LIST" | tr ' ' '\n' | grep -Fi "$app" | grep -shv '^$') "
  done
  results="$(echo "$result" | sort -u | tr '\n' ' ' | sed 's| | |g' | grep '^')"
  if [ -n "$results" ]; then
    printf '%s\n' "$results" | printf_column "${PRINTF_COLOR:-4}"
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=0
  else
    printf_exit "Your search produced no results"
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=1
  fi
  if [ "$GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS" = 0 ]; then
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=0
  else
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=1
  fi
  return ${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS:-0}
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
# check if arg is a builtin option
__is_an_option() { if [[ "$ARRAY" == *"${1:-^}"* ]]; then return 1; else return 0; fi; }
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Is current user root
__user_is_root() {
  if [ $(id -u) -eq 0 ] || [ $EUID -eq 0 ] || [ "$WHOAMI" = "root" ]; then
    return 0
  fi
  return 1
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Is current user not root
__user_is_not_root() {
  if { [ $(id -u) -eq 0 ] || [ $EUID -eq 0 ] || [ "$WHOAMI" = "root" ]; }; then return 1; else return 0; fi
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Check if user is a member of sudo
__sudo_group() {
  grep -sh "${1:-$USER}" "/etc/group" | grep -Eq 'wheel|adm|sudo' || return 1
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
# # Get sudo password
__sudoask() {
  if ask_for_password sudo true; then
    return 0
  fi
  return 1
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Run sudo
__sudorun() {
  if __user_is_root; then
    "$@"
    return $?
  fi
  if __sudoif && __cmd_exists sudo && sudo -HE "$@"; then
    :
  else
    __sudoif && eval "$@"
  fi
  return $?
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Test if user has access to sudo
__can_i_sudo() {
  __user_is_root && return 0
  __cmd_exists sudo || return 1
  sudo -n true >/dev/null 2>&1
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
# User can run sudo
__sudoif() {
  __user_is_root && return 0
  __can_i_sudo "${RUN_USER:-$USER}" && return 0
  if __user_is_not_root && __sudoask; then
    return 0
  fi
  return 1
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Execute sudo
__sudo() {
  if __user_is_root; then
    if [ "$#" -gt 0 ]; then
      "$@"
    else
      echo
    fi
    return $?
  fi
  CMD="${1:-echo}" && shift 1
  CMD_ARGS="${*:--e "${RUN_USER:-$USER}"}"
  SUDO="$(builtin command -v sudo 2>/dev/null || echo 'eval')"
  [ "${SUDO##*/}" = "sudo" ] && OPTS="--preserve-env=PATH -HE"
  if __sudoif; then
    export PATH="$PATH"
    if $SUDO ${OPTS:-} $CMD $CMD_ARGS; then
      true
    else
      false
    fi
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=$?
  else
    printf '%s\n' "This requires root to run"
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=1
  fi
  return ${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS:-0}
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Run command as root
__requiresudo() {
  [ "$2" = "install" ] || [ "$2" = "remove" ] || [ "$2" = "cron" ] || [ "$2" = "update" ] || return 0
  if __is_true "$GEN_SCRIPT_REPLACE_ENV_REQUIRE_SUDO" && [ -z "$GEN_SCRIPT_REPLACE_ENV_REQUIRE_SUDO_RUN" ]; then
    export GEN_SCRIPT_REPLACE_ENV_REQUIRE_SUDO="no"
    export GEN_SCRIPT_REPLACE_ENV_REQUIRE_SUDO_RUN="true"
    __sudo "$@"
    exit $?
  else
    return 0
  fi
}
# End of sudo functions
# - - - - - - - - - - - - - - - - - - - - - - - - -
__how_long_did_it_take() {
  local retprev=$?
  local retval=${1:-$retprev}
  __cmd_exists bc || return $retval
  [ -n "$GEN_SCRIPT_REPLACE_ENV_START_TIMER" ] || return 0
  local stop_time="$(date +%s.%N)"
  local dt=$(echo "$stop_time - $GEN_SCRIPT_REPLACE_ENV_START_TIMER" | bc)
  local dd=$(echo "$dt/86400" | bc)
  local dt2=$(echo "$dt-86400*$dd" | bc)
  local dh=$(echo "$dt2/3600" | bc)
  local dt3=$(echo "$dt2-3600*$dh" | bc)
  local dm=$(echo "$dt3/60" | bc)
  local ds=$(echo "$dt3-60*$dm" | bc)
  printf_purple "$(LC_NUMERIC=C printf "Total runtime: %d Days, %02d Hours, %02d Minutes, %02.4f Seconds\n" $dd $dh $dm $ds)"
  return $retval
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
__trap_exit_GEN_SCRIPT_REPLACE_FILENAME() {
  GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS:-0}
  [ -f "$GEN_SCRIPT_REPLACE_ENV_TEMP_FILE" ] && rm -Rf "$GEN_SCRIPT_REPLACE_ENV_TEMP_FILE" &>/dev/null
  unset CASJAYSDEV_TITLE_SET && printf '\033]2;%s\033\\' "${CASJAYSDEV_TITLE_PREV:-$SHELL}"
  if builtin type -t __trap_exit_local | grep -q 'function'; then __trap_exit_local; fi
  return $GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Create a --no-* options function
__options_function_no() {
  local options="${1//=*/}"
  local argument="${1//*=/}"
  case "$options" in
  *) echo "${argument:-No argument provided}" && shift ;;
  esac
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Create a --yes-* options function
__options_function_yes() {
  local options="${1//=*/}"
  local argument="${1//*=/}"
  case "$options" in
  *) echo "${argument:-No argument provided}" && shift ;;
  esac
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Setup notification function
__notifications() {
  __cmd_exists notifications || return
  __is_true "$GEN_SCRIPT_REPLACE_ENV_SYSTEM_NOTIFY_ENABLED" || return
  __is_false "$SEND_NOTIFICATION" && return
  (
    export SCRIPT_OPTS="" _DEBUG=""
    export NOTIFY_GOOD_MESSAGE="${NOTIFY_GOOD_MESSAGE:-$GEN_SCRIPT_REPLACE_ENV_GOOD_MESSAGE}"
    export NOTIFY_ERROR_MESSAGE="${NOTIFY_ERROR_MESSAGE:-$GEN_SCRIPT_REPLACE_ENV_ERROR_MESSAGE}"
    export NOTIFY_CLIENT_ICON="${NOTIFY_CLIENT_ICON:-$GEN_SCRIPT_REPLACE_ENV_NOTIFY_CLIENT_ICON}"
    export NOTIFY_CLIENT_NAME="${NOTIFY_CLIENT_NAME:-$GEN_SCRIPT_REPLACE_ENV_NOTIFY_CLIENT_NAME}"
    export NOTIFY_CLIENT_URGENCY="${NOTIFY_CLIENT_URGENCY:-$GEN_SCRIPT_REPLACE_ENV_NOTIFY_CLIENT_URGENCY}"
    notifications "$@"
  ) |& __devnull &
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
__notify_remote() {
  local cmd="${GEN_SCRIPT_REPLACE_ENV_REMOTE_NOTIFY_COMMAND%% *}"
  if __is_true "$GEN_SCRIPT_REPLACE_ENV_REMOTE_NOTIFY_ENABLED"; then
    if [ -n "$(command -v "$cmd")" ]; then
      eval $GEN_SCRIPT_REPLACE_ENV_REMOTE_NOTIFY_COMMAND "$@"
    fi
  fi
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
# User defined functions

# - - - - - - - - - - - - - - - - - - - - - - - - -
# Generate non-existing config files
[ -f "$GEN_SCRIPT_REPLACE_ENV_CONFIG_DIR/$GEN_SCRIPT_REPLACE_ENV_CONFIG_FILE" ] || [ "$*" = "--config" ] || INIT_CONFIG="${INIT_CONFIG:-TRUE}" __gen_config ${SETARGS:-$@}
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Ensure Directories and files exist
[ -d "$GEN_SCRIPT_REPLACE_ENV_RUN_DIR" ] || mkdir -p "$GEN_SCRIPT_REPLACE_ENV_RUN_DIR" &>/dev/null
[ -d "$GEN_SCRIPT_REPLACE_ENV_LOG_DIR" ] || mkdir -p "$GEN_SCRIPT_REPLACE_ENV_LOG_DIR" &>/dev/null
[ -d "$GEN_SCRIPT_REPLACE_ENV_TEMP_DIR" ] || mkdir -p "$GEN_SCRIPT_REPLACE_ENV_TEMP_DIR" &>/dev/null
[ -d "$GEN_SCRIPT_REPLACE_ENV_CACHE_DIR" ] || mkdir -p "$GEN_SCRIPT_REPLACE_ENV_CACHE_DIR" &>/dev/null
[ -d "$GEN_SCRIPT_REPLACE_ENV_CLONE_DIR" ] || mkdir -p "$GEN_SCRIPT_REPLACE_ENV_CLONE_DIR" &>/dev/null
GEN_SCRIPT_REPLACE_ENV_TEMP_FILE="${GEN_SCRIPT_REPLACE_ENV_TEMP_FILE:-$(mktemp $GEN_SCRIPT_REPLACE_ENV_TEMP_DIR/XXXXXX 2>/dev/null)}"
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Set custom actions

# - - - - - - - - - - - - - - - - - - - - - - - - -
# Setup trap to remove temp file
trap '__trap_exit_GEN_SCRIPT_REPLACE_FILENAME' EXIT
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Set additional variables/Argument/Option settings
SETARGS=("$@")
# - - - - - - - - - - - - - - - - - - - - - - - - -
SHORTOPTS="a,f"
SHORTOPTS+=""
# - - - - - - - - - - - - - - - - - - - - - - - - -
GET_OPTIONS_NO="no-*"
GET_OPTIONS_YES="yes-*"
LONGOPTS="all,completions:,config,reset-config,debug,force,help,options,no-color,raw,color:,version,"
LONGOPTS+=""
# - - - - - - - - - - - - - - - - - - - - - - - - -
ARRAY="available,cron,download,install,list,remove,search,update,version"
ARRAY+=""
# - - - - - - - - - - - - - - - - - - - - - - - - -
LIST=""
LIST+=""
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Setup application options
setopts=$(getopt -o "$SHORTOPTS" --long "$LONGOPTS" -n "$APPNAME" -- "$@" 2>/dev/null)
eval set -- "${setopts[@]}" 2>/dev/null
while :; do
  case "$1" in
  --color)
    case "$2" in
    auto|yes|no) SCRIPT_COLOR_MODE="$2" ;;
    *) printf_red "Invalid color mode: $2"; exit 2 ;;
    esac
    shift 2
    ;;
  --no-color | --raw) shift 1 ;;
  --debug)
    shift 1
    set -xo pipefail
    export SCRIPT_OPTS="--debug"
    export _DEBUG="on"
    __devnull() { tee || return 1; }
    __devnull2() { "$@" |& tee -p || return 1; }
    ;;
  --completions)
    if [ "$2" = "short" ]; then
      printf '%s\n' "-$SHORTOPTS" | sed 's|"||g;s|:||g;s|,|,-|g' | tr ',' '\n'
    elif [ "$2" = "long" ]; then
      printf '%s\n' "--$LONGOPTS" | sed 's|"||g;s|:||g;s|,|,--|g' | tr ',' '\n'
    elif [ "$2" = "array" ]; then
      printf '%s\n' "$ARRAY" | sed 's|"||g;s|:||g' | tr ',' '\n'
    elif [ "$2" = "list" ]; then
      printf '%s\n' "$LIST" | sed 's|"||g;s|:||g' | tr ',' '\n'
    else
      exit 1
    fi
    shift 2
    exit $?
    ;;
  --options)
    shift 1
    SHOW_LIST="$(__api_list || echo '' &)"
    [ -n "$1" ] || __printf_color "Current options for ${PROG:-$APPNAME}" "$PRINTF_SET_BLUE"
    [ -z "$SHORTOPTS" ] || __list_options "Short Options" "-${SHORTOPTS}" ',' '-'
    [ -z "$LONGOPTS" ] || __list_options "Long Options" "--${LONGOPTS}" ',' '--'
    [ -z "$ARRAY" ] || __list_options "Base Options" "${ARRAY}" ',' ''
    if [ -n "$SHOW_LIST" ]; then
      printf '\n'
      printf_yellow "Below are the available packages:"
      printf '%s\n' "$SHOW_LIST" | printf_column $GEN_SCRIPT_REPLACE_ENV_OUTPUT_COLOR
    fi
    printf '\n'
    exit $?
    ;;
  --version)
    shift 1
    __version
    exit $?
    ;;
  --help)
    shift 1
    __help
    exit $?
    ;;
  --config)
    shift 1
    __gen_config
    exit $?
    ;;
  --reset-config)
    shift 1
    [ -f "$GEN_SCRIPT_REPLACE_ENV_CONFIG_DIR/$GEN_SCRIPT_REPLACE_ENV_CONFIG_FILE" ] && rm -Rf "${GEN_SCRIPT_REPLACE_ENV_CONFIG_DIR:?}/$GEN_SCRIPT_REPLACE_ENV_CONFIG_FILE"
    __gen_config
    exit $?
    ;;
  -f | --force)
    shift 1
    export FORCE_INSTALL="true"
    GEN_SCRIPT_REPLACE_ENV_FORCE_INSTALL="true"
    ;;
  -a | --all)
    shift 1
    INSTALL_ALL="true"
    ;;
  --no-*)
    __options_function_no "$@"
    shift 1
    ;;
  --yes-*)
    __options_function_yes "$@"
    shift 1
    ;;
  --)
    shift 1
    break
    ;;
  esac
done
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Get directory from args
GEN_SCRIPT_REPLACE_ENV_CWD="$(realpath "${GEN_SCRIPT_REPLACE_ENV_CWD:-$PWD}" 2>/dev/null)"
# if [ -d "$GEN_SCRIPT_REPLACE_ENV_CWD" ] && cd "$GEN_SCRIPT_REPLACE_ENV_CWD"; then
# if [ "$GEN_SCRIPT_REPLACE_ENV_SILENT" != "true" ] && [ "$CWD_SILENCE" != "true" ]; then
# printf_cyan "Setting working dir to $GEN_SCRIPT_REPLACE_ENV_CWD"
# fi
# else
# printf_exit "💔 $GEN_SCRIPT_REPLACE_ENV_CWD does not exist 💔"
# fi
export GEN_SCRIPT_REPLACE_ENV_CWD
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Set actions based on variables

# - - - - - - - - - - - - - - - - - - - - - - - - -
# Check for required applications/Network check
# exit 2 if errors
if __sudoif; then
  __requiresudo "$0" "$@" || exit 2
else
  exit 2
fi
# __cmd_exists bash || exit 3                              # exit with error code 3 if not found
# __am_i_online "1.1.1.1" || exit 4                        # exit with error code 4 if no internet
# - - - - - - - - - - - - - - - - - - - - - - - - -
# APP Variables overrides
declare -a LISTARRAY=()

# - - - - - - - - - - - - - - - - - - - - - - - - -
# Actions based on env

# - - - - - - - - - - - - - - - - - - - - - - - - -
# Export variables

# - - - - - - - - - - - - - - - - - - - - - - - - -
# Execute functions

# - - - - - - - - - - - - - - - - - - - - - - - - -
# Execute commands

# - - - - - - - - - - - - - - - - - - - - - - - - -
# begin main app
case "$1" in
list)
  shift 1
  printf_green "All installed $GEN_SCRIPT_REPLACE_ENV_SCRIPTS_PREFIX packages"
  LISTARRAY=("$(ls -A "$GEN_SCRIPT_REPLACE_ENV_DIR_SYSTEM" 2>/dev/null)")
  if [ -n "${LISTARRAY[*]}" ]; then
    printf '%s\n' "${LISTARRAY[@]}" | printf_column '5'
  else
    printf_exit "There doesn't seem to be any packages installed"
  fi
  exit ${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS:-0}
  ;;

available)
  shift 1
  api_info="$(__api_list)"
  pkg_count="$(echo "$api_info" | tr ' ' '\n' | wc -l)"
  if [ -n "$api_info" ]; then
    printf_purple "$GEN_SCRIPT_REPLACE_ENV_SCRIPTS_PREFIX currently has $pkg_count packages available"
    printf '%s\n' "$api_info" | printf_column '6'
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=0
  else
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=1
  fi
  exit ${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS:-0}
  ;;

search)
  shift 1
  [ $# = 0 ] && printf_exit "Nothing to search for"
  __run_search "$@"
  GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=$?
  exit ${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS:-0}
  ;;

remove)
  shift 1
  if __is_true "$INSTALL_ALL"; then
    LISTARRAY=("$(ls -A "$GEN_SCRIPT_REPLACE_ENV_DIR_SYSTEM" 2>/dev/null)")
  else
    LISTARRAY=("$@")
  fi
  [ ${#LISTARRAY} -ne 0 ] || printf_exit "No packages selected for removal"
  for rmf in "${LISTARRAY[@]}"; do
    MESSAGE="Removing $rmf from $GEN_SCRIPT_REPLACE_ENV_INSTALL_DIR/$rmf"
    __installer_delete "$rmf"
    retVal=$?
    if [ $retVal = 0 ]; then
      __notifications "Deletion of $APPNAME was successfull"
    else
      __notifications "Deletetion of $APPNAME has failed"
    fi
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=$(($retVal + $GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS))
    printf '\n'
  done
  exit ${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS:-0}
  ;;

install)
  shift 1
  if __is_true "$INSTALL_ALL" || [ $# -eq 0 ]; then
    printf_blue "No packages provide running the updater"
    exit
  else
    LISTARRAY=("$@")
  fi
  for ins in "${LISTARRAY[@]}"; do
    if [ -e "$GEN_SCRIPT_REPLACE_ENV_INSTALL_DIR/$ins" ] || [ -e "$GEN_SCRIPT_REPLACE_ENV_DIR_SYSTEM/$ins" ] || [ -e "$GEN_SCRIPT_REPLACE_ENV_DIR_USER/$ins" ] || [ -e "$SHARE/CasjaysDev/$SCRIPTS_PREFIX/$ins" ]; then
      __notifications "$ins is already installed"
      continue
    else
      APPNAME="$ins"
      __run_install_update "$APPNAME"
      retVal=$?
      if [ $retVal = 0 ]; then
        __notifications "Successfully installed $APPNAME"
      else
        __notifications "Installation of $APPNAME has failed"
      fi
      GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=$(($retVal + $GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS))
    fi
  done
  exit ${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS:-0}
  ;;

update)
  shift 1
  if [ $# -eq 0 ] || __is_true "$INSTALL_ALL"; then
    LISTARRAY=("$(ls -A "$GEN_SCRIPT_REPLACE_ENV_DIR_SYSTEM" 2>/dev/null)")
  else
    LISTARRAY=("$@")
  fi
  if [ $# -ne 0 ]; then
    for ins in "${LISTARRAY[@]}"; do
      APPNAME="$ins"
      __run_install_update "$APPNAME"
      retVal=$?
      if [ $retVal = 0 ]; then
        __notifications "Successfully updated $APPNAME"
      else
        __notifications "Update of $APPNAME has failed"
      fi
      GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=$(($retVal + $GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS))
    done
  elif [ -d "$GEN_SCRIPT_REPLACE_ENV_DIR_SYSTEM" ] && [ ${#LISTARRAY} -ne 0 ]; then
    for upd in $(ls -A "$GEN_SCRIPT_REPLACE_ENV_DIR_SYSTEM" 2>/dev/null); do
      APPNAME="$upd"
      __run_install_update "$APPNAME"
      retVal=$?
      if [ $retVal = 0 ]; then
        __notifications "Successfully updated $APPNAME"
      else
        __notifications "Update of $APPNAME has failed"
      fi
      GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=$(($retVal + $GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS))
    done
  else
    printf_yellow "There doesn't seem to be any packages installed"
    __notifications "There doesn't seem to be any packages installed"
  fi
  exit ${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS:-0}
  ;;

download | clone)
  shift 1
  if [ $# = 0 ] || __is_true "$INSTALL_ALL"; then
    LISTARRAY=("$(__api_list)")
  else
    LISTARRAY=("$@")
  fi
  if [ -n "${LISTARRAY[*]}" ]; then
    for pkgs in "${LISTARRAY[@]}"; do
      __run_download "$pkgs"
      retVal=$?
      if [ $retVal = 0 ]; then
        __notifications "Downloaded $APPNAME"
      else
        __notifications "Download of $APPNAME has failed"
      fi
      GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=$(($retVal + $GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS))
    done
  else
    printf_red "No packages selected for download"
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=1
  fi
  exit ${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS:-0}
  ;;

cron)
  shift 1
  [ "$*" = "help" ] && printf_exit 2 0 "Usage: $APPNAME cron $APPNAME"
  LISTARRAY=("$@")
  for cron in "${LISTARRAY[@]}"; do
    APPNAME="$cron"
    __cron_updater "$APPNAME"
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=$(($? + $GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS))
  done
  exit ${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS:-0}
  ;;

version)
  shift 1
  LISTARRAY=("$@")
  for ver in "${LISTARRAY[@]}"; do
    APPNAME="$ver"
    __run_install_version "$ver"
    GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS=$(($? + $GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS))
  done
  exit ${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS:-0}
  ;;

*)
  printf_cyan '#### Script info \n'
  printf_blue "Script Name:    $APPNAME - $VERSION"
  printf_green "User Name:      $RUN_USER"
  printf_red "User ID:        $UID"
  printf_yellow "Config Dir:     $GEN_SCRIPT_REPLACE_ENV_CONFIG_DIR"
  printf_purple "Git Source Dir: $GEN_SCRIPT_REPLACE_ENV_CLONE_DIR"
  printf_purple "Git Source URL: $GEN_SCRIPT_REPLACE_ENV_REPO_URL"
  printf_cyan '#### Help \n'
  __help
  ;;
esac
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Set exit code
GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS="${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS:-0}"
# - - - - - - - - - - - - - - - - - - - - - - - - -
# End application
# - - - - - - - - - - - - - - - - - - - - - - - - -
# lets exit with code
exit ${GEN_SCRIPT_REPLACE_ENV_EXIT_STATUS:-0}
# - - - - - - - - - - - - - - - - - - - - - - - - -
# ex: ts=2 sw=2 et filetype=sh
