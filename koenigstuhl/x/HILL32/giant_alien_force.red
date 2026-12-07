;redcode-94x
;name Giant Alien Force
;author inversed
;strategy Tournament Weekend 2026 entry
;strategy Stone + mirrored imp launcher
;assert (CORESIZE==55440)
;date 2026.11.14

; Stone
zofs1   equ     0+step
zofs2   equ     3-h-step
step    equ     2459*10
h       equ     16
cptr    equ     inc-5

; Boot
bd1     equ     31902   ; stone
bd2     equ     35996   ; implauncher
iofs    equ     32197   ; imps
ipd     equ     6285    ; imps ptr

x0      equ     inc
org     boot

inc     spl     # step  ,    -step   
ptr     mov     { zofs1 ,   > zofs2
        mov       bomb  ,   @ ptr
        add       inc   ,     ptr
        djn.f     ptr   ,   * ptr
        mov       bomb  ,   > cptr
        djn.f    -1     ,   > cptr
bomb    dat     { 2     ,     h

boot    mov       iptr  ,     x0+ipd
        mov       imp   ,   * x0+ipd
        mov       imp   ,   @ x0+ipd
        spl       1     ,     0
qt1     spl       1     ,     0
        mov     < bp1f  ,   { bp1
        mov     < bp1f  ,   { bp1
        mov     < bp2   ,   { bp2

        spl     * bp1           ,     0
bp1     djn       x0+bd1+8      ,   # 1
bp2     jmp       x0+bd2+4      ,     ihead+4

ihead   spl     # 0             ,     0
bp1f    spl       2             ,     bomb+1
        jmp     } ihead+ipd-bd2 ,   } ihead+ipd-bd2
        jmp     > ihead+ipd-bd2 ,   > ihead+ipd-bd2

iptr    dat       iofs          ,     iofs+CORESIZE/2
imp     mov.i   # CORESIZE/2+1  ,   * 0
