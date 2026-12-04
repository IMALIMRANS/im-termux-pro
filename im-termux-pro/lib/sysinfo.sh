# shellcheck shell=bash
# IM Termux Pro - device information (bash + zsh compatible).
# Static facts (model, Android, CPU) are cached; RAM and storage are read live.

_im_cap() {
  local s=$1 first rest
  first=$(printf '%s' "${s:0:1}" | tr '[:lower:]' '[:upper:]')
  rest=${s:1}
  printf '%s%s' "$first" "$rest"
}

# Re-detect static device facts and write the cache file.
im_si_refresh_static() {
  local f="$IM_CACHE_DIR/static.info" man mod name dev lm lmod soc hw cores arch rel sdk andr
  mkdir -p "$IM_CACHE_DIR" || return 1

  man=$(getprop ro.product.manufacturer 2>/dev/null)
  mod=$(getprop ro.product.model 2>/dev/null)
  name=$(getprop ro.product.marketname 2>/dev/null)
  [ -n "$name" ] && mod=$name
  if [ -z "$mod" ]; then
    dev=$(uname -n 2>/dev/null)
  else
    lm=$(printf '%s' "$man" | tr '[:upper:]' '[:lower:]')
    lmod=$(printf '%s' "$mod" | tr '[:upper:]' '[:lower:]')
    case $lmod in
      "$lm"*) dev=$mod ;;
      *) dev="$(_im_cap "$man") $mod" ;;
    esac
  fi

  rel=$(getprop ro.build.version.release 2>/dev/null)
  sdk=$(getprop ro.build.version.sdk 2>/dev/null)
  if [ -n "$rel" ]; then andr="Android $rel"; [ -n "$sdk" ] && andr="$andr (API $sdk)"
  else andr="$(uname -o 2>/dev/null) $(uname -r 2>/dev/null)"; fi

  soc="$(getprop ro.soc.manufacturer 2>/dev/null) $(getprop ro.soc.model 2>/dev/null)"
  soc=${soc#"${soc%%[![:space:]]*}"}; soc=${soc%"${soc##*[![:space:]]}"}
  [ -z "$soc" ] && soc=$(awk -F: '/^Hardware/{sub(/^[ \t]+/,"",$2);print $2;exit}' /proc/cpuinfo 2>/dev/null)
  [ -z "$soc" ] && soc=$(getprop ro.board.platform 2>/dev/null)
  [ -z "$soc" ] && soc=$(awk -F: '/^model name/{sub(/^[ \t]+/,"",$2);print $2;exit}' /proc/cpuinfo 2>/dev/null)
  [ -z "$soc" ] && soc="Unknown CPU"
  cores=$(nproc 2>/dev/null)
  [ -z "$cores" ] && cores=$(grep -c '^processor' /proc/cpuinfo 2>/dev/null)
  arch=$(uname -m 2>/dev/null)

  {
    printf 'MODEL=%s\n' "$dev"
    printf 'ANDROID=%s\n' "$andr"
    printf 'CPU=%s\n' "$soc · ${cores:-?} cores · ${arch:-?}"
  } > "$f"
}

# Load static facts (detect them first if the cache is missing).
im_si_static() {
  local f="$IM_CACHE_DIR/static.info"
  [ -s "$f" ] || im_si_refresh_static
  IM_SI_MODEL= IM_SI_ANDROID= IM_SI_CPU=
  im_kv_load "$f" IM_SI_
}

# Read live RAM and storage numbers.
im_si_dynamic() {
  local k v _x t=0 a=0 used dpath line fs total u rest
  IM_SI_RAM_PCT=0 IM_SI_RAM_USED=? IM_SI_RAM_TOTAL=?
  IM_SI_DISK_PCT=0 IM_SI_DISK_USED=? IM_SI_DISK_TOTAL=?

  if [ -r /proc/meminfo ]; then
    while IFS=' ' read -r k v _x; do
      case $k in
        MemTotal:) t=$v ;;
        MemAvailable:) a=$v; break ;;
      esac
    done < /proc/meminfo
  fi
  if [ "$t" -gt 0 ] 2>/dev/null; then
    used=$(( t - a ))
    IM_SI_RAM_PCT=$(( used * 100 / t ))
    im_hr "$used"; IM_SI_RAM_USED=$IM_HR
    im_hr "$t";    IM_SI_RAM_TOTAL=$IM_HR
  fi

  dpath=$IM_SD
  { [ -d "$dpath" ] && [ -r "$dpath" ]; } || dpath=$HOME
  line=$(df -Pk "$dpath" 2>/dev/null | tail -n 1)
  [ -n "$line" ] || line=$(df -Pk "$HOME" 2>/dev/null | tail -n 1)
  if [ -n "$line" ]; then
    read -r fs total u rest <<<"$line"
    case $total in ''|*[!0-9]*) total=0 ;; esac
    case $u in ''|*[!0-9]*) u=0 ;; esac
    if [ "$total" -gt 0 ]; then
      IM_SI_DISK_PCT=$(( u * 100 / total ))
      im_hr "$u";     IM_SI_DISK_USED=$IM_HR
      im_hr "$total"; IM_SI_DISK_TOTAL=$IM_HR
    fi
  fi
}
