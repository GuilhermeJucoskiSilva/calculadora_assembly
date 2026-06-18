.global main

.bss
    .comm   operando, 8 # Double ou Quad
    .comm   operador, 1 # char
    .comm   confirmacao, 1

.section .rodata
    errodivisao: .asciz "Erro! Divisao por zero\n"
    erroopnegativo: .asciz "Erro! Operando negativo\n"
    #erronotint: .asciz "Erro! Operador deve ser inteiro"
    erroordem: .asciz "Erro! Primeiro operando deve ser > que o segundo\n"
    errolog: .asciz "Erro! Logaritmando deve ser > 0\n"
    errologbase: .asciz "Erro! A base deve ser > 0 e != 1\n"
    errooperador: .asciz "Erro! Operador inválido, tente novamente!\n"

.data
    msg_operando: .asciz "Digite um operando: "
    fmt_operando: .asciz "%lf"
    msg_operador:
        .ascii "---Operadores---\n"
        .ascii "(+) Soma\n"
        .ascii "(-) Subtracao\n"
        .ascii "(*) Multiplicacao\n"
        .ascii "(/) Divisao\n"
        .ascii "(^) Exponenciacao\n"
        .ascii "(c) Combinação\n"
        .ascii "(r) Raiz Quadrada\n"
        .ascii "(a) Arranjo\n"
        .ascii "(!) Fatorial\n"
        .ascii "(l) Logarítmo\n"
        .ascii "(i) Inverso\n"
        .ascii "(p) Próximo Primo\n"
        .asciz "Digite o operador: "
    fmt_operador: .asciz " %c"
    resultado_f: .asciz "Resultado: %lf\n"
    resultado_i: .asciz "Resultado: %d\n"
    msg_confirmacao: .asciz "Deseja realizar outra operação? (Y/N): "
    fmt_confirmacao: .asciz " %c"
.text

main:
    push %rbp
    mov %rsp, %rbp
main_loop:
    call calculadora
    mov $msg_confirmacao, %rdi
    call printf
    mov $fmt_confirmacao, %rdi
    mov $confirmacao, %rsi
    call scanf
    mov confirmacao, %al
    cmpb $'y', %al
    je main_loop
    mov %rbp, %rsp
    pop %rbp
    ret

calculadora:
    push %rbp
    mov %rsp, %rbp

    call le_operando # Está em operando


loop_operador:
    call le_operador
    movb operador, %al
    # IFs

    cmp $'+', %al
    je prep_soma
    cmp $'-', %al
    je prep_sub
    cmp $'*', %al
    je prep_mult
    cmp $'/', %al
    je prep_div
    cmp $'^', %al
    je prep_exp
    cmp $'c', %al
    je combinacao
    cmp $'a', %al
    je arranjo
    cmp $'!', %al
    je prep_fatorial
    cmp $'i', %al
    je prep_inverso
    cmp $'r', %al
    je prep_raiz
    cmp $'l', %al
    je prep_log
    cmp $'p', %al
    je prep_prox_primo
    mov $errooperador, %rdi
    call printf
    jmp loop_operador

prep_soma:
    # Primeiro operando em operando
    movsd operando, %xmm0
    sub $16, %rsp
    movsd %xmm0, (%rsp)
    call le_operando
    movsd operando, %xmm1
    movsd (%rsp), %xmm0
    add $16, %rsp

    call soma               # Faz %xmm0 = %xmm0 + %xmm1
    call print_double
    jmp calculadora_fim

prep_sub:
    movsd operando, %xmm0
    sub $16, %rsp
    movsd %xmm0, (%rsp)
    call le_operando # Le operando suja o xmm0
    movsd operando, %xmm1
    movsd (%rsp), %xmm0
    add $16, %rsp


    call subtracao          # Faz %xmm0 = %xmm0 - %xmm1

    call print_double
    jmp calculadora_fim

prep_mult:

    movsd operando, %xmm0
    sub $16, %rsp
    movsd %xmm0, (%rsp)
    call le_operando
    movsd operando, %xmm1
    movsd (%rsp), %xmm0
    add $16, %rsp

    call multiplicacao

    call print_double

    jmp calculadora_fim


prep_div:
    sub $16, %rsp
    movsd operando, %xmm0
    movsd %xmm0, (%rsp)
    call le_operando
    movsd operando, %xmm1
    movsd (%rsp), %xmm0
    add $16, %rsp

    #TODO:  Inserir verifcação de erro!

    call divisao

    call print_double
    jmp calculadora_fim

