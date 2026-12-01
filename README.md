<p align="center"><img src="assets/banner_hero.png" width="100%" alt="Yen's Macros: drag edit and pickup, one script"></p>

<p align="center">
  <a href="https://github.com/yensobased1/yens-macros/releases/latest"><b>⬇️ Download the latest release</b></a> &nbsp;·&nbsp; <a href="GUIDE.md"><b>📖 User guide</b></a> &nbsp;·&nbsp; <a href="CHANGELOG.md"><b>📜 Update log</b></a> &nbsp;·&nbsp; <a href="LICENSE"><b>📄 MIT License</b></a>
</p>

<p align="center">
  <a href="https://github.com/yensobased1/yens-macros/actions/workflows/build.yml"><img src="https://github.com/yensobased1/yens-macros/actions/workflows/build.yml/badge.svg" alt="Build"></a>
  <img src="https://img.shields.io/badge/AutoHotkey-v2-000000?style=flat&labelColor=000000&color=ffffff" alt="AutoHotkey v2">
  <img src="https://img.shields.io/badge/Windows-10%20%2F%2011-000000?style=flat&labelColor=000000&color=ffffff" alt="Windows 10 / 11">
  <img src="https://img.shields.io/badge/license-MIT-000000?style=flat&labelColor=000000&color=ffffff" alt="MIT">
</p>

# 円 Yen's Macros

**Three Fortnite macros in one small AutoHotkey v2 (AHK) script.** Drag edit holds your Select key for you so you can sweep across tiles, pickup spams your interact key while you scroll down, and sprint kicks in the moment an edit is confirmed. Everything is set up in a black and white settings window.

<p align="center"><img src="assets/demo_drag_edit.gif" width="100%" alt="Animated illustration of drag edit"></p>
<p align="center"><sub>Illustration of drag edit, not gameplay footage.</sub></p>

<p align="center"><img src="assets/banner_flow.png" width="100%" alt="How drag edit works: hold Edit, drag, Select up, Edit up"></p>

<table>
  <tr>
    <td width="50%"><img src="assets/feature_drag.png" alt="Drag edit"></td>
    <td width="50%"><img src="assets/feature_pickup.png" alt="Pickup"></td>
  </tr>
  <tr>
    <td><img src="assets/feature_sprint.png" alt="Sprint macro"></td>
    <td><img src="assets/feature_keys.png" alt="Custom keys"></td>
  </tr>
  <tr>
    <td><img src="assets/feature_themes.png" alt="Themes and theme maker"></td>
    <td><img src="assets/feature_safety.png" alt="Never stuck"></td>
  </tr>
</table>

## ✨ Features
- ✏️ **Drag edit:** hold **E** and the macro holds **H** (Select) too, so you drag across tiles. On release it lets go of Select first (confirms), then Edit
- ⚡ **Two speeds:** Fast or Slow, or your own millisecond (ms) timing
- ✌️ **Double edit:** one key (**X**) does two edit, select and confirm cycles, with a gap slider to aim in between
- 🧱 **Build turbo:** hold a build key to place pieces again and again, always or only while a hold key is held (off by default, higher ban risk)
- ✋ **Hold to enable:** macros only work while you hold a key you pick
- 🔁 **Edit reset:** one key opens the edit, resets it and confirms (**Z** by default)
- 👤 **Profiles:** keep different setups (Build, Zero build...) and switch with a hotkey
- ⌨️ **Separate on/off keys** for each macro, on top of the master **F8**
- ⚪ **Status dot:** optional corner light, white = active, grey = paused
- 📦 **Import / export:** back up everything to a file, or share a profile as a one-line code
- 🏃 **Sprint macro:** sprints right after you confirm an edit (**Left Shift** by default). **TAP** for Fortnite's Toggle Sprint, **HOLD** to keep sprinting while you hold forward
- 🖱️ **Pickup:** scroll the wheel **down** (or hold any trigger you pick) and it presses **F** up to 300 times per second (60 by default)
- 🎨 **Themes:** Black, White, Graphite or Custom, switched live, title bar included
- 🧪 **Theme maker:** pick a background, text and accent colour in hex, everything else is blended from them
- ⌨️ **Rebind anything:** Edit, Select, Pick-up, Pickup trigger, on/off, Settings and Quit, saved to `dragedit.ini`
- 🖱️ **Mouse buttons too:** bind right, middle, side buttons (Mouse 4 / 5) or the wheel. Wheel triggers spam while you scroll, held triggers spam while you hold
- 📜 **Update log** built in (**F9 → UPDATE LOG**), with a What's new popup after each update
- 🏠 **Off in lobby / menus:** macros pause while the mouse cursor is showing (lobby, menus, map, inventory), so E and the wheel work normally there. A setting, on by default
- 🪟 **Open on start:** start quietly in the **tray** or open the settings **window**
- 💬 **Status in the tray:** hover the icon to see Active, Paused or Off
- 🛡️ **Never stuck:** only active while Fortnite is focused, a watchdog releases every key if you alt-tab, and everything is released on exit
- ⬆️ **Auto update:** checks this repo when it starts, downloads the new `.exe`, checks its SHA-256 and restarts itself. Or press **CHECK NOW** in the settings
- 円 **Its own icon** in the tray and on the `.exe`

