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

    ; testing to see how viable this is.
    ; open corp window, go to bulletin, right click in bulletin to grab destination
    ; then close corp window
    GetDestinationFromCorpBulletin()
    {
        Sleep 500
        Send, {Ctrl Down}
        Sleep 500
        Send, {N}
        Sleep 500
        Send, {Ctrl Up}
        Sleep 5000 ; corp window can take a minute to load
        ; select 'bulletins'
        MouseMove 300, 230
        Sleep 500
        Send, {LButton}
        Sleep 1000
        ; this is the link line in bulletin #1
        ; MouseMove 518, 155
        ; this is the link line in bulletin #2
        MouseMove 518, 230
        Sleep 500
        Send, {RButton}
        Sleep 500
        ; set destination bulletin #1
        ; MouseMove 568, 205
        ; set destination bulletin #2
        MouseMove 568, 280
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

        GetDestinationFromCorpBulletin()
    }

    Sleep 1000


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
