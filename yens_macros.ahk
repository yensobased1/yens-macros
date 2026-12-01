#Requires AutoHotkey v2.0
#SingleInstance Force
;@Ahk2Exe-SetName Yen's Macros
;@Ahk2Exe-SetDescription Yen's Macros
;@Ahk2Exe-SetVersion 1.5.0
;@Ahk2Exe-SetCopyright MIT License (c) 2026 yensobased1
VERSION := "1.5.0"

; Update log (newest first). Shown by the UPDATE LOG button, and once after each update.
UPDATE_LOG := [
    ["1.5.0", "1 Dec 2026", [
        "Profiles: save different setups and switch with the arrows or a hotkey"
      , "Separate on/off keys for drag edit, pickup, sprint, edit reset and the status dot"
      , "Edit reset: one key opens the edit, resets it and confirms (Z by default)"
      , "Status dot: a small corner light, white = active, grey = paused (off by default)"
      , "Import and export: back up all settings to a file, or share one profile as a code"
      , "Settings window now has tabs, so it's smaller"]]
  ,     ["1.4.1", "29 Nov 2026", [
        "Fixed: 'This local variable has not been assigned' error when the settings window opened"
      , "Fixed: the keys column could be placed wrong"
      , "Every build now opens every window and theme in a self-test before it's published"]]
  ,     ["1.4.0", "29 Nov 2026", [
        "New: auto update. Checks GitHub when it starts and updates itself"
      , "Every new .exe is checked against its SHA-256 before it replaces anything"
      , "CHECK NOW button in the settings, and an Auto update on/off switch"
      , "Cleans up the old copy after an update (and the old 'Yens Macros.exe' build)"]]
  ,     ["1.3.0", "29 Nov 2026", [
        "New: sprint macro. Sprints right after you confirm an edit (Left Shift by default)"
      , "Sprint mode: TAP (Fortnite toggle sprint) or HOLD (holds sprint while you hold forward)"
      , "Speed is now just FAST or SLOW (Balanced and Safe removed)"
      , "Settings window is wider with two columns, so it fits on smaller screens"]]
  ,     ["1.2.0", "29 Nov 2026", [
        "New setting: Off in lobby / menus (on by default)"
      , "Macros pause whenever the mouse cursor is showing (lobby, menus, map, inventory)"
      , "New setting: Open on start, choose Tray or Window"
      , "Hover the tray icon to see the status: Active, Paused or Off"]]
  ,     ["1.1.0", "29 Nov 2026", [
        "Pickup trigger is now a key you choose (wheel down by default)"
      , "Wheel trigger spams while you scroll; any other trigger spams while you hold it"
      , "CHANGE now accepts mouse buttons: right, middle, side buttons and the wheel"
      , "Keys that can't work are refused (for example the wheel as your Edit key)"
      , "New UPDATE LOG window, and a What's new popup after an update"
      , "Version number in the settings window and on the .exe"]]
  , ["1.0.0", "29 Nov 2026", [
        "Drag edit and pickup merged into one script"
      , "Black and white settings window: themes, theme maker, rebindable keys"
      , "Yen icon, and the .exe is built by GitHub Actions"]]
]
A_MaxHotkeysPerInterval := 500      ; stops AutoHotkey's "too many hotkeys" popup from key auto-repeat
ProcessSetPriority "High"

SELFTEST := (A_Args.Length && A_Args[1] = "--selftest")   ; used by GitHub Actions

; Relaunch as administrator (games often ignore input from non-admin scripts)
if !A_IsAdmin && !SELFTEST {
    Run '*RunAs "' A_ScriptFullPath '"'
    ExitApp
}

; =====================================================================
;  YEN'S MACROS
;
;  1) DRAG EDIT: hold your Edit key and it also holds Select, so you can
;     drag across tiles. Letting go releases Select first (confirms) then Edit.
;  2) PICKUP: scroll the mouse wheel DOWN and it spams your Pick-up key
;     (F by default) for as long as you keep scrolling.
;  3) SPRINT: sprints right after an edit is confirmed.
;  4) EDIT RESET: one key opens the edit, resets it and confirms.
;  Profiles keep different setups; the status dot shows if it's active.
;
;  Press the SETTINGS KEY (F9 by default) to open the settings window.
;  Everything is saved to dragedit.ini next to this script.
; =====================================================================

; ---- First-run defaults (after you press Save, dragedit.ini is used instead) ----
; Profile settings: each profile keeps its own copy of these
PROFILE_KEYS := ["editKey", "selectKey", "speed", "customDelay", "customGap", "dragOn"
               , "pickEnabled", "pickKey", "pickCps", "pickTrigger"
               , "sprintEnabled", "sprintKey", "sprintMode", "fwdKey"
               , "resetOn", "resetTrigger", "resetKey", "resetDelay"]
defaults := Map("gameExe", "FortniteClient-Win64-Shipping.exe"
              , "editKey", "e", "selectKey", "h"
              , "toggleKey", "F8", "settingsKey", "F9", "quitKey", "F10"
              , "dragToggleKey", "", "pickToggleKey", "", "sprintToggleKey", "", "resetToggleKey", ""
              , "profileKey", "", "dotKey", ""
              , "speed", "fast", "customDelay", 0, "customGap", 0, "enabled", 1, "dragOn", 1
              , "pickEnabled", 1, "pickKey", "f", "pickCps", 60, "pickTrigger", "WheelDown"
              , "lobbyBlock", 1, "startMode", "tray"
              , "sprintEnabled", 1, "sprintKey", "LShift", "sprintMode", "tap", "fwdKey", "w"
              , "resetOn", 1, "resetTrigger", "z", "resetKey", "RButton", "resetDelay", 30
              , "dotEnabled", 0, "dotPos", "tr", "dotSize", 10
              , "autoUpdate", 1, "profiles", "Default", "activeProfile", "Default"
              , "theme", "black", "themeBg", "101010", "themeText", "F5F5F5", "themeAccent", "BDBDBD")

iniFile := A_ScriptDir "\dragedit.ini"
IsProfileKey(k) {
    for p in PROFILE_KEYS
        if (p = k)
            return true
    return false
}

; Profiles: the list lives in [settings], each profile in its own [profile NAME] section
profileList := []
for p in StrSplit(IniRead(iniFile, "settings", "profiles", "Default"), "|")
    if (Trim(p) != "")
        profileList.Push(Trim(p))
if !profileList.Length
    profileList.Push("Default")
activeProfile := IniRead(iniFile, "settings", "activeProfile", profileList[1])
if !HasValue(profileList, activeProfile)
    activeProfile := profileList[1]

HasValue(arr, v) {
    for x in arr
        if (x = v)
            return true
    return false
}

; Profile values fall back to the old [settings] values, so older setups move into "Default"
cfg := Map()
for k, v in defaults {
    old := IniRead(iniFile, "settings", k, v)
    cfg[k] := IsProfileKey(k) ? IniRead(iniFile, "profile " activeProfile, k, old) : old
}

gameExe     := cfg["gameExe"]
editKey     := cfg["editKey"]
selectKey   := cfg["selectKey"]
toggleKey   := cfg["toggleKey"]
settingsKey := cfg["settingsKey"]
quitKey     := cfg["quitKey"]
speed       := StrLower(cfg["speed"])
enabled     := (cfg["enabled"] = 1)
dragOn      := (cfg["dragOn"] = 1)
customDelay := 0
customGap   := 0
try customDelay := Integer(cfg["customDelay"])
try customGap   := Integer(cfg["customGap"])

curTheme := StrLower(cfg["theme"])
lobbyBlock := (cfg["lobbyBlock"] = 1)                       ; pause while the mouse cursor is showing
startMode  := (StrLower(cfg["startMode"]) = "window") ? "window" : "tray"

; Sprint macro: sprints right after an edit is confirmed
sprintEnabled := (cfg["sprintEnabled"] = 1)
sprintKey     := cfg["sprintKey"]
sprintMode    := (StrLower(cfg["sprintMode"]) = "hold") ? "hold" : "tap"
fwdKey        := cfg["fwdKey"]
sprintHeld    := false
autoUpdate    := (cfg["autoUpdate"] = 1)

; Edit reset: one key opens the edit, presses Fortnite's Reset, and confirms
resetOn      := (cfg["resetOn"] = 1)
resetTrigger := cfg["resetTrigger"]
resetKey     := cfg["resetKey"]
resetDelay   := 30
try resetDelay := Max(5, Min(500, Integer(cfg["resetDelay"])))
resetRunning := false

