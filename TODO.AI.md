# TODO

- bin/pkmgr: help lists `yarn [install|remove|check]` but the command dispatch only handles `npm | node`, so `pkmgr yarn ...` is not a command; either dispatch yarn or drop it from `__help()` and `man/pkmgr.1`
- bin/pkmgr: the script's own `ARRAY` (used by `--completions array`) says `alias` and omits `update`, `perl`, `python`, `ruby`, `node`, `cron`, `aliases`; align it with the real dispatch labels
- bin/setupmgr: `SHORTOPTS` is empty, so `-h` and `-v` are not supported
- bin/setupmgr: add missing `local` declarations (`__sudo`, download/extract helpers, lua/deno/bun/nodejs/powershell/jekyll/rbenv/broot/nushell/watchexec setup functions)
- bin/setupmgr: replace `echo | cut` in GPU and desktop detection with parameter expansion
- bin/setupmgr: fix lines over 180 characters and needlessly split statements (script-lint findings)
- templates/scripts/functions/docker-entrypoint: `su_cmd` lacks the `__` prefix and helpers return 10 for errors; left because service scripts in image repos call them
- bin/composemgr: `remove` deletes every `/srv/$USER` bind-mount path named in the compose file, including ones shared with other projects (left as it has always worked)
- templates/env/docker/mariadb.sh: `MARIADB_INITDB_SKIP_TZINFO="${MARIADB_INITDB_SKIP_TZINFO}:-"` has the `:-` outside the braces, so the value always ends in `:-`
- templates/env/docker/webservers.sh: `CADDY_CONFIG_FILE` defaults from `CHEROKEE_CONFIG_FILE` instead of `CADDY_CONFIG_FILE`
