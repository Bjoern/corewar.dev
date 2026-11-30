;redcode-94nop
;assert CORESIZE==8000
;name Caladan
;author Stefan Kammann & Forge-AI
;strategy scanner (after Discord by John Metcalf,
;strategy stone after The Marsupial Lion
;strategy by Christian Schmidt)

org start
start mov.i <-1240, {-1238
      mov.i <-1238, {-1236
      mov.i <-1236, {-1234
      jmp.b $32, <-1233
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      dat.f $0, $0
      add.f $12, $1
      sne.i $-402, $-412
      add.x $10, $-1
      seq.i *-2, @-2
      slt.a #28, $-3
      jmz.b $-5, #0
      mov.ab $-5, #4000
      mov.x #15, $9
      mov.i $4, <-2
      mov.i $3, <-3
      djn.a $-2, $6
      jmz.b $-11, $-12
      spl.b #-401, $-401
      mov.i $3, >-3
      djn.f $-1, {-4
end