; Status dot (small corner light: white = active, grey = paused, dark = off)
dotEnabled := (cfg["dotEnabled"] = 1)
dotPos     := RegExMatch(cfg["dotPos"], "i)^(tl|tr|bl|br)$") ? StrLower(cfg["dotPos"]) : "tr"
dotSize    := 10
try dotSize := Max(6, Min(40, Integer(cfg["dotSize"])))

; Auto update: GitHub Actions publishes these files on main after every build
REPO_RAW    := "https://raw.githubusercontent.com/yensobased1/yens-macros/main/"
UPDATE_FILE := A_IsCompiled ? "yens_macros.exe" : "yens_macros.ahk"

; Pickup macro settings
pickEnabled := (cfg["pickEnabled"] = 1)
pickKey     := cfg["pickKey"]
pickTrigger := cfg["pickTrigger"]
pickCps     := 60
try pickCps := Integer(cfg["pickCps"])
pickCps     := Max(1, Min(300, pickCps))          ; presses per second
pickPressMs := 3                                  ; how long each press is held
pickKeepMs  := 200                                ; keeps spamming this long after the last scroll tick
pickGapMs   := Max(1, Round(1000 / pickCps) - pickPressMs)
pickLast    := 0
pickRunning := false

; Speed table: delay = Edit down -> Select down, gap = Select up -> Edit up (ms)
speedTable := Map("fast", Map("delay", 4,  "gap", 3)
                , "slow", Map("delay", 20, "gap", 12))
if (speed = "safe")                                   ; old setting names from v1.2 and earlier
    speed := "slow"
if !speedTable.Has(speed)
    speed := "fast"
delayMs := customDelay > 0 ? customDelay : speedTable[speed]["delay"]
gapMs   := customGap   > 0 ? customGap   : speedTable[speed]["gap"]

; Make Sleep accurate to ~1 ms (the Windows default can round a short Sleep up to ~15 ms)
DllCall("winmm\timeBeginPeriod", "UInt", 1)

editHeld := false      ; Edit is currently held by the macro
selHeld  := false      ; Select is currently held by the macro

; In a Fortnite match the mouse cursor is hidden. In the lobby, menus, map and inventory it shows.
CursorShowing() {
    ci := Buffer(A_PtrSize = 8 ? 24 : 20, 0)
    NumPut("UInt", ci.Size, ci, 0)
    if !DllCall("GetCursorInfo", "Ptr", ci)
        return false
    return NumGet(ci, 4, "UInt") & 1                        ; CURSOR_SHOWING
}
InMatch() => !lobbyBlock || !CursorShowing()

InGame(*) => enabled && WinActive("ahk_exe " gameExe) && InMatch()
DragActive(*) => dragOn && InGame()
PickActive(*) => pickEnabled && InGame()
ResetActive(*) => resetOn && InGame()
IsWheel(k) => RegExMatch(k, "i)^Wheel(Up|Down|Left|Right)$")

; Registers a hotkey, and warns (once) instead of crashing if the key name is bad
TryHotkey(keyName, fn, opts := "") {
    if (keyName = "")
        return
    try Hotkey keyName, fn, opts
    catch
        MsgBox "'" keyName "' isn't a key AutoHotkey knows. Pick another one in the settings (" settingsKey ").", "Yen's Macros", 0x30
}

HotIf DragActive
TryHotkey("*$" editKey, EditDown)
TryHotkey("*$" editKey " up", EditUp)
HotIf PickActive
TryHotkey((IsWheel(pickTrigger) ? "*" : "*$") pickTrigger, IsWheel(pickTrigger) ? OnScrollDown : OnPickHold, "T2")
HotIf ResetActive
TryHotkey((IsWheel(resetTrigger) ? "*" : "*$") resetTrigger, EditReset)
HotIf
TryHotkey(quitKey, (*) => ExitApp())
TryHotkey(toggleKey, ToggleMacro)
TryHotkey(settingsKey, ToggleSettings)
TryHotkey(cfg["dragToggleKey"], (*) => FlipMacro("drag"))
TryHotkey(cfg["pickToggleKey"], (*) => FlipMacro("pick"))
TryHotkey(cfg["sprintToggleKey"], (*) => FlipMacro("sprint"))
TryHotkey(cfg["resetToggleKey"], (*) => FlipMacro("reset"))
TryHotkey(cfg["profileKey"], (*) => SwitchProfile(1))
TryHotkey(cfg["dotKey"], (*) => FlipMacro("dot"))

OnExit(CleanUp)
SetTimer Watchdog, 40
A_IconTip := "Yen's Macros"
if FileExist(A_ScriptDir "\yens_macros.ico")
    TraySetIcon(A_ScriptDir "\yens_macros.ico")

; ---------------------------------------------------------------------
;  Macro
; ---------------------------------------------------------------------
EditDown(*) {
    global editHeld, selHeld
    if editHeld                              ; ignore keyboard auto-repeat
        return
    StopSprint()                             ; never edit with sprint still held down
    editHeld := true
    Send "{" editKey " down}"
    Sleep delayMs
    ; Only press Select if Edit is still physically held (stops a stuck Select on a very fast tap)
    if (editHeld && GetKeyState(editKey, "P")) {
        Send "{" selectKey " down}"
        selHeld := true
    }
}

EditUp(*) {
    madeEdit := selHeld                       ; Select was held, so an edit was really made
    ReleaseAll()
    if (madeEdit && sprintEnabled)
        SprintAfterEdit()
}

; ---- Sprint macro ----
SprintAfterEdit() {
    global sprintHeld
    if GetKeyState(sprintKey, "P")            ; you're already holding sprint yourself
        return
    Sleep 10
    if (sprintMode = "tap") {
        Send "{" sprintKey " down}"
        Sleep 25
        Send "{" sprintKey " up}"
    } else if GetKeyState(fwdKey, "P") {      ; hold: keep sprint down while you hold forward
        Send "{" sprintKey " down}"
        sprintHeld := true
        SetTimer SprintWatch, 20
    }
}

SprintWatch() {
    if !GetKeyState(fwdKey, "P") || !enabled || !WinActive("ahk_exe " gameExe)
        StopSprint()
}

StopSprint() {
    global sprintHeld
    SetTimer SprintWatch, 0
    if sprintHeld {
        Send "{" sprintKey " up}"
        sprintHeld := false
    }
}

ReleaseAll() {
    global editHeld, selHeld
    if selHeld {
        Send "{" selectKey " up}"            ; release Select first = confirms the selection
        selHeld := false
        if editHeld
            Sleep gapMs
    }
    if editHeld {
        Send "{" editKey " up}"
        editHeld := false
    }
}

; Safety net: if the game loses focus or an "Edit up" is ever missed, release everything
Watchdog() {
    static lastTip := ""
    if editHeld && (!WinActive("ahk_exe " gameExe) || !GetKeyState(editKey, "P"))
        ReleaseAll()
    ; Tray tooltip shows what the macros are doing right now
    UpdateDot()
    tip := "Yen's Macros v" VERSION "  (" activeProfile ")`n"
        . (!enabled ? "Off (press " toggleKey ")"
        : !WinActive("ahk_exe " gameExe) ? "Waiting for Fortnite"
        : !InMatch() ? "Paused: lobby / menu"
        : "Active") "`n"
        . "Drag " (dragOn ? "on" : "off") ", pickup " (pickEnabled ? "on" : "off")
        . ", sprint " (sprintEnabled ? "on" : "off") ", reset " (resetOn ? "on" : "off")
    if (tip != lastTip) {
        A_IconTip := tip
        lastTip := tip
    }
}

; Pickup: every scroll-down tick keeps the F-spam alive
OnScrollDown(*) {
    global pickLast, pickRunning
    pickLast := A_TickCount
    if pickRunning
        return
    pickRunning := true
    try {
        while (A_TickCount - pickLast < pickKeepMs) {
            Send "{" pickKey " down}"
            Sleep pickPressMs
            Send "{" pickKey " up}"
            Sleep pickGapMs
        }
    } finally {
        pickRunning := false
        Send "{" pickKey " up}"                  ; never leave the key stuck down
    }
}

