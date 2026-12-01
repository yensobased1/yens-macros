#Requires AutoHotkey v2.0
#SingleInstance Force
;@Ahk2Exe-SetName Yen's Macros
;@Ahk2Exe-SetDescription Yen's Macros
;@Ahk2Exe-SetVersion 1.6.0
;@Ahk2Exe-SetCopyright MIT License (c) 2026 yensobased1
VERSION := "1.6.0"

; Update log (newest first). Shown by the UPDATE LOG button, and once after each update.
UPDATE_LOG := [
    ["1.6.0", "1 Dec 2026", [
        "Double edit (X): two edit, select and confirm cycles on one key"
      , "Build turbo for your build keys, always or only while a hold key is held (off by default)"
      , "Hold to enable: macros only work while you hold a key"
      , "Edit reset and double edit timing are sliders now"
      , "Settings: search box, tooltips on hover, compact view, scrolling on short screens, remembers its position"
      , "Look: 8 themes, accent swatches, 4 fonts, window opacity, Arabic"
      , "Profiles get their own colour (used by the status dot)"
      , "Reset this profile or everything, portable or AppData settings, key debug overlay"
      , "Welcome window on first start, release notes link, and a hidden animation"]]
  ,     ["1.5.0", "1 Dec 2026", [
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
               , "resetOn", "resetTrigger", "resetKey", "resetDelay"
               , "doubleOn", "doubleTrigger", "doubleGap", "buildTurbo", "buildMode", "buildCps"
               , "wallKey", "floorKey", "stairKey", "roofKey", "turboHoldKey", "color"]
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
              , "doubleOn", 0, "doubleTrigger", "x", "doubleGap", 80
              , "buildTurbo", 0, "buildMode", "always", "buildCps", 15, "turboHoldKey", ""
              , "wallKey", "F1", "floorKey", "F2", "stairKey", "F3", "roofKey", "F4"
              , "holdEnable", 0, "holdKey", "", "debugOverlay", 0, "opacity", 100, "font", "segoe", "lang", "en", "color", "FFFFFF"
              , "autoUpdate", 1, "profiles", "Default", "activeProfile", "Default"
              , "theme", "black", "themeBg", "101010", "themeText", "F5F5F5", "themeAccent", "BDBDBD")

; Settings file: next to the app (portable) or in AppData. Whichever exists is used.
PORTABLE_INI := A_ScriptDir "\dragedit.ini"
APPDATA_INI  := A_AppData "\YensMacros\dragedit.ini"
iniFile := FileExist(PORTABLE_INI) ? PORTABLE_INI : FileExist(APPDATA_INI) ? APPDATA_INI : PORTABLE_INI
FIRST_RUN := !FileExist(iniFile)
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

; Double edit and build turbo
doubleOn      := (cfg["doubleOn"] = 1)
doubleTrigger := cfg["doubleTrigger"]
doubleGap     := 80
try doubleGap := Max(20, Min(400, Integer(cfg["doubleGap"])))
buildTurbo    := (cfg["buildTurbo"] = 1)
buildMode     := (StrLower(cfg["buildMode"]) = "hold") ? "hold" : "always"
buildCps      := 15
try buildCps  := Max(2, Min(40, Integer(cfg["buildCps"])))
turboHoldKey  := cfg["turboHoldKey"]
buildKeys     := [cfg["wallKey"], cfg["floorKey"], cfg["stairKey"], cfg["roofKey"]]

; Hold to enable, debug overlay, look
holdEnable   := (cfg["holdEnable"] = 1)
holdKey      := cfg["holdKey"]
debugOverlay := (cfg["debugOverlay"] = 1)
profColor    := IsHexColor(cfg["color"]) ? StrUpper(cfg["color"]) : "FFFFFF"
FONT_KEY     := StrLower(cfg["font"])
FONT         := FontName(FONT_KEY)
LANG         := (cfg["lang"] = "ar") ? "ar" : "en"
IsHexColor(h) => RegExMatch(h, "^[0-9A-Fa-f]{6}$")
FontName(k) => (k = "bahn") ? "Bahnschrift" : (k = "consolas") ? "Consolas" : (k = "arial") ? "Arial" : "Segoe UI"

; Arabic text for the settings window (anything missing stays in English)
AR_TEXT := Map(
    "MACROS", "الماكرو", "BUILD", "البناء", "KEYS", "الأزرار", "HOTKEYS", "التشغيل", "PROFILES", "الملفات", "LOOK", "الشكل", "MORE", "المزيد"
  , "ON", "تشغيل", "OFF", "إيقاف", "CHANGE", "تغيير", "COMPACT", "مصغّر", "UPDATE LOG", "سجل التحديثات", "Search settings", "ابحث في الإعدادات"
  , "SAVE AND APPLY", "حفظ وتطبيق", "CLOSE", "إغلاق", "SAVE", "حفظ", "FULL SETTINGS", "كل الإعدادات"
  , "DRAG EDIT", "التعديل بالسحب", "Drag edit", "التعديل بالسحب", "Speed", "السرعة", "FAST", "سريع", "SLOW", "بطيء"
  , "Custom delay / gap (ms, 0 = speed)", "تأخير / فاصل مخصص (مللي ثانية، 0 = السرعة)"
  , "PICKUP", "الالتقاط", "Pickup", "الالتقاط", "Presses per second", "ضغطات في الثانية"
  , "SPRINT AFTER EDIT", "الركض بعد التعديل", "Sprint after edit", "الركض بعد التعديل", "Sprint mode", "وضع الركض", "TAP", "ضغطة", "HOLD", "ضغط مستمر"
  , "EDIT RESET  (edit, reset, confirm on one key)", "إعادة ضبط التعديل (تعديل، إعادة، تأكيد بزر واحد)", "Edit reset", "إعادة ضبط التعديل"
  , "Speed between steps", "السرعة بين الخطوات"
  , "DOUBLE EDIT  (two edits on one key)", "تعديل مزدوج (تعديلان بزر واحد)", "Double edit", "تعديل مزدوج", "Gap between the two edits", "الفاصل بين التعديلين"
  , "BUILD TURBO  (higher ban risk; Fortnite also has its own Turbo Building)", "البناء السريع (خطر حظر أعلى؛ فورتنايت لديها بناء سريع خاص بها)"
  , "Build turbo", "البناء السريع", "Turbo works", "يعمل البناء السريع", "ALWAYS", "دائماً", "HOLD KEY", "مع زر"
  , "BUILD KEYS  (must match your Fortnite build binds)", "أزرار البناء (يجب أن تطابق أزرار فورتنايت)"
  , "Wall", "جدار", "Floor", "أرضية", "Stairs", "درج", "Cone / roof", "سقف", "Turbo hold key", "زر البناء السريع"
  , "MACRO KEYS  (click CHANGE, then press a key or mouse button)", "أزرار الماكرو (اضغط تغيير ثم اضغط الزر)"
  , "Edit", "تعديل", "Select tile", "تحديد البلاطة", "Pick-up", "التقاط", "Pickup trigger", "زر تشغيل الالتقاط", "Sprint", "ركض", "Forward", "للأمام"
  , "Reset (in Fortnite)", "إعادة الضبط (في فورتنايت)", "Hold-to-enable key", "زر التفعيل بالضغط"
  , "ON / OFF KEYS  (Backspace while changing = no key)", "أزرار التشغيل والإيقاف (Backspace = بدون زر)"
  , "All macros on/off", "كل الماكرو تشغيل/إيقاف", "Drag edit on/off", "التعديل بالسحب تشغيل/إيقاف", "Pickup on/off", "الالتقاط تشغيل/إيقاف"
  , "Sprint on/off", "الركض تشغيل/إيقاف", "Edit reset on/off", "إعادة الضبط تشغيل/إيقاف", "Next profile", "الملف التالي"
  , "Status dot on/off", "نقطة الحالة تشغيل/إيقاف", "Settings window", "نافذة الإعدادات", "Quit", "خروج"
  , "PROFILE", "الملف", "Active profile", "الملف الحالي", "Profile colour", "لون الملف", "New name", "اسم جديد"
  , "SAVE AS NEW", "حفظ كجديد", "RENAME", "إعادة تسمية", "DELETE", "حذف", "IMPORT AND EXPORT", "استيراد وتصدير"
  , "EXPORT ALL TO FILE", "تصدير الكل إلى ملف", "IMPORT FROM FILE", "استيراد من ملف", "COPY SHARE CODE", "نسخ رمز المشاركة", "PASTE SHARE CODE", "لصق رمز المشاركة"
  , "THEME", "المظهر", "Accent colour", "لون التمييز", "THEME MAKER  (any 3 colours)", "صانع المظاهر (أي 3 ألوان)", "Font", "الخط"
  , "Window opacity", "شفافية النافذة", "Language", "اللغة"
  , "STATUS DOT  (white or your profile colour = active, grey = paused, dark = off)", "نقطة الحالة (أبيض أو لون ملفك = يعمل، رمادي = متوقف مؤقتاً، داكن = مطفأ)"
  , "Status dot", "نقطة الحالة", "Corner", "الزاوية", "Size (px)", "الحجم (بكسل)"
  , "GENERAL", "عام", "All macros", "كل الماكرو", "Off in lobby / menus", "إيقاف في اللوبي والقوائم", "Only while holding a key", "فقط أثناء الضغط على زر"
  , "Open on start", "الفتح عند التشغيل", "TRAY", "شريط المهام", "WINDOW", "نافذة", "Key debug overlay", "عرض الأزرار المضغوطة"
  , "UPDATES", "التحديثات", "Auto update on start", "تحديث تلقائي عند التشغيل", "CHECK NOW", "تحقق الآن", "SETTINGS FILE", "ملف الإعدادات"
  , "MOVE IT", "انقله", "RESET THIS PROFILE", "إعادة ضبط هذا الملف", "RESET EVERYTHING", "إعادة ضبط الكل", "GAME PROGRAM", "برنامج اللعبة"
  , "Saved next to the app (portable)", "محفوظ بجانب التطبيق (محمول)", "Saved in AppData", "محفوظ في AppData"
  , "(none)", "(لا يوجد)", "press a key / button", "اضغط زراً", "No setting matches", "لا يوجد إعداد مطابق"
  , "needs a key", "يحتاج إلى زر", "and", "و", "use the same key", "يستخدمان نفس الزر", "Left click can't be used", "لا يمكن استخدام الزر الأيسر"
  , "Game program name is empty", "اسم برنامج اللعبة فارغ", "Share code copied. Paste it to a friend", "تم نسخ رمز المشاركة. أرسله لصديق"
  , "Exported to", "تم التصدير إلى")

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

InGame(*) => enabled && WinActive("ahk_exe " gameExe) && InMatch() && HoldOK()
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
DoubleActive(*) => doubleOn && InGame()
HotIf DoubleActive
TryHotkey((IsWheel(doubleTrigger) ? "*" : "*$") doubleTrigger, DoubleEdit)
HotIf BuildActive
for bk in buildKeys
    TryHotkey("*$" bk, TurboPress.Bind(bk))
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
    Log(editKey " down (drag edit)")
    Sleep delayMs
    ; Only press Select if Edit is still physically held (stops a stuck Select on a very fast tap)
    if (editHeld && GetKeyState(editKey, "P")) {
        Send "{" selectKey " down}"
        selHeld := true
        Log(selectKey " down")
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
        Log(sprintKey " (sprint)")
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
        Log(selectKey " up (confirm)")
        selHeld := false
        if editHeld
            Sleep gapMs
    }
    if editHeld {
        Send "{" editKey " up}"
        Log(editKey " up")
        editHeld := false
    }
}

