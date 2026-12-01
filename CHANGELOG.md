# 📜 Update log

The same list is inside the app: **F9 → UPDATE LOG**. After an update, it pops up once by itself.

## v1.6.0 (1 Dec 2026)
- ✌️ **Double edit** (**X**): two edit, select and confirm cycles on one key, with a gap slider
- 🧱 **Build turbo** for your build keys, **always** or only while a **hold key** is held (off by default, higher ban risk)
- ✋ **Hold to enable:** macros only work while you hold a key
- 🎚️ Edit reset and double edit timing are **sliders**
- 🔎 Settings **search box**, **tooltips** on hover, a **compact view**, **scrolling** on short screens, and it **remembers its position**
- 🎨 **8 themes** (Black, White, Graphite, Paper, Slate, Ember, Mint, Custom), **accent swatches**, **4 fonts**, **window opacity**
- 🌍 **Arabic** (right-to-left)
- 🎨 Each profile gets its own **colour**, used by the status dot
- ♻️ **Reset this profile** or **everything**; settings **portable** (next to the app) or in **AppData**
- 🐞 **Key debug overlay** shows the keys the macros press
- 👋 **Welcome** window on first start, **release notes** link in the update log, and a hidden 円 animation
- ⚡ **One-line install** script with a checksum check

## v1.5.0 (1 Dec 2026)
- 👤 **Profiles:** save different setups (keys, speeds, macro switches) and switch with the arrows, or a **Next profile** hotkey
- ⌨️ **Separate on/off keys** for drag edit, pickup, sprint, edit reset and the status dot (none set by default)
- 🔁 **Edit reset:** one key opens the edit, presses Fortnite's Reset and confirms (**Z** by default)
- ⚪ **Status dot:** a small click-through light in a corner, white = active, grey = paused, dark = off (off by default)
- 📦 **Import and export:** back up every setting to a file, or share one profile as a code
- 🗂️ Settings window now has tabs: Macros, Keys, Hotkeys, Profiles, Look, More

## v1.4.1 (29 Nov 2026)
- 🐛 **Fixed:** *"This local variable has not been assigned"* error when the settings window opened (AutoHotkey treated two names as one)
- 🐛 **Fixed:** the keys column could be placed wrong
- 🧪 Every build now runs a **self-test** that opens every window in every theme, plus a name check, before anything is published

## v1.4.0 (29 Nov 2026)
- ⬆️ **Auto update:** checks GitHub when it starts and updates itself, then shows *Updated to vX* in the tray
- 🔒 Every new `.exe` is checked against its SHA-256 before it replaces anything
- 🔘 **CHECK NOW** button and an **Auto update** on/off switch in the settings
- 🧹 Cleans up the old copy after an update (and the old `Yens Macros.exe` build)

## v1.3.0 (29 Nov 2026)
- 🏃 **Sprint macro:** sprints right after you confirm an edit (**Left Shift** by default)
- 🔁 Sprint mode: **TAP** (for Fortnite's Toggle Sprint) or **HOLD** (holds sprint while you hold Forward)
- ⚡ Drag edit speed is now just **FAST** or **SLOW** (Balanced and Safe removed; Safe users move to Slow)
- 🪟 Wider two-column settings window, so it fits on smaller screens

## v1.2.0 (29 Nov 2026)
- 🏠 **Off in lobby / menus** (new setting, on by default): macros pause whenever the mouse cursor is showing, so they only run in a match
- 🪟 **Open on start:** choose **Tray** (quiet) or **Window** (opens the settings)
- 💬 Hover the tray icon to see the status: Active, Paused: lobby / menu, Waiting for Fortnite, or Off

## v1.1.0 (29 Nov 2026)
- 🎯 **Pickup trigger is now a key you choose** (wheel down by default)
- 🖱️ Wheel trigger spams while you scroll; any other trigger spams while you **hold** it
- ⌨️ **CHANGE accepts mouse buttons:** right, middle, side buttons (Mouse 4 / 5) and the wheel
- 🚫 Keys that can't work are refused (for example the wheel as your Edit key, or left click)
- 📜 New **UPDATE LOG** window, and a **What's new** popup after an update
- 🔢 Version number in the settings window and on the `.exe`

## v1.0.0 (29 Nov 2026)
- ✏️ Drag edit and 🖱️ pickup merged into one script
- 🎨 Black and white settings window: themes, theme maker, rebindable keys
- 円 Icon, and the `.exe` is built by GitHub Actions
