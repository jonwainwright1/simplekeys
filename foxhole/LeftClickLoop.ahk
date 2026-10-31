#NoEnv  ; Recommended for performance and compatibility with future AutoHotkey releases.
; #Warn  ; Enable warnings to assist with detecting common errors.
SendMode Input  ; Recommended for new scripts due to its superior speed and reliability.
SetWorkingDir %A_ScriptDir%  ; Ensures a consistent starting directory.


F7::
loop
{
	;Send, {Shift Down}
	Send, {LButton}
	;Send, {Shift Up}
	Sleep, 400 ; Delay in milliseconds
}
return
F8::Pause,Toggle