# shellcheck shell=bash
# IM Termux Pro - core helpers.
# Sourced by init.sh (bash or zsh) and by bin/im (bash).
# Keep this file free of bash-only or zsh-only syntax.

: "${IM_HOME:=$HOME/.im-termux-pro}"
: "${IM_CONF_DIR:=${XDG_CONFIG_HOME:-$HOME/.config}/im-termux-pro}"
: "${IM_CACHE_DIR:=${XDG_CACHE_HOME:-$HOME/.cache}/im-termux-pro}"
: "${IM_DATA_DIR:=${XDG_DATA_HOME:-$HOME/.local/share}/im-termux-pro}"
: "${IM_SD:=/storage/emulated/0}"

IM_CONFIG_FILE="$IM_CONF_DIR/config"
IM_CMD_FILE="$IM_CONF_DIR/commands.txt"

IM_NAME="IM Termux Pro"
IM_DEVELOPER="IM AL IMRAN S"
IM_SITE="https://imalimrans.pages.dev"
IM_PROJECT_SITE="https://imalimrans.pages.dev/im-termux-pro"
IM_GITHUB_PROFILE="https://github.com/IMALIMRANS"
IM_REPO_URL="https://github.com/IMALIMRANS/im-termux-pro"
IM_RAW_URL="https://raw.githubusercontent.com/IMALIMRANS/im-termux-pro/main"
IM_TARBALL_URL="https://github.com/IMALIMRANS/im-termux-pro/archive/refs/heads/main.tar.gz"
IM_YOUTUBE="https://youtube.com/@imalimrans"

IM_VERSION="0.0.0"
[ -r "$IM_HOME/VERSION" ] && read -r IM_VERSION < "$IM_HOME/VERSION"

IM_ESC=$'\033'
IM_C_RST="${IM_ESC}[0m"
IM_C_BOLD="${IM_ESC}[1m"

im_have() { command -v "$1" >/dev/null 2>&1; }

im_is_termux() { [ -n "${TERMUX_VERSION-}" ] || [ -d /data/data/com.termux/files/usr ]; }

# ---------------------------------------------------------------- key=value
# Safe parser: only KEY=value lines, KEY must be [A-Z][A-Z0-9_]*, never executed.
# usage: im_kv_load FILE PREFIX   (KEY ends up in ${PREFIX}KEY)
im_kv_load() {
  local f=$1 pre=$2 line k v
  [ -r "$f" ] || return 0
  while IFS= read -r line || [ -n "$line" ]; do
    case $line in ''|'#'*) continue ;; esac
    case $line in *=*) ;; *) continue ;; esac
    k=${line%%=*}
    v=${line#*=}
    k=${k//[[:space:]]/}
    case $k in ''|[!A-Z]*|*[!A-Z0-9_]*) continue ;; esac
    v=${v#"${v%%[![:space:]]*}"}
    v=${v%"${v##*[![:space:]]}"}
    case $v in
      \"*\") v=${v#\"}; v=${v%\"} ;;
      \'*\') v=${v#\'}; v=${v%\'} ;;
    esac
    eval "${pre}${k}=\$v"
  done < "$f"
}

# ------------------------------------------------------------------- config
im_cfg_load() {
  im_kv_load "$IM_HOME/defaults/config.default" IM_CFG_
  im_kv_load "$IM_CONFIG_FILE" IM_CFG_
}

im_cfg_get() {
  case $1 in ''|*[!A-Z0-9_]*) return 1 ;; esac
  eval "printf '%s' \"\${IM_CFG_$1-}\""
}

# usage: im_cfg_set KEY VALUE
im_cfg_set() {
  local key=$1 val=$2 tmp line found=0
  case $key in ''|[!A-Z]*|*[!A-Z0-9_]*) return 1 ;; esac
  case $val in *$'\n'*) return 1 ;; esac
  mkdir -p "$IM_CONF_DIR" || return 1
  tmp="$IM_CONFIG_FILE.tmp.$$"
  : > "$tmp" || return 1
  if [ -f "$IM_CONFIG_FILE" ]; then
    while IFS= read -r line || [ -n "$line" ]; do
      case $line in
        "$key="*|"$key ="*)
          if [ "$found" = 0 ]; then printf '%s=%s\n' "$key" "$val" >> "$tmp"; found=1; fi
          continue ;;
      esac
      printf '%s\n' "$line" >> "$tmp"
    done < "$IM_CONFIG_FILE"
  fi
  [ "$found" = 1 ] || printf '%s=%s\n' "$key" "$val" >> "$tmp"
  mv -f "$tmp" "$IM_CONFIG_FILE" || return 1
  eval "IM_CFG_${key}=\$val"
}

