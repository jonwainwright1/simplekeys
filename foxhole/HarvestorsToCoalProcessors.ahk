#Requires AutoHotkey v1.1.33+
#NoEnv
#SingleInstance Force
SendMode Input
CoordMode, Mouse, Window

; Start seated in the small train at the harvesters with all inventories closed.
; Check these window-relative positions against your layout before starting.
; Shift+E at 1280x720: X is 55.86% across. Rows 1-3 are 58.06%, 60.14%, and 62.22% down.
BuildingX := 715
HarvesterRows := [418, 433, 448]
ProcessorRows := [430, 445]
TrainStartX := 270
; The coal processor interface shifts the car tabs one slot to the left.
UnloadTrainStartX := 250
TrainY := 327
TrainSpacing := 20
StockpileX := 800
StockpileY := 175
CarInventoryX := 350
CarInventoryY := 377
SubmitAllX := 360
SubmitAllY := 432

PullDelay := 3000
OutboundTime := 60000
ReturnTime := 60000
CycleDelay := 90000
return

F11::
ProcessorIndex := 1
Loop
{
    ; Each harvester feeds the corresponding car from left to right.
    for CarIndex, HarvesterY in HarvesterRows
    {
        OpenBuilding(BuildingX, HarvesterY)

        ; Top up the engine from the first stockpile slot before selecting the car.
        MouseMove, %StockpileX%, %StockpileY%
        Sleep, 800
        Click
        Sleep, 800

        SelectCar(CarIndex, TrainStartX, TrainY, TrainSpacing)
        MouseMove, %StockpileX%, %StockpileY%
        Sleep, 800
        Loop, 9
        {
            Send, +{LButton}
            Sleep, %PullDelay%
        }
        CloseBuilding()
    }

    Drive("w", OutboundTime)

    ; Unload all three cars at one processor per trip.
    OpenBuilding(BuildingX, ProcessorRows[ProcessorIndex])
    Loop, 3
    {
        SelectCar(A_Index, UnloadTrainStartX, TrainY, TrainSpacing)
        Click, %CarInventoryX%, %CarInventoryY%, Right
        Sleep, 1000
        Click, %SubmitAllX%, %SubmitAllY%
        Sleep, 1800
    }
    CloseBuilding()

    Drive("s", ReturnTime)
    ProcessorIndex := 3 - ProcessorIndex
    Sleep, %CycleDelay%
}
return

F10::
Send, {w up}{s up}{Shift up}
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

CloseBuilding()
{
    Send, {e}
    Sleep, 1500
}

SelectCar(Index, StartX, Y, Spacing)
{
    X := StartX + (Index - 1) * Spacing
    Click, %X%, %Y%
    Sleep, 1000
}

Drive(Key, Duration)
{
    Send, {%Key% down}
    Sleep, %Duration%
    Send, {%Key% up}
    Sleep, 1500
}
