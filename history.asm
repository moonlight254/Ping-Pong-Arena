INCLUDE Irvine32.inc

EXTERN p1Score:BYTE, p2Score:BYTE
EXTERN scoreHistory:BYTE, pointCount:BYTE

EXTERN matchP1Scores:BYTE
EXTERN matchP2Scores:BYTE
EXTERN matchResults:BYTE
EXTERN matchCount:BYTE
EXTERN matchResult:BYTE

EXTERN historyTitle:BYTE
EXTERN historyPlayer1:BYTE
EXTERN historyPlayer2:BYTE
EXTERN noHistoryText:BYTE

EXTERN matchHistoryTitle:BYTE
EXTERN matchHeader:BYTE
EXTERN p1ResultText:BYTE
EXTERN p2ResultText:BYTE
EXTERN drawResultText:BYTE
EXTERN emptyMatchText:BYTE
EXTERN historyExitText:BYTE

EXTERN historyFileName:BYTE
EXTERN fileBuffer:BYTE
EXTERN fileBytesRead:DWORD
EXTERN fileHandle:DWORD

PUBLIC DisplayHistory
PUBLIC SaveMatch
PUBLIC DisplayMatchHistory
PUBLIC LoadHistory
PUBLIC SaveHistoryToFile



.code
DisplayHistory PROC USES eax ebx ecx edx esi

    call Clrscr

    mov dh, 2
    mov dl, 25
    call Gotoxy

    mov edx, OFFSET historyTitle
    call WriteString

    mov dh, 5
    mov dl, 20
    call Gotoxy

    mov edx, OFFSET historyPlayer1
    call WriteString

    mov dh, 5
    mov dl, 40
    call Gotoxy

    mov edx, OFFSET historyPlayer2
    call WriteString

                                                                                     ; Check whether any points were recorded
    cmp pointCount, 0
    je NoHistory

    movzx ecx, pointCount
    mov esi, 0
    mov bl, 7

HistoryLoop:

                                                                                          ; Display row number
    mov dh, bl
    mov dl, 15
    call Gotoxy

    mov eax, esi
    shr eax, 1
    inc eax
    call WriteDec

                                                                                                     ; Display Player 1 score
    mov dh, bl
    mov dl, 25
    call Gotoxy

    movzx eax, scoreHistory[esi]
    call WriteDec

                                                                                                             ; Display Player 2 score
    mov dh, bl
    mov dl, 45
    call Gotoxy

    movzx eax, scoreHistory[esi+1]
    call WriteDec

    add esi, 2
    inc bl

    loop HistoryLoop

    jmp HistoryDone

NoHistory:

    mov dh, 8
    mov dl, 25
    call Gotoxy

    mov edx, OFFSET noHistoryText
    call WriteString

HistoryDone:

    call ReadChar

    ret

DisplayHistory ENDP


                                                                                                ; Save the final result of a completed match
SaveMatch PROC USES eax esi

                                                                                                             ; Maximum capacity = 15 matches
    cmp matchCount, 15
    jae SaveDone

                                                                                                                ; Calculate array index
    movzx esi, matchCount

                                                                                                                    ; Save Player 1 score
    mov al, p1Score
    mov matchP1Scores[esi], al

                                                                                                                         ; Save Player 2 score
    mov al, p2Score
    mov matchP2Scores[esi], al

                                                                                                         ; Save result code
    mov al, matchResult
    mov matchResults[esi], al

                                                                                                                 ; Increase match count
    inc matchCount

                                                                                                 ; Save all match records to file
    call SaveHistoryToFile

SaveDone:
    ret

SaveMatch ENDP

DisplayMatchHistory PROC USES eax ebx ecx edx esi

    call Clrscr

                                                                                                                 ; Display title
    mov dh, 2
    mov dl, 27
    call Gotoxy

    mov edx, OFFSET matchHistoryTitle
    call WriteString

                                                                                                                         ; Display column headings
    mov dh, 5
    mov dl, 12
    call Gotoxy

    mov edx, OFFSET matchHeader
    call WriteString

                                                                                                              ; Check if history is empty
    cmp matchCount, 0
    je EmptyMatchHistory

    movzx ecx, matchCount
    mov esi, 0
    mov bl, 7

