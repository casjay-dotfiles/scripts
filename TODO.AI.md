# TODO

- bin/pkmgr: help lists `yarn [install|remove|check]` but the command dispatch only handles `npm | node`, so `pkmgr yarn ...` is not a command; either dispatch yarn or drop it from `__help()` and `man/pkmgr.1`
- bin/pkmgr: the script's own `ARRAY` (used by `--completions array`) says `alias` and omits `update`, `perl`, `python`, `ruby`, `node`, `cron`, `aliases`; align it with the real dispatch labels
- bin/setupmgr: age, nushell, watchexec, miller, lapce print their "Installing/Updating" line only after the release lookup because the line needs the version for the up-to-date check; they look idle during that lookup (plandex delegates to `__install_from_archive`, which already prints first)
- bin/setupmgr: `setupmgr lima` fails ("lima failed to install") because the asset pattern `Linux-x86_64.tar.gz$` also matches `lima-additional-guestagents-*`, so `download_url` holds two URLs; pick the first or tighten the pattern
