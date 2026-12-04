#!/usr/bin/env bash
# IM Termux Pro installer
#   curl -fsSL https://raw.githubusercontent.com/IMALIMRANS/im-termux-pro/main/install.sh | bash
#   or:  git clone https://github.com/IMALIMRANS/im-termux-pro && bash im-termux-pro/install.sh
#
# Options:  --yes  (no questions, use defaults)   --name X   --banner X   --theme X
#           --nick X   --no-font   --no-plugins
# Env:      IM_FORCE=1 (allow outside Termux)  IM_SKIP_PKG=1  IM_NO_EXEC=1
set -u

REPO_URL="https://github.com/IMALIMRANS/im-termux-pro.git"
IM_HOME="${IM_HOME:-$HOME/.im-termux-pro}"
IM_CONF_DIR="${IM_CONF_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/im-termux-pro}"
IM_CACHE_DIR="${IM_CACHE_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}/im-termux-pro}"
IM_DATA_DIR="${IM_DATA_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/im-termux-pro}"
LOG="$HOME/.im-termux-pro-install.log"
BACKUP="$HOME/.im-termux-pro-backup/$(date +%Y%m%d-%H%M%S)"
DEPS="git:git zsh:zsh figlet:figlet lsd:lsd nano:nano python:python curl:curl ncurses-utils:tput zip:zip unzip:unzip"
ESC=$'\033'; R="${ESC}[0m"
c() { printf '%s[38;5;%sm' "$ESC" "$1"; }
YES=0; OPT_NAME=; OPT_NICK=; OPT_BANNER=; OPT_THEME=; DO_FONT=1; DO_PLUGINS=1

while [ $# -gt 0 ]; do
  case $1 in
    --yes|-y) YES=1 ;;
    --name) OPT_NAME=${2-}; shift ;;
    --nick) OPT_NICK=${2-}; shift ;;
    --banner) OPT_BANNER=${2-}; shift ;;
    --theme) OPT_THEME=${2-}; shift ;;
    --no-font) DO_FONT=0 ;;
    --no-plugins) DO_PLUGINS=0 ;;
    -h|--help) sed -n '2,9p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1"; exit 1 ;;
  esac
  shift
done

have() { command -v "$1" >/dev/null 2>&1; }
ok()   { printf '%s[+]%s %s\n' "$(c 84)" "$R" "$*"; }
info() { printf '%s[*]%s %s\n' "$(c 81)" "$R" "$*"; }
warn() { printf '%s[!]%s %s\n' "$(c 221)" "$R" "$*"; }
err()  { printf '%s[x]%s %s\n' "$(c 203)" "$R" "$*" >&2; }
die()  { err "$*"; printf '    Log: %s\n' "$LOG"; exit 1; }

tty_ok() { { : < /dev/tty; } 2>/dev/null; }

# ask "Question" default  -> $ANSWER
ask() {
  ANSWER=$2
  [ "$YES" = 1 ] && return 0
  tty_ok || return 0
  printf '%s[?]%s %s %s[%s]%s: ' "$(c 213)" "$R" "$1" "$(c 244)" "$2" "$R" > /dev/tty
  IFS= read -r ANSWER < /dev/tty || ANSWER=
  [ -z "$ANSWER" ] && ANSWER=$2
  return 0
}

yesno() { # question default(y|n)
  local hint='[y/N]'; [ "$2" = y ] && hint='[Y/n]'
  [ "$YES" = 1 ] && { [ "$2" = y ]; return; }
  tty_ok || { [ "$2" = y ]; return; }
  printf '%s[?]%s %s %s ' "$(c 213)" "$R" "$1" "$hint" > /dev/tty
  local a; IFS= read -r a < /dev/tty || a=
  [ -z "$a" ] && a=$2
  case $a in y|Y|yes|YES) return 0 ;; *) return 1 ;; esac
}

# run a command with a spinner; output goes to the log
spin() { # label command...
  local label=$1 pid i=0 frames='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'; shift
  "$@" >> "$LOG" 2>&1 &
  pid=$!
  while kill -0 "$pid" 2>/dev/null; do
    printf '\r%s %s%s%s %s ' "$(c 39)${frames:i%10:1}$R" "$(c 244)" "$label" "$R" ''
    i=$((i+1)); sleep 0.1
  done
  wait "$pid"; local rc=$?
  printf '\r\033[K'
  if [ "$rc" = 0 ]; then ok "$label"; else err "$label failed"; fi
  return $rc
}

