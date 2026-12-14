;redcode-94nop
;name Clairvoyance TW2026
;author inversed
;strategy Tournament Weekend 2026 entry
;strategy .80c prescan -> wipe -> .66c scan -> SSD clear
;assert (CORESIZE==8000) && (MAXPROCESSES==8000)
;date 2026.11.15

; Layout

gap1    equ     3
gap2    equ     3
gap3    equ     12
org     pre+1

; Scan

step    equ     20
hop     equ     11
safe    equ     16
zofs    equ     2053

; Prescan

phop    equ     12
zpre    equ     7338
over    equ     6
djs     equ     507

        ; Clear pointer
cptr    dat       zofs+hop  ,   zofs

    for gap1
        dat       0         ,   0
    rof

        ; Clear
bptr    dat       1         ,   safe
cs0     spl     # step+1    ,   step
clear   mov     * bptr      , > cptr
        mov     * bptr      , > cptr
        djn.f     clear     , } cs0

    for gap2
        dat       0         ,   0
    rof

        ; Scan
loop    add       cs0       ,   cptr
        sne     * cptr      , @ cptr
        djn.f     loop      , { cptr
        jmp       cs0       , < cptr

    for gap3
        dat       0     ,   0
    rof

        ; Prescan
pre     add       pinc  ,   pptr
pptr    sne       zpre  ,   zpre + phop
        add       pinc  ,   pptr
        sne     * pptr  , @ pptr
        djn.f     pre   , < djs
wipe    mov       cs0   , } pptr
        djn       wipe  , # phop + over
pinc    jmp       loop  ,   loop
