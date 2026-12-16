section .text.boot
global _init
extern main

bits 32
_init:
    mov eax, [esp]
    push eax
    call main
    add esp, 4
.hang:
    cli
    hlt
    jmp .hang