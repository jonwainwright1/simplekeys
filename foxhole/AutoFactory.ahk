#NoEnv  ; Recommended for performance and compatibility with future AutoHotkey releases.
; #Warn  ; Enable warnings to assist with detecting common errors.
SendMode Input  ; Recommended for new scripts due to its superior speed and reliability.
SetWorkingDir %A_ScriptDir%  ; Ensures a consistent starting directory.


F11::
loop
{
	;select public stash (first option dropdown)
	;Sleep 500
	;MouseMove 894, 160
	;Sleep 1000
	;Send {LButton}
	;Sleep 1000
	;Send {LButton}
	;Sleep 1000
	;MouseMove 894, 173
	;Sleep 1000
	;Send {LButton}
	;Sleep 500


	;deposit all items in hauler to public
	;;move to first hauler item
	Sleep 500
	MouseMove 350,350
	Sleep 500
	;; attempt to deposit everything
	Send {RButton}
	Sleep 1000
	MouseMove 365, 408
	Sleep 500
	Send {LButton}
	Sleep 500


	;select 'something' private stash (second option dropdown)
	;Sleep 500
	;MouseMove 894, 160
	;Sleep 1000
	;Send {LButton}
	;Sleep 1000
	;MouseMove 894, 184
	;Sleep 1000
	;Send {LButton}
	;Sleep 500

	;select the resources tab, grab 4 bmats
	Sleep 500 
	MouseMove 708, 160
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 688, 293
	Sleep 500
	
	; grab 4 bmats
	Send {Shift Down}
	Sleep 500
	Send {LButton}
	Sleep 5000
	Send {Shift Up}
	Sleep 500
	Send {LButton}
	Sleep 3000

	; unpack material crates
	Sleep 500
	MouseMove 350,350
	Sleep 500
	Send {RButton}
	Sleep 1000
	MouseMove 365,424
	Sleep 1000
	Send {LButton}
	Sleep 1000
	
	; exit depot
	Send {E}

	; move BACKWARD to factory
	Sleep 500
	Send {S Down}
	Sleep 1400
	Send {S Up}
	Sleep 1700
	Send {W Down}
	Sleep 400
	Send {W Up}
	Sleep 500

	;PublicQueueButton 830,160
	;MedicalSuppliesButton 590,160
	;ShirtsButton 700,200
	;DeliverPublicQueueButton 1050,190
	;PersonalQueueButton 785,160
	;Make/CancelMedicalButton 1055,455
	;MedicalQueueSelectDropDown 825,462
	;SwitchMedicalToPublicButton 830,488	
	
	;open fac
	Sleep 500
	Send {E}
	Sleep 500

	;switch to medical
	Sleep 500
	MouseMove 590,160
	Sleep 500
	Send {LButton}
	Sleep 500

	;ensure we are on personal queue
	Sleep 500
	MouseMove 785,160
	Sleep 500
	Send {LButton}
	Sleep 500

	;select shirtsx4
	Sleep 500
	MouseMove 700,200
	Sleep 500
	Send {LButton}
	Sleep 200
	Send {LButton}
	Sleep 200
	Send {LButton}
	Sleep 200
	Send {LButton}
	Sleep 200
	Sleep 500

	;start queue
	Sleep 500
	MouseMove 1055,455
	Sleep 500
	Send {LButton}
	Sleep 500

	;switch medical production queue to public
	;Sleep 500
	;MouseMove 825,462
	;Sleep 500
	;Send {LButton}
	;Sleep 500
	;MouseMove 830,488
	;Sleep 500
	;Send {LButton}
	;Sleep 500

	;wait for shirt cook - 4 shirts is 3 minutes 50 seconds
	Sleep 500
	Send {E}
	Sleep 360000
	Send {E}
	Sleep 500

	;ensure we are on public queue
	;Sleep 500
	;MouseMove 830,160
	;Sleep 500
	;Send {LButton}
	;Sleep 500

	;retrieve top item on public queue
	;Sleep 500
	;MouseMove 1050,190
	;Sleep 500
	;Send {LButton}
	;Sleep 1000

	;switch to medical
	Sleep 500
	MouseMove 590,160
	Sleep 500
	Send {LButton}
	Sleep 500

	;ensure we are on personal queue
	Sleep 500
	MouseMove 785,160
	Sleep 500
	Send {LButton}
	Sleep 500

	;retrieve queue
	Sleep 1500
	MouseMove 1055,455
	Sleep 500
	Send {LButton}
	Sleep 500
	Send {LButton}
	Sleep 1000
	Send {LButton}
	Sleep 1000
	Send {LButton}
	Sleep 500
	Send {LButton}
	Sleep 1000
	Send {LButton}
	Sleep 1000

	;switch to medical
	Sleep 500
	MouseMove 590,160
	Sleep 500
	Send {LButton}
	Sleep 500

	;ensure we are on personal queue
	Sleep 500
	MouseMove 785,160
	Sleep 500
	Send {LButton}
	Sleep 500

	;select shirtsx1
	Sleep 500
	MouseMove 700,200
	Sleep 500
	Send {LButton}
	Sleep 1000

	;start queue
	Sleep 100
	MouseMove 1055,455
	Sleep 1000
	Send {LButton}
	Sleep 500

	;wait for shirt cook - 1 shirts is 1 minutes 30 seconds
	Sleep 500
	Send {E}
	Sleep 100000
	Send {E}
	Sleep 500

	;switch to medical
	Sleep 500
	MouseMove 590,160
	Sleep 500
	Send {LButton}
	Sleep 500

	;ensure we are on personal queue
	Sleep 500
	MouseMove 785,160
	Sleep 500
	Send {LButton}
	Sleep 500


	;retrieve queue
	Sleep 1500
	MouseMove 1055,455
	Sleep 500
	Send {LButton}
	Sleep 500
	Send {LButton}
	Sleep 1000
	Send {LButton}
	Sleep 1000
	Send {LButton}
	Sleep 1000
	Send {LButton}
	Sleep 1000


	;drop factory UI
	Sleep 500
	Send {E}
	Sleep 1000


	; move FORWARD to storage depot
	Sleep 500
	Send {W Down}
	Sleep 1200
	Send {W Up}
	Sleep 1100
	Send {S Down}
	Sleep 400
	Send {S Up}
	Sleep 500


	;open storage depot
	Sleep 500
	Send {E}
	Sleep 500
}

