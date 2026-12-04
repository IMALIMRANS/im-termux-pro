# shellcheck shell=bash
# IM Termux Pro - built-in help (bash + zsh compatible).

# Sets H_DESC H_T (Termux) H_S (IM short) H_F (IM full) H_N (notes) for an id.
_im_help_set() {
  H_DESC= H_T= H_S= H_F= H_N=
  case $1 in
    mk)  H_DESC='Create folders and files'
         H_T='mkdir Project | touch note.txt'
         H_S='mk Project | mk note.txt | mk app/src/main.py'
         H_F='make Project | make app/src/main.py'
         H_N='Missing parent folders are created. A name with a dot becomes a file; force it with -d (folder) or -f (file). Inside a folder with a Makefile, make still runs GNU make.' ;;
    cp)  H_DESC='Copy files and folders'
         H_T='cp note.txt backup.txt | cp -r Project Project_Backup'
         H_S='cp note.txt backup.txt | cp Project Project_Backup'
         H_F='copy note.txt backup.txt'
         H_N='Folders are copied automatically - no -r needed.' ;;
    mv)  H_DESC='Move or rename'
         H_T='mv note.txt docs/note.txt | mv Project Backup'
         H_S='mv note.txt docs/note.txt'
         H_F='move note.txt docs/note.txt'
         H_N='Missing destination folders are created for you.' ;;
    rm)  H_DESC='Delete files and folders'
         H_T='rm note.txt | rm -rf Project'
         H_S='rm note.txt | rm Project'
         H_F='remove note.txt | remove Project'
         H_N='Folders need no -rf, but you are asked to confirm (turn off: im config set CONFIRM_DELETE off). Home, storage and system paths are never deleted.' ;;
    pwd) H_DESC='Show the current folder'
         H_T='pwd'; H_S='pwd'; H_F='where'
         H_N='where <command> still works like the shell builtin.' ;;
    ls)  H_DESC='List files with icons, colours and details'
         H_T='ls'; H_S='ls | la (hidden) | ll (all details) | tree'
         H_F='list | list Download'
         H_N='Icons need a Nerd Font (the installer offers one). Layout: im config set LS_STYLE auto|short|long' ;;
    cd)  H_DESC='Go to a folder - with shortcuts'
         H_T='cd Download | cd /storage/emulated/0 | cd ~'
         H_S='cd dl | cd sd | cd home | cd doc | cd pic | cd mus | cd vid | cd dcim'
         H_F='goto download | goto storage | goto home'
         H_N='sd = internal storage, dl = Download, doc = Documents, pic = Pictures, mus = Music, vid = Movies, dcim = Camera, cfg = IM settings. A real folder with the same name always wins. .. ... .... go up.' ;;
    cat) H_DESC='Show what is inside a file'
         H_T='cat note.txt'; H_S='cat note.txt'; H_F='read note.txt'
         H_N='Uses bat when it is installed.' ;;
    ed)  H_DESC='IM Edit - the built-in phone-friendly editor'
         H_T='nano note.txt   (nano still opens nano)'; H_S='ed note.txt | ed +25 app.py'; H_F='edit note.txt'
         H_N='Tap the bottom bar (Save Undo Redo Find Copy Paste Exit, More = Cut All Select Repl Go Cmnt Help). Ctrl+S save+exit, Ctrl+Q exit, Ctrl+Z/Y undo/redo, Ctrl+F find, Ctrl+R replace, Ctrl+G go to line, Ctrl+/ comment, F1 help. Switch editor: im config set EDITOR_CMD nano' ;;
    fd)  H_DESC='Find files and folders'
         H_T='find . -name "*.txt"'; H_S='fd *.txt | fd report'; H_F='find *.txt'
         H_N='No wildcard? The name is matched anywhere. Add a folder at the end to search there. Normal find syntax (find . -name x) still works.' ;;
    gp)  H_DESC='Search for text inside files'
         H_T='grep "hello" note.txt'; H_S='gp hello note.txt'; H_F='search hello note.txt'
         H_N='Without a file it searches the current folder and everything below.' ;;
    zip) H_DESC='Make a ZIP archive'
         H_T='zip -r backup.zip Project'; H_S='zip backup.zip Project'; H_F='compress backup.zip Project'
         H_N='Folders are included automatically. compress Project makes Project.zip. .tar.gz also works.' ;;
    uz)  H_DESC='Extract an archive'
         H_T='unzip backup.zip'; H_S='uz backup.zip'; H_F='extract backup.zip'
         H_N='Handles zip, tar.gz, tar.xz, gz, 7z and rar. Choose where to extract: extract a.zip out' ;;
    py)  H_DESC='Run Python and start a local web server'
         H_T='python app.py | python -m http.server 8000 | pkill -f http.server'
         H_S='py app.py | py s 8000 | py stop'
         H_F='python app.py | python server 8000 | python stop server'
         H_N='The server runs in the background and shows its address.' ;;
    pkg) H_DESC='Install and update packages'
         H_T='pkg install git | pkg update | pkg upgrade'
         H_S='pkg install git'; H_F='package install git | package update | package upgrade'
         H_N= ;;
    gt)  H_DESC='Git helper'
         H_T='git clone https://github.com/user/project.git'
         H_S='gt clone user/project | gt (same as git status)'
         H_F='git clone https://github.com/user/project.git'
         H_N='gt clone user/repo expands to the full GitHub address. Any other gt command is passed to git.' ;;
    cls) H_DESC='Clear the screen'
         H_T='clear'; H_S='cls'; H_F='clearscreen' ;;
    his) H_DESC='Show earlier commands'
         H_T='history'; H_S='his | his 20 | his git'; H_F='history'
         H_N='his <word> filters the list.' ;;
    help) H_DESC='Explain a command'
         H_T='<command> --help'; H_S='help mk'; H_F='help make'
         H_N='help alone shows all commands.' ;;
    mkcd) H_DESC='Create a folder and go inside'
         H_T='mkdir X && cd X'; H_S='mkcd X' ;;
    bk)  H_DESC='Make a time-stamped backup copy'
         H_T='cp note.txt note.txt.bak'; H_S='bk note.txt'; H_F='backup note.txt' ;;
    sz)  H_DESC='Show the size of files and folders'
         H_T='du -sh Project'; H_S='sz Project'; H_F='size Project' ;;
    op)  H_DESC='Open a file or link with another app'
         H_T='termux-open file.pdf'; H_S='op file.pdf | op https://example.com'; H_F='open file.pdf' ;;
    get) H_DESC='Download a file'
         H_T='curl -LO <url>'; H_S='get <url> [name]'; H_F='download <url> [name]' ;;
    la|ll|tree) H_DESC='Listing shortcuts'
         H_S='la = list with hidden files | ll = every detail | tree = folder tree'
         H_N='These use lsd when it is installed.' ;;
    up)  H_DESC='Update IM Termux Pro from GitHub'
         H_T='pkg update && pkg upgrade'; H_S='up s'; H_F='up system'
         H_N='up s runs everything: core, commands, themes, packages and config migration. Single parts: up core | up pkg | up check.' ;;
    trash) H_DESC='Trash and undo (needs SAFE_DELETE on)'
         H_T='-'; H_S='trash | trash restore 2 | trash empty'
         H_N='Turn on:  im config set SAFE_DELETE on  - then rm moves things to the trash instead of deleting them.' ;;
    mark) H_DESC='Bookmark the current folder'
         H_T='-'; H_S='mark work | mark   (list) | mark -d work'; H_F='then:  j work | cd @work'
         H_N='No more long paths: bookmark a folder once, jump to it from anywhere.' ;;
    jump) H_DESC='Jump to a bookmarked folder'
         H_T='-'; H_S='j work | j (list)'; H_F='jump work' ;;
    myip) H_DESC='Show your local and public IP'
         H_T='ip route / curl ifconfig.me'; H_S='myip | myip -l (local only)' ;;
    wx)  H_DESC='Weather in the terminal'
         H_T='curl wttr.in/dhaka'; H_S='wx dhaka | wx'; H_F='weather dhaka' ;;
    calc) H_DESC='Quick calculator'
         H_T='echo "12*7+3" | bc'; H_S='calc 12*7+3 | calc sqrt(2)*pi'
         H_N='Works without installing bc. Supports sqrt sin cos exp log int pi.' ;;
    note) H_DESC='Tiny notebook'
         H_T='-'; H_S='note buy data pack | note (show) | note -d 2 | note -c' ;;
    clean) H_DESC='Free space: package cache, pip/npm cache, old logs'
         H_T='pkg clean'; H_S='clean' ;;
    wake) H_DESC='Keep Termux running with the screen off'
         H_T='termux-wake-lock'; H_S='wake on | wake off'
         H_N='Use it before long downloads, servers and builds.' ;;
    batt) H_DESC='Battery level'
         H_T='termux-battery-status'; H_S='batt'
         H_N='Uses the system file when readable; otherwise needs termux-api.' ;;
    cb)  H_DESC='Clipboard copy / paste'
         H_T='termux-clipboard-set / -get'; H_S='cb note.txt | cb some text | cat f | cb | cb (paste)'; H_F='clip note.txt'
         H_N='Needs  pkg install termux-api  and the Termux:API app.' ;;
    *) return 1 ;;
  esac
}

