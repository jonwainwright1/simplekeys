#Requires AutoHotkey v1.1.33+
#NoEnv
#SingleInstance Force
SendMode Input
CoordMode, Mouse, Window

; Start with inventories closed and all four buildings in range.
; Shift+E menu order: mine, transfer station, mine, transfer station.
; Coordinates are window-relative for the 1280x720 layout.
; F11 starts the loop. F12 pauses or resumes. F10 exits.
#IfWinActive ahk_exe War-Win64-Shipping.exe
F11::
Loop
{
    for _, MineRow in [1, 3]
    {
        OpenBuilding(MineRow)
        MouseMove, 800, 180
        Sleep, 800
        Loop, 4
        {
            Send, +{LButton}
            Sleep, 3300
        }

        Click, 735, 290  ; Refuel
        Sleep, 800
        CloseBuilding()

        OpenBuilding(MineRow + 1)
        Click, 375, 350, Right
        Sleep, 1000
        Click, 385, 410  ; Submit All (third menu option)
        Sleep, 1800
        CloseBuilding()
    }
}
return
#IfWinActive

F12::Pause, Toggle
F10::
Send, {e up}{Shift up}
ExitApp
return

OpenBuilding(Row)
{
    Y := 418 + (Row - 1) * 15
    Send, {Shift down}
    Sleep, 400
    SendEvent, {e down}
    Sleep, 100
    SendEvent, {e up}
    Sleep, 300
    Send, {Shift up}
    Sleep, 1800
    Click, 715, %Y%
    Sleep, 2500
}

CloseBuilding()
{
    Send, {e}
    Sleep, 1500
}
