;redcode-94
;name Burin
;author bstag
;assert CORESIZE==8000
;strategy Oneshot: an unrolled sne scan (three checks per loop, step 2234,
;strategy pointers 2001 apart) finds the opponent, then a descending
;strategy spl/dat clear runs from just above it, two writes per loop.
        ORG     scan
scan    add.f  inc, ptr
ptr     sne.i  100, 2101
        add.f  inc, ptr
        sne.i  *ptr, @ptr
        add.f  inc, ptr
        sne.i  *ptr, @ptr
        jmp    scan
        jmz.f  useb, *ptr
        mov.ab ptr, ptr
useb    mov.b  ptr, gate
        sub.ab #10, gate
clr     spl    #0, 0
cl      mov.i  bmb, <gate
        mov.i  bmb, <gate
        djn.b  cl, #3995
        mov.i  dbmb, bmb
        jmp    cl
bmb     spl    #0, -8
dbmb    dat    0, -8
gate    dat    0, -8
inc     dat    #2234, #2234
        END
