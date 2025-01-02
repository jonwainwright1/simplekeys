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

; testing just a single barge mining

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

		Sleep 500
		; reload links
		Sleep 500
		Send, {Control Down}
		Sleep 500
		Send, {R}
		Sleep 500
		Send, {Control Up}

		; wait 1.5 mins
		Sleep 90000

		; trigger core and compression
		Send, {F1}
		Sleep 500
		Send, {F2}
		Sleep 500

		; trigger links
		Send, {F5}
		Sleep 500
		Send, {F6}
		Sleep 500
		Send, {F7}
		Sleep 500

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
			CycleTime = 58000
			BufferRequired = 8000
			TotalCycleTime := CycleTime + BufferRequired
			CycleTimeVariance = 1.1
			FastSleep = 300
			LongSleep = 700
			ShortWait = 2250
			LongWait = 6000
			EstimatedLineSize = 25
			DumpEveryXBelts = 3
			
			SleepAndUpdateTotalCycleTime(SleepTime, ByRef TotalCycleTime)
			{
				Sleep, SleepTime
				TotalCycleTime := TotalCycleTime - SleepTime
			}
			
			WarpToStation()
			{
				; here we need to select the station tab
				Sleep 500
				MouseMove 970, 75
				Sleep 300
				Send, {LButton}
				Sleep 3000

				; move warp to the station
				MouseMove 950, 138
				Sleep 500
				Send, {RButton}
				Sleep 500
				MouseMove 1050, 210
				Sleep 500
				Send, {LButton}
				Sleep 500
			}

			WarpToBelt(ByRef CurrentBeltYCoord)
			{
				; here we need to select the asteroid belt tab
				Sleep 500
				MouseMove 1100, 75
				Sleep 300
				Send, {LButton}
				Sleep 3000

				; move mouse to warp to the belt
				MouseMove 950, CurrentBeltYCoord
				Sleep 500
				Send, {RButton}
				Sleep 500
				MouseMove 1050, CurrentBeltYCoord + 24
				Sleep 500
				Send, {LButton}
				Sleep 500
			}

			PrepareToMine()
			{
				; here we need to select the asteroid overview tab
				Sleep 500
				MouseMove 1025, 75
				Sleep 300
				Send, {LButton}
				Sleep 500
			}

			DumpInventoryToStation()
			{
				; once in station we want to ensure we are on the mining hold tab
				MouseMove 50, 138 ; guessing
				Sleep 500
				Send, {LButton}
				Sleep 500
				
				; click inside the hold
				MouseMove 225, 138 ; guessing
				Sleep 500
				Send, {LButton}
				Sleep 500

				; select all
				Send, {Control Down}
				Sleep 500
				Send, {A}
				Sleep 500

				; unselect the first and second items in the hold
				MouseMove 225, 138 ; guessing
				Sleep 1000
				Send, {LButton}
				Sleep 500
				MouseMove 300, 138 ; guessing
				Sleep 1000
				Send, {LButton}
				Sleep 500
				Send, {Control Up}
				Sleep 500

				; drag rest into inventory
				MouseMove 375, 138
				Sleep 1000
				Send, {LButton Down}
				Sleep 500
				MouseMove 50, 200
				Sleep 1500
				Send, {LButton Up}
				Sleep 500
				Send, {Enter}
				Sleep 1000
			}

			Undock()
			{
				Sleep 500
				MouseMove 1075, 315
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
				SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
				Send, {LButton}
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {LButton}
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {Ctrl Up}

				SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)

				MouseMove 950, overlayEntryTwo ; second entry in overlay
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {Ctrl Down}
				SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
				Send, {LButton}
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {LButton}
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {Ctrl Up}
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)

				
				;================================== COMPRESS WINDOW CLEANUP ============================================
				;; attempting to close free floating compress window		
				;SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
				;MouseMove 842, 520 ; guesstimate of x on free floating compress window

				; some additional sleep cycles to allow targeting to do it's thing
				;SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				;SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
				;SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				
				;Send, {LButton}
				;SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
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
				;SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)

				;; COMPRESSION CONFIRMATION APPEARS TO HAVE BEEN REMOVED
				;MouseMove 800, 605 ; 'compress' button on free floating compress window
				;SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				;Send, {LButton}
				;SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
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

		; disable links
		Send, {F5}
		Sleep 500
		Send, {F6}
		Sleep 500
		Send, {F7}
		Sleep 500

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

		; every DumpEveryXBelts belts we will have all the pilots run to the station to dump inventory, then warp back to the belt
		if (Mod(CurrentIndex, DumpEveryXBelts) = 0)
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

				WarpToStation()
			}
			
			Sleep 90000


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
			
				DumpInventoryToStation()
				Undock()
			}

			Sleep 30000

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
			
				WarpToBelt(CurrentBeltYCoord)
			}

			Sleep 90000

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

				PrepareToMine()
				; at this point our mining ships are back where they started
			}
			
			Sleep 5000
		}
		else
		{
			;sleep just to allow the core to cycle
			Sleep 170000
		}

		; iterate index and go again
		CurrentIndex := CurrentIndex + 1

	}
}
return

F10::

Sleep 3000

Pause,Toggle