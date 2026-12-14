;redcode-94
;name Spindle
;author bstag
;strategy Two looping papers whose scatter strides are both tied to their own restart
;strategy cells (one subtracts, one adds), so neither scatter simply doubles.
;strategy Constants from our own random search and hill-climb against the lp hill.
;assert CORESIZE==8000
        ORG     start
start   SPL.B   c2, <4909
s1      MOV.AB  #21, #7
c1      MOV.I   <s1, {d1
x1      MOV.I   {1017, >7999
        SUB.F r1, x1
        JMN.B   c1, s1
r1      SPL.B   @s1, >5029
d1      JMZ.B   $7800, *0
        FOR     14
        DAT.F   0, 0
        ROF
s2      MOV.AB  #25, #7
c2      MOV.I   <s2, {d2
x2      MOV.I   }7440, {2795
        ADD.F r2, x2
        JMN.B   c2, s2
r2      SPL.B   @s2, >2900
d2      JMZ.B   $2250, *0
        END
