# shellcheck shell=bash
# IM Termux Pro - startup banner and system panel (bash + zsh compatible).

# Eight colour palettes for the banner (7 colours each, top to bottom).
_im_palette() {
  case $1 in
    0) IM_PAL='196 208 226 46 51 21 129' ;;
    1) IM_PAL='196 202 208 214 220 226 231' ;;
    2) IM_PAL='159 123 87 51 45 39 33' ;;
    3) IM_PAL='201 207 213 177 141 105 69' ;;
    4) IM_PAL='22 28 34 40 46 82 118' ;;
    5) IM_PAL='226 220 214 208 203 198 165' ;;
    6) IM_PAL='213 219 225 159 123 87 51' ;;
    *) IM_PAL='220 214 178 112 78 44 38' ;;
  esac
}

# BANNER_COLOR=random (new palette every time) | cycle (next palette) | theme
_im_pick_grad() {
  local f="$IM_CACHE_DIR/banner.idx" last=-1 n
  if [ "$IM_CFG_BANNER_COLOR" = theme ]; then IM_GRAD=$IM_T_GRAD; return 0; fi
  [ -r "$f" ] && read -r last < "$f"
  case $last in ''|*[!0-9]*) last=-1 ;; esac
  if [ "$IM_CFG_BANNER_COLOR" = cycle ]; then
    n=$(( (last + 1) % 8 ))
  else
    n=$(( RANDOM % 8 ))
    [ "$n" = "$last" ] && n=$(( (n + 1 + RANDOM % 7) % 8 ))
  fi
  mkdir -p "$IM_CACHE_DIR" 2>/dev/null
  printf '%s\n' "$n" > "$f" 2>/dev/null
  _im_palette "$n"
  IM_GRAD=$IM_PAL
}

# Gradient figlet banner. Tries the wide font first, then smaller ones, so the
# art never overflows a narrow phone screen. Returns 1 when nothing fits.
im_banner_art() {
  local text=$IM_CFG_BANNER out='' font max=0 line pad=0 w
  im_have figlet || return 1
  case $text in -*) text=" $text" ;; esac
  im_cols
  w=$(( IM_W - 2 ))
  for font in ASCII-Shadow small standard; do
    if [ "$font" = ASCII-Shadow ]; then
      out=$(figlet -d "$IM_HOME/assets/figlet" -f ASCII-Shadow -w 400 "$text" 2>/dev/null) || { out=; continue; }
    else
      out=$(figlet -f "$font" -w 400 "$text" 2>/dev/null) || { out=; continue; }
    fi
    [ -n "$out" ] || continue
    max=0
    while IFS= read -r line; do
      [ "${#line}" -gt "$max" ] && max=${#line}
    done <<<"$out"
    [ "$max" -le "$w" ] && break
    out=
  done
  [ -n "$out" ] || return 1
  _im_pick_grad
  [ "$IM_CFG_BANNER_ALIGN" = center ] && pad=$(( (IM_W - max) / 2 ))
  printf '%s\n' "$out" | awk -v grad="$IM_GRAD" -v pad="$pad" '
    BEGIN { n = split(grad, g, " "); sp = ""; for (i = 0; i < pad; i++) sp = sp " " }
    { printf "%s\033[38;5;%sm%s\033[0m\n", sp, g[(NR - 1) % n + 1], $0 }'
}

# Plain fallback when figlet is missing or the text is too wide.
im_banner_plain() {
  _im_pick_grad
  IM_C_BORDER="${IM_ESC}[38;5;${IM_GRAD%% *}m"
  printf '\n  %s✦%s %s%s%s %s✦%s\n' "$IM_C_ACCENT" "$IM_C_RST" "$IM_C_BOLD$IM_C_BORDER" "$IM_CFG_BANNER" "$IM_C_RST" "$IM_C_ACCENT" "$IM_C_RST"
}

# one row of the info panel: label, value
_im_row() {
  local max=$(( IM_W - 14 )) v=$2
  [ "${#v}" -gt "$max" ] && v="${v:0:$(( max - 1 ))}…"
  printf ' %s%s%s %s%-8s%s %s%s%s\n' "$IM_C_BORDER" "$_IM_EDGE" "$IM_C_RST" "$IM_C_LABEL" "$1" "$IM_C_RST" "$IM_C_VALUE" "$v" "$IM_C_RST"
}

# one row with a usage bar
_im_row_bar() { # label pct used total
  local bw=10
  [ "$IM_W" -lt 42 ] && bw=6
  im_bar "$2" "$bw"
  printf ' %s%s%s %s%-8s%s %s %s%3s%%%s  %s%s/%s%s\n' "$IM_C_BORDER" "$_IM_EDGE" "$IM_C_RST" "$IM_C_LABEL" "$1" "$IM_C_RST" "$IM_BAR" "$IM_C_VALUE" "$2" "$IM_C_RST" "$IM_C_DIM" "$3" "$4" "$IM_C_RST"
}

_im_uptime() {
  local s _x d h m
  IM_UPTIME=
  if [ -r /proc/uptime ]; then
    read -r s _x < /proc/uptime
    s=${s%.*}
  else
    # some Android versions hide /proc/uptime: fall back to the uptime tool
    s=$(command uptime -p 2>/dev/null)
    s=${s#up }
    [ -n "$s" ] && { IM_UPTIME=$s; return 0; }
    return 1
  fi
  case $s in ''|*[!0-9]*) return 1 ;; esac
  d=$(( s / 86400 )); h=$(( s % 86400 / 3600 )); m=$(( s % 3600 / 60 ))
  if [ "$d" -gt 0 ]; then IM_UPTIME="${d}d ${h}h ${m}m"
  elif [ "$h" -gt 0 ]; then IM_UPTIME="${h}h ${m}m"
  else IM_UPTIME="${m}m"; fi
}

