;redcode-94
;name Spyglass
;author bstag
;assert 1
;       CORESIZE==55440
;strategy A scanner: looks at cells 31 apart and drops a DAT only on a
;strategy non-empty cell beyond its own code.
step    EQU     31
len     EQU     (fin+1-ptr)
        ORG     loop
ptr     DAT.F   #0, #len
bomb    DAT.F   #0, #0
loop    ADD.AB  #step, ptr      ; look a little further away
        JMZ.F   loop, @ptr      ; empty cell (both fields zero)? keep looking
        SLT.AB  #len, ptr       ; found something beyond our own code?
        JMP     loop            ;   no, it was us: keep looking
        MOV.I   bomb, @ptr      ;   yes: drop a DAT bomb on it
fin     JMP     loop
