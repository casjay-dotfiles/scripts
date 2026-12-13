#!/usr/bin/env bash
# - - - - - - - - - - - - - - - - - - - - - - - - -
##@Version           :  202610101805-git
# @Author            :  Jason Hempstead
# @Contact           :  jason@casjaysdev.pro
# @License           :  WTFPL
# @ReadME            :  latest-iso --help
# @Copyright         :  Copyright: (c) 2022 Jason Hempstead, Casjays Developments
# @Created           :  Tuesday, Feb 08, 2022 09:30 EST
# @File              :  latest-iso
# @Description       :
# @TODO              :
# @Other             :
# @Resource          :
# - - - - - - - - - - - - - - - - - - - - - - - - -'
_latest-iso() {
  ___findcmd() { find -L "${1:-$CONFDIR/}" -maxdepth ${3:-3} -type ${2:-f} 2>/dev/null | sed 's#'${1:-$CONFDIR}'##g' | grep '^' || return 1; }
  local CASJAYSDEVDIR="${CASJAYSDEVDIR:-/usr/local/share/CasjaysDev/scripts}"
  local cur prev words cword opts split
  local cur="${COMP_WORDS[$COMP_CWORD]}"
  local prev="${COMP_WORDS[$COMP_CWORD - 1]}"
  local CONFFILE="settings.conf"
  local CONFDIR="$HOME/.config/myscripts/latest-iso"
  local SEARCHDIR="${CONFDIR:-$HOME/.config/myscripts/latest-iso}"
  #local SEARCHCMD="$(___findcmd "$SEARCHDIR/" "d" "1" | sort -u)"
  local SHOW_COMP_OPTS=""
  local FILEDIR=""
  local OPTS=""
  local SHORTOPTS="-C"
  local LONGOPTS="--no-color --debug --completions --options --version --help --config --silent --dir --force --all --ask --filename --arch --release --name --test"
  local SUBCMDS="all gui custom server"
  local ARRAY="aeryn alma alpine arch archcraft artix bazzite blackarch cachy centos chimera clonezilla debian endeavour fedora flatcar "
  local ARRAY+="freebsd freenas garuda gentoo ghostbsd gparted haiku heads hirens kali libernt macos mageia manjaro mint netbsd nixos nobara "
  local ARRAY+="omnios openindiana openbsd opensuse opnsense openvz parrot pearos peppermint pfsense photon popos proxmox qubes redcore rocky "
  local ARRAY+="slackware smartos solus tails tiny ubuntu vanilla void xcp-ng"

  _init_completion || return

  if [[ "$SHOW_COMP_OPTS" != "" ]]; then
    local SHOW_COMP_OPTS_SEP="${SHOW_COMP_OPTS//,/ }"
    compopt -o $SHOW_COMP_OPTS_SEP
  fi

  if [[ ${cur} == --* ]]; then
    COMPREPLY=($(compgen -W '${LONGOPTS}' -- ${cur}))
    return
  elif [[ ${cur} == -* ]]; then
    COMPREPLY=($(compgen -W '${SHORTOPTS}' -- ${cur}))
    return
  else
    case "${prev:-${COMP_WORDS[1]}}" in
    --options)
      local prev="--options"
      COMPREPLY=($(compgen -W '' -- "${cur}"))
      ;;

    --config)
      local prev="--config"
      COMPREPLY=($(compgen -W '' -- "${cur}"))
      ;;

    --help)
      prev="--help"
      COMPREPLY=($(compgen -W '' -- "${cur}"))
      ;;

    --version)
      local prev="--version"
      COMPREPLY=($(compgen -W '' -- "${cur}"))
      ;;

    --dir)
      local prev="dir"
      _filedir
      return
      ;;

    --completions)
      COMPREPLY=($(compgen -W 'long short array list' -- "${cur}"))
      ;;

    --filename | --name | --arch | --release)
      COMPREPLY=()
      ;;

    custom)
      _filedir
      return
      ;;

    server)
      COMPREPLY=($(compgen -W 'debian ubuntu fedora opensuse cachy' -- "${cur}"))
      ;;

    *)
      COMPREPLY=($(compgen -W '${SUBCMDS} ${ARRAY}' -- "${cur}"))
      ;;
    esac
  fi
  $split && return
} &&
  # - - - - - - - - - - - - - - - - - - - - - - - - -
  # enable completions
  complete -F _latest-iso latest-iso
