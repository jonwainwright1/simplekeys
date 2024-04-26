#NoEnv  ; Recommended for performance and compatibility with future AutoHotkey releases.
; #Warn  ; Enable warnings to assist with detecting common errors.
SendMode Input  ; Recommended for new scripts due to its superior speed and reliability.
SetWorkingDir %A_ScriptDir%  ; Ensures a consistent starting directory.


F11::
loop
{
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

	; attempt to select the first mine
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
	
	GasWait = 3000

	; first train car
	MouseMove 270,332
	Sleep, 500
	Send, {LButton}
	Sleep, 200
	
	;scrap icon (first icon in stockpile)
	MouseMove 800,180
	Sleep, 500
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep GasWait 
	
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep GasWait 
	
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep GasWait 
	
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep GasWait 
	
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep GasWait 
	
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep GasWait 
	
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep GasWait 
	
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep GasWait 

	Random rand2, 1000, 3000
	Sleep rand2
	
	; exit the mine inventory
	Send {E}
	
	; attempt to select the mat fac
	Sleep GasWait
	Send {E}
	Sleep 500

	; first train car
	MouseMove 270,332
	Sleep, 500
	Send, {LButton}
	Sleep, 200
	

	;submit all icon (third option on mouse relative menu icon in stockpile)
	MouseMove 350, 377
	Send, {RButton}
	Sleep, 500
	MouseMove 360, 432
	Sleep, 750
	Send, {LButton}
	Sleep, 750
	
	; exit fac 
	
	Send {E}

	Sleep, 750

	;attempt to select the second mine

	Send {Shift Down}
	Sleep 100
	Send {E}
	Sleep 100
	Send {Shift Up}
	Sleep 500
	
	Sleep 500
	MouseMove 715,375
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 715,370
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 710,375
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 715,373
	Sleep 500
	Send {LButton}
	Sleep 1500

	; refuel mine
	MouseMove 745,290
	Sleep 500
	Send, {LButton}
	Sleep 500

	; first train car
	MouseMove 270,332
	Sleep, 500
	Send, {LButton}
	Sleep, 200
	
	;scrap icon (first icon in stockpile)
	MouseMove 800,180
	Sleep, 500
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep GasWait 
	
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep GasWait 
	
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep GasWait 
	
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep GasWait 
	
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep GasWait 
	
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep GasWait 
	
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep GasWait 
	
	Sleep, 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep GasWait 

	Random rand2, 1000, 3000
	Sleep rand2
	
	; exit the mine inventory
	Send {E}


	; attempt to select the mat fac
	Sleep GasWait
	Send {E}
	Sleep 500

	; first train car
	MouseMove 270,332
	Sleep, 500
	Send, {LButton}
	Sleep, 200
	

	;submit all icon (third option on mouse relative menu icon in stockpile)
	MouseMove 350, 377
	Send, {RButton}
	Sleep, 500
	MouseMove 360, 432
	Sleep, 750
	Send, {LButton}
	Sleep, 750
	
	; exit fac 
	
	Send {E}

	Sleep, 750
	
	; wait for harvestor to reload
	Random rand, 10000, 30000
	Sleep rand
}

F12::
Pause, Toggle