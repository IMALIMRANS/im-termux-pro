<div align="center">

# ✨ IM Termux Pro

**A fast, beautiful and open-source shell experience for Termux — made for phones.**

Colourful banner · live device panel · smart prompt · short friendly commands · its own touch-friendly editor

![Version](https://img.shields.io/badge/version-1.3.0-39d7ff?style=for-the-badge)
![Platform](https://img.shields.io/badge/Termux-Android-3ddc84?style=for-the-badge&logo=android&logoColor=white)
![Shell](https://img.shields.io/badge/shell-zsh%20%7C%20bash-ff79c6?style=for-the-badge&logo=gnubash&logoColor=white)
![License](https://img.shields.io/badge/license-MIT-ffd166?style=for-the-badge)

[**English**](README.md) · [**বাংলা**](README.bn.md)

<img src="docs/images/startup.jpg" alt="IM Termux Pro startup screen" width="420">

[Install](#-install) · [Screenshots](#-screenshots) · [Commands](#-commands) · [IM Edit](#-im-edit--the-built-in-editor) · [Settings](#-settings) · [Update](#-update) · [Links](#-developer--links)

</div>

---

## 🚀 Why IM Termux Pro?

Termux is powerful, but typing long commands on a phone is slow. IM Termux Pro gives you:

- 🎨 **A banner that changes colour every time** you open Termux, sized to your screen.
- 📱 **A live panel**: your name, phone model, Android version, CPU, RAM and storage usage (with bars), battery and uptime.
- 💬 **A clear two-line prompt** with your nickname, name, folder, git branch and error status.
- ⚡ **Smart commands**: every action has the Termux name, a *short* name and a *full* name — `mk`, `make`, `mkdir` all work.
- 🧭 **Smart navigation**: `cd dl`, `cd sd`, `cd doc` … no long paths to remember.
- ✏️ **IM Edit**: an editor with a **tappable shortcut bar** — no Ctrl key needed. `nano` still opens nano.
- 🛡️ **Safer deleting**: folders are never removed without asking, important paths are protected, optional trash with undo.
- 🔄 **One-word update**: `up s` pulls everything from GitHub. Your settings are never touched.
- 🔓 **100% open source** (MIT). Nothing about the project is shown when you open Termux — the screen is yours.

## 📦 Install

> Requirements: [Termux](https://github.com/termux/termux-app) on Android. The installer handles the rest.

**One line:**

```bash
pkg install -y curl git && curl -fsSL https://raw.githubusercontent.com/IMALIMRANS/im-termux-pro/main/install.sh | bash
```

**Or clone it:**

```bash
git clone https://github.com/IMALIMRANS/im-termux-pro
bash im-termux-pro/install.sh
```

The installer will:

1. check Termux, internet and the required packages (`git zsh figlet lsd nano python curl zip unzip …`) and install what is missing,
2. ask for **storage permission**,
3. ask for your **banner text**, **nickname**, **name** and a **theme**,
4. offer a **Nerd Font** so icons look right,
5. set up zsh and bash (your old `.zshrc`/`.bashrc` are backed up) and start the new shell.

Options: `--yes` (no questions) · `--name X` · `--nick X` · `--banner X` · `--theme X` · `--no-font` · `--no-plugins`

## 📸 Screenshots

<table>
  <tr>
    <td align="center"><b>Startup screen</b><br><img src="docs/images/startup-2.jpg" width="330"></td>
    <td align="center"><b>New colours every time</b><br><img src="docs/images/banner-colors.jpg" width="330"></td>
  </tr>
  <tr>
    <td align="center"><b>Smart navigation and <code>ls</code> with icons</b><br><img src="docs/images/commands.jpg" width="330"></td>
    <td align="center"><b>Settings (<code>im config</code>)</b><br><img src="docs/images/config.jpg" width="330"></td>
  </tr>
</table>

<div align="center">

**IM Edit — the tappable shortcut bar**

<img src="docs/images/imedit.jpg" width="520" alt="IM Edit with the bottom shortcut bar">

</div>

## 🖥️ Startup screen and prompt

When Termux opens you see your banner (random gradient), a greeting and a device panel:

```
 ╭─ Good morning, IMRAN · Fri, 04 Dec
 │ Device   Infinix X6836
 │ Android  Android 13 (API 33)
 │ CPU      Mediatek MT6769 · 8 cores · aarch64
 │ RAM      ██████░░░░  58%  4.3G/7.5G
 ╰ Storage  ███████░░░  69%  75.0G/107.7G
```

The prompt:

```
┏─[nick〄name]-[sd/projects/app]-(main)
┗─❯❯❯
```

- `nick` = your nickname, `name` = your name, the separator `〄` can be changed (`PROMPT_SEP`).
- Long paths are shortened, internal storage shows as `sd`, the git branch is read without slowing the prompt.
- A failed command shows `✘ code` and turns the arrows red.
- Colours: `PROMPT_COLOR=random` (new colours each session) · `rainbow` (new colours every prompt) · `theme`.
- Banner colours: `BANNER_COLOR=random` · `cycle` · `theme`.

## ⚡ Commands

Every command has up to three names. They all do the same thing.

| What it does | Termux | IM Short | IM Full |
|---|---|---|---|
| Create folder / file | `mkdir` / `touch` | `mk Project` · `mk app/src/main.py` | `make …` |
| Copy | `cp -r` | `cp A B` | `copy A B` |
| Move / rename | `mv` | `mv A B` | `move A B` |
| Delete | `rm -rf` | `rm Project` | `remove Project` |
| Current folder | `pwd` | `pwd` | `where` |
| List with icons | `ls` | `ls` · `la` · `ll` · `tree` | `list` |
| Go to folder | `cd` | `cd dl` · `cd sd` | `goto download` |
| Show file | `cat` | `cat f` | `read f` |
| Edit file | `nano` | `ed f` | `edit f` |
| Find files | `find` | `fd *.txt` | `find *.txt` |
| Search text | `grep` | `gp hello f` | `search hello f` |
| ZIP | `zip -r` | `zip a.zip dir` | `compress a.zip dir` |
| Extract | `unzip` | `uz a.zip` | `extract a.zip` |
| Python | `python` | `py app.py` · `py s 8000` · `py stop` | `python server 8000` |
| Packages | `pkg` | `pkg install git` | `package install git` |
| Git | `git` | `gt clone user/repo` | `git …` |
| Clear | `clear` | `cls` | `clearscreen` |
| History | `history` | `his` · `his 20` · `his word` | `history` |
| Help | `--help` | `help mk` | `help make` |
| Update | `pkg upgrade` | `up s` | `up system` |

➡️ Full details and examples: **[docs/COMMANDS.md](docs/COMMANDS.md)** — or type `help commands` in Termux.

### 🧭 Smart navigation

| Type | Goes to |
|---|---|
| `cd sd` | internal storage `/storage/emulated/0` |
| `cd dl` | Download |
| `cd doc` | Documents |
| `cd pic` | Pictures |
| `cd mus` | Music |
| `cd vid` | Movies |
| `cd dcim` | Camera |
| `cd home` | `~` |
| `cd @work` | a bookmark (`mark work` saves the current folder) |
| `..` `...` `....` | up one / two / three folders |

A real folder with the same name always wins. Typing just a folder name enters it.

### 🛡️ Safety

- `rm Project` asks before removing a folder. `/`, home, internal storage and system folders are **never** deleted.
- `im config set SAFE_DELETE on` → `rm` moves things to a trash; `trash` lists, `trash restore` brings them back.
- Real tools keep working: `make` runs GNU make when there is a Makefile, `find . -name x` is the normal find, `cd`, `read` and friends behave normally inside scripts and plugins.

### 🧰 Termux helpers

| Command | Purpose |
|---|---|
| `mark work` · `j work` · `cd @work` | bookmark folders, jump from anywhere |
| `trash` · `trash restore 2` | undo deletes |
| `wake on` / `wake off` | keep Termux alive with the screen off |
| `batt` | battery level |
| `myip` · `wx dhaka` · `calc 12*7+3` | IP address, weather, calculator |
| `note buy data` · `note` | tiny notebook |
| `clean` | free package, pip and npm cache |
| `cb file` | clipboard copy / paste (needs `termux-api`) |
| `mkcd` · `bk` · `sz` · `op` · `get` | make+enter folder, backup copy, size, open, download |

## ✏️ IM Edit — the built-in editor

`ed file` or `edit file` opens **IM Edit**. `nano file` still opens nano.

- **Tappable bottom bar** — `Save · Undo · Redo · Find · Copy · Paste · Exit · More` (More: `Cut · All · Select · Repl · Go · Cmnt · Help`).
- **Select without Shift**: tap `Select` (or `Ctrl+B`), then move or tap.
- Syntax colours, auto-indent, line numbers, find / replace, go to line, comment toggle.
- Unsaved work is **recovered after a crash**; saving is atomic; CRLF files are kept as they are.
- Colours follow your theme.

| Shortcut | Action | Shortcut | Action |
|---|---|---|---|
| `Ctrl+S` | Save + exit | `Ctrl+F` | Find (`F3` next) |
| `Ctrl+O` | Save, stay | `Ctrl+R` | Replace |
| `Ctrl+Q` | Exit (asks to save) | `Ctrl+G` | Go to line |
| `Ctrl+Z` | Undo | `Ctrl+A` | Select all |
| `Ctrl+Y` | Redo | `Ctrl+C` `X` `V` | Copy · Cut · Paste |
| `Ctrl+/` | Comment | `Ctrl+B` | Select mode |
| `F1` / `Ctrl+H` | Help | `F2` | Line numbers |

More: **[docs/EDITOR.md](docs/EDITOR.md)**. Switch editors any time: `im config set EDITOR_CMD nano`.

## 🧩 Your own commands

Run `im cmd`, write one rule per line, save — it reloads by itself. The file starts empty.

```text
mk=make
make=mkdir
cp=copy
copy=cp
ed=edit
edit=nano
gs=git status
```

A name can point to any Termux / short / full name, or to a normal command line.

## 🎨 Themes

`im theme` lists them, `im theme ocean` switches.

| Theme | Look |
|---|---|
| `neon` | cyan, blue and magenta (default) |
| `ocean` | calm blues and teals |
| `matrix` | hacker green |
| `sunset` | orange, pink and purple |
| `dracula` | purple, pink and cyan |
| `mono` | clean grayscale |

Your own theme: copy a file from `themes/` to `~/.config/im-termux-pro/themes/NAME.theme`.

## ⚙️ Settings

```bash
im config                          # list everything
im config set PROMPT_COLOR rainbow # change one
im nick rony · im name "Imran" · im banner IMRAN
```

Most useful keys: `BANNER_COLOR` · `PROMPT_COLOR` · `PROMPT_SEP` · `PROMPT_TIME` · `SAFE_DELETE` · `LS_STYLE` · `EDITOR_CMD` · `EDITOR_SAVE_EXIT` · `SHOW_INFO` · `TIPS` · `UPDATE_CHECK`.
Everything is explained in **[docs/CONFIG.md](docs/CONFIG.md)** (or `help config`).

## 🔄 Update

```bash
up s          # or: up system   → core, commands, themes, packages and config migration
up core       # only the tool
up pkg        # only Termux packages
up check      # is a new version available?
```

Settings, commands, bookmarks and notes live in `~/.config/im-termux-pro` and are never overwritten.
Before re-installing Termux: `im backup`, afterwards `im restore`.

## 📚 Help inside Termux

```bash
help            # the complete manual (also: im help)
help editor     # one topic: commands nav editor tool config themes custom update tips
help mk         # one command
im list         # all command names
im doctor       # health check   (im doctor fix → installs what is missing)
```

## 🧱 The `im` tool

`im cmd` · `im help` · `im list` · `im edit` · `im theme` · `im name` · `im nick` · `im banner` · `im config` · `im info` · `im keys` · `im backup` · `im restore` · `im update` · `im doctor` · `im reload` · `im about` · `im uninstall`

`im keys` installs a better extra-keys row (`ESC TAB CTRL ALT ← ↑ ↓ →`, `/ - ~ | HOME END PGUP PGDN`); `im keys reset` undoes it.

## ❓ FAQ

<details>
<summary><b>Icons in <code>ls</code> look broken</b></summary>

Install the bundled Nerd Font: run `install.sh` again and answer **y** to the font question.
</details>

<details>
<summary><b><code>ed</code> still opens nano</b></summary>

Run `pkg install python`, then `im config set EDITOR_CMD im`, then open a new session.
</details>

<details>
<summary><b><code>cd dl</code> says the folder is not found</b></summary>

Allow storage access: `termux-setup-storage`.
</details>

<details>
<summary><b>The bottom bar of IM Edit does not react to taps</b></summary>

Use the keyboard shortcuts (or the extra-keys row). To switch tap support off: `im config set EDITOR_MOUSE off`.
</details>

<details>
<summary><b>I do not want the banner or the panel</b></summary>

`im config set SHOW_BANNER off` · `im config set SHOW_INFO off`
</details>

<details>
<summary><b>How do I remove it?</b></summary>

`im uninstall` — it cleans `.zshrc`/`.bashrc`, removes the program and asks before deleting your settings.
</details>

## 🗂️ Project structure

```text
im-termux-pro/
├── install.sh            installer (animation, dependency check, setup)
├── uninstall.sh
├── init.sh               loaded by .zshrc / .bashrc
├── bin/im                the `im` command
├── lib/
│   ├── core.sh           settings, themes, helpers
│   ├── sysinfo.sh        device information
│   ├── banner.sh         banner and startup panel
│   ├── prompt.sh         prompt and colours
│   ├── commands.sh       smart commands
│   ├── help.sh           help and manual
│   ├── update.sh         updater
│   ├── migrate.sh        config migration
│   └── editor/imedit.py  IM Edit
├── themes/               neon ocean matrix sunset dracula mono
├── defaults/config.default
├── assets/               fonts and figlet font
└── docs/                 COMMANDS.md · EDITOR.md · CONFIG.md · images
```

## 👤 Developer & Links

| | |
|---|---|
| **Developer** | **IM AL IMRAN S** |
| 🌐 Website | https://imalimrans.pages.dev |
| 📝 Blog post / project page | https://imalimrans.pages.dev/im-termux-pro |
| 🐙 GitHub profile | https://github.com/IMALIMRANS |
| 📦 Repository | https://github.com/IMALIMRANS/im-termux-pro |
| ▶️ YouTube | https://youtube.com/@imalimrans |

## 🤝 Contributing

Contributions are welcome: fork, change, open a pull request. Keep `lib/*.sh` compatible with **both bash and zsh**, and run `bash -n` on shell files and `python3 -m py_compile lib/editor/imedit.py` before you send changes.
Ideas, bugs and feature requests: [open an issue](https://github.com/IMALIMRANS/im-termux-pro/issues).

## 📄 License and credits

- Code: [MIT](LICENSE) © IM AL IMRAN S
- Font: *MesloLGS NF* (Meslo LG, Apache-2.0, patched with Nerd Font glyphs) — see [assets/fonts/NOTICE.md](assets/fonts/NOTICE.md)
- Banner font: *ASCII Shadow* FIGlet font

<div align="center">

If IM Termux Pro helps you, give the repository a ⭐ and subscribe on [YouTube](https://youtube.com/@imalimrans).

</div>