; Pickup with a held trigger key: spams for as long as the trigger is held down
OnPickHold(*) {
    global pickRunning
    if pickRunning
        return
    pickRunning := true
    try {
        while GetKeyState(pickTrigger, "P") && PickActive() {
            Send "{" pickKey " down}"
            Sleep pickPressMs
            Send "{" pickKey " up}"
            Sleep pickGapMs
        }
    } finally {
        pickRunning := false
        Send "{" pickKey " up}"
    }
}

; ---- Edit reset: open the edit, press Fortnite's Reset, confirm ----
EditReset(*) {
    global resetRunning
    if resetRunning
        return
    resetRunning := true
    try {
        ReleaseAll()
        StopSprint()
        Tap(editKey)
        Sleep resetDelay
        Tap(resetKey)
        Sleep resetDelay
        Tap(editKey)
    } finally {
        resetRunning := false
    }
}

Tap(k) {
    Send "{" k " down}"
    Sleep 15
    Send "{" k " up}"
}

; ---- Separate on/off keys for each macro (not saved: back to normal on restart) ----
FlipMacro(which) {
    global dragOn, pickEnabled, sprintEnabled, resetOn, dotEnabled
    switch which {
        case "drag":
            dragOn := !dragOn
            if !dragOn
                ReleaseAll()
            Flash("Drag edit " (dragOn ? "ON" : "OFF"))
        case "pick":
            pickEnabled := !pickEnabled
            Flash("Pickup " (pickEnabled ? "ON" : "OFF"))
        case "sprint":
            sprintEnabled := !sprintEnabled
            if !sprintEnabled
                StopSprint()
            Flash("Sprint " (sprintEnabled ? "ON" : "OFF"))
        case "reset":
            resetOn := !resetOn
            Flash("Edit reset " (resetOn ? "ON" : "OFF"))
        case "dot":
            dotEnabled := !dotEnabled
            UpdateDot(true)
            Flash("Status dot " (dotEnabled ? "ON" : "OFF"))
    }
}

; Small message at the top of the screen for a moment
Flash(msg) {
    ToolTip msg, A_ScreenWidth // 2 - 60, 40, 19
    SetTimer () => ToolTip(, , , 19), -1100
}

; ---- Profiles: switch to the next / previous profile (restarts to load it) ----
SwitchProfile(dir, reopen := false) {
    i := 1
    for idx, p in profileList
        if (p = activeProfile)
            i := idx
    i := Mod(i - 1 + dir + profileList.Length, profileList.Length) + 1
    ActivateProfile(profileList[i], reopen)
}

ActivateProfile(name, reopen) {
    try {
        IniWrite name, iniFile, "settings", "activeProfile"
        IniWrite name, iniFile, "settings", "justSwitched"
        if reopen
            IniWrite 1, iniFile, "settings", "reopenSettings"
    }
    if !SELFTEST
        Reload
}

; ---- Status dot ----
dotGui := ""
dotState := ""

UpdateDot(redraw := false) {
    global dotGui, dotState
    st := !dotEnabled ? "hidden"
        : !WinActive("ahk_exe " gameExe) ? "hidden"
        : !enabled ? "off"
        : !InMatch() ? "paused"
        : "active"
    if (st = dotState && !redraw)
        return
    dotState := st
    if (st = "hidden") {
        if IsObject(dotGui)
            dotGui.Hide()
        return
    }
    if !IsObject(dotGui) {
        dotGui := Gui("+AlwaysOnTop -Caption +ToolWindow +E0x80020 +E0x08000000")   ; click-through, never takes focus
        dotGui.MarginX := 0
        dotGui.MarginY := 0
    }
    dotGui.BackColor := (st = "active") ? "FFFFFF" : (st = "paused") ? "7A7A7A" : "2A2A2A"
    m := 12
    px := InStr(dotPos, "l") ? m : A_ScreenWidth - dotSize - m
    py := InStr(dotPos, "t") ? m : A_ScreenHeight - dotSize - m
    dotGui.Show("NA x" px " y" py " w" dotSize " h" dotSize)
    try WinSetTransparent 255, dotGui.Hwnd
    try WinSetRegion "0-0 w" dotSize " h" dotSize " E", dotGui.Hwnd
}

ToggleMacro(*) {
    global enabled
    enabled := !enabled
    if !enabled {
        ReleaseAll()
        StopSprint()
    }
    Flash("All macros " (enabled ? "ON" : "OFF"))
}

CleanUp(*) {
    ReleaseAll()
    StopSprint()
    DllCall("winmm\timeEndPeriod", "UInt", 1)
}

; ---------------------------------------------------------------------
;  Themes  (every theme is built from 3 colours: background, text, accent)
; ---------------------------------------------------------------------
IsHex(h) => RegExMatch(h, "^[0-9A-Fa-f]{6}$")
HexN(h) => Integer("0x" h)

; Mix colour a toward colour b by t (0 to 1); both are RRGGBB hex strings
Blend(a, b, t) {
    ar := (HexN(a) >> 16) & 255, ag := (HexN(a) >> 8) & 255, ab := HexN(a) & 255
    br := (HexN(b) >> 16) & 255, bg := (HexN(b) >> 8) & 255, bb := HexN(b) & 255
    return Format("{:06X}", (Round(ar + (br - ar) * t) << 16) | (Round(ag + (bg - ag) * t) << 8) | Round(ab + (bb - ab) * t))
}

Lum(h) => 0.299 * ((HexN(h) >> 16) & 255) + 0.587 * ((HexN(h) >> 8) & 255) + 0.114 * (HexN(h) & 255)

Derive(bg, text, accent) {
    return Map("bg", bg, "text", text, "accent", accent
             , "muted", Blend(text, bg, 0.5), "dim", Blend(text, bg, 0.25)
             , "field", Blend(bg, text, 0.07), "button", Blend(bg, text, 0.11)
             , "line", Blend(bg, text, 0.16)
             , "accentText", Lum(accent) > 140 ? "000000" : "FFFFFF")
}

ThemeColors(name) {
    switch name {
        case "white":    return Derive("FFFFFF", "000000", "000000")
        case "graphite": return Derive("141414", "F2F2F2", "E8E8E8")
        case "custom":
            if IsHex(cfg["themeBg"]) && IsHex(cfg["themeText"]) && IsHex(cfg["themeAccent"])
                return Derive(cfg["themeBg"], cfg["themeText"], cfg["themeAccent"])
    }
    return Derive("000000", "FFFFFF", "FFFFFF")      ; black (default)
}

if !(curTheme = "white" || curTheme = "graphite" || curTheme = "custom")
    curTheme := "black"
TH := ThemeColors(curTheme)

; ---------------------------------------------------------------------
;  Settings window (tabs: MACROS, KEYS, HOTKEYS, PROFILES, LOOK, MORE)
; ---------------------------------------------------------------------
sg := ""               ; the settings window (built the first time it opens)
tm := ""               ; the theme maker window
tmCtl := Map()
ui := Map()            ; values being edited in the window
ctl := Map()           ; controls we need to update
pills := Map()         ; on/off switches by name
groups := Map()        ; pill groups (speed, sprint mode, theme, start, dot position)
pages := Map()         ; controls on each tab
allPills := []
tabPills := Map()
curPage := IniRead(iniFile, "settings", "lastPage", "macros")
buildPage := ""
WIN_W := 520
WIN_H := 668
delArmed := false

; [ui name, label, ini key, tab, can be empty]
KEYDEFS := [["edit", "Edit", "editKey", "keys", 0], ["select", "Select tile", "selectKey", "keys", 0]
          , ["pick", "Pick-up", "pickKey", "keys", 0], ["trigger", "Pickup trigger", "pickTrigger", "keys", 0]
          , ["sprint", "Sprint", "sprintKey", "keys", 0], ["forward", "Forward", "fwdKey", "keys", 0]
          , ["reset", "Edit reset", "resetTrigger", "keys", 0], ["resetkey", "Reset (in Fortnite)", "resetKey", "keys", 0]
          , ["toggle", "All macros on/off", "toggleKey", "hotkeys", 0], ["dragT", "Drag edit on/off", "dragToggleKey", "hotkeys", 1]
          , ["pickT", "Pickup on/off", "pickToggleKey", "hotkeys", 1], ["sprintT", "Sprint on/off", "sprintToggleKey", "hotkeys", 1]
          , ["resetT", "Edit reset on/off", "resetToggleKey", "hotkeys", 1], ["profile", "Next profile", "profileKey", "hotkeys", 1]
          , ["dot", "Status dot on/off", "dotKey", "hotkeys", 1], ["settings", "Settings window", "settingsKey", "hotkeys", 0]
          , ["quit", "Quit", "quitKey", "hotkeys", 0]]
