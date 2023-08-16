#NoEnv  ; Recommended for performance and compatibility with future AutoHotkey releases.
; #Warn  ; Enable warnings to assist with detecting common errors.
SendMode Input  ; Recommended for new scripts due to its superior speed and reliability.
SetWorkingDir %A_ScriptDir%  ; Ensures a consistent starting directory.


F9::
loop
{
	Send, {Shift Down}
	Send, {LButton}
	Send, {Shift Up}
	Random rand, 2500, 5000
	Sleep, rand
	Send, {LButton}
	Sleep 500
	;Send, {Q}
	;Sleep 500
	;Send, {LButton}
	Sleep 500
	Send, {Ctrl Down}
	Send, {LButton}
	Send, {Ctrl Up}
	Sleep 500
	Send, {LButton}
	Sleep 500
	Send, {F1}
	Sleep 500
	Send, {F2}
	;Random rand, 120000, 135000
	Random rand, 90000, 95000
	Sleep rand
}
return
F10::Pause,Toggle