p_errodiv:

    movq $errodivisao, %rdi
    call printf
    jmp calculadora_fim

prep_exp:
    sub $16, %rsp
    movsd operando, %xmm0
    movsd %xmm0, (%rsp)
    call le_operando
    movsd operando, %xmm1
    movsd (%rsp), %xmm0
    add $16, %rsp

    # call verifica quando ele tiver pronto
    call exponenciacao
    call print_double
    jmp calculadora_fim


prep_raiz:
    movsd operando, %xmm0   # Carrega o operando para o %xmm0
    xor %rax, %rax
    call raiz
    cmp $1, %rax
    je p_erroraiz
    call print_double
    jmp calculadora_fim
p_erroraiz:
    movq $erroopnegativo, %rdi
    xor %rax, %rax          # Zera rax antes do printf
    call printf
    jmp calculadora_fim

prep_inverso:
    movsd operando, %xmm0
    call inverso
    call print_double
    jmp calculadora_fim

prep_fatorial:
    movsd operando, %xmm0
    call fatorial
    mov %rax, %rsi
    mov $resultado_i, %rdi
    xor %rax, %rax
    call printf
    jmp calculadora_fim



prep_prox_primo:
    call prox_primo
    mov %rax, %rsi
    mov $resultado_i, %rdi
    xor %rax, %rax
    call printf
    jmp calculadora_fim

prep_log:
    movsd operando, %xmm0
    sub $16, %rsp
    movsd %xmm0, (%rsp)
    call le_operando
    movsd operando, %xmm1
    movsd (%rsp), %xmm0
    add $16, %rsp

    call logaritmo

    call print_double
    jmp calculadora_fim

calculadora_fim:

    mov %rbp, %rsp
    pop %rbp
    ret

# Le um operador e guarda em operador
le_operador:
    push %rbp
    mov %rsp, %rbp

    xor %rax, %rax
    mov $msg_operador, %rdi
    call printf

    mov $fmt_operador, %rdi
    mov $operador, %rsi
    xor %rax, %rax
    call scanf


    mov %rbp, %rsp
    pop %rbp
    ret

# Converte o valor de st(0) para inteiro e guarda em %rax
converte_float2int:
    push %rbp
    mov %rsp, %rbp
    sub $8, %rsp
    fstpl (%rsp)
    movsd (%rsp), %xmm0
    cvttsd2si %xmm0, %rax
    mov %rbp, %rsp
    pop %rbp
    ret

# Lê um operando e guarda na variável *operando*
le_operando:
    push %rbp
    mov %rsp, %rbp

    xor %rax, %rax
    mov $msg_operando, %rdi
    call printf

    movq $fmt_operando, %rdi
    movq $operando, %rsi
    call scanf

    mov %rbp, %rsp
    pop %rbp
    ret

# Realiza o print do valor que está em %xmm0
print_double:
    push %rbp
    mov %rsp, %rbp

    movq $resultado_f, %rdi
    mov $1, %rax # Passa para a funcao printf quantos valores float/double serao mostrados
    call printf

    mov %rbp, %rsp
    pop %rbp
    ret


# Calcula a soma entre dois operandos em %xmm0 e %xmm1 e armazena em %xmm0
soma:
    push %rbp
    mov %rsp, %rbp

    addsd %xmm1, %xmm0    # %xmm0 = %xmm0 + %xmm1

    mov %rbp, %rsp
    pop %rbp
    ret

# Calcula a subtração entre dois operandos em %xmm0 e %xmm1 e armazena em %xmm0
subtracao:
    push %rbp
    movq %rsp, %rbp

    subsd %xmm1, %xmm0  # %xmm0 = %xmm0 - %xmm1

    mov %rbp, %rsp
    pop %rbp
    ret


# Calcula a multiplicação entre dois operandos e armazena em %xmm0
multiplicacao:
    push %rbp
    movq %rsp, %rbp

    mulsd %xmm1, %xmm0  # %xmm0 = %xmm0 * %xmm1

    movq %rbp, %rsp
    pop %rbp
    ret


# Calcula a divisão  %xmm0/%xmm1 e armazena em %xmm0
divisao:
    push %rbp
    movq %rsp, %rbp

    divsd %xmm1, %xmm0      # %xmm0 = %xmm0 / %xmm1

    movq %rbp, %rsp
    pop %rbp
    ret