; text boxes: [ui name, ini key, default]
EDITS := [["delay", "customDelay", 0], ["gap", "customGap", 0], ["cps", "pickCps", 60], ["resetDelay", "resetDelay", 30]
        , ["dotSize", "dotSize", 10], ["gameExe", "gameExe", ""]]

ToggleSettings(*) {
    global sg, curPage
    if !IsObject(sg)
        BuildSettings()
    if DllCall("IsWindowVisible", "Ptr", sg.Hwnd) {
        CloseAll()
        return
    }
    if !pages.Has(curPage)
        curPage := "macros"
    ReleaseAll()
    LoadUI()
    RefreshUI()
    ShowPage(curPage)
    sg.Show("w" WIN_W " h" WIN_H)
}

; Adds a control to the window and to the tab being built
Add(kind, opts, text := "") {
    c := sg.Add(kind, opts, text)
    if (buildPage != "")
        pages[buildPage].Push(c)
    return c
}

Btn(x, y, w, h, text, handler, font := "s9 bold") {
    b := Add("Text", "x" x " y" y " w" w " h" h " +0x200 +0x100 Center Background" TH["button"] " c" TH["dim"], text)
    b.SetFont(font, "Segoe UI")
    b.OnEvent("Click", handler)
    return b
}

Field(name, x, y, w, opts := "Number Limit4 Center") {
    ctl[name] := Add("Edit", "x" x " y" y " w" w " h28 " opts " Background" TH["field"] " c" TH["text"] " -E0x200", "")
    return ctl[name]
}

OnOff(name, y) {
    pills[name] := MakePill(420, y - 1, 76, 30, "ON", "OFF", FlipUI.Bind(name))
}

Choice(group, options, y, w := 82) {
    groups[group] := Map()
    x := 496 - options.Length * w - (options.Length - 1) * 8
    for o in options {
        groups[group][o[1]] := MakePill(x, y - 1, w, 30, o[2], o[2], PickUI.Bind(group, o[1]), "s9 bold")
        x += w + 8
    }
}

BuildSettings() {
    global sg, ctl, pills, groups, pages, allPills, tabPills, buildPage
    ctl := Map(), pills := Map(), groups := Map(), pages := Map(), allPills := [], tabPills := Map()
    sg := Gui("+AlwaysOnTop -MaximizeBox -Resize +OwnDialogs", "Yen's Macros")
    sg.BackColor := TH["bg"]
    sg.MarginX := 0
    sg.MarginY := 0
    sg.SetFont("s10 c" TH["text"], "Segoe UI")
    sg.OnEvent("Close", (*) => CloseAll())
    sg.OnEvent("Escape", (*) => CloseAll())
    TitleBarTheme(sg.Hwnd)

    ; ---- Header and tabs (always visible) ----
    buildPage := ""
    t := Add("Text", "x24 y16 w340 h30 c" TH["text"], "YEN'S MACROS")
    t.SetFont("s18 bold", "Segoe UI")
    ctl["sub"] := Add("Text", "x24 y48 w360 h18 c" TH["muted"], "")
    ctl["sub"].SetFont("s9", "Segoe UI")
    Btn(396, 18, 100, 26, "UPDATE LOG", ShowUpdateLog, "s8 bold")
    tabs := [["macros", "MACROS"], ["keys", "KEYS"], ["hotkeys", "HOTKEYS"], ["profiles", "PROFILES"], ["look", "LOOK"], ["more", "MORE"]]
    x := 24
    for tb in tabs {
        pages[tb[1]] := []
        tabPills[tb[1]] := MakePill(x, 80, 74, 30, tb[2], tb[2], ShowPage.Bind(tb[1]), "s8 bold")
        x += 80
    }
    Add("Text", "x24 y120 w472 h1 Background" TH["line"], "")

    ; ---- MACROS ----
    buildPage := "macros"
    SectionLabel("DRAG EDIT", 134)
    Row("Drag edit", 156), OnOff("drag", 156)
    Row("Speed", 192), Choice("speed", [["fast", "FAST"], ["slow", "SLOW"]], 192)
    Row("Custom delay / gap (ms, 0 = speed)", 228)
    Field("delay", 352, 228, 68), Field("gap", 428, 228, 68)
    SectionLabel("PICKUP", 272)
    Row("Pickup", 294), OnOff("pick", 294)
    Row("Presses per second", 330), Field("cps", 396, 330, 100, "Number Limit3 Center")
    SectionLabel("SPRINT AFTER EDIT", 374)
    Row("Sprint after edit", 396), OnOff("sprint", 396)
    Row("Sprint mode", 432), Choice("sprintMode", [["tap", "TAP"], ["hold", "HOLD"]], 432)
    SectionLabel("EDIT RESET  (edit, reset, confirm on one key)", 476)
    Row("Edit reset", 498), OnOff("reset", 498)
    Row("Delay between steps (ms)", 534), Field("resetDelay", 396, 534, 100, "Number Limit3 Center")

    ; ---- KEYS and HOTKEYS ----
    for pg in ["keys", "hotkeys"] {
        buildPage := pg
        SectionLabel(pg = "keys" ? "MACRO KEYS  (click CHANGE, then press a key or mouse button)"
                                 : "ON / OFF KEYS  (Backspace while changing = no key)", 134)
        y := 156
        for kd in KEYDEFS {
            if (kd[4] != pg)
                continue
            t := Add("Text", "x24 y" y " w170 h30 +0x200 c" TH["text"], kd[2])
            t.SetFont("s10", "Segoe UI")
            ctl["key_" kd[1]] := Add("Text", "x200 y" y " w170 h30 +0x200 Center Background" TH["field"] " c" TH["text"], "")
            ctl["key_" kd[1]].SetFont("s10 bold", "Segoe UI")
            Btn(378, y, 118, 30, "CHANGE", CaptureKey.Bind(kd[1]))
            y += 36
        }
        if (pg = "keys") {
            t := Add("Text", "x24 y" (y + 8) " w472 h40 c" TH["muted"], "Reset (in Fortnite) must match Fortnite's Reset Building Edit bind (right click by default).")
            t.SetFont("s9", "Segoe UI")
        } else {
            t := Add("Text", "x24 y" (y + 8) " w472 h40 c" TH["muted"], "On/off keys work right away and reset when Yen's Macros restarts. Use the switches on MACROS to change the saved setting.")
            t.SetFont("s9", "Segoe UI")
        }
    }

    ; ---- PROFILES ----
    buildPage := "profiles"
    SectionLabel("PROFILE", 134)
    Row("Active profile", 156)
    Btn(232, 156, 34, 30, "<", (*) => SwitchProfile(-1, true), "s11 bold")
    ctl["profName"] := Add("Text", "x272 y156 w184 h30 +0x200 Center Background" TH["field"] " c" TH["text"], "")
    ctl["profName"].SetFont("s10 bold", "Segoe UI")
    Btn(462, 156, 34, 30, ">", (*) => SwitchProfile(1, true), "s11 bold")
    Row("New name", 196), Field("newName", 232, 196, 264, "Limit20")
    Btn(24, 236, 152, 30, "SAVE AS NEW", (*) => SaveAsNew())
    Btn(184, 236, 152, 30, "RENAME", (*) => RenameProfile())
    ctl["delBtn"] := Btn(344, 236, 152, 30, "DELETE", (*) => DeleteProfile())
    t := Add("Text", "x24 y280 w472 h40 c" TH["muted"], "Each profile keeps its own keys, speeds and macro switches. Theme, on/off keys and updates are shared. Switching keeps unsaved changes out, so press Save first.")
    t.SetFont("s9", "Segoe UI")
    SectionLabel("IMPORT AND EXPORT", 336)
    Btn(24, 358, 232, 30, "EXPORT ALL TO FILE", (*) => ExportFile())
    Btn(264, 358, 232, 30, "IMPORT FROM FILE", (*) => ImportFile())
    Btn(24, 396, 232, 30, "COPY SHARE CODE", (*) => CopyShareCode())
    Btn(264, 396, 232, 30, "PASTE SHARE CODE", (*) => PasteShareCode())
    t := Add("Text", "x24 y436 w472 h56 c" TH["muted"], "A file holds every profile and setting (good for backups). A share code holds just this profile: send it to a friend, they copy it and press PASTE SHARE CODE.")
    t.SetFont("s9", "Segoe UI")

    ; ---- LOOK ----
    buildPage := "look"
    SectionLabel("THEME", 134)
    tn := [["black", "BLACK"], ["white", "WHITE"], ["graphite", "GRAPHITE"], ["custom", "CUSTOM"]]
    groups["theme"] := Map()
    for i, o in tn
        groups["theme"][o[1]] := MakePill(24 + (i - 1) * 80, 156, 74, 30, o[2], o[2], ApplyTheme.Bind(o[1]), "s8 bold")
    Btn(344, 156, 152, 30, "THEME MAKER", OpenThemeMaker, "s8 bold")
    SectionLabel("STATUS DOT  (white = active, grey = paused, dark = off)", 204)
    Row("Status dot", 226), OnOff("dot", 226)
    Row("Corner", 262), Choice("dotPos", [["tl", "TOP L"], ["tr", "TOP R"], ["bl", "BOT L"], ["br", "BOT R"]], 262, 60)
    Row("Size (px)", 298), Field("dotSize", 396, 298, 100, "Number Limit2 Center")
    t := Add("Text", "x24 y338 w472 h40 c" TH["muted"], "The dot only shows while Fortnite is the active window. It can't draw over exclusive fullscreen: use windowed fullscreen.")
    t.SetFont("s9", "Segoe UI")

    ; ---- MORE ----
    buildPage := "more"
    SectionLabel("GENERAL", 134)
    Row("All macros", 156), OnOff("enabled", 156)
    Row("Off in lobby / menus", 192), OnOff("lobby", 192)
    Row("Open on start", 228), Choice("start", [["tray", "TRAY"], ["window", "WINDOW"]], 228)
    SectionLabel("UPDATES", 272)
    Row("Auto update on start", 294), OnOff("update", 294)
    Btn(24, 330, 130, 30, "CHECK NOW", (*) => CheckForUpdate(true))
    ctl["updInfo"] := Add("Text", "x164 y330 w332 h30 +0x200 c" TH["muted"], "You're on v" VERSION)
    ctl["updInfo"].SetFont("s9", "Segoe UI")
    SectionLabel("GAME PROGRAM", 374)
    Field("gameExe", 24, 396, 472, "")

    ; ---- Buttons (always visible) ----
    buildPage := ""
    save := Add("Text", "x24 y596 w300 h38 +0x200 +0x100 Center Background" TH["accent"] " c" TH["accentText"], "SAVE AND APPLY")
    save.SetFont("s11 bold", "Segoe UI")
    save.OnEvent("Click", (*) => SaveSettings())
    Btn(332, 596, 164, 38, "CLOSE", (*) => CloseAll(), "s11 bold")
    ctl["status"] := Add("Text", "x24 y640 w472 h0 cE5484D", "")
}

