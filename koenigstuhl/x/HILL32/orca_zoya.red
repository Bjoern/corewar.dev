;redcode-94x
;name Orca zoya
;author Steve Gunnell
;strategy Arctica style paper and stone
;strategy with a a quickbomb
;assert CORESIZE==55440

;kill Orca
;password xxjoapbevg


G0	equ	4
G1	equ	1
G2	equ	10

MARK	equ	50857

STEP	equ	51273
ST	equ	(51273*31760)
TRAIL	equ	7255

pAway	equ	27125

P1S1	equ	51134
P1S2	equ	49713
P1S3	equ	14220
P1A	equ	46512
P1B	equ	55174
P1C	equ	{36279

; stone
;type Baseline Plus
dGo	spl	#0	,#0
	spl	#STEP	,>0-STEP
	mov.i	{STEP	,{1-STEP
hit	add.f	-2	,-1
	djn.f	@0	,{-2
	dat.f	0	,0
cbomb	dat.f	0	,0

for G0
	dat.f	0	,0
rof

; Boot part 2 + paper
pGo	mov.i	cbomb	,@pBoo
	spl	1	,MARK*6
	spl	1	,MARK*7
	spl	1	,MARK*8
	mov.i	<sBoo	,{sBoo
sBoo	jmp	pAway	,P1+8
P1	spl	@0	, P1S1
	mov.i	}-1	, >-1
;type Neith (Sunset)
	spl	P1S2	,<4
	mov	>3	,}-1
	mov	3	,>P1A
	mov	2	,P1C
	djn.f	-4	,>4
	dat	<2667	,<5334

for G1
	dat.f	0	,0
rof

; quickbomb
Qo	equ	54732	; start offset
Qs	equ	45381	; bomb step
Qh	equ	(Qs/2)	; bomb half step
qbomb:
I for 4
	mov.i	>Qo+(Qs*I)-Qh	,>Qo+(Qs*I)
  rof
  	jmp	warr	,MARK

for G2
	dat	0	,0
rof

; Boot part 1
warr	spl	pGo	,MARK
	spl	}2	,MARK*2
	spl	1	,MARK*3
	spl	0	,MARK*4
	mov.i	<pBoo	,{pBoo
pBoo	spl	53246	,cbomb
for 1
	spl	*pBoo	,MARK*5
rof
	djn.f	*pBoo	,MARK*5

	end	qbomb

