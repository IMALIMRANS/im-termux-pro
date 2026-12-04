# shellcheck shell=bash
# IM Termux Pro - smart command system (bash + zsh compatible).
#
# Every command has up to three names: the Termux original, an IM short name
# and an IM full name. All of them run the same _im_do_<id> function.
# These functions exist only in your interactive shell - scripts are never
# affected. Names that clash with real tools (cd, cp, find, make, read ...)
# pass straight through to the real tool unless used at the prompt.

# id:short:full   (only names that really get defined here)
_IM_REGISTRY='
mk:mk:make
cp:cp:copy
mv:mv:move
rm:rm:remove
pwd::where
ls:ls:list
la:la:
ll:ll:
tree:tree:
cd:cd:goto
ed:ed:edit
fd:fd:find
gp:gp:search
zip:zip:compress
uz:uz:extract
py:py:python
pkg::package
gt:gt:
cls:cls:clearscreen
his:his:
help:help:
mkcd:mkcd:
bk:bk:backup
sz:sz:size
op:op:open
get:get:download
up:up:
trash:trash:
mark:mark:
jump:j:jump
myip:myip:
wx:wx:weather
calc:calc:
note:note:
clean:clean:
wake:wake:
batt:batt:
cb:cb:clip
'

# ------------------------------------------------------------------- helpers
_im_dirname() { # path -> IM_DIR
  case $1 in
    */*) IM_DIR=${1%/*}; [ -z "$IM_DIR" ] && IM_DIR=/ ;;
    *) IM_DIR=. ;;
  esac
}

# Does this name look like a file (rather than a folder)?
_im_is_file_name() {
  local b=${1%/}
  case $1 in */) return 1 ;; esac
  b=${b##*/}
  case $b in
    Makefile|Dockerfile|LICENSE|README|Procfile|Gemfile|Rakefile|Vagrantfile) return 0 ;;
    *.*) return 0 ;;
  esac
  return 1
}

# Paths that remove/rm will never delete.
_im_protected() {
  local p=$1
  case $p in
    ''|/|/.|/..|.|..|'~'|'~/'|*/..) return 0 ;;
  esac
  p=${p%/}
  [ "$p" = "$HOME" ] && return 0
  [ "$p" = "$IM_SD" ] && return 0
  [ "$p" = "${PREFIX:-/data/data/com.termux/files/usr}" ] && return 0
  case $p in
    /storage|/storage/emulated|/sdcard|/data|/data/data|/data/data/com.termux) return 0 ;;
    /data/data/com.termux/files|/system|/sbin|/bin|/usr|/etc|/proc|/dev) return 0 ;;
  esac
  return 1
}

# ------------------------------------------------------------------ mk / make
_im_do_mk() {
  local mode=auto a f made=0
  case $1 in --help|-h) _im_help mk; return ;; esac
  # `make` is also GNU make: keep it working for real builds
  if [ "$_IM_CALLED_AS" = make ] && im_have make; then
    case $1 in -*) command make "$@"; return ;; esac
    if [ $# -eq 0 ] || [ -f Makefile ] || [ -f makefile ] || [ -f GNUmakefile ]; then
      command make "$@"; return
    fi
  fi
  [ $# -eq 0 ] && { im_err "usage: mk <name>...   (-d = folder, -f = file)"; return 1; }
  for a in "$@"; do
    case $a in -d) mode=dir; continue ;; -f) mode=file; continue ;; esac
    f=$mode
    if [ "$f" = auto ]; then
      if _im_is_file_name "$a"; then f=file; else f=dir; fi
    fi
    if [ "$f" = dir ]; then
      if [ -d "$a" ]; then im_warn "Folder already exists: $a"; continue; fi
      if mkdir -p -- "$a"; then im_ok "Created folder: $a"; made=1; fi
    else
      _im_dirname "$a"
      if [ "$IM_DIR" != . ] && [ ! -d "$IM_DIR" ]; then mkdir -p -- "$IM_DIR" || continue; fi
      if [ -e "$a" ]; then im_warn "Already exists: $a"; continue; fi
      if : > "$a"; then im_ok "Created file: $a"; made=1; fi
    fi
  done
  [ "$made" = 1 ]
}

