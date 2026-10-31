#NoEnv

SendMode Input
SetWorkingDir %A_ScriptDir%

SetKeyDelay, 0, 50


;Characters := ["EVE - Exec Sca","EVE - Exec Yaw","EVE - Exec Cre","EVE - Exec Tal"]

FileRead, CharacterFile, AllCharacters.txt
Characters := StrSplit(CharacterFile, ",")

FileRead, LinksFile, Links.txt
Links := StrSplit(LinksFile, ",")

F7::

Sleep, 5000
loop
{
	TotalCycleTime = 60000
	CycleTimeVariance = 1.1
	FastSleep = 300
	LongSleep = 700
	ShortWait = 3000
	LongWait = 6000

	SleepAndUpdateTotalCycleTime(SleepTime, ByRef TotalCycleTime)
	{
		Sleep, SleepTime
		TotalCycleTime := TotalCycleTime - SleepTime
	}
	
	
	for index3, element3 in Characters
	{
		;MsgBox Looking for %index3%, window title %element3%
		if WinExist(element3)
		{
			WinActivate
		}
		else
		{
			MsgBox Window %element3% not found.
			continue
		}

				
		Sleep 1000
		
		MouseMove, 1270, 10 
		
		Sleep 1000

		Send, {LButton}

		Sleep 1000


	}
	
	Sleep 5000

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
		
		MouseMove, 1270, 10
		
		Sleep 1000

		Send, {LButton}

		Sleep 1000

	}
	;MsgBox Time until next cycle is %TotalCycleTime%
	TotalCycleTimeMax := TotalCycleTime * CycleTimeVariance
    Random rand, TotalCycleTime, TotalCycleTimeMax
    Sleep rand
}
return

F8::Pause,Toggle