logo() {
  local grad=(51 45 39 33 99 171) i=0 l
  [ -t 1 ] && printf '\033[H\033[2J'
  printf '\n'
  while IFS= read -r l; do
    printf '   %s%s%s\n' "$(c "${grad[i]}")" "$l" "$R"; i=$((i+1))
    [ -t 1 ] && sleep 0.06
  done <<'LOGO'
██╗███╗   ███╗
██║████╗ ████║
██║██╔████╔██║
██║██║╚██╔╝██║
██║██║ ╚═╝ ██║
╚═╝╚═╝     ╚═╝
LOGO
  printf '   %sT E R M U X   P R O%s   %sinstaller%s\n\n' "$(c 213)" "$R" "$(c 244)" "$R"
}

# ------------------------------------------------------------------ steps
step_env() {
  info "Checking environment"
  if [ ! -d /data/data/com.termux/files/usr ] && [ "${IM_FORCE:-0}" != 1 ]; then
    die "This installer is made for Termux (Android). Set IM_FORCE=1 to override."
  fi
  : > "$LOG"
  ok "Termux detected ($(uname -m))"
  if [ "${IM_SKIP_PKG:-0}" != 1 ]; then
    curl -fsI --max-time 10 https://github.com >/dev/null 2>&1 || die "No internet connection (GitHub unreachable)."
    ok "Internet connection"
  fi
}

