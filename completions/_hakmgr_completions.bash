#!/usr/bin/env bash
# - - - - - - - - - - - - - - - - - - - - - - - - -
##@Version           :  202611221110-git
# @Author            :  Jason Hempstead
# @Contact           :  jason@casjaysdev.pro
# @License           :  WTFPL
# @ReadME            :  hakmgr --help
# @Copyright         :  Copyright: (c) 2021 Jason Hempstead, Casjays Developments
# @Created           :  Thursday, Aug 12, 2021 19:03 EDT
# @File              :  hakmgr
# @Description       :  Hacking Tools
# @TODO              :
# @Other             :
# @Resource          :
# - - - - - - - - - - - - - - - - - - - - - - - - -'
_hakmgr() {
  ___findcmd() { find -L "${1:-$CONFDIR/}" -maxdepth ${3:-3} -type ${2:-f} 2>/dev/null | sed 's#'${1:-$CONFDIR}'##g' | grep '^' || return 1; }
  local CASJAYSDEVDIR="${CASJAYSDEVDIR:-/usr/local/share/CasjaysDev/scripts}"
  local cur prev words cword opts split
  local cur="${COMP_WORDS[$COMP_CWORD]}"
  local prev="${COMP_WORDS[$COMP_CWORD - 1]}"
  local CONFFILE="settings.conf"
  local CONFDIR="$HOME/.config/myscripts/hakmgr"
  local SEARCHDIR="${CONFDIR:-$HOME/.config/myscripts/hakmgr}"
  #local SEARCHCMD="$(___findcmd "$SEARCHDIR/" "d" "1" | sort -u)"
  local SHOW_COMP_OPTS=""
  local FILEDIR=""
  local OPTS=""
  local LONGOPTS="--completions --debug --no-color --raw --options --config --version --help --silent --dir --force --list --all"
  [[ " $LONGOPTS " == *" --color "* ]] || LONGOPTS+=" --color"
  [[ " $LONGOPTS " == *" --no-color "* ]] || LONGOPTS+=" --no-color"
  [[ " $LONGOPTS " == *" --raw "* ]] || LONGOPTS+=" --raw"
  local SHORTOPTS=""
  local ARRAY="list search available update install cron version remove clone download"
  local LIST="airgeddon amass androguard apktool arjun assetfinder autopsy beef bettercap bloodhound class-dump commix covenant dalfox dehashed "
  local LIST+="dirsearch dnsrecon domdig drozer emailharvester ettercap feroxbuster ffuf fierce findomain frida gau gobuster hashcat hping3 httpx "
  local LIST+="hunter-io infoga ios-deploy jadx katana linpeas maigret masscan metasploit-framework mimikatz mitmproxy mobsf naabu netcat nikto "
  local LIST+="nuclei objection openvas owasp-zap paramspider photorec pspy qark recon-ng responder rubeus rustscan scapy sharphound sherlock "
  local LIST+="sleuthkit social-mapper sqlmap subfinder sublist3r tcpdump testdisk theharvester theos volatility volatility3 w4af whatweb winpeas "
  local LIST+="wireshark wpscan xsshunter zmap "

  _init_completion || return
  if [[ "$prev" == "--color" ]]; then COMPREPLY=($(compgen -W "auto yes no" -- "$cur")); return 0; fi

  local special i
  for ((i = 1; i < ${#words[@]} - 1; i++)); do
    if [[ ${words[i]} == @(cron|update|remove) ]]; then
      special=${words[i]}
      break
    fi
  done

  if [[ -v special ]]; then
    [[ $cur == @(*/|[.~])* && $special == @(cron|update|remove|version) ]]
  fi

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

    available)
      prev="available"
      COMPREPLY=($(compgen -W '' -- "${cur}"))
      ;;

    list)
      prev="list"
      COMPREPLY=($(compgen -W '' -- "${cur}"))
      ;;

    personal)
      prev="personal"
      COMPREPLY=($(compgen -W '' -- "${cur}"))
      ;;

    search)
      prev="search"
      COMPREPLY=($(compgen -W '$(echo {0..9} {a..z})' -- "${cur}"))
      compopt -o nospace
      ;;

    install | download)
      prev="install"
      COMPREPLY=($(compgen -W '${LIST}' -- "${cur}"))
      ;;

    update | cron | remove | version)
      prev="$special"
      k=0
      i="$HOME/.local/share/CasjaysDev/apps/hakmgr"
      for j in $(compgen -f "$i/$cur"); do
        [ -e "$j" ] && p="${j}" || return
        COMPREPLY[k++]=${p#$i/}
      done
      return 0
      ;;

    *)
      if [[ -n "$FILEDIR" ]]; then _filedir; fi
      if [[ "$ARRAY" = "show__none" ]]; then
        COMPREPLY=($(compgen -W '' -- "${cur}"))
      elif [[ "$ARRAY" = "show__filedir" ]]; then
        _filedir
      elif [[ "$ARRAY" = "show__commands" ]]; then
        COMPREPLY=($(compgen -c -- "${cur}"))
      elif [ "$ARRAY" != "" ]; then
        COMPREPLY=($(compgen -W '${ARRAY}' -- "${cur}"))
      elif [ -n "$OPTS" ]; then
        COMPREPLY=($(compgen -W '${OPTS}' -- "${cur}"))
      else
        COMPREPLY=($(compgen -W '${ARRAY}' -- "${cur}"))
      # elif [[ ${cword} -gt 2 ]]; then
      #   return
      # elif [[ ${cword} == 2 ]]; then
      #   _filedir
      #   compopt -o nospace
      #   return
      # elif [[ $cword -eq 1 ]]; then
      #   COMPREPLY=($(compgen -W '{a..z}{a..z}' -- "${cur}"))
      #   compopt -o nospace
      #   return
      fi
      ;;
    esac
  fi
  #
  # [[ ${cword} == 2 ]] && _filedir && compopt -o nospace
  # [[ $COMP_CWORD -eq 2 ] && COMPREPLY=($(compgen -W '{a..z} {A..Z} {0..9}' -o nospace -- "${cur}"))
  # [[ $COMP_CWORD -eq 3 ] && COMPREPLY=($(compgen -W '$(_filedir)' -o filenames -o dirnames -- "${cur}"))
  # [[ $COMP_CWORD -gt 3 ] && COMPREPLY=($(compgen -W '' -- "${cur}"))
  #prev=""
  #compopt -o nospace
  $split && return
} &&
  # - - - - - - - - - - - - - - - - - - - - - - - - -
  # enable completions
  complete -F _hakmgr hakmgr
