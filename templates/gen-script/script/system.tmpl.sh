cat <<EOF | tee
$(. "$CASJAYSDEVDIR/templates/gen-script/header/default.tmpl.sh")
# - - - - - - - - - - - - - - - - - - - - - - - - -
APPNAME="\${0##*/}"
VERSION="$GEN_SCRIPT_VERSION"
HOME="\${USER_HOME:-\$HOME}"
USER="\${SUDO_USER:-\$USER}"
RUN_USER="\${SUDO_USER:-\$USER}"
SRC_DIR="\${BASH_SOURCE%/*}"
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Set bash options
trap 'exitCode=\${exitCode:-\$?};[ -n "\$GEN_SCRIPT_REPLACE_ENV_TEMP_FILE" ] && [ -f "\$GEN_SCRIPT_REPLACE_ENV_TEMP_FILE" ] && rm -Rf "\$GEN_SCRIPT_REPLACE_ENV_TEMP_FILE" &>/dev/null' EXIT
[ "\$1" = "--debug" ] && set -xo pipefail && export SCRIPT_OPTS="--debug" && export _DEBUG="on"
[ "\$1" = "--no-color" ] && export SHOW_RAW="true"
set -eo pipefail
__is_true() {
  local value="\${1:-}"
  value="\${value#"\${value%%[![:space:]]*}"}"
  value="\${value%"\${value##*[![:space:]]}"}"
  case "\${value,,}" in
  1|y|t|yes|true|on|ok|okay|enable|enabled) return 0 ;;
  yep|yup|yeah|ja|aye|si|oui|da|hai|affirmative|accept) return 0 ;;
  allow|grant|agree|approve|confirm|permit|include|active|sure|totally|always) return 0 ;;
  *) return 1 ;;
  esac
}
__is_false() {
  local value="\${1:-}"
  value="\${value#"\${value%%[![:space:]]*}"}"
  value="\${value%"\${value##*[![:space:]]}"}"
  case "\${value,,}" in
  0|n|f|no|false|off|disable|disabled) return 0 ;;
  nope|nah|nay|nee|nix|nein|non|niet|iie|lie|negative|reject) return 0 ;;
  block|revoke|deny|disagree|decline|cancel|forbid|exclude|inactive|noway|never|none) return 0 ;;
  *) return 1 ;;
  esac
}
# - - - - - - - - - - - - - - - - - - - - - - - - -
EOF
