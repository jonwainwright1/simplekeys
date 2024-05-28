#NoEnv  ; Recommended for performance and compatibility with future AutoHotkey releases.
; #Warn  ; Enable warnings to assist with detecting common errors.
SendMode Input  ; Recommended for new scripts due to its superior speed and reliability.
SetWorkingDir %A_ScriptDir%  ; Ensures a consistent starting directory.

IsWForward := 0


F7::
	Sleep, 5000
	Send {E}
	Sleep, 500
	loop 9
	{
		GatheringWait = 10000
		TargetX = 720
		TargetY = 350
		BriefPause = 200
		; train car icons are 24 pixels
		FirstTrainCarX = 277
		FirstTrainCarY = 332
		TrainCarIconXSize = 24
		TargetTrainCarX := FirstTrainCarX
		RailDrivingDuration = 240000
		ClahstraToWeatheredBorder = 300000
		WeatheredBorderToRefinery = 240000
		RefineryToWeatheredBorder = 300000
		MapTransitionDelay = 60000
		
		loop 4
		{
			MouseMove TargetTrainCarX,FirstTrainCarY
			Sleep, BriefPause 
			Send, {LButton}
			Sleep, BriefPause 
			;gas icon (first icon in stockpile)
			MouseMove TargetX,TargetY
			Sleep, BriefPause 
			Send, {Shift Down}
			Send, {LButton}
			Send, {Shift Up}
			Sleep GatheringWait 
			;iterate train car location
			TargetTrainCarX := TargetTrainCarX + TrainCarIconXSize 
		}

		Random rand2, 1000, 3000
	    	Sleep rand2
	}
	
	;leave liquid container inventory
	Send {E}
	
	;head to weathered
	if (IsWForward = 1)
	{
		Send {W Down}
		Sleep, ClahstraToWeatheredBorder 
		Send {W Up}
		Sleep, 500
	}
	else
	{
		Send {S Down}
		Sleep, ClahstraToWeatheredBorder 
		Send {S Up}
		Sleep, 500
	}
	
	Sleep 200
	Send {E}
	; wait for map change
	Sleep MapTransitionDelay 

	; head to refinery
	if (IsWForward = 1)
	{
		Send {W Down}
		Sleep, WeatheredBorderToRefinery 
		Send {W Up}
		Sleep, 500
	}
	else
	{
		Send {S Down}
		Sleep, WeatheredBorderToRefinery 
		Send {S Up}
		Sleep, 500
	}
	
return

F8::
	if (IsWForward = 1)
	{
		; 180 seconds of training
		Send {S Down}
		Sleep, RefineryToWeatheredBorder 
		Send {S Up}
		Sleep, 500
	}
	else
	{
		; 180 seconds of training
		Send {W Down}
		Sleep, RefineryToWeatheredBorder 
		Send {W Up}
		Sleep, 500
	}

	
	Sleep 200
	Send {E}
	; map transition buffer
	Sleep MapTransitionDelay 

	;if (IsWForward = 0)
	;{
	;	IsWForward := 1
	;}
	;else
	;{
	;	IsWForward := 0
	;}
	
	if (IsWForward = 1)
	{
		Send {S Down}
		Sleep, ClahstraToWeatheredBorder 
		Send {S Up}
		Sleep, 500
	}
	else
	{
		Send {W Down}
		Sleep, ClahstraToWeatheredBorder 
		Send {W Up}
		Sleep, 500
	}
return