Row(text, y, x := 24) {
    t := Add("Text", "x" x " y" y " w300 h28 +0x200 c" TH["text"], text)
    t.SetFont("s11", "Segoe UI")
}

SectionLabel(text, y, x := 24) {
    t := Add("Text", "x" x " y" y " w472 h18 c" TH["muted"], text)
    t.SetFont("s8 bold", "Segoe UI")
}

CloseAll() {
    try sg.Hide()
    if IsObject(tm)
        tm.Hide()
}

; A button with two looks (on/off): two stacked labels, one shown at a time
MakePill(x, y, w, h, textOn, textOff, handler, font := "s10 bold") {
    opts := " +0x200 +0x100 Center"
    on  := Add("Text", "x" x " y" y " w" w " h" h opts " Background" TH["accent"] " c" TH["accentText"], textOn)
    off := Add("Text", "x" x " y" y " w" w " h" h opts " Background" TH["button"] " c" TH["dim"], textOff)
    on.SetFont(font, "Segoe UI")
    off.SetFont(font, "Segoe UI")
    on.OnEvent("Click", handler)
    off.OnEvent("Click", handler)
    pill := Map("on", on, "off", off, "page", buildPage, "isOn", false)
    allPills.Push(pill)
    return pill
}

SetPill(pill, isOn) {
    pill["isOn"] := isOn
    vis := (pill["page"] = "" || pill["page"] = curPage)
    pill["on"].Visible := vis && isOn
    pill["off"].Visible := vis && !isOn
}

ShowPage(name, *) {
    global curPage
    curPage := name
    for pg, list in pages
        for c in list
            c.Visible := (pg = name)
    for p in allPills
        SetPill(p, p["isOn"])
    for n, p in tabPills
        SetPill(p, n = name)
}

; Copies the saved settings into the window's working values
LoadUI() {
    global ui
    ui := Map("enabled", enabled, "drag", cfg["dragOn"] = 1, "pick", cfg["pickEnabled"] = 1
            , "sprint", cfg["sprintEnabled"] = 1, "reset", cfg["resetOn"] = 1, "dot", cfg["dotEnabled"] = 1
            , "lobby", lobbyBlock, "update", autoUpdate
            , "speed", speed, "sprintMode", sprintMode, "start", startMode, "dotPos", dotPos, "keys", Map())
    for kd in KEYDEFS
        ui["keys"][kd[1]] := cfg[kd[3]]
}

RefreshUI() {
    for n, p in pills
        SetPill(p, ui[n])
    for g, opts in groups
        if (g != "theme")
            for o, p in opts
                SetPill(p, ui[g] = o)
    for o, p in groups["theme"]
        SetPill(p, curTheme = o)
    for kd in KEYDEFS
        ShowKey(kd[1])
    for e in EDITS
        ctl[e[1]].Value := cfg[e[2]]
    ctl["profName"].Value := activeProfile
    ctl["sub"].Value := "v" VERSION "  |  profile: " activeProfile
    ShowStatus("")
}

ShowKey(which) {
    v := ui["keys"][which]
    ctl["key_" which].Value := (v = "") ? "(none)" : v
}

FlipUI(name, *) {
    ui[name] := !ui[name]
    SetPill(pills[name], ui[name])
}

PickUI(group, value, *) {
    ui[group] := value
    for o, p in groups[group]
        SetPill(p, o = value)
}

; Click CHANGE, then press the key or mouse button you want (Esc cancels, Backspace clears optional keys).
; Left click is never captured, so you can still click around the window.
CAPTURE_MOUSE := ["RButton", "MButton", "XButton1", "XButton2", "WheelUp", "WheelDown"]
capMouse := ""

KeyDef(which) {
    for kd in KEYDEFS
        if (kd[1] = which)
            return kd
}

CaptureKey(which, *) {
    global capMouse
    shown := ctl["key_" which]
    shown.Value := "press a key / button"
    capMouse := ""
    key := ""
    ih := InputHook("T10")
    ih.KeyOpt("{All}", "E")
    HotIf
    for m in CAPTURE_MOUSE
        try Hotkey "*" m, CaptureMouse.Bind(m, ih), "On"
    try {
        ih.Start()
        ih.Wait()
        key := (capMouse != "") ? capMouse : ih.EndKey
    }
    HotIf
    for m in CAPTURE_MOUSE
        try Hotkey "*" m, "Off"
    if (key = "Backspace" && KeyDef(which)[5]) {
        ui["keys"][which] := ""
        ShowStatus("")
    } else if (key != "" && key != "Escape") {
        why := KeyProblem(which, key)
        if (why != "") {
            ShowKey(which)
            return ShowStatus(why)
        }
        ui["keys"][which] := (StrLen(key) = 1) ? StrLower(key) : key
        ShowStatus("")
    }
    ShowKey(which)
}

CaptureMouse(name, ih, *) {
    global capMouse
    capMouse := name
    ih.Stop()
}

; Returns why a key can't be used for this job, or "" if it's fine
KeyProblem(which, key) {
    held := ["edit", "select", "pick", "sprint", "forward", "resetkey"]
    if IsWheel(key) && HasValue(held, which)
        return "The wheel can't be held, so it can't be the " KeyDef(which)[2] " key"
    if (key = "LButton")
        return "Left click can't be used"
    return ""
}

