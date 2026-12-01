<p align="center"><img src="assets/banner_hero.png" width="100%" alt="Yen's Macros"></p>

# 📖 Yen's Macros user guide

Everything you need to set up Yen's Macros and tune it.

## 1. Install
- **Easiest:** download `yens_macros.exe` from the [latest release](https://github.com/yensobased1/yens-macros/releases/latest) and put it in its own folder.
- **Script version:** download `yens_macros.ahk`, `yens_macros.ico` and `start_yens_macros.bat` into one folder and double-click the `.bat`.

Windows asks for administrator permission each start. Click **Yes**: Fortnite ignores keys from programs that aren't admin.

## 2. First run
1. Start Fortnite.
2. Start Yen's Macros. Its 円 icon appears in the tray.
3. Press **F9** for settings.

## 3. Settings window (F9)
The window has six tabs: **MACROS** (switches and timing), **KEYS** (macro keys), **HOTKEYS** (on/off keys), **PROFILES**, **LOOK** (theme and status dot) and **MORE** (lobby pause, start, updates, game program).

### Profiles
- **< >** switch profile. **SAVE AS NEW** copies the current window into a new profile with the name you type. **RENAME** and **DELETE** (click twice) work on the active one.
- Each profile keeps its own keys, speeds and macro switches. Theme, on/off keys and updates are shared.
- **EXPORT ALL TO FILE** saves every profile and setting (a backup). **IMPORT FROM FILE** loads one back (your old settings are kept as `dragedit.backup.ini`).
- **COPY SHARE CODE** copies the current profile as one line of text. A friend copies it and presses **PASTE SHARE CODE**.

### Edit reset
Press **Z** (change it under KEYS): it opens the edit, presses Fortnite's **Reset Building Edit** (right click by default) and confirms. If it misses, raise *Delay between steps*.

### Status dot
Turn it on under **LOOK**. White = active, grey = paused (lobby or menu), dark = all macros off. It only shows while Fortnite is the active window, and needs windowed fullscreen.

| Section | What it does |
|---|---|
| **Theme** | Black, White, Graphite, Custom. **MAKER** opens the theme maker |
| **Macro** | Master on / off (same as **F8**) |
| **Off in lobby / menus** | Pauses the macros whenever the mouse cursor is showing. Hover the tray icon to check it says *Paused* in the lobby and *Active* in a match |
| **Open on start** | **Tray**: starts quietly. **Window**: opens this window every time it starts |
| **Drag edit speed** | Fast (4 / 3 ms) or Slow (20 / 12 ms) |
| **Sprint macro** | On / off, and **TAP** (presses sprint once, for Fortnite's Toggle Sprint) or **HOLD** (holds sprint while you hold Forward) |
| **Custom timing** | Your own Edit → Select delay and Select → Edit gap in ms (0 = use the speed) |
| **Pickup macro** | On / off and presses per second (1 to 300) |
| **Keys** | Click **CHANGE**, press the new key or mouse button. **Esc** cancels |
| **Updates** | **Auto update on start** on / off, and **CHECK NOW** to check yourself |
| **Game program** | The `.exe` name it watches (`FortniteClient-Win64-Shipping.exe`) |

Click **SAVE AND APPLY**: it writes `dragedit.ini` and restarts itself.

**UPDATE LOG** (top right) lists what changed in each version. It also pops up once after you update.

## 4. Tuning drag edit
- Edits don't confirm? Try **Slow**, or raise the gap.
- Feels slow? Try **Fast**, or lower the delay.
- Your in-game binds must match: **Edit** and **Select building edit** in Fortnite's keyboard settings.

## 5. Sprint macro
- It only fires after a real edit (when Select was held), not on a quick tap of E.
- **TAP:** set Fortnite's *Toggle Sprint* to On. One press starts sprinting.
- **HOLD:** keep Fortnite's *Toggle Sprint* Off. Sprint stays held while you hold **Forward** (W), and lets go when you release it or press Edit again.
- Already holding Shift yourself? It leaves it alone.

## 5b. Tuning pickup
- Start at **60** presses per second. Raise slowly if items are missed.
- Wheel down is eaten by the macro while Fortnite is focused, so it won't switch weapons.
- Rather hold a button? Set **Pickup trigger** to a side button (Mouse 4 / 5) or a key: it spams while you hold it.

## 6. Theme maker
1. **F9 → MAKER**
2. Type **Background**, **Text** and **Accent** as 6-digit hex (like `1A1A1A`), or press a **START FROM** button.
3. Click **APPLY THEME**. Fields, buttons and muted text are blended from your three colours.

## 7. Troubleshooting
| Problem | Fix |
|---|---|
| Nothing happens in game | Did you click **Yes** to admin? Is the game program name right? Is **F8** on? |
| Two copies fight | Close old `dragedit.ahk` / `pickupmacro.ahk` from the tray first |
| Antivirus deleted it | See the README's antivirus section |
| Settings lost | Keep `dragedit.ini` next to the `.exe` |
