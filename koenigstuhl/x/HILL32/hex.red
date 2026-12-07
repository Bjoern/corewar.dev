;redcode-94x
;name Hex
;author S.Fernandes
;strategy stone/paper
;assert CORESIZE == 55440


stepa   equ     18400
stepb   equ     12680
stepc   equ     15980

hloc    equ     19382
ploc    equ     47932

warr    mov     hBomb       ,    hBoot+hloc+hOff
        spl     2           ,    <1111
        spl     1           ,    <2222
        spl     1           ,    <3333
        mov     <hStone     ,    {hBoot
hBoot   djn     hloc        ,    #1
        spl     1           ,    <4444
        spl     1           ,    <5555
        spl     1           ,    <6666
        mov     <papera     ,    {pboot
pboot   djn.f   ploc        ,    <7777

papera  spl     stepa       ,    8
        mov     >papera     ,    }papera
paperb  spl     @0          ,    >stepb
        mov     }paperb     ,    >paperb
        mov     bomb        ,    <4312
        mov     {paperb     ,    <paperc
paperc  djn.f   @0          ,    }stepc
bomb    dat     <27721      ,    <2667

hStep   equ     26272
hDjn    equ     -108
hOff    equ     5

hStone  spl     #0          ,    6
        spl     #0          ,    0
hLoop   mov     hBomb+hOff  ,    @hPtr
hHit    add     #hStep*2    ,    hPtr
hPtr    mov     hBomb+hOff  ,    }hHit+hStep
        djn.f   hLoop       ,    {hDjn
hBomb   dat     hStep       ,    >1

