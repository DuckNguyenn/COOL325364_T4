ORG 0000H
    LJMP MAIN

ORG 0030H
MAIN:
    MOV P2, #00H    ; P2 muc thap (LED Sang)
    MOV R7, #50     ; Nap gia tri 50 cho Delay
    ACALL DELAY     ; Goi ham Delay

    MOV P2, #0FFH   ; P2 muc cao (LED Tat)
    MOV R7, #50     ; Nap gia tri 50 cho Delay
    ACALL DELAY     ; Goi ham Delay

    SJMP MAIN       ; Lap lai

; Chuong trinh con Delay
DELAY:
LOOP_C:             ; Vong lap ngoai (bien c)
    MOV R6, #38     ; b = 38
LOOP_B:             ; Vong lap giua (bien b)
    MOV R5, #130    ; a = 130
LOOP_A:             ; Vong lap trong (bien a)
    DJNZ R5, LOOP_A
    DJNZ R6, LOOP_B
    DJNZ R7, LOOP_C
    RET
END