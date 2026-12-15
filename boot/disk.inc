[BITS 16]

SECTOR_SIZE equ 512

; IN:
;   AX   : First sector LBA (low 16-bit)
;   EBX  : buffer offset
;   CX   : Number of sectors to read
; OUT:
;   CF = 0 success, CF = 1 failure
read_sectors:
    pushad
    push    es

    xor     dx, dx
    mov     es, dx                      ; ES = 0x0000

    movzx   eax, ax                     ; EAX = start LBA
    xor     esi, esi                    ; ESI = high LBA (0)
    movzx   ecx, cx                     ; ECX = sectors to read
    mov     edx, SECTOR_SIZE            ; EDX = 512 bytes

    mov     word [dp.Segment], es
    mov     word [dp.Offset], bx
    mov     dword [dp.Sector], eax
    mov     dword [dp.Sector + 4], esi

.loop:
    test    ecx, ecx
    jz      .ok

    mov     word [dp.SectorsToRead], 1
    push    edx
    xor     al, al
    mov     ah, 0x42
    mov     dl, byte [boot_drive]
    mov     si, dp
    int     0x13
    pop     edx
    jc      .fail

    mov     ax, word [dp.Offset]
    add     ax, dx
    mov     word [dp.Offset], ax
    test    ax, ax
    jnz     .next_sector

    add     word [dp.Segment], 0x1000
    mov     word [dp.Offset], 0x0000

.next_sector:
    add     dword [dp.Sector], 1
    adc     dword [dp.Sector + 4], 0
    dec     ecx
    jmp     .loop

.ok:
    pop     es
    popad
    clc
    ret

.fail:
    pop     es
    popad
    stc
    ret

dp:
    db 0x10
    db 0
    .SectorsToRead  dw 0
    .Offset         dw 0
    .Segment        dw 0
    .Sector         dq 0