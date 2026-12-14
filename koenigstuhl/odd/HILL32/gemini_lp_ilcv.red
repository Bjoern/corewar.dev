;redcode-lp
;name Gemini LP ilcv
;author Steve Gunnell
;strategy Glue 2 tiny warriors together
;strategy Looks like a paper and a scanner
;assert CORESIZE==8000

MARK	equ	>698

start	spl	B0	,MARK
;    Warrior A
A0:	
; Block 186 source stencil-aara.red 
	MOV.AB	#18	,#0
	MOV.I 	}1891	,<1291
	ADD.F 	{0	,}0
	MOV.I 	<-3	,{3
	JMN.B 	$-3	,$-4
	SPL.F 	>-5	,<1872
	JMZ.B 	$-1930	,*0
	DAT.F 	$0	,$0

   for 25
       dat.f $0		,$0
   rof

;    Warrior B
B0:
; Block 82 source trefoil-aaae.red 
	ADD.AB	#-34	,$3
	JMZ.F 	$-1	,@2
	MOV.I 	$5	,@1
	MOV.I 	$2	,<-3040
	JMN.F 	$-4	,$-4
	SPL.F 	#0	,{0
	MOV.I 	@10	,<-1
	JMP.F 	$-1	,$0

   for (MAXLENGTH-CURLINE) 
       dat.f $0		,$0
   rof

end	start

