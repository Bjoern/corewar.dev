;redcode-lp
;name Rodents
;author S.Fernandes
;strategy reoptimized ROUS paper
;assert CORESIZE == 8000

        org    loop

pstep   equ    6384
ipos    equ    1863
spos    equ    1205

paper   mov    #20          ,   #7
loop    mov    <paper       ,   {pboot
        mov    >ipos        ,   {spos
        add.f  <0           ,   >0
        jmn    loop         ,   *loop
        spl    @paper       ,   >1143
pboot   jmz    @pstep       ,   *0
        end

