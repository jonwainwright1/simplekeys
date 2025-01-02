#NoEnv

SendMode Input
SetWorkingDir %A_ScriptDir%

SetKeyDelay, 0, 50

CurrentIndex := 0
EstimatedLineSize = 24
    
; Core - F1
; Compression - F2

FileRead, CharacterFile, Characters.txt
Characters := StrSplit(CharacterFile, ",")

FileRead, LinksFile, Links.txt
Links := StrSplit(LinksFile, ",")



F7::
{
    WarpToStation()
    {
        ; here we need to select the station tab
        Sleep 500
        MouseMove 970, 75
        Sleep 300
        Send, {LButton}
        Sleep 3000

        ; move warp to the station
        MouseMove 950, 138
        Sleep 500
        Send, {RButton}
        Sleep 500
        MouseMove 1050, 210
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

        WarpToStation()
    }
}
return
