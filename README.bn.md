<div align="center">

# ✨ IM Termux Pro

**Termux-এর জন্য দ্রুত, সুন্দর ও ওপেন সোর্স শেল — ফোনের কথা ভেবে বানানো।**

রঙিন ব্যানার · ফোনের তথ্য · স্মার্ট প্রম্পট · ছোট সহজ কমান্ড · নিজস্ব টাচ-ফ্রেন্ডলি এডিটর

![Version](https://img.shields.io/badge/version-1.3.0-39d7ff?style=for-the-badge)
![Platform](https://img.shields.io/badge/Termux-Android-3ddc84?style=for-the-badge&logo=android&logoColor=white)
![Shell](https://img.shields.io/badge/shell-zsh%20%7C%20bash-ff79c6?style=for-the-badge&logo=gnubash&logoColor=white)
![License](https://img.shields.io/badge/license-MIT-ffd166?style=for-the-badge)

[**English**](README.md) · [**বাংলা**](README.bn.md)

<img src="docs/images/startup.jpg" alt="IM Termux Pro" width="420">

</div>

---

## 🚀 কেন IM Termux Pro?

ফোনে লম্বা কমান্ড লেখা ধীর ও কষ্টের। এই টুল দেয়:

- 🎨 **প্রতিবার আলাদা রঙের ব্যানার**, স্ক্রিনের মাপ অনুযায়ী।
- 📱 **লাইভ প্যানেল**: আপনার নাম, ফোনের মডেল, Android ভার্সন, CPU, RAM ও স্টোরেজ (কত % ব্যবহার হয়েছে), ব্যাটারি ও আপটাইম।
- 💬 **দুই লাইনের প্রম্পট**: nickname, নাম, ফোল্ডার, git branch ও এরর স্ট্যাটাস।
- ⚡ **স্মার্ট কমান্ড**: প্রতিটি কাজের তিনটি নাম — Termux, Short, Full। `mk`, `make`, `mkdir` সবই চলে।
- 🧭 **স্মার্ট নেভিগেশন**: `cd dl`, `cd sd`, `cd doc` — লম্বা path মনে রাখা লাগে না।
- ✏️ **IM Edit**: নিচে **ট্যাপ করার বাটন বার** সহ নিজস্ব এডিটর। Ctrl চাপা লাগে না। `nano` আগের মতোই nano।
- 🛡️ **নিরাপদ ডিলিট**: ফোল্ডার জিজ্ঞেস না করে মোছে না, গুরুত্বপূর্ণ path সুরক্ষিত, চাইলে ট্র্যাশ ও Undo।
- 🔄 **এক শব্দে আপডেট**: `up s` — GitHub থেকে সব আপডেট, আপনার সেটিং অক্ষত।
- 🔓 **১০০% ওপেন সোর্স** (MIT)। Termux খুললে প্রজেক্টের কোনো প্রচার দেখায় না।

## 📦 ইনস্টল

> Android-এ [Termux](https://github.com/termux/termux-app) থাকলেই হবে। বাকি সব ইনস্টলার করে নেয়।

```bash
pkg install -y curl git && curl -fsSL https://raw.githubusercontent.com/IMALIMRANS/im-termux-pro/main/install.sh | bash
```

অথবা:

```bash
git clone https://github.com/IMALIMRANS/im-termux-pro
bash im-termux-pro/install.sh
```

ইনস্টলার যা করে:

1. Termux, ইন্টারনেট ও দরকারি প্যাকেজ (`git zsh figlet lsd nano python curl zip unzip …`) চেক করে, না থাকলে ইনস্টল করে।
2. **স্টোরেজ পারমিশন** চায়।
3. **ব্যানার টেক্সট**, **nickname**, **আপনার নাম** ও **থিম** জিজ্ঞেস করে।
4. আইকন ঠিকমতো দেখানোর জন্য **Nerd Font** বসাতে চায়।
5. zsh ও bash সেট করে (পুরনো `.zshrc`/`.bashrc` ব্যাকআপ থাকে) এবং নতুন শেল চালু করে।

অপশন: `--yes` · `--name X` · `--nick X` · `--banner X` · `--theme X` · `--no-font` · `--no-plugins`

## 📸 স্ক্রিনশট

<table>
  <tr>
    <td align="center"><b>স্টার্টআপ স্ক্রিন</b><br><img src="docs/images/startup-2.jpg" width="330"></td>
    <td align="center"><b>প্রতিবার নতুন রং</b><br><img src="docs/images/banner-colors.jpg" width="330"></td>
  </tr>
  <tr>
    <td align="center"><b>স্মার্ট নেভিগেশন ও আইকনসহ <code>ls</code></b><br><img src="docs/images/commands.jpg" width="330"></td>
    <td align="center"><b>সেটিং (<code>im config</code>)</b><br><img src="docs/images/config.jpg" width="330"></td>
  </tr>
</table>

<div align="center">

**IM Edit — ট্যাপ করার শর্টকাট বার**

<img src="docs/images/imedit.jpg" width="520" alt="IM Edit">

</div>

## 🖥️ স্টার্টআপ স্ক্রিন ও প্রম্পট

```
 ╭─ Good morning, IMRAN · Fri, 04 Dec
 │ Device   Infinix X6836
 │ Android  Android 13 (API 33)
 │ CPU      Mediatek MT6769 · 8 cores · aarch64
 │ RAM      ██████░░░░  58%  4.3G/7.5G
 ╰ Storage  ███████░░░  69%  75.0G/107.7G
```

```
┏─[nick〄name]-[sd/projects/app]-(main)
┗─❯❯❯
```

- `nick` = আপনার nickname, `name` = আপনার নাম। মাঝের `〄` চিহ্ন `PROMPT_SEP` দিয়ে বদলানো যায়।
- কমান্ড ফেল করলে `✘ কোড` দেখায় আর তীর লাল হয়ে যায়।
- প্রম্পটের রং: `PROMPT_COLOR=random` (প্রতি সেশনে নতুন) · `rainbow` (প্রতি কমান্ডে নতুন) · `theme`।
- ব্যানারের রং: `BANNER_COLOR=random` · `cycle` · `theme`।

## ⚡ কমান্ড

| কাজ | Termux | IM Short | IM Full |
|---|---|---|---|
| ফোল্ডার / ফাইল তৈরি | `mkdir` / `touch` | `mk Project` · `mk app/src/main.py` | `make …` |
| কপি | `cp -r` | `cp A B` | `copy A B` |
| সরানো / নাম বদল | `mv` | `mv A B` | `move A B` |
| ডিলিট | `rm -rf` | `rm Project` | `remove Project` |
| বর্তমান ফোল্ডার | `pwd` | `pwd` | `where` |
| তালিকা (আইকনসহ) | `ls` | `ls` · `la` · `ll` · `tree` | `list` |
| ফোল্ডারে যাওয়া | `cd` | `cd dl` · `cd sd` | `goto download` |
| ফাইল দেখা | `cat` | `cat f` | `read f` |
| ফাইল এডিট | `nano` | `ed f` | `edit f` |
| ফাইল খোঁজা | `find` | `fd *.txt` | `find *.txt` |
| লেখা খোঁজা | `grep` | `gp hello f` | `search hello f` |
| ZIP | `zip -r` | `zip a.zip dir` | `compress a.zip dir` |
| Extract | `unzip` | `uz a.zip` | `extract a.zip` |
| Python | `python` | `py app.py` · `py s 8000` · `py stop` | `python server 8000` |
| প্যাকেজ | `pkg` | `pkg install git` | `package install git` |
| Git | `git` | `gt clone user/repo` | `git …` |
| পরিষ্কার | `clear` | `cls` | `clearscreen` |
| ইতিহাস | `history` | `his` · `his 20` | `history` |
| সাহায্য | `--help` | `help mk` | `help make` |
| আপডেট | `pkg upgrade` | `up s` | `up system` |

➡️ বিস্তারিত: **[docs/COMMANDS.md](docs/COMMANDS.md)** (ইংরেজিতে), অথবা Termux-এ `help commands`।

### 🧭 স্মার্ট নেভিগেশন

| লিখুন | যাবে |
|---|---|
| `cd sd` | Internal Storage `/storage/emulated/0` |
| `cd dl` | Download |
| `cd doc` | Documents |
| `cd pic` | Pictures |
| `cd mus` | Music |
| `cd vid` | Movies |
| `cd dcim` | Camera |
| `cd home` | `~` |
| `cd @work` | বুকমার্ক (`mark work` দিয়ে বর্তমান ফোল্ডার সেভ হয়) |
| `..` `...` `....` | ১ / ২ / ৩ ধাপ উপরে |

একই নামের আসল ফোল্ডার থাকলে সেটাই আগে যায়।

### 🛡️ নিরাপত্তা

- `rm Project` ফোল্ডার মোছার আগে জিজ্ঞেস করে। `/`, home, internal storage ও সিস্টেম ফোল্ডার **কখনো** মোছে না।
- `im config set SAFE_DELETE on` দিলে `rm` ট্র্যাশে সরায়; `trash` তালিকা দেখায়, `trash restore` ফেরত আনে।
- আসল টুল ঠিকঠাক চলে: Makefile থাকলে `make` আসল GNU make, `find . -name x` আসল find।

### 🧰 Termux-এর বাড়তি সুবিধা

| কমান্ড | কাজ |
|---|---|
| `mark work` · `j work` · `cd @work` | ফোল্ডার মনে রাখা, যেকোনো জায়গা থেকে ফেরা |
| `trash` · `trash restore 2` | ডিলিট ফেরত আনা |
| `wake on` / `wake off` | স্ক্রিন বন্ধ থাকলেও Termux চালু রাখা |
| `batt` | ব্যাটারি |
| `myip` · `wx dhaka` · `calc 12*7+3` | IP, আবহাওয়া, ক্যালকুলেটর |
| `note কিছু লিখুন` · `note` | ছোট নোটবই |
| `clean` | ক্যাশ খালি করা |
| `cb file` | ক্লিপবোর্ড (termux-api লাগে) |
| `mkcd` · `bk` · `sz` · `op` · `get` | ফোল্ডার বানিয়ে ঢোকা, ব্যাকআপ কপি, সাইজ, ওপেন, ডাউনলোড |

## ✏️ IM Edit — নিজস্ব এডিটর

`ed file` বা `edit file` লিখলে IM Edit খোলে। `nano file` লিখলে আগের মতোই nano।

- **নিচে ট্যাপ করার বাটন বার**: `Save · Undo · Redo · Find · Copy · Paste · Exit · More` (More-এ `Cut · All · Select · Repl · Go · Cmnt · Help`)।
- **Shift ছাড়া সিলেক্ট**: `Select` বাটন (বা `Ctrl+B`) চেপে সরান বা ট্যাপ করুন।
- রঙিন কোড, অটো-ইনডেন্ট, লাইন নম্বর, খোঁজা ও Replace, লাইনে যাওয়া, কমেন্ট টগল।
- ক্র্যাশের পর **সেভ না করা লেখা ফেরত** পাওয়া যায়; সেভ নিরাপদ পদ্ধতিতে হয়।

| শর্টকাট | কাজ | শর্টকাট | কাজ |
|---|---|---|---|
| `Ctrl+S` | সেভ + বের | `Ctrl+F` | খোঁজা (`F3` পরেরটা) |
| `Ctrl+O` | সেভ, থাকা | `Ctrl+R` | Replace |
| `Ctrl+Q` | বের (সেভ করবে কিনা জিজ্ঞেস করে) | `Ctrl+G` | লাইনে যাওয়া |
| `Ctrl+Z` | Undo | `Ctrl+A` | সব সিলেক্ট |
| `Ctrl+Y` | Redo | `Ctrl+C` `X` `V` | কপি · কাট · পেস্ট |
| `Ctrl+/` | কমেন্ট | `Ctrl+B` | সিলেক্ট মোড |
| `F1` / `Ctrl+H` | সাহায্য | `F2` | লাইন নম্বর |

বিস্তারিত: **[docs/EDITOR.md](docs/EDITOR.md)**। অন্য এডিটর চাইলে: `im config set EDITOR_CMD nano`।

## 🧩 নিজের কমান্ড

`im cmd` লিখুন, প্রতি লাইনে একটি নিয়ম লিখুন, Save করলেই নিজে Reload হয়। ফাইলটি আগে খালি থাকে।

```text
mk=make
make=mkdir
cp=copy
copy=cp
ed=edit
edit=nano
gs=git status
```

## 🎨 থিম

`im theme` দিয়ে তালিকা, `im theme ocean` দিয়ে বদল।

| থিম | রূপ |
|---|---|
| `neon` | সায়ান, নীল ও ম্যাজেন্টা (ডিফল্ট) |
| `ocean` | শান্ত নীল ও টিল |
| `matrix` | হ্যাকার সবুজ |
| `sunset` | কমলা, গোলাপি, বেগুনি |
| `dracula` | বেগুনি, গোলাপি, সায়ান |
| `mono` | সাদা-কালো |

## ⚙️ সেটিং

```bash
im config                          # সব দেখুন
im config set PROMPT_COLOR rainbow # একটি বদলান
im nick rony · im name "Imran" · im banner IMRAN
```

সব সেটিংয়ের ব্যাখ্যা: **[docs/CONFIG.md](docs/CONFIG.md)** অথবা `help config`।

## 🔄 আপডেট

```bash
up s          # বা: up system → core, command, theme, package, config migration
up core       # শুধু টুল
up pkg        # শুধু Termux প্যাকেজ
up check      # নতুন ভার্সন আছে কিনা
```

আপনার সেটিং, কমান্ড, বুকমার্ক ও নোট `~/.config/im-termux-pro`-এ থাকে, আপডেটে মোছে না। Termux নতুন করে ইনস্টলের আগে `im backup`, পরে `im restore`।

## 📚 Termux-এর ভেতরে সাহায্য

```bash
help            # সম্পূর্ণ ম্যানুয়াল (im help-ও একই)
help editor     # একটি বিষয়: commands nav editor tool config themes custom update tips
help mk         # একটি কমান্ড
im list         # সব কমান্ডের নাম
im doctor       # স্বাস্থ্য পরীক্ষা   (im doctor fix → যা নেই ইনস্টল করে)
```

## ❓ সাধারণ সমস্যা

- **`ls`-এর আইকন ভাঙা দেখায়** → `install.sh` আবার চালিয়ে ফন্টের প্রশ্নে `y` দিন।
- **`ed` এখনও nano খোলে** → `pkg install python`, তারপর `im config set EDITOR_CMD im`, নতুন সেশন খুলুন।
- **`cd dl` ফোল্ডার পায় না** → `termux-setup-storage` চালান।
- **এডিটরের বাটনে ট্যাপ কাজ করে না** → কিবোর্ড শর্টকাট ব্যবহার করুন; ট্যাপ বন্ধ করতে `im config set EDITOR_MOUSE off`।
- **ব্যানার/প্যানেল চাই না** → `im config set SHOW_BANNER off` · `im config set SHOW_INFO off`
- **মুছে ফেলতে চাই** → `im uninstall`

## 👤 ডেভেলপার ও লিংক

| | |
|---|---|
| **ডেভেলপার** | **IM AL IMRAN S** |
| 🌐 ওয়েবসাইট | https://imalimrans.pages.dev |
| 📝 ব্লগ পোস্ট / প্রজেক্ট পেজ | https://imalimrans.pages.dev/im-termux-pro |
| 🐙 GitHub প্রোফাইল | https://github.com/IMALIMRANS |
| 📦 রিপোজিটরি | https://github.com/IMALIMRANS/im-termux-pro |
| ▶️ YouTube | https://youtube.com/@imalimrans |

## 🤝 অবদান

Fork করুন, বদলান, Pull Request দিন। `lib/*.sh` ফাইল যেন **bash ও zsh দুটোতেই** চলে সেদিকে খেয়াল রাখুন। সমস্যা বা নতুন ফিচারের আইডিয়া থাকলে [Issue খুলুন](https://github.com/IMALIMRANS/im-termux-pro/issues)।

## 📄 লাইসেন্স

কোড: [MIT](LICENSE) © IM AL IMRAN S · ফন্ট: *MesloLGS NF* (Apache-2.0) — [assets/fonts/NOTICE.md](assets/fonts/NOTICE.md)

<div align="center">

ভালো লাগলে রিপোজিটরিতে ⭐ দিন এবং [YouTube](https://youtube.com/@imalimrans)-এ সাবস্ক্রাইব করুন।

</div>