# battery from sysfs (fast); sets IM_BATT_PCT / IM_BATT_STATE
_im_battery() {
  local d=/sys/class/power_supply/battery
  IM_BATT_PCT= IM_BATT_STATE=
  if [ -r "$d/capacity" ]; then
    read -r IM_BATT_PCT < "$d/capacity"
    [ -r "$d/status" ] && read -r IM_BATT_STATE < "$d/status"
  fi
  case $IM_BATT_PCT in ''|*[!0-9]*) IM_BATT_PCT=; return 1 ;; esac
}

_im_edge() { if [ "$_IM_LAST" = "$1" ]; then _IM_EDGE='╰'; else _IM_EDGE='│'; fi; }

im_info_panel() {
  local stamp hour rest greet who sb=0 su=0
  im_cols
  stamp=$(date '+%H|%a, %d %b' 2>/dev/null)
  hour=${stamp%%|*}; rest=${stamp#*|}
  hour=${hour#0}; [ -z "$hour" ] && hour=0
  case $hour in
    [0-4]) greet="Good night" ;;
    [5-9]|1[01]) greet="Good morning" ;;
    1[2-6]) greet="Good afternoon" ;;
    *) greet="Good evening" ;;
  esac
  who=${IM_CFG_NAME:-$IM_CFG_NICK}
  _IM_LAST=storage
  if [ "$IM_CFG_SHOW_BATTERY" = on ] && _im_battery; then sb=1; _IM_LAST=battery; fi
  if [ "$IM_CFG_SHOW_UPTIME" = on ] && _im_uptime; then su=1; _IM_LAST=uptime; fi
  printf ' %s╭─%s %s%s, %s%s %s· %s%s\n' "$IM_C_BORDER" "$IM_C_RST" "$IM_C_BOLD$IM_C_ACCENT" "$greet" "$who" "$IM_C_RST" "$IM_C_DIM" "$rest" "$IM_C_RST"
  _IM_EDGE='│'
  _im_row "Device"  "$IM_SI_MODEL"
  _im_row "Android" "$IM_SI_ANDROID"
  _im_row "CPU"     "$IM_SI_CPU"
  _im_row_bar "RAM" "$IM_SI_RAM_PCT" "$IM_SI_RAM_USED" "$IM_SI_RAM_TOTAL"
  _im_edge storage; _im_row_bar "Storage" "$IM_SI_DISK_PCT" "$IM_SI_DISK_USED" "$IM_SI_DISK_TOTAL"
  if [ "$sb" = 1 ]; then _im_edge battery; _im_row "Battery" "${IM_BATT_PCT}%  ${IM_BATT_STATE}"; fi
  if [ "$su" = 1 ]; then _im_edge uptime; _im_row "Uptime" "$IM_UPTIME"; fi
}

# a short, useful hint (TIPS=on)
_im_tip() {
  local t
  case $(( RANDOM % 12 )) in
    0) t='cd dl  ->  Download      cd sd  ->  internal storage' ;;
    1) t='mk app/src/main.py  creates folders and the file' ;;
    2) t='mark work  then  j work  jumps back to any folder' ;;
    3) t='fd *.txt  finds files      gp word  searches text' ;;
    4) t='py s 8000  starts a web server, py stop stops it' ;;
    5) t='im cmd  lets you create your own short commands' ;;
    6) t='wake on  keeps Termux alive during long jobs' ;;
    7) t='im theme  switches the colour theme' ;;
    8) t='calc 12*7+3  is a quick calculator' ;;
    9) t='wx dhaka  shows the weather' ;;
    10) t='clean  frees cache and package leftovers' ;;
    *) t='up s  updates IM Termux Pro from GitHub' ;;
  esac
  printf ' %s tip%s  %s%s%s\n' "$IM_C_ACCENT" "$IM_C_RST" "$IM_C_DIM" "$t" "$IM_C_RST"
}

# Everything shown when a new shell opens.
im_banner_show() {
  im_cols
  [ "$IM_CFG_CLEAR_ON_START" = on ] && printf '\033[H\033[2J\033[3J'
  if [ "$IM_CFG_SHOW_BANNER" = on ]; then
    im_banner_art || im_banner_plain
    printf '\n'
  fi
  if [ "$IM_CFG_SHOW_INFO" = on ]; then
    im_si_static
    im_si_dynamic
    im_info_panel
  fi
  if [ "$IM_CFG_TIPS" = on ]; then _im_tip; fi
  _im_update_notice
}

# UPDATE_CHECK=on : refresh in the background once a day, show a one-line notice
_im_update_notice() {
  local f="$IM_CACHE_DIR/latest.version" rv top
  [ "$IM_CFG_UPDATE_CHECK" = on ] || return 0
  if [ -z "$(find "$f" -mmin -1440 2>/dev/null)" ]; then
    ( command im update check >/dev/null 2>&1 & )
  fi
  [ -r "$f" ] || return 0
  read -r rv < "$f"
  case $rv in ''|*[!0-9.]*) return 0 ;; esac
  [ "$rv" = "$IM_VERSION" ] && return 0
  top=$(printf '%s\n%s\n' "$IM_VERSION" "$rv" | sort -V | tail -n 1)
  [ "$top" = "$rv" ] && printf ' %s update%s  v%s is available - run  %sup s%s\n' "$IM_C_ACCENT" "$IM_C_RST" "$rv" "$IM_C_VALUE" "$IM_C_RST"
}
