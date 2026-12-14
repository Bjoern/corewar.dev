;redcode-lp
;name conflict
;author bjoern guenzel
;strategy evolved from scratch, evolver optimized with the help of Claude
;strategy lpevo.py n2-djn (stopped); LP tournament candidate, no p-space opponents, no LDP/STP in the code
;strategy vs the LP top 10/20/50/100/130 without p-space: 182.6 / 154.1 / 139.2 / 137.7 / 145.2 (1000 rounds)
;strategy closest known warrior achillu94 - 1/38
;assert CORESIZE==8000
       SEQ.I  $-3900, $   22
       DAT.I  #   -6, @ 2417
       SPL.B  *-2026, {  -23
start  SPL.B  $    9, @   -7
       DJN.A  #    0, <   -7
       SPL.BA $   13, > 1186
       DJN.F  # 3083, @  -15
       DJN.F  #-2657, @  -15
       MOV.I  >   10, @   17
       MOV.I  # 2820, $   73
       SPL.B  $ 1749, >-1930
       ADD.F  @ 2873, $ 1840
       MOV.I  # 2820, $    1
       DJN.A  #    0, <   -7
       SPL.BA $   16, > 1186
       DJN.F  # 3083, @  -15
       DJN.F  #-2657, $ 2902
       SEQ.I  $  -16, >   26
       DJN.B  $ 1749, >-1965
       ADD.F  @ 2907, $ 1840
       SNE.B  $ 1749, >    2
       ADD.F  @ 2873, $ 1840
       ADD.F  { 2907, $ 1840
       MOV.I  # 2820, $    1
       DJN.A  #    0, <   -7
       SPL.BA $   16, > 1186
       DJN.F  # 3000, @  -15
       DJN.F  #-2657, $ 2902
       SEQ.I  $  -16, >   26
       SPL.B  $ 1749, >-1965
       ADD.F  @ 2907, $ 1840
       ADD.F  { 2907, $ 1840
       MOV.I  # 2820, $    1
       SPL.B  $-2026, {   -6
       DJN.B  < 2903, #   -2
       MOV.I  >   10, @   17
       DJN.B  <  -14, {  -10
       SPL.B  $  618, }   26
       end start

