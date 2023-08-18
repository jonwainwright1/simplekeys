#NoEnv

SendMode Input
SetWorkingDir %A_ScriptDir%

SetKeyDelay, 0, 50


Characters := ["EVE - Mira Ami","EVE - Luna Templari","EVE - Mira Amila"]

F9::
loop
{
;    Send, {LButton}
;    Sleep 500
;    ;Send, {Q}
;    ;Sleep 500
;    ;Send, {LButton}
;;    Sleep 500
;    Send, {Ctrl Down}
;    Send, {LButton}
;    Send, {Ctrl Up}
;    Sleep 500
;    Send, {LButton}
;;    Sleep 500
;    Send, {F1}
;    Sleep 500
;    Send, {F2}
;    Sleep 500
;    ;Random rand, 190000, 200000 ; no boost
;    ;Random rand, 120000, 135000 ; boost
;    Random rand, 90000, 95000
;    Sleep rand
	
	;TotalCycleTimeMin = 60000 ; max boosted retriever time + a few seconds
	;TotalCycleTimeMax = 65000 ; 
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
			;MsgBox Window %element% not found.
			continue
		
		;Sleep FastSleep
		;TotalCycleTimeMin = TotalCycleTimeMin - FastSleep
		;TotalCycleTimeMax = TotalCycleTimeMax - FastSleep
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
		
		MouseMove, 25, 60 ; Active Ship Location
		;Sleep 300
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {LButton}
		;Sleep 300
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		MouseMove, 230, 125 ; First icon in mining hold (do I need to select mining hold before this?)
		;Sleep 300
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {LButton}
		;Sleep 300
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {RButton}
		;Sleep 500
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
		MouseMove, 260, 365 ; absolute location of 'select all' here?
		;Sleep 300
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {LButton}
		;Sleep 300
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		MouseMove, 230, 125 ; First icon in mining hold
		;Sleep 300
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {RButton}
		;Sleep 500
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
		MouseMove, 260, 200 ; guesstimate of 'compress'
		;Sleep 300
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {LButton}
		;Sleep 300
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
		MouseMove 125, 60 ; guesstimate of  docked 'compress' tab
		;Sleep 300
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {LButton}
		;Sleep 600
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)

		MouseMove 775, 430 ; 'compress' button on docked compress window
		;Sleep 300
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {LButton}
		;Sleep 300
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)

		; target first two items in overlay
		MouseMove 950, 130 ; first entry in overlay
		;Sleep 300
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {Ctrl Down}
		Send, {LButton}
		Send, {Ctrl Up}

		MouseMove 950, 150 ; second entry in overlay  ; 20 is the estimated line size?
		;Sleep 300
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {Ctrl Down}
		Send, {LButton}
		Send, {Ctrl Up}

		; wait for target lock
		;Sleep 2500
		SleepAndUpdateTotalCycleTime(ShortWait, TotalCycleTime)

		; fire one laser at each target
		MouseMove 950, 130 ; first entry in overlay
		;Sleep 300
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {LButton}
		;Sleep 300
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {F1}
		MouseMove 950, 150 ; second entry in overlay  ; 20 is the estimated line size?
		;Sleep 500
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
		Send, {LButton}    
		;Sleep 300
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {F2}
		;Sleep 300
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		;Random rand, 190000, 200000 ; no boost
		;Random rand, 120000, 135000 ; boost
		;Random rand, 90000, 95000
	}
	MsgBox Time until next cycle is %TotalCycleTime%
	TotalCycleTimeMax := TotalCycleTime * CycleTimeVariance
    Random rand, TotalCycleTime, TotalCycleTimeMax
    Sleep rand
}
return

F10::Pause,Toggle