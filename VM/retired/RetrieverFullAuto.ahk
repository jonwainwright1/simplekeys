#NoEnv

SendMode Input
SetWorkingDir %A_ScriptDir%

SetKeyDelay, 0, 50


Characters := ["EVE - Mira Ami","EVE - Luna Templari","EVE - Mira Amila"]

F9::
loop
{
	TotalCycleTime = 185000 ; default retriever time
	CycleTimeVariance = 1.1
	FastSleep = 300
	LongSleep = 600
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
			WinActivate
		else
			MsgBox Window %element% not found.
			continue
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
		
		
		MouseMove, 25, 60 ; Active Ship Location
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {LButton}
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		
		
		MouseMove, 230, 125 ; First icon in mining hold (do I need to select mining hold before this?)
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {LButton}


		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {RButton}
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
		
		
		MouseMove, 260, 365 ; absolute location of 'select all' here?
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {LButton}
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		
		
		MouseMove, 230, 125 ; First icon in mining hold
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {RButton}
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
		
		
		MouseMove, 260, 200 ; guesstimate of 'compress'
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {LButton}
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
		
		
		MouseMove 125, 60 ; guesstimate of  docked 'compress' tab
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {LButton}
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)


		MouseMove 775, 430 ; 'compress' button on docked compress window
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {LButton}
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)

		; target first two items in overlay
		MouseMove 950, 130 ; first entry in overlay
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {Ctrl Down}
		Send, {LButton}
		Send, {Ctrl Up}

		MouseMove 950, 150 ; second entry in overlay  ; 20 is the estimated line size?
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {Ctrl Down}
		Send, {LButton}
		Send, {Ctrl Up}

		; wait for target lock
		SleepAndUpdateTotalCycleTime(ShortWait, TotalCycleTime)

		; fire one laser at each target
		MouseMove 950, 130 ; first entry in overlay
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {LButton}
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {F1}
		
		MouseMove 950, 150 ; second entry in overlay  ; 20 is the estimated line size?
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
		Send, {LButton}    
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {F2}
		SleepAndUpdateTotalCycleTime(ShortWait, TotalCycleTime)

	}
	;MsgBox Time until next cycle is %TotalCycleTime%
	TotalCycleTimeMax := TotalCycleTime * CycleTimeVariance
    Random rand, TotalCycleTime, TotalCycleTimeMax
    Sleep rand
}
return

F10::Pause,Toggle