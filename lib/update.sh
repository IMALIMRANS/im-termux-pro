# shellcheck shell=bash
# IM Termux Pro - update engine (runs inside bin/im, never inside your shell).

IM_DEPS="git:git zsh:zsh figlet:figlet lsd:lsd nano:nano python:python curl:curl ncurses-utils:tput zip:zip unzip:unzip"

_im_net() { curl -fsI --max-time 8 "$IM_REPO_URL" >/dev/null 2>&1; }

_im_run() { # label command...   (output kept in the log)
  local label=$1; shift
  mkdir -p "$IM_CACHE_DIR"
  if "$@" >> "$IM_CACHE_DIR/update.log" 2>&1; then im_ok "$label"; return 0; fi
  im_err "$label failed - see $IM_CACHE_DIR/update.log"; return 1
}

im_remote_version() { curl -fsSL --max-time 15 "$IM_RAW_URL/VERSION" 2>/dev/null | head -n 1 | tr -d '[:space:]'; }

# 1. core (commands, themes, libs)
im_update_core() {
  local force=$1 rv tmp src d old="$IM_VERSION" head new
  im_info "Core / commands / themes"
  _im_net || { im_err "No internet connection (or GitHub is unreachable)."; return 1; }

  if [ -d "$IM_HOME/.git" ] && im_have git; then
    head=$(git -C "$IM_HOME" rev-parse HEAD 2>/dev/null)
    git -C "$IM_HOME" fetch --depth 1 origin main >> "$IM_CACHE_DIR/update.log" 2>&1 || { im_err "git fetch failed"; return 1; }
    new=$(git -C "$IM_HOME" rev-parse FETCH_HEAD 2>/dev/null)
    if [ "$head" = "$new" ] && [ "$force" != 1 ]; then im_ok "Already up to date (v$old)"; return 0; fi
    git -C "$IM_HOME" reset --hard FETCH_HEAD >> "$IM_CACHE_DIR/update.log" 2>&1 || { im_err "git reset failed"; return 1; }
  else
    rv=$(im_remote_version)
    [ -n "$rv" ] || { im_err "Could not read the latest version."; return 1; }
    if [ "$rv" = "$old" ] && [ "$force" != 1 ]; then im_ok "Already up to date (v$old)"; return 0; fi
    tmp=$(mktemp -d "${TMPDIR:-$PREFIX/tmp}/im-update.XXXXXX" 2>/dev/null || mktemp -d) || return 1
    if ! curl -fsSL --max-time 120 "$IM_TARBALL_URL" | tar -xz -C "$tmp"; then im_err "Download failed."; rm -rf "$tmp"; return 1; fi
    src=$(find "$tmp" -mindepth 1 -maxdepth 1 -type d | head -n 1)
    [ -f "$src/init.sh" ] && [ -d "$src/lib" ] || { im_err "Downloaded files look wrong - update cancelled."; rm -rf "$tmp"; return 1; }
    mkdir -p "$IM_DATA_DIR/backup"
    tar -czf "$IM_DATA_DIR/backup/core-$old-$(date +%Y%m%d%H%M%S).tgz" -C "$IM_HOME" . 2>/dev/null
    for d in bin lib themes assets defaults; do rm -rf "${IM_HOME:?}/$d"; cp -a "$src/$d" "$IM_HOME/$d"; done
    for d in init.sh install.sh uninstall.sh VERSION LICENSE README.md README.bn.md CHANGELOG.md; do
      [ -f "$src/$d" ] && cp -f "$src/$d" "$IM_HOME/$d"
    done
    chmod +x "$IM_HOME/bin/im" 2>/dev/null
    rm -rf "$tmp"
  fi
  read -r IM_VERSION < "$IM_HOME/VERSION"
  im_ok "Core updated: v$old -> v$IM_VERSION"
}

# 2. Termux packages + missing dependencies
im_update_pkg() {
  local d p c miss=
  im_info "Packages"
  im_have pkg || { im_warn "pkg not found (not running in Termux?) - skipped"; return 0; }
  _im_run "Package lists" pkg update -y || return 1
  _im_run "Upgrade packages" pkg upgrade -y -o Dpkg::Options::=--force-confold || return 1
  for d in $IM_DEPS; do
    p=${d%%:*}; c=${d#*:}
    im_have "$c" || miss="$miss $p"
  done
  # shellcheck disable=SC2086
  [ -n "$miss" ] && _im_run "Install missing:$miss" pkg install -y $miss
  # shell plugins
  for p in "$IM_DATA_DIR"/plugins/*/; do
    [ -d "$p/.git" ] && _im_run "Plugin $(basename "$p")" git -C "$p" pull --ff-only
  done
  return 0
}

# 3. configuration migration + refresh of cached device info
im_update_config() {
  im_info "Configuration"
  . "$IM_HOME/lib/migrate.sh"
  im_migrate
  im_si_refresh_static 2>/dev/null
  im_ok "Config is up to date"
}

im_update_check() {
  local rv
  _im_net || { im_err "No internet connection."; return 1; }
  rv=$(im_remote_version)
  [ -n "$rv" ] || { im_err "Could not read the latest version."; return 1; }
  if [ "$rv" = "$IM_VERSION" ]; then im_ok "You have the latest version (v$IM_VERSION)"
  else im_warn "Update available: v$IM_VERSION -> v$rv    run:  up s"; fi
  printf '%s\n' "$rv" > "$IM_CACHE_DIR/latest.version"
}

# usage: im_update [s|system|all | core | pkg | cfg | check] [--force]
im_update() {
  local what=${1:-all} force=0 a
  for a in "$@"; do [ "$a" = --force ] && force=1; done
  case $what in
    s|S|system|System|SYSTEM|all|a)
      printf '\n %s%s%s  updating %s\n\n' "$IM_C_BOLD$IM_C_ACCENT" "IM Termux Pro" "$IM_C_RST" "$IM_C_DIM(core, commands, themes, packages, config)$IM_C_RST"
      im_update_core "$force" || return 1
      im_update_pkg
      im_update_config
      printf '\n'; im_ok "Update finished - v$IM_VERSION"
      ;;
    c|core|cmd|theme|themes) im_update_core "$force" && im_update_config ;;
    p|pkg|package|packages) im_update_pkg ;;
    cfg|config|m|migrate) im_update_config ;;
    check|v) im_update_check ;;
    *) im_err "Unknown update target '$what'.  Use: up s | up core | up pkg | up cfg | up check"; return 1 ;;
  esac
}