; Safety net: if the game loses focus or an "Edit up" is ever missed, release everything
Watchdog() {
    static lastTip := ""
    if editHeld && (!WinActive("ahk_exe " gameExe) || !GetKeyState(editKey, "P") || !HoldOK())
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
            Log(pickKey " (pickup)")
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
            Log(pickKey " (pickup)")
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
    Log(k)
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
    dotGui.BackColor := (st = "active") ? (profColor = "000000" ? "FFFFFF" : profColor) : (st = "paused") ? "7A7A7A" : "2A2A2A"
    m := 12
    px := InStr(dotPos, "l") ? m : A_ScreenWidth - dotSize - m
    py := InStr(dotPos, "t") ? m : A_ScreenHeight - dotSize - m
    dotGui.Show("NA x" px " y" py " w" dotSize " h" dotSize)
    try WinSetTransparent 255, dotGui.Hwnd
    try WinSetRegion "0-0 w" dotSize " h" dotSize " E", dotGui.Hwnd
}

; ---- Double edit: two edit, select, confirm cycles on one key ----
doubleRunning := false
DoubleEdit(*) {
    global doubleRunning
    if doubleRunning
        return
    doubleRunning := true
    try {
        ReleaseAll()
        StopSprint()
        Loop 2 {
            Send "{" editKey " down}"
            Log(editKey " down")
            Sleep delayMs
            Tap(selectKey)
            Sleep gapMs
            Send "{" editKey " up}"
            Log(editKey " up")
            if (A_Index = 1)
                Sleep doubleGap                  ; time to aim at the next piece
        }
    } finally {
        doubleRunning := false
    }
}

; ---- Build turbo: holding a build key places pieces again and again ----
BuildActive(*) => buildTurbo && InGame() && (buildMode = "always" || (turboHoldKey != "" && GetKeyState(turboHoldKey, "P")))
turboRunning := Map()
TurboPress(k, *) {
    if turboRunning.Has(k) && turboRunning[k]
        return
    turboRunning[k] := true
    try {
        while GetKeyState(k, "P") && BuildActive() {
            Send "{" k " down}"
            Sleep 8
            Send "{" k " up}"
            Log(k " (turbo)")
            Sleep Max(1, Round(1000 / buildCps) - 8)
        }
    } finally {
        turboRunning[k] := false
        Send "{" k " up}"
    }
}

; ---- Hold to enable: macros only work while a key is held ----
HoldOK() => !holdEnable || (holdKey != "" && GetKeyState(holdKey, "P"))

; ---- Key debug overlay: the last keys the macros pressed, bottom left ----
debugLines := []
Log(line) {
    if !debugOverlay
        return
    debugLines.Push(FormatTime(, "HH:mm:ss") "." Format("{:03}", Mod(A_TickCount, 1000)) "  " line)
    while debugLines.Length > 8
        debugLines.RemoveAt(1)
    SetTimer ShowDebug, -30
}

ShowDebug() {
    txt := "Yen's Macros keys`n"
    for l in debugLines
        txt .= l "`n"
    ToolTip RTrim(txt, "`n"), 12, A_ScreenHeight - 220, 18
}

; ---- 円 animation (click the title five times) ----
enWin := ""
EnAnimation() {
    global enWin
    if IsObject(enWin)
        enWin.Destroy()
    enWin := Gui("+AlwaysOnTop -Caption +ToolWindow +E0x80020")
    enWin.BackColor := TH["bg"]
    t := enWin.Add("Text", "x0 y0 w320 h320 Center +0x200 c" TH["text"], "円")
    t.SetFont("s150 bold", "Yu Gothic UI")
    enWin.Show("NA w320 h320")
    WinSetTransparent 0, enWin.Hwnd
    WinSetRegion "0-0 w320 h320 R80-80", enWin.Hwnd
    EnStep(0)
}

EnStep(i) {
    global enWin
    if !IsObject(enWin)
        return
    ; fade in, hold, fade out
    a := i < 12 ? i * 21 : i < 30 ? 255 : Max(0, 255 - (i - 30) * 21)
    try WinSetTransparent a, enWin.Hwnd
    if (i >= 43) {
        enWin.Destroy()
        enWin := ""
        return
    }
    SetTimer () => EnStep(i + 1), -30
}