; Checks the window's values; returns "" if they're fine
CheckUI() {
    seen := Map()
    for kd in KEYDEFS {
        v := ui["keys"][kd[1]]
        if (v = "") {
            if !kd[5]
                return kd[2] " needs a key"
            continue
        }
        if (KeyProblem(kd[1], v) != "")
            return KeyProblem(kd[1], v)
        if seen.Has(StrLower(v))
            return kd[2] " and " seen[StrLower(v)] " use the same key"
        seen[StrLower(v)] := kd[2]
    }
    if (Trim(ctl["gameExe"].Value) = "")
        return "Game program name is empty"
    return ""
}

Num(name, lo, hi, dflt) {
    v := Trim(ctl[name].Value)
    return (v = "") ? dflt : Max(lo, Min(hi, Integer(v)))
}

; Writes the window's values: shared ones to [settings], profile ones to [profile NAME]
WriteUI(profileName) {
    sec := "profile " profileName
    vals := Map("editKey", ui["keys"]["edit"], "selectKey", ui["keys"]["select"], "speed", ui["speed"]
              , "customDelay", Num("delay", 0, 9999, 0), "customGap", Num("gap", 0, 9999, 0), "dragOn", ui["drag"] ? 1 : 0
              , "pickEnabled", ui["pick"] ? 1 : 0, "pickKey", ui["keys"]["pick"], "pickCps", Num("cps", 1, 300, 60)
              , "pickTrigger", ui["keys"]["trigger"], "sprintEnabled", ui["sprint"] ? 1 : 0, "sprintKey", ui["keys"]["sprint"]
              , "sprintMode", ui["sprintMode"], "fwdKey", ui["keys"]["forward"], "resetOn", ui["reset"] ? 1 : 0
              , "resetTrigger", ui["keys"]["reset"], "resetKey", ui["keys"]["resetkey"], "resetDelay", Num("resetDelay", 5, 500, 30))
    for k, v in vals
        IniWrite v, iniFile, sec, k
    shared := Map("gameExe", Trim(ctl["gameExe"].Value), "toggleKey", ui["keys"]["toggle"], "settingsKey", ui["keys"]["settings"]
                , "quitKey", ui["keys"]["quit"], "dragToggleKey", ui["keys"]["dragT"], "pickToggleKey", ui["keys"]["pickT"]
                , "sprintToggleKey", ui["keys"]["sprintT"], "resetToggleKey", ui["keys"]["resetT"], "profileKey", ui["keys"]["profile"]
                , "dotKey", ui["keys"]["dot"], "enabled", ui["enabled"] ? 1 : 0, "lobbyBlock", ui["lobby"] ? 1 : 0
                , "startMode", ui["start"], "autoUpdate", ui["update"] ? 1 : 0, "dotEnabled", ui["dot"] ? 1 : 0
                , "dotPos", ui["dotPos"], "dotSize", Num("dotSize", 6, 40, 10))
    for k, v in shared
        IniWrite v, iniFile, "settings", k
}

SaveSettings() {
    why := CheckUI()
    if (why != "")
        return ShowStatus(why)
    try {
        WriteUI(activeProfile)
        SaveProfileList(profileList, activeProfile)
        IniWrite curPage, iniFile, "settings", "lastPage"
    } catch {
        return ShowStatus("Could not write dragedit.ini")
    }
    if !SELFTEST
        Reload                                ; restart so the new settings take effect
}

SaveProfileList(list, active) {
    s := ""
    for p in list
        s .= (s = "" ? "" : "|") p
    IniWrite s, iniFile, "settings", "profiles"
    IniWrite active, iniFile, "settings", "activeProfile"
}

ShowStatus(msg) {
    ctl["status"].Move(, , , msg = "" ? 0 : 18)
    ctl["status"].Value := msg
}

; ---- Profile buttons ----
CleanName(n) {
    n := Trim(RegExReplace(n, "[^A-Za-z0-9 _\-]", ""))
    return SubStr(n, 1, 20)
}

UniqueName(n) {
    base := n, i := 2
    while HasValue(profileList, n)
        n := SubStr(base, 1, 17) " " i++
    return n
}

SaveAsNew() {
    n := CleanName(ctl["newName"].Value)
    if (n = "")
        return ShowStatus("Type a name first (letters, numbers, spaces)")
    if HasValue(profileList, n)
        return ShowStatus("There's already a profile called " n)
    why := CheckUI()
    if (why != "")
        return ShowStatus(why)
    list := profileList.Clone()
    list.Push(n)
    try {
        WriteUI(n)
        SaveProfileList(list, n)
    } catch {
        return ShowStatus("Could not write dragedit.ini")
    }
    ActivateProfile(n, true)
}

RenameProfile() {
    n := CleanName(ctl["newName"].Value)
    if (n = "")
        return ShowStatus("Type the new name first")
    if HasValue(profileList, n)
        return ShowStatus("There's already a profile called " n)
    list := []
    for p in profileList
        list.Push(p = activeProfile ? n : p)
    try {
        body := IniRead(iniFile, "profile " activeProfile)
        if (body != "")
            IniWrite body, iniFile, "profile " n
        IniDelete iniFile, "profile " activeProfile
    }
    SaveProfileList(list, n)
    ActivateProfile(n, true)
}

DeleteProfile() {
    global delArmed
    if (profileList.Length < 2)
        return ShowStatus("You need at least one profile")
    if !delArmed {
        delArmed := true
        SetTimer DisarmDelete, -3000
        return ShowStatus("Click DELETE again to delete " activeProfile)
    }
    delArmed := false
    list := []
    for p in profileList
        if (p != activeProfile)
            list.Push(p)
    try IniDelete iniFile, "profile " activeProfile
    SaveProfileList(list, list[1])
    ActivateProfile(list[1], true)
}

DisarmDelete() {
    global delArmed := false
}

; ---- Import and export ----
ExportFile() {
    why := CheckUI()
    if (why != "")
        return ShowStatus(why)
    WriteUI(activeProfile)
    SaveProfileList(profileList, activeProfile)
    dest := FileSelect("S16", A_Desktop "\yens_macros_settings.ini", "Export Yen's Macros settings", "Settings (*.ini)")
    if (dest = "")
        return
    if !RegExMatch(dest, "i)\.ini$")
        dest .= ".ini"
    try {
        FileCopy iniFile, dest, 1
        ShowStatus("Exported to " dest)
    } catch {
        ShowStatus("Couldn't write that file")
    }
}

ImportFile() {
    src := FileSelect(1, A_Desktop, "Import Yen's Macros settings", "Settings (*.ini)")
    if (src = "")
        return
    secs := ""
    try secs := IniRead(src)
    if !InStr("`n" secs "`n", "`nsettings`n")
        return ShowStatus("That file isn't a Yen's Macros settings file")
    try {
        if FileExist(iniFile)
            FileCopy iniFile, A_ScriptDir "\dragedit.backup.ini", 1     ; keep the old settings, just in case
        FileCopy src, iniFile, 1
        IniWrite 1, iniFile, "settings", "reopenSettings"
    } catch {
        return ShowStatus("Couldn't import that file")
    }
    if !SELFTEST
        Reload
}

; Share code: one line holding the current profile, e.g. YM1;name=Build;editKey=e;...
Enc(s) => StrReplace(StrReplace(StrReplace(s, "%", "%25"), ";", "%3B"), "=", "%3D")
Dec(s) => StrReplace(StrReplace(StrReplace(s, "%3D", "="), "%3B", ";"), "%25", "%")

ShareCode() {
    code := "YM1;name=" Enc(activeProfile)
    for k in PROFILE_KEYS
        code .= ";" k "=" Enc(cfg[k])
    return code
}

CopyShareCode() {
    A_Clipboard := ShareCode()
    ShowStatus("Share code copied. Paste it to a friend")
}

; Returns a Map of the code's values, or a message string if it's not valid
ParseShareCode(code) {
    code := Trim(code)
    if (SubStr(code, 1, 4) != "YM1;")
        return "That's not a Yen's Macros share code"
    vals := Map()
    for part in StrSplit(SubStr(code, 5), ";") {
        kv := StrSplit(part, "=", , 2)
        if (kv.Length = 2)
            vals[kv[1]] := Dec(kv[2])
    }
    for k in PROFILE_KEYS
        if !vals.Has(k)
            return "That share code is missing " k
    return vals
}

