;redcode-94nop
;name Iron Gate
;author Wayne Sheppard
;strategy .8c SPL/JMP
;strategy v1 - 1993
;strategy v2 - 2026 .8c and new constants
;assert CORESIZE == 8000 && MAXPROCESSES == 8000

dist equ 49
scan equ dist*2
start add.f off,@x
loc sne.i dist-1,-1
add.f off,@x
seq.i *loc,@loc
slt.ab #finish-start+1,@x
djn.f start,<6600
mov.i j,@loc
x mov.i s,<loc
sub.f new,@x
jmn.b loc,loc-1
s spl.b 0,<1-dist
mov.i 2,<-2
j jmp.b -1,0
new dat.f <-dist,<-dist-1
off dat.f #scan,#scan
finish
end start

