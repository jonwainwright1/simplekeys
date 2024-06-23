#NoEnv  ; Recommended for performance and compatibility with future AutoHotkey releases.
; #Warn  ; Enable warnings to assist with detecting common errors.
SendMode Input  ; Recommended for new scripts due to its superior speed and reliability.
SetWorkingDir %A_ScriptDir%  ; Ensures a consistent starting directory.


F11::
loop
{
	; apparently Ui manip isn't enough to prevent idle removal
	Sleep 500
	Send {W Down}
	Sleep 200
	Send {W Up}
	Sleep 500
	Send {S Down}
	Sleep 200
	Send {S Up}
	Sleep 500
	Sleep 500
	Send {W Down}
	Sleep 200
	Send {W Up}
	Sleep 500
	Send {S Down}
	Sleep 200
	Send {S Up}
	Sleep 500

	; attempt to select the fourth dropdown
	Send {Shift Down}
	Sleep 100
	Send {E}
	Sleep 100
	Send {Shift Up}
	Sleep 500
	
	Sleep 500
	MouseMove 715,390
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 715,385
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 710,390
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 715,388
	Sleep 500
	Send {LButton}
	Sleep 1500


	loop 40 {
	Sleep 200
	MouseMove 825, 180
	Sleep 200
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Sleep 10000
	
	}
	
	; exit the mine inventory
	Send {E}
	
	; attempt to select the third dropdown
	Send {Shift Down}
	Sleep 100
	Send {E}
	Sleep 100
	Send {Shift Up}
	Sleep 500
	
	Sleep 500
	MouseMove 715,(390-15)
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 715,(385-15)
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 710,(390-15)
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 715,(388-15)
	Sleep 500
	Send {LButton}
	Sleep 1500

	;submit all icon (third option on mouse relative menu icon in stockpile)
	;MouseMove 350, 377
	;MouseMove 310, 357
	MouseMove 275, 350
	Send, {RButton}
	Sleep, 500
	;MouseMove 360, 432
	;MouseMove 320, 412
	MouseMove 285, 410
	Sleep, 1000
	Send, {LButton}
	Sleep, 1500
	
	; exit fac 
	
	Send {E}

	; wait for harvestor to reload
	Random rand, 2000, 4000
	Sleep rand
}

F12::
Pause, Toggle