; ---- First run: a short welcome to pick a language and a look ----
welcome := ""
ShowWelcome() {
    global welcome
    welcome := Gui("+AlwaysOnTop -MaximizeBox", "Welcome to Yen's Macros")
    welcome.BackColor := TH["bg"]
    welcome.MarginX := 0, welcome.MarginY := 0
    TitleBarTheme(welcome.Hwnd)
    t := welcome.Add("Text", "x24 y18 w372 h34 c" TH["text"], "Welcome  円")
    t.SetFont("s20 bold", FONT)
    t := welcome.Add("Text", "x24 y58 w372 h60 c" TH["muted"], "Drag edit, pickup, sprint and edit reset are ready. Pick a language and a look; you can change everything later with " settingsKey ".")
    t.SetFont("s10", FONT)
    rows := [["LANGUAGE", [["en", "ENGLISH"], ["ar", "عربي"]], "lang"], ["LOOK", [["black", "BLACK"], ["white", "WHITE"], ["graphite", "GRAPHITE"]], "theme"]]
    y := 128
    for r in rows {
        t := welcome.Add("Text", "x24 y" y " w372 h18 c" TH["muted"], r[1])
        t.SetFont("s8 bold", FONT)
        x := 24
        for o in r[2] {
            b := welcome.Add("Text", "x" x " y" (y + 22) " w118 h32 +0x200 +0x100 Center Background" TH["button"] " c" TH["text"], o[2])
            b.SetFont("s9 bold", FONT)
            b.OnEvent("Click", WelcomePick.Bind(r[3], o[1]))
            x += 126
        }
        y += 72
    }
    t := welcome.Add("Text", "x24 y" y " w372 h60 c" TH["muted"], "Your keys: Edit " editKey ", Select " selectKey ", Pick-up " pickKey ", Sprint " sprintKey ", Edit reset " resetTrigger ". If yours are different in Fortnite, change them under KEYS.")
    t.SetFont("s9", FONT)
    go := welcome.Add("Text", "x24 y" (y + 72) " w372 h40 +0x200 +0x100 Center Background" TH["accent"] " c" TH["accentText"], "OPEN SETTINGS")
    go.SetFont("s11 bold", FONT)
    go.OnEvent("Click", WelcomeDone)
    welcome.OnEvent("Close", WelcomeDone)
    welcome.Show("w420 h" (y + 136))
}

WelcomePick(what, value, *) {
    try IniWrite value, iniFile, "settings", what
    try ToolTip(what = "lang" ? (value = "ar" ? "عربي ✓" : "English ✓") : value " ✓", , , 16)
    SetTimer () => ToolTip(, , , 16), -900
}

WelcomeDone(*) {
    try welcome.Destroy()
    try IniWrite 1, iniFile, "settings", "reopenSettings"
    if !SELFTEST
        Reload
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
        case "paper":    return Derive("F4F1EA", "1A1A1A", "1A1A1A")
        case "slate":    return Derive("1C2128", "E6EAF0", "9FB3C8")
        case "ember":    return Derive("000000", "F5F5F5", "FF5A3C")
        case "mint":     return Derive("000000", "F5F5F5", "B8F5D0")
        case "custom":
            if IsHex(cfg["themeBg"]) && IsHex(cfg["themeText"]) && IsHex(cfg["themeAccent"])
                return Derive(cfg["themeBg"], cfg["themeText"], cfg["themeAccent"])
    }
    return Derive("000000", "FFFFFF", "FFFFFF")      ; black (default)
}

if !HasValue(["white", "graphite", "paper", "slate", "ember", "mint", "custom"], curTheme)
    curTheme := "black"
TH := ThemeColors(curTheme)

; ---------------------------------------------------------------------
;  Settings window
;  Tabs: MACROS, BUILD, KEYS, HOTKEYS, PROFILES, LOOK, MORE, plus a COMPACT view
; ---------------------------------------------------------------------
sg := ""               ; the settings window (built the first time it opens)
tm := ""               ; the theme maker window
tmCtl := Map()
ui := Map()            ; values being edited in the window
ctl := Map()           ; controls we need to update
pills := Map()         ; on/off switches by name (full view)
cpills := Map()        ; the same switches in the compact view
groups := Map()        ; pill groups (speed, sprint mode, theme, start, dot position, font, language)
pages := Map()         ; controls on each tab ("full" = header and tabs, hidden in compact)
allPills := []
tabPills := Map()
TIPS := Map()          ; control hwnd -> tooltip text
SEARCH := []           ; [text, tab, control] for the search box
curPage := IniRead(iniFile, "settings", "lastPage", "macros")
buildPage := ""
WIN_W := 520
WIN_H := 712
CMP_W := 300
CMP_H := 456
delArmed := false
resetArmed := ""
scrollPos := 0
scrollMax := 0
titleClicks := 0
lastTipHwnd := 0
SWATCHES := ["FFFFFF", "B8F5D0", "FF8F7A", "8FB8FF", "FFD66B", "D7A8FF", "BDBDBD", "000000"]

; [ui name, label, ini key, tab, can be empty]
KEYDEFS := [["edit", "Edit", "editKey", "keys", 0], ["select", "Select tile", "selectKey", "keys", 0]
          , ["pick", "Pick-up", "pickKey", "keys", 0], ["trigger", "Pickup trigger", "pickTrigger", "keys", 0]
          , ["sprint", "Sprint", "sprintKey", "keys", 0], ["forward", "Forward", "fwdKey", "keys", 0]
          , ["reset", "Edit reset", "resetTrigger", "keys", 0], ["resetkey", "Reset (in Fortnite)", "resetKey", "keys", 0]
          , ["double", "Double edit", "doubleTrigger", "keys", 0], ["hold", "Hold-to-enable key", "holdKey", "keys", 1]
          , ["wall", "Wall", "wallKey", "build", 0], ["floor", "Floor", "floorKey", "build", 0]
          , ["stair", "Stairs", "stairKey", "build", 0], ["roof", "Cone / roof", "roofKey", "build", 0]
          , ["turboHold", "Turbo hold key", "turboHoldKey", "build", 1]
          , ["toggle", "All macros on/off", "toggleKey", "hotkeys", 0], ["dragT", "Drag edit on/off", "dragToggleKey", "hotkeys", 1]
          , ["pickT", "Pickup on/off", "pickToggleKey", "hotkeys", 1], ["sprintT", "Sprint on/off", "sprintToggleKey", "hotkeys", 1]
          , ["resetT", "Edit reset on/off", "resetToggleKey", "hotkeys", 1], ["profile", "Next profile", "profileKey", "hotkeys", 1]
          , ["dot", "Status dot on/off", "dotKey", "hotkeys", 1], ["settings", "Settings window", "settingsKey", "hotkeys", 0]
          , ["quit", "Quit", "quitKey", "hotkeys", 0]]
; text boxes and sliders: [ui name, ini key]
EDITS := [["delay", "customDelay"], ["gap", "customGap"], ["cps", "pickCps"], ["resetDelay", "resetDelay"]
        , ["doubleGap", "doubleGap"], ["buildCps", "buildCps"], ["dotSize", "dotSize"], ["opacity", "opacity"], ["gameExe", "gameExe"]]
; on/off switches: [ui name, ini key]
SWITCHES := [["enabled", "enabled"], ["drag", "dragOn"], ["pick", "pickEnabled"], ["sprint", "sprintEnabled"], ["reset", "resetOn"]
           , ["double", "doubleOn"], ["turbo", "buildTurbo"], ["holdOn", "holdEnable"], ["dot", "dotEnabled"], ["lobby", "lobbyBlock"]
           , ["update", "autoUpdate"], ["debug", "debugOverlay"]]
; pill groups: [ui name, ini key]
CHOICES := [["speed", "speed"], ["sprintMode", "sprintMode"], ["buildMode", "buildMode"], ["start", "startMode"], ["dotPos", "dotPos"]]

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
    if (IniRead(iniFile, "settings", "compact", 0) = 1)
        curPage := "compact"
    ReleaseAll()
    LoadUI()
    RefreshUI()
    ShowPage(curPage)
    ShowWindow()
}

; Shows the window at its remembered place, sized for the full or compact view
ShowWindow() {
    w := (curPage = "compact") ? CMP_W : WIN_W
    h := (curPage = "compact") ? CMP_H : ViewHeight()
    x := IniRead(iniFile, "settings", "winX", "")
    y := IniRead(iniFile, "settings", "winY", "")
    pos := (x != "" && y != "" && x > -50 && y > -50 && x < A_ScreenWidth - 100 && y < A_ScreenHeight - 100) ? "x" x " y" y " " : ""
    sg.Show(pos "w" w " h" h)
    ScrollSetup(h)
    try WinSetTransparent(Round(Num("opacity", 40, 100, 100) * 2.55), sg.Hwnd)
}

; The full view is 712 px tall; on shorter screens the window gets shorter and scrolls
ViewHeight() {
    MonitorGetWorkArea(, , &top, , &bottom)
    return Min(WIN_H, bottom - top - 60)
}

; ---- building blocks ----
Tr(s) => (LANG = "ar" && AR_TEXT.Has(s)) ? AR_TEXT[s] : s

Add(kind, opts, text := "") {
    c := sg.Add(kind, opts, text)
    if (buildPage != "")
        pages[buildPage].Push(c)
    return c
}

AddTip(c, text) {
    if (text != "")
        TIPS[c.Hwnd] := Tr(text)
    return c
}

