mov eax, [esp]
    push eax
    call main
    add esp, 4

section .text.boot
global _start
extern main

bits 16
_start:
    mov [BOOT_DRIVE], dl
    call enable_A20
    jc .a20_enabled

    mov si, a20_error_msg
    call .print_s2
    jmp $
.a20_enabled:
    mov dl, [BOOT_DRIVE]

    cli
    mov eax, cr0
    or eax, 1
    mov cr0, eax

    jmp CODE_SEG:pm32
.rboot_read_fail:
    jmp $
.print_s2:
    lodsb
    test al, al
    jz .ret
    mov ah, 0x0e
    int 0x10
    jmp .print_s2
.ret:
    ret

BOOT_DRIVE db 0
a20_error_msg db 'A20 enable failed!', 0
rboot_err_msg db 'rboot.bin read error!', 0

%include "core/a20.s2.inc"

bits 32
CODE_SEG equ 0x08
DATA_SEG equ 0x10
pm32:
    mov ax, DATA_SEG
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax
    mov esp, 0x90000

    mov edi, 0xb8000
    mov ecx, 80 * 25
    mov ax, 0x0720
    rep stosw

    xor eax, eax
    mov al, byte [BOOT_DRIVE]
    push eax
    call main
    add esp, 4
.hang:
    cli
    hlt
    jmp .hang
