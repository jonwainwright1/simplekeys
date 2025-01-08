#NoEnv

SendMode Input
SetWorkingDir %A_ScriptDir%

SetKeyDelay, 0, 50


;Characters := ["EVE - Exec Sca","EVE - Exec Yaw","EVE - Exec Cre","EVE - Exec Tal"]

FileRead, CharacterFile, AllCharacters.txt
Characters := StrSplit(CharacterFile, ",")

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


		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
		
		MouseMove, 625, 720 ; Next destination warp Location (find this?)
		
		
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		
		Send, {LButton}
		
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)

		Send, {F3}

		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		
		Send, {LButton}
		
		SleepAndUpdateTotalCycleTime(ShortWait, TotalCycleTime)

		Send, {F3}

		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		
		
	}
	;MsgBox Time until next cycle is %TotalCycleTime%
	TotalCycleTimeMax := TotalCycleTime * CycleTimeVariance
    Random rand, TotalCycleTime, TotalCycleTimeMax
    Sleep rand
}
return

F8::Pause,Toggle