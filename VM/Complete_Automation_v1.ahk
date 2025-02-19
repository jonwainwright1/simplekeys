#NoEnv

SendMode Input
SetWorkingDir %A_ScriptDir%

SetKeyDelay, 0, 50

EstimatedLineSize = 24
    
; Core - F1
; Compression - F2

FileRead, CharacterFile, Characters.txt
Characters := StrSplit(CharacterFile, ",")

FileRead, LinksFile, Links.txt
Links := StrSplit(LinksFile, ",")

URL := "https://k4nrzqqppg.execute-api.us-east-1.amazonaws.com/default/MiningStream"
HttpObj := ComObjCreate("WinHttp.WinHttpRequest.5.1")
ComErrorsEnabled := ComObjError(0)


System := ""
InputBox, System, Enter Name, Please enter your current solar system name:, , 300, 150


CurrentIndex := 0
InputBox, CurrentIndex, Enter Name, Please enter which belt you'd like to start at (0 is the top belt on the overview):, , 300, 150
; current index is the belt you'd like to start from (+1, so 0 is the top belt on the overview)

; final index is number of belts in system or number you want to stop after
FinalIndex := 0
InputBox, FinalIndex, Enter Name, Please enter how many belts you'd like to mine at:, , 300, 150

F9::

Sleep 5000

; testing just a single barge mining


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

	PrepareToMine()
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

	PrepareToMine()
}

Sleep 1000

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
		MouseMove 950, CurrentBeltYCoord
		Sleep 300

		; at belt 13 (index 12), the window for warp all is lower bound at the EVE online window, making an adjustment here
		if (CurrentIndex > 12)
		{
			CurrentBeltYCoord := (EstimatedLineSize * 12) + 138
		}
		
		; trigger warp all
		EstimatedWarpAll := CurrentBeltYCoord + 150
		Send, {RButton}
		Sleep 500
		MouseMove 1050, EstimatedWarpAll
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

		; wait 2 mins
		Sleep 120000

		; trigger core and compression
		Send, {F1}
		Sleep 1000	 
		Send, {F2}
		Sleep 1000

		; trigger links
		Send, {F5}
		Sleep 1000
		Send, {F6}
		Sleep 1000
		Send, {F7}
		Sleep 1000


		MiningIndex := 0
		; starting with 32 loops for five pilots. 32 * 77 ~= 2440
		; estimated sleep time for links and five pilots was 2440000
		; loop 64 ; attempting half cycles to increase yield, doubling number of cycles - half cycles were inconsistent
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
			; Orca + Hulk + B Crystals + Exhumer 4 = 57.6 second cycle.=
			; Orca + Hulk + A Crystals + Exhumer 5 = 69.6 second cycle. 
			; Orca + Hulk + B Crystals + Exhumer 5 = 55.7 second cycle.
			; Orca + Covetor + B Crystals = 57.8
			; Orca + Covetor + A Crystals = 72.2

			CycleTime = 59000 ;  this should be set to the time required for a cycle of our slowest laser cycle
			BufferRequired = 5000 ;  this is our safety. 0 is max efficiency, 2000-8000 is 'safe' in that we'll never start misfiring cycles (at efficiency cost)

			TotalCycleTime := CycleTime + BufferRequired
			CycleTimeVariance = 1.1
			FastSleep = 300
			LongSleep = 700
			ShortWait = 2250
			LongWait = 6000
			EstimatedLineSize = 25
<<<<<<< Updated upstream
			DumpEveryXBelts = 4
=======
			DumpEveryXBelts = 6
