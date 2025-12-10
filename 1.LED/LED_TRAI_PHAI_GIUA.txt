; CHUONG TRINH DIEU KHIEN LED DON - KIT PRECHIN 51
; PHIEN BAN: Active Low (LED P2), Nut nhan P3.2 (K1)
; CHUC NANG:
;   - Mode 0: Sang duoi Trai -> Phai
;   - Mode 1: Sang duoi Phai -> Trai (MOI THEM)
;   - Mode 2: Sang 2 dau (Vao giua -> Ra ngoai)
;   - Mode 3: Tat het (OFF)

ORG 0000H            ; Dia chi khoi dong
    LJMP MAIN

ORG 0030H            ; Bat dau chuong trinh chinh
MAIN:
    SETB P3.2        ; Thiet lap P3.2 la Input (Nut nhan K1)
    MOV P2, #0FFH    ; Tat het LED ban dau (Active Low: 1=Tat, 0=Sang)
    
    ; Su dung R3 de luu trang thai Mode (0, 1, 2, 3)
    MOV R3, #0       

; --- VONG LAP CHINH ---
MAIN_LOOP:
    CJNE R3, #0, CHECK_MODE_RL  ; R3 != 0 thi kiem tra tiep
    ACALL RUN_MODE_LR           ; R3 = 0: Chay Trai -> Phai
    SJMP MAIN_LOOP

CHECK_MODE_RL:
    CJNE R3, #1, CHECK_MODE_2ENDS ; R3 != 1 thi kiem tra tiep
    ACALL RUN_MODE_RL           ; R3 = 1: Chay Phai -> Trai
    SJMP MAIN_LOOP

CHECK_MODE_2ENDS:
    CJNE R3, #2, CHECK_MODE_OFF ; R3 != 2 thi kiem tra tiep
    ACALL RUN_MODE_2ENDS        ; R3 = 2: Chay 2 dau
    SJMP MAIN_LOOP

CHECK_MODE_OFF:
    ; --- Mode 3: Tat het LED va cho nut nhan ---
    MOV P2, #0FFH               ; Tat LED (Active Low)
WAIT_FOR_START:
    ACALL CHECK_BTN_CHANGE      ; Cho nut nhan
    JNC WAIT_FOR_START          ; Neu C=0 (chua nhan) thi doi tiep
    SJMP MAIN_LOOP              ; Neu nhan roi thi quay lai

; =====================================================
; MODE 0: SANG DUOI TRAI -> PHAI (1 -> 8)
; =====================================================
RUN_MODE_LR:
    MOV DPTR, #TABLE_LR      ; Nap bang ma Trai -> Phai
    MOV R2, #0               
LOOP_M1:
    MOV A, R2
    MOVC A, @A+DPTR
    MOV P2, A                ; Xuat ra P2
    
    ACALL DELAY_300MS
    ACALL CHECK_BTN_CHANGE   ; Kiem tra nut nhan
    JC EXIT_MODE_LR          ; Neu da nhan nut (C=1) thi thoat ngay

    INC R2
    CJNE R2, #8, LOOP_M1     ; Lap 8 lan
EXIT_MODE_LR:
    RET

; =====================================================
; MODE 1: SANG DUOI PHAI -> TRAI (8 -> 1) [MOI]
; =====================================================
RUN_MODE_RL:
    MOV DPTR, #TABLE_RL      ; Nap bang ma Phai -> Trai
    MOV R2, #0               
LOOP_M2:
    MOV A, R2
    MOVC A, @A+DPTR
    MOV P2, A                ; Xuat ra P2
    
    ACALL DELAY_300MS
    ACALL CHECK_BTN_CHANGE   ; Kiem tra nut nhan
    JC EXIT_MODE_RL          ; Neu da nhan nut (C=1) thi thoat ngay

    INC R2
    CJNE R2, #8, LOOP_M2     ; Lap 8 lan
EXIT_MODE_RL:
    RET

; =====================================================
; MODE 2: SANG 2 DAU (VAO GIUA ROI RA 2 DAU)
; =====================================================
RUN_MODE_2ENDS:
    MOV DPTR, #TABLE_2ENDS   
    
    ; --- Giai doan: Vao Giua ---
    MOV R2, #0
LOOP_M3_IN:
    MOV A, R2
    MOVC A, @A+DPTR
    MOV P2, A
    
    ACALL DELAY_300MS
    ACALL CHECK_BTN_CHANGE
    JC EXIT_MODE_2ENDS       

    INC R2
    CJNE R2, #4, LOOP_M3_IN

    ; --- Giai doan: Ra 2 Dau ---
    MOV R2, #2               
LOOP_M3_OUT:
    MOV A, R2
    MOVC A, @A+DPTR           
    MOV P2, A
    
    ACALL DELAY_300MS
    ACALL CHECK_BTN_CHANGE
    JC EXIT_MODE_2ENDS       
    
    DEC R2
    CJNE R2, #0FFH, LOOP_M3_OUT

EXIT_MODE_2ENDS:
    RET

; ---------------------------------------------------------
; KIEM TRA NUT NHAN & CHUYEN MODE (0 -> 1 -> 2 -> 3 -> 0)
; Nut nhan su dung P3.2 (Thuong la K1 tren Kit)
; ---------------------------------------------------------
CHECK_BTN_CHANGE:
    JB P3.2, NO_PRESS    ; Neu P3.2 = 1 (chua nhan), thoat
    ACALL DELAY_20MS     ; Chong rung
    JB P3.2, NO_PRESS    ; Kiem tra lai
    
    ; --- Xu ly khi nhan nut ---
    INC R3               ; Tang Mode len 1
    CJNE R3, #4, SKIP_RST_MODE 
    MOV R3, #0           ; Neu Mode = 4 thi reset ve 0
    
SKIP_RST_MODE:
    JNB P3.2, $          ; Cho tha nut nhan (Wait for release)
    
    SETB C               ; Bat Co Nho C = 1 (Bao hieu co chuyen Mode)
    RET

NO_PRESS:
    CLR C                ; Xoa Co Nho C = 0 (Khong bam)
    RET

; ---------------------------------------------------------
; CAC CHUONG TRINH DELAY
; ---------------------------------------------------------
DELAY_300MS:
    MOV R5, #3
D3_LOOP:
    MOV R6, #200
D2_LOOP:
    MOV R7, #250
D1_LOOP:
    DJNZ R7, D1_LOOP
    DJNZ R6, D2_LOOP
    DJNZ R5, D3_LOOP
    RET

DELAY_20MS:
    MOV R6, #40
D20_LOOP:
    MOV R7, #250
    DJNZ R7, $
    DJNZ R6, D20_LOOP
    RET

; ---------------------------------------------------------
; BANG MA LED (ACTIVE LOW: 0=SANG, 1=TAT)
; ---------------------------------------------------------

; Trai -> Phai (D1 sang -> D8 sang)
TABLE_LR:
    DB 0FEH, 0FDH, 0FBH, 0F7H, 0EFH, 0DFH, 0BFH, 07FH

; Phai -> Trai (D8 sang -> D1 sang)
TABLE_RL:
    DB 07FH, 0BFH, 0DFH, 0EFH, 0F7H, 0FBH, 0FDH, 0FEH

; 2 Dau vao Giua (D1+D8 -> D2+D7 -> D3+D6 -> D4+D5)
TABLE_2ENDS:
    DB 07EH, 0BDH, 0DBH, 0E7H

END