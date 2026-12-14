INCLUDE Irvine32.inc

GetTickCount PROTO STDCALL
includelib kernel32.lib

PUBLIC ballX, ballY
PUBLIC p1Y, p2Y, currentRow
PUBLIC p1Score, p2Score
PUBLIC scoreText, timerText, remainingSeconds
PUBLIC ballDX, ballDY
PUBLIC scoreHistory, pointCount
PUBLIC scoreHistory, pointCount
PUBLIC matchP1Scores, matchP2Scores, matchResults
PUBLIC matchCount, matchResult
PUBLIC historyTitle, historyPlayer1, historyPlayer2
PUBLIC noHistoryText
PUBLIC matchHistoryTitle, matchHeader
PUBLIC p1ResultText, p2ResultText, drawResultText
PUBLIC emptyMatchText, historyExitText
PUBLIC historyFileName, fileBuffer
PUBLIC fileBytesRead, fileHandle

DrawBall PROTO
EraseBall PROTO
DrawPaddles PROTO
ErasePaddles PROTO
DrawScore PROTO
DrawTimer PROTO
MoveBall  PROTO
DisplayHistory PROTO
SaveMatch PROTO
DisplayMatchHistory PROTO
LoadHistory PROTO
SaveHistoryToFile PROTO

.data
    gameTitle BYTE "========== PING PONG ARENA ==========",0
    player1Text BYTE "PLAYER 1",0
    player2Text BYTE "PLAYER 2",0
    startText BYTE "Press any key to exit...",0
    currentRow BYTE 6
    currentCol BYTE 5
    p1Y BYTE 11
    p2Y BYTE 11
                                                                                                                 ; Ball position
    ballX BYTE 40
    ballY BYTE 13
                                                                                                                ; Ball direction
    ballDX BYTE 1
    ballDY BYTE 1
    p1Score BYTE 0
    p2Score BYTE 0
    scoreText BYTE "SCORE: ",0
    player1WinsText BYTE "PLAYER 1 WINS!",0
    player2WinsText BYTE "PLAYER 2 WINS!",0
    gameOverText BYTE "GAME OVER!",0
    difficultyPrompt BYTE "SELECT DIFFICULTY",0
    easyText BYTE "1. EASY",0
    mediumText BYTE "2. MEDIUM",0
    hardText BYTE "3. HARD",0
    difficultyOptions DWORD OFFSET easyText, OFFSET mediumText, OFFSET hardText
    invalidText BYTE "Invalid choice! Try again.",0
    gameDelay DWORD 50
                                                                                                                   ; Match timer
    timerText BYTE "TIME LEFT: ",0
    drawText BYTE "IT'S A DRAW!",0
    startTime DWORD 0
    remainingSeconds DWORD 60
    playAgainText BYTE "1. PLAY AGAIN",0
    exitText BYTE "2. EXIT GAME",0
    historyOption BYTE "3. VIEW MATCH HISTORY",0
                                                                                            ; Score history: 10 rows, 2 columns
                                                                                            ; Column 0 = Player 1 score
                                                                                            ; Column 1 = Player 2 score
    scoreHistory BYTE 10 DUP(2 DUP(0))
    pointCount BYTE 0
    historyTitle BYTE "MATCH SCORE HISTORY",0
    historyPlayer1 BYTE "PLAYER 1",0
    historyPlayer2 BYTE "PLAYER 2",0
    noHistoryText BYTE "No scores recorded yet.",0
                                                                                              ; Match history (maximum 15 matches)
    matchP1Scores BYTE 15 DUP(0)
    matchP2Scores BYTE 15 DUP(0)
    matchResults BYTE 15 DUP(0)
    matchCount BYTE 0
    matchResult BYTE 0
    matchHistoryTitle BYTE "MATCH HISTORY",0
    matchHeader BYTE "MATCH     PLAYER 1     PLAYER 2     RESULT",0
    p1ResultText BYTE "PLAYER 1 WINS",0
    p2ResultText BYTE "PLAYER 2 WINS",0
    drawResultText BYTE "DRAW",0
    emptyMatchText BYTE "No completed matches yet.",0
    historyExitText BYTE "Press any key to return...",0
                                                                                                    ; Permanent match history file
    historyFileName BYTE "matchhistory.txt",0
                                                                                                    ; Each record occupies 7 bytes:
                                                                                                    ; P1, P2, Result, CR, LF
    fileBuffer BYTE 105 DUP(0)
    fileBytesRead DWORD 0
    fileHandle DWORD 0


