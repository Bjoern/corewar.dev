;redcode
;author inversed
;name Plasmograph
;strategy Tournament Weekend 2026 entry
;strategy Blur-style scanner
;assert CORESIZE == 8000
;date 2026.11.15

; Scanner
step    equ     1656
time    equ     996
hop     equ     10
cptr    equ     2
ktype   equ     0
gap     equ     5
gate    equ     8
stream  equ     5271
atk0    equ     1633
s0      equ     -step*time
ptrdist equ     9+gap

; Boot
bdist   equ     2*2176+2
x0      equ     (-CURLINE)
sfrom   equ     kill+1

        ; Boot
boot    mov     <      sfrom , < sto
        mov     <      sfrom , < sto
        mov     <      sfrom , < sto
        mov     <      sfrom , < sto
        mov     <      sfrom , < sto
        mov     <      sfrom , < sto
        mov     <      sfrom , < sto
sto     spl       x0+bdist+3 ,   x0+bdist+10
        mov     <      sfrom , < sto
        mov     <      sfrom , < sto
        mov     #       atk0 ,   x0+bdist+1+ptrdist
        mov     <      sfrom , < sto
        dat     #          0 , # 0

        ; Scanner
inc     add     <       step , < step
top     mov             bomb , < ptrdist
a       add              inc ,   scan
scan    cmp           s0+hop ,   s0
        mov             scan , @-3
        jmn              top , @-3
bomb    spl                0 , <-gate
        mov             kill , < bomb-cptr
        djn               -1 , < stream
kill    dat     <    -gate-1 , < 2667

end     boot
