;redcode-lp
;author inversed
;name Photon Storm
;strategy paper + hopper
;assert (CORESIZE==8000) && (MAXPROCESSES==8)

; Paper
copy    equ     33
zofs    equ     5187
dec     equ     7686

; Hopper
ofs1    equ     5322
clr1    equ     5506

; Boot
lpap    equ     5
lhop    equ     3
bdp     equ     5541
bdf1    equ     3862
bdf2    equ     7544

x0      equ from
org     boot

from    mov # copy  ,   # 2
loop    mov < from  ,   { to
        jmn   loop  ,     from
        spl   from  ,   } dec
to      jmz   zofs  ,   * 0

boot    mov < bpp   ,   { bpp
        spl   3     ,     0
        spl   2     ,     0
        mov < bpp   ,   { bpp
        mov < bpp   ,   { bpp
        mov < bpf1  ,   { bpf1
        mov < bpf2  ,   { bpf2

bpp     jmn   x0+lpap+bdp   ,   < from+5

gofog   spl   bpf2          ,     0
bpf1    jmp   x0+lhop+bdf1  ,     data1+1
bpf2    jmp   x0+lhop+bdf2  ,     data2+1

silk1   mov   data1         ,     ofs1+data1
        mov { silk1         ,   { data1
data1   jmp } ofs1          ,   { clr1

silk2   mov   data2         ,     ofs1+data2
        mov { silk2         ,   { data2
data2   jmp } ofs1          ,   { clr1
