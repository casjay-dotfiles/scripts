#!/usr/bin/env bash
# - - - - - - - - - - - - - - - - - - - - - - - - -
##@Version           :  202607240231-git
# @Author            :  Jason Hempstead
# @Contact           :  jason@casjaysdev.pro
# @License           :  WTFPL
# @ReadME            :  tmux-new --help
# @Copyright         :  Copyright: (c) 2022 Jason Hempstead, Casjays Developments
# @Created           :  Friday, Jul 08, 2022 10:16 EDT
# @File              :  tmux-new
# @Description       :
# @TODO              :
# @Other             :
# @Resource          :
# - - - - - - - - - - - - - - - - - - - - - - - - -'
_tmux_new() {
  ___findcmd() { find -L "${1:-$SEARCHDIR/}" -maxdepth ${3:-3} -type ${2:-f} 2>/dev/null | sed 's#'${1:-$CONFDIR}'##g' | grep '^' || return 1; }
  local CASJAYSDEVDIR="${CASJAYSDEVDIR:-/usr/local/share/CasjaysDev/scripts}"
  local cur prev words cword opts split
  local cur="${COMP_WORDS[$COMP_CWORD]}"
  local prev="${COMP_WORDS[$COMP_CWORD - 1]}"
  local CONFFILE="settings.conf"
  local SEARCHDIR="$HOME/.config/myscripts/tmux-new"
  local SEARCHCMD="$(___findcmd "$SEARCHDIR/conf/" "f" "1" | sort -u)"
  local SHOW_COMP_OPTS=""
  local FILEDIR=""
  local OPTS=""
  local LONGOPTS="--completions --config --debug --dir --help --options --no-color --version --silent --kill --name --socket"
  local SHORTOPTS=""
  local ARRAY="kill clean list attach switch rename status show clone nested single shell server web docker dev go rust python devops monitoring database rpm node bun deno build ssh productivity test default edit create update save restore apply-state-cmds boot cleanup"
  local LAUNCH="nested single shell server web docker dev go rust python devops monitoring database rpm node bun deno build ssh productivity test default"
  local tmux_ls="$(tmux ls 2>/dev/null | awk -F':' '{print $1}' | grep -vE -- '^$|no session|no server running on' | grep '^')"
  local socket_dir="$HOME/.config/tmux/sessions"
  local sockets="$(ls "$socket_dir" 2>/dev/null || echo '')"
  local socket_sessions=""
  # Get sessions from all socket files
  if [ -n "$sockets" ]; then
    for socket in $sockets; do 
      socket_sessions+=" $(tmux -S "$socket_dir/$socket" ls 2>/dev/null | awk -F':' '{print $1}' | grep -vE -- '^$|no session|no server running on' || echo '')"
    done
  fi
  local all_sessions="$tmux_ls $socket_sessions"
  _init_completion || return 1

  if [[ "$SHOW_COMP_OPTS" != "" ]]; then
    local SHOW_COMP_OPTS_SEP="${SHOW_COMP_OPTS//,/ }"
    compopt -o $SHOW_COMP_OPTS_SEP
  fi

  if [[ ${cur} == -* ]]; then
    COMPREPLY=($(compgen -W '${LONGOPTS}' -- ${cur}))
    return 0
  else
    case "${prev:-${COMP_WORDS[1]}}" in
    --options)
      shift 1
      local prev="--options"
      COMPREPLY=($(compgen -W '' -- "${cur}"))
      ;;

    --config)
      shift 1
      local prev="--config"
      COMPREPLY=($(compgen -W '' -- "${cur}"))
      ;;

    --help)
      shift 1
      prev="--help"
      COMPREPLY=($(compgen -W '' -- "${cur}"))
      ;;

    --version)
      shift 1
      local prev="--version"
      COMPREPLY=($(compgen -W '' -- "${cur}"))
      ;;

    --completions)
      shift 1
      local prev="--completions"
      COMPREPLY=($(compgen -W 'short long array list' -- "${cur}"))
      ;;

    --dir)
      shift 1
      local prev="dir"
      _filedir
      return 0
      ;;
    --socket)
      local prev="--socket"
      COMPREPLY=($(compgen -W '${sockets}' -- "${cur}"))
      ;;

    list | ls)
      shift 1
      local prev="ls"
      COMPREPLY=($(compgen -W '' -- "${cur}"))
      ;;
    show | status | info)
      COMPREPLY=($(compgen -W '' -- "${cur}"))
      ;;
    attach | a)
      COMPREPLY=($(compgen -W '${all_sessions}' -- "${cur}"))
      ;;
    switch | sw)
      COMPREPLY=($(compgen -W '${all_sessions}' -- "${cur}"))
      ;;
    rename | mv)
      if [ $COMP_CWORD -eq 2 ]; then
        COMPREPLY=($(compgen -W '${all_sessions}' -- "${cur}"))
      else
        COMPREPLY=($(compgen -W '' -- "${cur}"))
      fi
      ;;
    clone | copy)
      if [ $COMP_CWORD -eq 2 ]; then
        COMPREPLY=($(compgen -W '${all_sessions}' -- "${cur}"))
      else
        COMPREPLY=($(compgen -W '' -- "${cur}"))
      fi
      ;;
    kill)
      if [ $COMP_CWORD -eq 2 ]; then
        # Complete kill subcommands
        COMPREPLY=($(compgen -W 'all pane server session window' -- "${cur}"))
      elif [ $COMP_CWORD -gt 2 ] && [ "${COMP_WORDS[2]}" = "session" ]; then
        # Complete session names for kill session
        COMPREPLY=($(compgen -W '${all_sessions}' -- "${cur}"))
      else
        COMPREPLY=($(compgen -W '' -- "${cur}"))
      fi
      ;;
    create)
      COMPREPLY=($(compgen -W '$(echo {a..z})' -- "${cur}"))
      ;;
    edit)
      [ $COMP_CWORD -eq 2 ] && COMPREPLY=($(compgen -W '${SEARCHCMD}' -- "${cur}")) || COMPREPLY=($(compgen -W '' -- "${cur}"))
      ;;
    update)
      if [ $COMP_CWORD -eq 2 ]; then
        COMPREPLY=($(compgen -W 'template sessions all' -- "${cur}"))
      else
        COMPREPLY=($(compgen -W '' -- "${cur}"))
      fi
      ;;
    *)
      COMPREPLY=($(compgen -W '${ARRAY} ${LAUNCH}' -- "${cur}"))
      compopt -o nospace
      ;;
    esac
  fi
  $split && return 0
} &&
  # - - - - - - - - - - - - - - - - - - - - - - - - -
  # enable completions
  complete -F _tmux_new tmux-new
