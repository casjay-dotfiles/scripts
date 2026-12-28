#!/usr/bin/env bash
# Bash completion for translate
_translate() {
  local cur="${COMP_WORDS[COMP_CWORD]}"
  local prev="${COMP_WORDS[COMP_CWORD-1]}"
  local options='--from --to --provider --api-url --config --color --silent --debug --options --completions --help --version -f -t -p -h -v'
  case "$prev" in
    --provider|-p) COMPREPLY=( $(compgen -W 'auto apertium libretranslate google' -- "$cur") ) ;;
    --color) COMPREPLY=( $(compgen -W 'auto yes no' -- "$cur") ) ;;
    --from|--to|-f|-t) COMPREPLY=( $(compgen -W 'auto en es fr de pt it nl ru ja zh ar hi ko tr uk sv pl' -- "$cur") ) ;;
    --api-url) COMPREPLY=() ;;
    *) COMPREPLY=( $(compgen -W "$options" -- "$cur") ) ;;
  esac
}
complete -F _translate translate
