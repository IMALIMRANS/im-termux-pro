# Command reference

Every command has a **Termux** name, an **IM short** name and an **IM full** name. In Termux you can also type `help <command>`
or `help commands`. Add your own names with `im cmd`.

## Files and folders

| Command | Examples | Notes |
|---|---|---|
| `mk` / `make` | `mk Project` · `mk note.txt` · `mk app/src/main.py` | Creates missing parent folders. A name with a dot becomes a file. Force with `-d` (folder) / `-f` (file). In a folder with a Makefile, `make` runs GNU make. |
| `cp` / `copy` | `cp note.txt backup.txt` · `cp Project Project_Backup` | Folders are copied without `-r`. |
| `mv` / `move` | `mv note.txt docs/note.txt` · `mv Project Backup` | Missing destination folders are created. |
| `rm` / `remove` | `rm note.txt` · `rm Project` | Folders ask for confirmation. Protected paths are never deleted. Real flags (`rm -rf x`) pass straight to `rm`. |
| `trash` | `trash` · `trash restore 2` · `trash empty` | Needs `SAFE_DELETE on`. |
| `bk` / `backup` | `bk note.txt` | Makes `note.txt.bak-YYYYmmdd-HHMMSS`. |
| `sz` / `size` | `sz Project` | Size of files and folders. |
| `mkcd` | `mkcd newdir` | Create a folder and enter it. |

## Looking around

| Command | Examples | Notes |
|---|---|---|
| `pwd` / `where` | `where` | `where git` behaves like the shell builtin. |
| `ls` / `list` | `ls` · `list Download` | Icons, colours, size and date. Layout: `LS_STYLE auto/short/long`. |
| `la` · `ll` · `tree` | `la` · `ll` · `tree` | Hidden files · every detail · folder tree. |
| `cat` / `read` | `cat note.txt` · `read note.txt` | Uses `bat` if installed. |
| `ed` / `edit` | `ed note.txt` · `ed +25 app.py` | Opens IM Edit. See [EDITOR.md](EDITOR.md). |
| `fd` / `find` | `fd *.txt` · `find report` | Without a wildcard the name is matched anywhere. Normal `find . -name x` still works. |
| `gp` / `search` | `gp hello note.txt` · `gp hello` | Without a file, searches the current folder recursively. |

## Navigation

| Command | Goes to |
|---|---|
| `cd sd` / `goto storage` | internal storage |
| `cd dl` / `goto download` | Download |
| `cd doc` | Documents |
| `cd pic` | Pictures |
| `cd mus` | Music |
| `cd vid` | Movies |
| `cd dcim` | Camera |
| `cd home` / `goto home` | `~` |
| `cd cfg` | IM Termux Pro settings folder |
| `cd @name` · `j name` | bookmark |
| `mark name` · `mark` · `mark -d name` | create / list / delete bookmarks |
| `..` `...` `....` | up 1 / 2 / 3 levels |

## Archives

| Command | Examples |
|---|---|
| `zip` / `compress` | `zip backup.zip Project` · `compress Project` (→ `Project.zip`) · `compress a.tar.gz dir` |
| `uz` / `extract` | `uz backup.zip` · `extract a.tar.gz` · `extract a.zip outdir` (zip, tar.gz, tar.xz, gz, 7z, rar) |

## Development

| Command | Examples | Notes |
|---|---|---|
| `py` / `python` | `py app.py` · `py s 8000` · `py stop` · `python server 8000` · `python stop server` | The web server runs in the background and prints its address. |
| `gt` | `gt` (status) · `gt clone user/repo` | `gt clone user/repo` expands to the full GitHub URL; other `gt` commands go to git. |
| `pkg` / `package` | `pkg install git` · `package update` | |
| `get` / `download` | `get <url>` · `get <url> name.zip` | |
| `op` / `open` | `op file.pdf` · `op https://example.com` | Needs `termux-tools`. |

## Tools

| Command | Purpose |
|---|---|
| `wake on` / `wake off` | keep Termux running with the screen off |
| `batt` | battery level |
| `myip` · `myip -l` | public + local IP · local only |
| `wx` / `weather` | `wx dhaka` |
| `calc` | `calc 12*7+3` · `calc "sqrt(16)+pi"` |
| `note` | `note text` · `note` · `note -d 2` · `note -c` |
| `clean` | free package, pip and npm cache |
| `cb` / `clip` | `cb file` · `cb some text` · `cat f \| cb` · `cb` (paste) — needs `termux-api` |

## Shell

| Command | Purpose |
|---|---|
| `cls` / `clearscreen` | clear the screen |
| `his` | `his` · `his 20` · `his word` |
| `help` | `help` (complete manual) · `help editor` · `help mk` |
| `up` | `up s` · `up system` · `up core` · `up pkg` · `up cfg` · `up check` |

## Your own names

`im cmd` opens an empty file. One rule per line:

```text
mk=make        # short name for an IM command
make=mkdir     # any Termux/short/full name works as the target
cp=copy
copy=cp        # circular rules are fine
gs=git status  # plain command lines work too
```

Rules are loaded again as soon as you save.
