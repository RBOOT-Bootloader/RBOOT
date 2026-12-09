bits 32
section .text.boot
global _start
extern main

_start:
    mov eax, [esp]
    push eax
    call main
    add esp, 4

.hang:
    cli
    hlt
    jmp .hang