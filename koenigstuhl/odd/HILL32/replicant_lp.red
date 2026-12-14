;redcode-lp
;name Replicant--lp
;author S.Fernandes
;strategy paper
;assert CORESIZE == 8000

pstep   equ    3721
sstep   equ    2351

paper   mov    #11          ,   #9
loop    mov    <paper       ,   {pboot
        mov    bomb         ,   @2+sstep
        add    #sstep       ,   @loop+3
        mov    bomb         ,   @loop+1
        jmn    loop         ,   *loop
        spl    @paper       ,   >5371
pboot   jmz    @pstep       ,   *0
bomb    dat    <5334        ,   <2667

        end    loop