# ---------------------------------------------------------------- cp / copy
_im_do_cp() {
  local a i=0 hasdir=0 flags=0 last rc
  case $1 in --help) command cp --help; return ;; esac
  for a in "$@"; do case $a in -*) flags=1 ;; esac; last=$a; done
  if [ "$flags" = 1 ] || [ $# -lt 2 ]; then command cp "$@"; return; fi
  for a in "$@"; do
    i=$((i+1))
    [ "$i" -lt $# ] && [ -d "$a" ] && hasdir=1
  done
  if [ "$hasdir" = 1 ]; then command cp -r -- "$@"; else command cp -- "$@"; fi
  rc=$?
  [ "$rc" = 0 ] && im_ok "Copied → $last"
  return $rc
}

# ---------------------------------------------------------------- mv / move
_im_do_mv() {
  local a last flags=0 rc
  case $1 in --help) command mv --help; return ;; esac
  for a in "$@"; do case $a in -*) flags=1 ;; esac; last=$a; done
  if [ "$flags" = 1 ] || [ $# -lt 2 ]; then command mv "$@"; return; fi
  case $last in
    */*)
      case $last in
        */) [ -d "$last" ] || mkdir -p -- "$last" || return 1 ;;
        *) _im_dirname "$last"; [ -d "$IM_DIR" ] || mkdir -p -- "$IM_DIR" || return 1 ;;
      esac ;;
  esac
  command mv -- "$@"; rc=$?
  [ "$rc" = 0 ] && im_ok "Moved → $last"
  return $rc
}

# -------------------------------------------------------------- rm / remove
_im_do_rm() {
  local a targets=0 dirs=0 flags=0 failed=0 sz
  case $1 in --help) command rm --help; return ;; esac
  for a in "$@"; do
    case $a in
      --) ;;
      -*) flags=1 ;;
      *)
        targets=$((targets+1))
        if _im_protected "$a"; then im_err "Refusing to remove protected path: $a"; return 1; fi
        if [ -d "$a" ] && [ ! -L "$a" ]; then dirs=$((dirs+1)); fi ;;
    esac
  done
  if [ "$targets" -eq 0 ] || [ "$flags" = 1 ]; then command rm "$@"; return; fi

  for a in "$@"; do
    if [ -d "$a" ] && [ ! -L "$a" ]; then
      if [ "$IM_CFG_CONFIRM_DELETE" != off ]; then
        sz=$(du -sh -- "$a" 2>/dev/null | cut -f1)
        im_confirm "Delete folder '$a' (${sz:-?}) and everything inside?" n || { im_info "Skipped: $a"; failed=1; continue; }
      fi
      _im_del "$a" dir || failed=1
    elif [ -e "$a" ] || [ -L "$a" ]; then
      _im_del "$a" file || failed=1
    else
      im_err "Not found: $a"; failed=1
    fi
  done
  return $failed
}

# ------------------------------------------------------------- pwd / where
_im_do_pwd() {
  if [ $# -gt 0 ]; then
    if [ -n "${ZSH_VERSION-}" ]; then builtin where "$@"; else type -a "$@"; fi
    return
  fi
  printf '%s%s%s\n' "$IM_C_PATH" "$PWD" "$IM_C_RST"
}

# ------------------------------------------------------------- ls and friends
_im_ls_blocks() {
  im_cols
  case $IM_CFG_LS_STYLE in
    long) IM_LS_BLOCKS='permission,user,size,date,name' ;;
    *) if [ "$IM_W" -ge 90 ]; then IM_LS_BLOCKS='permission,size,date,name'; else IM_LS_BLOCKS='size,date,name'; fi ;;
  esac
}