_im_help() {
  _im_help_set "$1" || { im_err "No help for '$1'."; return 1; }
  im_cols
  printf '\n %s%s%s  %s- %s%s\n' "$IM_C_BOLD$IM_C_ACCENT" "$1" "$IM_C_RST" "$IM_C_DIM" "$H_DESC" "$IM_C_RST"
  [ -n "$H_T" ] && _im_hang "  Termux   " "  ${IM_C_LABEL}Termux  ${IM_C_RST} " "$H_T"
  [ -n "$H_S" ] && _im_hang "  IM Short " "  ${IM_C_LABEL}IM Short${IM_C_RST} " "$H_S" "$IM_C_OK"
  [ -n "$H_F" ] && _im_hang "  IM Full  " "  ${IM_C_LABEL}IM Full ${IM_C_RST} " "$H_F" "$IM_C_OK"
  [ -n "$H_N" ] && _im_hang "  Note     " "  ${IM_C_LABEL}Note    ${IM_C_RST} " "$H_N"
  printf '\n'
}

_im_help_index() {
  local c=$IM_C_ACCENT r=$IM_C_RST v=$IM_C_VALUE d=$IM_C_DIM
  printf '\n %s%s%s  %scommands%s   %s(help <name> for details)%s\n' "$IM_C_BOLD$c" "IM Termux Pro" "$r" "$d" "$r" "$d" "$r"
  printf '  %sFiles   %s %smk cp mv rm bk sz mkcd%s\n' "$IM_C_LABEL" "$r" "$v" "$r"
  printf '  %sBrowse  %s %sls la ll tree cd pwd cat ed%s\n' "$IM_C_LABEL" "$r" "$v" "$r"
  printf '  %sSearch  %s %sfd gp%s\n' "$IM_C_LABEL" "$r" "$v" "$r"
  printf '  %sArchive %s %szip uz%s\n' "$IM_C_LABEL" "$r" "$v" "$r"
  printf '  %sDev     %s %spy gt pkg get op%s\n' "$IM_C_LABEL" "$r" "$v" "$r"
  printf '  %sTools   %s %smyip wx calc note clean wake batt cb%s\n' "$IM_C_LABEL" "$r" "$v" "$r"
  printf '  %sFolders %s %smark j trash  cd @name%s\n' "$IM_C_LABEL" "$r" "$v" "$r"
  printf '  %sShell   %s %scls his help up%s\n' "$IM_C_LABEL" "$r" "$v" "$r"
  printf '  %sGo to   %s %scd sd | dl | doc | pic | mus | vid | home%s\n' "$IM_C_LABEL" "$r" "$v" "$r"
  printf '  %sTool    %s %sim help%s  %s(settings, themes, update, your own commands)%s\n\n' "$IM_C_LABEL" "$r" "$v" "$r" "$d" "$r"
}

