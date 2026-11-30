;redcode-94nop
;name Alnilam
;author Stefan Kammann & Forge-AI
;strategy scanner (body after Forgotten Lore II by
;strategy David Moore; q-decode: Azathoth, J.Metcalf)
;assert (CORESIZE==8000) && (MAXPROCESSES==8000)

org     qscan

qfac equ 163 ;!noopt (Gitter, aus lattice_sweep)
qdec equ 1228 ;!noopt (= 1 + qfac^-1 mod CORESIZE)
qgap    equ     -30          ;!opt -200 -20
qstep   equ     9            ;!opt 3 13
qtime   equ     15           ;!opt 8 30

qa      equ     (qfac*(qtab0-1-qptr)+1) ;!noopt
qb      equ     (qfac*(qtab0-qptr)+1)   ;!noopt
qc      equ     (qfac*(qtab1-1-qptr)+1) ;!noopt
qd      equ     (qfac*(qtab1-qptr)+1)   ;!noopt
qe      equ     (qfac*(qtab1+1-qptr)+1) ;!noopt
qf      equ     (qfac*(qtab2-qptr)+1)   ;!noopt

first equ (-117)
tptr  equ 218

flag  dat 0, 0
bite  jmp @tptr-first, first

   for 19
      dat 0,0
   rof

boot  mov.x #(trap-bite)-(tptr+1), bite+tptr+1
      mov.x #(trap-bite)-(tptr), }bp
      mov >tsrc, >tdest
      mov -5, }lj

loop  sub.x #-bite-1, bite
      mov  b2, *bite
lj    jmz.f boot, <bite
      mov  @-2, @bite
      jmz.f loop, flag
tdest jmp  clear, <6619

   for 12
      dat 0,0
   rof

gate  dat 25, 3987
      dat 0, 0
      dat <2667, 9
clear spl #11, {6568
      mov  -1, >gate
      mov *-1, }gate
      jmp  -2, <-3

   for 7
      dat 0,0
   rof

b2    djn.f #1, 1

   for 11
      dat 0,0
   rof

bp    spl #bite+tptr-1, <flag
trap  spl -1, <flag
      spl #4000, }1
tsrc  jmn.a #0-MAXPROCESSES, #-3
      dat 0, 0
      dat 0, 0

      dat 0, 0

qdecode mul.b   * q1        ,   qptr
q0      sne     < qtab0     , @ qptr
q1      add.b     qtab1     ,   qptr
q2      mov       qtab2     , @ qptr
qptr    mov       qtab2     , * qdec
        add     # qstep     ,   qptr
        djn       q2        , # qtime
        djn.f     boot      , < qc
qtab1   dat       4000      ,   qd
        dat       4000      ,   qe

qscan   sne     qptr+qdec*qe, qptr+qdec*qe+qe
        seq     < qtab1+1   , qptr+qdec*(qe-1)+qe-1
        jmp       qdecode   , } q1
        sne     qptr+qdec*qb, qptr+qdec*qb+qd
        seq     < qtab0     , qptr+qdec*(qb-1)+qd
        jmp       qdecode   , { qdecode
        sne     qptr+qdec*qf, qptr+qdec*qf+qd
        seq     < qtab2     , qptr+qdec*(qf-1)+qd
        jmp       qdecode   , } qdecode
        sne     qptr+qdec*qc, qptr+qdec*qc+qc
        seq     < qtab1-1   , qptr+qdec*(qc-1)+qc-1
        jmp       qdecode   , { q1
qtab0   djn.f     boot      , < qb
qtab2   dat       qgap      ,   qf

      end

