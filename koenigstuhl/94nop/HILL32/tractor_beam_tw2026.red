;redcode-94nop
;name Tractor Beam TW2026
;author inversed
;strategy Tournament Weekend 2026 entry
;strategy Clear-directing scanner with separate SSD-clear
;strategy and zooom-like speed trick
;assert (CORESIZE==8000) && (MAXPROCESSES==8000)
;date 2026.11.15

step    equ     (2*2244+1)*20
hop     equ     10
zofs    equ     step
dsafe   equ     10
ssafe   equ     20
djs     equ     3402

x0      equ     cptr
org     scan+1

cptr    dat       0     ,     0
        dat       0     ,     0

bptr    dat       1     ,     dsafe
cs0     spl     # djs   ,     ssafe
cloop   mov     * bptr  ,   > cptr
        mov     * bptr  ,   > cptr
        djn.f     cloop ,   } cs0
        jmp       cloop ,     0
        
        dat       0     ,     0

first   spl       cloop ,   } found
        mov.b     ptr   ,     cptr
scan    add       inc   ,     ptr
ptr     sne       zofs  ,     zofs+hop
        jmn.a     scan  ,     ptr
found   jmn.a     first ,     ptr
        jmp       cs0   ,     0
        
        dat       0     ,     0
        
inc     dat       step  ,     step
