# shellcheck shell=bash
# IM Termux Pro - configuration migration (run by the installer and `up s`).

# Add settings that newer versions introduced, keep everything the user set.
_im_mig_fill_defaults() {
  local line k v added=0
  [ -r "$IM_HOME/defaults/config.default" ] || return 0
  [ -f "$IM_CONFIG_FILE" ] || : > "$IM_CONFIG_FILE"
  while IFS= read -r line || [ -n "$line" ]; do
    case $line in ''|'#'*|CONFIG_VERSION=*) continue ;; esac
    k=${line%%=*}; v=${line#*=}
    if ! grep -q "^$k=" "$IM_CONFIG_FILE" 2>/dev/null; then
      printf '%s=%s\n' "$k" "$v" >> "$IM_CONFIG_FILE"; added=$((added+1))
    fi
  done < "$IM_HOME/defaults/config.default"
  [ "$added" -gt 0 ] && im_info "Config: added $added new setting(s)"
  return 0
}

# Version steps. Add _im_mig_to_2 etc. here when the config format changes.
_im_mig_to_1() { :; }

# v2: IM Edit becomes the default editor (older configs stored EDITOR_CMD=nano)
_im_mig_to_2() {
  im_cfg_load
  if [ "$IM_CFG_EDITOR_CMD" = nano ]; then
    im_cfg_set EDITOR_CMD im
    im_info "Editor: switched to IM Edit (back to nano:  im config set EDITOR_CMD nano)"
  fi
}

im_migrate() {
  local cur target n
  mkdir -p "$IM_CONF_DIR/themes"
  [ -f "$IM_CMD_FILE" ] || : > "$IM_CMD_FILE"
  im_cfg_load
  cur=$(grep '^CONFIG_VERSION=' "$IM_CONFIG_FILE" 2>/dev/null | head -n 1 | cut -d= -f2)
  case $cur in ''|*[!0-9]*) cur=0 ;; esac
  im_kv_load "$IM_HOME/defaults/config.default" IM_DEF_
  target=${IM_DEF_CONFIG_VERSION:-1}
  n=$cur
  while [ "$n" -lt "$target" ]; do
    n=$((n+1))
    "_im_mig_to_$n" 2>/dev/null
  done
  _im_mig_fill_defaults
  im_cfg_set CONFIG_VERSION "$target"
  # a theme that no longer exists falls back to the default one
  im_cfg_load
  im_theme_file "$IM_CFG_THEME" || { im_warn "Theme '$IM_CFG_THEME' not found - using neon"; im_cfg_set THEME neon; }
  [ "$cur" -lt "$target" ] && im_ok "Config migrated: v$cur -> v$target"
  return 0
}
