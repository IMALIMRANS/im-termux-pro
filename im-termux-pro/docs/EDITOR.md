# IM Edit

IM Edit is the built-in editor of IM Termux Pro. It opens with `ed` or `edit` (also `im edit file`, `im cmd`, `im config edit`).
`nano` is untouched and still opens nano. It is written in Python (curses) — the installer adds `python`.

```text
ed note.txt        open a file (missing folders are created)
ed +25 app.py      open at line 25
```

![IM Edit](images/imedit.jpg)

## Bottom bar (tap it)

| Page 1 | Save · Undo · Redo · Find · Copy · Paste · Exit · More |
|---|---|
| **Page 2** | **Cut · All · Select · Repl · Go · Cmnt · Help · Back** |

Narrow screens use short labels automatically. Tap text to move the cursor; the mouse wheel scrolls.

## Keyboard

| Key | Action |
|---|---|
| `Ctrl+S` | Save and exit (`EDITOR_SAVE_EXIT off` = save only) |
| `Ctrl+O` | Save, stay in the editor |
| `Ctrl+Q` | Exit — asks *save / discard / cancel* |
| `Ctrl+Z` / `Ctrl+Y` | Undo / Redo |
| `Ctrl+F` | Find (`F3` or `Ctrl+N` = next) |
| `Ctrl+R` | Replace — `y` yes · `n` skip · `a` all · `q` stop |
| `Ctrl+G` | Go to line (`12` or `12:5`) |
| `Ctrl+A` | Select all |
| `Ctrl+C` / `Ctrl+X` / `Ctrl+V` | Copy / Cut / Paste |
| `Ctrl+/` | Comment / uncomment line or selection |
| `Ctrl+B` | Select mode (no Shift needed) |
| `Ctrl+D` / `Ctrl+K` | Duplicate / delete line |
| `Tab` / `Shift+Tab` | Indent / unindent (works on a selection) |
| `F1` or `Ctrl+H` | Help |
| `F2` | Line numbers on / off |
| `Esc` | Clear selection |
| `Home` `End` `PgUp` `PgDn` | Move |

## Selecting on a phone

1. Tap **Select** (More → Select) or press `Ctrl+B`.
2. Move with the arrow keys, or tap where the selection should end.
3. Copy, Cut, or just type to replace the selection.

Copy or Cut with nothing selected works on the **whole line**. With `termux-api` installed, Copy/Paste also use the system clipboard.

## Safety

- Saving writes a temporary file first, then replaces the original.
- Unsaved work is saved in the background; after a crash or when Android closes Termux, IM Edit offers to recover it next time.
- Windows line endings (CRLF) and files without a final newline are kept as they are.
- Binary files are refused.

## Settings

| Key | Values | Meaning |
|---|---|---|
| `EDITOR_CMD` | `im` · `nano` · `micro` · `vim` | which editor `ed`/`edit` opens |
| `EDITOR_TABSIZE` | 1–8 | tab width (default 4) |
| `EDITOR_NUMS` | `auto` · `on` · `off` | line numbers |
| `EDITOR_SAVE_EXIT` | `on` · `off` | `Ctrl+S` also exits |
| `EDITOR_AUTOINDENT` | `on` · `off` | keep indentation on Enter |
| `EDITOR_HIGHLIGHT` | `on` · `off` | code colours |
| `EDITOR_MOUSE` | `on` · `off` | tap and wheel support |

Example: `im config set EDITOR_SAVE_EXIT off`.

## Languages with comment toggle and colours

Python, shell, JavaScript/TypeScript, C/C++, Java, Kotlin, Go, Rust, PHP, Lua, SQL, YAML, TOML, INI/conf, HTML/XML, CSS, Markdown and more (by file extension or `#!` line).
