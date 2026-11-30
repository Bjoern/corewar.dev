;redcode-94nop
;name Salusa Secundus
;author Stefan Kammann & Forge-AI
;strategy scanner: Razor by M.Janeczek (unmodified)
;strategy boot handoff: Spreader 2.0 (S.Adkins)
;assert (CORESIZE==8000) && (MAXPROCESSES==8000)

start   spl     m0_inc
        jmp     m1_sleep

m0_step1   equ     11
m0_step2   equ     22

m0_sentinel equ    m0_ammo-1

m0_ptr     dat     4913,     323

        for     m0_step1-4
        dat     0,           0
        rof

m0_ammo    spl     #1,          }1
m0_wipe    mov     m0_ammo,        <m0_ptr
        mov     >m0_ptr,        >m0_ptr
        jmn.f   m0_wipe,        >m0_ptr
m0_inc     sub.x   #-m0_step2-2,   -m0_step1-1
        sne     {m0_ptr,        <m0_ptr
        jmz.f   m0_inc,         <m0_ptr
        sne     m0_sentinel,    >m0_ptr
        mov.x   @m0_inc,        @m0_inc
        slt.b   @m0_inc,        #m0_tail+3-m0_ptr
        djn.f   m0_wipe,        @m0_inc
        djn     m0_inc,         #16
m0_tail    jmp     m0_inc,         {m0_wipe

m1_sleep   djn     m1_sleep,  #1
        jmp     1777

end     start
`
