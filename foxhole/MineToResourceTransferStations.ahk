#Requires AutoHotkey v1.1.33+
#NoEnv
#SingleInstance Force
SendMode Input
CoordMode, Mouse, Window

; Start with inventories closed and all three buildings in range.
; Shift+E menu order: transfer station 1, transfer station 2, mine.
; 1280x720 layout with deposit clicks shifted right for resource transfer stations.
; F11 starts the loop. F12 pauses or resumes. F10 exits.
#IfWinActive ahk_exe War-Win64-Shipping.exe
F11::
Loop
{
    OpenBuilding(3)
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

    Loop, 2
    {
        OpenBuilding(A_Index)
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
