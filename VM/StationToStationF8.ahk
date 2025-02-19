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

    ; this is incredibly small/precise, and system events (sansha invasion, drifter, faction warfare, pirate invasion, etc, etc) can change ordering
    ; requires only autopilot route is visible
    ; requires that the ship inventory is closed
    RightClickNavigateToNextSystem()
    {
        Sleep 500
        MouseMove 70, 180
        Sleep 500
        Send, {RButton}
        Sleep 500
        MouseMove 120, 192
        Sleep 500
        Send, {LButton}
        Sleep 500
        Send, {F3} ; use mwd if available to speed up alignment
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

    Sleep 5000

    ; select the first warp to target from the autopilot 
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

        RightClickNavigateToNextSystem()
    }

    Sleep 15000

    ; this is our normal multi-character automated autopilot
    loop
    {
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
            Sleep 500
            MouseMove, 625, 720 ; jump dock on selected window
            Sleep 500
            Send, {LButton}
            Sleep 500
            Send, {F3}
            Sleep 500
        }

        Sleep 15000
    }
}
return
