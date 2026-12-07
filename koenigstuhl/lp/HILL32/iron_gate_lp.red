;redcode-lp
;name Iron Gate LP
;author Wayne Sheppard
;assert CORESIZE == 8000 && MAXPROCESSES == 8

dist equ 49
scan equ dist*2

start add.f off,@x
loc   sne.i dist-1,-1
      add.f off,@x
      sne.i *loc,@loc
      djn.f start,<7000
      slt.ab #finish-start+1,@x
      jmp.b start
      mov.i j,@loc
      mov.i s,<loc
x     mov.i s,<loc
      sub.f new,@x
      jmn.b loc,loc-1

s     spl.b 0,<1-dist
      mov.i 2,<-2
j     jmp.b -2,0
new   dat.f <-dist,<-dist-2
off   dat.f #scan,#scan

finish
end start

