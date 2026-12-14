;redcode-94x
;name REAMer DX jbgc
;author Steve Gunnell
;strategy Dual variable configuration papers.
;strategy Baked in some anti-vamp and an imp spiral.
;strategy changed scan to a longer Q^3 qscan
;assert 1
;       CORESIZE==55440

;kill REAMer DX
;password nqjfxdlfiz

MARK	equ	34217
STEP1	equ	24903
STEP2	equ	40923
STEP3	equ	15652
HOP	equ	3220
R1	equ	(5+1)
IMPNUM	equ	(35873) ; 1
GAP	equ	17

warr	spl	start3	, }MARK*2
	spl	start2	, }MARK*3
	spl	1	, <MARK*4
	spl	1	, }MARK*5
	mov	-1	, 0 ; 7 ; 10
	spl	STEP1	, 0
	mov.i	>-1	, }-1
	mov.i	>-2	, }-2 ; 11
loop1:
spl    @0    ,>STEP2
mov.i  }-1   ,>-1 ; 3
	mov.i	bomb1	, }MARK*CURLINE
	mov.i	<-MARK	, <MARK*CURLINE ; 2
mov.i {loop1,<1
djn.f   @0,<IMPNUM+1 ; 19
bomb1:
	dat	>IMPNUM	, >IMPNUM+IMPNUM+1 ; 1

    for (20-CURLINE)
        dat.f   $0 , $0
    rof

start2:
	spl	2	, <MARK*4
	spl	2	, >1
	spl	1	, }MARK*5; 5 ; 6
loop2:
spl    @0    ,{STEP2
mov.i  }-1   ,>-1 ; 2
	mov.i	bomb2	, }MARK*CURLINE
mov.i {loop2,{1
jmp   IMPNUM+1,<MARK ; 4
bomb2:
	dat	<IMPNUM	, <IMPNUM+IMPNUM+1 ; 2
	dat.f	$0	, $0
imp	mov.i	#9	, iStep

       for   (41-CURLINE)
	dat.f $0        , $0
       rof

iStep	equ	38567
start3	spl	1	, }MARK*CURLINE
	spl	1	, }MARK*CURLINE
	spl	1	, }MARK*CURLINE
	spl	1	, }MARK*4
	spl	1	, }MARK*5
	spl	1	, }MARK*6 ; 8
	spl	2	, }MARK*CURLINE
	jmp	imp	, }MARK*CURLINE
	add.a	#iStep	, -1

	END	warr
