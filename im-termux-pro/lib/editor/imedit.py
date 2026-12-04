#!/usr/bin/env python3
"""IM Edit - the built-in editor of IM Termux Pro (MIT licence).

Opened by `ed` / `edit`.  `nano` is untouched.  Needs only Python 3 (curses is built in).
Made for phones: a tappable shortcut bar at the bottom, selection mode without Shift,
undo/redo, find/replace, comment toggle, syntax colours and crash recovery.
"""
import curses
import hashlib
import os
import re
import shutil
import signal
import subprocess
import sys
import time
import unicodedata
from functools import lru_cache

VERSION = "1.0"


def env(name, default=""):
    return os.environ.get(name, default)


def env_int(name, default):
    try:
        return int(env(name, str(default)))
    except ValueError:
        return default


def cw(ch):
    """Display width of one character."""
    o = ord(ch)
    if o < 0x300:
        return 1
    if 0xD800 <= o <= 0xDFFF:
        return 1
    cat = unicodedata.category(ch)
    if cat in ("Mn", "Me", "Cf"):
        return 0
    if unicodedata.east_asian_width(ch) in ("W", "F"):
        return 2
    return 1


# ------------------------------------------------------------------ languages
HASH = {"py", "sh", "bash", "zsh", "rb", "pl", "yml", "yaml", "toml", "conf", "cfg", "ini", "mk", "r",
        "properties", "env", "gitignore", "dockerfile", "makefile", "txt", "list", "service", "tf"}
SLASH = {"js", "jsx", "ts", "tsx", "c", "h", "cpp", "hpp", "cc", "java", "kt", "go", "rs", "swift",
         "php", "cs", "dart", "scala", "json5", "mjs"}
DASH = {"lua", "sql", "hs"}
PCT = {"tex", "m"}
HTML = {"html", "htm", "xml", "svg", "md", "markdown"}
CODE = (HASH | SLASH | DASH | PCT | {"css", "json", "html", "htm", "xml", "svg"}) - {"txt", "list"}
KEYWORDS = set("""
def class return if elif else for while import from as try except finally with lambda pass break continue
in is not and or None True False yield raise global nonlocal async await del assert
function const let var new this typeof null undefined true false switch case default do throw catch export
public private protected static void int char float double long short bool string struct enum interface
package fn mut impl pub use mod match loop self then fi esac done local echo exit unset readonly
""".split())


def lang_for(path, first_line):
    name = os.path.basename(path).lower()
    ext = name.rsplit(".", 1)[-1] if "." in name else name
    if ext in HASH:
        cmt = "#"
    elif ext in SLASH:
        cmt = "//"
    elif ext in DASH:
        cmt = "--"
    elif ext in PCT:
        cmt = "%"
    elif ext in HTML:
        cmt = ("<!--", "-->")
    elif ext == "css":
        cmt = ("/*", "*/")
    elif first_line.startswith("#!"):
        cmt = "#"
        ext = "sh"
    else:
        cmt = "#"
        ext = ""
    return cmt, ext in CODE or first_line.startswith("#!")


def build_regex(cmt):
    if isinstance(cmt, tuple):
        c = re.escape(cmt[0]) + r".*?(?:" + re.escape(cmt[1]) + r"|$)"
    else:
        c = re.escape(cmt) + r".*"
    return re.compile(
        r"(?P<c>" + c + r")"
        r"|(?P<s>\"(?:\\.|[^\"\\])*\"?|'(?:\\.|[^'\\])*'?)"
        r"|(?P<n>\b0x[0-9a-fA-F]+\b|\b\d+(?:\.\d+)?\b)"
        r"|(?P<k>\b[A-Za-z_]+\b)"
    )


