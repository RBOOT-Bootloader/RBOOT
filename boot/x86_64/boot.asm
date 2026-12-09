org 0x7c00
bits 16

cli
jmp 0x0000:main
main:
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7c00

    mov [BOOT_DRIVE], dl

    sti

read_sector: 
    mov ah, 0x02
    mov al, 0x01
    mov ch, 0x00
    mov cl, 0x02
    mov dh, 0x00
    mov dl, [BOOT_DRIVE]

    xor bx, bx
    mov es, bx

    mov bx, 0x7e00
    int 0x13

    jc .read_error

    jmp 0x0000:0x7e00

.read_error:
    mov si, error_msg
.print_err:
    lodsb
    test al, al
    jz .reset_disk
    mov ah, 0x0e
    int 0x10
    jmp .print_err

.reset_disk:
    xor ah, ah
    int 0x13
    jmp read_sector

BOOT_DRIVE db 0
error_msg db 'Disk read error!', 0

times 510 - ($ - $$) db 0
dw 0xaa55

stage2:
    call check_A20
    jc .a20_ready

    call enable_A20

    call check_A20
    jc .a20_ready

    jmp .a20_fail

.a20_ready:
    mov si, a20_ready_msg
    call .print_s2

    mov ah, 0x02
    mov al, 0x20 ; hardcoded ik
    mov ch, 0x00
    mov cl, 0x03
    mov dh, 0x00
    mov dl, [BOOT_DRIVE]

    xor bx, bx
    mov es, bx
    mov bx, 0x8000
    int 0x13
    jc .rboot_read_fail

    cli
    lgdt [gdt_descriptor]

    mov eax, cr0
    or eax, 1
    mov cr0, eax

    jmp CODE_SEG:pm32

.rboot_read_fail:
    mov si, rboot_err_msg
    call .print_s2
    jmp $

.a20_fail:
    mov si, a20_error_msg
    call .print_s2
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

a20_ready_msg db 'A20 ready!', 0
a20_error_msg db 'A20 failed!', 0
rboot_err_msg db 'rboot.bin read error!', 0

bits 32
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
    jmp CODE_SEG:0x8000

bits 16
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

%include "boot/x86_64/gdt.inc"

times 1024 - ($ - $$) db 0