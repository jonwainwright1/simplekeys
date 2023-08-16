#NoEnv  ; Recommended for performance and compatibility with future AutoHotkey releases.
; #Warn  ; Enable warnings to assist with detecting common errors.
SendMode Input  ; Recommended for new scripts due to its superior speed and reliability.
SetWorkingDir %A_ScriptDir%  ; Ensures a consistent starting directory.


F7::
loop
{
	Send, {F4}
	Sleep 1000
	Send, {F3}
	Random rand, 900000, 1000000
	Sleep, rand
}
return
F8::Pause,Toggle