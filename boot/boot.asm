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

    mov [boot_drive], dl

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

times 1024-($-$$) db 0