.global main

.bss
    .comm   operando, 8 # Double ou Quad
    .comm   operador, 1 # char
    .comm   confirmacao, 1
    

.section .rodata
    errodivisao: .asciz "Erro! Divisao por zero!\n"
    erroopnegativo: .asciz "Erro! Operando negativo!\n"
    erroinversozero: .asciz "Erro! Não é possível calcular o inverso de zero!\n"
    erroordem: .asciz "Erro! Primeiro operando deve ser maior que o segundo!\n"
    errolog: .asciz "Erro! Logaritmando deve ser maior que zero!\n"
    errologbase: .asciz "Erro! A base deve ser maior que zero e diferente de um!\n"
    errooperador: .asciz "Erro! Operador inválido, tente novamente!\n"
    
    double_zero: .double 0.0 # usado para códigos
    double_um:   .double 1.0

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
    finit
    call le_operando # Está em operando


loop_operador:
    call le_operador
    mov operador, %al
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
    je prep_comp
    cmp $'a', %al
    je prep_arranjo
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

    #Esquema para verificar
    sub $16, %rsp
    movsd %xmm0, (%rsp)
    call verifica
    ucomisd double_um, %xmm0
    je calculadora_fim # pode pular direto, mesmo que desalinha a pilha aqui, ela alinha de novo ao dar retorno
    movsd (%rsp), %xmm0
    add $16, %rsp

    call divisao

    call print_double
    jmp calculadora_fim


prep_raiz:
    movsd operando, %xmm0   # Carrega o operando para o %xmm0
    
    sub $16, %rsp
    movsd %xmm0, (%rsp)
    call verifica
    ucomisd double_um, %xmm0
    je calculadora_fim 
    movsd (%rsp), %xmm0
    add $16, %rsp
    
    xor %rax, %rax
    call raiz
    call print_double
    jmp calculadora_fim

prep_inverso:
    movsd operando, %xmm0
    
    sub $16, %rsp
    movsd %xmm0, (%rsp)
    call verifica
    ucomisd double_um, %xmm0
    je calculadora_fim 
    movsd (%rsp), %xmm0
    add $16, %rsp
    
    call inverso
    call print_double
    jmp calculadora_fim

prep_exp:
    sub $16, %rsp
    movsd operando, %xmm0
    movsd %xmm0, (%rsp)
    call le_operando
    movsd operando, %xmm1
    movsd (%rsp), %xmm0
    add $16, %rsp

    sub $16, %rsp
    movsd %xmm0, (%rsp)
    call verifica
    ucomisd double_um, %xmm0
    je calculadora_fim 
    movsd (%rsp), %xmm0
    add $16, %rsp

    call exponenciacao
    call print_double
    jmp calculadora_fim

prep_comp:
    sub $16, %rsp
    movsd operando, %xmm0
    movsd %xmm0, (%rsp)
    call le_operando
    movsd operando, %xmm1
    movsd (%rsp), %xmm0
    add $16, %rsp

    sub $16, %rsp
    movsd %xmm0, (%rsp)
    call verifica
    ucomisd double_um, %xmm0
    je calculadora_fim 
    movsd (%rsp), %xmm0
    add $16, %rsp

    call combinacao
    call print_int
    jmp calculadora_fim

prep_arranjo:
    sub $16, %rsp
    movsd operando, %xmm0
    movsd %xmm0, (%rsp)
    call le_operando
    movsd operando, %xmm1
    movsd (%rsp), %xmm0
    add $16, %rsp

    sub $16, %rsp
    movsd %xmm0, (%rsp)
    call verifica
    ucomisd double_um, %xmm0
    je calculadora_fim 
    movsd (%rsp), %xmm0
    add $16, %rsp

    call arranjo
    call print_int
    jmp calculadora_fim

prep_fatorial:
    movsd operando, %xmm0

    sub $16, %rsp
    movsd %xmm0, (%rsp)
    call verifica
    ucomisd double_um, %xmm0
    je calculadora_fim 
    movsd (%rsp), %xmm0
    add $16, %rsp

    call fatorial
    call print_int
    jmp calculadora_fim

prep_prox_primo:
    movsd operando, %xmm0
    call prox_primo
    call print_int
    jmp calculadora_fim

prep_log:
    movsd operando, %xmm0
    sub $16, %rsp
    movsd %xmm0, (%rsp)
    call le_operando
    movsd operando, %xmm1
    movsd (%rsp), %xmm0
    add $16, %rsp

    sub $16, %rsp
    movsd %xmm0, (%rsp)
    call verifica
    ucomisd double_um, %xmm0
    je calculadora_fim 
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