_im_do_ls() {
  local a flags=0
  for a in "$@"; do case $a in -*) flags=1 ;; esac; done
  if ! im_have lsd; then command ls -lhA --color=auto --group-directories-first "$@"; return; fi
  if [ "$flags" = 1 ] || [ "$IM_CFG_LS_STYLE" = short ]; then
    command lsd --icon=auto --group-dirs=first "$@"
  else
    _im_ls_blocks
    command lsd -l --blocks "$IM_LS_BLOCKS" --date relative --size short --icon=auto --group-dirs=first "$@"
  fi
}

_im_do_la() {
  if ! im_have lsd; then command ls -lhA --color=auto "$@"; return; fi
  _im_ls_blocks
  command lsd -lA --blocks "$IM_LS_BLOCKS" --date relative --size short --icon=auto --group-dirs=first "$@"
}

_im_do_ll() {
  if im_have lsd; then command lsd -lA --icon=auto --group-dirs=first "$@"
  else command ls -lhA --color=auto "$@"; fi
}

_im_do_tree() {
  if im_have lsd; then command lsd --tree --depth "${IM_TREE_DEPTH:-2}" --icon=auto --group-dirs=first "$@"
  elif im_have tree; then command tree "$@"
  else im_err "tree needs lsd:  pkg install lsd"; return 1; fi
}

# -------------------------------------------------------------- cd / goto
# Smart navigation keyword -> folder (sets IM_NAV).
_im_pick() { # folder name on internal storage, fallback path
  if [ -d "$IM_SD/$1" ]; then IM_NAV="$IM_SD/$1"
  elif [ -d "$2" ]; then IM_NAV=$2
  else IM_NAV="$IM_SD/$1"; fi
}

_im_nav() {
  local k
  IM_NAV=
  k=$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')
  case $k in
    sd|storage|sdcard|internal) IM_NAV=$IM_SD ;;
    home) IM_NAV=$HOME ;;
    dl|down|download|downloads) _im_pick Download "$HOME/storage/downloads" ;;
    doc|docs|document|documents) _im_pick Documents "$HOME/storage/documents" ;;
    pic|pics|picture|pictures) _im_pick Pictures "$HOME/storage/pictures" ;;
    mus|music|audio) _im_pick Music "$HOME/storage/music" ;;
    vid|video|videos|movie|movies) _im_pick Movies "$HOME/storage/movies" ;;
    cam|dcim|camera) _im_pick DCIM "$HOME/storage/dcim" ;;
    cfg|conf) IM_NAV=$IM_CONF_DIR ;;
    imhome|core) IM_NAV=$IM_HOME ;;
    *) return 1 ;;
  esac
  [ -n "$IM_NAV" ]
}

