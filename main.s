.global main

.bss
    .comm   operando, 8 # Double ou Quad
    .comm   operador, 1 # char
    .comm   operando2, 8 # Double ou Quad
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
    je prep_soma
    cmp $'-', %al
    je prep_sub
    cmp $'*', %al
    je prep_mult
    cmp $'/', %al
    je prep_div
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
    je prep_raiz
    cmp $'l', %al
    je logaritmo
    cmp $'p', %al
    je prep_prox_primo
    mov $errooperador, %rdi
    call printf
    jmp loop_operador

prep_soma:
    # O primeiro operando já está a salvo na variável 'operando'
    call le_operando2       # Pede o segundo operando (já vai para %xmm1)

    movsd operando, %xmm0   # Carrega o primeiro operando da memória para %xmm0

    call soma               # Faz %xmm0 = %xmm0 + %xmm1
    call print_double
    jmp calculadora_fim 

prep_sub:
    call le_operando2       # Pede o segundo operando (já vai para %xmm1)

    movsd operando, %xmm0   # Carrega o primeiro operando da memória para %xmm0

    call subtracao          # Faz %xmm0 = %xmm0 - %xmm1
    call print_double
    jmp calculadora_fim

prep_mult:
    call le_operando2

    movsd operando, %xmm0 # Carrega o primeiro operando da memória para %xmm0
    call multiplicacao
    call print_double
    jmp calculadora_fim 
    

prep_div:
    call le_operando2

    movsd operando, %xmm0

    xor %rax, %rax
    call divisao
    cmp $1, %rax
    je p_errodiv

    call print_double
    jmp calculadora_fim

p_errodiv:
    
    movq $errodivisao, %rdi
    call printf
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

prep_fatorial:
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

calculadora_fim:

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
    push %rbp
    mov %rsp, %rbp
    fstpl aux
    movsd aux, %xmm0
    cvttsd2si %xmm0, %rbx
    mov %rbp, %rsp
    pop %rbp
    ret

# Lê um operando e guarda no endereço guardado em %xmm0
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


# Calcula a divisão entre dois operandos e armazena em %xmm0
# O divisor não pode ser 0
divisao:
    push %rbp
    movq %rsp, %rbp
    
    # Cria um registrador temporário zerado para comparar com %xmm1 (divisor)
    xorpd %xmm2, %xmm2
    ucomisd %xmm2, %xmm1    # Compara o divisor (%xmm1) com 0.0 (%xmm2)
    je erro_div             # Se for igual a 0, pula para o erro

    divsd %xmm1, %xmm0      # %xmm0 = %xmm0 / %xmm1
    movq $0, %rax           # Código de sucesso

    
   
    jmp final_div
erro_div:
    
    movq $1, %rax #usado como código de erro
    

final_div:
    movq %rbp, %rsp
    pop %rbp
    ret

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

# Calcula a raiz quadrada do operando em %xmm0 e armazena em %xmm0
# Retorna 0 em %rax se sucesso, ou 1 se o operando for negativo
raiz:
    push %rbp
    mov %rsp, %rbp

    # versão xmm
    #xorpd %xmm1, %xmm1     
    #ucomisd %xmm1, %xmm0   # Compara %xmm0 (operando) com %xmm1 (0.0)
    #jb erro_raiz            
    #sqrtsd %xmm0, %xmm0    # %xmm0 = raiz_quadrada(%xmm0)
    
    fldl operando
    fldz
    FCOM %st(1)
    fadd %st(1) # soma para não ter que usar o store
    jb erro_raiz
    fsqrt #st(0) = sqrt(st(0))
    movq $0, %rax           # Código de sucesso
    fstpl aux
    movsd aux, %xmm0
    jmp final_raiz
    mov $0, %rax           # Código de sucesso
    jmp final_raiz

erro_raiz:
    mov $1, %rax           # Código de erro

final_raiz:
    mov %rbp, %rsp
    pop %rbp
    ret

# Calcula o logarítmo entre dois operandos e armazena em %rax
# Add restrição
logaritmo:


# Encontra o próximo primo do operando. Retorna em %rax o valor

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


