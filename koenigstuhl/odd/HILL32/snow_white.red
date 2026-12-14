;redcode
;name Snow White and the Seven Dwarfs
;author Campbell Fraser
;assert 1

	SPL Doc-1
Snow	MOV Bomb, <SnowAim 
	JMP -1, <SnowAim
Bomb	DAT #(Snow - SnowAim - 1)
	DAT 0, 0
        DAT 0, 0               ; #3 Happy
	SPL Grumpy-1
Doc	MOV 3, @4
	ADD #1616, 3
	JMP -2
	DAT 0, 0
	SPL Happy-1, #1616
Grumpy	MOV 3, @4
	ADD #1616, 3
	JMP -2
	DAT 0, 0
	SPL Sleepy-1, #2000
Happy	MOV 3, @4
	ADD #1616, 3
	JMP -2
	DAT 0, 0
	SPL Bashful, #4000
Sleepy	MOV 3, @4
	ADD #1616, 3
	JMP -2
	DAT 0, 0
	DAT 0, #6000
        DAT 0, 0
SnowAim DAT 0, Snow-2
        DAT 0, 0
Bashful SPL Sneezy
        SPL Imp+2667
Imp     MOV 0, 2667
Sneezy  JMP Imp+2667+2667
Dopey   DAT 0, 0
	DAT 0, 0
	DAT 0, 0
	DAT 0, 0
	DAT 0, 0
	DAT 0, 0
	DAT 100, 100	
	DAT 100, 100	
	DAT 100, 100	
	DAT 100, 100	
	DAT 100, 100	
	DAT 100, 100	
	DAT 100, 100	
	DAT 100, 100	
	DAT 100, 100	
	DAT 100, 100










