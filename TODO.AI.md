# TODO

- bin/pkmgr: help lists `yarn [install|remove|check]` but the command dispatch only handles `npm | node`, so `pkmgr yarn ...` is not a command; either dispatch yarn or drop it from `__help()` and `man/pkmgr.1`
- bin/pkmgr: the script's own `ARRAY` (used by `--completions array`) says `alias` and omits `update`, `perl`, `python`, `ruby`, `node`, `cron`, `aliases`; align it with the real dispatch labels
- bin/setupmgr: these installers resolve the release (silent network call) before printing "Installing/Updating $name", so they look idle first; move the message above the lookup: vagrant, nodejs, nix, gohttpserver, bob, lima, ollama, garage, llama_cpp, plandex, age, nushell, watchexec, miller, lapce
- bin/setupmgr: these installers end with their own custom message instead of `__message_installed_ok`/`__message_installed_failed` like claude/codex/`__install_from_archive`: lua, asdf, nvm, powershell, jekyll, rvm, rbenv, bob, antigravity, zed, lapce (speedtest has failed but no ok)
