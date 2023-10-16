#NoEnv

SendMode Input
SetWorkingDir %A_ScriptDir%

SetKeyDelay, 0, 50

CurrentIndex := 0
EstimatedLineSize = 42.5
    
; Core - F1
; Compression - F2

F9::
loop
{
    ; go to asteroid belt line items
    CurrentBeltYCoord := (EstimatedLineSize * CurrentIndex) + 225
    MouseMove 2300, CurrentBeltYCoord
    Sleep 300
    
    ; trigger warp all
    EstimatedWarpAll := CurrentBeltYCoord + 250
    Send, {RButton}
    Sleep 500
    MouseMove 2400, EstimatedWarpAll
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


    ; wait 22 minutes
    ;Sleep 1080000    
    ;Sleep 60000
    ; 10 pilots
    ;Sleep 1440000
    ; 5 Pilots
    Sleep 2440000


    ; disable core
    Send, {F1}
    Sleep 500

    ; wait 75 seconds minutes
    ; Sleep 85000
    Sleep 170000

    ; iterate index and go again
    CurrentIndex := CurrentIndex + 1

}
return

F10::Pause,Toggle