PasteShareCode() {
    vals := ParseShareCode(A_Clipboard)
    if !IsObject(vals)
        return ShowStatus(vals)
    n := UniqueName(CleanName(vals.Has("name") ? vals["name"] : "Shared") || "Shared")
    for k in PROFILE_KEYS
        IniWrite vals[k], iniFile, "profile " n, k
    list := profileList.Clone()
    list.Push(n)
    SaveProfileList(list, n)
    ActivateProfile(n, true)
}

; ---------------------------------------------------------------------
;  Switching themes (rebuilds the window in place, keeps what you typed)
; ---------------------------------------------------------------------
ApplyTheme(name, *) {
    global curTheme, TH, sg, tm
    pend := Map()
    for e in EDITS
        pend[e[1]] := ctl[e[1]].Value
    pend["newName"] := ctl["newName"].Value
    curTheme := name
    TH := ThemeColors(name)
    try IniWrite(name, iniFile, "settings", "theme")
    x := 100, y := 100
    try sg.GetPos(&x, &y)
    sg.Destroy()
    sg := ""
    if IsObject(tm) {
        tm.Destroy()
        tm := ""
    }
    BuildSettings()
    RefreshUI()
    for k, v in pend
        ctl[k].Value := v
    ShowPage(curPage)
    sg.Show("x" x " y" y " w" WIN_W " h" WIN_H)
}

; ---------------------------------------------------------------------
;  Theme maker (pick 3 colours, everything else is blended from them)
; ---------------------------------------------------------------------
OpenThemeMaker(*) {
    global tm
    if !IsObject(tm)
        BuildThemeMaker()
    for k in ["bg", "text", "accent"]
        tmCtl[k].Value := TH[k]
    UpdateSwatches()
    tmCtl["status"].Value := ""
    x := 100, y := 100
    try sg.GetPos(&x, &y)
    tm.Show("x" (x + WIN_W + 16) " y" y " w360 h370")
}

BuildThemeMaker() {
    global tm, tmCtl
    tm := Gui("+AlwaysOnTop -MaximizeBox -Resize", "Theme Maker")
    tm.BackColor := TH["bg"]
    tm.MarginX := 0
    tm.MarginY := 0
    tm.SetFont("s10 c" TH["text"], "Segoe UI")
    tm.OnEvent("Close", (*) => tm.Hide())
    tm.OnEvent("Escape", (*) => tm.Hide())
    TitleBarTheme(tm.Hwnd)

    t := tm.Add("Text", "x24 y16 w312 h28 c" TH["text"], "THEME MAKER")
    t.SetFont("s16 bold", "Segoe UI")
    t := tm.Add("Text", "x24 y48 w312 h34 c" TH["muted"], "Type 3 colours as hex (like 1A1A1A). Everything else is blended from them.")
    t.SetFont("s9", "Segoe UI")
    tm.Add("Text", "x24 y90 w312 h1 Background" TH["line"], "")

    rows := [["bg", "Background"], ["text", "Text"], ["accent", "Accent"]]
    y := 104
    for rw in rows {
        t := tm.Add("Text", "x24 y" y " w120 h28 +0x200 c" TH["text"], rw[2])
        t.SetFont("s10", "Segoe UI")
        tmCtl[rw[1]] := tm.Add("Edit", "x150 y" y " w100 h28 Limit6 Center Background" TH["field"] " c" TH["text"] " -E0x200", "")
        tmCtl[rw[1]].OnEvent("Change", UpdateSwatches)
        tmCtl["sw_" rw[1]] := tm.Add("Progress", "x260 y" y " w76 h28 -Smooth -Theme Range0-100 Background" TH["line"] " c" TH["text"], 100)
        y += 40
    }

    t := tm.Add("Text", "x24 y232 w312 h18 c" TH["muted"], "START FROM")
    t.SetFont("s8 bold", "Segoe UI")
    starts := [["black", "BLACK"], ["white", "WHITE"], ["graphite", "GRAPHITE"]]
    x := 24
    for s in starts {
        b := tm.Add("Text", "x" x " y254 w96 h30 +0x200 +0x100 Center Background" TH["button"] " c" TH["dim"], s[2])
        b.SetFont("s8 bold", "Segoe UI")
        b.OnEvent("Click", StartFrom.Bind(s[1]))
        x += 108
    }

    ap := tm.Add("Text", "x24 y304 w200 h38 +0x200 +0x100 Center Background" TH["accent"] " c" TH["accentText"], "APPLY THEME")
    ap.SetFont("s11 bold", "Segoe UI")
    ap.OnEvent("Click", ApplyCustom)
    cl := tm.Add("Text", "x232 y304 w104 h38 +0x200 +0x100 Center Background" TH["button"] " c" TH["dim"], "CLOSE")
    cl.SetFont("s11 bold", "Segoe UI")
    cl.OnEvent("Click", (*) => tm.Hide())
    tmCtl["status"] := tm.Add("Text", "x24 y348 w312 h18 cE5484D", "")
}

UpdateSwatches(*) {
    for k in ["bg", "text", "accent"] {
        v := Trim(tmCtl[k].Value)
        if IsHex(v) {
            tmCtl["sw_" k].Opt("c" v)
            tmCtl["sw_" k].Redraw()
        }
    }
}

StartFrom(name, *) {
    c := ThemeColors(name)
    for k in ["bg", "text", "accent"]
        tmCtl[k].Value := c[k]
    UpdateSwatches()
}

ApplyCustom(*) {
    bg := Trim(tmCtl["bg"].Value), tx := Trim(tmCtl["text"].Value), ac := Trim(tmCtl["accent"].Value)
    if !(IsHex(bg) && IsHex(tx) && IsHex(ac)) {
        tmCtl["status"].Value := "Each colour needs 6 hex digits, like 1A1A1A"
        return
    }
    if (Abs(Lum(bg) - Lum(tx)) < 60) {
        tmCtl["status"].Value := "Text and background are too close to read"
        return
    }
    cfg["themeBg"] := bg, cfg["themeText"] := tx, cfg["themeAccent"] := ac
    try {
        IniWrite bg, iniFile, "settings", "themeBg"
        IniWrite tx, iniFile, "settings", "themeText"
        IniWrite ac, iniFile, "settings", "themeAccent"
    }
    ApplyTheme("custom")
    OpenThemeMaker()
}

; Title bar that follows the theme (Windows 10 20H1+ / Windows 11)
TitleBarTheme(hwnd) {
    Bgr(h) => ((HexN(h) & 255) << 16) | (HexN(h) & 0xFF00) | ((HexN(h) >> 16) & 255)
    dark := Lum(TH["bg"]) < 128 ? 1 : 0
    capCol := Bgr(TH["bg"])
    borCol := Bgr(TH["line"])
    txtCol := Bgr(TH["text"])
    try {
        DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", hwnd, "Int", 20, "Int*", dark, "Int", 4)
        DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", hwnd, "Int", 35, "UInt*", capCol, "Int", 4)
        DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", hwnd, "Int", 34, "UInt*", borCol, "Int", 4)
        DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", hwnd, "Int", 36, "UInt*", txtCol, "Int", 4)
    }
}

; ---------------------------------------------------------------------
;  Update log window
; ---------------------------------------------------------------------
logWin := ""

ShowUpdateLog(*) {
    global logWin
    if IsObject(logWin)
        logWin.Destroy()
    logWin := Gui("+AlwaysOnTop -MaximizeBox -Resize", "Yen's Macros - Update log")
    logWin.BackColor := TH["bg"]
    logWin.MarginX := 0
    logWin.MarginY := 0
    logWin.OnEvent("Close", (*) => logWin.Hide())
    logWin.OnEvent("Escape", (*) => logWin.Hide())
    TitleBarTheme(logWin.Hwnd)
    t := logWin.Add("Text", "x24 y16 w372 h30 c" TH["text"], "UPDATE LOG")
    t.SetFont("s16 bold", "Segoe UI")
    t := logWin.Add("Text", "x24 y48 w372 h18 c" TH["muted"], "You're on v" VERSION)
    t.SetFont("s9", "Segoe UI")
    logWin.Add("Text", "x24 y72 w372 h1 Background" TH["line"], "")
    txt := ""
    for v in UPDATE_LOG {
        txt .= "v" v[1] "   (" v[2] ")`r`n"
        for line in v[3]
            txt .= "   -  " line "`r`n"
        txt .= "`r`n"
    }
    e := logWin.Add("Edit", "x24 y86 w372 h300 ReadOnly Multi VScroll -E0x200 Background" TH["field"] " c" TH["text"], RTrim(txt, "`r`n"))
    e.SetFont("s10", "Segoe UI")
    ok := logWin.Add("Text", "x24 y402 w372 h36 +0x200 +0x100 Center Background" TH["accent"] " c" TH["accentText"], "GOT IT")
    ok.SetFont("s11 bold", "Segoe UI")
    ok.OnEvent("Click", (*) => logWin.Hide())
    logWin.Show("w420 h456")
    DllCall("SetFocus", "Ptr", ok.Hwnd)
}

