#!/usr/bin/env bash
# IM Termux Pro uninstaller
IM_HOME="${IM_HOME:-$HOME/.im-termux-pro}"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}/im-termux-pro"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/im-termux-pro"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}/im-termux-pro"

ask() { local a; printf '%s [y/N] ' "$1"; IFS= read -r a < /dev/tty 2>/dev/null || a=n; case $a in y|Y|yes) return 0 ;; *) return 1 ;; esac; }

for f in "$HOME/.zshrc" "$HOME/.bashrc"; do
  [ -f "$f" ] || continue
  awk '/# >>> IM Termux Pro >>>/{s=1} !s{print} /# <<< IM Termux Pro <<</{s=0}' "$f" > "$f.im-tmp" && mv "$f.im-tmp" "$f"
  echo "[+] Cleaned $(basename "$f")"
done
rm -rf "$CACHE" "$DATA" && echo "[+] Removed cache and plugins"
if ask "Also delete your settings and custom commands ($CONF)?"; then rm -rf "$CONF"; echo "[+] Settings removed"; else echo "[*] Settings kept in $CONF"; fi
rm -rf "$IM_HOME" && echo "[+] Removed $IM_HOME"
echo "[*] Font (~/.termux/font.ttf) was left in place. Open a new Termux session to finish."
