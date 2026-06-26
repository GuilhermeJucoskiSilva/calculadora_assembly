.global main

.data

.bss
    .comm string_saida, 100
    .comm string_entrada, 100
.section .rodata
    double_zero: .double 0.0
    double_dez: .double 10.0
    aura: .double 504.95462

.text
main:
    push %rbp
    mov %rsp, %rbp

    call scan

    mov %rbp, %rsp
    pop %rbp
    ret

# Recebe um número float em %xmm0, tranforma-o em string
# e armazena na variável string_saida
cvtf2s:
    push %rbp
    mov %rsp, %rbp

    mov $string_saida, %rsi
    ucomisd double_zero, %xmm0
    jb add_negativo
    jmp corpo_converte

add_negativo:
    movw $'-', (%rsi)
    add $2, %rsi

corpo_converte:
    cvttsd2si %xmm0, %rax
    mov %rax, %rdi # Move para o rdi como entrada para a conversão
    cvtsi2sd %rax, %xmm1
    subsd %xmm1, %xmm0 # Xmm0 tem a parte fracionária

    call cvti2s
    movw $'.', (%rsi)
    add $2, %rsi

    movsd double_zero, %xmm2 # Contador
    movsd double_dez, %xmm3 # Valor 10

loop_parte_fracionaria:
    mulsd %xmm3, %xmm0
    movsd %xmm0, %xmm4 
    roundsd $0x01, %xmm4, %xmm1 
    subsd %xmm1, %xmm4
    ucomisd double_zero, %xmm4
    jne loop_parte_fracionaria

fim_loop_parte_fracionaria:
    cvttsd2si %xmm0, %rdi
    call cvti2s
    movw $'\n', (%rsi)
    add $2, %rsi


finaliza_converte:
    mov %rbp, %rsp
    pop %rbp
    ret


# Recebe um inteiro em %rdi, converte ele para string e adiciona os
# caracteres na enderço armazenado em %rsi
cvti2s:
    push %rbp
    mov %rsp, %rbp

    xor %rcx, %rcx # Nosso contador
    mov %rdi, %rax
    mov $10, %r8


loop_cvti2s:
    xor %rdx, %rdx
    div %r8
    add $1, %rcx
    add $48, %rdx # Aqui ele tem o código ascii do número
    push %dx
    cmp $0, %rax
    jne loop_cvti2s

loop_desempilhar_cvti2s:

    popw (%rsi)
    add $2, %rsi
    sub $1, %rcx
    cmp $0, %rcx
    jne loop_desempilhar_cvti2s

    mov %rbp, %rsp
    pop %rbp
    ret

# Faz a leitura da entrada do usuário
# O usuário pode digitar uma expressão, como 2+2
# O usuário pode definir uma variável como a=20
# O usuário pode definir uma função como f(x)=x+2
# Se ele digitar exit, o programa deve ser encerrado
scan:
    push %rbp
    mov %rsp, %rbp
    
    mov $0, %rax
    mov $0, %rdi
    mov $string_entrada, %rsi
    mov $100, %rdx
    syscall
    
    mov $string_entrada, %rsi
    call le_valor

    cvtsi2sd %rax, %xmm0
    mov $string_saida, %rsi
    call cvtf2s
    mov $string_saida, %rsi

    mov $1, %rax
    mov $1, %rdi
    mov $20, %rdx
    syscall

    mov %rbp, %rsp
    pop %rbp
    ret

# Lê um operando de String_entrada a partir
# do ponteiro em %rsi
# Retorna o valor em %xmm0
le_valor:
    push %rbp
    mov %rsp, %rbp
    xor %rax, %rax
    xor %rcx, %rcx # Nosso contador

loop_le_valor_inteiro:
    cmpb $'0', (%rsi)
    jb fim_loop_le_valor_inteiro
    cmpb $'9', (%rsi)
    ja fim_loop_le_valor_inteiro

    xor %rax, %rax
    mov (%rsi), %al
    sub $48, %al # %ax tem o número
    push %ax
    inc %rcx
    inc %rsi

    jmp loop_le_valor_inteiro

fim_loop_le_valor_inteiro:
    xor %r11, %r11
    popw %r11w  ## Coloca o primeiro número
    mov $1, %r8 # r8 será um contador secundário

loop_desempilha_inteiro:
    cmp %r8, %rcx
    je fim_loop_desempilha_inteiro
    inc %r8
    mov $1, %r9 # outro contador
    mov $10, %r10
    xor %rax, %rax
    popw %ax
loop_multiplica_dez:
    mul %r10 ## rax = rax * 10
    inc %r9
    cmp %r8, %r9
    je fim_loop_multiplica_dez
    jmp loop_multiplica_dez
fim_loop_multiplica_dez:
    add %rax, %r11
    jmp loop_desempilha_inteiro

fim_loop_desempilha_inteiro:
    mov %r11, %rax
    # Na teoria, %rax tem o valor inteiro
nao_numero:

fim_le_valor:

    mov %rbp, %rsp
    pop %rbp
    ret
