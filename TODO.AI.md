# TODO

- bin/pkmgr: help lists `yarn [install|remove|check]` but the command dispatch only handles `npm | node`, so `pkmgr yarn ...` is not a command; either dispatch yarn or drop it from `__help()` and `man/pkmgr.1`
- bin/pkmgr: the script's own `ARRAY` (used by `--completions array`) says `alias` and omits `update`, `perl`, `python`, `ruby`, `node`, `cron`, `aliases`; align it with the real dispatch labels
- bin/setupmgr: `SHORTOPTS` is empty, so `-h` and `-v` are not supported
- bin/setupmgr: add missing `local` declarations (`__sudo`, download/extract helpers, lua/deno/bun/nodejs/powershell/jekyll/rbenv/broot/nushell/watchexec setup functions)
- bin/setupmgr: replace `echo | cut` in GPU and desktop detection with parameter expansion
- bin/setupmgr: fix lines over 180 characters and needlessly split statements (script-lint findings)
- templates/scripts/functions/docker-entrypoint: pre-existing script-lint findings (missing `local`, `su_cmd` naming, `grep -Eq` without `--`, `return 10` exit code, one long line, needless line splits)
- templates/scripts/functions/docker-entrypoint: `__proc_check` PID-file fallback trusts any live PID, so a stale file whose PID was reused after a restart reads as already running
