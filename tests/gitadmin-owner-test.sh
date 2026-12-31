#!/usr/bin/env bash
# shellcheck shell=bash
# - - - - - - - - - - - - - - - - - - - - - - - - -
##@Version           :  YYYYMMDDHHMM-git
# @@Author           :  Jason Hempstead
# @@Contact          :  git-admin@casjaysdev.pro
# @@License          :  WTFPL
# @@ReadME           :  tests/gitadmin-owner-test.sh
# @@Copyright        :  Copyright: (c) 2026 Jason Hempstead, Casjays Developments
# @@Created          :  Thursday, December 31, 2026
# @@File             :  gitadmin-owner-test.sh
# @@Description      :  Verify GitHub repository creation respects the requested owner
# @@Changelog        :  Add owner-routing regression coverage for gitadmin
# @@TODO             :
# @@Other            :
# @@Resource         :  N/A
# @@Terminal App     :  no
# @@sudo/root        :  no
# @@Template         :  shell/bash
# - - - - - - - - - - - - - - - - - - - - - - - - -
# shellcheck disable=SC1001,SC1003,SC2001,SC2003,SC2016,SC2031,SC2090,SC2115,SC2120,SC2155,SC2199,SC2229,SC2317,SC2329
# - - - - - - - - - - - - - - - - - - - - - - - - -
set -eo pipefail

APP_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
PROJECT_TMP_DIR="${TMPDIR:-$HOME/.local/tmp}/casjaysdev/scripts"
RUNS_DIR="$PROJECT_TMP_DIR/runs"
mkdir -p "$RUNS_DIR"
RUN_DIR="$(mktemp -d "$RUNS_DIR/scripts-XXXXXX")"

__cleanup() {
  [ -n "${RUN_DIR:-}" ] && [ -d "$RUN_DIR" ] && rm -r -- "$RUN_DIR"
}
trap __cleanup EXIT INT TERM

resolved_tmp="$(readlink -f "$PROJECT_TMP_DIR")"
resolved_run="$(readlink -f "$RUN_DIR")"
case "$resolved_run" in
  "$resolved_tmp"/runs/scripts-*) ;;
  *) printf 'Test run directory escaped project temp root: %s\n' "$resolved_run" >&2; exit 1 ;;
esac

FAKE_BIN="$RUN_DIR/bin"
FAKE_HOME="$RUN_DIR/home"
FAKE_STATE_DIR="$RUN_DIR/state"
mkdir -p "$FAKE_BIN" "$FAKE_HOME" "$FAKE_STATE_DIR"
chmod 700 "$RUN_DIR" "$FAKE_HOME" "$FAKE_STATE_DIR"

cat >"$FAKE_BIN/curl" <<'CURL'
#!/usr/bin/env bash
set -eo pipefail

request_method="GET"
request_url=""
previous_arg=""
for request_arg in "$@"; do
  if [ "$previous_arg" = "-X" ]; then request_method="${request_arg^^}"; fi
  case "$request_arg" in
    --data|--data-*) request_method="POST" ;;
    https://*) request_url="$request_arg" ;;
  esac
  previous_arg="$request_arg"
done

printf '%s %s\n' "$request_method" "$request_url" >>"$FAKE_REQUEST_LOG"

case "$request_method $request_url" in
  "GET https://api.github.com/repos/$FAKE_OWNER/$FAKE_REPO")
    if [ -f "$FAKE_STATE_DIR/created" ]; then
      printf '{"html_url":"https://github.com/%s/%s"}\n' "$FAKE_OWNER" "$FAKE_REPO"
    else
      printf '{"message":"Not Found"}\n'
      exit 22
    fi
    ;;
  "GET https://api.github.com/users/$FAKE_OWNER")
    case "$FAKE_SCENARIO" in
      organization) printf '{"login":"%s","type":"Organization"}\n' "$FAKE_OWNER" ;;
      authenticated-user|foreign-user) printf '{"login":"%s","type":"User"}\n' "$FAKE_OWNER" ;;
      missing-owner) printf '{"message":"Not Found"}\n'; exit 22 ;;
      mismatched-owner) printf '{"login":"unexpected-org","type":"Organization"}\n' ;;
      unknown-type) printf '{"login":"%s","type":"Bot"}\n' "$FAKE_OWNER" ;;
      *) printf '{"message":"Unexpected owner lookup"}\n'; exit 22 ;;
    esac
    ;;
  "GET https://api.github.com/user")
    printf '{"login":"casjay","type":"User"}\n'
    ;;
  "POST https://api.github.com/orgs/$FAKE_OWNER/repos")
    touch "$FAKE_STATE_DIR/created"
    printf '{"full_name":"%s/%s"}\n' "$FAKE_OWNER" "$FAKE_REPO"
    ;;
  "POST https://api.github.com/user/repos")
    touch "$FAKE_STATE_DIR/created"
    printf '{"full_name":"casjay/%s"}\n' "$FAKE_REPO"
    ;;
  *)
    printf '{"message":"Unexpected request: %s %s"}\n' "$request_method" "$request_url" >&2
    exit 22
    ;;
