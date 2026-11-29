#Requires AutoHotkey v2.0
#SingleInstance Force
;@Ahk2Exe-SetName Yen's Macros
;@Ahk2Exe-SetDescription Yen's Macros
;@Ahk2Exe-SetVersion 1.4.1
;@Ahk2Exe-SetCopyright MIT License (c) 2026 yensobased1
VERSION := "1.4.1"

; Update log (newest first). Shown by the UPDATE LOG button, and once after each update.
UPDATE_LOG := [
    ["1.4.1", "29 Nov 2026", [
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
;
;  Press the SETTINGS KEY (F9 by default) to open the settings window.
;  Everything is saved to dragedit.ini next to this script.
; =====================================================================

; ---- First-run defaults (after you press Save, dragedit.ini is used instead) ----
defaults := Map("gameExe", "FortniteClient-Win64-Shipping.exe"
              , "editKey", "e", "selectKey", "h"
              , "toggleKey", "F8", "settingsKey", "F9", "quitKey", "F10"
              , "speed", "fast", "customDelay", 0, "customGap", 0, "enabled", 1
              , "pickEnabled", 1, "pickKey", "f", "pickCps", 60, "pickTrigger", "WheelDown"
              , "lobbyBlock", 1, "startMode", "tray"
              , "sprintEnabled", 1, "sprintKey", "LShift", "sprintMode", "tap", "fwdKey", "w"
              , "autoUpdate", 1
              , "theme", "black", "themeBg", "101010", "themeText", "F5F5F5", "themeAccent", "BDBDBD")

iniFile := A_ScriptDir "\dragedit.ini"
cfg := Map()
for k, v in defaults
    cfg[k] := IniRead(iniFile, "settings", k, v)

gameExe     := cfg["gameExe"]
editKey     := cfg["editKey"]
selectKey   := cfg["selectKey"]
toggleKey   := cfg["toggleKey"]
settingsKey := cfg["settingsKey"]
quitKey     := cfg["quitKey"]
speed       := StrLower(cfg["speed"])
enabled     := (cfg["enabled"] = 1)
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

HotIf InGame
Hotkey "*$" editKey, EditDown
Hotkey "*$" editKey " up", EditUp
HotIf
PickActive(*) => enabled && pickEnabled && WinActive("ahk_exe " gameExe) && InMatch()
IsWheel(k) => RegExMatch(k, "i)^Wheel(Up|Down|Left|Right)$")
HotIf PickActive
try {
    if IsWheel(pickTrigger)
        Hotkey "*" pickTrigger, OnScrollDown, "T2"    ; wheel: spams while you keep scrolling
    else
        Hotkey "*$" pickTrigger, OnPickHold, "T2"     ; any other key: spams while you hold it
} catch {
    MsgBox "The pickup trigger '" pickTrigger "' isn't a key AutoHotkey knows. Pick another one in the settings (F9).", "Yen's Macros", 0x30
}
HotIf
Hotkey quitKey, (*) => ExitApp()
if (toggleKey != "")
    Hotkey toggleKey, ToggleMacro
Hotkey settingsKey, ToggleSettings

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
    tip := "Yen's Macros v" VERSION "`n"
        . (!enabled ? "Off (press " toggleKey ")"
        : !WinActive("ahk_exe " gameExe) ? "Waiting for Fortnite"
        : !InMatch() ? "Paused: lobby / menu"
        : "Active")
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

ToggleMacro(*) {
    global enabled
    enabled := !enabled
    if !enabled {
        ReleaseAll()
        StopSprint()
    }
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
;  Settings window
; ---------------------------------------------------------------------
sg := ""               ; the settings window (built the first time it opens)
tm := ""               ; the theme maker window
tmCtl := Map()
ui := Map()            ; values being edited in the window
ctl := Map()           ; controls we need to update
speedPills := Map()
themePills := Map()
enabledPill := ""
pickPill := ""
lobbyPill := ""
startPills := Map()
sprintPills := Map()
sprintPill := ""
updatePill := ""
WIN_H := 712

ToggleSettings(*) {
    global sg
    if !IsObject(sg)
        BuildSettings()
    if DllCall("IsWindowVisible", "Ptr", sg.Hwnd) {
        sg.Hide()
        if IsObject(tm)
            tm.Hide()
        return
    }
    ReleaseAll()
    LoadUI()
    RefreshUI()
    sg.Show("w880 h" WIN_H)
}

BuildSettings() {
    global sg, ctl, speedPills, themePills, startPills, sprintPills, enabledPill, pickPill, lobbyPill, sprintPill, updatePill
    sg := Gui("+AlwaysOnTop -MaximizeBox -Resize", "Yen's Macros")
    sg.BackColor := TH["bg"]
    sg.MarginX := 0
    sg.MarginY := 0
    sg.SetFont("s10 c" TH["text"], "Segoe UI")
    sg.OnEvent("Close", (*) => CloseAll())
    sg.OnEvent("Escape", (*) => CloseAll())
    TitleBarTheme(sg.Hwnd)
    L := 24, R := 464                          ; left and right column

    ; Title
    t := sg.Add("Text", "x24 y16 w500 h30 c" TH["text"], "YEN'S MACROS")
    t.SetFont("s18 bold", "Segoe UI")
    t := sg.Add("Text", "x24 y48 w700 h18 c" TH["muted"], "v" VERSION "  |  drag edit + pickup + sprint  |  saved when you press Save")
    t.SetFont("s9", "Segoe UI")
    lg := sg.Add("Text", "x756 y18 w100 h26 +0x200 +0x100 Center Background" TH["button"] " c" TH["dim"], "UPDATE LOG")
    lg.SetFont("s8 bold", "Segoe UI")
    lg.OnEvent("Click", ShowUpdateLog)
    sg.Add("Text", "x24 y72 w832 h1 Background" TH["line"], "")

    ; ================= LEFT COLUMN =================
    ; Theme
    SectionLabel("THEME", 84, L)
    tn := ["black", "white", "graphite", "custom"]
    tl := ["BLACK", "WHITE", "GRAPHITE", "CUSTOM"]
    for i, n in tn
        themePills[n] := MakePill(L + (i - 1) * 78, 106, 72, 30, tl[i], tl[i], TH["accent"], TH["accentText"], TH["button"], TH["dim"], ApplyTheme.Bind(n), "s8 bold")
    mk := sg.Add("Text", "x" (L + 312) " y106 w80 h30 +0x200 +0x100 Center Background" TH["button"] " c" TH["dim"], "MAKER")
    mk.SetFont("s8 bold", "Segoe UI")
    mk.OnEvent("Click", OpenThemeMaker)

    ; Macro
    SectionLabel("MACRO", 150, L)
    Row("Enabled", 172, L)
    enabledPill := MakePill(L + 316, 171, 76, 30, "ON", "OFF", TH["accent"], TH["accentText"], TH["button"], TH["dim"], ToggleEnabledUI)
    Row("Off in lobby / menus", 208, L)
    lobbyPill := MakePill(L + 316, 207, 76, 30, "ON", "OFF", TH["accent"], TH["accentText"], TH["button"], TH["dim"], ToggleLobbyUI)
    Row("Open on start", 244, L)
    startPills["tray"]   := MakePill(L + 220, 243, 82, 30, "TRAY", "TRAY", TH["accent"], TH["accentText"], TH["button"], TH["dim"], PickStart.Bind("tray"), "s9 bold")
    startPills["window"] := MakePill(L + 310, 243, 82, 30, "WINDOW", "WINDOW", TH["accent"], TH["accentText"], TH["button"], TH["dim"], PickStart.Bind("window"), "s9 bold")

    ; Speed
    SectionLabel("DRAG EDIT SPEED", 286, L)
    speedPills["fast"] := MakePill(L, 308, 192, 34, "FAST", "FAST", TH["accent"], TH["accentText"], TH["button"], TH["dim"], PickSpeed.Bind("fast"))
    speedPills["slow"] := MakePill(L + 200, 308, 192, 34, "SLOW", "SLOW", TH["accent"], TH["accentText"], TH["button"], TH["dim"], PickSpeed.Bind("slow"))
    ctl["speedInfo"] := sg.Add("Text", "x" L " y348 w392 h18 c" TH["muted"], "")
    ctl["speedInfo"].SetFont("s9", "Segoe UI")

    ; Custom timing
    SectionLabel("CUSTOM TIMING  (0 = use the speed above)", 378, L)
    t := sg.Add("Text", "x" L " y402 w190 h18 c" TH["dim"], "Edit to Select delay (ms)")
    t.SetFont("s9", "Segoe UI")
    t := sg.Add("Text", "x" (L + 202) " y402 w190 h18 c" TH["dim"], "Select to Edit gap (ms)")
    t.SetFont("s9", "Segoe UI")
    ctl["delay"] := sg.Add("Edit", "x" L " y424 w190 h28 Number Limit4 Center Background" TH["field"] " c" TH["text"] " -E0x200", "0")
    ctl["gap"]   := sg.Add("Edit", "x" (L + 202) " y424 w190 h28 Number Limit4 Center Background" TH["field"] " c" TH["text"] " -E0x200", "0")

    ; Pickup
    SectionLabel("PICKUP MACRO", 464, L)
    Row("Pickup enabled", 486, L)
    pickPill := MakePill(L + 316, 485, 76, 30, "ON", "OFF", TH["accent"], TH["accentText"], TH["button"], TH["dim"], TogglePickUI)
    Row("Presses per second", 522, L)
    ctl["cps"] := sg.Add("Edit", "x" (L + 292) " y522 w100 h28 Number Limit3 Center Background" TH["field"] " c" TH["text"] " -E0x200", "60")

    ; Sprint
    SectionLabel("SPRINT MACRO  (sprints after an edit)", 564, L)
    Row("Sprint after edit", 586, L)
    sprintPill := MakePill(L + 316, 585, 76, 30, "ON", "OFF", TH["accent"], TH["accentText"], TH["button"], TH["dim"], ToggleSprintUI)
    Row("Sprint mode", 622, L)
    sprintPills["tap"]  := MakePill(L + 220, 621, 82, 30, "TAP", "TAP", TH["accent"], TH["accentText"], TH["button"], TH["dim"], PickSprintMode.Bind("tap"), "s9 bold")
    sprintPills["hold"] := MakePill(L + 310, 621, 82, 30, "HOLD", "HOLD", TH["accent"], TH["accentText"], TH["button"], TH["dim"], PickSprintMode.Bind("hold"), "s9 bold")
    ctl["sprintInfo"] := sg.Add("Text", "x" L " y658 w392 h34 c" TH["muted"], "")
    ctl["sprintInfo"].SetFont("s9", "Segoe UI")

    ; ================= RIGHT COLUMN =================
    SectionLabel("KEYS  (click CHANGE, then press a key or mouse button)", 84, R)
    rows := [["edit", "Edit key"], ["select", "Select key"], ["pick", "Pick-up key"], ["trigger", "Pickup trigger"]
           , ["sprint", "Sprint key"], ["forward", "Forward key"], ["toggle", "Macro on/off key"]
           , ["settings", "Settings key"], ["quit", "Quit key"]]
    y := 106
    for kr in rows {
        t := sg.Add("Text", "x" R " y" y " w150 h30 +0x200 c" TH["text"], kr[2])
        t.SetFont("s10", "Segoe UI")
        ctl["key_" kr[1]] := sg.Add("Text", "x" (R + 156) " y" y " w120 h30 +0x200 Center Background" TH["field"] " c" TH["text"], "")
        ctl["key_" kr[1]].SetFont("s10 bold", "Segoe UI")
        b := sg.Add("Text", "x" (R + 284) " y" y " w108 h30 +0x200 +0x100 Center Background" TH["button"] " c" TH["dim"], "CHANGE")
        b.SetFont("s9 bold", "Segoe UI")
        b.OnEvent("Click", CaptureKey.Bind(kr[1]))
        y += 36
    }

    ; Game
    SectionLabel("GAME PROGRAM", 444, R)
    ctl["gameExe"] := sg.Add("Edit", "x" R " y466 w392 h28 Background" TH["field"] " c" TH["text"] " -E0x200", "")

    ; Updates
    SectionLabel("UPDATES", 512, R)
    Row("Auto update on start", 534, R)
    updatePill := MakePill(R + 316, 533, 76, 30, "ON", "OFF", TH["accent"], TH["accentText"], TH["button"], TH["dim"], ToggleUpdateUI)
    cn := sg.Add("Text", "x" R " y570 w120 h28 +0x200 +0x100 Center Background" TH["button"] " c" TH["dim"], "CHECK NOW")
    cn.SetFont("s9 bold", "Segoe UI")
    cn.OnEvent("Click", (*) => CheckForUpdate(true))
    ctl["updInfo"] := sg.Add("Text", "x" (R + 130) " y570 w262 h28 +0x200 c" TH["muted"], "You're on v" VERSION)
    ctl["updInfo"].SetFont("s9", "Segoe UI")

    ; Buttons
    save := sg.Add("Text", "x" R " y616 w250 h38 +0x200 +0x100 Center Background" TH["accent"] " c" TH["accentText"], "SAVE AND APPLY")
    save.SetFont("s11 bold", "Segoe UI")
    save.OnEvent("Click", SaveSettings)
    close := sg.Add("Text", "x" (R + 258) " y616 w134 h38 +0x200 +0x100 Center Background" TH["button"] " c" TH["dim"], "CLOSE")
    close.SetFont("s11 bold", "Segoe UI")
    close.OnEvent("Click", (*) => CloseAll())

    ctl["status"] := sg.Add("Text", "x" R " y662 w392 h0 cE5484D", "")
}

Row(text, y, x) {
    t := sg.Add("Text", "x" x " y" y " w260 h28 +0x200 c" TH["text"], text)
    t.SetFont("s11", "Segoe UI")
}

CloseAll() {
    global sg, tm
    sg.Hide()
    if IsObject(tm)
        tm.Hide()
}

SectionLabel(text, y, x := 24) {
    t := sg.Add("Text", "x" x " y" y " w392 h18 c" TH["muted"], text)
    t.SetFont("s8 bold", "Segoe UI")
}

; A button that shows one of two looks (on/off) by showing one of two stacked labels
MakePill(x, y, w, h, textOn, textOff, onBg, onFg, offBg, offFg, handler, font := "s10 bold") {
    opts := " +0x200 +0x100 Center"
    on  := sg.Add("Text", "x" x " y" y " w" w " h" h opts " Background" onBg " c" onFg, textOn)
    off := sg.Add("Text", "x" x " y" y " w" w " h" h opts " Background" offBg " c" offFg, textOff)
    on.SetFont(font, "Segoe UI")
    off.SetFont(font, "Segoe UI")
    on.OnEvent("Click", handler)
    off.OnEvent("Click", handler)
    return Map("on", on, "off", off)
}

SetPill(pill, isOn) {
    pill["on"].Visible := isOn
    pill["off"].Visible := !isOn
}

; Copies the live settings into the window's working values
LoadUI() {
    global ui
    ui := Map("enabled", enabled, "pick", pickEnabled, "speed", speed, "lobby", lobbyBlock, "start", startMode, "sprint", sprintEnabled, "sprintMode", sprintMode, "update", autoUpdate
            , "keys", Map("edit", editKey, "select", selectKey, "toggle", toggleKey
                        , "settings", settingsKey, "quit", quitKey, "pick", pickKey, "trigger", pickTrigger, "sprint", sprintKey, "forward", fwdKey))
}

RefreshUI() {
    SetPill(enabledPill, ui["enabled"])
    SetPill(pickPill, ui["pick"])
    SetPill(lobbyPill, ui["lobby"])
    for n, pill in startPills
        SetPill(pill, ui["start"] = n)
    SetPill(sprintPill, ui["sprint"])
    SetPill(updatePill, ui["update"])
    RefreshSprintMode()
    ctl["cps"].Value := pickCps
    for n, pill in themePills
        SetPill(pill, curTheme = n)
    for n, pill in speedPills
        SetPill(pill, ui["speed"] = n)
    s := speedTable[ui["speed"]]
    ctl["speedInfo"].Value := "Edit to Select " s["delay"] " ms   |   Select to Edit " s["gap"] " ms"
    ctl["delay"].Value := customDelay
    ctl["gap"].Value := customGap
    for k, v in ui["keys"]
        ctl["key_" k].Value := v
    ctl["gameExe"].Value := gameExe
    ctl["status"].Value := ""
}

ToggleEnabledUI(*) {
    ui["enabled"] := !ui["enabled"]
    SetPill(enabledPill, ui["enabled"])
}

ToggleUpdateUI(*) {
    ui["update"] := !ui["update"]
    SetPill(updatePill, ui["update"])
}

ToggleSprintUI(*) {
    ui["sprint"] := !ui["sprint"]
    SetPill(sprintPill, ui["sprint"])
}

PickSprintMode(name, *) {
    ui["sprintMode"] := name
    RefreshSprintMode()
}

RefreshSprintMode() {
    for n, pill in sprintPills
        SetPill(pill, ui["sprintMode"] = n)
    ctl["sprintInfo"].Value := (ui["sprintMode"] = "tap")
        ? "TAP presses sprint once after each edit. Use it with Fortnite's Toggle Sprint."
        : "HOLD keeps sprint down after an edit while you hold your Forward key."
}

ToggleLobbyUI(*) {
    ui["lobby"] := !ui["lobby"]
    SetPill(lobbyPill, ui["lobby"])
}

PickStart(name, *) {
    ui["start"] := name
    for n, pill in startPills
        SetPill(pill, ui["start"] = n)
}

TogglePickUI(*) {
    ui["pick"] := !ui["pick"]
    SetPill(pickPill, ui["pick"])
}

PickSpeed(name, *) {
    ui["speed"] := name
    RefreshSpeedOnly()
}

RefreshSpeedOnly() {
    for n, pill in speedPills
        SetPill(pill, ui["speed"] = n)
    s := speedTable[ui["speed"]]
    ctl["speedInfo"].Value := "Edit to Select " s["delay"] " ms   |   Select to Edit " s["gap"] " ms"
}

; Click CHANGE, then press the key or mouse button you want (Esc cancels).
; Left click is never captured, so you can still click around the window.
CAPTURE_MOUSE := ["RButton", "MButton", "XButton1", "XButton2", "WheelUp", "WheelDown"]
capMouse := ""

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
    if (key != "" && key != "Escape") {
        why := KeyProblem(which, key)
        if (why != "") {
            shown.Value := ui["keys"][which]
            return ShowStatus(why)
        }
        ui["keys"][which] := (StrLen(key) = 1) ? StrLower(key) : key
        ShowStatus("")
    }
    shown.Value := ui["keys"][which]
}

CaptureMouse(name, ih, *) {
    global capMouse
    capMouse := name
    ih.Stop()
}

; Returns why a key can't be used for this job, or "" if it's fine
KeyProblem(which, key) {
    if IsWheel(key) && (which = "edit" || which = "select" || which = "pick" || which = "sprint" || which = "forward")
        return "The wheel can't be held, so it can't be the " (which = "pick" ? "pick-up" : which) " key"
    if (key = "LButton")
        return "Left click can't be used"
    return ""
}

SaveSettings(*) {
    exe := Trim(ctl["gameExe"].Value)
    seen := Map()
    for k, v in ui["keys"] {
        if (KeyProblem(k, v) != "")
            return ShowStatus(KeyProblem(k, v))
        if (v = "")
            return ShowStatus("Every key needs a value")
        if seen.Has(StrLower(v))
            return ShowStatus("Each key must be different")
        seen[StrLower(v)] := true
    }
    if (exe = "")
        return ShowStatus("Game program name is empty")

    delay := ctl["delay"].Value = "" ? 0 : Integer(ctl["delay"].Value)
    gap   := ctl["gap"].Value   = "" ? 0 : Integer(ctl["gap"].Value)
    cps   := ctl["cps"].Value   = "" ? 60 : Max(1, Min(300, Integer(ctl["cps"].Value)))
    try {
        IniWrite exe, iniFile, "settings", "gameExe"
        IniWrite ui["keys"]["edit"], iniFile, "settings", "editKey"
        IniWrite ui["keys"]["select"], iniFile, "settings", "selectKey"
        IniWrite ui["keys"]["toggle"], iniFile, "settings", "toggleKey"
        IniWrite ui["keys"]["settings"], iniFile, "settings", "settingsKey"
        IniWrite ui["keys"]["quit"], iniFile, "settings", "quitKey"
        IniWrite ui["speed"], iniFile, "settings", "speed"
        IniWrite delay, iniFile, "settings", "customDelay"
        IniWrite gap, iniFile, "settings", "customGap"
        IniWrite ui["enabled"] ? 1 : 0, iniFile, "settings", "enabled"
        IniWrite ui["pick"] ? 1 : 0, iniFile, "settings", "pickEnabled"
        IniWrite ui["keys"]["pick"], iniFile, "settings", "pickKey"
        IniWrite cps, iniFile, "settings", "pickCps"
        IniWrite ui["keys"]["trigger"], iniFile, "settings", "pickTrigger"
        IniWrite ui["lobby"] ? 1 : 0, iniFile, "settings", "lobbyBlock"
        IniWrite ui["start"], iniFile, "settings", "startMode"
        IniWrite ui["sprint"] ? 1 : 0, iniFile, "settings", "sprintEnabled"
        IniWrite ui["sprintMode"], iniFile, "settings", "sprintMode"
        IniWrite ui["keys"]["sprint"], iniFile, "settings", "sprintKey"
        IniWrite ui["keys"]["forward"], iniFile, "settings", "fwdKey"
        IniWrite ui["update"] ? 1 : 0, iniFile, "settings", "autoUpdate"
    } catch {
        return ShowStatus("Could not write dragedit.ini")
    }
    Reload                                    ; restart the script so the new settings take effect
}

ShowStatus(msg) {
    ctl["status"].Move(, , , msg = "" ? 0 : 18)
    ctl["status"].Value := msg
}

; ---------------------------------------------------------------------
;  Switching themes (rebuilds the window in place, keeps what you typed)
; ---------------------------------------------------------------------
ApplyTheme(name, *) {
    global curTheme, TH, sg, tm
    pend := Map("delay", ctl["delay"].Value, "gap", ctl["gap"].Value
              , "cps", ctl["cps"].Value, "exe", ctl["gameExe"].Value)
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
    ctl["delay"].Value := pend["delay"]
    ctl["gap"].Value := pend["gap"]
    ctl["cps"].Value := pend["cps"]
    ctl["gameExe"].Value := pend["exe"]
    sg.Show("x" x " y" y " w880 h" WIN_H)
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
    tm.Show("x" (x + 896) " y" y " w360 h370")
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
    SetTimer () => ToggleSettings(), -300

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

DeleteLegacy() {
    try FileDelete A_ScriptDir "\Yens Macros.exe"
}

if SELFTEST {
    RunSelfTest()
} else {
    CleanOldCopies()
    if autoUpdate
        SetTimer () => CheckForUpdate(false), -3000
}

; Opens every window in every theme, then exits. Any error = fail (exit code 1).
RunSelfTest() {
    OnError(SelfTestFail)
    ToggleSettings()
    for n in ["white", "graphite", "custom", "black"]
        ApplyTheme(n)
    OpenThemeMaker()
    StartFrom("white")
    UpdateSwatches()
    ShowUpdateLog()
    PickSpeed("slow"), PickSpeed("fast")
    PickSprintMode("hold"), PickSprintMode("tap")
    PickStart("window"), PickStart("tray")
    ToggleSprintUI(), ToggleSprintUI(), ToggleLobbyUI(), ToggleLobbyUI()
    ToggleUpdateUI(), ToggleUpdateUI(), TogglePickUI(), TogglePickUI(), ToggleEnabledUI(), ToggleEnabledUI()
    RefreshUI()
    CursorShowing(), InMatch(), Lum("123456"), Blend("000000", "FFFFFF", 0.5)
    if (KeyProblem("edit", "WheelDown") = "" || KeyProblem("trigger", "WheelDown") != "")
        throw Error("KeyProblem gave the wrong answer")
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
