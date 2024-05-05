#NoEnv  ; Recommended for performance and compatibility with future AutoHotkey releases.
; #Warn  ; Enable warnings to assist with detecting common errors.
SendMode Input  ; Recommended for new scripts due to its superior speed and reliability.
SetWorkingDir %A_ScriptDir%  ; Ensures a consistent starting directory.


F11::
loop
{
	Sleep, 2500
	; enter the stationary harvestor inventory
	;Send {E}
	Sleep, 500

	Random randHarv, 0, 100

	HarvY := 355

	if (randHarv < 33)
	{
		HarvY := 355
	}
	else if (randHarv > 33 and randHarv < 66)
	{
		HarvY := 365
	}
	else if (randHarv > 67)
	{
		HarvY := 375
	}
	else
	{
		HarvY := 365
	}

	; attempt to select the selected harv fac
	Send {Shift Down}
	Sleep 100
	Send {E}
	Sleep 100
	Send {Shift Up}
	Sleep 500
	
	Sleep 500
	MouseMove 715,HarvY
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 715,(HarvY-5)
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 710,HarvY
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 715,(HarvY-2)
	Sleep 500
	Send {LButton}
	Sleep 1500
	
	GasWait = 1200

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
	
	; exit the stationary harvestor inventory
	Send {E}
	
	; attempt to select the mat fac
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
	
	; wait for harvestor to reload
	Random rand, 4000, 8000
	Sleep rand
}

F12::
Pause, Toggle