esac
CURL
chmod 700 "$FAKE_BIN/curl"

export PATH="$FAKE_BIN:$PATH"
export FAKE_REQUEST_LOG="$RUN_DIR/requests.log"
export FAKE_STATE_DIR
export GITADMIN_GITHUB_AUTH_TOKEN="owner-routing-test-token"
export GITHUB_ACCESS_TOKEN="$GITADMIN_GITHUB_AUTH_TOKEN"
export GITADMIN_DEFAULT_USERNAME="casjay"
export CASJAYSDEVDIR="$APP_DIR"
export GITADMIN_CONFIG_DIR="$RUN_DIR/config"
export GITADMIN_CONFIG_BACKUP_DIR="$RUN_DIR/config-backups"
export GITADMIN_LOG_DIR="$RUN_DIR/log"
export GITADMIN_TEMP_DIR="$RUN_DIR/gitadmin-temp"
export GITADMIN_CACHE_DIR="$RUN_DIR/cache"
export GITADMIN_NOTIFY_ENABLED="no"
export GIT_CONFIG_GLOBAL="$FAKE_HOME/.gitconfig"

git config --global user.name "Gitadmin Test"
git config --global user.email "gitadmin-test@example.invalid"

__fail() {
  printf 'FAIL: %s\n' "$*" >&2
  if [ -f "$FAKE_REQUEST_LOG" ]; then cat "$FAKE_REQUEST_LOG" >&2; fi
  exit 1
}

__run_create() {
  local scenario="$1" owner="$2" repo="$3" expected_status="$4" actual_status=0 actual_output=""
  export FAKE_SCENARIO="$scenario" FAKE_OWNER="$owner" FAKE_REPO="$repo"
  : >"$FAKE_REQUEST_LOG"
  [ ! -f "$FAKE_STATE_DIR/created" ] || rm -- "$FAKE_STATE_DIR/created"
  if actual_output="$("$APP_DIR/bin/gitadmin" github create "$owner" "$repo" "owner routing test" 2>&1)"; then
    actual_status=0
  else
    actual_status=$?
  fi
  [ "$actual_status" -eq "$expected_status" ] || {
    printf 'Command output: %s\n' "$actual_output" >&2
    __fail "$scenario returned $actual_status; expected $expected_status"
  }
}

__run_create organization example-org owner-test-org 0
grep -Fqx -- 'POST https://api.github.com/orgs/example-org/repos' "$FAKE_REQUEST_LOG" ||
  __fail 'verified organization was not created through its organization endpoint'
if grep -Fq -- 'POST https://api.github.com/user/repos' "$FAKE_REQUEST_LOG"; then
  __fail 'verified organization fell through to authenticated-user creation'
fi

__run_create authenticated-user casjay owner-test-user 0
grep -Fqx -- 'POST https://api.github.com/user/repos' "$FAKE_REQUEST_LOG" ||
  __fail 'authenticated user repo was not created through the user endpoint'
if grep -Fq -- 'POST https://api.github.com/orgs/' "$FAKE_REQUEST_LOG"; then
  __fail 'authenticated user repo was routed through an organization endpoint'
fi

__run_create foreign-user someone-else owner-test-foreign 1
if grep -Eq -- '^POST https://api.github.com/(user/repos|orgs/)' "$FAKE_REQUEST_LOG"; then
  __fail 'repo creation was attempted for another user account'
fi

__run_create missing-owner unknown-owner owner-test-missing 1
if grep -Eq -- '^POST https://api.github.com/(user/repos|orgs/)' "$FAKE_REQUEST_LOG"; then
  __fail 'repo creation was attempted after owner lookup failed'
fi

__run_create mismatched-owner expected-org owner-test-mismatch 1
if grep -Eq -- '^POST https://api.github.com/(user/repos|orgs/)' "$FAKE_REQUEST_LOG"; then
  __fail 'repo creation was attempted after the owner lookup returned a different login'
fi

__run_create unknown-type strange-owner owner-test-type 1
if grep -Eq -- '^POST https://api.github.com/(user/repos|orgs/)' "$FAKE_REQUEST_LOG"; then
  __fail 'repo creation was attempted for an unsupported owner type'
fi

printf '%s\n' 'PASS: GitHub repository creation respects verified owner type and identity.'
# ex: ts=2 sw=2 et filetype=sh
