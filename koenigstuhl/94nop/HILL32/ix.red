;redcode-94nop
;name Ix
;author Stefan Kammann & Forge-AI
;strategy scanner from Razor by Michal Janeczek (unmodified)
;strategy dispatcher reduced from He Scans Alone by P. Kline
;assert (CORESIZE==8000) && (MAXPROCESSES==8000)

start   spl     m0_inc
        jmp     m1_pick

; -- Modul 0: scan_hsaresume [scanner]  (HSA-Bauart-Resume-Scanner (Doppelketten, rollierender Resume ohne Pointer-Reset, Razor-Idiom))
; Quelle: Razor (id346) archiv/koenigstuhl/879_Razor.red
m0_step1   equ     18
m0_step2   equ     22

m0_sentinel equ    m0_ammo-1

m0_ptr     dat     4282,     273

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
        djn     m0_inc,         #15
m0_tail    jmp     m0_inc,         {m0_wipe

; -- Modul 1: dispatch_grenzwahl [dispatcher]  (Grenzwert-Dispatcher (slt-Ordnungsvergleich gegen Schranke waehlt genau einen Ast, kein Parallelstart, He-Scans-Alone-Selbstscan-Idiom))
; Quelle: He Scans Alone (id51) archiv/main/51_He_Scans_Alone.red, Z. 24-26 (Selbstscan-Weiche, reduziert)
m1_probe   dat     0,          0

m1_pick    slt.b   m1_probe,      #66
        jmp     4623
        jmp     5191

end     start