class Editor:
    def __init__(self, path):
        self.path = path
        self.real = os.path.realpath(path)
        self.lines = [""]
        self.saved_lines = [""]
        self.eol = "\n"
        self.final_nl = True
        self.use_tabs = False
        self.cy = self.cx = 0
        self.want = 0
        self.anchor = None
        self.select_mode = False
        self.undo = []
        self.redo = []
        self.last_kind = None
        self.modified = False
        self.clip = ""
        self.clip_line = False
        self.last_find = ""
        self.tab = max(1, min(8, env_int("IM_ED_TAB", 4)))
        self.autoindent = env("IM_ED_AUTOINDENT", "on") != "off"
        self.save_exit = env("IM_ED_SAVEEXIT", "on") != "off"
        self.hl_on = env("IM_ED_HL", "on") != "off"
        self.nums = env("IM_ED_NUMS", "auto")
        self.mouse_on = env("IM_ED_MOUSE", "on") != "off"
        self.sysclip = env("IM_ED_SYSCLIP", "on") != "off" and bool(shutil.which("termux-clipboard-set"))
        self.rec_dir = env("IM_ED_RECOVER", os.path.expanduser("~/.cache/im-termux-pro/recover"))
        self.cmt, self.code = ("#", False)
        self._rx = build_regex("#")
        self._hl = lru_cache(maxsize=1024)(self._hl_raw)
        self.top = self.left = 0
        self.msg = ""
        self.msg_until = 0
        self.bar_page = 0
        self.bar_hits = []
        self.scr = None
        self.pending = []
        self.dirty_since_auto = False
        self.last_auto = time.time()
        self.is_new = False

    # ------------------------------------------------------------- file I/O
    def load(self, force=False):
        self.is_new = not os.path.exists(self.real)
        if os.path.isdir(self.real):
            raise IsADirectoryError(self.path)
        text = ""
        if not self.is_new:
            if os.path.getsize(self.real) > 30 * 1024 * 1024:
                raise ValueError("File is larger than 30 MB")
            with open(self.real, "rb") as f:
                raw = f.read()
            if b"\0" in raw[:8192] and not force:
                raise ValueError("This looks like a binary file")
            text = raw.decode("utf-8", errors="surrogateescape")
        if "\r\n" in text and text.count("\r\n") * 2 >= text.count("\n"):
            self.eol = "\r\n"
        text = text.replace("\r\n", "\n")
        self.final_nl = text.endswith("\n") or text == ""
        lines = text.split("\n")
        if text.endswith("\n"):
            lines.pop()
        self.lines = lines or [""]
        self.saved_lines = list(self.lines)
        self.use_tabs = sum(1 for l in self.lines if l.startswith("\t")) > sum(1 for l in self.lines if l.startswith("  "))
        self.cmt, self.code = lang_for(self.path, self.lines[0] if self.lines else "")
        self._rx = build_regex(self.cmt)
        self._hl.cache_clear()

    def data(self):
        return self.eol.join(self.lines) + (self.eol if self.final_nl else "")

    def save(self):
        target = self.real
        d = os.path.dirname(target) or "."
        os.makedirs(d, exist_ok=True)
        data = self.data().encode("utf-8", errors="surrogateescape")
        tmp = target + ".imtmp"
        try:
            with open(tmp, "wb") as f:
                f.write(data)
            if os.path.exists(target):
                shutil.copymode(target, tmp)
            os.replace(tmp, target)
        except OSError:
            try:
                os.remove(tmp)
            except OSError:
                pass
            with open(target, "wb") as f:  # e.g. read-only folder but writable file
                f.write(data)
        self.saved_lines = list(self.lines)
        self.modified = False
        self.last_kind = None
        self.drop_recovery()

    # ------------------------------------------------------------- recovery
    def rec_file(self):
        h = hashlib.sha1(self.real.encode("utf-8", "surrogateescape")).hexdigest()[:16]
        return os.path.join(self.rec_dir, h + ".rec")

    def write_recovery(self):
        try:
            os.makedirs(self.rec_dir, exist_ok=True)
            with open(self.rec_file(), "wb") as f:
                f.write(self.data().encode("utf-8", errors="surrogateescape"))
        except OSError:
            pass

    def drop_recovery(self):
        try:
            os.remove(self.rec_file())
        except OSError:
            pass

    def recovery_text(self):
        try:
            with open(self.rec_file(), "rb") as f:
                return f.read().decode("utf-8", errors="surrogateescape")
        except OSError:
            return None

    # ------------------------------------------------------------ model: text
    def checkpoint(self, kind):
        if kind == "discrete" or kind != self.last_kind:
            self.undo.append((list(self.lines), self.cy, self.cx))
            if len(self.undo) > 300:
                del self.undo[0]
        self.redo.clear()
        self.select_mode = False  # any edit ends select mode
        self.last_kind = kind
        self.modified = True
        self.dirty_since_auto = True

    def do_undo(self):
        if not self.undo:
            return False
        self.redo.append((list(self.lines), self.cy, self.cx))
        self.lines, self.cy, self.cx = self.undo.pop()
        self.after_history()
        return True

    def do_redo(self):
        if not self.redo:
            return False
        self.undo.append((list(self.lines), self.cy, self.cx))
        self.lines, self.cy, self.cx = self.redo.pop()
        self.after_history()
        return True

    def after_history(self):
        self.anchor = None
        self.last_kind = None
        self.modified = self.lines != self.saved_lines
        self.dirty_since_auto = True
        self.cy = min(self.cy, len(self.lines) - 1)
        self.cx = min(self.cx, len(self.lines[self.cy]))
        self.sync_want()

    def sel_range(self):
        if self.anchor is None:
            return None
        a, b = self.anchor, (self.cy, self.cx)
        if a == b:
            return None
        return (a, b) if a < b else (b, a)

    def get_text(self, a, b):
        (y1, x1), (y2, x2) = a, b
        if y1 == y2:
            return self.lines[y1][x1:x2]
        parts = [self.lines[y1][x1:]] + self.lines[y1 + 1:y2] + [self.lines[y2][:x2]]
        return "\n".join(parts)

    def delete_range(self, a, b):
        (y1, x1), (y2, x2) = a, b
        if y1 == y2:
            self.lines[y1] = self.lines[y1][:x1] + self.lines[y1][x2:]
        else:
            self.lines[y1] = self.lines[y1][:x1] + self.lines[y2][x2:]
            del self.lines[y1 + 1:y2 + 1]
        self.cy, self.cx = y1, x1
        self.anchor = None

    def insert_raw(self, s):
        s = s.replace("\r\n", "\n").replace("\r", "\n")
        parts = s.split("\n")
        line = self.lines[self.cy]
        head, tail = line[:self.cx], line[self.cx:]
        if len(parts) == 1:
            self.lines[self.cy] = head + parts[0] + tail
            self.cx += len(parts[0])
        else:
            self.lines[self.cy] = head + parts[0]
            self.lines[self.cy + 1:self.cy + 1] = parts[1:-1] + [parts[-1] + tail]
            self.cy += len(parts) - 1
            self.cx = len(parts[-1])

    def remove_selection(self):
        sel = self.sel_range()
        if sel:
            self.checkpoint("discrete")
            self.delete_range(*sel)
            return True
        self.anchor = None
        return False

    def type_text(self, s):
        """Typed or pasted text (a multi-character string is treated as a paste)."""
        if not s:
            return
        had_sel = self.remove_selection()
        self.checkpoint("discrete" if (len(s) > 1 or s == "\n" or had_sel) else "type")
        if s == "\n" and self.autoindent:
            line = self.lines[self.cy]
            indent = re.match(r"[ \t]*", line[:self.cx]).group(0)
            before = line[:self.cx].rstrip()
            extra = ""
            if before and before[-1] in ":{([":
                extra = "\t" if self.use_tabs else " " * self.tab
            self.insert_raw("\n" + indent + extra)
        else:
            self.insert_raw(s)
        self.sync_want()

    def backspace(self):
        if self.remove_selection():
            return
        if self.cx > 0:
            self.checkpoint("del")
            line = self.lines[self.cy]
            self.lines[self.cy] = line[:self.cx - 1] + line[self.cx:]
            self.cx -= 1
        elif self.cy > 0:
            self.checkpoint("discrete")
            prev = self.lines[self.cy - 1]
            self.lines[self.cy - 1] = prev + self.lines[self.cy]
            del self.lines[self.cy]
            self.cy -= 1
            self.cx = len(prev)
        self.sync_want()

    def delete(self):
        if self.remove_selection():
            return
        line = self.lines[self.cy]
        if self.cx < len(line):
            self.checkpoint("del")
            self.lines[self.cy] = line[:self.cx] + line[self.cx + 1:]
        elif self.cy < len(self.lines) - 1:
            self.checkpoint("discrete")
            self.lines[self.cy] = line + self.lines[self.cy + 1]
            del self.lines[self.cy + 1]

    def selected_rows(self):
        sel = self.sel_range()
        if sel:
            y2 = sel[1][0] - (1 if sel[1][1] == 0 and sel[1][0] > sel[0][0] else 0)
            return sel[0][0], y2
        return self.cy, self.cy

    def indent(self):
        if self.sel_range():
            y1, y2 = self.selected_rows()
            self.checkpoint("discrete")
            pad = "\t" if self.use_tabs else " " * self.tab
            for y in range(y1, y2 + 1):
                if self.lines[y]:
                    self.lines[y] = pad + self.lines[y]
            self.fix_after_block()
        else:
            self.remove_selection()
            self.checkpoint("discrete")
            if self.use_tabs:
                self.insert_raw("\t")
            else:
                col = self.disp_x(self.lines[self.cy], self.cx)
                self.insert_raw(" " * (self.tab - col % self.tab))
            self.sync_want()

    def unindent(self):
        y1, y2 = self.selected_rows()
        self.checkpoint("discrete")
        for y in range(y1, y2 + 1):
            line = self.lines[y]
            if line.startswith("\t"):
                self.lines[y] = line[1:]
            else:
                n = min(self.tab, len(line) - len(line.lstrip(" ")))
                self.lines[y] = line[n:]
        self.fix_after_block()

    def fix_after_block(self):
        self.cx = min(self.cx, len(self.lines[self.cy]))
        if self.anchor:
            self.anchor = (self.anchor[0], min(self.anchor[1], len(self.lines[self.anchor[0]])))
        self.sync_want()

    def toggle_comment(self):
        y1, y2 = self.selected_rows()
        rows = [y for y in range(y1, y2 + 1) if self.lines[y].strip()]
        if not rows:
            return
        self.checkpoint("discrete")
        if isinstance(self.cmt, tuple):
            op, cl = self.cmt
            on = all(self.lines[y].strip().startswith(op) and self.lines[y].rstrip().endswith(cl) for y in rows)
            for y in rows:
                l = self.lines[y]
                ind = l[:len(l) - len(l.lstrip())]
                body = l.strip()
                if on:
                    body = body[len(op):-len(cl)].strip()
                    self.lines[y] = ind + body
                else:
                    self.lines[y] = ind + op + " " + body + " " + cl
        else:
            p = self.cmt
            on = all(self.lines[y].lstrip().startswith(p) for y in rows)
            ind = min(len(self.lines[y]) - len(self.lines[y].lstrip()) for y in rows)
            for y in rows:
                l = self.lines[y]
                if on:
                    i = l.index(p)
                    rest = l[i + len(p):]
                    if rest.startswith(" "):
                        rest = rest[1:]
                    self.lines[y] = l[:i] + rest
                else:
                    self.lines[y] = l[:ind] + p + " " + l[ind:]
        self.fix_after_block()

    def duplicate_line(self):
        self.checkpoint("discrete")
        self.lines.insert(self.cy + 1, self.lines[self.cy])
        self.cy += 1
        self.anchor = None

    def delete_line(self):
        self.checkpoint("discrete")
        if len(self.lines) == 1:
            self.lines[0] = ""
        else:
            del self.lines[self.cy]
            self.cy = min(self.cy, len(self.lines) - 1)
        self.cx = min(self.cx, len(self.lines[self.cy]))
        self.anchor = None
        self.sync_want()

    # ------------------------------------------------------- clipboard ops
    def set_sysclip(self, text):
        if not self.sysclip:
            return
        try:
            subprocess.run(["termux-clipboard-set"], input=text.encode("utf-8", "replace"), timeout=2,
                           stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        except Exception:
            pass

    def get_sysclip(self):
        if not (self.sysclip and shutil.which("termux-clipboard-get")):
            return None
        try:
            r = subprocess.run(["termux-clipboard-get"], capture_output=True, timeout=2)
            t = r.stdout.decode("utf-8", "replace")
            return t if t else None
        except Exception:
            return None

    def copy(self, cut=False):
        sel = self.sel_range()
        if sel:
            self.clip, self.clip_line = self.get_text(*sel), False
            if cut:
                self.checkpoint("discrete")
                self.delete_range(*sel)
                self.sync_want()
        else:
            self.clip, self.clip_line = self.lines[self.cy] + "\n", True
            if cut:
                self.delete_line()
        self.set_sysclip(self.clip)
        self.anchor = None
        self.select_mode = False
        return len(self.clip)

    def paste(self):
        sysc = self.get_sysclip()
        text, as_line = (sysc, False) if (sysc is not None and sysc != self.clip) else (self.clip, self.clip_line)
        if not text:
            return False
        if as_line and not self.sel_range():
            self.checkpoint("discrete")
            x = self.cx
            self.cx = 0
            self.insert_raw(text)
            self.cx = min(x, len(self.lines[self.cy]))
        else:
            self.remove_selection()
            self.checkpoint("discrete")
            self.insert_raw(text)
        self.sync_want()
        return True

    # ------------------------------------------------------------ searching
    def find_from(self, query, y, x):
        rx = re.compile(re.escape(query), re.I)
        n = len(self.lines)
        for k in range(n + 1):
            yy = (y + k) % n
            start = x if k == 0 else 0
            m = rx.search(self.lines[yy], start)
            if m:
                return yy, m.start(), m.end(), (yy < y or (yy == y and k > 0 and False)) or k == n
        return None

    def find_next(self, query):
        if not query:
            return None
        sel = self.sel_range()
        y, x = (sel[1] if sel else (self.cy, self.cx))
        hit = self.find_from(query, y, x)
        if not hit:
            return None
        yy, s, e, wrapped = hit
        if (yy, s) < (y, x):
            wrapped = True
        self.anchor = (yy, s)
        self.cy, self.cx = yy, e
        self.sync_want()
        return wrapped

    def replace_all(self, query, repl):
        rx = re.compile(re.escape(query), re.I)
        count = 0
        new = []
        for l in self.lines:
            n_l, k = rx.subn(lambda m: repl, l)
            count += k
            new.append(n_l)
        if count:
            self.checkpoint("discrete")
            self.lines = new
            self.cy = min(self.cy, len(self.lines) - 1)
            self.cx = min(self.cx, len(self.lines[self.cy]))
            self.anchor = None
        return count

    # --------------------------------------------------------------- cursor
    def disp_x(self, line, x):
        col = 0
        t = self.tab
        for ch in line[:x]:
            col += (t - col % t) if ch == "\t" else cw(ch)
        return col

    def x_from_disp(self, line, col):
        c = 0
        t = self.tab
        for i, ch in enumerate(line):
            w = (t - c % t) if ch == "\t" else cw(ch)
            if c + w > col:
                return i
            c += w
        return len(line)

    def sync_want(self):
        self.want = self.disp_x(self.lines[self.cy], self.cx)

    def begin_move(self, extend):
        if extend or self.select_mode:
            if self.anchor is None:
                self.anchor = (self.cy, self.cx)
        else:
            self.anchor = None

    def move_h(self, d, extend=False):
        self.begin_move(extend)
        if d < 0:
            if self.cx > 0:
                self.cx -= 1
            elif self.cy > 0:
                self.cy -= 1
                self.cx = len(self.lines[self.cy])
        else:
            if self.cx < len(self.lines[self.cy]):
                self.cx += 1
            elif self.cy < len(self.lines) - 1:
                self.cy += 1
                self.cx = 0
        self.sync_want()
        self.last_kind = None

    def move_v(self, d, extend=False):
        self.begin_move(extend)
        ny = max(0, min(len(self.lines) - 1, self.cy + d))
        if ny == self.cy and d != 0:
            self.cx = 0 if d < 0 else len(self.lines[self.cy])
            self.sync_want()
        else:
            self.cy = ny
            self.cx = self.x_from_disp(self.lines[self.cy], self.want)
        self.last_kind = None

    def home(self, extend=False):
        self.begin_move(extend)
        line = self.lines[self.cy]
        first = len(line) - len(line.lstrip())
        self.cx = first if self.cx != first else 0
        self.sync_want()

    def end(self, extend=False):
        self.begin_move(extend)
        self.cx = len(self.lines[self.cy])
        self.sync_want()

    def goto(self, y, x=None):
        self.anchor = None if not self.select_mode else self.anchor
        self.cy = max(0, min(len(self.lines) - 1, y))
        self.cx = len(self.lines[self.cy]) if x is None else max(0, min(len(self.lines[self.cy]), x))
        self.sync_want()

    # ------------------------------------------------------------ highlighting
    def _hl_raw(self, line):
        attrs = [0] * len(line)
        if not self.code:
            return tuple(attrs)
        for m in self._rx.finditer(line):
            kind = m.lastgroup
            if kind == "k" and m.group() not in KEYWORDS:
                continue
            a = {"c": self.A_CMT, "s": self.A_STR, "n": self.A_NUM, "k": self.A_KW}[kind]
            for i in range(m.start(), m.end()):
                attrs[i] = a
        return tuple(attrs)

    # ================================================================== UI
    def flash(self, text, secs=4):
        self.msg = text
        self.msg_until = time.time() + secs

    def init_colors(self):
        self.A_TITLE = self.A_B1 = self.A_B2 = self.A_GUT = self.A_CMT = self.A_STR = 0
        self.A_NUM = self.A_KW = self.A_ERR = self.A_CUR = 0
        self.A_B1 = curses.A_REVERSE
        self.A_B2 = curses.A_REVERSE | curses.A_DIM
        self.A_TITLE = curses.A_REVERSE | curses.A_BOLD
        self.A_GUT = curses.A_DIM
        self.A_CMT = curses.A_DIM
        self.A_STR = self.A_NUM = self.A_KW = curses.A_BOLD
        self.A_ERR = curses.A_BOLD
        try:
            curses.start_color()
            curses.use_default_colors()
        except curses.error:
            return
        if curses.COLORS < 256:
            return

        def lum(c):
            if c < 16:
                return 128
            if c >= 232:
                return (c - 232) * 10 + 8
            c -= 16
            r, g, b = c // 36, (c // 6) % 6, c % 6
            return (r * 55 + g * 55 + b * 55) // 3 if (r or g or b) else 0

        border = env_int("IM_ED_BORDER", 39)
        accent = env_int("IM_ED_ACCENT", 213)
        fg = lambda bg: 16 if lum(bg) > 110 else 231
        curses.init_pair(1, fg(border), border)
        curses.init_pair(2, fg(accent), accent)
        curses.init_pair(3, fg(border), border)
        curses.init_pair(4, 244, -1)
        curses.init_pair(5, 244, -1)
        curses.init_pair(6, 114, -1)
        curses.init_pair(7, 215, -1)
        curses.init_pair(8, 213, -1)
        curses.init_pair(9, 203, -1)
        self.A_TITLE = curses.color_pair(1) | curses.A_BOLD
        self.A_B1 = curses.color_pair(2)
        self.A_B2 = curses.color_pair(3)
        self.A_GUT = curses.color_pair(4)
        self.A_CMT = curses.color_pair(5)
        self.A_STR = curses.color_pair(6)
        self.A_NUM = curses.color_pair(7)
        self.A_KW = curses.color_pair(8) | curses.A_BOLD
        self.A_ERR = curses.color_pair(9) | curses.A_BOLD

    def layout(self):
        h, w = self.scr.getmaxyx()
        self.h, self.w = h, w
        self.th = max(1, h - 3)
        show = self.nums == "on" or (self.nums == "auto" and w >= 46)
        self.gw = len(str(len(self.lines))) + 1 if show else 0
        self.tw = max(1, w - self.gw)

    def scroll_to_cursor(self):
        if self.cy < self.top:
            self.top = self.cy
        elif self.cy >= self.top + self.th:
            self.top = self.cy - self.th + 1
        col = self.disp_x(self.lines[self.cy], self.cx)
        if col < self.left:
            self.left = max(0, col - 8)
        elif col >= self.left + self.tw - 1:
            self.left = col - self.tw + 10

    def put(self, y, x, s, attr=0):
        try:
            self.scr.addstr(y, x, s, attr)
        except curses.error:
            pass

    def draw_line(self, row, i):
        line = self.lines[i]
        t = self.tab
        sel = self.sel_range()
        s0 = s1 = None
        if sel and sel[0][0] <= i <= sel[1][0]:
            s0 = sel[0][1] if i == sel[0][0] else 0
            s1 = sel[1][1] if i == sel[1][0] else len(line) + 1
        attrs = self._hl(line) if self.hl_on else None
        col = 0
        last = None
        for idx, ch in enumerate(line):
            w = (t - col % t) if ch == "\t" else cw(ch)
            if col >= self.left + self.tw:
                break
            a = attrs[idx] if attrs else 0
            if s0 is not None and s0 <= idx < s1:
                a |= curses.A_REVERSE
            if ch == "\t":
                for k in range(w):
                    c = col + k
                    if self.left <= c < self.left + self.tw:
                        self.put(row, self.gw + c - self.left, " ", a)
            elif w == 0:
                if last:
                    self.put(row, last[0], last[1] + ch, last[2])
                    last = (last[0], last[1] + ch, last[2])
            elif col >= self.left and col + w <= self.left + self.tw:
                shown = "?" if (ord(ch) < 32 or 0xD800 <= ord(ch) <= 0xDFFF) else ch
                self.put(row, self.gw + col - self.left, shown, a)
                last = (self.gw + col - self.left, shown, a)
            col += w
        if s0 is not None and s1 > len(line) and self.left <= col < self.left + self.tw:
            self.put(row, self.gw + col - self.left, " ", curses.A_REVERSE)

    def bar_buttons(self):
        pages = [
            [("Save", "Sv", "save"), ("Undo", "Un", "undo"), ("Redo", "Re", "redo"), ("Find", "Fd", "find"),
             ("Copy", "Cp", "copy"), ("Paste", "Ps", "paste"), ("Exit", "Ex", "exit"), ("More", "..", "more")],
            [("Cut", "Ct", "cut"), ("All", "Al", "all"), ("Select", "Sl", "select"), ("Repl", "Rp", "replace"),
             ("Go", "Go", "goto"), ("Cmnt", "//", "comment"), ("Help", "?", "help"), ("Back", "<", "more")],
        ]
        return pages[self.bar_page]

    def draw_bar(self):
        y = self.h - 1
        btns = self.bar_buttons()
        total = sum(len(b[0]) + 2 for b in btns)
        use = 0 if total <= self.w else 1
        widths = [len(b[use]) + 2 for b in btns]
        extra = max(0, self.w - sum(widths))
        per, rem = divmod(extra, len(btns))
        x = 0
        self.bar_hits = []
        for k, b in enumerate(btns):
            wd = widths[k] + per + (1 if k < rem else 0)
            label = b[use]
            if b[2] == "select" and self.select_mode:
                label = "Sel*" if use == 0 else "S*"
            text = label.center(wd)[:max(0, self.w - x)]
            attr = self.A_B1 if k % 2 == 0 else self.A_B2
            if b[2] == "select" and self.select_mode:
                attr |= curses.A_BOLD | curses.A_UNDERLINE
            self.put(y, x, text, attr)
            self.bar_hits.append((x, x + wd, b[2]))
            x += wd

    def draw(self):
        self.layout()
        self.scroll_to_cursor()
        self.scr.erase()
        name = os.path.basename(self.path) or self.path
        mark = " [+]" if self.modified else ""
        mode = " SELECT" if self.select_mode else ""
        left = " IM Edit | %s%s%s" % (name, mark, mode)
        right = "Ln %d/%d Col %d " % (self.cy + 1, len(self.lines), self.cx + 1)
        title = left[:max(0, self.w - len(right) - 1)].ljust(self.w - len(right)) + right
        self.put(0, 0, title[:self.w], self.A_TITLE)
        for r in range(self.th):
            i = self.top + r
            if i >= len(self.lines):
                break
            if self.gw:
                num = str(i + 1).rjust(self.gw - 1) + " "
                self.put(1 + r, 0, num, self.A_GUT | (curses.A_BOLD if i == self.cy else 0))
            self.draw_line(1 + r, i)
        my = self.h - 2
        if time.time() < self.msg_until:
            self.put(my, 0, (" " + self.msg)[:self.w - 1], curses.A_BOLD)
        else:
            self.put(my, 0, " F1 help | Ctrl+S save+exit | Ctrl+Q quit"[:self.w - 1], self.A_GUT)
        self.draw_bar()
        cy = 1 + self.cy - self.top
        cx = self.gw + self.disp_x(self.lines[self.cy], self.cx) - self.left
        try:
            self.scr.move(max(1, min(self.th, cy)), max(0, min(self.w - 1, cx)))
        except curses.error:
            pass
        self.scr.refresh()

    # ------------------------------------------------------------- input
    def read_key(self):
        if self.pending:
            return self.pending.pop(0)
        try:
            k = self.scr.get_wch()
        except curses.error:
            return None
        if isinstance(k, str) and k >= " " and k != "\x7f":
            # collect fast input (a paste) into one chunk
            buf = [k]
            self.scr.timeout(0)
            try:
                while len(buf) < 100000:
                    try:
                        n = self.scr.get_wch()
                    except curses.error:
                        break
                    if isinstance(n, str) and (n >= " " and n != "\x7f" or n in "\n\r"):
                        buf.append("\n" if n == "\r" else n)
                    else:
                        self.pending.append(n)
                        break
            finally:
                self.scr.timeout(1500)
            return "".join(buf)
        if isinstance(k, str) and k == "\x1b":
            self.scr.timeout(0)
            try:
                n = self.scr.get_wch()  # Alt+key: ignore the pair
                return None
            except curses.error:
                return "\x1b"
            finally:
                self.scr.timeout(1500)
        return k

    def prompt(self, label, default=""):
        buf = list(default)
        pos = len(buf)
        while True:
            h, w = self.scr.getmaxyx()
            y = h - 2
            text = " " + label + "".join(buf)
            self.put(y, 0, " " * (w - 1), 0)
            self.put(y, 0, text[-(w - 1):], curses.A_BOLD)
            self.draw_bar_hint(label)
            try:
                self.scr.move(y, min(w - 1, 1 + len(label) + pos))
            except curses.error:
                pass
            self.scr.refresh()
            k = self.read_key()
            if k is None:
                continue
            if k in ("\n", "\r") or k == curses.KEY_ENTER:
                return "".join(buf)
            if k == "\x1b" or k == "\x07" or k == "\x11":
                return None
            if k in (curses.KEY_BACKSPACE, "\x7f", "\x08"):
                if pos > 0:
                    del buf[pos - 1]
                    pos -= 1
            elif k == curses.KEY_LEFT:
                pos = max(0, pos - 1)
            elif k == curses.KEY_RIGHT:
                pos = min(len(buf), pos + 1)
            elif k == curses.KEY_DC:
                if pos < len(buf):
                    del buf[pos]
            elif isinstance(k, str) and k >= " " and k != "\x7f":
                for c in k:
                    if c == "\n":
                        return "".join(buf)  # a fast paste that ends with Enter
                    buf.insert(pos, c)
                    pos += 1

    def draw_bar_hint(self, label):
        pass

    def ask(self, text, choices):
        while True:
            h, w = self.scr.getmaxyx()
            self.put(h - 2, 0, " " * (w - 1), 0)
            self.put(h - 2, 0, (" " + text)[:w - 1], curses.A_BOLD)
            self.scr.refresh()
            k = self.read_key()
            if isinstance(k, str):
                k = k.lower()
                if k in choices:
                    return k
                if k == "\x1b" or k == "\x07":
                    return choices[-1]

    # ----------------------------------------------------------- actions
    def act_save(self):
        try:
            self.save()
        except OSError as e:
            self.flash("Cannot save: %s" % e.strerror, 6)
            return
        if self.save_exit:
            return "quit"
        self.flash("Saved %s (%d lines)" % (os.path.basename(self.path), len(self.lines)))

    def act_save_keep(self):
        try:
            self.save()
            self.flash("Saved %s (%d lines)" % (os.path.basename(self.path), len(self.lines)))
        except OSError as e:
            self.flash("Cannot save: %s" % e.strerror, 6)

    def act_exit(self):
        if not self.modified:
            self.drop_recovery()
            return "quit"
        a = self.ask("Save changes?  (y) save  (n) discard  (c) cancel ", "ync")
        if a == "y":
            try:
                self.save()
            except OSError as e:
                self.flash("Cannot save: %s" % e.strerror, 6)
                return
            return "quit"
        if a == "n":
            self.drop_recovery()
            return "quit"
        self.flash("Cancelled")

    def act_undo(self):
        self.flash("Undo" if self.do_undo() else "Nothing to undo", 2)

    def act_redo(self):
        self.flash("Redo" if self.do_redo() else "Nothing to redo", 2)

    def act_find(self):
        q = self.prompt("Find: ", self.last_find)
        if q is None or q == "":
            return
        self.last_find = q
        self.act_find_next()

    def act_find_next(self):
        if not self.last_find:
            return self.act_find()
        r = self.find_next(self.last_find)
        if r is None:
            self.flash("Not found: " + self.last_find)
        else:
            self.flash("Search wrapped" if r else "Found", 2)

    def act_replace(self):
        q = self.prompt("Replace: ", self.last_find)
        if not q:
            return
        r = self.prompt("With: ", "")
        if r is None:
            return
        self.last_find = q
        done = 0
        self.anchor = None
        self.cy, self.cx = self.cy, self.cx
        while True:
            hit = self.find_next(q)
            if hit is None:
                break
            self.draw()
            a = self.ask("Replace?  (y) yes  (n) skip  (a) all  (q) stop ", "ynaq")
            if a == "q":
                break
            if a == "a":
                self.anchor = None
                done += self.replace_all(q, r)
                break
            if a == "y":
                sel = self.sel_range()
                self.checkpoint("discrete")
                self.delete_range(*sel)
                self.insert_raw(r)
                done += 1
        self.anchor = None
        self.flash("Replaced %d" % done)

    def act_goto(self):
        s = self.prompt("Go to line[:col]: ", "")
        if not s:
            return
        try:
            parts = s.replace(" ", "").split(":")
            y = int(parts[0]) - 1
            x = int(parts[1]) - 1 if len(parts) > 1 and parts[1] else None
        except ValueError:
            self.flash("Not a number")
            return
        self.goto(y, x)

    def act_copy(self):
        n = self.copy()
        self.flash("Copied %d characters" % n if not self.clip_line else "Copied the line", 2)

    def act_cut(self):
        self.copy(cut=True)
        self.flash("Cut", 2)

    def act_paste(self):
        self.flash("Pasted" if self.paste() else "Clipboard is empty", 2)

    def act_all(self):
        self.anchor = (0, 0)
        self.cy = len(self.lines) - 1
        self.cx = len(self.lines[self.cy])
        self.sync_want()
        self.flash("Selected all", 2)

    def act_select(self):
        self.select_mode = not self.select_mode
        if self.select_mode:
            self.anchor = (self.cy, self.cx)
            self.flash("Select mode: move the cursor or tap to extend")
        else:
            self.anchor = None
            self.flash("Select mode off", 2)

    def act_comment(self):
        self.toggle_comment()

    def act_more(self):
        self.bar_page = 1 - self.bar_page

    def act_help(self):
        lines = [
            "IM Edit %s - keys" % VERSION, "",
            "Ctrl+S  Save + exit      Ctrl+O  Save (stay)",
            "Ctrl+Q  Exit (asks)      Ctrl+Z / Ctrl+Y  Undo / Redo",
            "Ctrl+F  Find (F3 next)   Ctrl+R  Replace",
            "Ctrl+G  Go to line       Ctrl+A  Select all",
            "Ctrl+C  Copy  Ctrl+X Cut  Ctrl+V Paste",
            "Ctrl+/  Comment / uncomment",
            "Ctrl+B  Select mode (no Shift needed)",
            "Ctrl+D  Duplicate line   Ctrl+K  Delete line",
            "Tab / Shift+Tab  Indent / unindent",
            "F1 or Ctrl+H  This help  F2  Line numbers",
            "",
            "Copy / Cut with nothing selected = whole line.",
            "Tap the bottom bar; tap text to move the cursor.",
            "Unsaved work is auto-recovered after a crash.",
            "", "Press any key"]
        self.scr.erase()
        for i, l in enumerate(lines[:self.h - 1]):
            self.put(i, 1, l[:self.w - 2], self.A_TITLE if i == 0 else 0)
        self.scr.refresh()
        self.scr.timeout(-1)
        while self.read_key() is None:
            pass
        self.scr.timeout(1500)

    ACTIONS = {"save": "act_save", "undo": "act_undo", "redo": "act_redo", "find": "act_find",
               "copy": "act_copy", "paste": "act_paste", "exit": "act_exit", "more": "act_more",
               "cut": "act_cut", "all": "act_all", "select": "act_select", "replace": "act_replace",
               "goto": "act_goto", "comment": "act_comment", "help": "act_help"}

    CTRL = {"\x13": "save", "\x11": "exit", "\x1a": "undo", "\x19": "redo", "\x06": "find", "\x12": "replace",
            "\x07": "goto", "\x01": "all", "\x03": "copy", "\x18": "cut", "\x16": "paste", "\x1f": "comment",
            "\x08": "help", "\x0f": "save_keep", "\x02": "select", "\x0e": "find_next", "\x04": "dup", "\x0b": "delline"}

    def run_action(self, name):
        if name == "save_keep":
            return self.act_save_keep()
        if name == "find_next":
            return self.act_find_next()
        if name == "dup":
            return self.duplicate_line()
        if name == "delline":
            return self.delete_line()
        return getattr(self, self.ACTIONS[name])()

    def on_mouse(self):
        try:
            _, mx, my, _, b = curses.getmouse()
        except curses.error:
            return None
        press = getattr(curses, "BUTTON1_PRESSED", 0) | getattr(curses, "BUTTON1_CLICKED", 0) | \
            getattr(curses, "BUTTON1_RELEASED", 0)
        up = getattr(curses, "BUTTON4_PRESSED", 0)
        down = getattr(curses, "BUTTON5_PRESSED", 0)
        if up and b & up:
            self.top = max(0, self.top - 3)
            self.cy = max(0, min(self.cy, self.top + self.th - 1))
            return None
        if down and b & down:
            self.top = min(max(0, len(self.lines) - 1), self.top + 3)
            self.cy = max(self.cy, self.top)
            self.cx = self.x_from_disp(self.lines[self.cy], self.want)
            return None
        if not (b & press):
            return None
        if my == self.h - 1:
            for x0, x1, name in self.bar_hits:
                if x0 <= mx < x1:
                    return self.run_action(name)
            return None
        if 1 <= my <= self.th:
            y = self.top + my - 1
            if y < len(self.lines):
                if not self.select_mode:
                    self.anchor = None
                self.cy = y
                self.cx = self.x_from_disp(self.lines[y], max(0, mx - self.gw + self.left))
                self.sync_want()
        return None

    def handle(self, k):
        if k is None:
            if self.modified and self.dirty_since_auto and time.time() - self.last_auto > 3:
                self.write_recovery()
                self.dirty_since_auto = False
                self.last_auto = time.time()
            return None
        if isinstance(k, str):
            if k in self.CTRL:
                return self.run_action(self.CTRL[k])
            if k == "\x1b":
                self.anchor = None
                self.select_mode = False
                return None
            if k in ("\n", "\r"):
                self.type_text("\n")
            elif k == "\t":
                self.indent()
            elif k == "\x7f":
                self.backspace()
            elif k >= " ":
                self.type_text(k)
            return None
        if k == curses.KEY_MOUSE:
            return self.on_mouse()
        if k == curses.KEY_RESIZE:
            return None
        keymap = {
            curses.KEY_LEFT: lambda: self.move_h(-1), curses.KEY_RIGHT: lambda: self.move_h(1),
            curses.KEY_UP: lambda: self.move_v(-1), curses.KEY_DOWN: lambda: self.move_v(1),
            curses.KEY_SLEFT: lambda: self.move_h(-1, True), curses.KEY_SRIGHT: lambda: self.move_h(1, True),
            curses.KEY_SR: lambda: self.move_v(-1, True), curses.KEY_SF: lambda: self.move_v(1, True),
            curses.KEY_HOME: self.home, curses.KEY_END: self.end,
            curses.KEY_SHOME: lambda: self.home(True), curses.KEY_SEND: lambda: self.end(True),
            curses.KEY_PPAGE: lambda: self.move_v(-(self.th - 1)), curses.KEY_NPAGE: lambda: self.move_v(self.th - 1),
            curses.KEY_BACKSPACE: self.backspace, curses.KEY_DC: self.delete,
            curses.KEY_BTAB: self.unindent, curses.KEY_ENTER: lambda: self.type_text("\n"),
            curses.KEY_F1: self.act_help, curses.KEY_F2: self.toggle_nums, curses.KEY_F3: self.act_find_next,
        }
        fn = keymap.get(k)
        if fn:
            return fn()
        return None

    def toggle_nums(self):
        self.nums = "off" if self.gw else "on"

    # ------------------------------------------------------------ main loop
    def main(self, scr, goto_line=None):
        self.scr = scr
        os.environ.setdefault("ESCDELAY", "25")
        curses.raw()
        curses.noecho()
        scr.keypad(True)
        scr.timeout(1500)
        self.init_colors()
        if self.mouse_on:
            try:
                curses.mousemask(curses.ALL_MOUSE_EVENTS)
                curses.mouseinterval(0)
            except curses.error:
                pass
        for sig in (signal.SIGHUP, signal.SIGTERM):
            signal.signal(sig, self.on_signal)
        rec = self.recovery_text()
        if rec is not None and rec != self.data():
            self.layout()
            if self.ask("Unsaved changes from an earlier session were found. Recover? (y/n) ", "yn") == "y":
                self.checkpoint("discrete")
                self.undo.clear()
                text = rec.replace("\r\n", "\n")
                self.final_nl = text.endswith("\n") or text == ""
                ls = text.split("\n")
                if text.endswith("\n"):
                    ls.pop()
                self.lines = ls or [""]
                self.cy = self.cx = 0
                self.modified = True
            else:
                self.drop_recovery()
        if goto_line:
            self.goto(goto_line - 1)
        self.flash("Ctrl+S save+exit | tap the buttons below | F1 help", 5)
        while True:
            self.draw()
            res = self.handle(self.read_key())
            if res == "quit":
                return

    def on_signal(self, signum, frame):
        if self.modified:
            self.write_recovery()
        sys.exit(1)


def usage():
    print("IM Edit %s - editor of IM Termux Pro\nusage: imedit [+LINE] <file>...   (Ctrl+H inside for help)" % VERSION)


def main(argv):
    files = []
    line = None
    force = False
    for a in argv:
        if a in ("-h", "--help"):
            usage()
            return 0
        if a in ("-v", "--version"):
            print(VERSION)
            return 0
        if a == "--force":
            force = True
        elif a.startswith("+") and a[1:].isdigit():
            line = int(a[1:])
        else:
            files.append(a)
    if not files:
        usage()
        return 1
    rc = 0
    for path in files:
        ed = Editor(path)
        try:
            ed.load(force)
        except (OSError, ValueError) as e:
            sys.stderr.write("imedit: %s: %s\n" % (path, getattr(e, "strerror", None) or e))
            rc = 1
            continue
        try:
            curses.wrapper(lambda scr: ed.main(scr, line))
        except KeyboardInterrupt:
            pass
        line = None
    return rc


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