.code

                                                                                        ; Macro to draw one character at a position
DRAW_AT MACRO rPos, cPos, character
    mov dh, rPos
    mov dl, cPos
    call Gotoxy
    mov al, character
    call WriteChar
ENDM

main PROC
    call Clrscr
                                                                                             ; Load previously saved match history
    call LoadHistory
    DifficultyMenu:
    call Clrscr
    mov dh, 5
    mov dl, 30
    call Gotoxy
    mov edx, OFFSET difficultyPrompt
    call WriteString

    call DisplayDifficultyOptions

    call ReadChar

    cmp al, '1'
    je EasyLevel

    cmp al, '2'
    je MediumLevel

    cmp al, '3'
    je HardLevel

                                                                                                                ; Invalid input
    mov dh, 15
    mov dl, 30
    call Gotoxy
    mov edx, OFFSET invalidText
    call WriteString

    mov eax, 1000
    call Delay

    jmp DifficultyMenu

EasyLevel:
    mov gameDelay, 100
    jmp StartGame

MediumLevel:
    mov gameDelay, 50
    jmp StartGame

HardLevel:
    mov gameDelay, 20
    jmp StartGame

StartGame:
    call Clrscr
                                                                                                                   ; Display title
    mov dh, 1
    mov dl, 23
    call Gotoxy
    mov edx, OFFSET gameTitle
    call WriteString
                                                                                                                    ; Player labels
    mov dh, 3
    mov dl, 7
    call Gotoxy
    mov edx, OFFSET player1Text
    call WriteString

    mov dh, 3
    mov dl, 65
    call Gotoxy
    mov edx, OFFSET player2Text
    call WriteString
                                                                                                                    ; TOP BORDER
    mov currentCol, 5

TopBorder:
    DRAW_AT 5, currentCol, '-'
    inc currentCol
    cmp currentCol, 75
    jl TopBorder
                                                                                                                   ; BOTTOM BORDER
    mov currentCol, 5

BottomBorder:
    DRAW_AT 22, currentCol, '-'
    inc currentCol
    cmp currentCol, 75
    jl BottomBorder
                                                                                                                      ; LEFT BORDER
    mov currentRow, 6

LeftBorder:
    DRAW_AT currentRow, 5, '|'
    inc currentRow
    cmp currentRow, 22
    jl LeftBorder
                                                                                                                        ; RIGHT BORDER
    mov currentRow, 6

RightBorder:
    DRAW_AT currentRow, 74, '|'
    inc currentRow
    cmp currentRow, 22
    jl RightBorder
                                                                                                            ; CENTER DIVIDING LINE
    mov currentRow, 6

CenterLine:
    DRAW_AT currentRow, 40, '|'
    add currentRow, 2
    cmp currentRow, 22
    jl CenterLine
                                                                                                                         ; BALL
   call DrawBall
                                                                                                            ; Draw initial paddles
    call DrawPaddles

    call DrawScore

                                                                                                      ; Start the 60-second timer
    INVOKE GetTickCount
    mov startTime, eax

    call DrawTimer

GameLoop:
                                                                                                     ; Remove old paddle positions
    call ErasePaddles

     call EraseBall
                                                                                                            ; Check keyboard input
    call ReadKey
                                                                                    ; If no key is pressed, skip input processing
    jz NoKey
                                                                                                                        ; ESC = Exit
    cmp al, 27
    je ExitGame
                                                                                                                ; PLAYER 1 UP (W)
    cmp al, 'w'
    je P1Up
    cmp al, 'W'
    je P1Up
                                                                                                            ; PLAYER 1 DOWN (S)
    cmp al, 's'
    je P1Down
    cmp al, 'S'
    je P1Down
                                                                                                     ; PLAYER 2 UP (Arrow Up)
    cmp ah, 48h
    je P2Up
                                                                                                    ; PLAYER 2 DOWN (Arrow Down)
    cmp ah, 50h
    je P2Down

    jmp NoKey

P1Up:
    cmp p1Y, 6
    jbe NoKey
    dec p1Y
    jmp NoKey

P1Down:
    cmp p1Y, 18
    jae NoKey
    inc p1Y
    jmp NoKey

P2Up:
    cmp p2Y, 6
    jbe NoKey
    dec p2Y
    jmp NoKey

P2Down:
    cmp p2Y, 18
    jae NoKey
    inc p2Y
    jmp NoKey