step_packages() {
  local d p cmd miss=
  [ "${IM_SKIP_PKG:-0}" = 1 ] && { warn "Skipping packages (IM_SKIP_PKG=1)"; return 0; }
  spin "Updating package lists" pkg update -y || warn "Continuing with the existing package lists"
  for d in $DEPS; do
    p=${d%%:*}; cmd=${d#*:}
    have "$cmd" || miss="$miss $p"
  done
  if [ -z "$miss" ]; then ok "All dependencies already installed"; return 0; fi
  for p in $miss; do
    spin "Installing $p" pkg install -y "$p" || { [ "$p" = git ] || [ "$p" = curl ] && die "$p is required."; }
  done
}

step_storage() {
  local i
  if [ -d "$HOME/storage" ] || [ -r /storage/emulated/0 ]; then ok "Storage access already granted"; return 0; fi
  have termux-setup-storage || { warn "termux-setup-storage not found - skipped"; return 0; }
  info "Allow storage access in the popup (needed for  cd sd / dl / doc ...)"
  termux-setup-storage
  for i in $(seq 1 20); do
    [ -d "$HOME/storage" ] && { ok "Storage access granted"; return 0; }
    sleep 1
  done
  warn "Storage not granted yet - run  termux-setup-storage  later"
}

step_questions() {
  local nd legacy_name= legacy_nick= legacy_banner= f n=0 names=() t sw col
  # reuse answers from an older install or from the old NX Banner tool
  if [ -f "$IM_CONF_DIR/config" ]; then
    legacy_name=$(sed -n 's/^NAME=//p' "$IM_CONF_DIR/config" | head -n 1)
    legacy_banner=$(sed -n 's/^BANNER=//p' "$IM_CONF_DIR/config" | head -n 1)
    legacy_nick=$(sed -n 's/^NICK=//p' "$IM_CONF_DIR/config" | head -n 1)
  elif [ -f "$HOME/.zshrc" ] && grep -q nxsiverlab "$HOME/.zshrc" 2>/dev/null; then
    legacy_nick=$(sed -n 's/^export NICKNAME="\(.*\)"$/\1/p' "$HOME/.zshrc" | head -n 1)
    legacy_banner=$(sed -n 's/^export BANNER_TEXT="\(.*\)"$/\1/p' "$HOME/.zshrc" | head -n 1)
  fi
  printf '\n'
  if [ -n "$OPT_BANNER" ]; then BANNER=$OPT_BANNER; else
    while :; do
      ask "Banner text (1-16 characters)" "${legacy_banner:-IM}"; BANNER=$ANSWER
      [ "${#BANNER}" -ge 1 ] && [ "${#BANNER}" -le 16 ] && break
      err "Please use 1 to 16 characters."; [ "$YES" = 1 ] && exit 1
    done
  fi
  if [ -n "$OPT_NICK" ]; then NICK=$OPT_NICK; else
    ask "Nickname (shown in the prompt)" "${legacy_nick:-user}"; NICK=$ANSWER
  fi
  if [ -n "$OPT_NAME" ]; then NAME=$OPT_NAME; else
    ask "Your name" "${legacy_name:-User}"; NAME=$ANSWER
  fi
  # theme list
  printf '\n  Choose a theme:\n'
  for f in "$SRC"/themes/*.theme; do
    t=$(basename "$f" .theme); names+=("$t"); n=$((n+1))
    sw=; for col in $(sed -n 's/^T_GRAD=//p' "$f"); do sw="$sw${ESC}[48;5;${col}m  "; done
    printf '   %s%d)%s %-8s %s%s\n' "$(c 213)" "$n" "$R" "$t" "$sw" "$R"
  done
  THEME=neon
  if [ -n "$OPT_THEME" ]; then THEME=$OPT_THEME; else
    nd=1; for t in "${names[@]}"; do [ "$t" = neon ] && break; nd=$((nd+1)); done
    ask "Theme number" "$nd"
    case $ANSWER in
      ''|*[!0-9]*) [ -f "$SRC/themes/$ANSWER.theme" ] && THEME=$ANSWER ;;
      *) [ "$ANSWER" -ge 1 ] && [ "$ANSWER" -le "$n" ] && THEME=${names[$((ANSWER-1))]} ;;
    esac
  fi
  [ -f "$SRC/themes/$THEME.theme" ] || THEME=neon
  printf '\n'
  yesno "Install a Nerd Font so icons show correctly?" y || DO_FONT=0
}

step_core() {
  info "Installing core files"
  if [ -d "$IM_HOME" ] && [ "$IM_HOME" != "$SRC" ]; then
    mkdir -p "$BACKUP"; mv "$IM_HOME" "$BACKUP/core" 2>/dev/null
  fi
  if [ "$IM_HOME" != "$SRC" ]; then
    mkdir -p "$IM_HOME"
    cp -a "$SRC"/. "$IM_HOME"/ || die "Could not copy files to $IM_HOME"
  fi
  chmod +x "$IM_HOME/bin/im" "$IM_HOME/install.sh" "$IM_HOME/uninstall.sh" 2>/dev/null
  ok "Core installed in $IM_HOME"
}

step_font() {
  [ "$DO_FONT" = 1 ] || return 0
  local dst="$HOME/.termux/font.ttf"
  mkdir -p "$HOME/.termux"
  [ -f "$dst" ] && ! cmp -s "$dst" "$IM_HOME/assets/fonts/MesloLGS-NF-Regular.ttf" && { mkdir -p "$BACKUP"; cp "$dst" "$BACKUP/font.ttf"; }
  cp "$IM_HOME/assets/fonts/MesloLGS-NF-Regular.ttf" "$dst" && ok "Nerd Font installed (MesloLGS NF)"
  have termux-reload-settings && termux-reload-settings
}

step_plugins() {
  local p
  [ "$DO_PLUGINS" = 1 ] && [ "${IM_SKIP_PKG:-0}" != 1 ] || return 0
  mkdir -p "$IM_DATA_DIR/plugins"
  for p in zsh-users/zsh-autosuggestions zsh-users/zsh-syntax-highlighting; do
    [ -d "$IM_DATA_DIR/plugins/${p#*/}" ] && { ok "${p#*/} already installed"; continue; }
    spin "Plugin ${p#*/}" git clone --depth 1 "https://github.com/$p.git" "$IM_DATA_DIR/plugins/${p#*/}" || warn "${p#*/} skipped"
  done
}

step_config() {
  info "Writing configuration"
  # shellcheck source=lib/core.sh
  . "$IM_HOME/lib/core.sh"; . "$IM_HOME/lib/sysinfo.sh"; . "$IM_HOME/lib/migrate.sh"
  im_boot
  im_migrate >/dev/null
  im_cfg_set NAME "$NAME"; im_cfg_set NICK "$NICK"; im_cfg_set BANNER "$BANNER"; im_cfg_set THEME "$THEME"
  im_si_refresh_static
  ok "Settings saved ($IM_CONF_DIR)"
}

strip_block() { # file
  [ -f "$1" ] || return 0
  awk '/# >>> IM Termux Pro >>>/{s=1} !s{print} /# <<< IM Termux Pro <<</{s=0}' "$1" > "$1.im-tmp" && mv "$1.im-tmp" "$1"
}

add_block() { # file
  strip_block "$1"
  {
    printf '\n# >>> IM Termux Pro >>>\n'
    printf '# Managed by IM Termux Pro - remove with:  im uninstall\n'
    printf 'export IM_HOME="%s"\n' "$IM_HOME"
    printf '[ -r "$IM_HOME/init.sh" ] && . "$IM_HOME/init.sh"\n'
    printf '# <<< IM Termux Pro <<<\n'
  } >> "$1"
}

step_shell() {
  info "Configuring shell"
  mkdir -p "$BACKUP"
  local f
  # leftovers of the old NX Banner tool
  if grep -q nxsiverlab "$HOME/.zshrc" 2>/dev/null; then
    cp "$HOME/.zshrc" "$BACKUP/zshrc.nx-old"; rm -f "$HOME/.zshrc"
    rm -f "$HOME/.oh-my-zsh/custom/themes/nxsiverlab.zsh-theme" "$HOME/.termux/nxfont.ttf"
    ok "Old NX Banner setup removed (backup kept)"
  fi
  for f in "$HOME/.bashrc" "$HOME/.zshrc"; do
    [ -f "$f" ] && cp "$f" "$BACKUP/$(basename "$f")"
    add_block "$f"
  done
  ok "Added IM Termux Pro to .zshrc and .bashrc"
  if have zsh && have chsh; then chsh -s zsh >> "$LOG" 2>&1 && ok "Default shell: zsh"; fi
}

finish() {
  printf '\n'
  printf '  %s✔ IM Termux Pro is ready%s\n\n' "$(c 84)" "$R"
  printf '  %sim%s            tool menu        %sup s%s        update from GitHub\n' "$(c 213)" "$R" "$(c 213)" "$R"
  printf '  %sim cmd%s        your own commands  %sim theme%s    change theme\n' "$(c 213)" "$R" "$(c 213)" "$R"
  printf '  %shelp%s          all commands     %sim doctor%s   health check\n\n' "$(c 213)" "$R" "$(c 213)" "$R"
  printf '  %sYouTube%s https://youtube.com/@imalimrans\n' "$(c 244)" "$R"
  printf '  %sSource %s %s (MIT, open source)\n\n' "$(c 244)" "$R" "${REPO_URL%.git}"
  [ -n "$BACKUP" ] && [ -d "$BACKUP" ] && [ -n "$(ls -A "$BACKUP" 2>/dev/null)" ] && printf '  %sBackups: %s%s\n\n' "$(c 244)" "$BACKUP" "$R"
  if [ "${IM_NO_EXEC:-0}" != 1 ] && [ "$YES" != 1 ] && tty_ok; then
    printf '  Press %sEnter%s to start...' "$(c 213)" "$R" > /dev/tty
    IFS= read -r _ < /dev/tty
    if have zsh; then exec zsh -l; else exec bash -l; fi
  fi
}

# ------------------------------------------------------------------- main
SELF="${BASH_SOURCE[0]:-$0}"
SRC="$(cd "$(dirname "$SELF")" 2>/dev/null && pwd)"
logo
mkdir -p "$(dirname "$LOG")"; : > "$LOG"
step_env
if [ ! -f "$SRC/init.sh" ] || [ ! -d "$SRC/lib" ]; then
  # started through curl | bash: fetch the project first
  step_packages
  have git || die "git is required"
  TMPSRC="$(mktemp -d)"
  spin "Downloading IM Termux Pro" git clone --depth 1 "$REPO_URL" "$TMPSRC/im" || die "Download failed"
  SRC="$TMPSRC/im"
  IM_SKIP_PKG_DONE=1
else
  [ "${IM_SKIP_PKG_DONE:-0}" = 1 ] || step_packages
fi
step_storage
step_questions
step_core
step_font
step_plugins
step_config
step_shell
finish
