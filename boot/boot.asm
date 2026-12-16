bits 16
org 0x7C00

_start:
    cli
    jmp 0x0000:.far_jump
.far_jump:
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7c00
    sti

    mov [boot_drive], dl

    ; Video mode
    mov ax, 0x0003
    int 0x10

    mov ah, 0x0E
    mov al, 'R'
    int 0x10
.next:
    mov ax, 1
    mov ebx, 0x7e00
    mov cx, 1
    call read_sectors

    jc err

    jmp 0x7e00
hang:
    jmp hang

err:
    mov ah, 0x0E
    mov al, 'D'
    int 0x10
    jmp hang

boot_drive db 0

%include "boot/disk.inc"

times 510 - ($ - $$) db 0
dw 0xAA55

stage2:
    mov ah, 0x0E
    mov al, 'B'
    int 0x10

    call check_A20
    jc .a20_ready

    call enable_A20

    call check_A20
    jc .a20_ready

    jmp .a20_fail
.a20_ready:
    mov ah, 0x0E
    mov al, 'O'
    int 0x10

    mov ax, 2
    mov ebx, 0x8000
    mov cx, 127
    call read_sectors

    cli
    lgdt [gdt_descriptor]

    mov eax, cr0
    or eax, 1
    mov cr0, eax

    jmp CODE_SEG:pm32
.a20_fail:
    mov ah, 0x0E
    mov al, 'A'
    int 0x10
    jmp hang

bits 32
pm32:
    mov ax, DATA_SEG
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax
    mov esp, 0x90000

    jmp 0x8000

bits 16
; ---- a20 ----
waitkbc:
    mov cx, 0ffffh
.loop:
    in al, 64h
    test al, 2
    loopnz .loop
    ret

enable_A20:
    call waitkbc
    mov al, 0d1h
    out 64h, al
    call waitkbc
    mov al, 0dfh
    out 60h, al
    ret

disable_A20:
    call waitkbc
    mov al, 0d1h
    out 64h, al
    call waitkbc
    mov al, 0ddh
    out 60h, al
    ret

check_A20:
    push ax
    push ds
    push es

    xor ax, ax
    mov ds, ax
    not ax
    mov es, ax
    mov ah, [ds:0]
    cmp ah, [es:10h]
    jnz .on

    cli
    inc ah
    mov [ds:0], ah
    cmp [es:10h], ah
    pushf
    dec ah
    mov [ds:0], ah
    sti
    popf
    jnz .on

    clc
    pop es
    pop ds
    pop ax
    ret

.on:
    stc
    pop es
    pop ds
    pop ax
    ret

; ---- a20 end ----

; ---- gdt_descriptor ----
gdt_start: ; don't remove the labels, they're needed to compute sizes and jumps
    ; the GDT starts with a null 8-byte
    dd 0x0 ; 4 byte
    dd 0x0 ; 4 byte

; 0x08: 32-bit code segment. base = 0x00000000, length = 4GB
gdt_code:
    dw 0xffff    ; segment length, bits 0-15
    dw 0x0       ; segment base, bits 0-15
    db 0x0       ; segment base, bits 16-23
    db 10011010b ; flags (8 bits)
    db 11001111b ; D/B=1 (32-bit), G=1 (4KB) + limit 16-19
    db 0x0       ; segment base, bits 24-31

; 0x10: 32-bit data segment. base = 0x00000000, length = 4GB
gdt_data:
    dw 0xffff
    dw 0x0
    db 0x0
    db 10010010b
    db 11001111b ; D/B=1 (32-bit), G=1 (4KB) + limit 16-19
    db 0x0

gdt_end:

; GDT descriptor
gdt_descriptor:
    dw gdt_end - gdt_start - 1 ; size (16 bit), always one less of its true size
    dd gdt_start ; address (32 bit)

; define some constants for later use
CODE_SEG equ gdt_code - gdt_start
DATA_SEG equ gdt_data - gdt_start

; ---- gdt_descriptor end ----

times 1024-($-$$) db 0