# Full cheat-sheet: Termux name -> IM short -> IM full
_IM_TABLE='
mkdir/touch|mk|make|create folder / file
cp|cp|copy|copy
mv|mv|move|move / rename
rm|rm|remove|delete
pwd|pwd|where|current folder
ls|ls|list|list with icons
ls -A|la|-|list hidden
ls -l|ll|-|all details
-|tree|-|folder tree
cd|cd|goto|go to folder
cat|cat|read|show file
nano|ed|edit|IM Edit editor
find|fd|find|find files
grep|gp|search|search text
zip|zip|compress|make zip
unzip|uz|extract|extract
python|py|python|run / server
pkg|pkg|package|packages
git|gt|git|git
clear|cls|clearscreen|clear screen
history|his|history|history
--help|help|help|help
-|mkcd|-|mkdir + cd
-|bk|backup|backup copy
du -sh|sz|size|size
termux-open|op|open|open file/url
curl -LO|get|download|download
pkg upgrade|up s|up system|update IM
-|mark|-|bookmark folder
-|j|jump|go to bookmark
-|trash|-|undo deletes
-|myip|-|local/public IP
curl wttr.in|wx|weather|weather
bc|calc|-|calculator
-|note|-|quick notes
pkg clean|clean|-|free space
termux-wake-lock|wake|-|stay awake
termux-battery|batt|-|battery
termux-clipboard|cb|clip|clipboard
'

