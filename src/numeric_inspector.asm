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
    stored_word         resw 1
    stored_dword        resd 1
    stored_qword        resq 1
    stored_first        resq 1
    stored_second       resq 1
    sum_result          resq 1
    difference_result   resq 1
    product_result      resq 1
    quotient_result     resq 1
    remainder_result    resq 1
    signed_result       resq 1
    scaled_result       resq 1
    match_flag          resb 1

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

    movzx rax, byte [byte_value]
    mov r8, rax
    movzx rax, word [word_value]
    mov r9, rax
    mov r10d, dword [dword_value]
    mov r11, qword [qword_value]
    mov r12, qword [first_number]
    mov r13, qword [second_number]

    mov byte [stored_byte], r8b
    mov word [stored_word], r9w
    mov dword [stored_dword], r10d
    mov qword [stored_qword], r11
    mov qword [stored_first], r12
    mov qword [stored_second], r13

    mov rax, r12
    add rax, r13
    mov qword [sum_result], rax

    mov rax, r12
    sub rax, r13
    mov qword [difference_result], rax

    mov rax, r12
    imul rax, r13
    mov qword [product_result], rax

    mov rax, r12
    xor edx, edx
    div r13
    mov qword [quotient_result], rax
    mov qword [remainder_result], rdx

    mov rax, qword [signed_number]
    add rax, r13
    mov qword [signed_result], rax

    imul rax, r12, MULTIPLIER
    mov qword [scaled_result], rax

verify:
    mov byte [match_flag], 0

    mov al, byte [stored_byte]
    cmp al, byte [byte_value]
    jne finish
    mov ax, word [stored_word]
    cmp ax, word [word_value]
    jne finish
    mov eax, dword [stored_dword]
    cmp eax, dword [dword_value]
    jne finish
    mov rax, qword [stored_qword]
    cmp rax, qword [qword_value]
    jne finish
    mov rax, qword [stored_first]
    cmp rax, qword [first_number]
    jne finish
    mov rax, qword [stored_second]
    cmp rax, qword [second_number]
    jne finish

    mov byte [match_flag], 1

finish:
    mov r14, qword [signed_result]
    mov r15, qword [product_result]
    mov rbx, qword [sum_result]
    mov rcx, qword [difference_result]
    mov rsi, qword [quotient_result]
    mov rdi, qword [remainder_result]

    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    xor eax, eax
    ret
