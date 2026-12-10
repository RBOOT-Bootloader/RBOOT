read_sector: 
    mov ah, 0x02
    mov al, 0x05
    mov ch, 0x00
    mov cl, 0x03
    mov dh, 0x00
    mov dl, [BOOT_DRIVE]

    xor bx, bx
    mov es, bx

    mov bx, 0x8000
    int 0x13

    jc .read_error

    ret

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