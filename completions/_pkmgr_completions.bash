#!/usr/bin/env bash
# - - - - - - - - - - - - - - - - - - - - - - - - -
##@Version           :  202611221110-git
# @Author            :  Jason Hempstead
# @Contact           :  jason@casjaysdev.pro
# @License           :  WTFPL
# @ReadME            :  pkmgr --help
# @Copyright         :  Copyright: (c) 2021 Jason Hempstead, Casjays Developments
# @Created           :  Thursday, Aug 12, 2021 19:03 EDT
# @File              :  pkmgr
# @Description       :  Manage system packages
# @TODO              :  Add more intelligent package name caching
# @Other             :  Enhanced with package name completions and BSD support
# @Resource          :
# - - - - - - - - - - - - - - - - - - - - - - - - -'
_pkmgr() {
  ___findcmd() { find -L "${1:-$CONFDIR/}" -maxdepth ${3:-3} -type ${2:-f} 2>/dev/null | sed 's#'${1:-$CONFDIR}'##g' | grep '^' || return 1; }
  # Get available packages (cached for performance)
  __get_available_packages() {
    local cache_file="${XDG_CACHE_HOME:-$HOME/.cache}/pkmgr/completion_pkg_cache"
    mkdir -p "${cache_file%/*}" 2>/dev/null
    local cache_age=3600 # 1 hour cache
    if [[ -f "$cache_file" ]] && [[ $(($(date +%s) - $(stat -c %Y "$cache_file" 2>/dev/null || stat -f %m "$cache_file" 2>/dev/null || echo 0))) -lt $cache_age ]]; then
      cat "$cache_file"
    else
      case "$(uname -s)" in
      Linux)
        if command -v apt-cache &>/dev/null; then
          apt-cache pkgnames 2>/dev/null | head -1000 | tee "$cache_file"
        elif command -v pacman &>/dev/null; then
          # Include AUR packages if --enable-aur is set and an AUR helper exists
          if [[ "$enable_aur" == "true" ]] && command -v paru &>/dev/null; then
            paru -Slq 2>/dev/null | head -1000 | tee "$cache_file"
          elif [[ "$enable_aur" == "true" ]] && command -v yay &>/dev/null; then
            yay -Slq 2>/dev/null | head -1000 | tee "$cache_file"
          else
            pacman -Slq 2>/dev/null | head -1000 | tee "$cache_file"
          fi
        elif command -v dnf &>/dev/null; then
          dnf list available 2>/dev/null | awk '{print $1}' | sed 's/\..*$//' | head -1000 | tee "$cache_file"
        elif command -v yum &>/dev/null; then
          yum list available 2>/dev/null | awk '{print $1}' | sed 's/\..*$//' | head -1000 | tee "$cache_file"
        elif command -v apk &>/dev/null; then
          apk search 2>/dev/null | sed 's/-[0-9].*$//' | head -1000 | tee "$cache_file"
        elif command -v xbps-query &>/dev/null; then
          xbps-query -Rs '' 2>/dev/null | awk '{print $2}' | head -1000 | tee "$cache_file"
        elif command -v zypper &>/dev/null; then
          zypper search -t package 2>/dev/null | tail -n +6 | awk -F'|' '{print $2}' | tr -d ' ' | head -1000 | tee "$cache_file"
        elif command -v emerge &>/dev/null; then
          emerge --search '' 2>/dev/null | grep -E '^\*' | sed 's/^\* *//' | head -1000 | tee "$cache_file"
        fi
        ;;
      FreeBSD | DragonFly)
        pkg search -q '.*' 2>/dev/null | head -1000 | tee "$cache_file"
        ;;
      OpenBSD)
        pkg_info -q 2>/dev/null | head -1000 | tee "$cache_file"
        ;;
      NetBSD)
        if command -v pkgin &>/dev/null; then
          pkgin avail 2>/dev/null | awk '{print $1}' | head -1000 | tee "$cache_file"
        else
          pkg_info -E '*' 2>/dev/null | head -1000 | tee "$cache_file"
        fi
        ;;
      Darwin)
        brew search 2>/dev/null | head -1000 | tee "$cache_file"
        ;;
      esac
    fi
  }
  # Get installed packages  
  __get_installed_packages() {
    case "$(uname -s)" in
    Linux)
      if command -v dpkg &>/dev/null; then
        dpkg -l | grep '^ii' | awk '{print $2}' | sed 's/:.*$//'
      elif command -v pacman &>/dev/null; then
        pacman -Q | awk '{print $1}'
      elif command -v rpm &>/dev/null; then
        rpm -qa --qf '%{name}\n'
      elif command -v apk &>/dev/null; then
        apk info -q
      elif command -v xbps-query &>/dev/null; then
        xbps-query -l | awk '{print $2}' | sed 's/-[0-9].*//'
      elif command -v emerge &>/dev/null; then
        qlist -IC
      fi
      ;;
    FreeBSD | DragonFly)
      pkg query '%n'
      ;;
    OpenBSD)
      pkg_info -q
      ;;
    NetBSD)
      if command -v pkgin &>/dev/null; then
        pkgin list | awk '{print $1}'
      else
        pkg_info -e '*'
      fi
      ;;
    Darwin)
      brew list --formula
      ;;
    esac 2>/dev/null
  }
  # Installed packages for a language package manager, used when completing "<lang> remove"
  ___lang_installed_packages() {
    case "$1" in
    pip | python) command -v pip &>/dev/null && pip list 2>/dev/null | tail -n +3 | awk '{print $1}' ;;
    gem | ruby) command -v gem &>/dev/null && gem list --local --no-versions 2>/dev/null ;;
    npm | node) command -v npm &>/dev/null && npm list -g --depth=0 2>/dev/null | grep -E '├──|└──' | sed 's/.*── //;s/@.*//' ;;
    lua) command -v luarocks &>/dev/null && luarocks list --porcelain 2>/dev/null | awk '{print $1}' | sort -u ;;
    esac
  }
  local CASJAYSDEVDIR="${CASJAYSDEVDIR:-/usr/local/share/CasjaysDev/scripts}"
  local cur prev words cword opts split
  local cur="${COMP_WORDS[$COMP_CWORD]}"
  local prev="${COMP_WORDS[$COMP_CWORD - 1]}"
  local CONFFILE="settings.conf"
  local CONFDIR="$HOME/.config/myscripts/pkmgr"
  local SEARCHDIR="${CONFDIR:-$HOME/.config/myscripts/pkmgr}"
  #local SEARCHCMD="$(___findcmd "$SEARCHDIR/" "d" "1" | sort -u)"
  local SHOW_COMP_OPTS=""
  local FILEDIR=""
  local OPTS=""
  local SHORTOPTS="-f"
  local LONGOPTS="--completions --config --debug --dir --help --options --no-color --version --silent "
  local LONGOPTS+="--force --enable-aur --enable-log"
  [[ " $LONGOPTS " == *" --color "* ]] || LONGOPTS+=" --color"
  [[ " $LONGOPTS " == *" --no-color "* ]] || LONGOPTS+=" --no-color"
  [[ " $LONGOPTS " == *" --raw "* ]] || LONGOPTS+=" --raw"
  local ARRAY="search install remove reinstall upgrade update clean makecache list available check silent cpan perl pip python gem ruby npm node go lua "
  local ARRAY+="dotfiles curl script keys cron aliases required init export import info bin version"
  local LIST=""

  _init_completion || return

  if [[ "$SHOW_COMP_OPTS" != "" ]]; then
    local SHOW_COMP_OPTS_SEP="${SHOW_COMP_OPTS//,/ }"
    compopt -o $SHOW_COMP_OPTS_SEP
  fi

  # Find the command by skipping flags and the values of flags that take one, so flags may come before or after it
  local enable_aur=false word="" skip="" subcmd="" subarg="" subpos=0 index=0
  for ((index = 1; index < cword; index++)); do
    word="${words[index]}"
    if [[ -n "$skip" ]]; then
      skip=""
      continue
    fi
    case "$word" in
    --dir | --color | --completions) skip="yes" ;;
    --enable-aur) enable_aur=true ;;
    -*) ;;
    *)
      if [[ -z "$subcmd" ]]; then
        subcmd="$word"
      else
        [[ $subpos -eq 0 ]] && subarg="$word"
        subpos=$((subpos + 1))
      fi
      ;;
    esac
  done

  # Flag values come first, wherever the flag sits on the line
  case "$prev" in
  --dir)
    _filedir -d
    return
    ;;
  --color)
    COMPREPLY=($(compgen -W 'auto yes no' -- "${cur}"))
    return
    ;;
  --completions)
    COMPREPLY=($(compgen -W 'short long array list' -- "${cur}"))
    return
    ;;
  esac

  if [[ "$subcmd" == "aliases" && ${cur} == --* ]]; then
    COMPREPLY=($(compgen -W '--save' -- "${cur}"))
    return
  elif [[ ${cur} == --* ]]; then
    COMPREPLY=($(compgen -W '${LONGOPTS}' -- "${cur}"))
    return
  elif [[ ${cur} == -* ]]; then
    COMPREPLY=($(compgen -W '${SHORTOPTS}' -- "${cur}"))
    return
  fi

  local packages=""
  case "$subcmd" in
  "")
    COMPREPLY=($(compgen -W '${ARRAY}' -- "${cur}"))
    ;;
  install)
    packages="$(__get_available_packages)"
    if [[ $subpos -eq 0 ]]; then
      COMPREPLY=($(compgen -W "fix ${packages}" -- "${cur}"))
    else
      COMPREPLY=($(compgen -W "${packages}" -- "${cur}"))
    fi
    ;;
  search)
    packages="$(__get_available_packages)"
    COMPREPLY=($(compgen -W "${packages}" -- "${cur}"))
    ;;
  remove | reinstall | check)
    packages="$(__get_installed_packages)"
    COMPREPLY=($(compgen -W "${packages}" -- "${cur}"))
    ;;
  list | import | script)
    _filedir
    ;;
  keys)
    [[ $subpos -eq 0 ]] && COMPREPLY=($(compgen -W 'broken remove init update reinstall wtf' -- "${cur}"))
    ;;
  cron)
    [[ $subpos -eq 0 ]] && COMPREPLY=($(compgen -W 'add remove run' -- "${cur}"))
    ;;
  silent)
    if [[ $subpos -eq 0 ]]; then
      COMPREPLY=($(compgen -W 'install remove upgrade' -- "${cur}"))
    elif [[ "$subarg" == "install" ]]; then
      packages="$(__get_available_packages)"
      COMPREPLY=($(compgen -W "${packages}" -- "${cur}"))
    elif [[ "$subarg" == "remove" ]]; then
      packages="$(__get_installed_packages)"
      COMPREPLY=($(compgen -W "${packages}" -- "${cur}"))
    fi
    ;;
  cpan | perl | pip | python | gem | ruby | npm | node | lua | go)
    if [[ $subpos -eq 0 ]]; then
      COMPREPLY=($(compgen -W 'install remove check' -- "${cur}"))
    elif [[ "$subarg" == "remove" ]]; then
      packages="$(___lang_installed_packages "$subcmd")"
      COMPREPLY=($(compgen -W "${packages}" -- "${cur}"))
    fi
    ;;
  esac
  $split && return
} &&
  # - - - - - - - - - - - - - - - - - - - - - - - - -
  # enable completions
  complete -F _pkmgr pkmgr