# ------------------------------------------------------------------- themes
im_theme_file() {
  case $1 in ''|*[!A-Za-z0-9_-]*) return 1 ;; esac
  if [ -f "$IM_CONF_DIR/themes/$1.theme" ]; then
    IM_THEME_FILE="$IM_CONF_DIR/themes/$1.theme"
  elif [ -f "$IM_HOME/themes/$1.theme" ]; then
    IM_THEME_FILE="$IM_HOME/themes/$1.theme"
  else
    return 1
  fi
}

im_theme_load() {
  local name=${1:-neon} k v
  im_theme_file "$name" || { name=neon; im_theme_file neon || IM_THEME_FILE=; }
  IM_T_NAME=$name
  IM_T_GRAD='51 45 39 33 99 135 171'
  IM_T_BORDER=39; IM_T_LABEL=81; IM_T_VALUE=255; IM_T_ACCENT=213
  IM_T_OK=84; IM_T_WARN=221; IM_T_ERR=203; IM_T_DIM=244
  IM_T_USER=213; IM_T_PATH=117; IM_T_GIT=141; IM_T_ARROWS='221 117 213'
  [ -n "${IM_THEME_FILE-}" ] && im_kv_load "$IM_THEME_FILE" IM_
  IM_T_NAME=$name
  for k in BORDER LABEL VALUE ACCENT OK WARN ERR DIM USER PATH GIT; do
    eval "v=\$IM_T_$k"
    case $v in ''|*[!0-9]*) v=250 ;; esac
    eval "IM_C_$k=\"\${IM_ESC}[38;5;\${v}m\""
  done
}

# ----------------------------------------------------------------------- UI
im_ok()   { printf '%s[+]%s %s\n' "$IM_C_OK" "$IM_C_RST" "$*"; }
im_info() { printf '%s[*]%s %s\n' "$IM_C_LABEL" "$IM_C_RST" "$*"; }
im_warn() { printf '%s[!]%s %s\n' "$IM_C_WARN" "$IM_C_RST" "$*"; }
im_err()  { printf '%s[x]%s %s\n' "$IM_C_ERR" "$IM_C_RST" "$*" >&2; }

# sets IM_W to the terminal width
im_cols() {
  IM_W=${COLUMNS:-}
  case $IM_W in ''|*[!0-9]*) IM_W=$(tput cols 2>/dev/null) ;; esac
  case $IM_W in ''|*[!0-9]*) IM_W=80 ;; esac
  [ "$IM_W" -lt 20 ] && IM_W=20
  return 0
}

# usage: im_bar PERCENT WIDTH   -> sets IM_BAR
im_bar() {
  local p=$1 w=$2 f i=0 s='' e='' col
  case $p in ''|*[!0-9]*) p=0 ;; esac
  [ "$p" -gt 100 ] && p=100
  f=$(( p * w / 100 ))
  while [ "$i" -lt "$f" ]; do s="$s█"; i=$((i+1)); done
  while [ "$i" -lt "$w" ]; do e="$e░"; i=$((i+1)); done
  if [ "$p" -ge 85 ]; then col=$IM_C_ERR
  elif [ "$p" -ge 60 ]; then col=$IM_C_WARN
  else col=$IM_C_OK; fi
  IM_BAR="${col}${s}${IM_C_DIM}${e}${IM_C_RST}"
}

# usage: im_hr KILOBYTES  -> sets IM_HR ("5.1G", "300.0M")
im_hr() {
  local kb=$1 v
  case $kb in ''|*[!0-9]*) kb=0 ;; esac
  if [ "$kb" -ge 1048576 ]; then
    v=$(( kb * 10 / 1048576 )); IM_HR="$((v/10)).$((v%10))G"
  elif [ "$kb" -ge 1024 ]; then
    v=$(( kb * 10 / 1024 )); IM_HR="$((v/10)).$((v%10))M"
  else
    IM_HR="${kb}K"
  fi
}

# yes/no question; reads from the terminal even when stdin is a pipe.
# usage: im_confirm "Question?" [y|n]   (default answer)
im_confirm() {
  local q=$1 def=${2:-n} ans hint='[y/N]'
  [ "$def" = y ] && hint='[Y/n]'
  if ! { : < /dev/tty; } 2>/dev/null; then [ "$def" = y ]; return; fi
  printf '%s[?]%s %s %s ' "$IM_C_ACCENT" "$IM_C_RST" "$q" "$hint" > /dev/tty
  IFS= read -r ans < /dev/tty || ans=
  [ -z "$ans" ] && ans=$def
  case $ans in y|Y|yes|YES|Yes) return 0 ;; *) return 1 ;; esac
}

