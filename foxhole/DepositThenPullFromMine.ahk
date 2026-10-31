#NoEnv
#SingleInstance Force
SendMode Input
SetWorkingDir %A_ScriptDir%
CoordMode, Mouse, Window

; AutoHotkey v1. Start with all inventories closed and both buildings in reach.
; Coordinates follow AutoLoadRelicFromMines.ahk; adjust for your UI/resolution.
; F11 starts repeating, F12 pauses/resumes, F10 exits immediately.
InventoryX := 275
InventoryY := 350
SubmitAllX := 285
SubmitAllY := 410
MineSelectX := 715
MineSelectY := 430
StockpileX := 800
StockpileY := 180
RefillX := 735
RefillY := 290
PullCount := 4
PullWait := 3300
CycleWait := 300000
WiggleTime := 200
return

F11::
Loop
{
    ; Wiggle forward and back before opening either inventory.
    Send, {w down}
    Sleep, %WiggleTime%
    Send, {w up}
    Sleep, 800
    Send, {s down}
    Sleep, %WiggleTime%
    Send, {s up}
    Sleep, 800

    ; Shift+E opens the nearby-building selector; select the mine.
    Send, {Shift down}
    Sleep, 400
    Send, {e}
    Sleep, 400
    Send, {Shift up}
    Sleep, 1300
    MouseMove, %MineSelectX%, %MineSelectY%
    Click
    Sleep, 1800

    ; Pull stacks from the first stockpile slot.
    MouseMove, %StockpileX%, %StockpileY%
    Sleep, 800
    Loop, %PullCount%
    {
        Send, {Shift down}
        Click
        Send, {Shift up}
        Sleep, %PullWait%
    }

    ; Refill the mine after pulling, using the existing macros' refuel button.
    MouseMove, %RefillX%, %RefillY%
    Sleep, 800
    Click
    Sleep, 800

    ; Leave the mine, then open the matfac with E.
    Send, {e}
    Sleep, 1050
    Send, {e}
    Sleep, 1500

    ; Deposit all materials using Submit All, then leave the matfac.
    MouseMove, %InventoryX%, %InventoryY%
    Click, Right
    Sleep, 800
    MouseMove, %SubmitAllX%, %SubmitAllY%
    Sleep, 1050
    Click
    Sleep, 1800
    Send, {e}

    ; Wait five minutes before starting the next cycle.
    Sleep, %CycleWait%
}
return

F12::
; Release movement/modifier keys before pausing during a wiggle or pull.
Send, {w up}{s up}{Shift up}
Pause, Toggle
return

F10::
Send, {w up}{s up}{Shift up}
ExitApp
return
