;redcode-94nop
;name Swan
;author S.Fernandes
;assert CORESIZE == 8000

        org    start

step    equ    110
gap     equ    16

inc     spl    #step        ,    <-step
loop    mov    {step        ,    <hit-step-gap
        mov    bomb         ,    @loop
        add    inc          ,    loop
hit     djn.f  loop         ,    <inc-step
clear   mov    bomb         ,    >loop-3
        djn.f  clear        ,    >loop-3
bomb    dat    <4001        ,    gap+1

        for    32
        dat    0            ,    0
        rof

istep   equ    2667

start   spl    inc
        spl    1
        spl    1
        spl    vector       ,    }0
        jmp    @vector      ,    }0

vector  jmp    imp+istep*1  ,    imp+istep*0
        jmp    imp+istep*3  ,    imp+istep*2
        jmp    imp+istep*5  ,    imp+istep*4
        jmp    imp+istep*7  ,    imp+istep*6

imp     mov.i  #1           ,    istep

