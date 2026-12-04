# Settings

```bash
im config                      # show all
im config get THEME            # one value
im config set KEY VALUE        # change (applies immediately)
im config edit                 # open the file in IM Edit
im config reset                # back to defaults
```

The file is `~/.config/im-termux-pro/config`. Updates add new keys but never overwrite yours.

## Identity

| Key | Default | Meaning |
|---|---|---|
| `NAME` | `User` | your name (`im name X`) |
| `NICK` | `user` | nickname in the prompt (`im nick X`) |
| `BANNER` | `IM` | banner text, 1–16 characters (`im banner X`) |
| `THEME` | `neon` | see `im theme` |

## Startup screen

| Key | Values | Meaning |
|---|---|---|
| `SHOW_BANNER` | `on` `off` | the big banner |
| `SHOW_INFO` | `on` `off` | the device panel |
| `SHOW_BATTERY` | `on` `off` | battery row (only when Android allows reading it) |
| `SHOW_UPTIME` | `on` `off` | uptime row |
| `CLEAR_ON_START` | `on` `off` | clear the screen first |
| `BANNER_ALIGN` | `center` `left` | |
| `BANNER_COLOR` | `random` `cycle` `theme` | new gradient every time · next gradient · theme colours |
| `TIPS` | `on` `off` | one useful tip at startup |
| `UPDATE_CHECK` | `on` `off` | check GitHub once a day and show a one-line notice |

## Prompt

| Key | Values | Meaning |
|---|---|---|
| `PROMPT_COLOR` | `random` `rainbow` `theme` | new colours each session · each prompt · theme colours |
| `PROMPT_SEP` | any text (default `〄`) | between nickname and name |
| `PROMPT_TIME` | `on` `off` | clock at the end of the first line |
| `PROMPT_GIT` | `on` `off` | git branch |

## Files and listing

| Key | Values | Meaning |
|---|---|---|
| `CONFIRM_DELETE` | `on` `off` | ask before deleting a folder |
| `SAFE_DELETE` | `on` `off` | `rm` moves to the trash (`trash restore` brings it back) |
| `LS_STYLE` | `auto` `short` `long` | layout of `ls` |
| `AUTOCD` | `on` `off` | type a folder name to enter it |

## Editor

| Key | Values |
|---|---|
| `EDITOR_CMD` | `im` `nano` `micro` `vim` |
| `EDITOR_TABSIZE` | `1`–`8` |
| `EDITOR_NUMS` | `auto` `on` `off` |
| `EDITOR_SAVE_EXIT` | `on` `off` |
| `EDITOR_AUTOINDENT` | `on` `off` |
| `EDITOR_HIGHLIGHT` | `on` `off` |
| `EDITOR_MOUSE` | `on` `off` |

## Other files in `~/.config/im-termux-pro/`

| File | Purpose |
|---|---|
| `commands.txt` | your own commands (`im cmd`) |
| `bookmarks.txt` | folders saved with `mark` |
| `notes.txt` | notes from `note` |
| `themes/` | your own `.theme` files |

`im backup` saves all of this to internal storage; `im restore` loads it back.