_im_do_cd() {
  local t=$1
  case $t in
    --help) _im_help cd; return ;;
    @*) _im_bm_cd "${t#@}"; return ;;
    '') builtin cd "$HOME"; return ;;
    -*|..|../*|./*|/*|'~'*|.) builtin cd "$@"; return ;;
    ...) builtin cd ../..; return ;;
    ....) builtin cd ../../..; return ;;
  esac
  [ $# -gt 1 ] && { builtin cd "$@"; return; }
  # a real folder in the current directory always wins over a keyword
  if [ -d "$t" ]; then builtin cd "$t"; return; fi
  if _im_nav "$t"; then
    if [ -d "$IM_NAV" ]; then builtin cd "$IM_NAV"; return; fi
    im_err "Folder not found: $IM_NAV"
    case $IM_NAV in "$IM_SD"*) im_info "Run  termux-setup-storage  to allow storage access." ;; esac
    return 1
  fi
  builtin cd "$@"
}

# ------------------------------------------------------------- cat / read
# `read` is also a shell builtin. It only shows a file when typed at the prompt
# with an existing file name; everything else goes to the real builtin.
# (No local variables here: `read varname` must reach the caller's variable.)
read() {
  if [ -t 0 ] && [ $(( ${#FUNCNAME[@]} + ${#funcstack[@]} )) -le 1 ] && [ $# -gt 0 ] && [ -f "$1" ]; then
    _im_do_cat "$@"
  else
    builtin read "$@"
  fi
}

_im_do_cat() {
  local a
  case $1 in --help) command cat --help; return ;; esac
  [ $# -eq 0 ] && { command cat; return; }
  for a in "$@"; do case $a in -*) command cat "$@"; return ;; esac; done
  for a in "$@"; do
    if [ -d "$a" ]; then im_warn "$a is a folder - listing it"; _im_do_ls "$a"; continue; fi
    [ -e "$a" ] || { im_err "Not found: $a"; continue; }
    if im_have bat; then command bat --paging=never --style=plain -- "$a"; else command cat -- "$a"; fi
  done
}

# ---------------------------------------------------------------- ed / edit
_im_do_ed() {
  local a
  case $1 in --help) _im_help ed; return ;; esac
  for a in "$@"; do
    case $a in -*|+*) continue ;; esac
    _im_dirname "$a"
    [ "$IM_DIR" != . ] && [ ! -d "$IM_DIR" ] && mkdir -p -- "$IM_DIR"
  done
  im_edit "$@"
}

# ---------------------------------------------------------------- fd / find
_im_do_fd() {
  local pat dir=. out n
  case $1 in --help) _im_help fd; return ;; esac
  if [ "$_IM_CALLED_AS" = find ]; then
    # native `find` usage keeps working
    if [ $# -eq 0 ]; then command find; return; fi
    case $1 in -*|/*|./*|../*|'~'*|\(|\!|.) command find "$@"; return ;; esac
    if [ -d "$1" ]; then command find "$@"; return; fi
  fi
  [ $# -eq 0 ] && { im_err "usage: fd <pattern> [folder]    e.g.  fd *.txt"; return 1; }
  pat=$1
  [ $# -ge 2 ] && [ -d "$2" ] && dir=$2
  case $pat in *'*'*|*'?'*|*'['*) ;; *) pat="*$pat*" ;; esac
  out=$(command find "$dir" -iname "$pat" 2>/dev/null)
  if [ -z "$out" ]; then im_warn "Nothing found for: $1"; return 1; fi
  printf '%s\n' "$out"
  n=$(printf '%s\n' "$out" | wc -l)
  im_info "${n//[[:space:]]/} found"
}

# ------------------------------------------------------------ gp / search
_im_do_gp() {
  local a flags=0
  case $1 in --help) _im_help gp; return ;; esac
  [ $# -eq 0 ] && { im_err "usage: gp <text> [file...]"; return 1; }
  for a in "$@"; do case $a in -*) flags=1 ;; esac; done
  if [ "$flags" = 1 ]; then command grep --color=auto "$@"
  elif [ $# -eq 1 ]; then command grep -rnI --color=auto --exclude-dir=.git -- "$1" .
  else command grep -nI --color=auto -- "$@"; fi
}

# ---------------------------------------------------------- zip / compress
_im_do_zip() {
  local a out=$1
  case $1 in --help) command zip --help; return ;; esac
  [ $# -eq 0 ] && { im_err "usage: compress <name.zip> <file|folder>..."; return 1; }
  for a in "$@"; do case $a in -*) command zip "$@"; return ;; esac; done
  case $out in
    *.tar.gz|*.tgz)
      shift; tar -czf "$out" "$@" && im_ok "Created: $out"; return ;;
    *.zip|*.ZIP) shift ;;
    *)
      if [ $# -eq 1 ]; then out="${1%/}.zip"; else out="$1.zip"; shift; fi ;;
  esac
  im_have zip || { im_err "zip is not installed:  pkg install zip"; return 1; }
  [ $# -eq 0 ] && { im_err "Nothing to compress."; return 1; }
  command zip -rq "$out" "$@" && im_ok "Created: $out"
}

# --------------------------------------------------------- unzip / extract
_im_do_uz() {
  local f=$1 dest=${2:-.}
  case $f in --help) _im_help uz; return ;; esac
  [ -z "$f" ] && { im_err "usage: extract <archive> [folder]"; return 1; }
  case $f in -*) command unzip "$@"; return ;; esac
  [ -f "$f" ] || { im_err "Not found: $f"; return 1; }
  [ "$dest" != . ] && mkdir -p -- "$dest"
  case $f in
    *.zip|*.ZIP) im_have unzip || { im_err "pkg install unzip"; return 1; }; command unzip -q "$f" -d "$dest" ;;
    *.tar.gz|*.tgz|*.tar.bz2|*.tbz2|*.tar.xz|*.txz|*.tar) tar -xf "$f" -C "$dest" ;;
    *.gz) command gunzip -k "$f" ;;
    *.xz) command unxz -k "$f" ;;
    *.7z) im_have 7z || { im_err "pkg install p7zip"; return 1; }; command 7z x "$f" -o"$dest" ;;
    *.rar) im_have unrar || { im_err "pkg install unrar"; return 1; }; command unrar x "$f" "$dest/" ;;
    *) im_err "Unknown archive type: $f"; return 1 ;;
  esac && im_ok "Extracted: $f"
}

# ---------------------------------------------------------------- python
_im_py_server() {
  local port=${1:-8000} pf="$IM_CACHE_DIR/http.pid" pid ip
  case $port in *[!0-9]*) im_err "Port must be a number."; return 1 ;; esac
  mkdir -p "$IM_CACHE_DIR"
  if [ -s "$pf" ]; then
    read -r pid < "$pf"
    if kill -0 "$pid" 2>/dev/null; then im_warn "A server is already running (pid $pid). Stop it:  py stop"; return 1; fi
  fi
  ( nohup python -m http.server "$port" >"$IM_CACHE_DIR/http.log" 2>&1 & echo $! > "$pf" )
  sleep 0.7
  read -r pid < "$pf"
  if ! kill -0 "$pid" 2>/dev/null; then im_err "Server failed to start (is port $port busy?)"; rm -f "$pf"; return 1; fi
  im_ok "Serving $PWD"
  printf '    %slocal%s  http://127.0.0.1:%s\n' "$IM_C_LABEL" "$IM_C_RST" "$port"
  ip=$(command ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<NF;i++) if($i=="src"){print $(i+1);exit}}')
  [ -n "$ip" ] && printf '    %snetwork%s http://%s:%s\n' "$IM_C_LABEL" "$IM_C_RST" "$ip" "$port"
  im_info "Stop it with:  py stop"
}

_im_py_stop() {
  local pf="$IM_CACHE_DIR/http.pid" pid stopped=0
  if [ -s "$pf" ]; then
    read -r pid < "$pf"
    kill "$pid" 2>/dev/null && stopped=1
  fi
  rm -f "$pf"
  if [ "$stopped" = 0 ] && pkill -f 'http.server' 2>/dev/null; then stopped=1; fi
  if [ "$stopped" = 1 ]; then im_ok "HTTP server stopped."; else im_warn "No HTTP server is running."; fi
}

_im_do_py() {
  im_have python || { im_err "python is not installed:  pkg install python"; return 1; }
  case $1 in
    --help) _im_help py; return ;;
    s|server) if [ ! -e "$1" ]; then shift; _im_py_server "$@"; return; fi ;;
    stop) if [ ! -e stop ]; then _im_py_stop; return; fi ;;
  esac
  command python "$@"
}

# ---------------------------------------------------------------- package
_im_do_pkg() {
  case $1 in
    '') im_info "usage: package <install|update|upgrade|remove|search|list-installed> [name]"; return ;;
    --help) _im_help pkg; return ;;
  esac
  command pkg "$@"
}

# -------------------------------------------------------------------- git
_im_do_gt() {
  local repo
  im_have git || { im_err "git is not installed:  pkg install git"; return 1; }
  case $1 in
    --help) _im_help gt; return ;;
    '') command git status -sb; return ;;
    clone)
      # gt clone user/repo   ->   https://github.com/user/repo.git
      case $2 in
        ''|*://*|git@*|/*|./*|../*|*:*|*/*/*) ;;
        [A-Za-z0-9._-]*/[A-Za-z0-9._-]*)
          repo=${2%.git}; shift 2
          command git clone "https://github.com/$repo.git" "$@"; return ;;
      esac ;;
  esac
  command git "$@"
}

