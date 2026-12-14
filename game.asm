INCLUDE Irvine32.inc

EXTERN ballX:BYTE, ballY:BYTE
EXTERN ballDX:BYTE, ballDY:BYTE
EXTERN p1Y:BYTE, p2Y:BYTE
EXTERN p1Score:BYTE, p2Score:BYTE
EXTERN scoreHistory:BYTE
EXTERN pointCount:BYTE

PUBLIC MoveBall


.code


                                                                                        ; Update ball position and detect collisions
MoveBall PROC USES eax

                                                                                              ; Update horizontal position
    mov al, ballDX
    add ballX, al

                                                                                          ; Update vertical position
    mov al, ballDY
    add ballY, al

                                                                                                  ; Check top wall
    cmp ballY, 6
    ja CheckBottom

    mov ballDY, 1
    jmp CheckPaddles

CheckBottom:
                                                                                                      ; Check bottom wall
    cmp ballY, 21
    jb CheckPaddles

    mov ballDY, 255

CheckPaddles:

                                                                                                                   ; Check Player 1 paddle
    cmp ballX, 9
    jne CheckPlayer2

                                                                                                           ; Ball must be moving left
    cmp ballDX, 255
    jne CheckPlayer2

                                                                                                            ; Check whether ball is within paddle
    mov al, p1Y
    cmp ballY, al
    jb Player1Miss

    add al, 3
    cmp ballY, al
    ja Player1Miss

                                                                                                 ; Paddle collision: bounce right
    mov ballDX, 1
    jmp BallDone

Player1Miss:

                                                                                                           ; Player 2 gets a point
    inc p2Score
    call RecordScore

                                                                                                                      ; Reset ball
    mov ballX, 40
    mov ballY, 13
    mov ballDX, 1
    mov ballDY, 1

    jmp BallDone


CheckPlayer2:

    cmp ballX, 70
    jne BallDone

                                                                                                                  ; Ball must be moving right
    cmp ballDX, 1
    jne BallDone

                                                                                                           ; Check Player 2 paddle
    mov al, p2Y
    cmp ballY, al
    jb Player2Miss

    add al, 3
    cmp ballY, al
    ja Player2Miss

                                                                                                ; Paddle collision: bounce left
    mov ballDX, 255
    jmp BallDone

Player2Miss:

                                                                                                       ; Player 1 gets a point
    inc p1Score
    call RecordScore

                                                                                                                  ; Reset ball
    mov ballX, 40
    mov ballY, 13
    mov ballDX, 255
    mov ballDY, 1

BallDone:
    ret

MoveBall ENDP

                                                            ; Record both players' scores after every point
RecordScore PROC USES eax esi

                                                                                                                             ; Calculate row offset
    movzx esi, pointCount
    shl esi, 1

                                                                                                             ; Store Player 1 score
    mov al, p1Score
    mov scoreHistory[esi], al

                                                                                                           ; Store Player 2 score
    mov al, p2Score
    mov scoreHistory[esi+1], al

                                                                                                         ; Move to next history row
    inc pointCount

    ret
RecordScore ENDP

END