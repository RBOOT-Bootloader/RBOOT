bits 32
section .text.boot
global _start
extern main

_start:
    call main

.hang:
    cli
    hlt
    jmp .hang