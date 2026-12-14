INCLUDE Irvine32.inc

EXTERN ballX:BYTE, ballY:BYTE
EXTERN p1Y:BYTE, p2Y:BYTE, currentRow:BYTE

EXTERN p1Score:BYTE, p2Score:BYTE
EXTERN scoreText:BYTE, timerText:BYTE
EXTERN remainingSeconds:DWORD

PUBLIC DrawBall, EraseBall
PUBLIC DrawPaddles, ErasePaddles

PUBLIC DrawScore, DrawTimer

.code
                                                                                                 ; Erase old ball position
EraseBall PROC USES eax edx

    mov dh, ballY
    mov dl, ballX
    call Gotoxy

    mov al, ' '
    call WriteChar

    ret
EraseBall ENDP

                                                                                             ; Draw ball at current position
DrawBall PROC USES eax edx

    mov dh, ballY
    mov dl, ballX
    call Gotoxy

    mov al, 'O'
    call WriteChar

    ret
DrawBall ENDP

                                                                                      ; Draw both paddles
DrawPaddles PROC USES eax ecx edx
    
                                                                                      ; Draw Player 1 paddle
    mov al, p1Y
    mov currentRow, al
    mov ecx, 4

DrawP1:
    mov dh, currentRow
    mov dl, 8
    call Gotoxy
    mov al, '|'
    call WriteChar
    inc currentRow
    loop DrawP1

                                                                                         ; Draw Player 2 paddle
    mov al, p2Y
    mov currentRow, al
    mov ecx, 4

DrawP2:
    mov dh, currentRow
    mov dl, 71
    call Gotoxy
    mov al, '|'
    call WriteChar
    inc currentRow
    loop DrawP2

    ret
DrawPaddles ENDP

                                                                                       ; Erase both paddles
ErasePaddles PROC USES eax ecx edx

                                                                                       ; Erase Player 1 paddle
    mov al, p1Y
    mov currentRow, al
    mov ecx, 4

EraseP1:
    mov dh, currentRow
    mov dl, 8
    call Gotoxy
    mov al, ' '
    call WriteChar
    inc currentRow
    loop EraseP1
                                                                                                ; Erase Player 2 paddle
    mov al, p2Y
    mov currentRow, al
    mov ecx, 4

EraseP2:
    mov dh, currentRow
    mov dl, 71
    call Gotoxy
    mov al, ' '
    call WriteChar
    inc currentRow
    loop EraseP2

    ret
ErasePaddles ENDP


DrawScore PROC USES eax edx

                                                                                              ; Player 1 score
    mov dh, 4
    mov dl, 8
    call Gotoxy

    mov edx, OFFSET scoreText
    call WriteString

    movzx eax, p1Score
    call WriteDec
        
                                                                                         ; Player 2 score
    mov dh, 4
    mov dl, 65
    call Gotoxy

    mov edx, OFFSET scoreText
    call WriteString

    movzx eax, p2Score
    call WriteDec

    ret
DrawScore ENDP

                                                                                     ; Display remaining match time
DrawTimer PROC USES eax edx

    mov dh, 4
    mov dl, 34
    call Gotoxy

    mov edx, OFFSET timerText
    call WriteString

    mov eax, remainingSeconds
    call WriteDec

                                                                                ; Clear any leftover character
    mov al, ' '
    call WriteChar

    ret

DrawTimer ENDP


END