;redcode-lp
;name Hell Kitty pqfc
;author Steve Gunnell
;strategy LP paper (ROUS) and quickbomb.
;assert CORESIZE==8000

;kill Hell Kitty
;password mffrqpxess

pstep	equ	6589 ; 6192
ipos	equ	4963 ; 5033
spos	equ	3470 ; 1319
size	equ	22 ; 22
guard	equ	1151 ; 83

paper	mov	#size	,#7
loop	mov	<paper	,{pboot
	mov	>ipos	,{spos
	add.f	<0	,>0
	jmn	loop	,*loop
	spl	@paper	,>guard
pboot	jmz	pstep	,*0

for 26
	dat.f	0	,0
rof

Qo	equ	4244	; start offset
Qs	equ	5134	; bomb step
Qh	equ	(Qs/2)	; bomb half step

qbomb	spl	loop	,<4000
I for 15
	mov.i	>Qo+(Qs*I)-Qh	,<Qo+(Qs*I)
  rof

      end    qbomb
