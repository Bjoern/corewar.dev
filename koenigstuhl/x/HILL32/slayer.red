;redcode-94x
;name Slayer
;author S.Fernandes
;strategy scanner
;assert CORESIZE == 55440

        org     slayer

step    equ     4357
offset  equ     1-step
sep     equ     8

target  mov.b   slayer      ,    #speedup
wipe    mov     *bomb       ,    >target
loop    add     inc         ,    slayer
slayer  seq     }offset     ,    offset-sep
        djn.f   target      ,    @target
speedup jmn.a   loop        ,    target+1
inc     spl     #-step      ,    <-step
clear   mov     cleanup     ,    >clear-4
        djn.f   clear       ,    >clear-4
cleanup dat     <27721      ,    10

        for     3
        dat     0           ,    0
        rof

bomb    spl     #0          ,    <27721
        end