# Calcula a exponenciação entre dois operandos e retorna em %xmm0
exponenciacao:
    push %rbp
    mov %rsp, %rbp

    fld1
    call empilha_xmm # st(1)
    fyl2x
    movsd %xmm1, %xmm0
    call empilha_xmm # st(0)
    fmul %st(1)
    fld %st(0)
    frndint
    fsubr %st(0), %st(1)
    fld %st(1)
    f2xm1
    fld1
    faddp %st(0), %st(1)
    fscale
    sub $16, %rsp
    fstpl (%rsp)
    movsd (%rsp), %xmm0
    add $16, %rsp
    mov %rbp, %rsp
    pop %rbp
    ret


# Calcula a combinação simples entre dois operandos e armazena em %rax
# Os operadores devem ser inteiros e não negativos
combinacao:

# Calcula o arranjo simples entre dois operandos e armazena em %rax
# Os operadores devem ser inteiros e não negativos
arranjo:

# Calcula o fatorial do operando armazena em %rax
# Os operadores devem ser inteiros e não negativos
fatorial:
    push %rbp
    mov %rsp, %rbp
    call empilha_xmm
    call converte_float2int # Salva em %rax
    movq %rax, %rcx
    movq %rax, %r8
    mov $1, %rax
loop_fat:
    cmp $1, %r8
    jbe fim_loop_fat
    mulq %r8
    subq $1, %r8
    jmp loop_fat
fim_loop_fat:
    mov %rbp, %rsp
    pop %rbp
    ret

# Calcula o inverso (1/x) do operando e armazena em %xmm0
inverso:
    push %rbp
    mov %rsp, %rbp

    call empilha_xmm
    fld1
    fdiv %st(1)
    sub $16, %rsp
    fstpl (%rsp)
    movsd (%rsp), %xmm0
    add $16, %rsp

    mov %rbp, %rsp
    pop %rbp
    ret


# Calcula a raiz quadrada do operando em %xmm0 e armazena em %xmm0
raiz:
    push %rbp
    mov %rsp, %rbp

    sqrtsd %xmm0, %xmm0    # %xmm0 = raiz_quadrada(%xmm0)

    mov %rbp, %rsp
    pop %rbp
    ret

# Calcula o logarítmo entre dois operandos e armazena em %xmm0
# Add restrição
logaritmo:
    push %rbp
    mov %rsp, %rbp

    # Troca Xmm0 e Xmm1
    sub $8, %rsp
    movsd %xmm0, (%rsp)
    movsd %xmm1, %xmm0
    movsd (%rsp), %xmm1
    add $8, %rsp

    fld1
    call empilha_xmm
    fyl2x
    fld1
    movsd %xmm1, %xmm0
    call empilha_xmm
    fyl2x

    fdiv %st(1)
    sub $8, %rsp
    fstpl (%rsp)
    movsd (%rsp), %xmm0
    add $8, %rsp

    mov %rbp, %rsp
    pop %rbp
    ret

# Encontra o próximo primo do operando. Retorna em %rax o valor

prox_primo:
    push %rbp
    mov %rsp, %rbp

    call empilha_xmm
    call converte_float2int #Arrumar isso aqui!
prox_primo_loop:
    add $1, %rbx
encontra_primo: # verifica se %rbx tem um número primo
    movq $2, %rcx
    sub $8, %rsp
    mov %rbx, %rsp
    fildl (%rsp)
    fsqrt
    push %rbx # Arrumar isso aqui
    call converte_float2int
    movq %rbx, %r8
    pop %rbx
encontra_primo_loop:
    cmp %rcx, %r8
    jbe prox_primo_fim
    movq %rbx, %rax
    xor %rdx, %rdx
    div %rcx
    cmp $0, %rdx
    je prox_primo_loop
    add $1, %rcx
    jmp encontra_primo_loop
prox_primo_fim:
    mov %rbx, %rax
    mov %rbp, %rsp
    pop %rbp
    ret


# Empilha o valor de %xmm0 na pilha st()
empilha_xmm:
    push %rbp
    mov %rsp, %rbp

    sub $8, %rsp
    movsd %xmm0, (%rsp)

    fldl (%rsp)
    add $8, %rsp

    mov %rbp, %rsp
    pop %rbp
    ret