# ask for text with a default. usage: im_ask "Prompt" default  -> sets IM_ANSWER
im_ask() {
  local q=$1 def=$2
  IM_ANSWER=
  if { : < /dev/tty; } 2>/dev/null; then
    printf '%s[?]%s %s %s[%s]%s: ' "$IM_C_ACCENT" "$IM_C_RST" "$q" "$IM_C_DIM" "$def" "$IM_C_RST" > /dev/tty
    IFS= read -r IM_ANSWER < /dev/tty || IM_ANSWER=
  fi
  [ -z "$IM_ANSWER" ] && IM_ANSWER=$def
  return 0
}

# Open files in the editor chosen by EDITOR_CMD.
#   im (default) = IM Edit, the built-in editor (needs python);  nano / micro / vim = that program.
im_edit() {
  local ed=${IM_CFG_EDITOR_CMD:-im} py=
  case $ed in
    im|imedit)
      if im_have python3; then py=python3; elif im_have python; then py=python; fi
      if [ -n "$py" ] && [ -f "$IM_HOME/lib/editor/imedit.py" ]; then
        IM_ED_TAB=${IM_CFG_EDITOR_TABSIZE:-4} IM_ED_NUMS=${IM_CFG_EDITOR_NUMS:-auto} \
        IM_ED_SAVEEXIT=${IM_CFG_EDITOR_SAVE_EXIT:-on} IM_ED_AUTOINDENT=${IM_CFG_EDITOR_AUTOINDENT:-on} \
        IM_ED_HL=${IM_CFG_EDITOR_HIGHLIGHT:-on} IM_ED_MOUSE=${IM_CFG_EDITOR_MOUSE:-on} \
        IM_ED_BORDER=${IM_T_BORDER:-39} IM_ED_ACCENT=${IM_T_ACCENT:-213} \
        IM_ED_RECOVER="$IM_CACHE_DIR/recover" \
          command "$py" "$IM_HOME/lib/editor/imedit.py" "$@"
        return
      fi
      im_warn "IM Edit needs Python:  pkg install python   (opening nano for now)"
      ed=nano ;;
  esac
  im_have "$ed" || ed=nano
  im_have "$ed" || { im_err "No editor found. Install one:  pkg install python"; return 1; }
  command "$ed" "$@"
}

# Any known name (IM short, IM full or Termux original) -> id in _IM_CANON.
# Used so that  mk=make / make=mkdir / cp=copy / copy=cp  in commands.txt work.
_im_canon() {
  _IM_CANON=
  case $1 in
    mk|make|mkdir|touch) _IM_CANON=mk ;;
    cp|copy) _IM_CANON=cp ;;
    mv|move) _IM_CANON=mv ;;
    rm|remove) _IM_CANON=rm ;;
    pwd|where) _IM_CANON=pwd ;;
    ls|list) _IM_CANON=ls ;;
    la|ll|tree|mkcd|bk|sz|op|get|up|help|cls) _IM_CANON=$1 ;;
    cd|goto) _IM_CANON=cd ;;
    cat|read) _IM_CANON=cat ;;
    ed|edit|nano) _IM_CANON=ed ;;
    fd|find) _IM_CANON=fd ;;
    gp|search|grep) _IM_CANON=gp ;;
    zip|compress) _IM_CANON=zip ;;
    uz|extract|unzip) _IM_CANON=uz ;;
    py|python) _IM_CANON=py ;;
    pkg|package) _IM_CANON=pkg ;;
    gt|git) _IM_CANON=gt ;;
    clearscreen|clear) _IM_CANON=cls ;;
    his|history) _IM_CANON=his ;;
    backup) _IM_CANON=bk ;;
    size) _IM_CANON=sz ;;
    open) _IM_CANON=op ;;
    download) _IM_CANON=get ;;
    trash|mark|myip|calc|note|clean|wake|batt|cb) _IM_CANON=$1 ;;
    j|jump) _IM_CANON=jump ;;
    wx|weather) _IM_CANON=wx ;;
    clip) _IM_CANON=cb ;;
  esac
  [ -n "$_IM_CANON" ]
}

# bootstrap: config + theme (callers may re-run after changing settings)
im_boot() {
  im_cfg_load
  im_theme_load "${IM_CFG_THEME:-neon}"
}
