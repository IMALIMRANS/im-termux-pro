# shellcheck shell=bash
# IM Termux Pro - two-line prompt (bash + zsh).
#
#   ┏─[nick〄name]-[~/projects/app]-(main)
#   ┗─❯❯❯
#
# PROMPT_COLOR=random (new colours every session) | rainbow (new colours at every
# prompt) | theme (colours of the selected theme)

# palette n -> IM_PPAL:  border nick name path git arrow1 arrow2 arrow3
_im_pal_prompt() {
  case $1 in
    0) IM_PPAL='39 213 117 84 141 221 117 213' ;;
    1) IM_PPAL='208 226 215 114 180 208 214 220' ;;
    2) IM_PPAL='46 51 118 87 83 46 82 118' ;;
    3) IM_PPAL='201 213 87 229 105 201 177 141' ;;
    4) IM_PPAL='51 227 123 183 33 51 45 39' ;;
    5) IM_PPAL='196 214 226 120 214 196 202 208' ;;
    6) IM_PPAL='141 212 117 84 141 141 177 213' ;;
    *) IM_PPAL='214 120 51 213 51 214 120 51' ;;
  esac
}

# choose the palette for this session (never the same as last time)
_im_prompt_pick() {
  local f="$IM_CACHE_DIR/prompt.idx" last=-1 n
  [ -r "$f" ] && read -r last < "$f"
  case $last in ''|*[!0-9]*) last=-1 ;; esac
  n=$(( RANDOM % 8 ))
  [ "$n" = "$last" ] && n=$(( (n + 1 + RANDOM % 7) % 8 ))
  mkdir -p "$IM_CACHE_DIR" 2>/dev/null
  printf '%s\n' "$n" > "$f" 2>/dev/null
  _IM_PAL_IDX=$n
}

# turn the chosen palette into wrapped colour strings
_im_apply_pal() {
  local b nk nm pa g a1 a2 a3 k v
  if [ "$IM_CFG_PROMPT_COLOR" = theme ]; then
    b=$IM_T_BORDER; nk=$IM_T_USER; nm=$IM_T_ACCENT; pa=$IM_T_PATH; g=$IM_T_GIT
    read -r a1 a2 a3 <<<"$IM_T_ARROWS"
  else
    _im_pal_prompt "$_IM_PAL_IDX"
    read -r b nk nm pa g a1 a2 a3 <<<"$IM_PPAL"
  fi
  for k in b nk nm pa g a1 a2 a3; do
    eval "v=\$$k"
    case $v in ''|*[!0-9]*) eval "$k=250" ;; esac
  done
  _P_BORDER="${_IM_W1}${IM_ESC}[38;5;${b}m${_IM_W2}"
  _P_NICK="${_IM_W1}${IM_ESC}[38;5;${nk}m${_IM_W2}"
  _P_NAME="${_IM_W1}${IM_ESC}[38;5;${nm}m${_IM_W2}"
  _P_PATH="${_IM_W1}${IM_ESC}[38;5;${pa}m${_IM_W2}"
  _P_GIT="${_IM_W1}${IM_ESC}[38;5;${g}m${_IM_W2}"
  _P_ERR="${_IM_W1}${IM_C_ERR}${_IM_W2}"
  _P_DIM="${_IM_W1}${IM_C_DIM}${_IM_W2}"
  _P_RST="${_IM_W1}${IM_C_RST}${_IM_W2}"
  _IM_ARROWS="${_IM_W1}${IM_ESC}[38;5;${a1}m${_IM_W2}❯${_IM_W1}${IM_ESC}[38;5;${a2}m${_IM_W2}❯${_IM_W1}${IM_ESC}[38;5;${a3}m${_IM_W2}❯"
  _IM_ARROWS_ERR="${_P_ERR}❯❯❯"
}

# (re)build colours; keeps the session palette across reloads
im_prompt_refresh() {
  if [ -n "${ZSH_VERSION-}" ]; then _IM_W1='%{'; _IM_W2='%}'; _IM_TIME='%T'
  else _IM_W1='\['; _IM_W2='\]'; _IM_TIME='\A'; fi
  [ -z "${_IM_PAL_IDX-}" ] && _im_prompt_pick
  _im_apply_pal
  _IM_PROMPT_READY=1
}

