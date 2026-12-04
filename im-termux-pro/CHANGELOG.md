# Changelog

## 1.3.0
- `help` / `im help` now show the complete manual (paged on screen); `help <topic>` for one part, `help <command>` for one command.
- Text wraps to the screen width.
- README rewritten for GitHub with screenshots; new `docs/` (COMMANDS, EDITOR, CONFIG).
- `UPDATE_CHECK=on` now really checks once a day and shows a one-line notice.
- Uptime row falls back to the `uptime` tool when `/proc/uptime` is hidden.

## 1.2.1
- Fix: installs made before 1.2 kept `EDITOR_CMD=nano`, so `ed`/`edit` still opened nano. A config migration (v2) now switches them to IM Edit.

## 1.2.0
- New built-in editor IM Edit for `ed` / `edit` / `im cmd` (nano is untouched): tappable shortcut bar,
  Ctrl shortcuts, select mode, undo/redo, find/replace, comment toggle, syntax colours, crash recovery.
- `python` added to the dependencies. `EDITOR_CMD=nano` switches back to nano.

## 1.1.0
- Prompt is now `┏─[nick〄name]-[path]` / `┗─❯❯❯`; the installer asks for banner text, nickname and name.
- Banner gradient changes every time (`BANNER_COLOR`); prompt colours vary per session or per prompt (`PROMPT_COLOR`).
- New: `mark`/`j`, `trash` (SAFE_DELETE), `wake`, `batt`, `myip`, `wx`, `calc`, `note`, `clean`, `cb`,
  `im keys`, `im backup`/`restore`, `im doctor fix`, battery and uptime rows, autocd, history search on arrows, optional tips.

## 1.0.0
- New project: IM Termux Pro (a full rewrite of the earlier banner script).
- Removed the hard-coded password, the old branding and the auto-opened YouTube link.
- Banner that adapts to the screen width (no more overflow on phones); gradient without `lolcat`/Ruby.
- Startup panel: user, device, Android, CPU, RAM and storage with usage bars.
- Two-line prompt with git branch, exit status and time (zsh and bash).
- Smart commands: Termux / IM short / IM full names, safe `rm`, smart `cd` shortcuts.
- `im cmd`: your own commands, reloaded automatically on save.
- Themes, installer with animation, `up s` updater with config migration.