Btn(x, y, w, h, text, handler, fnt := "s9 bold", tip := "") {
    b := Add("Text", "x" x " y" y " w" w " h" h " +0x200 +0x100 Center Background" TH["button"] " c" TH["dim"], Tr(text))
    b.SetFont(fnt, FONT)
    b.OnEvent("Click", handler)
    return AddTip(b, tip)
}

Field(name, x, y, w, opts := "Number Limit4 Center", tip := "") {
    ctl[name] := Add("Edit", "x" x " y" y " w" w " h28 " opts " Background" TH["field"] " c" TH["text"] " -E0x200", "")
    return AddTip(ctl[name], tip)
}

; A slider with its value shown beside it
Slide(name, y, lo, hi, unit, tip := "") {
    ctl[name] := Add("Slider", "x252 y" (y + 2) " w180 h26 Range" lo "-" hi " NoTicks Background" TH["bg"], lo)
    ctl[name "Val"] := Add("Text", "x436 y" y " w60 h28 +0x200 Right c" TH["text"], "")
    ctl[name "Val"].SetFont("s10 bold", FONT)
    ctl[name].OnEvent("Change", (c, *) => ctl[name "Val"].Value := c.Value " " unit)
    return AddTip(ctl[name], tip)
}

Row(text, y, tip := "") {
    t := Add("Text", "x24 y" y " w300 h28 +0x200 c" TH["text"], Tr(text))
    t.SetFont("s11", FONT)
    SEARCH.Push([Tr(text), buildPage, t])
    return AddTip(t, tip)
}

Note(text, y, h := 40) {
    t := Add("Text", "x24 y" y " w472 h" h " c" TH["muted"], Tr(text))
    t.SetFont("s9", FONT)
}

SectionLabel(text, y) {
    t := Add("Text", "x24 y" y " w472 h18 c" TH["muted"], Tr(text))
    t.SetFont("s8 bold", FONT)
    SEARCH.Push([Tr(text), buildPage, t])
}

OnOff(name, y, x := 420) {
    p := MakePill(x, y - 1, 76, 30, "ON", "OFF", FlipUI.Bind(name))
    if (buildPage = "compact")
        cpills[name] := p
    else
        pills[name] := p
}

Choice(group, options, y, w := 82) {
    groups[group] := Map()
    x := 496 - options.Length * w - (options.Length - 1) * 8
    for o in options {
        groups[group][o[1]] := MakePill(x, y - 1, w, 30, o[2], o[2], PickUI.Bind(group, o[1]), "s9 bold")
        x += w + 8
    }
}

KeyRows(page, y) {
    for kd in KEYDEFS {
        if (kd[4] != page)
            continue
        t := Add("Text", "x24 y" y " w170 h30 +0x200 c" TH["text"], Tr(kd[2]))
        t.SetFont("s10", FONT)
        SEARCH.Push([Tr(kd[2]), page, t])
        ctl["key_" kd[1]] := Add("Text", "x200 y" y " w170 h30 +0x200 Center Background" TH["field"] " c" TH["text"], "")
        ctl["key_" kd[1]].SetFont("s10 bold", FONT)
        Btn(378, y, 118, 30, "CHANGE", CaptureKey.Bind(kd[1]))
        y += 34
    }
    return y
}

Swatch(x, y, hex, handler, size := 30) {
    s := Add("Text", "x" x " y" y " w" size " h" size " +0x200 +0x100 Center Background" hex " c" (Lum(hex) > 140 ? "000000" : "FFFFFF"), "")
    s.SetFont("s12 bold", FONT)
    s.OnEvent("Click", handler)
    return s
}