# -------------------------------------------------------------- clear / his
_im_do_cls() { printf '\033[H\033[2J\033[3J'; }

_im_do_his() {
  case $1 in --help) _im_help his; return ;; esac
  if [ -n "${ZSH_VERSION-}" ]; then
    case $1 in
      '') fc -l 1 | tail -n 50 ;;
      *[!0-9]*) fc -l 1 | grep -i -- "$1" ;;
      *) fc -l 1 | tail -n "$1" ;;
    esac
  else
    case $1 in
      '') builtin history 50 ;;
      *[!0-9]*) builtin history | grep -i -- "$1" ;;
      *) builtin history "$1" ;;
    esac
  fi
}

# ------------------------------------------------------------------- extras
_im_do_mkcd() {
  [ -z "$1" ] && { im_err "usage: mkcd <folder>"; return 1; }
  mkdir -p -- "$1" && builtin cd -- "$1" && im_ok "In: $PWD"
}

_im_do_bk() {
  local a ts dst n=0
  [ $# -eq 0 ] && { im_err "usage: backup <file|folder>..."; return 1; }
  ts=$(date +%Y%m%d-%H%M%S)
  for a in "$@"; do
    a=${a%/}
    [ -e "$a" ] || { im_err "Not found: $a"; continue; }
    dst="$a.bak-$ts"
    if command cp -r -- "$a" "$dst"; then im_ok "Backup: $dst"; n=$((n+1)); fi
  done
  [ "$n" -gt 0 ]
}

_im_do_sz() {
  [ $# -eq 0 ] && set -- .
  command du -sh -- "$@" 2>/dev/null
}

_im_do_op() {
  [ $# -eq 0 ] && { im_err "usage: open <file|url>"; return 1; }
  if im_have termux-open; then
    case $1 in *://*) command termux-open-url "$1" ;; *) command termux-open "$@" ;; esac
  else im_err "termux-open not found:  pkg install termux-tools"; return 1; fi
}

_im_do_get() {
  [ -z "$1" ] && { im_err "usage: download <url> [filename]"; return 1; }
  im_have curl || { im_err "curl is not installed:  pkg install curl"; return 1; }
  if [ -n "$2" ]; then command curl -L --progress-bar -o "$2" "$1" && im_ok "Saved: $2"
  else command curl -L --progress-bar -O "$1" && im_ok "Download complete."; fi
}

# up s | up system  -> update everything from GitHub
_im_do_up() {
  local rc
  case $1 in ''|-h|--help|help) _im_help up; return ;; esac
  command im update "$@"; rc=$?
  im_reload
  return $rc
}

_im_do_help() {
  if im_help_main "$1"; then return 0; fi
  if _im_canon "$1"; then _im_help "$_IM_CANON"
  elif [ -z "${ZSH_VERSION-}" ] && builtin help "$1" 2>/dev/null; then :
  else im_err "No help for '$1'.   Try:  help   |   help commands   |   help editor"; return 1; fi
}

# ------------------------------------------------------ defining the functions
# name, typed-as, id, [extra arguments]
_im_wrap() {
  unalias "$1" 2>/dev/null
  eval "$1() { _IM_TOP=\$(( \${#FUNCNAME[@]} + \${#funcstack[@]} <= 1 )); _IM_CALLED_AS=$2 _im_dispatch $3 ${4:+$4 }\"\$@\"; }"
}

_im_dispatch() {
  local id=$1
  shift
  case $_IM_CALLED_AS in fd|find|gp|search|calc) [ -n "${ZSH_VERSION-}" ] || set +f ;; esac
  case $_IM_CALLED_AS in
    cd|cp|mv|rm|ls|zip|python|find|where|help|make)
      if [ "$_IM_TOP" != 1 ]; then
        # called from a script/plugin/function: behave exactly like the original
        case $_IM_CALLED_AS in
          cd) builtin cd "$@" ;;
          where) if [ -n "${ZSH_VERSION-}" ]; then builtin where "$@"; else type -a "$@"; fi ;;
          help) if [ -z "${ZSH_VERSION-}" ]; then builtin help "$@"; fi ;;
          *) command "$_IM_CALLED_AS" "$@" ;;
        esac
        return
      fi ;;
  esac
  "_im_do_$id" "$@"
}

