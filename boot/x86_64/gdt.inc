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

; 0x18: 16-bit code segment for real-mode trampoline. base = 0x00000000, limit = 64KB
gdt_code16:
    dw 0xffff
    dw 0x0
    db 0x0
    db 10011010b
    db 00000000b ; D/B=0 (16-bit), G=0 (1B), limit 16-19 = 0
    db 0x0

; 0x20: 16-bit data segment for real-mode trampoline. base = 0x00000000, limit = 64KB
gdt_data16:
    dw 0xffff
    dw 0x0
    db 0x0
    db 10010010b
    db 00000000b ; D/B=0 (16-bit), G=0 (1B), limit 16-19 = 0
    db 0x0

gdt_end:

; GDT descriptor
gdt_descriptor:
    dw gdt_end - gdt_start - 1 ; size (16 bit), always one less of its true size
    dd gdt_start ; address (32 bit)

; define some constants for later use
CODE_SEG equ gdt_code - gdt_start
DATA_SEG equ gdt_data - gdt_start