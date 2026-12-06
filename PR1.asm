format binary
use16
org 7C00h

SCREEN_W    = 320
TEXT_FG     = 00h
TEXT_BG     = 0Fh
OVAL_COLOR  = 0Bh
CENTER_X    = 256
CENTER_Y    = 152
OUTER_R     = 120
INNER_R     = 112

        jmp 0000h:start
start:
        cli
        xor ax, ax
        mov ss, ax
        mov sp, 7C00h
        mov ds, ax
        sti
        mov ax, 0013h
        int 10h
        mov ax, 0A000h
        mov es, ax
        cld

draw_scene:
        mov si, full_name
        mov di, 8 * SCREEN_W + 8
        call draw_text
        mov si, group_name
        mov di, 20 * SCREEN_W + 8
        call draw_text
        call draw_oval
idle:
        hlt
        jmp idle

draw_text:
        mov bx, di
        mov cx, 7
.left_margin:
        mov byte [es:bx - 1], TEXT_BG
        add bx, SCREEN_W
        loop .left_margin
.next_char:
        lodsb
        test al, al
        jz .done
        xor ah, ah
        test al, 80h
        jz .lookup
        mov ah, [si]
        inc si
.lookup:
        mov bx, font
.find:
        cmp ax, [bx]
        je .found
        add bx, 9
        cmp bx, font_end
        jb .find
        mov bx, font
.found:
        add bx, 2
        push di
        mov dh, 7
.row:
        mov dl, [bx]
        inc bx
        shl dl, 3
        mov cx, 6
.column:
        mov al, TEXT_BG
        shl dl, 1
        jnc .write
        mov al, TEXT_FG
.write:
        stosb
        loop .column
        add di, SCREEN_W - 6
        dec dh
        jnz .row
        pop di
        add di, 6
        jmp .next_char
.done:
        ret

draw_oval:
        mov dx, -(OUTER_R / 5)
.row:
        imul bp, dx, 5
        imul bp, bp
        mov cx, -(OUTER_R / 3)
.column:
        imul ax, cx, 3
        imul ax, ax
        add ax, bp
        cmp ax, OUTER_R * OUTER_R
        ja .next
        cmp ax, INNER_R * INNER_R
        jb .next
        push cx
        push dx
        add cx, CENTER_X
        add dx, CENTER_Y
        mov al, OVAL_COLOR
        call put_pixel
        pop dx
        pop cx
.next:
        inc cx
        cmp cx, OUTER_R / 3
        jle .column
        inc dx
        cmp dx, OUTER_R / 5
        jle .row
        ret

put_pixel:
        imul di, dx, SCREEN_W
        add di, cx
        mov [es:di], al
        ret

full_name  db 'Логинов Фёдор Алексеевич', 0
group_name db 'НМТ-343901', 0

macro glyph symbol, r1, r2, r3, r4, r5, r6, r7 {
        dw symbol
        db r1, r2, r3, r4, r5, r6, r7
}
font:
    glyph ' ', 00000b,00000b,00000b,00000b,00000b,00000b,00000b
    glyph 'Л', 00111b,01001b,01001b,01001b,01001b,01001b,10001b
    glyph 'о', 00000b,00000b,01110b,10001b,10001b,10001b,01110b
    glyph 'г', 00000b,00000b,11111b,10000b,10000b,10000b,10000b
    glyph 'и', 00000b,00000b,10001b,10011b,10101b,11001b,10001b
    glyph 'н', 00000b,00000b,10001b,10001b,11111b,10001b,10001b
    glyph 'в', 00000b,00000b,11110b,10001b,11110b,10001b,11110b
    glyph 'Ф', 00100b,01110b,10101b,10101b,10101b,01110b,00100b
    glyph 'ё', 01010b,00000b,01110b,10001b,11111b,10000b,01110b
    glyph 'д', 00000b,00000b,00110b,01010b,01010b,11111b,10001b
    glyph 'р', 00000b,00000b,11110b,10001b,11110b,10000b,10000b
    glyph 'А', 01110b,10001b,10001b,10001b,11111b,10001b,10001b
    glyph 'л', 00000b,00000b,00111b,01001b,01001b,01001b,10001b
    glyph 'е', 00000b,00000b,01110b,10001b,11111b,10000b,01110b
    glyph 'к', 00000b,00000b,10001b,10010b,11100b,10010b,10001b
    glyph 'с', 00000b,00000b,01110b,10001b,10000b,10001b,01110b
    glyph 'ч', 00000b,00000b,10001b,10001b,01111b,00001b,00001b
    glyph 'Н', 10001b,10001b,10001b,11111b,10001b,10001b,10001b
    glyph 'М', 10001b,11011b,10101b,10101b,10001b,10001b,10001b
    glyph 'Т', 11111b,00100b,00100b,00100b,00100b,00100b,00100b
    glyph '-', 00000b,00000b,00000b,11111b,00000b,00000b,00000b
    glyph '3', 01110b,10001b,00001b,00110b,00001b,10001b,01110b
    glyph '4', 00010b,00110b,01010b,10010b,11111b,00010b,00010b
    glyph '9', 01110b,10001b,10001b,01111b,00001b,00010b,11100b
    glyph '0', 01110b,10001b,10011b,10101b,11001b,10001b,01110b
    glyph '1', 00100b,01100b,00100b,00100b,00100b,00100b,01110b
font_end:

        db 510 - ($ - $$) dup 0
        dw 0AA55h
        db 1440 * 1024 - ($ - $$) dup 0