_im_define_all() {
  local id short full
  while IFS=: read -r id short full; do
    [ -z "$id" ] && continue
    [ -n "$short" ] && _im_wrap "$short" "$short" "$id"
    [ -n "$full" ] && _im_wrap "$full" "$full" "$id"
  done <<<"$_IM_REGISTRY"
  eval '..() { builtin cd ..; }'
  eval '...() { builtin cd ../..; }'
  eval '....() { builtin cd ../../..; }'
  # keep *.txt literal for fd/find/gp/search (the functions restore it)
  if [ -n "${ZSH_VERSION-}" ]; then
    alias fd='noglob fd' find='noglob find' gp='noglob gp' search='noglob search' calc='noglob calc'
  else
    alias fd='set -f; fd' find='set -f; find' gp='set -f; gp' search='set -f; search' calc='set -f; calc'
  fi
}

# ---------------------------------------------------- user-defined commands
_IM_CUSTOM=''
_IM_CMD_COUNT=0
_IM_RESERVED=' if then else elif fi case esac for select while until do done in function time coproc im exit return source eval exec set unset export alias unalias builtin command '

# Load ~/.config/im-termux-pro/commands.txt     one rule per line:  name=target
#   mk=make        short name for an IM command
#   make=mkdir     any Termux / short / full name works as the target
#   gs=git status  plain commands (with arguments) work too
# Returns 1 when some lines were invalid (a warning is printed for each).
im_load_custom() {
  local line name target first rest n=0 bad=0 ln=0 list
  # forget the previous custom commands
  list=${_IM_CUSTOM# }
  while [ -n "$list" ]; do
    name=${list%% *}
    unset -f "$name" 2>/dev/null
    unalias "$name" 2>/dev/null
    case $list in *' '*) list=${list#* } ;; *) list= ;; esac
  done
  _IM_CUSTOM=''
  _im_define_all
  _IM_CMD_COUNT=0
  [ -r "$IM_CMD_FILE" ] || return 0

  while IFS= read -r line || [ -n "$line" ]; do
    ln=$((ln+1))
    line=${line%$'\r'}
    case $line in ''|'#'*) continue ;; esac
    case $line in *=*) ;; *) im_warn "commands.txt line $ln: expected  name=command"; bad=$((bad+1)); continue ;; esac
    name=${line%%=*}
    target=${line#*=}
    name=${name#"${name%%[![:space:]]*}"};     name=${name%"${name##*[![:space:]]}"}
    target=${target#"${target%%[![:space:]]*}"}; target=${target%"${target##*[![:space:]]}"}
    case $name in
      ''|[!A-Za-z]*|*[!A-Za-z0-9_-]*) im_warn "commands.txt line $ln: invalid name '$name'"; bad=$((bad+1)); continue ;;
    esac
    case "$_IM_RESERVED" in *" $name "*) im_warn "commands.txt line $ln: '$name' is reserved"; bad=$((bad+1)); continue ;; esac
    if [ -z "$target" ]; then im_warn "commands.txt line $ln: nothing after '$name='"; bad=$((bad+1)); continue; fi

    first=${target%%[[:space:]]*}
    rest=
    if [ "$first" != "$target" ]; then
      rest=${target#"$first"}
      rest=${rest#"${rest%%[![:space:]]*}"}
    fi
    if _im_canon "$first"; then
      _im_wrap "$name" "$first" "$_IM_CANON" "$rest"
    elif [ "$first" = "$name" ]; then
      unalias "$name" 2>/dev/null
      eval "$name() { command $target \"\$@\"; }"
    else
      unalias "$name" 2>/dev/null
      eval "$name() { $target \"\$@\"; }"
    fi
    _IM_CUSTOM="$_IM_CUSTOM $name"
    n=$((n+1))
  done < "$IM_CMD_FILE"
  _IM_CMD_COUNT=$n
  [ "$bad" -eq 0 ]
}
