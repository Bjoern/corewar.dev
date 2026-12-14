;redcode
;name Dragonfly 2026
;author S.Fernandes
;strategy oneshot
;assert CORESIZE == 8000

gap     equ     -13
step    equ     -321

cleanup dat     <2667       ,    #cleanup-x

        add     #13         ,    ptr

clr     spl     0           ,    cleanup-x
        mov     @x          ,    <ptr
        mov     @x          ,    <ptr
        mov     @x          ,    <ptr
        djn     clr+1       ,    <-70

inc     dat     <step       ,    <step

loop    add     inc         ,    ptr
ptr     cmp     step+gap    ,    step
x       jmp     clr-1       ,    clr
        djn     loop        ,    @ptr

        end     ptr

