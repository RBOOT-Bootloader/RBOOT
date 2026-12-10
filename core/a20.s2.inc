check_A20:
    pushf
    cli
    push ax
    push bx
    push ds
    push es

    xor ax, ax
    mov ds, ax
    mov ax, 0xffff
    mov es, ax
    mov bl, [0x0500]
    mov bh, [es:0x0510]
    mov byte [0x0500], 0
    mov byte [es:0x0510], 0xff
    mov al, [0x0500]
    mov [es:0x0510], bh
    mov [0x0500], bl
    cmp al, 0
    sete al
    mov [A20_CHECK_RESULT], al

    pop es
    pop ds
    pop bx
    pop ax
    popf
    cmp byte [A20_CHECK_RESULT], 1
    je .on
    clc
    ret

.on:
    stc
    ret

enable_A20:
    call check_A20
    jc .done

    mov ax, 0x2401
    push ds
    push es
    int 0x15
    pop es
    pop ds
    call wait_A20
    jc .done

    call enable_A20_kbc
    call wait_A20
    jc .done

    call enable_A20_fast
    call wait_A20
    ret

.done:
    stc
    ret

wait_A20:
    mov cx, 0xffff
.loop:
    call check_A20
    jc .enabled
    loop .loop
    clc
    ret
.enabled:
    stc
    ret

wait_kbc_input:
    mov cx, 0xffff
.loop:
    in al, 0x64
    test al, 2
    jz .ready
    loop .loop
    clc
    ret
.ready:
    stc
    ret

wait_kbc_output:
    mov cx, 0xffff
.loop:
    in al, 0x64
    test al, 1
    jnz .ready
    loop .loop
    clc
    ret
.ready:
    stc
    ret

enable_A20_kbc:
    push bx
    call wait_kbc_input
    jnc .failed
    mov al, 0xad
    out 0x64, al

    call wait_kbc_input
    jnc .reenable
    mov al, 0xd0
    out 0x64, al
    call wait_kbc_output
    jnc .reenable
    in al, 0x60
    or al, 2
    mov bl, al

    call wait_kbc_input
    jnc .reenable
    mov al, 0xd1
    out 0x64, al
    call wait_kbc_input
    jnc .failed
    mov al, bl
    out 0x60, al
    call wait_kbc_input
    jnc .failed
    mov al, 0xae
    out 0x64, al
    jmp .failed

.reenable:
    call wait_kbc_input
    jnc .failed
    mov al, 0xae
    out 0x64, al
.failed:
    pop bx
    ret

enable_A20_fast:
    push ax
    in al, 0x92
    test al, 2
    jnz .done
    and al, 0xfe
    or al, 2
    out 0x92, al
.done:
    pop ax
    ret

A20_CHECK_RESULT db 0