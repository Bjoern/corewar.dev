;redcode
;name Scarlet Knight
;author inversed
;strategy Tournament Weekend 2026 entry
;strategy Stone/vamp + imp
;assert (CORESIZE==8000) && (MAXPROCESSES==8000)
;date 2026.11.15

; Vamp
step    equ     17
time    equ     909
za      equ     hit-step*time
zb      equ     hit+step*time

; Clear
gate    equ     -10
stream  equ     4822

; Pit
pa      equ     15
pb      equ     91
pitb    equ     7338

; Imp
istep   equ     2667

; Boot
stnlen  equ     8
pitlen  equ     4
ilen    equ     4
bds     equ     3529
bdp     equ     bds+47
bdf     equ     3650
bdi     equ     5899
iofs    equ     592
dpit    equ     0

fang    equ     s0+bdf-bds
x0      equ     boot

        ; Boot
boot    mov       kill      ,     x0+bds+6+step
        mov       ifang     ,     x0+bdf
        mov       imp       ,     x0+bdi+iofs
        spl       1         ,     0
        spl       1         ,     0
        mov     < bpsf      ,   < bps
        mov     < bpsf      ,   < bps
        mov     < pit       ,   < bpp
bps     spl     @ 0         ,     x0+bds+stnlen
        mov     < is0       ,   < bpi
bpi     jmp     @ 0         ,     x0+bdi+ilen
bpp     dat     # 0         ,   # x0+bdp+pitlen-dpit

        ; Pit and fang
pit     spl       0         ,     pitlen
        spl      -1         ,     0
        mov       pa        ,   <-pb
        jmp      -3         ,   < pitb
ifang   jmp       bdp-bdf   ,     0

        ; Imp launcher
is0     spl       1         ,     ilen
        spl       2         ,     0
iptr    jmp     @ 0         ,     is0+iofs
        add     # istep     ,     iptr
imp     mov       0         ,     istep

        ; Misc
kill    dat     < gate-1    ,   < 2667
bpsf    dat     # 0         ,   # s0+stnlen

        ; Stone / vamp -> clear
s0      spl       0         ,   < gate
        add       inc       ,     ptr
ptr     mov     < za        ,     zb
        mov       fang      ,   @ fang
        sub       inc       ,     fang
hit     jmp     @ 0         ,    -4
inc     mov       step      ,   <-step
        djn      -1         ,   < stream

end     boot