# Realiza o print do valor que está em %rax
print_int:
    push %rbp
    mov %rsp, %rbp

    movq $resultado_i, %rdi
    movq %rax, %rsi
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
combinacao:
    push %rbp
    mov %rsp, %rbp

    sub $16, %rsp
    movsd %xmm1, (%rsp)
    call arranjo
    movsd (%rsp), %xmm0
    add $16, %rsp #aqui rax = arranjo e xmm0 = r

    push %rax
    call fatorial
    movq %rax, %rcx
    pop %rax #aqui rax = arranjo e rcx = r!

    xor %rdx, %rdx
    divq %rcx

    mov %rbp, %rsp
    pop %rbp
    ret

# Calcula o arranjo simples entre dois operandos e armazena em %rax
arranjo:
    push %rbp
    mov %rsp, %rbp

    sub $16, %rsp
    movsd %xmm1, (%rsp)
    call fatorial        # Retorna n! em %rax
    movsd (%rsp), %xmm1
    add $16, %rsp

    subsd %xmm1, %xmm0   # %xmm0 = n - r

    push %rax
    call fatorial
    movq %rax, %rcx
    pop %rax #rax = n! e rcx = (n-r)!

    xor %rdx, %rdx
    div %rcx

    mov %rbp, %rsp
    pop %rbp
    ret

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
    sub $16, %rsp
    fstpl (%rsp)
    movsd (%rsp), %xmm0
    add $16, %rsp

    mov %rbp, %rsp
    pop %rbp
    ret

# Encontra o próximo primo do operando. Retorna em %rax o valor

prox_primo:
    push %rbp
    mov %rsp, %rbp

    call empilha_xmm
    call converte_float2int
    mov %rax, %r9
    movq $2, %rcx
    cmp $1, %r9
    cmovle %rcx, %r9
    jle prox_primo_fim
prox_primo_loop:
    add $1, %r9
encontra_primo: # verifica se %rbx tem um número primo
    movq $2, %rcx
    sub $16, %rsp
    mov %r9, (%rsp)
    fildl (%rsp)
    add $16, %rsp
    fsqrt
    push %r9
    call converte_float2int
    movq %r9, %r8
    pop %r9
encontra_primo_loop:
    cmp %rcx, %r8
    jbe prox_primo_fim
    movq %r9, %rax
    xor %rdx, %rdx
    div %rcx
    cmp $0, %rdx
    je prox_primo_loop
    add $1, %rcx
    jmp encontra_primo_loop
prox_primo_fim:
    mov %r9, %rax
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


# Verifica se os operando em %xmm0 e %xmm1 correspondem a entradas
# válidas da operação em %al.
verifica:
    push %rbp
    mov %rsp, %rbp

    mov operador, %al

    cmp $'/', %al
    je erro_div
    cmp $'l', %al
    je erro_log
    cmp $'a', %al
    je erro_arranjo
    cmp $'c', %al
    je erro_arranjo
    cmp $'!', %al
    je erro_fatorial
    cmp $'r', %al
    je erro_raiz
    cmp $'i', %al
    je erro_inverso
    jmp fim_verifica

erro_div:

    ucomisd double_zero, %xmm1
    mov $errodivisao, %rcx
    cmove %rcx, %rdi

    je erro

    jmp nao_erro
erro_log:
    
    ucomisd double_zero, %xmm0
    mov $errolog, %rcx
    cmovbe %rcx, %rdi
    jbe erro

    ucomisd double_um, %xmm1
    mov $errologbase, %rcx
    cmove %rcx, %rdi
    je erro

    ucomisd double_zero, %xmm1
    mov $errologbase, %rcx
    cmovbe %rcx, %rdi
    jbe erro

    jmp nao_erro
erro_arranjo:

    ucomisd %xmm1, %xmm0
    mov $erroordem, %rcx
    cmovb %rcx, %rdi
    jb erro
    
    jmp nao_erro
erro_fatorial:
    ucomisd double_zero, %xmm0
    mov $erroopnegativo, %rcx
    cmovb %rcx, %rdi
    jb erro
    jmp nao_erro
erro_inverso:
    ucomisd double_zero, %xmm0
    mov $erroinversozero, %rcx
    cmove %rcx, %rdi
    je erro
    jmp nao_erro

erro_raiz:
    ucomisd double_zero, %xmm0
    mov $erroopnegativo, %rcx
    cmovb %rcx, %rdi
    jb erro
    jmp nao_erro
erro:
    call printf
    movsd double_um, %xmm0
    jmp fim_verifica

nao_erro:
    sub $16, %rsp
    movsd double_zero, %xmm0
    add $16, %rsp

fim_verifica:

    mov %rbp, %rsp
    pop %rbp
    ret