## ⚡ One-line install
Open **PowerShell** and paste:

```powershell
irm https://raw.githubusercontent.com/yensobased1/yens-macros/main/install.ps1 | iex
```

It downloads `yens_macros.exe` from this repo, **checks its SHA-256**, puts it in `%LOCALAPPDATA%\YensMacros`, adds **Yen's Macros** to the Start menu and starts it. Read [`install.ps1`](install.ps1) first if you like: it's 35 lines.

## 🚀 How to use
1. Download **`yens_macros.exe`** from the [latest release](https://github.com/yensobased1/yens-macros/releases/latest) (no AutoHotkey needed). Using the `.ahk` instead? Put **`start_yens_macros.bat`** next to it and double-click that: it installs [AutoHotkey v2](https://www.autohotkey.com/) for you if it's missing.
2. Double-click it and click **Yes** (it runs as administrator so Fortnite accepts its keys).
3. Press **F9** to open the settings and check your binds.
4. Play. Hold **E** to drag edit, scroll **down** to pick up.

| Key | Action |
|---|---|
| **E** (hold) | Drag edit, then sprint when you let go |
| **Wheel down** | Pickup spam (trigger is customizable) |
| **F8** | Macros on / off |
| **F9** | Settings |
| **F10** | Quit |

> Keep `yens_macros.exe` and `dragedit.ini` in the same folder: that's where your settings live.

## 🎨 Themes
| Theme | Background | Text | Accent |
|---|---|---|---|
| **Black** (default) | `000000` | `FFFFFF` | `FFFFFF` |
| **White** | `FFFFFF` | `000000` | `000000` |
| **Graphite** | `141414` | `F2F2F2` | `E8E8E8` |
| **Custom** | yours | yours | yours |

Open **F9 → MAKER**, type three hex colours (or tap **START FROM**) and click **APPLY THEME**. It refuses colours that would make text unreadable.

<p align="center"><img src="assets/banner_build.png" width="100%" alt="Built by GitHub Actions"></p>

## 🏗️ How it's built
Every push runs [`.github/workflows/build.yml`](.github/workflows/build.yml) on a Windows runner:
1. Downloads **AutoHotkey v2** and **Ahk2Exe** from their official GitHub releases
2. Syntax-checks `yens_macros.ahk` with real AutoHotkey (`/validate`)
3. Builds `yens_macros.exe` with the icon, and checks it's bigger than 500 KB
4. Writes `SHA256SUMS.txt` and uploads both as a build artifact
5. On `main`: commits the fresh `.exe` back to the repo. On a release: attaches it to the release

No tokens, keys or webhooks live in this repo.

## 🛡️ Antivirus may flag it (false positive)
Compiled AutoHotkey programs are often flagged by heuristics, because they run as **Administrator** and use a **keyboard hook**. That's how every macro tool works.
1. **Check it's the real file:** compare its SHA-256 with `SHA256SUMS.txt` on the [release page](https://github.com/yensobased1/yens-macros/releases/latest).
2. **Allow it:** Windows Security → Virus & threat protection → **Protection history** → the entry → **Actions → Allow on device**.
3. **Or run the script:** `yens_macros.ahk` with `start_yens_macros.bat`. Scripts are flagged far less.

> Only run a file you downloaded from this repo. If you got it anywhere else, delete it.

## 📁 Files
| File | What it is |
|---|---|
| `yens_macros.ahk` | The script (source) |
| `yens_macros.exe` | Built by GitHub Actions, no AutoHotkey needed |
| `yens_macros.ico` | The 円 icon |
| `version.txt` | Latest built version, read by auto update |
| `install.ps1` | The one-line installer |
| `start_yens_macros.bat` | Runs the `.ahk`, installing AutoHotkey v2 if needed |
| `assets/` | README banners (`make_banners.py` redraws them) |

## ⌨️ Custom hotkeys
Open **F9**, click **CHANGE** next to a key and press the key or mouse button you want (**Esc** cancels).

| Bind | Default | Can be a mouse button? |
|---|---|---|
| Edit key | `E` | ✅ (not the wheel) |
| Select key | `H` | ✅ (not the wheel) |
| Pick-up key | `F` | ✅ (not the wheel) |
| Pickup trigger | `WheelDown` | ✅ wheel = spam while scrolling, anything else = spam while held |
| Sprint key | `LShift` | ✅ (not the wheel) |
| Forward key | `W` | ✅ (not the wheel), used by HOLD sprint |
| Edit reset | `Z` | ✅ |
| Reset (in Fortnite) | `RButton` | ✅ (not the wheel), must match Fortnite's Reset Building Edit |
| Drag / Pickup / Sprint / Edit reset on-off | none | ✅ optional, Backspace clears |
| Next profile | none | ✅ optional |
| Status dot on/off | none | ✅ optional |
| Macro on/off | `F8` | ✅ |
| Settings | `F9` | ✅ |
| Quit | `F10` | ✅ |

Left click is never used, so the window stays clickable. Every bind must be different.

## ❓ FAQ
**Nothing happens in game.** Click **Yes** when it asks for administrator rights (Fortnite ignores keys from programs that aren't admin). Check the tray icon says *Active* in a match, and that **F8** hasn't turned everything off.

**It says Paused in a match.** *Off in lobby / menus* pauses while the mouse cursor shows. If your cursor is visible in matches, turn that switch off on **MORE**.

**Edits don't confirm.** Set Fortnite's *Edit Hold* / confirm settings as you like, then try **SLOW** speed or raise the custom gap on **MACROS**. Your Edit and Select keys must match Fortnite's.

**Edit reset misses sometimes.** Raise *Speed between steps*, and make sure *Reset (in Fortnite)* matches Fortnite's **Reset Building Edit** bind (right click by default).

**Can I get banned?** Possibly. Epic treats macros and input automation as cheating in many cases, especially in competitive modes. Build turbo is the riskiest; Fortnite has its own *Turbo Building* setting you can use instead.

**Antivirus deleted it.** It's a false positive common to AutoHotkey programs. See the antivirus section above and check the SHA-256.

**Where are my settings?** In `dragedit.ini` next to the app (portable) or in `%APPDATA%\YensMacros`. **MORE → MOVE IT** switches between them. **PROFILES → EXPORT ALL TO FILE** makes a backup.

**How do I update?** It updates itself when it starts (turn that off on **MORE**). **CHECK NOW** checks right away.

**Arabic?** Yes: **LOOK → Language → عربي**. The window switches to right-to-left.

**The status dot doesn't show.** It only shows while Fortnite is the active window, and can't draw over exclusive fullscreen: use windowed fullscreen.

## ⚠️ Disclaimer
Unofficial and not affiliated with Epic Games. **Epic treats macros and input automation as cheating** in many cases and can ban accounts for them, especially in competitive modes. Use it at your own risk.

## 📄 License
[MIT](LICENSE) © 2026 yensobased1
