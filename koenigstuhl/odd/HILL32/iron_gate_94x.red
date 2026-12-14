;redcode-94x
;name Iron Gate
;author Wayne Sheppard
;strategy cmp scanner-SPL/JMP-Gate
;assert 1
;       CORESIZE==55440

dist equ 121
scan equ dist*2

     add off,@x
loc  cmp dist-1,-1
     slt #14,@x
     djn.f -3,<27000
     mov j,@loc
x    mov s,<loc
     sub new,@x
     jmn loc,loc-1
s    spl #5555,<1-dist
     mov 2,<-2
j    jmp -1
new  dat <0-dist,<0-dist-1
off  dat #scan,#scan

end

