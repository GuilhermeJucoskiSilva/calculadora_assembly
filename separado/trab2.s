.global main

.data

.bss
    .comm string_saida, 100
    .comm string_entrada, 100
.section .rodata
    double_zero: .double 0.0
    double_um:  .double 1.0
    double_dez: .double 10.0
    aura: .double -145.001
    mensagem_input: .asciz "Digite uma expressão: "
    len_mensagem_input = .-mensagem_input

.text
main:
    push %rbp
    mov %rsp, %rbp

    call scan

    mov $string_entrada, %rdi
    call le_operando

    call print_double

    mov %rbp, %rsp
    pop %rbp
    ret


# Printa o número que está em xmm0
print_double:
    push %rbp
    mov %rsp, %rbp

    call cvtf2s

    mov $string_saida, %rsi
    mov $1, %rdi
    mov $1, %rax
    mov $20, %rdx
    syscall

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
    movsd double_zero, %xmm1
    subsd %xmm0, %xmm1
    movsd %xmm1, %xmm0 # Xmm0 = -Xmm0

corpo_converte:
    cvttsd2si %xmm0, %rax # Rax tem a parte inteira

    cvtsi2sd %rax, %xmm1
    subsd %xmm1, %xmm0 # Xmm0 tem a parte fracionária

    xor %rcx, %rcx # Nosso contador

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

    movw $'.', (%rsi)
    add $2, %rsi

    movsd double_zero, %xmm2 # Contador
    movsd double_dez, %xmm3 # Valor 10

loop_parte_fracionaria:
    mulsd %xmm3, %xmm0
    xor %rdi, %rdi
    cvttsd2si %xmm0, %rdi
    add $48, %di
    movw %di, (%rsi)
    add $2, %rsi
    roundsd $0x01, %xmm0, %xmm1
    subsd %xmm1, %xmm0
    ucomisd double_zero, %xmm0
    jne loop_parte_fracionaria

fim_loop_parte_fracionaria:
    movw $'\n', (%rsi)
    add $2, %rsi


finaliza_converte:
    mov %rbp, %rsp
    pop %rbp
    ret

# Recebe a entrada do usuário, verifica o tipo da entrada
# e faz a operação requisitada
# A entrada pode ser um cálculo simples
# "2+2"
# Pode ser a definição de variável
# "a=2"
# Podemos fazer um cálculo com variável
# "a*4"
# Podemos definir uma função
# f()=20+20
# f(x)=x*2
# f(x,y)=x+y
# Podemos usar uma função
# f()
# Podemos combinar tudo
# a=f()
# x=2*4
scan:

    push %rbp
    mov %rsp, %rbp

    mov $1, %rax
    mov $1, %rdi
    mov $mensagem_input, %rsi
    mov $len_mensagem_input, %rdx
    syscall

    mov $0, %rax
    mov $string_entrada, %rsi
    mov $1, %rdi
    mov $20, %rdx
    syscall

    # cmpb $'0', (%rsi)
    # jb nao_numero
    # cmpb $'9', (%rsi)
    # ja nao_numero



nao_numero:


fim_scan:
    mov %rbp, %rsp
    pop %rbp
    ret



# Faz a leitura de um operando completo a partir
# do endereço armazenada em %rdi
# Retorno é em %xmm0
le_operando:
    push %rbp
    mov %rsp, %rbp

    call le_int

    cvtsi2sd %rax, %xmm0

    cmpb $'.', (%rdi)
    je parte_frac
    jmp fim_le_operando


parte_frac:
    movsd double_dez, %xmm3
    movsd double_um, %xmm2 # Contador
    movsd double_zero, %xmm1
    movsd double_um, %xmm6
loop_parte_frac:
    inc %rdi

    cmpb $'0', (%rdi)
    jb fim_parte_frac
    cmpb $'9', (%rdi)
    ja fim_parte_frac

    xor %rax, %rax
    mov (%rdi), %al
    sub $48, %rax

    cvtsi2sd %rax, %xmm4
    movsd double_zero, %xmm5
loop_divide_parte_frac:
    ucomisd %xmm5, %xmm2
    je fim_loop_divide_parte_frac
    divsd %xmm3, %xmm4
    addsd %xmm6, %xmm5
    jmp loop_divide_parte_frac

fim_loop_divide_parte_frac:
    addsd %xmm6, %xmm2
    addsd %xmm4, %xmm1
    jmp loop_parte_frac

fim_parte_frac:
    movsd double_zero, %xmm2
    ucomisd %xmm2, %xmm0
    jb soma_negativo #negativo
    addsd %xmm1, %xmm0
    jmp fim_le_operando
soma_negativo:
    subsd %xmm1, %xmm0

fim_le_operando:

    mov %rbp, %rsp
    pop %rbp
    ret

# Lê um operando de String_entrada a partir
# do ponteiro em %rdi
# Retorna o valor em %rax
le_int:
    push %rbp
    mov %rsp, %rbp
    xor %rax, %rax
    xor %rcx, %rcx # Nosso contador

    cmpb $'-', (%rdi)
    je neg

    pushw $'+'
    jmp loop_le_valor_inteiro
neg:
    pushw $'-'
    inc %rdi


loop_le_valor_inteiro:
    cmpb $'0', (%rdi)
    jb fim_loop_le_valor_inteiro
    cmpb $'9', (%rdi)
    ja fim_loop_le_valor_inteiro

    xor %rax, %rax
    mov (%rdi), %al
    sub $48, %al # %ax tem o número
    push %ax
    inc %rcx
    inc %rdi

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
    mulq %r10 ## rax = rax * 10
    inc %r9
    cmp %r8, %r9
    je fim_loop_multiplica_dez
    jmp loop_multiplica_dez
fim_loop_multiplica_dez:
    add %rax, %r11
    jmp loop_desempilha_inteiro

fim_loop_desempilha_inteiro:
    movq %r11, %rax

    xor %rdx, %rdx
    popw %dx
    cmpw $'-', %dx
    jne fim_le_valor

mult_neg:
    negq %rax

fim_le_valor:

    mov %rbp, %rsp
    pop %rbp
    ret
