#!/usr/bin/env bash
# shellcheck shell=bash
# - - - - - - - - - - - - - - - - - - - - - - - - -
##@Version           :  202612311230-git
# @@Author           :  Jason Hempstead
# @@Contact          :  git-admin@casjaysdev.pro
# @@License          :  WTFPL
# @@ReadME           :  tests/gitadmin-migrate-metadata-test.sh
# @@Copyright        :  Copyright: (c) 2026 Jason Hempstead, Casjays Developments
# @@Created          :  Thursday, December 31, 2026
# @@File             :  gitadmin-migrate-metadata-test.sh
# @@Description      :  Verify repository and organization metadata is copied by gitadmin migration
# @@Changelog        :  Add migration metadata regression coverage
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
request_data=""
output_file=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    -X)
      request_method="${2^^}"
      shift 2
      ;;
    --data|--data-raw|--data-binary|-d)
      request_data="$2"
      [ "$request_method" != "GET" ] || request_method="POST"
      shift 2
      ;;
    -o|--output)
      output_file="$2"
      shift 2
      ;;
    http://*|https://*)
      request_url="$1"
      shift
      ;;
    *) shift ;;
  esac
done

printf '%s|%s|%s\n' "$request_method" "$request_url" "$request_data" >>"$FAKE_REQUEST_LOG"

case "$request_method $request_url" in
  "GET https://api.github.com/orgs/source-org")
    printf '%s\n' '{"login":"source-org","name":"Source Organization","description":"Org \"about\" text","location":"Earth","blog":"https://source.example","email":"contact@source.example","avatar_url":"https://avatars.githubusercontent.com/source-org"}'
    ;;
  "GET https://api.github.com/orgs/source-user")
    printf '%s\n' '{"message":"Not Found"}'
    exit 22
    ;;
  "GET https://api.github.com/users/source-user")
    printf '%s\n' '{"login":"source-user","name":"Source User","bio":"User \"about\" text","location":"Earth","blog":"https://user.example","avatar_url":"https://avatars.githubusercontent.com/source-user"}'
    ;;
  "GET https://api.github.com/users/source-user/repos?per_page=100&sort=full_name&type=owner"|"GET https://api.github.com/users/source-user/orgs?per_page=100")
    printf '%s\n' '[]'
    ;;
  "GET https://api.github.com/orgs/source-org/repos?per_page=100&sort=full_name&type=all")
    printf '%s\n' '[{"html_url":"https://github.com/source-org/sample-repo"}]'
    ;;
  "GET https://api.github.com/orgs/source-org/repos?per_page=2000")
    printf '%s\n' '[{"html_url":"https://github.com/source-org/sample-repo"}]'
    ;;
  "GET https://api.github.com/repos/source-org/sample-repo")
    printf '%s\n' '{"name":"sample-repo","description":"Repo \"details\"","homepage":"https://repo.example","private":true,"archived":true,"default_branch":"stable","has_issues":false,"has_wiki":false,"has_projects":false,"topics":["migration","metadata"]}'
    ;;
  "GET https://gitea.test/api/v1/orgs/dest-org")
    if [ -f "$FAKE_STATE_DIR/org-created" ]; then
      printf '%s\n' '{"name":"dest-org"}'
    else
      printf '%s\n' '{"message":"Not Found"}'
      exit 22
    fi
    ;;
  "POST https://gitea.test/api/v1/orgs")
    touch "$FAKE_STATE_DIR/org-created"
    printf '%s\n' '{"username":"dest-org"}'
    ;;
  "PATCH https://gitea.test/api/v1/orgs/dest-org")
    printf '%s\n' '{"username":"dest-org"}'
    ;;
  "GET https://avatars.githubusercontent.com/source-org")
    [ -n "$output_file" ] || exit 2
    printf 'fake-avatar-image' >"$output_file"
    ;;
  "GET https://avatars.githubusercontent.com/source-user")
    [ -n "$output_file" ] || exit 2
    printf 'fake-avatar-image' >"$output_file"
    ;;
  "POST https://gitea.test/api/v1/orgs/dest-org/avatar")
    printf '%s\n' '{}'
    ;;
  "GET https://gitea.test/api/v1/users/dest-user")
    printf '%s\n' '{"login":"dest-user","source_id":1}'
    ;;
  "GET https://gitea.test/api/v1/user")
    printf '%s\n' '{"login":"dest-user"}'
    ;;
  "PATCH https://gitea.test/api/v1/admin/users/dest-user"|"POST https://gitea.test/api/v1/user/avatar")
    printf '%s\n' '{}'
    ;;
  "GET https://gitea.test/api/v1/repos/dest-org/sample-repo")
    if [ -f "$FAKE_STATE_DIR/repo-created" ]; then
      if [ -f "$FAKE_STATE_DIR/repo-is-mirror" ]; then
        printf '%s\n' '{"full_name":"dest-org/sample-repo","mirror":true}'
      else
        printf '%s\n' '{"full_name":"dest-org/sample-repo","mirror":false}'
      fi
    else
      printf '%s\n' '{"message":"Not Found"}'
      exit 22
    fi
    ;;
  "POST https://gitea.test/api/v1/repos/migrate")
    touch "$FAKE_STATE_DIR/repo-created"
    printf '%s\n' '{"created_at":"2026-12-31T00:00:00Z"}'
    ;;
  "POST https://gitea.test/api/v1/repos/dest-org/sample-repo/mirror-sync")
    printf '%s\n' '{}'
    ;;
  "PATCH https://gitea.test/api/v1/repos/dest-org/sample-repo"|"PUT https://gitea.test/api/v1/repos/dest-org/sample-repo/topics")
    printf '%s\n' '{}'
    ;;
  *)
    printf 'Unexpected request: %s %s\n' "$request_method" "$request_url" >&2
    exit 22
    ;;