F12::
Pause, Toggle#NoEnv  ; Recommended for performance and compatibility with future AutoHotkey releases.
; #Warn  ; Enable warnings to assist with detecting common errors.
SendMode Input  ; Recommended for new scripts due to its superior speed and reliability.
SetWorkingDir %A_ScriptDir%  ; Ensures a consistent starting directory.


F11::
loop
{
	;select public stash (first option dropdown)
	;Sleep 500
	;MouseMove 894, 160
	;Sleep 1000
	;Send {LButton}
	;Sleep 1000
	;Send {LButton}
	;Sleep 1000
	;MouseMove 894, 173
	;Sleep 1000
	;Send {LButton}
	;Sleep 500


	;deposit all items in hauler to public
	;;move to first hauler item
	Sleep 500
	MouseMove 350,350
	Sleep 500
	;; attempt to deposit everything
	Send {RButton}
	Sleep 1000
	MouseMove 365, 408
	Sleep 500
	Send {LButton}
	Sleep 500


	;select 'something' private stash (second option dropdown)
	;Sleep 500
	;MouseMove 894, 160
	;Sleep 1000
	;Send {LButton}
	;Sleep 1000
	;MouseMove 894, 184
	;Sleep 1000
	;Send {LButton}
	;Sleep 500

	;select the resources tab, grab 4 bmats
	Sleep 500 
	MouseMove 708, 160
	Sleep 500
	Send {LButton}
	Sleep 500
	MouseMove 688, 293
	Sleep 500
	
	; grab 4 bmats
	Send {Shift Down}
	Sleep 500
	Send {LButton}
	Sleep 5000
	Send {Shift Up}
	Sleep 500
	Send {LButton}
	Sleep 3000

	; unpack material crates
	Sleep 500
	MouseMove 350,350
	Sleep 500
	Send {RButton}
	Sleep 1000
	MouseMove 365,424
	Sleep 1000
	Send {LButton}
	Sleep 1000
	
	; exit depot
	Send {E}

	; move BACKWARD to factory
	Sleep 500
	Send {S Down}
	Sleep 1400
	Send {S Up}
	Sleep 1700
	Send {W Down}
	Sleep 400
	Send {W Up}
	Sleep 500

	;PublicQueueButton 830,160
	;MedicalSuppliesButton 590,160
	;ShirtsButton 700,200
	;DeliverPublicQueueButton 1050,190
	;PersonalQueueButton 785,160
	;Make/CancelMedicalButton 1055,455
	;MedicalQueueSelectDropDown 825,462
	;SwitchMedicalToPublicButton 830,488	
	
	;open fac
	Sleep 500
	Send {E}
	Sleep 500

	;switch to medical
	Sleep 500
	MouseMove 590,160
	Sleep 500
	Send {LButton}
	Sleep 500

	;ensure we are on personal queue
	Sleep 500
	MouseMove 785,160
	Sleep 500
	Send {LButton}
	Sleep 500

	;select shirtsx4
	Sleep 500
	MouseMove 700,200
	Sleep 500
	Send {LButton}
	Sleep 200
	Send {LButton}
	Sleep 200
	Send {LButton}
	Sleep 200
	Send {LButton}
	Sleep 200
	Sleep 500

	;start queue
	Sleep 500
	MouseMove 1055,455
	Sleep 500
	Send {LButton}
	Sleep 500

	;switch medical production queue to public
	;Sleep 500
	;MouseMove 825,462
	;Sleep 500
	;Send {LButton}
	;Sleep 500
	;MouseMove 830,488
	;Sleep 500
	;Send {LButton}
	;Sleep 500

	;wait for shirt cook - 4 shirts is 3 minutes 50 seconds
	Sleep 500
	Send {E}
	Sleep 360000
	Send {E}
	Sleep 500

	;ensure we are on public queue
	;Sleep 500
	;MouseMove 830,160
	;Sleep 500
	;Send {LButton}
	;Sleep 500

	;retrieve top item on public queue
	;Sleep 500
	;MouseMove 1050,190
	;Sleep 500
	;Send {LButton}
	;Sleep 1000

	;switch to medical
	Sleep 500
	MouseMove 590,160
	Sleep 500
	Send {LButton}
	Sleep 500

	;ensure we are on personal queue
	Sleep 500
	MouseMove 785,160
	Sleep 500
	Send {LButton}
	Sleep 500

	;retrieve queue
	Sleep 1500
	MouseMove 1055,455
	Sleep 500
	Send {LButton}
	Sleep 500
	Send {LButton}
	Sleep 1000
	Send {LButton}
	Sleep 1000
	Send {LButton}
	Sleep 500
	Send {LButton}
	Sleep 1000
	Send {LButton}
	Sleep 1000

	;switch to medical
	Sleep 500
	MouseMove 590,160
	Sleep 500
	Send {LButton}
	Sleep 500

	;ensure we are on personal queue
	Sleep 500
	MouseMove 785,160
	Sleep 500
	Send {LButton}
	Sleep 500

	;select shirtsx1
	Sleep 500
	MouseMove 700,200
	Sleep 500
	Send {LButton}
	Sleep 1000

	;start queue
	Sleep 100
	MouseMove 1055,455
	Sleep 1000
	Send {LButton}
	Sleep 500

	;wait for shirt cook - 1 shirts is 1 minutes 30 seconds
	Sleep 500
	Send {E}
	Sleep 100000
	Send {E}
	Sleep 500

	;switch to medical
	Sleep 500
	MouseMove 590,160
	Sleep 500
	Send {LButton}
	Sleep 500

	;ensure we are on personal queue
	Sleep 500
	MouseMove 785,160
	Sleep 500
	Send {LButton}
	Sleep 500


	;retrieve queue
	Sleep 1500
	MouseMove 1055,455
	Sleep 500
	Send {LButton}
	Sleep 500
	Send {LButton}
	Sleep 1000
	Send {LButton}
	Sleep 1000
	Send {LButton}
	Sleep 1000
	Send {LButton}
	Sleep 1000


	;drop factory UI
	Sleep 500
	Send {E}
	Sleep 1000


	; move FORWARD to storage depot
	Sleep 500
	Send {W Down}
	Sleep 1200
	Send {W Up}
	Sleep 1100
	Send {S Down}
	Sleep 400
	Send {S Up}
	Sleep 500


	;open storage depot
	Sleep 500
	Send {E}
	Sleep 500
}

F12::
Pause, Toggle