BuildSettings() {
    global sg, ctl, pills, cpills, groups, pages, allPills, tabPills, buildPage, TIPS, SEARCH
    ctl := Map(), pills := Map(), cpills := Map(), groups := Map(), pages := Map(), allPills := [], tabPills := Map()
    TIPS := Map(), SEARCH := []
    sg := Gui("+AlwaysOnTop -MaximizeBox -Resize +OwnDialogs" (LANG = "ar" ? " +E0x400000" : ""), "Yen's Macros")
    sg.BackColor := TH["bg"]
    sg.MarginX := 0
    sg.MarginY := 0
    sg.SetFont("s10 c" TH["text"], FONT)
    sg.OnEvent("Close", (*) => CloseAll())
    sg.OnEvent("Escape", (*) => CloseAll())
    TitleBarTheme(sg.Hwnd)
    for pg in ["full", "macros", "build", "keys", "hotkeys", "profiles", "look", "more", "compact"]
        pages[pg] := []

    ; ---- Header and tabs (hidden in compact) ----
    buildPage := "full"
    t := Add("Text", "x24 y16 w250 h30 +0x100 c" TH["text"], "YEN'S MACROS")
    t.SetFont("s18 bold", FONT)
    t.OnEvent("Click", TitleClick)
    ctl["sub"] := Add("Text", "x24 y50 w250 h18 c" TH["muted"], "")
    ctl["sub"].SetFont("s9", FONT)
    Btn(290, 16, 100, 26, "COMPACT", (*) => SetCompact(true), "s8 bold", "A small window with just the main switches")
    Btn(396, 16, 100, 26, "UPDATE LOG", ShowUpdateLog, "s8 bold", "What changed in each version")
    ctl["search"] := Add("Edit", "x290 y48 w206 h26 Background" TH["field"] " c" TH["text"] " -E0x200", "")
    DllCall("SendMessage", "Ptr", ctl["search"].Hwnd, "UInt", 0x1501, "Ptr", 1, "WStr", Tr("Search settings"))   ; placeholder
    ctl["search"].OnEvent("Change", DoSearch)
    tabs := [["macros", "MACROS"], ["build", "BUILD"], ["keys", "KEYS"], ["hotkeys", "HOTKEYS"], ["profiles", "PROFILES"], ["look", "LOOK"], ["more", "MORE"]]
    x := 24
    for tb in tabs {
        tabPills[tb[1]] := MakePill(x, 84, 64, 30, tb[2], tb[2], ShowPage.Bind(tb[1]), "s7 bold")
        x += 68
    }
    Add("Text", "x24 y124 w472 h1 Background" TH["line"], "")

    ; ---- MACROS ----
    buildPage := "macros"
    SectionLabel("DRAG EDIT", 138)
    Row("Drag edit", 160, "Hold Edit and the macro holds Select too, so you can drag across tiles"), OnOff("drag", 160)
    Row("Speed", 196, "FAST: 4 / 3 ms. SLOW: 20 / 12 ms, if edits don't confirm"), Choice("speed", [["fast", "FAST"], ["slow", "SLOW"]], 196)
    Row("Custom delay / gap (ms, 0 = speed)", 232, "Your own timing. Delay: Edit to Select. Gap: Select up to Edit up")
    Field("delay", 352, 232, 68), Field("gap", 428, 232, 68)
    SectionLabel("PICKUP", 276)
    Row("Pickup", 298, "Scroll down (or hold your trigger) to spam your pick-up key"), OnOff("pick", 298)
    Row("Presses per second", 334, "How fast pickup presses your key. 60 is a good start"), Field("cps", 396, 334, 100, "Number Limit3 Center")
    SectionLabel("SPRINT AFTER EDIT", 378)
    Row("Sprint after edit", 400, "Sprints the moment an edit is confirmed"), OnOff("sprint", 400)
    Row("Sprint mode", 436, "TAP for Fortnite's Toggle Sprint. HOLD keeps sprint down while you hold Forward"), Choice("sprintMode", [["tap", "TAP"], ["hold", "HOLD"]], 436)
    SectionLabel("EDIT RESET  (edit, reset, confirm on one key)", 480)
    Row("Edit reset", 502, "One key opens the edit, presses Fortnite's Reset, and confirms"), OnOff("reset", 502)
    Row("Speed between steps", 538, "Lower is faster. Raise it if resets get missed"), Slide("resetDelay", 538, 5, 200, "ms")

    ; ---- BUILD ----
    buildPage := "build"
    SectionLabel("DOUBLE EDIT  (two edits on one key)", 138)
    Row("Double edit", 160, "One key does two edit, select and confirm cycles"), OnOff("double", 160)
    Row("Gap between the two edits", 196, "Time to aim at the next piece between the two edits"), Slide("doubleGap", 196, 20, 400, "ms")
    SectionLabel("BUILD TURBO  (higher ban risk; Fortnite also has its own Turbo Building)", 240)
    Row("Build turbo", 262, "Holding a build key places pieces again and again"), OnOff("turbo", 262)
    Row("Turbo works", 298, "ALWAYS, or only while you hold the Turbo hold key"), Choice("buildMode", [["always", "ALWAYS"], ["hold", "HOLD KEY"]], 298, 90)
    Row("Presses per second", 334, "How fast turbo presses the build key"), Field("buildCps", 396, 334, 100, "Number Limit2 Center")
    SectionLabel("BUILD KEYS  (must match your Fortnite build binds)", 378)
    KeyRows("build", 400)

    ; ---- KEYS and HOTKEYS ----
    buildPage := "keys"
    SectionLabel("MACRO KEYS  (click CHANGE, then press a key or mouse button)", 138)
    y := KeyRows("keys", 160)
    Note("Reset (in Fortnite) must match Fortnite's Reset Building Edit bind (right click by default). Backspace while changing clears an optional key.", y + 6)
    buildPage := "hotkeys"
    SectionLabel("ON / OFF KEYS  (Backspace while changing = no key)", 138)
    y := KeyRows("hotkeys", 160)
    Note("On/off keys work right away and reset when Yen's Macros restarts. The switches on MACROS change the saved setting.", y + 6)

    ; ---- PROFILES ----
    buildPage := "profiles"
    SectionLabel("PROFILE", 138)
    Row("Active profile", 160)
    Btn(232, 160, 34, 30, "<", (*) => SwitchProfile(-1, true), "s11 bold", "Previous profile")
    ctl["profName"] := Add("Text", "x272 y160 w184 h30 +0x200 Center Background" TH["field"] " c" TH["text"], "")
    ctl["profName"].SetFont("s10 bold", FONT)
    Btn(462, 160, 34, 30, ">", (*) => SwitchProfile(1, true), "s11 bold", "Next profile")
    Row("Profile colour", 200, "Colours the status dot and the profile name")
    ctl["colorSw"] := []
    for i, hex in SWATCHES
        ctl["colorSw"].Push(Swatch(232 + (i - 1) * 34, 200, hex, PickColor.Bind(hex)))
    Row("New name", 240), Field("newName", 232, 240, 264, "Limit20")
    Btn(24, 280, 152, 30, "SAVE AS NEW", (*) => SaveAsNew(), , "Copies this window into a new profile")
    Btn(184, 280, 152, 30, "RENAME", (*) => RenameProfile(), , "Renames the active profile")
    Btn(344, 280, 152, 30, "DELETE", (*) => DeleteProfile(), , "Deletes the active profile (click twice)")
    Note("Each profile keeps its own keys, speeds, switches and colour. Theme, on/off keys and updates are shared. Press Save before switching.", 320)
    SectionLabel("IMPORT AND EXPORT", 372)
    Btn(24, 394, 232, 30, "EXPORT ALL TO FILE", (*) => ExportFile(), , "Saves every profile and setting to a file")
    Btn(264, 394, 232, 30, "IMPORT FROM FILE", (*) => ImportFile(), , "Loads a settings file (your old one is kept as a backup)")
    Btn(24, 432, 232, 30, "COPY SHARE CODE", (*) => CopyShareCode(), , "Copies this profile as one line of text")
    Btn(264, 432, 232, 30, "PASTE SHARE CODE", (*) => PasteShareCode(), , "Adds a profile from a share code you copied")
    Note("A file holds every profile and setting (good for backups). A share code holds just this profile: send it to a friend, they copy it and press PASTE SHARE CODE.", 472, 56)

    ; ---- LOOK ----
    buildPage := "look"
    SectionLabel("THEME", 138)
    tn := [["black", "BLACK"], ["white", "WHITE"], ["graphite", "GRAPHITE"], ["paper", "PAPER"]
         , ["slate", "SLATE"], ["ember", "EMBER"], ["mint", "MINT"], ["custom", "CUSTOM"]]
    groups["theme"] := Map()
    for i, o in tn
        groups["theme"][o[1]] := MakePill(24 + Mod(i - 1, 4) * 120, 160 + (i > 4) * 36, 112, 30, o[2], o[2], ApplyTheme.Bind(o[1]), "s8 bold")
    Row("Accent colour", 240, "Keeps this theme's background and text, with a new accent")
    for i, hex in SWATCHES
        Swatch(232 + (i - 1) * 34, 240, hex, PickAccent.Bind(hex))
    Btn(24, 276, 472, 28, "THEME MAKER  (any 3 colours)", OpenThemeMaker, "s8 bold")
    Row("Font", 316), Choice("font", [["segoe", "SEGOE"], ["bahn", "BAHN"], ["consolas", "MONO"], ["arial", "ARIAL"]], 316, 60)
    Row("Window opacity", 352, "Makes this window see-through"), Slide("opacity", 352, 40, 100, "%")
    Row("Language", 388), Choice("lang", [["en", "ENGLISH"], ["ar", "عربي"]], 388)
    SectionLabel("STATUS DOT  (white or your profile colour = active, grey = paused, dark = off)", 432)
    Row("Status dot", 454, "A small click-through light in a corner of the screen"), OnOff("dot", 454)
    Row("Corner", 490), Choice("dotPos", [["tl", "TOP L"], ["tr", "TOP R"], ["bl", "BOT L"], ["br", "BOT R"]], 490, 60)
    Row("Size (px)", 526), Field("dotSize", 396, 526, 100, "Number Limit2 Center")
    Note("The dot only shows while Fortnite is the active window, and needs windowed fullscreen.", 562, 36)

    ; ---- MORE ----
    buildPage := "more"
    SectionLabel("GENERAL", 138)
    Row("All macros", 160, "The master switch (same as the on/off key)"), OnOff("enabled", 160)
    Row("Off in lobby / menus", 196, "Pauses whenever the mouse cursor is showing"), OnOff("lobby", 196)
    Row("Only while holding a key", 232, "Macros work only while you hold the Hold-to-enable key (set it on KEYS)"), OnOff("holdOn", 232)
    Row("Open on start", 268), Choice("start", [["tray", "TRAY"], ["window", "WINDOW"]], 268)
    Row("Key debug overlay", 304, "Shows the keys the macros press, bottom left"), OnOff("debug", 304)
    SectionLabel("UPDATES", 348)
    Row("Auto update on start", 370), OnOff("update", 370)
    Btn(24, 406, 130, 30, "CHECK NOW", (*) => CheckForUpdate(true))
    ctl["updInfo"] := Add("Text", "x164 y406 w332 h30 +0x200 c" TH["muted"], "v" VERSION)
    ctl["updInfo"].SetFont("s9", FONT)
    SectionLabel("SETTINGS FILE", 450)
    ctl["iniWhere"] := Add("Text", "x24 y472 w300 h30 +0x200 c" TH["text"], "")
    ctl["iniWhere"].SetFont("s10", FONT)
    Btn(332, 472, 164, 30, "MOVE IT", (*) => MoveSettingsFile(), , "Switch between portable (next to the app) and AppData")
    Btn(24, 510, 232, 30, "RESET THIS PROFILE", (*) => ResetDefaults("profile"), , "Puts this profile back to the defaults (click twice)")
    Btn(264, 510, 232, 30, "RESET EVERYTHING", (*) => ResetDefaults("all"), , "Starts fresh; your old settings are kept as a backup (click twice)")
    SectionLabel("GAME PROGRAM", 554)
    Field("gameExe", 24, 576, 472, "")

    ; ---- Save and close (full view) ----
    save := Add("Text", "x24 y628 w300 h38 +0x200 +0x100 Center Background" TH["accent"] " c" TH["accentText"], Tr("SAVE AND APPLY"))
    save.SetFont("s11 bold", FONT)
    save.OnEvent("Click", (*) => SaveSettings())
    Btn(332, 628, 164, 38, "CLOSE", (*) => CloseAll(), "s11 bold")

    ; ---- COMPACT ----
    buildPage := "compact"
    t := Add("Text", "x20 y14 w260 h28 +0x100 c" TH["text"], "YEN'S MACROS")
    t.SetFont("s14 bold", FONT)
    Btn(20, 50, 30, 28, "<", (*) => SwitchProfile(-1, true), "s11 bold")
    ctl["cprof"] := Add("Text", "x56 y50 w188 h28 +0x200 Center Background" TH["field"] " c" TH["text"], "")
    ctl["cprof"].SetFont("s10 bold", FONT)
    Btn(250, 50, 30, 28, ">", (*) => SwitchProfile(1, true), "s11 bold")
    y := 92
    for sw in [["enabled", "All macros"], ["drag", "Drag edit"], ["pick", "Pickup"], ["sprint", "Sprint after edit"]
             , ["reset", "Edit reset"], ["double", "Double edit"], ["turbo", "Build turbo"], ["dot", "Status dot"]] {
        t := Add("Text", "x20 y" y " w180 h28 +0x200 c" TH["text"], Tr(sw[2]))
        t.SetFont("s10", FONT)
        OnOff(sw[1], y, 204)
        y += 36
    }
    c := Add("Text", "x20 y" (y + 6) " w124 h34 +0x200 +0x100 Center Background" TH["accent"] " c" TH["accentText"], Tr("SAVE"))
    c.SetFont("s10 bold", FONT)
    c.OnEvent("Click", (*) => SaveSettings())
    Btn(152, y + 6, 128, 34, "FULL SETTINGS", (*) => SetCompact(false))

    buildPage := ""
    ctl["status"] := Add("Text", "x24 y672 w472 h0 cE5484D", "")
    ctl["cstatus"] := Add("Text", "x20 y" (y + 46) " w260 h0 cE5484D", "")
}

