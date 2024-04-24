#NoEnv  ; Recommended for performance and compatibility with future AutoHotkey releases.
; #Warn  ; Enable warnings to assist with detecting common errors.
SendMode Input  ; Recommended for new scripts due to its superior speed and reliability.
SetWorkingDir %A_ScriptDir%  ; Ensures a consistent starting directory.


F11::
loop
{
	Sleep, 500
	Send {E}
	Sleep, 500
	loop 20
	{
		GasWait = 1200

		; first train car
		MouseMove 350,327
		Sleep, 200
		Send, {LButton}
		Sleep, 200
		;gas icon (first icon in stockpile)
		MouseMove 600,200
		Sleep, 200
		Send, {Shift Down}
		Send, {LButton}
		Send, {Shift Up}
		Sleep GasWait 
	
		;second train car
		MouseMove 372,327
		Sleep, 200
		Send, {LButton}
		Sleep, 200
		;gas icon (first icon in stockpile)
		MouseMove 600,200
		Sleep, 200
		Send, {Shift Down}
		Send, {LButton}
		Send, {Shift Up}
		Sleep GasWait 

		;third train car
		MouseMove 396,327
		Sleep, 200
		Send, {LButton}
		Sleep, 200
		;gas icon (first icon in stockpile)
		MouseMove 600,200
		Sleep, 200
		Send, {Shift Down}
		Send, {LButton}
		Send, {Shift Up}
		Sleep GasWait 

		;fourth train car
		MouseMove 418, 327
		Sleep, 200
		Send, {LButton}
		Sleep, 200
		;gas icon (first icon in stockpile)
		MouseMove 600,200
		Sleep, 200
		Send, {Shift Down}
		Send, {LButton}
		Send, {Shift Up}
		Sleep GasWait 


		Random rand2, 1000, 3000
	    	Sleep rand2
	}
	
	;leave liquid container inventory
	Send {E}

	; attempt to dismount, hit track switch
	Sleep, 1500
	Send {Q}
	Sleep 500
	Send {Shift Down}
	Sleep 100
	Send {E}
	Sleep 100
	Send {Shift Up}
	Sleep 500
	MouseMove 685,365
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 685,370
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 680,365
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 685,373
	Sleep 500
	Send {LButton}
	Sleep 1500

	;remount
	Send {Q}
	Sleep 500
	
	; 75 seconds of training, try to switch maps
	Send {S Down}
	Sleep, 75000
	Send {S Up}
	Sleep 200
	Send {E}
	
	; 2 minutes map transitions as a buffer
	Sleep 120000

	; 75 seconds of training
	Send {S Down}
	Sleep, 75000
	Send {S Up}
	Sleep, 500
	
	;attempt to select the next liquid container
	Send {E}
	Sleep, 1000
	;load coal

	Send, {Shift Down}
	Sleep, 200
	MouseMove 340, 160
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove 340, 210
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove 340, 260
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove 390, 160
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove 390, 210
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove 390, 260
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove 440, 160
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove 440, 210
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove 440, 260
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove 490, 160
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove 490, 210
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove 490, 260
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove 540, 160
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove 540, 210
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	MouseMove 540, 260
	Sleep, 200
	Send, {LButton}
	Sleep, 1000
	Send, {Shift Up}
	Sleep, 200

	;end load coal

	GasWait = 1000

	; first train car
	MouseMove 350,327
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	;submit all icon (second option on mouse relative menu icon in stockpile)
	MouseMove 350, 377
	Send, {RButton}
	Sleep, 500
	MouseMove 360, 420
	Sleep, 750
	Send, {LButton}
	Sleep, 750
	
	;second train car
	MouseMove 372,327
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	;submit all icon (second option on mouse relative menu icon in stockpile)
	MouseMove 350, 377
	Send, {RButton}
	Sleep, 500
	MouseMove 360, 420
	Sleep, 750
	Send, {LButton}
	Sleep, 750

	;third train car
	MouseMove 396,327
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	;submit all icon (second option on mouse relative menu icon in stockpile)
	MouseMove 350, 377
	Send, {RButton}
	Sleep, 500
	MouseMove 360, 420
	Sleep, 750
	Send, {LButton}
	Sleep, 750

	;fourth train car
	MouseMove 418, 327
	Sleep, 200
	Send, {LButton}
	Sleep, 200
	;submit all icon (second option on mouse relative menu icon in stockpile)
	MouseMove 350, 377
	Send, {RButton}
	Sleep, 500
	MouseMove 360, 420
	Sleep, 750
	Send, {LButton}
	Sleep, 750


	Random rand3, 1000, 2000
    	Sleep rand3
	; leave liquid container UI
	Send {E}

	

	;attempt to dismount, hit track switch
	Sleep, 1500
	Send {Q}
	Sleep 500
	Send {Shift Down}
	Sleep 100
	Send {E}
	Sleep 100
	Send {Shift Up}
	Sleep 500
	MouseMove 685,365
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 685,370
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 680,365
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 685,373
	Sleep 500
	Send {LButton}
	Sleep 1500

	;remount
	Send {Q}
	Sleep 500

	; 75 seconds of training, try to switch maps
	Send {S Down}
	Sleep, 75000
	Send {S Up}
	Sleep 200
	Send {E}
	
	; 2 minutes map transitions as a buffer
	Sleep 120000

	; 75 seconds of training
	Send {S Down}
	Sleep, 75000
	Send {S Up}

	;Send {S Down}
	;Sleep, 90000
	;Send {S Up}
	;Sleep, 200
	;Send {E}
}

F12::
Pause, Toggle