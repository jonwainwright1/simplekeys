#NoEnv  ; Recommended for performance and compatibility with future AutoHotkey releases.
; #Warn  ; Enable warnings to assist with detecting common errors.
SendMode Input  ; Recommended for new scripts due to its superior speed and reliability.
SetWorkingDir %A_ScriptDir%  ; Ensures a consistent starting directory.


F7::
loop
{
	Send, {LButton}
	Random rand, 15000, 25000
	Sleep, rand
}
return
F8::Pause,Toggle