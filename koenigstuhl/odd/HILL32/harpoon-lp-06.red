;redcode-lp
;name Harpoon-LP-06
;author Wayne Sheppard
;assert 1
;       CORESIZE == 8000 && MAXPROCESSES == 8

org launch

scan add.ab #3137, #2511
     jmz.f scan, @scan
     slt.b scan, #span
     mov.i bomb, @scan
     jmp scan, <gate

bomb dat <2667, <5334
gate dat 0, -103

launch mov.i imp, imp+1494
     mov.i imp, imp+1494+2667
     mov.i imp, imp+1494+5334
     spl imp+1494
     spl imp+1494+2667
     spl imp+1494+5334
     jmp scan

imp  mov.i #2667, 2667
span equ imp-scan+1

end

