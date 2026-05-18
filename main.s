.global main

.bss
    .comm   operando, 8 # Double ou Quad
    .comm   operador, 1 # char
    .comm   operando2, 8 # Double Double ou Quad
    .comm   aux, 8 # Variável auxiliar para mover valores da pilha de float para xmm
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
    msg_operando: .asciz "Digite o primeiro operando: "
    msg_operando2: .asciz "Digite o segundo operando: "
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

    mov $operando, %rbx
    call le_operando

loop_operador:
    call le_operador
    movb operador, %al
    # IFs 

    cmp $'+', %al
    je adicao
    cmp $'-', %al
    je subtracao
    cmp $'*', %al
    je multiplicacao
    cmp $'/', %al
    je divisao
    cmp $'^', %al
    je exponenciacao
    cmp $'c', %al
    je combinacao
    cmp $'a', %al
    je arranjo
    cmp $'!', %al
    je prep_fatorial
    cmp $'i', %al
    je inverso
    cmp $'r', %al
    je raiz
    cmp $'l', %al
    je logaritmo
    cmp $'p', %al
    je prep_prox_primo
    mov $errooperador, %rdi
    call printf
    jmp loop_operador
calculadora_fim:
    mov %rax, %rsi
    call printf
    mov %rbp, %rsp
    pop %rbp
    ret

# Le um operador e guarda em operador
le_operador:
    push %rbp
    mov %rsp, %rbp

    push %rdi # ACho que não precisa desses pushs e pops, a gente quase não usa rdi e rsi
    push %rsi

    mov $msg_operador, %rdi
    call printf

    mov $fmt_operador, %rdi
    mov $operador, %rsi
    call scanf

    mov operador, %rbx

    pop %rsi
    pop %rdi

    mov %rbp, %rsp
    pop %rbp
    ret

# Converte o valor de st(0) para inteiro e guarda em %rbx
converte_float2int:
    fstpl aux
    movsd aux, %xmm0
    cvttsd2si %xmm0, %rbx
    ret

# Lê um operando e guarda no endereço guardado em %rbx
le_operando:
    push %rbp
    mov %rsp, %rbp

    push %rdi
    push %rsi

    mov $msg_operando, %rdi
    call printf

    movq $fmt_operando, %rdi
    movq $operando, %rsi
    call scanf

    movsd operando, %xmm0

    pop %rsi
    pop %rdi

    mov %rbp, %rsp
    pop %rbp
    ret

veri_soma:

    cmp $43, %rbx # Verifica se o sinal é + pela tabela ascii
    je prep_soma
    jmp veri_sub

prep_soma:

    movsd %xmm0, operando # Salva o valor atual de %xmm0 na memória temporariamente
    fldl operando
    
    call le_operando2
    
    fstpl operando # Desempilha o 1º operando st(0) direto para a memória
    movsd operando, %xmm0 # Recupera o valor da memória de volta para o %xmm0
    
    call soma
    call print_double
    jmp encerra # depois pular para o print

veri_sub:

    cmp $45, %rbx # Verifica se o sinal é + pela tabela ascii
    je prep_sub
    jmp prox_veri

prep_sub:
    
    movsd %xmm0, operando
    fldl operando
    
    call le_operando2
    
    fstpl operando 
    movsd operando, %xmm0 
    
    call subtracao
    call print_double
    jmp encerra

prox_veri:
encerra:
    pop %rcx
    pop %rbx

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
    mov %rsp, %rbp

    subsd %xmm1, %xmm0  # %xmm0 = %xmm0 - %xmm1

    mov %rbp, %rsp
    pop %rbp
    ret


# Calcula a multiplicação entre dois operandos e armazena em %rax
multiplicacao:


# Calcula a divisão entre dois operandos e armazena em %rax
# O divisor não pode ser 0
divisao:

# Calcula a exponenciação entre dois operandos e armazena em %rax
exponenciacao:

# Calcula a combinação simples entre dois operandos e armazena em %rax
# Os operadores devem ser inteiros e não negativos
combinacao:

# Calcula o arranjo simples entre dois operandos e armazena em %rax
# Os operadores devem ser inteiros e não negativos
arranjo:

# Calcula o fatorial do operando armazena em %rax
# Os operadores devem ser inteiros e não negativos
prep_fatorial:
    call fatorial
    mov $resultado_i, %rdi
    jmp calculadora_fim
fatorial:
    push %rbp
    mov %rsp, %rbp
    fldl operando
    call converte_float2int
    cmp $0, %rbx
    mov $erroopnegativo, %rdi
    jbe erro
    movq %rbx, %rcx
    mov $1, %rax
loop_fat:
    cmp $1, %rbx
    jbe fim_loop_fat
    mulq %rbx
    subq $1, %rbx
    jmp loop_fat
fim_loop_fat:
    mov %rbp, %rsp
    pop %rbp
    ret

# Calcula o inverso (1/x) do operando e armazena em %rax
# O valor não pode ser 0
inverso:

# Calcula a raiz quadrada do operando e armazena em %rax
raiz:

# Calcula o logarítmo entre dois operandos e armazena em %rax
# Add restrição
logaritmo:


# Encontra o próximo primo do operando. Retorna em %rax o valor
prep_prox_primo:
    call prox_primo
    mov $resultado_i, %rdi
    jmp calculadora_fim
prox_primo:
    push %rbp
    mov %rsp, %rbp

    fldl operando    
    call converte_float2int # Coloca o operando em %rbx
prox_primo_loop:
    add $1, %rbx
encontra_primo: # verifica se %rbx tem um número primo
    movq $2, %rcx
    movq %rbx, aux
    fildl aux
    fsqrt
    push %rbx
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

# Exibe um erro que está em %rdi e reinicia a calculadora
erro:
# Lê um operando e guarda em %xmm1
le_operando2:
    push %rbp
    mov %rsp, %rbp

    push %rdi
    push %rsi

    mov $msg_operando2, %rdi
    call printf

    movq $fmt_operando, %rdi
    movq $operando2, %rsi
    call scanf

    movsd operando2, %xmm1

    pop %rsi
    pop %rdi

    mov %rbp, %rsp
    pop %rbp
    ret


