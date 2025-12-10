;----------------------------------------------------
; Ð?nh nghia b?t d?u chuong trình
;----------------------------------------------------
ORG 0000H           ; Ð?a ch? kh?i d?ng
    LJMP MAIN       ; Nh?y d?n nhãn MAIN

;----------------------------------------------------
; Chuong trình chính (Tuong duong void main())
;----------------------------------------------------
ORG 0030H           ; B?t d?u vùng nh? chuong trình
MAIN:
    ; --- P2 = 0x00 (LED Sáng - tùy ph?n c?ng) ---
    MOV P2, #00H    ; Ðua giá tr? 00H vào c?ng P2
    
    ; --- Delay10ms(50) ---
    MOV R7, #50     ; N?p tham s? c = 50 vào thanh ghi R7
    ACALL DELAY     ; G?i chuong trình con t?o tr?

    ; --- P2 = 0xFF (LED T?t) ---
    MOV P2, #0FFH   ; Ðua giá tr? FFH vào c?ng P2
    
    ; --- Delay10ms(50) ---
    MOV R7, #50     ; N?p l?i tham s? c = 50 vào R7
    ACALL DELAY     ; G?i chuong trình con t?o tr?

    SJMP MAIN       ; Nh?y v? MAIN (L?p l?i vòng l?p while(1))

;----------------------------------------------------
; Chuong trình con: Delay10ms
; Input: R7 (Tuong duong bi?n 'c' trong C)
; S? d?ng: R6 (bi?n b), R5 (bi?n a)
;----------------------------------------------------
DELAY:
    ; Ðây là vòng l?p tuong ?ng v?i for(;c>0;c--)
    ; R7 dã du?c n?p giá tr? t? MAIN tru?c khi g?i hàm

LOOP_C:
    ; Tuong ?ng: for(b=38;b>0;b--)
    MOV R6, #38     ; N?p giá tr? 38 vào R6

LOOP_B:
    ; Tuong ?ng: for(a=130;a>0;a--)
    MOV R5, #130    ; N?p giá tr? 130 vào R5

LOOP_A:
    DJNZ R5, LOOP_A ; Gi?m R5, n?u chua b?ng 0 thì nh?y v? LOOP_A
    
    ; K?t thúc vòng l?p A, ti?p t?c vòng l?p B
    DJNZ R6, LOOP_B ; Gi?m R6, n?u chua b?ng 0 thì nh?y v? LOOP_B

    ; K?t thúc vòng l?p B, ti?p t?c vòng l?p C
    DJNZ R7, LOOP_C ; Gi?m R7, n?u chua b?ng 0 thì nh?y v? LOOP_C

    RET             ; Quay v? chuong trình chính
END