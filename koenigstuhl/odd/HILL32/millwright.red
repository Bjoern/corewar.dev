;redcode-94x
;name Millwright
;author bstag
;strategy The tuned fan boot with a stone-to-clear handoff outside the silk copy lanes.
;assert 1
;       CORESIZE==55440
        ORG fan
fan     SPL.B 1, 0
        SPL.B 1, 0
        SPL.B 1, 0
        MOV.I <pv, {pv
        MOV.I <sv, {sv
        MOV.I <sv, {sv
sv      SPL.B stone-sv+5669, stone-sv+16
        SPL.B *sv, 0
        SPL.B *sv, 0
        SPL.B *sv, 0
pv      JMP.B silk-pv+863, silk-pv+8
stone   SPL.B #7806, #7806
bombing MOV.I bomb, @bomb
        MOV.I bomb, *bomb
        ADD.F stone, bomb
        DJN.B bombing, #1200
        MOV.I switch, bombing
clear   MOV.I kill, >stone
        JMP.B clear, 0
switch  JMP.B clear-bombing, 0
bomb    DAT.F #6235, #2332
kill    DAT.F #0, #silk-stone
silk    SPL.B 9408, 0
        MOV.I >silk, }silk
        ADD.A #5184, seed
        MOV.F seed, silk
        JMP.B silk, 0
seed    DAT.F #9408, #0
        END
