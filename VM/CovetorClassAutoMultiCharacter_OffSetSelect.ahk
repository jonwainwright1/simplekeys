#NoEnv

SendMode Input
SetWorkingDir %A_ScriptDir%

SetKeyDelay, 0, 50

FileRead, CharacterFile, Characters.txt
Characters := StrSplit(CharacterFile, ",")


; F5 resets the weapon activations and launches drones for all clients.
;F5::
;{
;	for index, element in Characters
;	{
;		;MsgBox Looking for %index%, window title %element%
;		if WinExist(element)
;		{
;			WinActivate
;		}
;		else
;		{
;			MsgBox Window %element% not found.
;			continue
;		}
;		Sleep, 300
;		MouseMove, 625, 525 ;empty area
;		Sleep, 300
;		Send, {RButton} ; cancel pending mining action
;		Sleep, 500
;		Sleep, 300
;		Send, {LButton} ;get out of meddlesome context menus
;		Sleep, 500
;		MouseMove, 625, 510 ;empty area
;		Send, {Shift Down}
;		Sleep, 300
;		Send, {F}
;		Sleep, 300
;		Send, {Shift Up}
;		Sleep, 300
;	}
;
;	return
;}

; F6 recalls drones for all clients. Also currently fires F3 (my preconfigured button for a cap stable booster)
;F6::
;{
;	for index, element in Characters
;	{
;		;MsgBox Looking for %index%, window title %element%
;		if WinExist(element)
;		{
;			WinActivate
;		}
;		else
;		{
;			MsgBox Window %element% not found.
;			continue
;		}
;		Sleep, 300
;		MouseMove, 625, 520 ;empty area
;		Sleep, 300
;		Send, {LButton}
;		Sleep, 300
;		Send, {Shift Down}
;		Sleep, 300
;		Send, {R}
;		Sleep, 300
;		Send, {Shift Up}
;		Sleep, 300
;		Send, {F3}
;		Sleep, 300
;	}
;
;	return
;}

F9::
loop
{
	; pyfa shows cored max skilled linked orca puts max yield (B - II crystals) covetor cycle at
	; 57800 ms
	; a hulk with exhumer 5 shows
	; 55700 ms
	; a hulk with exhumer 4 shows
	; 57600 ms
	
	; one full iteration of a character loop will take around 12 seconds. Which caps this method of maintaining
	; multiple mining covetors/hulks at 4 per computer before it begins to impede upon the mining cycles
	
	; TotalCycleTime = 69000 ; safety covetor cycle time - mining laser cycle time + 10 seconds
	; TotalCycleTime = 65000 ; tightening up the cycle time for (ideally) yield increases
	TotalCycleTime = 74000 ; loosen cycle to allow for porpoise to drive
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
		
		MouseMove, 55, 50 ; Active Ship Location
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {LButton}
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {Enter} ; fix for if something happens to bring up a remote buy order on a client
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {LButton} ; ensure we click active ship so we aren't in a loop
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		
		MouseMove, 230, 125 ; First icon in mining hold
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
		
		; removing this as compress is now free floating
		;MouseMove 125, 60 ; guesstimate of  docked 'compress' tab
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		;Send, {LButton}
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)


		;MouseMove 775, 430 ; 'compress' button on docked compress window
		MouseMove 800, 605 ; 'compress' button on free floating compress window
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {LButton}
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)

		targetLine1 := 0
		targetLine2 := 1

		targetLineOffset := 0

		if (index = 1)
		{
			targetLine1 := 0
			targetLine2 := 9
		}
		if (index = 2)
		{
			targetLine1 := 1
			targetLine2 := 8
		}
		if (index = 3)
		{
			targetLine1 := 2
			targetLine2 := 7
		}
		if (index = 4)
		{
			targetLine1 := 3
			targetLine2 := 6
		}
		if (index = 5)
		{
			targetLine1 := 4
			targetLine2 := 5
		}
		if (index = 6)
		{
			targetLine1 := 10
			targetLine2 := 11
		}

		targetLine1 := targetLine1 + targetLineOffset
		targetLine2 := targetLine2 + targetLineOffset

		overlayEntryOne := (targetLine1 * EstimatedLineSize) + 130
		overlayEntryTwo := (targetLine2 * EstimatedLineSize) + 130
		
		; target first two items in overlay
		MouseMove 950, overlayEntryOne ; first entry in overlay
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {Ctrl Down}
		Send, {LButton}
		Send, {Ctrl Up}

		MouseMove 950, overlayEntryTwo ; second entry in overlay
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {Ctrl Down}
		Send, {LButton}
		Send, {Ctrl Up}

		; attempting to close docked compress window each iteration to correct for nonsense		
		; SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
		; MouseMove 125, 60 ; guesstimate of  docked 'compress' tab
		; SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		; Send, {RButton}
		; SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
		; MouseMove, 155, 73 ; guesstimate to close compress window
		; SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		; Send, {LButton}
		; SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
		
		;; attempting to close free floating compress window		
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
		MouseMove 842, 520 ; guesstimate of x on free floating compress window
		; MouseMove 125, 60 ; guesstimate of  docked 'compress' tab
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		; Send, {RButton}
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
		; MouseMove, 155, 73 ; guesstimate to close compress window
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {LButton}
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
		
		; wait for target lock
		; SleepAndUpdateTotalCycleTime(ShortWait, TotalCycleTime)
		; temporarily removing the wait here as the new UI manipulation to close the compress window is actually longer thant this wait		

		; fire one laser at each target
		MouseMove 950, overlayEntryOne ; first entry in overlay
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {LButton}
		SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
		Send, {F1}
		
		MouseMove 950, overlayEntryTwo ; second entry in overlay  ; 20 is the estimated line size?
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
		Send, {LButton}    
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
		Send, {F2}
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
		
		SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)

	}
	;MsgBox Time until next cycle is %TotalCycleTime%
	TotalCycleTimeMax := TotalCycleTime * CycleTimeVariance
    Random rand, TotalCycleTime, TotalCycleTimeMax
    Sleep rand
}
return

F10::Pause,Toggle