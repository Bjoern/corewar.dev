;redcode-94
;name Escapement
;author bstag
;strategy Pinion's two looping papers plus one process running a one-pass scanner
;strategy (public lp-selfhit-scanner block: pair mode, SPL/JMP stun, STEP 28, GAP 14)
;strategy that stuns what it finds and ends in a backward DAT clear.
;assert CORESIZE==8000
        ORG go
go      SPL.B b0adv, 0
start   SPL.B   c2, <4824
s1      MOV.AB  #20, #7
c1      MOV.I   <s1, {d1
x1      MOV.I   >7999, }995
        SUB.F r1, x1
        JMN.B   c1, s1
r1      SPL.B   @s1, >725
d1      JMZ.B   $4466, *0
        FOR     2
        DAT.F   0, 0
        ROF
s2      MOV.AB  #24, #7
c2      MOV.I   <s2, {d2
x2      MOV.I   >7832, {4455
        ADD.F x2, x2
        JMN.B   c2, s2
r2      SPL.B   @s2, >7524
d2      JMZ.B   $6393, *0
        FOR 16
        DAT.F 0, 0
        ROF
b0adv ADD.F $13, $1
b0look SEQ.F $7984, $7998
b0grd SLT.AB #29, $-1
b0lb DJN.F $-3, $-2
b0s1 MOV.I $11, *-3
b0s2 MOV.I $10, @-4
b0s3 MOV.I $7, {-5
b0s4 MOV.I $6, <-6
b0back JMN.B $-8, $-8
b0feed SPL.B #0, $0
b0wipe MOV.I $2, <4
b0loop JMP.B $-1, $0
b0kill DAT.F #0, #-5
b0bomb SPL.B #29, $29
b0cur DAT.F #0, #-14
b0jbomb JMP.B $-1, $0
        END
