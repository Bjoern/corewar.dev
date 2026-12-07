;redcode-lp
;name inner truth
;author bjoern guenzel
;strategy evolved from scratch, evolver optimized with the help of Claude
;lpevo-n2-m20-1-2
;lpevo.py n2-m20-1 (stopped); LP tournament candidate, no p-space opponents, no LDP/STP in the code
;vs the LP top 10/20/50/100/130 without p-space: 121.4 / 125.6 / 138.9 / 158.3 / 180.7 (1000 rounds)
;closest known warrior hippogriff - 3/19
;assert CORESIZE==8000
       DAT.F  *-3834, #   19
       JMN.B  $   -1, $  -37
       MOV.I  *-2229, @   18
       JMP.B  $-2448, < 3959
       SPL.BA $  925, >-2173
       SPL.B  $    3, } 2061
       JMP.B  >   -5, *   -9
       JMP.B  $    7, * -548
       MOV.I  { -518, @ 2034
start  ADD.F  {-2444, >   10
       MOV.I  <   -1, {    3
       JMN.AB $   -1, $   -2
       ADD.I  $ 3012, $    1
       SPL.B  >-3916, < 1888
       MOV.AB #   32, >    0
       MOV.I  <   -1, {    3
       JMN.B  $   -1, $   -2
       SPL.BA $   -3, } 2321
       JMZ.B  @-3130, *    0
       end start

