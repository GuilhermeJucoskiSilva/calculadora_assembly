.global main

.bss
    .comm   operando, 8 # Double
    .comm   operador, 1 # Char
    .comm   operando2, 8 # Double

.section .rodata
    errodivisao: .asciz "Erro! Divisao por zero"
    erroopnegativo: .asciz "Erro! Operador negativo"
    #erronotint: .asciz "Erro! Operador deve ser inteiro"
    erroordem: .asciz "Erro! Primeiro operador deve ser > que o segundo"
    errolog: .asciz "Erro! Logaritmando deve ser > 0"
    errologbase: .asciz "Erro! A base deve ser > 0 e != 1"
.data
    msg_operando: .asciz "Digite o primeiro operando: "
    msg_operando2: .asciz "Digite o segundo operando: "
    fmt_operando: .asciz "%lf"
    msg_operador: 
        .ascii "Operadores\n"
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
        .ascii "(p) Primo\n"
        .asciz "Digite o operador: "
    fmt_operador: .asciz "%c"
    resultado_f: .asciz "Resultado: %lf\n"
    resultado_i: .asciz "Resultado: %d"
    msg_confirmacao: .asciz "Deseja realizar outra operação? (Y/N): "
    fmt_confirmacao: .asciz "%c\n"
.text

main:
    push %rbp
    

    call le_operador
    call le_operando
    call calculadora
    
    pop %rbp
    ret


# Le uma operador e guarda em %rbx
le_operador:
    push %rbp
    mov %rsp, %rbp

    push %rdi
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

# Lê um operando e guarda em %xmm0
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

# Pega um double de %algum e converte para inteiro (truncando a parte decimal) e armazena em algum *lugar ai*
conterte_int:

# Recebe o operador em %rbx, primeiro operando em %rcx e caso necessário, 
# o segundo operando será lido e depois registrado em %rdx
calculadora:

    push %rbp
    mov %rsp, %rbp

    push %rbx
    push %rcx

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

# Calcula a multiplicação entre dois operandos em %rcx e %rdx e armazena em %rax
multiplicacao:


# Calcula a divisão entre dois operandos em %rcx e %rdx e armazena em %rax
# O divisor não pode ser 0
divisao:

# Calcula a exponenciação entre dois operandos em %rcx e %rdx e armazena em %rax
exponenciacao:

# Calcula a combinação simples entre dois operandos em %rcx e %rdx e armazena em %rax
# Os operadores devem ser inteiros e não negativos
combinacao:

# Calcula o arranjo simples entre dois operandos em %rcx e %rdx e armazena em %rax
# Os operadores devem ser inteiros e não negativos
arranjo:

# Calcula o fatorial do operador em %rcx armazena em %rax
# Os operadores devem ser inteiros e não negativos
fatorial:


# Calcula o inverso (1/x) do operador em %rcx armazena em %rax
# O valor não pode ser 0
inverso:

# Calcula a raiz quadrada do operador em %rcx armazena em %rax
raiz:

# Calcula o logarítmo entre dois operandos em %rcx e %rdx e armazena em %rax
# Add restrição
log:


primo:

