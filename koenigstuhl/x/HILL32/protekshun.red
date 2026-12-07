;redcode-94x
;name Protekshun
;author inversed
;strategy Tournament Weekend 2026 entry
;strategy Stone + imp
;strategy SpookyWench-style stone
;strategy Modified vortex launcher with a- and b- imps
;assert (CORESIZE==55440)
;date 2026.11.14

; Stone
step    equ     29815
hop     equ     39188
time    equ     8074
zofs    equ     hit-step*time
bofs    equ     224

; Imp launcher
istep   equ     34117   ; 13-pt imp
stream  equ     19958

; Boot
iofs1   equ     23534   ; b-imp offset
iofs2   equ     47182   ; a-imp offset
bds     equ     33180   ; stone boot distance
bdi     equ     42272   ; implauncher boot distance
slen    equ     5       ; stone length
ilen    equ     5       ; implauncher length

x0      equ     boot
org     boot

boot    mov       imp1              ,     x0+bdi+iofs1
        mov       imp2              ,     x0+bdi+iofs2
        mov       bomb              ,     x0+bds+(bomb-s0)+bofs
        mov     < s0                ,   { bps
        mov     < bps               ,   { bpi
        spl       1                 ,     0
        spl       1                 ,     0
        mov     < s0                ,   { bps
        mov     < bps               ,   { bpi
        spl       1                 ,     0
        mov      -1                 ,     0
bps     spl       x0+bds+slen       ,     inc+ilen
bpi     djn       x0+bdi+ilen       ,   # 15
        mov.f   # 0                 ,     bpi
        dat       0                 ,     0

inc     spl     # istep             ,     istep
        add       inc               ,     iptr
        spl       2                 ,   < inc+stream    
iptr    jmp       inc+iofs1-28*istep,     inc+iofs2-28*istep
e1      djn.f   @ iptr              ,   < inc+stream

imp1    mov.i   # 12                ,     istep
imp2    mov.i   # istep             ,   * 0

s0      spl     # 0                 ,     slen
        spl     # 0                 ,     0
loop    mov       bomb+bofs         ,   @ ptr
hit     add     # step              ,     ptr
ptr     djn.f     loop              ,   } zofs

bomb    dat       hop               ,   > 1
