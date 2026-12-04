# shellcheck shell=bash
# IM Termux Pro - shell entry point.
# ~/.zshrc and ~/.bashrc source this file (the installer adds the lines).

# interactive shells only
case $- in *i*) ;; *) return 0 2>/dev/null ;; esac

: "${IM_HOME:=$HOME/.im-termux-pro}"
[ -r "$IM_HOME/lib/core.sh" ] || return 0 2>/dev/null

# shellcheck source=lib/core.sh
. "$IM_HOME/lib/core.sh"
. "$IM_HOME/lib/sysinfo.sh"
. "$IM_HOME/lib/banner.sh"
. "$IM_HOME/lib/prompt.sh"
. "$IM_HOME/lib/help.sh"
. "$IM_HOME/lib/commands.sh"

im_boot
im_prompt_refresh
im_load_custom || true
mkdir -p "$IM_CACHE_DIR" 2>/dev/null
: > "$IM_CACHE_DIR/.cmd-stamp" 2>/dev/null

# reload everything in the current shell (used after settings/updates)
im_reload() {
  IM_RELOADING=1
  . "$IM_HOME/init.sh"
  unset IM_RELOADING
}

# `im` runs the CLI, then refreshes this shell when settings changed
im() {
  local rc
  command im "$@"
  rc=$?
  case ${1-} in
    config|theme|name|nick|banner|cmd|commands|reload|update|setup|refresh|restore)
      im_reload
      case ${1-} in cmd|commands|reload) im_ok "Reloaded - ${_IM_CMD_COUNT} custom command(s) active" ;; esac ;;
  esac
  return $rc
}

[ -n "${IM_RELOADING-}" ] && return 0 2>/dev/null

# ------------------------------------------------------------ first load only
case ":$PATH:" in *":$IM_HOME/bin:"*) ;; *) PATH="$IM_HOME/bin:$PATH" ;; esac
export PATH

if [ -n "${ZSH_VERSION-}" ]; then
  HISTFILE=${HISTFILE:-$HOME/.zsh_history}
  HISTSIZE=10000
  SAVEHIST=10000
  setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE INTERACTIVE_COMMENTS NO_BEEP 2>/dev/null
  autoload -Uz compinit
  compinit -C -d "$IM_CACHE_DIR/zcompdump" 2>/dev/null
  zstyle ':completion:*' menu select
  zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
  [ "$IM_CFG_AUTOCD" = on ] && setopt AUTO_CD 2>/dev/null
  bindkey '^[[A' up-line-or-search 2>/dev/null; bindkey '^[OA' up-line-or-search 2>/dev/null
  bindkey '^[[B' down-line-or-search 2>/dev/null; bindkey '^[OB' down-line-or-search 2>/dev/null
  ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=244'
  [ -r "$IM_DATA_DIR/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh" ] &&
    . "$IM_DATA_DIR/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"
else
  HISTSIZE=5000
  HISTCONTROL=ignoredups:ignorespace
  shopt -s histappend checkwinsize 2>/dev/null
  [ "$IM_CFG_AUTOCD" = on ] && shopt -s autocd 2>/dev/null
  bind '"\e[A": history-search-backward' 2>/dev/null
  bind '"\e[B": history-search-forward' 2>/dev/null
fi

im_prompt_install

# banner + info panel, once per terminal session
if [ -z "${IM_BANNER_DONE-}" ] && [ -z "${IM_NO_BANNER-}" ] && [ -t 1 ] && [ "${TERM-}" != dumb ]; then
  IM_BANNER_DONE=1
  im_banner_show
fi

# must be last: it wraps the line editor
if [ -n "${ZSH_VERSION-}" ] && [ -r "$IM_DATA_DIR/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]; then
  . "$IM_DATA_DIR/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi
