;redcode
;name Coil 31
;author bstag
;strategy ICWS'88: 31-point vector-launched imp spiral with an early one-step imp tail 256 cells away.
;assert CORESIZE==8000
tail EQU (frontImp+256)
begin MOV tailCode, tail
SPL tail, 0
front SPL 1, 0
SPL 1, 0
SPL 1, 0
SPL 1, 0
SPL 1, 0
SPL frontAdd, 0
JMP @frontVec, 0
frontAdd ADD #3871, frontVec
frontVec DAT #0, #(frontImp-frontVec)
tailCode MOV 0, 1
frontImp MOV 0, 3871
END begin