CloseAll() {
    if IsObject(sg) && DllCall("IsWindowVisible", "Ptr", sg.Hwnd) {
        try {
            sg.GetPos(&x, &y)
            IniWrite x, iniFile, "settings", "winX"
            IniWrite y, iniFile, "settings", "winY"
        }
        sg.Hide()
    }
    if IsObject(tm)
        tm.Hide()
    ToolTip(, , , 17)
}

; A button with two looks (on/off): two stacked labels, one shown at a time
MakePill(x, y, w, h, textOn, textOff, handler, fnt := "s10 bold") {
    opts := " +0x200 +0x100 Center"
    on  := Add("Text", "x" x " y" y " w" w " h" h opts " Background" TH["accent"] " c" TH["accentText"], Tr(textOn))
    off := Add("Text", "x" x " y" y " w" w " h" h opts " Background" TH["button"] " c" TH["dim"], Tr(textOff))
    on.SetFont(fnt, FONT)
    off.SetFont(fnt, FONT)
    on.OnEvent("Click", handler)
    off.OnEvent("Click", handler)
    pill := Map("on", on, "off", off, "page", buildPage, "isOn", false)
    allPills.Push(pill)
    return pill
}

PageVisible(pg) => (pg = "" || pg = curPage || (pg = "full" && curPage != "compact"))

SetPill(pill, isOn) {
    pill["isOn"] := isOn
    vis := PageVisible(pill["page"])
    pill["on"].Visible := vis && isOn
    pill["off"].Visible := vis && !isOn
}

ShowPage(name, *) {
    global curPage
    curPage := name
    for pg, list in pages
        for c in list
            c.Visible := PageVisible(pg)
    for p in allPills
        SetPill(p, p["isOn"])
    for n, p in tabPills
        SetPill(p, n = name)
    ToolTip(, , , 17)
}

SetCompact(on) {
    try IniWrite on ? 1 : 0, iniFile, "settings", "compact"
    ScrollTo(0)
    ShowPage(on ? "compact" : IniRead(iniFile, "settings", "lastPage", "macros"))
    if !pages.Has(curPage) || curPage = "compact" && !on
        ShowPage("macros")
    h := on ? CMP_H : ViewHeight()
    sg.Show("w" (on ? CMP_W : WIN_W) " h" h)
    ScrollSetup(on ? WIN_H : h)
}

; Copies the saved settings into the window's working values
LoadUI() {
    global ui
    ui := Map("keys", Map(), "color", profColor, "font", FONT_KEY, "lang", LANG)
    for s in SWITCHES
        ui[s[1]] := (cfg[s[2]] = 1)
    ui["enabled"] := enabled
    for c in CHOICES
        ui[c[1]] := StrLower(cfg[c[2]])
    ui["speed"] := speed, ui["sprintMode"] := sprintMode, ui["start"] := startMode, ui["dotPos"] := dotPos
    for kd in KEYDEFS
        ui["keys"][kd[1]] := cfg[kd[3]]
}

RefreshUI() {
    for n, p in pills
        SetPill(p, ui[n])
    for n, p in cpills
        SetPill(p, ui[n])
    for g, opts in groups
        if (g != "theme")
            for o, p in opts
                SetPill(p, ui[g] = o)
    for o, p in groups["theme"]
        SetPill(p, curTheme = o)
    for kd in KEYDEFS
        ShowKey(kd[1])
    for e in EDITS {
        ctl[e[1]].Value := cfg[e[2]]
        if ctl.Has(e[1] "Val")
            ctl[e[1] "Val"].Value := cfg[e[2]] " " (e[1] = "opacity" ? "%" : "ms")
    }
    ctl["profName"].Value := activeProfile
    ctl["cprof"].Value := activeProfile
    ctl["profName"].Opt("c" (ui["color"] = "000000" ? TH["text"] : ui["color"]))
    ShowColorPick()
    ctl["sub"].Value := "v" VERSION "  |  " activeProfile
    ctl["iniWhere"].Value := Tr(IsPortable() ? "Saved next to the app (portable)" : "Saved in AppData")
    ShowStatus("")
}

ShowColorPick() {
    for i, hex in SWATCHES
        ctl["colorSw"][i].Value := (hex = ui["color"]) ? "•" : ""
}

ShowKey(which) {
    v := ui["keys"][which]
    ctl["key_" which].Value := (v = "") ? Tr("(none)") : v
}

FlipUI(name, *) {
    ui[name] := !ui[name]
    if pills.Has(name)
        SetPill(pills[name], ui[name])
    if cpills.Has(name)
        SetPill(cpills[name], ui[name])
}

PickUI(group, value, *) {
    global FONT, FONT_KEY, LANG
    ui[group] := value
    for o, p in groups[group]
        SetPill(p, o = value)
    if (group = "font" && value != FONT_KEY) {                  ; font and language rebuild the window
        FONT_KEY := value, FONT := FontName(value)
        try IniWrite value, iniFile, "settings", "font"
        Rebuild()
    } else if (group = "lang" && value != LANG) {
        LANG := value
        try IniWrite value, iniFile, "settings", "lang"
        Rebuild()
    }
}

PickColor(hex, *) {
    ui["color"] := hex
    ShowColorPick()
    ctl["profName"].Opt("c" (hex = "000000" ? TH["text"] : hex))
    ctl["profName"].Redraw()
}

PickAccent(hex, *) {
    cfg["themeBg"] := TH["bg"], cfg["themeText"] := TH["text"], cfg["themeAccent"] := hex
    try {
        IniWrite TH["bg"], iniFile, "settings", "themeBg"
        IniWrite TH["text"], iniFile, "settings", "themeText"
        IniWrite hex, iniFile, "settings", "themeAccent"
    }
    ApplyTheme("custom")
}

; Clicking the title five times plays the 円 animation
TitleClick(*) {
    global titleClicks
    titleClicks++
    SetTimer ClearTitleClicks, -1500
    if (titleClicks >= 5) {
        titleClicks := 0
        EnAnimation()
    }
}

ClearTitleClicks() {
    global titleClicks := 0
}

; ---- Search ----
DoSearch(c, *) {
    q := Trim(c.Value)
    if (StrLen(q) < 2)
        return ShowStatus("")
    for e in SEARCH {
        if InStr(e[1], q) && e[2] != "full" && e[2] != "compact" {
            ShowPage(e[2])
            e[3].SetFont("underline")
            SetTimer () => e[3].SetFont("norm" (e[1] = StrUpper(e[1]) ? " s8 bold" : " s11")), -1500
            return ShowStatus("")
        }
    }
    ShowStatus(Tr("No setting matches") " '" q "'")
}

; ---- Tooltips: hover a setting to see what it does ----
OnMouseMove(wParam, lParam, msg, hwnd) {
    global lastTipHwnd
    if !IsObject(sg) || !DllCall("IsWindowVisible", "Ptr", sg.Hwnd)
        return
    MouseGetPos(, , &win, &c, 2)
    if (win != sg.Hwnd)
        return
    if (c = lastTipHwnd)
        return
    lastTipHwnd := c
    if TIPS.Has(c)
        ToolTip(TIPS[c], , , 17)
    else
        ToolTip(, , , 17)
}
OnMessage(0x200, OnMouseMove)