im_list_table() {
  local t s f d dw
  im_cols
  dw=$(( IM_W - 32 )); [ "$dw" -lt 6 ] && dw=6
  printf '\n %s%-11s %-6s %-10s%s\n' "$IM_C_BOLD$IM_C_ACCENT" "Termux" "Short" "Full" "$IM_C_RST"
  while IFS='|' read -r t s f d; do
    [ -z "$t" ] && continue
    printf ' %s%-11s%s %s%-6s%s %s%-10s%s %s%s%s\n' "$IM_C_DIM" "${t:0:11}" "$IM_C_RST" "$IM_C_OK" "$s" "$IM_C_RST" "$IM_C_VALUE" "$f" "$IM_C_RST" "$IM_C_DIM" "${d:0:$dw}" "$IM_C_RST"
  done <<<"$_IM_TABLE"
  printf '\n %sYour own names: %sim cmd%s\n\n' "$IM_C_DIM" "$IM_C_LABEL" "$IM_C_RST"
}

# ======================================================================
#  Full manual:  help  |  im help  |  help <topic>
# ======================================================================
_m_h() { # section title
  printf '\n %s━━ %s%s %s━━%s\n' "$IM_C_BORDER" "$IM_C_BOLD$IM_C_ACCENT" "$1" "$IM_C_RST$IM_C_BORDER" "$IM_C_RST"
}
# print "prefix text" wrapped to the screen with a hanging indent
# usage: _im_hang PLAIN_PREFIX COLOURED_PREFIX TEXT [TEXT_COLOUR]
_im_hang() {
  local pad w line n=0 tc=${4-}
  pad=$(printf '%*s' "${#1}" '')
  w=$(( ${IM_W:-48} - ${#1} - 1 )); [ "$w" -lt 16 ] && w=16
  printf '%s\n' "$3" | fold -s -w "$w" | while IFS= read -r line; do
    if [ "$n" = 0 ]; then printf '%s%s%s%s\n' "$2" "$tc" "$line" "$IM_C_RST"
    else printf '%s%s%s%s\n' "$pad" "$tc" "$line" "$IM_C_RST"; fi
    n=$((n+1))
  done
}
_m_r() {
  local plain
  plain=$(printf '  %-17s ' "$1")
  _im_hang "$plain" "  ${IM_C_OK}$(printf '%-17s' "$1")${IM_C_RST} " "$2"
}
_m_t() { _im_hang "  " "  " "$1" "$IM_C_DIM"; }

_im_man_head() {
  printf '\n %s%s%s %sv%s%s\n' "$IM_C_BOLD$IM_C_ACCENT" "IM Termux Pro" "$IM_C_RST" "$IM_C_DIM" "$IM_VERSION" "$IM_C_RST"
  _m_t "Open-source, phone-friendly Termux shell."
  _m_t "help <topic>:  commands nav editor tool"
  _m_t "               config themes custom update tips"
  _m_t "help <command>  e.g.  help mk   help cd   help rm"
}

_im_man_commands() {
  _m_h "COMMANDS - Termux / IM Short / IM Full"
  im_list_table
  _m_h "EVERY COMMAND IN DETAIL"
  local id
  for id in mk cp mv rm pwd ls la ll tree cd cat ed fd gp zip uz py pkg gt cls his help mkcd bk sz op get up trash mark jump myip wx calc note clean wake batt cb; do
    _im_help_set "$id" || continue
    printf '\n %s%s%s %s- %s%s\n' "$IM_C_BOLD$IM_C_ACCENT" "$id" "$IM_C_RST" "$IM_C_DIM" "$H_DESC" "$IM_C_RST"
    [ -n "$H_S" ] && _im_hang "   short " "   ${IM_C_LABEL}short${IM_C_RST} " "$H_S"
    [ -n "$H_F" ] && _im_hang "   full  " "   ${IM_C_LABEL}full ${IM_C_RST} " "$H_F"
    [ -n "$H_N" ] && _im_hang "   " "   " "$H_N" "$IM_C_DIM"
  done
}

_im_man_nav() {
  _m_h "SMART NAVIGATION"
  _m_r "cd sd"    "internal storage  (/storage/emulated/0)"
  _m_r "cd dl"    "Download"
  _m_r "cd doc"   "Documents"
  _m_r "cd pic"   "Pictures"
  _m_r "cd mus"   "Music"
  _m_r "cd vid"   "Movies"
  _m_r "cd dcim"  "Camera photos"
  _m_r "cd home"  "Termux home (~)"
  _m_r "cd cfg"   "IM Termux Pro settings folder"
  _m_r "cd @name" "bookmark made with  mark name"
  _m_r "cd .. ..." ".. = up one, ... = up two, .... = up three"
  _m_r "j name"   "jump to a bookmark from anywhere"
  _m_t "A real folder with the same name always wins."
  _m_t "Typing a folder name alone enters it (AUTOCD)."
  _m_t "Storage not working?  termux-setup-storage"
}

_im_man_editor() {
  _m_h "IM EDIT - the ed / edit editor"
  _m_t "ed file | edit file | ed +25 file (line 25)"
  _m_t "nano file still opens nano."
  printf '\n  %sBottom bar (tap it)%s\n' "$IM_C_LABEL" "$IM_C_RST"
  _m_r "page 1" "Save Undo Redo Find Copy Paste Exit More"
  _m_r "page 2" "Cut All Select Repl Go Cmnt Help Back"
  printf '\n  %sKeys%s\n' "$IM_C_LABEL" "$IM_C_RST"
  _m_r "Ctrl+S" "save and exit"
  _m_r "Ctrl+O" "save, stay in the editor"
  _m_r "Ctrl+Q" "exit (asks to save)"
  _m_r "Ctrl+Z" "undo"
  _m_r "Ctrl+Y" "redo"
  _m_r "Ctrl+F" "find   (F3 or Ctrl+N = next)"
  _m_r "Ctrl+R" "replace (y / n / a = all / q)"
  _m_r "Ctrl+G" "go to line  (12 or 12:5)"
  _m_r "Ctrl+A" "select all"
  _m_r "Ctrl+C X V" "copy / cut / paste"
  _m_r "Ctrl+/" "comment / uncomment"
  _m_r "Ctrl+B" "select mode (no Shift needed)"
  _m_r "Ctrl+D" "duplicate line"
  _m_r "Ctrl+K" "delete line"
  _m_r "Tab" "indent  (Shift+Tab = unindent)"
  _m_r "F1 Ctrl+H" "help       F2 = line numbers"
  printf '\n  %sGood to know%s\n' "$IM_C_LABEL" "$IM_C_RST"
  _m_t "Copy/Cut with nothing selected = whole line."
  _m_t "Select button, then move or tap = select."
  _m_t "Unsaved work is recovered after a crash."
  _m_t "Colours follow your theme. Code is coloured."
  _m_t "Taps off?  im config set EDITOR_MOUSE off"
  _m_t "Other editor:  im config set EDITOR_CMD nano"
}

_im_man_tool() {
  _m_h "THE im TOOL"
  _m_r "im" "short menu"
  _m_r "im help" "this manual"
  _m_r "im cmd" "edit your own commands (auto reload)"
  _m_r "im list" "all command names"
  _m_r "im edit f" "open IM Edit"
  _m_r "im theme [n]" "list / switch theme"
  _m_r "im name X" "your name"
  _m_r "im nick X" "nickname"
  _m_r "im banner X" "banner text (1-16)"
  _m_r "im config" "list | get K | set K V | edit | reset"
  _m_r "im info" "device information"
  _m_r "im keys" "better extra-keys row (reset: undo)"
  _m_r "im backup" "save settings to storage"
  _m_r "im restore" "load them back"
  _m_r "im update" "same as  up s"
  _m_r "im doctor" "check  (doctor fix = install missing)"
  _m_r "im reload" "reload settings and commands"
  _m_r "im about" "developer, website, links"
  _m_r "im uninstall" "remove IM Termux Pro"
}

_im_man_config() {
  _m_h "SETTINGS  (im config set KEY VALUE)"
  _m_r "NAME" "your name"
  _m_r "NICK" "nickname"
  _m_r "BANNER" "banner text, 1-16 characters"
  _m_r "THEME" "see: help themes"
  _m_r "SHOW_BANNER" "on | off"
  _m_r "SHOW_INFO" "device panel  on | off"
  _m_r "SHOW_BATTERY" "battery row  on | off"
  _m_r "SHOW_UPTIME" "uptime row  on | off"
  _m_r "CLEAR_ON_START" "clear screen at start  on | off"
  _m_r "BANNER_ALIGN" "center | left"
  _m_r "BANNER_COLOR" "random | cycle | theme"
  _m_r "PROMPT_COLOR" "random | rainbow | theme"
  _m_r "PROMPT_SEP" "text between nick and name"
  _m_r "PROMPT_TIME" "clock in the prompt  on | off"
  _m_r "PROMPT_GIT" "git branch in the prompt  on | off"
  _m_r "CONFIRM_DELETE" "ask before deleting folders"
  _m_r "SAFE_DELETE" "rm moves to trash  on | off"
  _m_r "LS_STYLE" "auto | short | long"
  _m_r "AUTOCD" "type a folder name to enter it"
  _m_r "TIPS" "one tip at startup  on | off"
  _m_r "EDITOR_CMD" "im | nano | micro | vim"
  _m_r "EDITOR_TABSIZE" "1-8 (default 4)"
  _m_r "EDITOR_NUMS" "auto | on | off"
  _m_r "EDITOR_SAVE_EXIT" "Ctrl+S also exits  on | off"
  _m_r "EDITOR_AUTOINDENT" "on | off"
  _m_r "EDITOR_HIGHLIGHT" "code colours  on | off"
  _m_r "EDITOR_MOUSE" "tap support  on | off"
  _m_r "UPDATE_CHECK" "daily update check  on | off"
  _m_t "Settings file: ~/.config/im-termux-pro/config"
}

_im_man_themes() {
  _m_h "THEMES"
  _m_r "neon" "cyan, blue and magenta (default)"
  _m_r "ocean" "calm blues and teals"
  _m_r "matrix" "hacker green"
  _m_r "sunset" "orange, pink, purple"
  _m_r "dracula" "purple, pink, cyan"
  _m_r "mono" "grayscale"
  _m_t "im theme <name> switches.  im theme lists them."
  _m_t "Own theme: copy a file from themes/ to"
  _m_t "~/.config/im-termux-pro/themes/NAME.theme"
  _m_t "BANNER_COLOR / PROMPT_COLOR=random changes colours each time."
}

_im_man_custom() {
  _m_h "YOUR OWN COMMANDS  (im cmd)"
  _m_t "One rule per line, name=command. Save = reloaded."
  _m_t "The file starts empty."
  printf '\n'
  _m_r "mk=make" "short name for an IM command"
  _m_r "make=mkdir" "any Termux / short / full name works"
  _m_r "cp=copy" "copy=cp also works (no loop)"
  _m_r "ed=edit" "edit=nano still opens IM Edit"
  _m_r "gs=git status" "plain command lines work too"
  _m_r "# note" "lines starting with # are ignored"
  _m_t "Names: letters, numbers, - and _ (start with a letter)."
}

_im_man_update() {
  _m_h "UPDATE"
  _m_r "up s" "everything from GitHub"
  _m_r "up system" "same as up s"
  _m_r "up core" "core, commands and themes only"
  _m_r "up pkg" "Termux packages + missing dependencies"
  _m_r "up cfg" "config migration"
  _m_r "up check" "is a newer version available?"
  _m_t "Your settings, commands, bookmarks and notes are never touched."
  _m_t "UPDATE_CHECK=on shows a notice when a new version exists."
}

_im_man_tips() {
  _m_h "TIPS AND FIXES"
  _m_r "Icons broken" "install the font:  re-run install.sh"
  _m_r "No storage" "termux-setup-storage"
  _m_r "ed opens nano" "im config set EDITOR_CMD im   (needs python)"
  _m_r "Missing tools" "im doctor fix"
  _m_r "Keys row" "im keys   (undo: im keys reset)"
  _m_r "Lost a file" "trash restore   (needs SAFE_DELETE on)"
  _m_r "Reset settings" "im config reset"
  _m_r "Before reinstall" "im backup   then   im restore"
  _m_r "Remove tool" "im uninstall"
}

_im_man_about() {
  _m_h "ABOUT"
  _m_r "Developer" "$IM_DEVELOPER"
  _m_r "Website" "$IM_SITE"
  _m_r "Blog post" "$IM_PROJECT_SITE"
  _m_r "GitHub" "$IM_REPO_URL"
  _m_r "YouTube" "$IM_YOUTUBE"
  _m_t "MIT license - free to use, change and share."
  printf '\n'
}

# the complete manual
im_manual() {
  _im_man_head
  _im_man_commands
  _im_man_nav
  _im_man_editor
  _im_man_tool
  _im_man_config
  _im_man_themes
  _im_man_custom
  _im_man_update
  _im_man_tips
  _im_man_about
}

# show a long text one screen at a time when possible
im_page() {
  if [ -t 1 ] && im_have less; then command less -R -F -X; else command cat; fi
}

# help [topic | command]   - used by `help`, `im help`
im_help_main() {
  im_cols
  case ${1-} in
    ''|all|manual|full) im_manual | im_page; return 0 ;;
    commands|cmds|list|table) { _im_man_head; _im_man_commands; } | im_page; return 0 ;;
    nav|navigation|go|goto-keys) { _im_man_nav; } | im_page; return 0 ;;
    editor|keys|iedit|imedit) { _im_man_editor; } | im_page; return 0 ;;
    tool|im|tools) { _im_man_tool; } | im_page; return 0 ;;
    config|settings|options) { _im_man_config; } | im_page; return 0 ;;
    themes|theme|colors|colours) { _im_man_themes; } | im_page; return 0 ;;
    custom|alias|aliases|mycmd) { _im_man_custom; } | im_page; return 0 ;;
    update|updates|upgrade) { _im_man_update; } | im_page; return 0 ;;
    tips|faq|fix|troubleshoot) { _im_man_tips; } | im_page; return 0 ;;
    about|links) _im_man_about ;;
    *) return 1 ;;
  esac
}
