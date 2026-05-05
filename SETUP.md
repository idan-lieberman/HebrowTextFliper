# TextFlipper – New Machine Setup

## Prerequisites
- Windows 10/11
- AutoHotkey v2 — the installer script will download it automatically if missing.

## Steps

1. **Copy the folder** to any location on the new machine (e.g. `C:\Users\<you>\Tools\TextFlipper`).

2. **Run the installer** — open a PowerShell window and run:
   ```powershell
   PowerShell -ExecutionPolicy Bypass -File "C:\Users\<you>\Tools\TextFlipper\Install-TextFlipper.ps1"
   ```
   > Adjust the path if you placed the folder elsewhere.
   - If AutoHotkey v2 is not installed, the script will download and run the AHK installer for you. Follow the on-screen prompts.
   - The script copies `TextFlipper.ahk` to `%APPDATA%\TextFlipper\` and creates a startup shortcut so it launches automatically on login.
   - TextFlipper starts immediately — no reboot needed.

3. **Verify** — a keyboard icon should appear in the system tray. Right-click it to confirm **Flip Selected Text** is listed.

## Usage

| Action | How |
|--------|-----|
| Flip selected text | **Ctrl+T** |
| Flip via tray | Right-click the tray icon → **Flip Selected Text** |
| Quit | Right-click the tray icon → **Exit TextFlipper** |

Auto-detection: if the selected text contains Hebrew characters it converts **Hebrew → English**; otherwise **English → Hebrew**.

## Uninstall

1. Right-click the tray icon → **Exit TextFlipper**.
2. Delete `%APPDATA%\TextFlipper\`.
3. Delete the shortcut `%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\TextFlipper.lnk`.
