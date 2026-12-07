;redcode-94nop
;name Nova
;author lain
;strategy rusty variant
;date 2026-02-13
;version for Retro Computer Festival Tournament Weekend 2026 finalized on 2026-11-15
;assert 1

ORG scn

offset equ 129%200

ptr gate	dat	last+24%200,clr
stun	spl	#-gate+last+3,-ptr+kill
clr	spl	#-gate+last+3,#-ptr+stun
	mov	@ptr,}gate
	mov	@ptr,}gate

	djn.f	-2,<7500
kill	dat	#-gate+last+3,-ptr+kill2
last kill2	dat	<2667,<5334

	for 29%30
	dat 0,0
	rof

startp equ 1047
step equ 2255
hop equ 16%30
steps	spl	#step,#step
loop	add.f	steps,ptr2
scn	sne.i	*ptr2,@ptr2
	djn.f	loop,@ptr2
	add.a	#-(offset),ptr2
	mov clr,>ptr2
	mov clr,>ptr2
	mov <last+1,{ptr2
	djn -3,#(-gate+last+1)
ptr2	jmp @startp+hop,{startp
