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

Sleep 5000

loop
{
	for link_index, link_element in Links
	{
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
		
		Sleep 3000
		; go to asteroid belt line items
		CurrentBeltYCoord := (EstimatedLineSize * CurrentIndex) + 138
		MouseMove 850, CurrentBeltYCoord
		Sleep 300
		
		; trigger warp all
		EstimatedWarpAll := CurrentBeltYCoord + 150
		Send, {RButton}
		Sleep 500
		MouseMove 900, EstimatedWarpAll
		Sleep 500
		Send, {LButton}
		Sleep 500
		
		Sleep 500
		Send, {F3}

		; wait 1.5 mins
		Sleep 90000

		; trigger core and compression
		Send, {F1}
		Sleep 500
		Send, {F2}
		Sleep 500

		; here we are going to mine with miners!
		; wait 22 minutes
		;Sleep 1080000    
		;Sleep 60000
		; 10 pilots
		;Sleep 1440000
		; 5 Pilots
		;Sleep 2440000

		; starting with 32 loops for five pilots. 32 * 77 ~= 2440
		; estimated sleep time for links and five pilots was 2440000
		loop 32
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
			; TotalCycleTime = 74000 ; loosen cycle to allow for porpoise to drive
			; Orca + Hulk + A Crystals + Exhumer 4 = 72 second cycle. 
			; Orca + Hulk + B Crystals + Exhumer 4 = 57.6 second cycle.
			; Orca + Hulk + A Crystals + Exhumer 5 = 69.6 second cycle. 
			; Orca + Hulk + B Crystals + Exhumer 5 = 55.7 second cycle.
			; Orca + Covetor + A Crystals = 57.8
			; Orca + Covetor + B Crystals = 72.2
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


				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				
				MouseMove, 55, 50 ; Active Ship Location
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {LButton}
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {Enter} ; fix for if something happens to bring up a remote buy order on a client
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {LButton} ; ensure we click active ship so we aren't in a loop
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)

				;================================== MINING ============================================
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
				
				;================================== COMPRESS WINDOW CLEANUP ============================================
				;; attempting to close free floating compress window		
				SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
				MouseMove 842, 520 ; guesstimate of x on free floating compress window

				; some additional sleep cycles to allow targeting to do it's thing
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				
				Send, {LButton}
				SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
				;================================== COMPRESS WINDOW CLEANUP END ============================================
				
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
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				;================================== END MINING ============================================
				
				;==================================COMPRESSION============================================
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
				
				; additional sleep cycles as compress button takes a bit to come online
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)


				MouseMove 800, 605 ; 'compress' button on free floating compress window
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {LButton}
				SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
				;================================== END COMPRESSION============================================
				
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)

			}
			;MsgBox Time until next cycle is %TotalCycleTime%
			TotalCycleTimeMax := TotalCycleTime * CycleTimeVariance
			Random rand, TotalCycleTime, TotalCycleTimeMax
			Sleep rand
		}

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

		; disable core
		Send, {F1}
		Sleep 500

		; refuel fuel bay from fleet hangar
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

		;end fuel bay refuel

		; wait 75 seconds minutes
		; Sleep 85000
		Sleep 170000

		; iterate index and go again
		CurrentIndex := CurrentIndex + 1

		;if (CurrentIndex = 3)
		;{
		;	MsgBox Pause for reload and discharge. OK to continue.
		;}
		;
		;if (CurrentIndex = 6)
		;{
		;	MsgBox Pause for reload and discharge. OK to continue.
		;}
		;if (CurrentIndex = 9)
		;{
		;	MsgBox Pause for reload and discharge. OK to continue.
		;}
	}
}
return

F10::

Sleep 3000

Pause,Toggle