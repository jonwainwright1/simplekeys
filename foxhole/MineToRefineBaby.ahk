#NoEnv  ; Recommended for performance and compatibility with future AutoHotkey releases.
; #Warn  ; Enable warnings to assist with detecting common errors.
SendMode Input  ; Recommended for new scripts due to its superior speed and reliability.
SetWorkingDir %A_ScriptDir%  ; Ensures a consistent starting directory.


F11::

Sleep, 5000

loop
{
	;TimeToRefinery := 240000
	TimeToRefinery := 285000

	TimeToHome := 360000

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

	GasWait := 3000

	;select the mine
	Send {E}
	Sleep, 1000


	; refuel mine
	MouseMove 745,290
	Sleep 500
	Send, {LButton}
	Sleep 500


	;load coal

	Send, {Shift Down}
	Sleep, 200
	MouseMove InventoryStartX, InventoryStartY
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove InventoryStartX, (InventoryStartY + (InventorySpacing * 1))
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove InventoryStartX, (InventoryStartY + (InventorySpacing * 2))
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove (InventoryStartX + (InventorySpacing * 1)), InventoryStartY
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove (InventoryStartX + (InventorySpacing * 1)), (InventoryStartY + (InventorySpacing * 1))
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove (InventoryStartX + (InventorySpacing * 1)),  (InventoryStartY + (InventorySpacing * 2))
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove (InventoryStartX + (InventorySpacing * 2)), InventoryStartY
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove (InventoryStartX + (InventorySpacing * 2)), (InventoryStartY + (InventorySpacing * 1))
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove (InventoryStartX + (InventorySpacing * 2)),  (InventoryStartY + (InventorySpacing * 2))
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove (InventoryStartX + (InventorySpacing * 3)), InventoryStartY
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove (InventoryStartX + (InventorySpacing * 3)), (InventoryStartY + (InventorySpacing * 1))
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove (InventoryStartX + (InventorySpacing * 3)),  (InventoryStartY + (InventorySpacing * 2))
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove (InventoryStartX + (InventorySpacing * 4)), InventoryStartY
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove (InventoryStartX + (InventorySpacing * 4)), (InventoryStartY + (InventorySpacing * 1))
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove (InventoryStartX + (InventorySpacing * 4)),  (InventoryStartY + (InventorySpacing * 2))
	Sleep, 200
	Send, {LButton}
	Sleep, 1000
	Send, {Shift Up}
	Sleep, 200

	;end load coal


	loop 20
	{
		; first train car
		MouseMove (TrainStartX + (TrainSpacing * 0)), TrainStartY
		Sleep, 200
		Send, {LButton}
		Sleep, 200
		;gas icon (first icon in stockpile)
		MouseMove StockpileX, StockpileY
		Sleep, 200
		Send, {Shift Down}
		Send, {LButton}
		Send, {Shift Up}
		Sleep GasWait 
	
		;second train car
		MouseMove (TrainStartX + (TrainSpacing * 1)), TrainStartY
		Sleep, 200
		Send, {LButton}
		Sleep, 200
		;gas icon (first icon in stockpile)
		MouseMove StockpileX, StockpileY
		Sleep, 200
		Send, {Shift Down}
		Send, {LButton}
		Send, {Shift Up}
		Sleep GasWait 

		;third train car
		MouseMove (TrainStartX + (TrainSpacing * 2)), TrainStartY
		Sleep, 200
		Send, {LButton}
		Sleep, 200
		;gas icon (first icon in stockpile)
		MouseMove StockpileX, StockpileY
		Sleep, 200
		Send, {Shift Down}
		Send, {LButton}
		Send, {Shift Up}
		Sleep GasWait 

		;fourth train car
		MouseMove (TrainStartX + (TrainSpacing * 3)), TrainStartY
		Sleep, 200
		Send, {LButton}
		Sleep, 200
		;gas icon (first icon in stockpile)
		MouseMove StockpileX, StockpileY
		Sleep, 200
		Send, {Shift Down}
		Send, {LButton}
		Send, {Shift Up}
		Sleep GasWait 


		Random rand2, 50000, 75000
	    	Sleep rand2
	}

	Sleep 500
	Send {E}
	Sleep 500

	; 240 seconds of training, try to switch maps
	Send {W Down}
	Sleep, TimeToRefinery
	Send {W Up}
	Sleep 200

	;select the refinery
	Send {E}
	Sleep, 1000

	; first train car
	MouseMove (TrainStartX + (TrainSpacing * 1)), TrainStartY
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	;set queues icon (first icon in stockpile)
	MouseMove RefineryRecipeX, RefineryEmatsY
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep 500
	MouseMove RefineryRecipeX, RefineryBmatsY 
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep 500
	MouseMove RefineryRecipeX, RefineryDieselY 
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep 500
	
	;second train car
	MouseMove (TrainStartX + (TrainSpacing * 2)), TrainStartY
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	;set queues icon (first icon in stockpile)
	MouseMove RefineryRecipeX, RefineryEmatsY
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep 500
	MouseMove RefineryRecipeX, RefineryBmatsY 
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep 500
	MouseMove RefineryRecipeX, RefineryDieselY 
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep 500

	;third train car
	MouseMove (TrainStartX + (TrainSpacing * 3)), TrainStartY
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	;set queues icon (first icon in stockpile)
	MouseMove RefineryRecipeX, RefineryEmatsY
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep 500
	MouseMove RefineryRecipeX, RefineryBmatsY 
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep 500
	MouseMove RefineryRecipeX, RefineryDieselY 
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep 500

	;fourth train car
	MouseMove (TrainStartX + (TrainSpacing * 4)), TrainStartY
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	;set queues icon (first icon in stockpile)
	MouseMove RefineryRecipeX, RefineryEmatsY
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep 500
	MouseMove RefineryRecipeX, RefineryBmatsY 
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep 500
	MouseMove RefineryRecipeX, RefineryDieselY 
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep 500

	; leave refinery
	Send {E}

	; 360 seconds of training back to mine to repeat
	Send {S Down}
	Sleep, TimeToHome
	Send {S Up}
	Sleep 200
}

F12::
Pause, Toggle