MatchHistoryLoop:

                                                                                                                   ; Display match number
    mov dh, bl
    mov dl, 14
    call Gotoxy

    mov eax, esi
    inc eax
    call WriteDec

                                                                                                                        ; Display Player 1 score
    mov dh, bl
    mov dl, 28
    call Gotoxy

    movzx eax, matchP1Scores[esi]
    call WriteDec

                                                                                                                     ; Display Player 2 score
    mov dh, bl
    mov dl, 42
    call Gotoxy

    movzx eax, matchP2Scores[esi]
    call WriteDec

                                                                                                                         ; Display result
    mov dh, bl
    mov dl, 53
    call Gotoxy

    cmp matchResults[esi], 1
    je ShowP1Result

    cmp matchResults[esi], 2
    je ShowP2Result

    mov edx, OFFSET drawResultText
    jmp PrintMatchResult

ShowP1Result:
    mov edx, OFFSET p1ResultText
    jmp PrintMatchResult

ShowP2Result:
    mov edx, OFFSET p2ResultText

PrintMatchResult:
    call WriteString

    inc esi
    inc bl
    loop MatchHistoryLoop

    jmp MatchHistoryDone

EmptyMatchHistory:

    mov dh, 9
    mov dl, 25
    call Gotoxy

    mov edx, OFFSET emptyMatchText
    call WriteString

MatchHistoryDone:

    mov dh, 23
    mov dl, 25
    call Gotoxy

    mov edx, OFFSET historyExitText
    call WriteString

    call ReadChar

    ret

DisplayMatchHistory ENDP

LoadHistory PROC USES eax ebx ecx edx esi edi

                                                                                                                     ; Open existing history file
    mov edx, OFFSET historyFileName
    call OpenInputFile

                                                                                                                 ; If file does not exist, continue with empty history
    jc LoadDone

    mov fileHandle, eax

                                                                                                                              ; Read file contents
    mov eax, fileHandle
    mov edx, OFFSET fileBuffer
    mov ecx, 105
    call ReadFromFile

    mov fileBytesRead, eax

                                                                                                                  ; Close file
    mov eax, fileHandle
    call CloseFile

                                                                                                                  ; Calculate number of complete records
    mov eax, fileBytesRead
    mov ebx, 7
    xor edx, edx
    div ebx

    mov matchCount, al

                                                                                                             ; Restore records into arrays
    movzx ecx, matchCount
    mov esi, 0
    mov edi, 0

LoadRecordLoop:

    cmp ecx, 0
    je LoadDone

                                                                                                          ; Restore Player 1 score
    mov al, fileBuffer[esi]
    sub al, '0'
    mov matchP1Scores[edi], al

                                                                                                                  ; Restore Player 2 score
    mov al, fileBuffer[esi+2]
    sub al, '0'
    mov matchP2Scores[edi], al

                                                                                                                     ; Restore match result
    mov al, fileBuffer[esi+4]
    sub al, '0'
    mov matchResults[edi], al

                                                                                                                 ; Next record
    add esi, 7
    inc edi
    dec ecx

    jmp LoadRecordLoop

LoadDone:
    ret

LoadHistory ENDP


SaveHistoryToFile PROC USES eax ebx ecx edx esi edi

    mov esi, 0
    mov edi, 0

                                                                                                     ; Convert all records into text
    movzx ecx, matchCount

BuildFileLoop:

    cmp ecx, 0
    je CreateHistoryFile

                                                                                                             ; Player 1 score
    mov al, matchP1Scores[esi]
    add al, '0'
    mov fileBuffer[edi], al

    mov fileBuffer[edi+1], ','

                                                                                                                 ; Player 2 score
    mov al, matchP2Scores[esi]
    add al, '0'
    mov fileBuffer[edi+2], al

    mov fileBuffer[edi+3], ','

                                                                                                                         ; Match result
    mov al, matchResults[esi]
    add al, '0'
    mov fileBuffer[edi+4], al

                                                                                                                            ; New line
    mov fileBuffer[edi+5], 13
    mov fileBuffer[edi+6], 10

    add edi, 7
    inc esi
    dec ecx

    jmp BuildFileLoop


CreateHistoryFile:

                                                                                             ; Create or overwrite history file
    mov edx, OFFSET historyFileName
    call CreateOutputFile

    jc SaveFileDone

    mov fileHandle, eax

                                                                                                          ; Calculate total bytes
    movzx ecx, matchCount
    imul ecx, 7

                                                                                                                 ; Write records
    mov eax, fileHandle
    mov edx, OFFSET fileBuffer
    call WriteToFile

                                                                                                                     ; Close file
    mov eax, fileHandle
    call CloseFile

SaveFileDone:
    ret

SaveHistoryToFile ENDP



END