#NoEnv  ; Recommended for performance and compatibility with future AutoHotkey releases.
; #Warn  ; Enable warnings to assist with detecting common errors.
SendMode Input  ; Recommended for new scripts due to its superior speed and reliability.
SetWorkingDir %A_ScriptDir%  ; Ensures a consistent starting directory.


F11::
loop
{
	InventoryStartX := 260
	InventoryStartY := 180

	InventorySpacing := 50 


	TrainStartX := 270
	TrainStartY := 327

	TrainSpacing := 20

	
	StockpileX := 800
	StockpileY := 175
	GasWait := 3000

	Send, {E}
	Sleep, 1200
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
	Send, {E}
	Sleep, 200
	;end load coal




	; travel to mines
	Sleep 500
	Send {S Down}
	Sleep 80000
	Send {S Up}
	Sleep 500


	; select the first mine
	Send {E}


	; refuel mine
	MouseMove 745,290
	Sleep 500
	Send, {LButton}
	Sleep 500

	loop 5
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

		Sleep GasWait
	}
	
	
	; exit mine
	Sleep 500
	Send {E}

	; attempt to select the second mine
	Send {Shift Down}
	Sleep 100
	Send {E}
	Sleep 100
	Send {Shift Up}
	Sleep 500
	
	Sleep 500
	MouseMove 715,385
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 715,380
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 710,385
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 715,383
	Sleep 500
	Send {LButton}
	Sleep 1500

	; refuel mine
	MouseMove 745,290
	Sleep 500
	Send, {LButton}
	Sleep 500

	loop 5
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

		Sleep GasWait
	}

	; exit mine
	Sleep 500
	Send {E}
	
	; train home
	Sleep 500
	Send {W Down}
	Sleep 120000
	Send {W Up}
	Sleep 500

	; select mat fac
	Sleep 200
	Send {E}
	Sleep 2000

	TrainIterator := 0
	loop 4 {
	; train car
		MouseMove (TrainStartX + (TrainSpacing * TrainIterator)), TrainStartY
		Sleep, 200
		Send, {LButton}
		Sleep, 200
		; submit all
		MouseMove 350, 377
		Send, {RButton}
		Sleep, 500
		MouseMove 360, 432
		Sleep, 750
		Send, {LButton}
		Sleep, 750
		TrainIterator := TrainIterator + 1
	}
	
	; exit fac 
	
	Send {E}

	Sleep, 750
	
	; wait for harvestor to reload
	Random rand, 600000, 700000
	Sleep rand
	; apparently Ui manip isn't enough to prevent idle removal
	Sleep 500
	Send {W}
	Sleep 200
	Sleep 500
	Send {W}
	Sleep 500
	Send {W}
	Sleep 200
	Sleep 500
	Send {S}
	Sleep 200
	Sleep 500
	Send {S}
	Sleep 500
	Send {S}
	Sleep 200
	; wait for harvestor to reload
	Random rand, 600000, 700000
	Sleep rand
}

F12::
Pause, Toggle