; After an update, show what's new once (not on the very first install)
lastSeen := IniRead(iniFile, "settings", "lastSeenVersion", "")
if (lastSeen != VERSION) {
    if FileExist(iniFile)
        SetTimer ShowUpdateLog, -1500
    try IniWrite VERSION, iniFile, "settings", "lastSeenVersion"
}

; Open on start: Window shows the settings right away, Tray just sits in the tray
if (startMode = "window")
    SetTimer OpenSettings, -300

; ---------------------------------------------------------------------
;  Auto update
;  version.txt, SHA256SUMS.txt and the .exe are committed to main together
;  by GitHub Actions, so they always match.
; ---------------------------------------------------------------------
UpdInfo(msg) {
    try ctl["updInfo"].Value := msg
}

FetchText(url) {
    f := A_Temp "\yens_macros_" A_TickCount ".txt"
    try {
        Download url "?nocache=" A_TickCount, f
        t := FileRead(f)
        FileDelete f
        return t
    } catch {
        try FileDelete f
        return ""
    }
}

Sha256(file) {
    out := A_Temp "\yens_macros_hash.txt"
    try FileDelete out
    RunWait A_ComSpec ' /c certutil -hashfile "' file '" SHA256 > "' out '"', , "Hide"
    try {
        lines := StrSplit(FileRead(out), "`n", "`r")
        FileDelete out
        return StrLower(StrReplace(Trim(lines[2]), " "))
    }
    return ""
}

; manual = true when you pressed CHECK NOW (then it asks before updating)
CheckForUpdate(manual := false) {
    UpdInfo("Checking...")
    vt := FetchText(REPO_RAW "version.txt")
    if !RegExMatch(vt, "version=([\d.]+)", &m) {
        UpdInfo("Couldn't reach GitHub")
        return
    }
    latest := m[1]
    if (VerCompare(latest, VERSION) <= 0) {
        UpdInfo("Up to date (v" VERSION ")")
        return
    }
    if manual && (MsgBox("v" latest " is out (you have v" VERSION ").`n`nUpdate now? It restarts by itself.", "Yen's Macros", 0x24 | 0x40000) != "Yes") {
        UpdInfo("v" latest " available")
        return
    }
    UpdInfo("Downloading v" latest "...")
    newFile := A_ScriptDir "\" UPDATE_FILE ".new"
    try {
        Download REPO_RAW UPDATE_FILE "?nocache=" A_TickCount, newFile
    } catch {
        UpdInfo("Download failed")
        return
    }
    ; The .exe has a published checksum: check it before touching anything
    if A_IsCompiled {
        sums := FetchText(REPO_RAW "SHA256SUMS.txt")
        want := RegExMatch(sums, "i)([0-9a-f]{64})\s+\*?" UPDATE_FILE, &h) ? StrLower(h[1]) : ""
        if (want = "" || Sha256(newFile) != want) {
            try FileDelete newFile
            UpdInfo("Update failed its checksum, skipped")
            return
        }
    }
    ReleaseAll()
    StopSprint()
    try {
        old := A_ScriptFullPath ".old"
        try FileDelete old
        FileMove A_ScriptFullPath, old          ; a running .exe can be renamed, not overwritten
        FileMove newFile, A_ScriptFullPath
    } catch {
        UpdInfo("Couldn't replace the file")
        return
    }
    try IniWrite "v" latest, iniFile, "settings", "justUpdated"
    if A_IsCompiled
        Run '"' A_ScriptFullPath '"'
    else
        Run '"' A_AhkPath '" "' A_ScriptFullPath '"'
    ExitApp
}

; After an update: delete the renamed old copy, and the old "Yens Macros.exe" build
CleanOldCopies() {
    try FileDelete A_ScriptFullPath ".old"
    legacy := A_ScriptDir "\Yens Macros.exe"
    if (A_ScriptFullPath != legacy) && FileExist(legacy) {
        try FileDelete legacy
        catch
            SetTimer DeleteLegacy, -15000       ; it's still running: try again shortly
    }
    just := IniRead(iniFile, "settings", "justUpdated", "")
    if (just != "") {
        try IniDelete iniFile, "settings", "justUpdated"
        TrayTip "Updated to " just ". Press F9 > UPDATE LOG to see what's new.", "Yen's Macros"
    }
}

; After a profile switch or import: say which profile, and reopen the settings if it was open
AfterRestart() {
    sw := IniRead(iniFile, "settings", "justSwitched", "")
    if (sw != "") {
        try IniDelete iniFile, "settings", "justSwitched"
        Flash("Profile: " sw)
    }
    if (IniRead(iniFile, "settings", "reopenSettings", 0) = 1) {
        try IniDelete iniFile, "settings", "reopenSettings"
        SetTimer OpenSettings, -300
    }
}

OpenSettings() {
    if !IsObject(sg) || !DllCall("IsWindowVisible", "Ptr", sg.Hwnd)
        ToggleSettings()
}

DeleteLegacy() {
    try FileDelete A_ScriptDir "\Yens Macros.exe"
}

if SELFTEST {
    RunSelfTest()
} else {
    AfterRestart()
    CleanOldCopies()
    if autoUpdate
        SetTimer () => CheckForUpdate(false), -3000
}

; Opens every tab of every window in every theme, then exits. Any error = fail (exit code 1).
RunSelfTest() {
    global dotEnabled
    OnError(SelfTestFail)
    ToggleSettings()
    for n in ["white", "graphite", "custom", "black"] {
        ApplyTheme(n)
        for pg in ["macros", "keys", "hotkeys", "profiles", "look", "more"]
            ShowPage(pg)
    }
    OpenThemeMaker()
    StartFrom("white")
    UpdateSwatches()
    ShowUpdateLog()
    for n in ["drag", "pick", "sprint", "reset", "dot", "enabled", "lobby", "update"]
        FlipUI(n), FlipUI(n)
    PickUI("speed", "slow"), PickUI("sprintMode", "hold"), PickUI("start", "window"), PickUI("dotPos", "bl")
    RefreshUI()
    if (CheckUI() != "")
        throw Error("Default settings fail their own check: " CheckUI())
    SaveSettings()                                         ; writes the ini, no restart in self-test
    ; share code round trip
    vals := ParseShareCode(ShareCode())
    if !IsObject(vals)
        throw Error("Share code didn't read back: " vals)
    for k in PROFILE_KEYS
        if (vals[k] != cfg[k])
            throw Error("Share code changed " k)
    if IsObject(ParseShareCode("hello"))
        throw Error("A bad share code was accepted")
    if (Dec(Enc("a;b=c%d")) != "a;b=c%d")
        throw Error("Share code escaping is broken")
    ; status dot in every state, plus the per-macro switches
    dotEnabled := true
    UpdateDot(true)
    for w in ["drag", "pick", "sprint", "reset", "dot"]
        FlipMacro(w), FlipMacro(w)
    CursorShowing(), InMatch(), Lum("123456"), Blend("000000", "FFFFFF", 0.5)
    if (KeyProblem("edit", "WheelDown") = "" || KeyProblem("trigger", "WheelDown") != "" || KeyProblem("resetkey", "WheelUp") = "")
        throw Error("KeyProblem gave the wrong answer")
    if (CleanName("  Zero/Build!! ") != "Zero Build" && CleanName("  Zero/Build!! ") != "ZeroBuild")
        throw Error("CleanName gave " CleanName("  Zero/Build!! "))
    if (Sha256(A_ScriptFullPath) = "")
        throw Error("Sha256 returned nothing")
    CloseAll()
    try logWin.Destroy()
    FileAppend "SELFTEST PASS v" VERSION "`n", "*"
    ExitApp 0
}

SelfTestFail(e, *) {
    FileAppend "SELFTEST FAIL: " e.Message " (line " e.Line ")`n" e.Stack "`n", "*"
    ExitApp 1
}