# Make text safe inside a prompt string. Sets IM_ESCP.
_im_prompt_safe() {
  local s=$1 bs='\' dl='$' bt='`'
  if [ -n "${ZSH_VERSION-}" ]; then
    s=${s//'%'/%%}
  else
    s=${s//"$bs"/?}; s=${s//"$dl"/?}; s=${s//"$bt"/?}
  fi
  IM_ESCP=$s
}

# Current git branch without starting git. Sets IM_GIT.
_im_git_branch() {
  local d=$PWD head
  IM_GIT=
  while :; do
    if [ -d "$d/.git" ]; then
      if read -r head < "$d/.git/HEAD" 2>/dev/null; then
        case $head in
          'ref: refs/heads/'*) IM_GIT=${head#ref: refs/heads/} ;;
          *) IM_GIT=${head:0:7} ;;
        esac
      fi
      return 0
    fi
    { [ -z "$d" ] || [ "$d" = / ]; } && return 1
    d=${d%/*}
  done
}

# Shorten the current path. Sets IM_SPATH.
_im_short_path() {
  local p=$PWD t a b c
  case $p in
    "$HOME") p='~' ;;
    "$HOME"/*) p="~${p#"$HOME"}" ;;
    "$IM_SD") p='sd' ;;
    "$IM_SD"/*) p="sd${p#"$IM_SD"}" ;;
  esac
  t=${p//[!\/]/}
  if [ "${#t}" -ge 4 ]; then
    c=${p##*/}; b=${p%/*}
    a=${b%/*}; b=${b##*/}; a=${a##*/}
    p="…/$a/$b/$c"
  fi
  IM_SPATH=$p
}

# Runs before every prompt. $? must be read first.
_im_precmd() {
  local st=$? l1 nl=$'\n' arrows who sp nk nm sep
  # pick up edits to commands.txt / config without restarting
  if [ -n "${_IM_PROMPT_READY-}" ]; then
    if [ "$IM_CMD_FILE" -nt "$IM_CACHE_DIR/.cmd-stamp" ] || [ "$IM_CONFIG_FILE" -nt "$IM_CACHE_DIR/.cmd-stamp" ]; then
      im_reload
    fi
  fi
  if [ "$IM_CFG_PROMPT_COLOR" = rainbow ]; then
    _IM_PAL_IDX=$(( (_IM_PAL_IDX + 1) % 8 ))
    _im_apply_pal
  fi
  _im_short_path
  _im_prompt_safe "$IM_SPATH"; sp=$IM_ESCP
  _im_prompt_safe "$IM_CFG_NICK"; nk=$IM_ESCP
  _im_prompt_safe "$IM_CFG_NAME"; nm=$IM_ESCP
  _im_prompt_safe "${IM_CFG_PROMPT_SEP:-〄}"; sep=$IM_ESCP

  if [ -n "$nk" ] && [ -n "$nm" ]; then who="${_P_NICK}${nk}${_P_BORDER}${sep}${_P_NAME}${nm}"
  elif [ -n "$nk" ]; then who="${_P_NICK}${nk}"
  else who="${_P_NAME}${nm}"; fi

  l1="${_P_BORDER}┏─[${who}${_P_BORDER}]-[${_P_PATH}${sp}${_P_BORDER}]"
  if [ "$IM_CFG_PROMPT_GIT" = on ] && _im_git_branch; then
    _im_prompt_safe "$IM_GIT"
    l1="${l1}-(${_P_GIT}${IM_ESCP}${_P_BORDER})"
  fi
  arrows=$_IM_ARROWS
  if [ "$st" != 0 ]; then
    l1="${l1} ${_P_ERR}✘ ${st}"
    arrows=$_IM_ARROWS_ERR
  fi
  [ "$IM_CFG_PROMPT_TIME" = on ] && l1="${l1} ${_P_DIM}${_IM_TIME}"
  l1="${l1}${_P_RST}"

  if [ -n "${ZSH_VERSION-}" ]; then
    PROMPT="${nl}${l1}${nl}${_P_BORDER}┗─${arrows}${_P_RST} "
    RPROMPT=
  else
    PS1="${nl}${l1}${nl}${_P_BORDER}┗─${arrows}${_P_RST} "
  fi
  return "$st"
}

im_prompt_install() {
  if [ -n "${ZSH_VERSION-}" ]; then
    eval 'precmd_functions=(_im_precmd ${precmd_functions:#_im_precmd})'
  else
    case ${PROMPT_COMMAND-} in
      *_im_precmd*) ;;
      *) PROMPT_COMMAND="_im_precmd${PROMPT_COMMAND:+;$PROMPT_COMMAND}" ;;
    esac
  fi
}