; ---- Scrolling, for screens shorter than the window ----
ScrollSetup(viewH) {
    global scrollMax
    scrollMax := Max(0, WIN_H - viewH)
    if (curPage = "compact")
        scrollMax := 0
    si := Buffer(28, 0)
    NumPut("UInt", 28, si, 0), NumPut("UInt", 0x17, si, 4)                 ; SIF_ALL
    NumPut("Int", 0, si, 8), NumPut("Int", scrollMax ? WIN_H - 1 : 0, si, 12)
    NumPut("UInt", scrollMax ? viewH : 0, si, 16), NumPut("Int", scrollPos, si, 20)
    DllCall("SetScrollInfo", "Ptr", sg.Hwnd, "Int", 1, "Ptr", si, "Int", 1)
    DllCall("ShowScrollBar", "Ptr", sg.Hwnd, "Int", 1, "Int", scrollMax > 0)
}

ScrollTo(newPos) {
    global scrollPos
    if !IsObject(sg)
        return
    newPos := Max(0, Min(scrollMax, newPos))
    if (newPos = scrollPos)
        return
    DllCall("ScrollWindow", "Ptr", sg.Hwnd, "Int", 0, "Int", scrollPos - newPos, "Ptr", 0, "Ptr", 0)
    scrollPos := newPos
    DllCall("SetScrollPos", "Ptr", sg.Hwnd, "Int", 1, "Int", newPos, "Int", 1)
}

OnVScroll(wParam, lParam, msg, hwnd) {
    if !IsObject(sg) || hwnd != sg.Hwnd || !scrollMax
        return
    code := wParam & 0xFFFF
    switch code {
        case 0: ScrollTo(scrollPos - 34)                                   ; line up
        case 1: ScrollTo(scrollPos + 34)                                   ; line down
        case 2: ScrollTo(scrollPos - 200)                                  ; page up
        case 3: ScrollTo(scrollPos + 200)                                  ; page down
        case 4, 5: ScrollTo((wParam >> 16) & 0xFFFF)                       ; dragging the thumb
    }
    return 0
}

OnWheel(wParam, lParam, msg, hwnd) {
    if !IsObject(sg) || !scrollMax || !WinActive("ahk_id " sg.Hwnd)
        return
    d := (wParam >> 16) & 0xFFFF
    d := d > 0x7FFF ? d - 0x10000 : d
    ScrollTo(scrollPos - d // 120 * 60)
    return 0
}
OnMessage(0x115, OnVScroll)
OnMessage(0x20A, OnWheel)

; ---- Keys ----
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
    shown.Value := Tr("press a key / button")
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
    held := ["edit", "select", "pick", "sprint", "forward", "resetkey", "wall", "floor", "stair", "roof", "turboHold", "hold"]
    if IsWheel(key) && HasValue(held, which)
        return Tr("The wheel can't be held, so it can't be the") " " Tr(KeyDef(which)[2]) " " Tr("key")
    if (key = "LButton")
        return Tr("Left click can't be used")
    return ""
}

; Checks the window's values; returns "" if they're fine
CheckUI() {
    seen := Map()
    for kd in KEYDEFS {
        v := ui["keys"][kd[1]]
        if (v = "") {
            if !kd[5]
                return Tr(kd[2]) " " Tr("needs a key")
            continue
        }
        if (KeyProblem(kd[1], v) != "")
            return KeyProblem(kd[1], v)
        if seen.Has(StrLower(v))
            return Tr(kd[2]) " " Tr("and") " " Tr(seen[StrLower(v)]) " " Tr("use the same key") " (" v ")"
        seen[StrLower(v)] := kd[2]
    }
    if ui["holdOn"] && ui["keys"]["hold"] = ""
        return Tr("Set a Hold-to-enable key on KEYS first")
    if ui["turbo"] && ui["buildMode"] = "hold" && ui["keys"]["turboHold"] = ""
        return Tr("Set a Turbo hold key on BUILD first")
    if (Trim(ctl["gameExe"].Value) = "")
        return Tr("Game program name is empty")
    return ""
}

Num(name, lo, hi, dflt) {
    v := Trim(ctl[name].Value)
    if !IsNumber(v)
        return dflt
    return Max(lo, Min(hi, Integer(v)))
}

; Writes the window's values: shared ones to [settings], profile ones to [profile NAME]
WriteUI(profileName) {
    sec := "profile " profileName
    nums := Map("customDelay", Num("delay", 0, 9999, 0), "customGap", Num("gap", 0, 9999, 0), "pickCps", Num("cps", 1, 300, 60)
              , "resetDelay", Num("resetDelay", 5, 200, 30), "doubleGap", Num("doubleGap", 20, 400, 80)
              , "buildCps", Num("buildCps", 2, 40, 15), "dotSize", Num("dotSize", 6, 40, 10), "opacity", Num("opacity", 40, 100, 100)
              , "gameExe", Trim(ctl["gameExe"].Value), "color", ui["color"])
    vals := Map()
    for s in SWITCHES
        vals[s[2]] := ui[s[1]] ? 1 : 0
    for c in CHOICES
        vals[c[2]] := ui[c[1]]
    for kd in KEYDEFS
        vals[kd[3]] := ui["keys"][kd[1]]
    for k, v in nums
        vals[k] := v
    for k, v in vals
        IniWrite v, iniFile, IsProfileKey(k) ? sec : "settings", k
}

