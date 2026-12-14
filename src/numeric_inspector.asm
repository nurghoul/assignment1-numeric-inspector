default rel

MULTIPLIER equ 3

section .data
    byte_value          db 0x2A
    word_value          dw 0x1234
    dword_value         dd 0x12345678
    qword_value         dq 0x1122334455667788
    first_number        dq 125
    second_number       dq 8
    signed_number       dq -37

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
