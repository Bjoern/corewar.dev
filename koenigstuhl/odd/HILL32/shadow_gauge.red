;name Shadow Gauge
;author bstag
;strategy ICWS'88: booted B-field scanner with an SPL decoy and a DAT/DJN clear.
;assert CORESIZE==8000
b0sLoop ADD #1429, b0cPtr
b0sTest JMZ b0sLoop, @b0cPtr
b0sHitA MOV iBack, @b0cPtr
b0sHitB MOV b0cHead, <b0cPtr
b0sFix ADD #1, b0cPtr
b0sBack JMN b0sLoop, b0sLoop
b0cHead SPL 0, 0
b0cMov MOV b0cBomb, <b0cPtr
b0cJmp DJN b0cMov, <b0sLoop+2637
b0cBomb DAT #0, #-10
b0cPtr DAT #0, #5030
iBack JMP -1, 0
begin MOV b0sLoop, b0sLoop+6180
MOV b0sTest, b0sTest+6180
MOV b0sHitA, b0sHitA+6180
MOV b0sHitB, b0sHitB+6180
MOV b0sFix, b0sFix+6180
MOV b0sBack, b0sBack+6180
MOV b0cHead, b0cHead+6180
MOV b0cMov, b0cMov+6180
MOV b0cJmp, b0cJmp+6180
MOV b0cBomb, b0cBomb+6180
MOV b0cPtr, b0cPtr+6180
MOV iBack, iBack+6180
JMP b0sLoop+6180, 0
SPL -1, -9
SPL -2, 1
SPL -3, 1
SPL -4, 1
SPL -5, -9
SPL -6, 1
SPL 0, 1
SPL -1, 1
SPL -2, -9
SPL -3, 1
SPL -4, 1
SPL -5, 1
SPL -6, -9
SPL 0, 1
SPL -1, 1
SPL -2, 1
SPL -3, -9
SPL -4, 1
SPL -5, 1
SPL -6, 1
SPL 0, -9
SPL -1, 1
SPL -2, 1
SPL -3, 1
END begin
