#NoEnv

SendMode Input
SetWorkingDir %A_ScriptDir%

SetKeyDelay, 0, 50


;Characters := ["EVE - Exec Sca","EVE - Exec Yaw","EVE - Exec Cre","EVE - Exec Tal"]

FileRead, CharacterFile, AllCharacters.txt
Characters := StrSplit(CharacterFile, ",")

FileRead, LinksFile, Links.txt
Links := StrSplit(LinksFile, ",")

F5::

    ;MsgBox Looking for %index3%, window title %element3%
    if WinExist("EVE Launcher")
    {
        WinActivate
    }
    else
    {
        MsgBox Window "EVE Launcher" not found.
    }

            
    Sleep 10000
    
    MouseMove, 775, 690 
    
    Sleep 3000

    Send, {LButton}

    Sleep 60000

    for link_index3, link_element3 in Links
	{
		;MsgBox Looking for %link_index3%, window title %link_element3%
		if WinExist(link_element3)
		{
			WinActivate
		}
		else
		{
			MsgBox Window %link_element3% not found.
			continue
		}

		Sleep 1000
		
		MouseMove, 320, 625
		
		Sleep 1000

		Send, {LButton}

		Sleep 1000

        Sleep 3000

        Send, {Control Down}

        Sleep 1000

        Send, {A}

        Sleep 1000

        Send, {Control Up}

        Sleep 3000

        Send, {RButton}

        Sleep 1000

        MouseMove, 400, 625

        Sleep 3000

        Send, {LButton}

        Sleep 10000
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

        Sleep 1000

        MouseMove 500, 500

        Sleep 3000

        Send, {LButton}

        Sleep 3000

    }

    ExitApp



return

F6::Pause,Toggle