SaveSettings() {
    why := CheckUI()
    if (why != "")
        return ShowStatus(why)
    try {
        WriteUI(activeProfile)
        SaveProfileList(profileList, activeProfile)
        if (curPage != "compact")
            IniWrite curPage, iniFile, "settings", "lastPage"
        IniWrite 1, iniFile, "settings", "reopenSettings"
        CloseAll()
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
    msg := Tr(msg)
    for n in ["status", "cstatus"] {
        ctl[n].Move(, , , msg = "" ? 0 : 18)
        ctl[n].Value := msg
    }
}

; ---- Reset to defaults ----
ResetDefaults(what) {
    global resetArmed
    if (resetArmed != what) {
        resetArmed := what
        SetTimer ClearResetArm, -3000
        return ShowStatus(what = "all" ? "Click RESET EVERYTHING again to start fresh" : "Click RESET THIS PROFILE again to reset " activeProfile)
    }
    resetArmed := ""
    if (what = "profile") {
        try IniDelete iniFile, "profile " activeProfile
        for k in PROFILE_KEYS
            try IniDelete iniFile, "settings", k              ; old pre-profile values would come back otherwise
        ActivateProfile(activeProfile, true)
    } else {
        try FileCopy iniFile, A_ScriptDir "\dragedit.backup.ini", 1
        try FileDelete iniFile
        if !SELFTEST
            Reload
    }
}

ClearResetArm() {
    global resetArmed := ""
}

; ---- Portable mode: settings next to the app, or in AppData ----
IsPortable() => (iniFile = PORTABLE_INI)

MoveSettingsFile() {
    why := CheckUI()
    if (why != "")
        return ShowStatus(why)
    WriteUI(activeProfile)
    SaveProfileList(profileList, activeProfile)
    dest := IsPortable() ? APPDATA_INI : PORTABLE_INI
    try {
        DirCreate RegExReplace(dest, "\\[^\\]+$")
        FileCopy iniFile, dest, 1
        FileDelete iniFile
        IniWrite 1, dest, "settings", "reopenSettings"
    } catch {
        return ShowStatus("Couldn't move the settings file")
    }
    if !SELFTEST
        Reload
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
        return ShowStatus("There's already a profile with that name")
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
        return ShowStatus("There's already a profile with that name")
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
        ShowStatus(Tr("Exported to") " " dest)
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

; Returns a Map of the code's values, or a message string if it's not valid.
; Codes from older versions miss the newest settings: those get the defaults.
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
    if !vals.Has("editKey") || !vals.Has("selectKey")
        return "That share code is missing its keys"
    for k in PROFILE_KEYS
        if !vals.Has(k)
            vals[k] := defaults[k]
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
;  Switching theme, font or language (rebuilds the window, keeps what you typed)
; ---------------------------------------------------------------------
ApplyTheme(name, *) {
    global curTheme, TH
    curTheme := name
    TH := ThemeColors(name)
    try IniWrite(name, iniFile, "settings", "theme")
    Rebuild()
}

Rebuild() {
    global sg, tm, scrollPos
    pend := Map()
    for e in EDITS
        pend[e[1]] := ctl[e[1]].Value
    pend["newName"] := ctl["newName"].Value
    x := 100, y := 100
    try sg.GetPos(&x, &y)
    sg.Destroy()
    sg := ""
    scrollPos := 0
    if IsObject(tm) {
        tm.Destroy()
        tm := ""
    }
    BuildSettings()
    RefreshUI()
    for k, v in pend {
        ctl[k].Value := v
        if ctl.Has(k "Val")
            ctl[k "Val"].Value := v " " (k = "opacity" ? "%" : "ms")
    }
    ShowPage(curPage)
    h := (curPage = "compact") ? CMP_H : ViewHeight()
    sg.Show("x" x " y" y " w" ((curPage = "compact") ? CMP_W : WIN_W) " h" h)
    ScrollSetup(h)
    try WinSetTransparent(Round(Num("opacity", 40, 100, 100) * 2.55), sg.Hwnd)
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
    tm.SetFont("s10 c" TH["text"], FONT)
    tm.OnEvent("Close", (*) => tm.Hide())
    tm.OnEvent("Escape", (*) => tm.Hide())
    TitleBarTheme(tm.Hwnd)

    t := tm.Add("Text", "x24 y16 w312 h28 c" TH["text"], "THEME MAKER")
    t.SetFont("s16 bold", FONT)
    t := tm.Add("Text", "x24 y48 w312 h34 c" TH["muted"], "Type 3 colours as hex (like 1A1A1A). Everything else is blended from them.")
    t.SetFont("s9", FONT)
    tm.Add("Text", "x24 y90 w312 h1 Background" TH["line"], "")

    rows := [["bg", "Background"], ["text", "Text"], ["accent", "Accent"]]
    y := 104
    for rw in rows {
        t := tm.Add("Text", "x24 y" y " w120 h28 +0x200 c" TH["text"], rw[2])
        t.SetFont("s10", FONT)
        tmCtl[rw[1]] := tm.Add("Edit", "x150 y" y " w100 h28 Limit6 Center Background" TH["field"] " c" TH["text"] " -E0x200", "")
        tmCtl[rw[1]].OnEvent("Change", UpdateSwatches)
        tmCtl["sw_" rw[1]] := tm.Add("Progress", "x260 y" y " w76 h28 -Smooth -Theme Range0-100 Background" TH["line"] " c" TH["text"], 100)
        y += 40
    }

    t := tm.Add("Text", "x24 y232 w312 h18 c" TH["muted"], "START FROM")
    t.SetFont("s8 bold", FONT)
    starts := [["black", "BLACK"], ["white", "WHITE"], ["graphite", "GRAPHITE"]]
    x := 24
    for s in starts {
        b := tm.Add("Text", "x" x " y254 w96 h30 +0x200 +0x100 Center Background" TH["button"] " c" TH["dim"], s[2])
        b.SetFont("s8 bold", FONT)
        b.OnEvent("Click", StartFrom.Bind(s[1]))
        x += 108
    }

    ap := tm.Add("Text", "x24 y304 w200 h38 +0x200 +0x100 Center Background" TH["accent"] " c" TH["accentText"], "APPLY THEME")
    ap.SetFont("s11 bold", FONT)
    ap.OnEvent("Click", ApplyCustom)
    cl := tm.Add("Text", "x232 y304 w104 h38 +0x200 +0x100 Center Background" TH["button"] " c" TH["dim"], "CLOSE")
    cl.SetFont("s11 bold", FONT)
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
    t.SetFont("s16 bold", FONT)
    t := logWin.Add("Text", "x24 y48 w372 h18 c" TH["muted"], "You're on v" VERSION)
    t.SetFont("s9", FONT)
    logWin.Add("Text", "x24 y72 w372 h1 Background" TH["line"], "")
    txt := ""
    for v in UPDATE_LOG {
        txt .= "v" v[1] "   (" v[2] ")`r`n"
        for line in v[3]
            txt .= "   -  " line "`r`n"
        txt .= "`r`n"
    }
    e := logWin.Add("Edit", "x24 y86 w372 h300 ReadOnly Multi VScroll -E0x200 Background" TH["field"] " c" TH["text"], RTrim(txt, "`r`n"))
    e.SetFont("s10", FONT)
    rn := logWin.Add("Text", "x24 y402 w182 h36 +0x200 +0x100 Center Background" TH["button"] " c" TH["dim"], "RELEASE NOTES")
    rn.SetFont("s10 bold", FONT)
    rn.OnEvent("Click", (*) => Run("https://github.com/yensobased1/yens-macros/releases"))
    ok := logWin.Add("Text", "x214 y402 w182 h36 +0x200 +0x100 Center Background" TH["accent"] " c" TH["accentText"], "GOT IT")
    ok.SetFont("s11 bold", FONT)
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
    if FIRST_RUN
        SetTimer ShowWelcome, -500
    if autoUpdate
        SetTimer () => CheckForUpdate(false), -3000
}

; Opens every tab of every window in every theme, font and language, then exits.
; Any error = fail (exit code 1).
RunSelfTest() {
    global dotEnabled, debugOverlay, FONT, FONT_KEY, LANG
    OnError(SelfTestFail)
    ToggleSettings()
    tabs := ["macros", "build", "keys", "hotkeys", "profiles", "look", "more"]
    for n in ["white", "graphite", "paper", "slate", "ember", "mint", "custom", "black"] {
        ApplyTheme(n)
        for pg in tabs
            ShowPage(pg)
    }
    for f in ["bahn", "consolas", "arial", "segoe"]
        PickUI("font", f)
    PickUI("lang", "ar")                                   ; Arabic, right-to-left
    for pg in tabs
        ShowPage(pg)
    if (Tr("MACROS") = "MACROS")
        throw Error("Arabic text didn't load")
    PickUI("lang", "en")
    SetCompact(true), SetCompact(false)
    ; scrolling on a short screen
    ScrollSetup(400)
    ScrollTo(120), OnVScroll(1, 0, 0x115, sg.Hwnd), OnVScroll(3, 0, 0x115, sg.Hwnd), ScrollTo(0)
    ScrollSetup(WIN_H)
    ; search, tooltips, swatches
    ctl["search"].Value := "pickup"
    DoSearch(ctl["search"])
    ctl["search"].Value := ""
    OnMouseMove(0, 0, 0x200, sg.Hwnd)
    PickColor("B8F5D0"), PickAccent("FF8F7A")
    OpenThemeMaker()
    StartFrom("white")
    UpdateSwatches()
    ShowUpdateLog()
    for n in ["drag", "pick", "sprint", "reset", "double", "turbo", "holdOn", "dot", "enabled", "lobby", "update", "debug"]
        FlipUI(n), FlipUI(n)
    PickUI("speed", "slow"), PickUI("sprintMode", "hold"), PickUI("start", "window"), PickUI("dotPos", "bl"), PickUI("buildMode", "hold")
    PickUI("buildMode", "always")
    RefreshUI()
    if (CheckUI() != "")
        throw Error("Default settings fail their own check: " CheckUI())
    ui["holdOn"] := true
    if (CheckUI() = "")
        throw Error("Hold to enable with no key was accepted")
    ui["holdOn"] := false
    ui["keys"]["wall"] := ui["keys"]["edit"]
    if !InStr(CheckUI(), "same key")
        throw Error("A build key clash wasn't caught")
    LoadUI()
    SaveSettings()                                         ; writes the ini, no restart in self-test
    ResetDefaults("profile")                               ; first click only asks for a second click
    ; share code round trip (and codes from older versions)
    vals := ParseShareCode(ShareCode())
    if !IsObject(vals)
        throw Error("Share code didn't read back: " vals)
    for k in PROFILE_KEYS
        if (vals[k] != cfg[k])
            throw Error("Share code changed " k)
    if !IsObject(ParseShareCode("YM1;name=Old;editKey=e;selectKey=h"))
        throw Error("An older share code was refused")
    if IsObject(ParseShareCode("hello"))
        throw Error("A bad share code was accepted")
    if (Dec(Enc("a;b=c%d")) != "a;b=c%d")
        throw Error("Share code escaping is broken")
    ; overlays, animation, welcome
    dotEnabled := true
    UpdateDot(true)
    debugOverlay := true
    Log("test"), ShowDebug()
    for w in ["drag", "pick", "sprint", "reset", "dot"]
        FlipMacro(w), FlipMacro(w)
    EnAnimation()
    ShowWelcome()
    WelcomePick("theme", "black")
    welcome.Destroy()
    CursorShowing(), InMatch(), HoldOK(), BuildActive(), Lum("123456"), Blend("000000", "FFFFFF", 0.5)
    if (KeyProblem("edit", "WheelDown") = "" || KeyProblem("trigger", "WheelDown") != "" || KeyProblem("wall", "WheelUp") = "")
        throw Error("KeyProblem gave the wrong answer")
    if (CleanName("  Zero/Build!! ") != "ZeroBuild")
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
