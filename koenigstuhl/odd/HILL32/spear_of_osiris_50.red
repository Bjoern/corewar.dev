;redcode-94nop
;name Spear of Osiris 50
;author S.Fernandes
;strategy paper with microwarriors
;assert CORESIZE == 8000

        org     qscan

qfac    equ     2051
qdec    equ     1452

qa      equ     (qfac*(qtab0-1-qptr)+1)
qb      equ     (qfac*(qtab0-qptr)+1)
qc      equ     (qfac*(qtab1-1-qptr)+1)
qd      equ     (qfac*(qtab1-qptr)+1)

qstep   equ     -7
qgap    equ     81
qtime   equ     22

; Generic qscan, had to drop two scan modules

qdecode mul.b   *q1         ,    qptr
q0      sne     <qtab0      ,    @qptr
q1      add.b   qtab1       ,    qptr
q2      mov     qtab1       ,    @qptr
qptr    mov     qtab1       ,    *qdec
        add     #qstep      ,    qptr
        djn     q2          ,    #qtime
        jmp     warr        ,    qc
qtab1   dat     qgap        ,    qd

qscan   sne     qptr+qdec*qb,    qptr+qdec*qb+qd
        seq     <qtab0      ,    qptr+qdec*(qb-1)+qd
        jmp     qdecode     ,    {qdecode
        sne     qptr+qdec*qa,    qptr+qdec*qa+qd
        seq     <qtab0-1    ,    qptr+qdec*(qa-1)+qd
        djn.a   qdecode     ,    {qdecode
        sne     qptr+qdec*qc,    qptr+qdec*qc+qc
        seq     <qtab1-1    ,    qptr+qdec*(qc-1)+qc-1
        jmp     qdecode     ,    {q1
        sne     qptr+qdec*qd,    qptr+qdec*qd+qd
        seq     <qtab1      ,    qptr+qdec*(qd-1)+qd-1
        jmp     qdecode     ,    qa
qtab0   jmp     warr        ,    qb

        for     3
        dat     0           ,    0
        rof

warr    spl     1           ,    <444
        spl     1           ,    <555
        spl     1           ,    <666
        mov     {microwr    ,    {mboot
mboot   djn     3274+1      ,    #1
        spl     1           ,    <777
        spl     1           ,    <888
        spl     1           ,    <999
        mov     <papera     ,    {pboot
pboot   djn.f   2000-4      ,    <1111

X	equ	2860
Y	equ	7948
stepa   equ     2794
stepb   equ     2326

papera  spl     stepa       ,    8
        mov     >papera     ,    }papera
; Neith (Sunset)
paperb  spl     stepb       ,    <4
        mov     >3          ,    }paperb
        mov     bomb        ,    >X
        mov     bomb        ,    }Y
        djn.f   paperb      ,    >4
bomb    dat     <2667	    ,    <5334

; Microwarriors
microwr spl     #8          ,    <mptr
        mov.i   #1          ,    <1
mptr    mov     4           ,    5592
        add     #5166       ,    mptr
        mov     microwr     ,    @mptr
        djn.f   @mptr       ,    <1107
        djn     -2          ,    #2512

        end

