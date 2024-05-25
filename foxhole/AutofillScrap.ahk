#NoEnv  ; Recommended for performance and compatibility with future AutoHotkey releases.
; #Warn  ; Enable warnings to assist with detecting common errors.
SendMode Input  ; Recommended for new scripts due to its superior speed and reliability.
SetWorkingDir %A_ScriptDir%  ; Ensures a consistent starting directory.


F11::
loop
{
	Sleep, 500
	Send {E}

		GasWait = 1200

		; first train car
		MouseMove 270,327
		Sleep, 200
		Send, {LButton}
		Sleep, 200
		;gas icon (first icon in stockpile)
		MouseMove 800,175
		Sleep, 500
		Send, {Shift Down}
		Send, {LButton}
		Send, {Shift Up}
		Sleep GasWait 
	
		;second train car
		MouseMove 292,327
		Sleep, 200
		Send, {LButton}
		Sleep, 200
		;gas icon (first icon in stockpile)
		MouseMove 800,175
		Sleep, 500
		Send, {Shift Down}
		Send, {LButton}
		Send, {Shift Up}
		Sleep GasWait 

		;third train car
		MouseMove 316,327
		Sleep, 200
		Send, {LButton}
		Sleep, 200
		;gas icon (first icon in stockpile)
		MouseMove 800,175
		Sleep, 500
		Send, {Shift Down}
		Send, {LButton}
		Send, {Shift Up}
		Sleep GasWait 

		;fourth train car
		MouseMove 338, 327
		Sleep, 200
		Send, {LButton}
		Sleep, 200
		;gas icon (first icon in stockpile)
		MouseMove 800,175
		Sleep, 500
		Send, {Shift Down}
		Send, {LButton}
		Send, {Shift Up}
		Sleep GasWait 


		Random rand2, 4000, 10000
	    	Sleep rand2
	
	;leave liquid container inventory
	Send {E}

	; attempt to dismount, hit track switch
	Sleep 500
	Send {Shift Down}
	Sleep 100
	Send {E}
	Sleep 100
	Send {Shift Up}
	Sleep 500
	MouseMove 685,355
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 685,355
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 680,350
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 685,358
	Sleep 500
	Send {LButton}
	Sleep 1500

GasWait = 1200

		; first train car
		MouseMove 270,327
		Sleep, 200
		Send, {LButton}
		Sleep, 200
		;gas icon (first icon in stockpile)
		MouseMove 800,175
		Sleep, 500
		Send, {Shift Down}
		Send, {LButton}
		Send, {Shift Up}
		Sleep GasWait 
	
		;second train car
		MouseMove 292,327
		Sleep, 200
		Send, {LButton}
		Sleep, 200
		;gas icon (first icon in stockpile)
		MouseMove 800,175
		Sleep, 500
		Send, {Shift Down}
		Send, {LButton}
		Send, {Shift Up}
		Sleep GasWait 

		;third train car
		MouseMove 316,327
		Sleep, 200
		Send, {LButton}
		Sleep, 200
		;gas icon (first icon in stockpile)
		MouseMove 800,175
		Sleep, 500
		Send, {Shift Down}
		Send, {LButton}
		Send, {Shift Up}
		Sleep GasWait 

		;fourth train car
		MouseMove 338, 327
		Sleep, 200
		Send, {LButton}
		Sleep, 200
		;gas icon (first icon in stockpile)
		MouseMove 800,175
		Sleep, 500
		Send, {Shift Down}
		Send, {LButton}
		Send, {Shift Up}
		Sleep GasWait 


		Random rand2, 4000, 10000
	    	Sleep rand2
	
	; leave miner 2
	Send, {E}

}

F12::
Pause, Toggle