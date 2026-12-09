#Requires AutoHotkey v1.1.33+
#NoEnv
#SingleInstance Force
SendMode Input
CoordMode, Mouse, Window

; Start with all inventories closed and all four buildings within interaction range.
; Shift+E coordinates follow HarvestorsToCoalProcessorsTravel.ahk at 1280x720.
BuildingX := 715
MenuRow1Y := 418
MenuRowSpacing := 15
MineRows := [2, 3, 4]
FacilityRow := 1
StockpileX := 800
StockpileY := 180
RefuelX := 735
RefuelY := 290
InventoryX := 275
InventoryY := 350
; Second context-menu option, relative to the inventory right-click.
SubmitAllOffsetX := 10
SubmitAllOffsetY := 43
PullWait := 3300
return

; F11 repeats the supply cycle. F12 pauses or resumes. F10 exits.
F11::
Loop
{
    for _, MineRow in MineRows
    {
        OpenBuilding(BuildingX, MenuRow1Y + (MineRow - 1) * MenuRowSpacing)

        MouseMove, %StockpileX%, %StockpileY%
        Sleep, 800
        Loop, 3
        {
            Send, +{LButton}
            Sleep, %PullWait%
        }

        Click, %RefuelX%, %RefuelY%
        Sleep, 800
        Send, {e}
        Sleep, 1050
    }

    OpenBuilding(BuildingX, MenuRow1Y + (FacilityRow - 1) * MenuRowSpacing)
    Click, %InventoryX%, %InventoryY%, Right
    Sleep, 1000
    SubmitAllX := InventoryX + SubmitAllOffsetX
    SubmitAllY := InventoryY + SubmitAllOffsetY
    Click, %SubmitAllX%, %SubmitAllY%
    Sleep, 1800
    Send, {e}
    Random, CycleWait, 90000, 120000
    Sleep, %CycleWait%
}
return

F12::Pause, Toggle
F10::
Send, {Shift up}
ExitApp
return

OpenBuilding(X, Y)
{
    Send, {Shift down}
    Sleep, 400
    Send, {e}
    Sleep, 400
    Send, {Shift up}
    Sleep, 1800
    Click, %X%, %Y%
    Sleep, 2500
}
