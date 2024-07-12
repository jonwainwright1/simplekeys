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

F9::
Sleep 1000

loop
{
	CycleTime = 69000
	BufferRequired = 8000
	TotalCycleTime := CycleTime + BufferRequired
	CycleTimeVariance = 1.1
	FastSleep = 300
	LongSleep = 700
	ShortWait = 2250
	LongWait = 6000
	EstimatedLineSize = 25
	
	SleepAndUpdateTotalCycleTime(SleepTime, ByRef TotalCycleTime)
	{
		Sleep, SleepTime
		TotalCycleTime := TotalCycleTime - SleepTime
	}
	for link_index, link_element in Links
	{
		Sleep 1000

		;MsgBox Looking for %link_index%, window title %link_element%
		if WinExist(link_element)
		{
			WinActivate
		}
		else
		{
			MsgBox Window %link_element% not found.
			continue
		}

		MouseMove, 230, 125 ; First icon in fleet hangar
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
		Send, {LButton Down}
		
		
		MouseMove, 50, 190 ; location of fuel bay
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
		Send, {LButton Up}
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
		
		
		MouseMove, 600, 500 ; confirmation OK
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
		Send, {LButton}
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)

	}
}
return

F10::
Pause,Toggle