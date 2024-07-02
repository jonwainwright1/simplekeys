#NoEnv  ; Recommended for performance and compatibility with future AutoHotkey releases.
; #Warn  ; Enable warnings to assist with detecting common errors.
SendMode Input  ; Recommended for new scripts due to its superior speed and reliability.
SetWorkingDir %A_ScriptDir%  ; Ensures a consistent starting directory.


F11::

	Iterator := 0
	YVariance := 15
loop
{
	; TimeToRefinery := 240000
	TimeToRefinery := 5000
	TimeToHome := 27000

	InventoryStartX := 260
	InventoryStartY := 180

	InventorySpacing := 50 


	TrainStartX := 270
	TrainStartY := 327

	TrainSpacing := 20

	
	StockpileX := 800
	StockpileY := 175


	RefineryRecipeX := 530

	RefineryEmatsY := 275
	RefineryBmatsY := 175
	RefineryDieselY := 225

	GasWait := 1000

	; move forward
	Sleep 200
	Send, {W Down}
	Sleep 5000
	Send, {W Up}
	Sleep 200

	; attempt to select the second dropdown
	Send {Shift Down}
	Sleep 100
	Send {E}
	Sleep 100
	Send {Shift Up}
	Sleep 500
	MouseMove 715,370
	Sleep 500
	Send {LButton}
	Sleep 500

	; keep train loaded
	MouseMove StockpileX, StockpileY
	Sleep 500
	Send {LButton}
	Sleep 500


	; first train car
	MouseMove (TrainStartX + (TrainSpacing * 0)), TrainStartY
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	;gas icon (first icon in stockpile)
	MouseMove StockpileX, StockpileY
	loop 9 {
		Sleep, 200
		Send, {Shift Down}
		Send, {LButton}
		Send, {Shift Up}
		Sleep GasWait 
	}
	
	Sleep 500

	Send {E}

	Sleep 500


	; back up a bit
	Send {S Down}
	Sleep, 5000
	Send {S Up}
	Sleep 200


	; attempt to select one of three possible coal liquifiers

	CurrentLiquifierY := (355 + (Iterator*YVariance))
	Iterator := Iterator + 1
	if (Iterator > 2)
	{
		Iterator := 0
	}	

	Sleep 200
	; attempt to select the first dropdown
	Send {Shift Down}
	Sleep 100
	Send {E}
	Sleep 100
	Send {Shift Up}
	Sleep 500
	MouseMove 715,CurrentLiquifierY
	Sleep 500
	Send {LButton}
	Sleep 500

	; first train car
	MouseMove (TrainStartX - (TrainSpacing * 1)), TrainStartY
	Sleep, 200
	Send, {LButton}
	Sleep, 200


	;sumbit all
	MouseMove 325, 377
	Send, {RButton}
	Sleep, 500
	MouseMove 335, 432
	Sleep, 750
	Send, {LButton}
	Sleep, 750

	; close inv
	Send {E}

	; wait two minutes-ish
	Sleep, 110000
	

}

F12::
Pause, Toggle