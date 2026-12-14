;redcode-94nop
;name Bloodthirst
;version 2
;version for Retro Computer Festival Tournament Weekend 2026 finalized on 2026-11-15
;author lain
;assert 1


version equ 92
for VERSION<94

;paper constants
papA equ 4145
bptr equ -132

spl 1
spl 1		;4 parallel processes
spl	@0,>papA	;launch paper
mov	}-1,>-1		;paper copy
mov.i	#1,<1		;attack imps
djn	-1,#bptr	;imp attack ptr
rof














































for VERSION>=94
       ORG         23
       JMP.B  *  -160, $   162     
       SPL.B  #     0, $     0     
       SPL.B  $    -1, {    -1     
       SPL.B  #  4000, }     1     
       JMN.A  #     0, #    -3     
       DAT.F  $     0, $     0     
       DAT.F  $     0, $     0     
       DAT.F  $     0, $     0     
       DAT.F  $     0, $     0     
       DAT.F  $     0, $     0     
       DAT.F  $     0, $     0     
       DAT.F  $     0, $     0     
       DAT.F  $  -162, $   162     
       DAT.F  $   162, $   162     
       DAT.F  $     0, $     0     
       DAT.F  $     0, $     0     
       DAT.F  $     0, $     0     
       DAT.F  $     0, $     0     
       DAT.F  $     0, $     0     
       DAT.F  $     0, $     0     
       DAT.F  $     0, $     0     
       DAT.F  $     0, $     0     
       DAT.F  $     0, $     0     
       MOV.I  $    15, @     4     
       SPL.B  $     1, > -2227     
       SPL.B  $     1, > -2227     
       SPL.B  $     1, > -2227     
       MOV.I  <    20, { -3850     
       MOV.I  <     2, <    -1     
       DJN.F  >    -2, < -2221     
       MOV.I  {     0, #     8     
       MOV.I  <  3831, @  3830     
       MOV.I  $     6, *     2     
       MOV.I  $     5, @     1     
       MOV.I  $  2945, @  1901     
       ADD.F  $  3839, $    -1     
       ADD.F  $  3837, >  3826     
       JMZ.F  $    -6, $  3825     
       JMP.B  *  1052, $ -1044     
       DAT.F  $     3, $   486     
       DAT.F  $     0, $     0     
       SPL.B  #     7, #    12     
       SPL.B  #     2, #    12     
       MOV.I  *    -4, >    -4     
       MOV.I  *    -5, >    -5     
       DJN.F  $    -2, <  -204     
       DAT.F  $     7, $     9     
       DAT.F  $     0, $     0     
rof