NoKey:

    call MoveBall
                                                                                                                ; Update scoreboard
    call DrawScore
                                                                                                        ; Calculate elapsed time
    INVOKE GetTickCount
    sub eax, startTime
                                                                                                ; Check if 60 seconds have passed
    cmp eax, 60000
    jae TimeUp
                                                                                        ; Convert elapsed milliseconds into seconds
    mov edx, 0
    mov ecx, 1000
    div ecx

                                                                                                ; Calculate remaining seconds
    mov remainingSeconds, 60
    sub remainingSeconds, eax

    call DrawTimer

                                                                                                      ; Check Player 1 winning condition
    cmp p1Score, 5
    je Player1Wins

                                                                                                  ; Check Player 2 winning condition
    cmp p2Score, 5
    je Player2Wins

    call DrawBall
    call DrawPaddles

    mov eax, gameDelay
    call Delay

    jmp GameLoop

TimeUp:

    mov remainingSeconds, 0
    call DrawTimer

                                                                                                  ; Compare both players' scores
    mov al, p1Score
    cmp al, p2Score

    ja Player1Wins
    jb Player2Wins

    jmp DrawGame


DrawGame:

    call Clrscr

    mov dh, 10
    mov dl, 30
    call Gotoxy

    mov edx, OFFSET gameOverText
    call WriteString

    mov dh, 12
    mov dl, 30
    call Gotoxy

    mov edx, OFFSET drawText
    call WriteString

    mov matchResult, 3
    call SaveMatch

    jmp PlayAgainMenu

Player1Wins:

    call Clrscr

    mov dh, 10
    mov dl, 30
    call Gotoxy

    mov edx, OFFSET gameOverText
    call WriteString

    mov dh, 12
    mov dl, 30
    call Gotoxy

    mov edx, OFFSET player1WinsText
    call WriteString

    mov matchResult, 1
    call SaveMatch

    jmp PlayAgainMenu


Player2Wins:

    call Clrscr

    mov dh, 10
    mov dl, 30
    call Gotoxy

    mov edx, OFFSET gameOverText
    call WriteString

    mov dh, 12
    mov dl, 30
    call Gotoxy

    mov edx, OFFSET player2WinsText
    call WriteString

    mov matchResult, 2
    call SaveMatch

    jmp PlayAgainMenu


PlayAgainMenu:

    mov dh, 15
    mov dl, 30
    call Gotoxy
    mov edx, OFFSET playAgainText
    call WriteString

    mov dh, 17
    mov dl, 30
    call Gotoxy
    mov edx, OFFSET exitText
    call WriteString

    mov dh, 19
    mov dl, 30
    call Gotoxy
    mov edx, OFFSET historyOption
    call WriteString

    call ReadChar

    cmp al, '1'
    je RestartGame

    cmp al, '2'
    je ExitGame

    cmp al, '3'
    je ShowHistory

    jmp PlayAgainMenu

ShowHistory:
    
    
    call DisplayMatchHistory
    jmp PlayAgainMenu

RestartGame:

                                                                                                                      ; Reset scores
    mov p1Score, 0
    mov p2Score, 0
    mov pointCount, 0
    
                                                                                                              ; Reset paddles
    mov p1Y, 11
    mov p2Y, 11
    
                                                                                                           ; Reset ball
    mov ballX, 40
    mov ballY, 13
    mov ballDX, 1
    mov ballDY, 1

                                                                                                             ; Return to difficulty selection
    jmp DifficultyMenu

ExitGame:
    call Clrscr
    exit

                                                                                                                      ; Exit instruction
    mov dh, 24
    mov dl, 25
    call Gotoxy
    mov edx, OFFSET startText
    call WriteString

    call ReadChar

    exit
main ENDP

DisplayDifficultyOptions PROC USES esi edx

    mov esi, 0
    mov currentRow, 8

DisplayOptionsLoop:

                                                                                     ; Check whether all 3 options were displayed
    cmp esi, 3
    jae OptionsDone

                                                                                                          ; Set screen position
    mov dh, currentRow
    mov dl, 30
    call Gotoxy

                                                                                         ; Get the address of the current string
    mov edx, difficultyOptions[esi*4]
    call WriteString

                                                                                                          ; Move to the next option
    inc currentRow
    inc esi

    jmp DisplayOptionsLoop

OptionsDone:
    ret

DisplayDifficultyOptions ENDP



END main
