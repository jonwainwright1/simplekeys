#NoEnv

SendMode Input
SetWorkingDir %A_ScriptDir%

SetKeyDelay, 0, 50

CurrentIndex := 0
EstimatedLineSize = 24
    
; Core - F1
; Compression - F2

FileRead, CharacterFile, AllCharacters.txt
Characters := StrSplit(CharacterFile, ",")

FileRead, LinksFile, Links.txt
Links := StrSplit(LinksFile, ",")



F8::
{
    Undock()
    {
        Sleep 500
        MouseMove 1075, 315
        Sleep 500
        Send, {LButton}
        Sleep 500
    }
    for index, element in Characters
    {
        ;MsgBox Looking for %index%, window title %element%
        if WinExist(element)
        {
            WinActivate
        }
        else
        {
            MsgBox Window %element% not found.
            continue
        }

        Undock()
    }
}
return
