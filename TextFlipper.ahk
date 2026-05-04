#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent

; ── TextFlipper ────────────────────────────────────────────────────────────
; Flips selected text between Hebrew ↔ English keyboard layouts.
; Hotkey : Ctrl+T
; Tray   : Right-click the green "H" icon → "Flip Selected Text"
; ──────────────────────────────────────────────────────────────────────────

; ── Character maps ────────────────────────────────────────────────────────
;   EN  pos matches  HE  pos  (1-indexed, same order)
global EN_MAP := "qwertyuiop[]asdfghjkl;'zxcvbnm,./"
              . "QWERTYUIOP{}ASDFGHJKL:`"ZXCVBNM<>?"
              . "1234567890-="
global HE_MAP := "/'קראטוןםפ]["
              . "שדגכעיחלךף,זסבהנמצתץ."
              . "/'קראטוןםפ][שדגכעיחלךף,זסבהנמצתץ."
              . "1234567890-="

; ── Tray menu setup ───────────────────────────────────────────────────────
A_TrayMenu.Delete()                          ; clear defaults
A_TrayMenu.Add("Flip Selected Text", FlipFromTray)
A_TrayMenu.Add()                             ; separator
A_TrayMenu.Add("Exit TextFlipper", (*) => ExitApp())
A_TrayMenu.Default := "Flip Selected Text"
A_IconTip := "TextFlipper - Hebrew/English flipper"

TraySetIcon("shell32.dll", 23)               ; keyboard icon from shell32

; ── Hotkey: Ctrl+T ───────────────────────────────────────────────────────
^t:: FlipText()

; ── Tray handler ──────────────────────────────────────────────────────────
FlipFromTray(ItemName, ItemPos, MyMenu) => FlipText()

; ── Core logic ────────────────────────────────────────────────────────────
FlipText() {
    saved := ClipboardAll()          ; full clipboard backup (images etc.)
    A_Clipboard := ""

    Send("^c")
    if !ClipWait(1) {
        A_Clipboard := saved
        return
    }

    text := A_Clipboard
    if (text = "") {
        A_Clipboard := saved
        return
    }

    ; Auto-detect direction by content:
    ; If text contains Hebrew characters → flip HE→EN
    ; Otherwise → flip EN→HE
    isHebrew := false
    Loop Parse, text {
        code := Ord(A_LoopField)
        if (code >= 0x05D0 && code <= 0x05EA) {   ; Hebrew Unicode block
            isHebrew := true
            break
        }
    }

    ; Build flipped string
    result := ""
    Loop Parse, text {
        ch  := A_LoopField
        if (isHebrew) {
            ; Hebrew text selected → convert HE→EN
            pos := InStr(HE_MAP, ch, true)
            result .= pos ? SubStr(EN_MAP, pos, 1) : ch
        } else {
            ; English (gibberish) text selected → convert EN→HE
            pos := InStr(EN_MAP, ch, true)
            result .= pos ? SubStr(HE_MAP, pos, 1) : ch
        }
    }

    A_Clipboard := result
    Send("^v")

    Sleep(150)
    A_Clipboard := saved            ; restore original clipboard
}