esac
CURL

cat >"$FAKE_BIN/sleep" <<'SLEEP'
#!/usr/bin/env bash
exit 0
SLEEP
chmod 700 "$FAKE_BIN/curl" "$FAKE_BIN/sleep"

export PATH="$FAKE_BIN:$PATH"
export FAKE_REQUEST_LOG="$RUN_DIR/requests.log"
export FAKE_STATE_DIR
export GITADMIN_GITHUB_AUTH_TOKEN="metadata-test-github-token"
export GITADMIN_PRIVATE_AUTH_TOKEN="metadata-test-gitea-token"
export GITHUB_ACCESS_TOKEN="$GITADMIN_GITHUB_AUTH_TOKEN"
export GIT_PRIVATE_ACCESS_TOKEN="$GITADMIN_PRIVATE_AUTH_TOKEN"
export GIT_PRIVATE_URL="https://gitea.test"
export GITADMIN_DEFAULT_USERNAME="dest-user"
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

if ! "$APP_DIR/bin/gitadmin" private migrate source-owner source-org dest-user dest-org >"$RUN_DIR/output.log" 2>&1; then
  cat "$RUN_DIR/output.log" >&2
  __fail 'single organization migration returned failure'
fi

org_payload="$(awk -F'|' '$1 == "POST" && $2 == "https://gitea.test/api/v1/orgs" {print $3; exit}' "$FAKE_REQUEST_LOG")"
printf '%s' "$org_payload" | jq -e '.description == "Org \"about\" text" and .full_name == "Source Organization" and .location == "Earth" and .website == "https://source.example"' >/dev/null ||
  __fail 'organization profile was not copied safely'
grep -Fq 'POST|https://gitea.test/api/v1/orgs/dest-org/avatar|' "$FAKE_REQUEST_LOG" ||
  __fail 'organization avatar was not copied'
migrate_payload="$(awk -F'|' '$1 == "POST" && $2 == "https://gitea.test/api/v1/repos/migrate" {print $3; exit}' "$FAKE_REQUEST_LOG")"
printf '%s' "$migrate_payload" | jq -e '.description == "Repo \"details\"" and .issues == false and .wiki == false and .private == true and .mirror == false and .service == "github" and .pull_requests == true and .releases == true' >/dev/null ||
  __fail 'repository metadata was not safely included in the migration request'
repo_payload="$(awk -F'|' '$1 == "PATCH" && $2 == "https://gitea.test/api/v1/repos/dest-org/sample-repo" {print $3}' "$FAKE_REQUEST_LOG" | tail -n1)"
printf '%s' "$repo_payload" | jq -e '.description == "Repo \"details\"" and .private == true and .archived == true and .default_branch == "stable" and .has_issues == false and .has_wiki == false and .has_projects == false' >/dev/null ||
  __fail 'repository settings were not synchronized after import'
topics_payload="$(awk -F'|' '$1 == "PUT" && $2 == "https://gitea.test/api/v1/repos/dest-org/sample-repo/topics" {print $3; exit}' "$FAKE_REQUEST_LOG")"
printf '%s' "$topics_payload" | jq -e '.topics == ["migration", "metadata"]' >/dev/null ||
  __fail 'repository topics were not copied'

if ! "$APP_DIR/bin/gitadmin" private migrate all source-org dest-user dest-org >"$RUN_DIR/existing-output.log" 2>&1; then
  cat "$RUN_DIR/existing-output.log" >&2
  __fail 'existing repository metadata migration returned failure'
fi
[ "$(grep -Fc 'PATCH|https://gitea.test/api/v1/repos/dest-org/sample-repo|' "$FAKE_REQUEST_LOG")" -eq 4 ] ||
  __fail 'existing repository settings were not synchronized'
[ "$(grep -Fc 'PUT|https://gitea.test/api/v1/repos/dest-org/sample-repo/topics|' "$FAKE_REQUEST_LOG")" -eq 2 ] ||
  __fail 'existing repository topics were not synchronized'

touch "$FAKE_STATE_DIR/repo-is-mirror"
if ! "$APP_DIR/bin/gitadmin" private migrate source-owner source-org dest-user dest-org >"$RUN_DIR/mirror-output.log" 2>&1; then
  cat "$RUN_DIR/mirror-output.log" >&2
  __fail 'existing mirror synchronization returned failure'
fi
grep -Fq 'POST|https://gitea.test/api/v1/repos/dest-org/sample-repo/mirror-sync|' "$FAKE_REQUEST_LOG" ||
  __fail 'existing mirrors no longer trigger their sync endpoint'

if ! "$APP_DIR/bin/gitadmin" private migrate all source-user dest-user >"$RUN_DIR/user-output.log" 2>&1; then
  cat "$RUN_DIR/user-output.log" >&2
  __fail 'user profile migration returned failure'
fi
user_payload="$(awk -F'|' '$1 == "PATCH" && $2 == "https://gitea.test/api/v1/admin/users/dest-user" {print $3; exit}' "$FAKE_REQUEST_LOG")"
printf '%s' "$user_payload" | jq -e '.full_name == "Source User" and .description == "User \"about\" text" and .location == "Earth" and .website == "https://user.example" and .source_id == 1' >/dev/null ||
  __fail 'user profile fields were not copied'
grep -Fq 'POST|https://gitea.test/api/v1/user/avatar|' "$FAKE_REQUEST_LOG" ||
  __fail 'authenticated destination user avatar was not copied'

printf '%s\n' 'PASS: GitHub organization, user, and repository metadata are copied to Gitea.'
# ex: ts=2 sw=2 et filetype=sh