>>>>>>> Stashed changes
			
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


				; ideally mining cycle should end here-ish to allow for overview to update with new asteroid order
				;================================== TARGETING START ============================================
				targetLine1 := 0
				targetLine2 := 1

				targetLineOffset := 0

				if (index = 1)
				{
					targetLine1 := 0
					targetLine2 := 20
				}
				if (index = 2)
				{
					targetLine1 := 2
					targetLine2 := 18
				}
				if (index = 3)
				{
					targetLine1 := 4
					targetLine2 := 16
				}
				if (index = 4)
				{
					targetLine1 := 6
					targetLine2 := 14
				}
				if (index = 5)
				{
					targetLine1 := 8
					targetLine2 := 14
				}
				if (index = 6)
				{
					targetLine1 := 10
					targetLine2 := 22
				}

				targetLine1 := targetLine1 + targetLineOffset
				targetLine2 := targetLine2 + targetLineOffset

				overlayEntryOne := (targetLine1 * EstimatedLineSize) + 130
				overlayEntryTwo := (targetLine2 * EstimatedLineSize) + 130
				
				; target first two items in overlay
				MouseMove 950, overlayEntryOne ; first entry in overlay
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {Ctrl Down}
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {LButton}
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {LButton}
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {Ctrl Up}

				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)

				MouseMove 950, overlayEntryTwo ; second entry in overlay
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {Ctrl Down}
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {LButton}
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {LButton}
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {Ctrl Up}
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)

				;================================== TARGETING END ============================================

				;================================== MINING LASER START ============================================
				; fire one laser at each target
				SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
				MouseMove 950, overlayEntryOne ; first entry in overlay
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {LButton}
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {F1}
				
				SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
				MouseMove 950, overlayEntryTwo ; second entry in overlay  ; 20 is the estimated line size?
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {LButton}    
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {F2}
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				;================================== END MINING LASER ============================================


				;==================================COMPRESSION============================================
				MouseMove, 230, 125 ; First icon in mining hold
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {LButton}
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)

				; select all
				Send, {Control Down}
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {A}
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {Control Up}
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				
				
				MouseMove, 230, 125 ; First icon in mining hold
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {RButton}
				SleepAndUpdateTotalCycleTime(LongSleep, TotalCycleTime)
				
				
				MouseMove, 260, 200 ; guesstimate of 'compress'
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {LButton}
				
				; additional sleep cycles as compress button takes a bit to come online
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)

				;================================== END COMPRESSION============================================


				; unlock all targets
				Send, {Control Down}
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {J}
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				Send, {Control Up}
				SleepAndUpdateTotalCycleTime(FastSleep, TotalCycleTime)
				

			}
			;MsgBox Time until next cycle is %TotalCycleTime%
			TotalCycleTimeMax := TotalCycleTime * CycleTimeVariance
			Random rand, TotalCycleTime, TotalCycleTimeMax
			Sleep rand

			MiningIndex := MiningIndex + 1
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
		Sleep 750
		Send, {F6}
		Sleep 750
		Send, {F7}
		Sleep 750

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
		if (Mod((CurrentIndex+1), DumpEveryXBelts) = 0)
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

		Sleep 1000

		; send json request to our tracking api
		HttpObj.Open("POST", URL, 0)
		HttpObj.SetRequestHeader("Content-Type", "application/json")


		json_str := "{""Director"": ""Vidi Venus"", ""Pilots"": [""Exec Poi"", ""Exec Ursa"", ""Exec Aera"", ""Exec Mara"", ""Exec Nala""], ""System"": """ System """, ""BeltNumber"": """ CurrentIndex """, ""TotalBelts"": """ FinalIndex """}"

		HttpObj.Send(json_str)

		Sleep 1000

		; if we are at where we want to stop, dock everyone and shut down automation
		if (CurrentIndex = FinalIndex)
		{
			for index2, element2 in Characters
			{
				;MsgBox Looking for %index2%, window title %element2%
				if WinExist(element2)
				{
					WinActivate
				}
				else
				{
					MsgBox Window %element2% not found.
					continue
				}

				WarpToStation()
			}
			
			Sleep 5000

			for link_index2, link_element2 in Links
			{
				;MsgBox Looking for %link_index2%, window title %link_element2%
				if WinExist(link_element2)
				{
					WinActivate
				}
				else
				{
					MsgBox Window %link_element2% not found.
					continue
				}

				WarpToStation()
			}

			Random sleeper, 120000, 240000
			Sleep sleeper
			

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

						
				Sleep 5000
				
				MouseMove, 1270, 10 
				
				Sleep 5000

				Send, {LButton}

				Sleep 5000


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

				Sleep 5000
				
				MouseMove, 1270, 10
				
				Sleep 5000

				Send, {LButton}

				Sleep 5000

			}
			
			ExitApp
		}

	}
}
return

F10::

Sleep 3000

Pause,Toggle