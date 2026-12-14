default rel

section .data
    byte_value          db 0x2A

section .bss
    stored_byte         resb 1

section .text
    global main

main:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15

    mov al, byte [byte_value]
    mov byte [stored_byte], al

    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    xor eax, eax
    ret
