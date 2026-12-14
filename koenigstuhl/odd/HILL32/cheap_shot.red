;redcode
;name Cheap Shot
;author Bjoern Guenzel
;strategy Oneshot for 2024 November '88 tournament
;strategy no time to fix the djn streams :-(
;assert 1

step    equ 110 ;sequence [110, 30, 10]
sdist   equ 25 ;scanning distance
check1  equ scan+2*step;first scanned location


cbmb    dat <2667,#cbmb-bptr
sbmb2   spl 0, #cbmb-bptr
clear   spl 0,#sbmb2-bptr
cloop   mov @bptr, <scan
        jmp cloop, <scan+4000  

steps   dat #2*step, #2*step

loop    add steps, scan
scan    cmp check1, check1+sdist
    	jmp clear, <3000
        djn loop, #500
bptr    jmp clear, #clear

        end loop
