#NoEnv

SendMode Input
SetWorkingDir %A_ScriptDir%

SetKeyDelay, 0, 50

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
    MouseMove, 25, 60 ; Active Ship Location
    Sleep 300
    Send, {LButton}
    Sleep 300
    MouseMove, 230, 125 ; First icon in mining hold (do I need to select mining hold before this?)
    Sleep 300
    Send, {LButton}
    Sleep 300
    Send, {RButton}
    Sleep 500
    MouseMove, 260, 365 ; absolute location of 'select all' here?
    Sleep 300
    Send, {LButton}
    Sleep 300
    MouseMove, 230, 125 ; First icon in mining hold
    Sleep 300
    Send, {RButton}
    Sleep 500
    MouseMove, 260, 200 ; guesstimate of 'compress'
    Sleep 300
    Send, {LButton}
    Sleep 300
    MouseMove 125, 60 ; guesstimate of  docked 'compress' tab
    Sleep 300
    Send, {LButton}
    Sleep 300

    MouseMove 775, 430 ; 'compress' button on docked compress window
    Sleep 300
    Send, {LButton}
    Sleep 300

; target first two items in overlay
    MouseMove 950, 130 ; first entry in overlay
    Sleep 300
    Send, {Ctrl Down}
    Send, {LButton}
    Send, {Ctrl Up}

    MouseMove 950, 150 ; second entry in overlay  ; 20 is the estimated line size?
    Sleep 300
    Send, {Ctrl Down}
    Send, {LButton}
    Send, {Ctrl Up}

; wait for target lock
    Sleep 2500

; fire one laser at each target
    MouseMove 950, 130 ; first entry in overlay
    Sleep 300
    Send, {LButton}
    Sleep 300
    Send, {F1}
    MouseMove 950, 150 ; second entry in overlay  ; 20 is the estimated line size?
    Sleep 500
    Send, {LButton}    
    Sleep 300
    Send, {F2}

    ;Random rand, 190000, 200000 ; no boost
    ;Random rand, 120000, 135000 ; boost
    ;Random rand, 90000, 95000
    Random rand, 58000, 60000
    Sleep rand
}
return

F10::Pause,Toggle