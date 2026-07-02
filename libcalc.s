#trabalho 1:
.globl soma, subtracao, multiplicacao, divisao, exponenciacao, combinacao, raiz, arranjo, fatorial, logaritmo, inverso, prox_primo
.globl verifica, le_operador, le_operando_c, print_double_c, print_int

#trabalho 2:
.globl print_double
.globl cvtf2s
.globl verifica_operador
.globl verifica_numero
.globl busca_operando
.globl le_operando
.globl le_int
.globl calculadora


.bss
    .globl operando
    .globl operador
    .globl string_saida
    .globl string_entrada
    .globl tabela
    .comm   operando, 8    # Double
    .comm   operador, 1    # Char
    .comm string_saida, 100
    .comm string_entrada, 100
    .comm tabela, 468 # 26 slots de 18 bytes

.section .rodata
    .globl errodivisao
    .globl erroopnegativo
    .globl erroinversozero
    .globl erroordem
    .globl errolog
    .globl errologbase
    .globl errooperador
    .globl double_zero
    .globl double_um
    .globl double_dez
    .globl mensagem_erro
    .globl len_mensagem_erro
    .globl bl
    errodivisao: .asciz "Erro! Divisao por zero!\n"
    erroopnegativo: .asciz "Erro! Operando negativo!\n"
    erroinversozero: .asciz "Erro! Não é possível calcular o inverso de zero!\n"
    erroordem: .asciz "Erro! Primeiro operando deve ser maior que o segundo!\n"
    errolog: .asciz "Erro! Logaritmando deve ser maior que zero!\n"
    errologbase: .asciz "Erro! A base deve ser maior que zero e diferente de um!\n"
    errooperador: .asciz "Erro! Operador inválido, tente novamente!\n"

    double_zero: .double 0.0
    double_um:   .double 1.0
    double_dez: .double 10.0
    double_menos_um: .double -1.0
    mensagem_erro: .asciz "Entrada Inválida!\n"
    len_mensagem_erro = .-mensagem_erro
    bl: .asciz "\n"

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

.text

# Le um operador e guarda em *operador*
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
le_operando_c:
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
print_double_c:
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
    movsd double_zero, %xmm2 # flag de negativo
    movsd double_menos_um, %xmm3

    ucomisd %xmm2, %xmm0
    je exp_zero

    ucomisd %xmm2, %xmm0
    jb exp_negativo

    jmp corpo_exponenciacao
exp_zero:
    movsd %xmm2, %xmm0
    jmp fim_exponenciacao

exp_negativo:
    mulsd %xmm3, %xmm0
    cvttsd2si %xmm1, %rax
    test $1, %rax
    jz corpo_exponenciacao
    movsd double_um, %xmm2

corpo_exponenciacao:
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

    ucomisd double_um, %xmm2
    jne fim_exponenciacao

    mulsd %xmm3, %xmm0

fim_exponenciacao:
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
    movsd %xmm0, %xmm1
    movsd (%rsp), %xmm0
    movsd %xmm1, (%rsp) # troca os dois

    call fatorial ## xmm0 = r!
    movsd (%rsp), %xmm1
    add $16, %rsp #aqui xmm0 = arranjo e xmm1 = r
    divsd %xmm0, %xmm1
    movsd %xmm1, %xmm0

    mov %rbp, %rsp
    pop %rbp
    ret

# Calcula o arranjo simples entre dois operandos e armazena em %xmm0
arranjo:
    push %rbp
    mov %rsp, %rbp

    movsd %xmm0, %xmm3
    subsd %xmm1, %xmm3 #xmm3 = n - r

    call fatorial
    movsd %xmm0, %xmm4 # xmm4 = n!
    movsd %xmm3, %xmm0
    call fatorial ## xmm0 = (n-r)!

    divsd %xmm0, %xmm4
    movsd %xmm4, %xmm0
    roundsd $0x00, %xmm0, %xmm0 # Arredonda para o mais próximo

    mov %rbp, %rsp
    pop %rbp
    ret

# Calcula o fatorial do operando armazena em %xmm0
# Os operadores devem ser inteiros e não negativos
fatorial:
    push %rbp
    mov %rsp, %rbp
    roundsd $0x01, %xmm0, %xmm0
    movsd double_um, %xmm1 # Acumulador
    movsd double_um, %xmm2
loop_fat:
    ucomisd %xmm0, %xmm2
    ja fim_loop_fat
    mulsd %xmm0, %xmm1
    subsd %xmm2, %xmm0
    jmp loop_fat
fim_loop_fat:
    movsd %xmm1, %xmm0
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

# Encontra o próximo primo do %xmm0. Retorna em %rax o valor
prox_primo:
    push %rbp
    mov %rsp, %rbp

    cvtsd2si %xmm0, %rax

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


#FUNÇÕES TRABALHO 2!
# Printa o número que está em xmm0
print_double:
    push %rbp
    mov %rsp, %rbp

    call cvtf2s

    mov $string_saida, %rsi
    mov $1, %rdi
    mov $1, %rax
    mov $50, %rdx
    syscall

    mov $bl, %rsi
    mov $1, %rdi
    mov $1, %rax
    mov $1, %rdx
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

finaliza_converte:

    mov %rbp, %rsp
    pop %rbp
    ret


# Verifica se o operador apontado por %rdi é
# válido. Retorna 1 caso não seja e 0 caso seja em Rax
# retorna em %rcx 0 caso não precise de outro operando e 1 caso precise
verifica_operador:
    push %rbp
    mov %rsp, %rbp

    xor %rax, %rax
    movb (%rdi), %al

    cmp $'+', %al
    je segundo_op
    cmp $'-', %al
    je segundo_op
    cmp $'*', %al
    je segundo_op
    cmp $'/', %al
    je segundo_op
    cmp $'^', %al
    je segundo_op
    cmp $'c', %al
    je segundo_op
    cmp $'a', %al
    je segundo_op
    cmp $'!', %al
    je op_valido
    cmp $'i', %al
    je op_valido
    cmp $'r', %al
    je op_valido
    cmp $'l', %al
    je segundo_op
    cmp $'p', %al
    je op_valido


    mov $1, %rax
    jmp fim_verifica_operador
segundo_op:
    xor %rax, %rax
    mov $1, %rcx
    jmp fim_verifica_operador
op_valido:
    xor %rax, %rax
    xor %rcx, %rcx

fim_verifica_operador:
    mov %rbp, %rsp
    pop %rbp
    ret

# Verifica se o que está sendo apontado por %rdi é
# um número ou não
# se começa com - e tem numero depois ou começa com numero
verifica_numero:
    push %rbp
    mov %rsp, %rbp

    cmpb $'-', (%rdi)
    je eh_negativo
    cmpb $'0', (%rdi)
    jb n_numero
    cmpb $'9', (%rdi)
    ja n_numero
    jmp eh_numero

eh_negativo:
    cmpb $'0', 1(%rdi)
    jb n_numero
    cmpb $'9', 1(%rdi)
    ja n_numero

eh_numero:
    mov $0, %rax
    jmp fim_verifica_numero
n_numero:
    mov $1, %rax
fim_verifica_numero:
    mov %rbp, %rsp
    pop %rbp
    ret


# Busca o operando referente a os próximos caracteres
# da string apontada por %rdi
# se tiver um erro ele retorna 1 em rax
busca_operando:
    push %rbp
    mov %rsp, %rbp


    cmpb $'-', (%rdi)
    je busca_numero
    cmpb $'0', (%rdi)
    jb busca_letra
    cmpb $'9', (%rdi)
    ja busca_letra

busca_numero:
    call verifica_numero
    cmp $1, %rax
    je erro_busca
    call le_operando
    xor %rax, %rax
    jmp fim_busca_operando

busca_letra:

    cmpb $'a', (%rdi)
    jb erro_busca
    cmpb $'z', (%rdi)
    ja erro_busca
    xor %rax, %rax
    movb (%rdi), %al
    sub $'a', %al # ID da letra 0 - 25

    mov $18, %rcx
    mul %rcx

    mov $tabela, %rsi
    add %rax, %rsi

    cmpb $0, (%rsi)
    je erro_busca
    cmpb $9, (%rsi)
    ja erro_busca

    cmpb $1, (%rsi)       # variável
    je busca_var

    cmpb $'(', 1(%rdi)
    jne erro_busca


    cmpb $2, (%rsi)
    je busca_f_var
    cmpb $3, (%rsi)
    je busca_f_zero_p
    cmpb $4, (%rsi)
    je busca_f_so_p
    cmpb $5, (%rsi)
    je busca_pc
    cmpb $6, (%rsi)
    je busca_p_p
    cmpb $7, (%rsi)
    je busca_p_segundo
    cmpb $8, (%rsi)
    je busca_xy
    cmpb $9, (%rsi)
    je busca_yx

busca_var:
    inc %rsi
    movsd (%rsi), %xmm0
    mov $0, %rax
    inc %rdi
    jmp fim_busca_operando

busca_f_var:
    inc %rsi
    movsd (%rsi), %xmm0
    mov $0, %rax
    add $3, %rdi
    jmp fim_busca_operando

busca_f_zero_p:

    inc %rsi
    movsd (%rsi), %xmm0
    add $8, %rsi
    movb (%rsi), %al
    add $1, %rsi
    movsd (%rsi), %xmm1

    call calculadora
    ucomisd double_um, %xmm1
    je erro_busca

    add $3, %rdi
    mov $0, %rax
    jmp fim_busca_operando

busca_f_so_p:
    add $2, %rdi
    call busca_operando
    mov $0, %rax
    inc %rdi
    jmp fim_busca_operando

busca_pc:
    add $2, %rdi
    push %rsi
    call busca_operando
    pop %rsi

    inc %rsi
    movsd (%rsi), %xmm1
    add $8, %rsi
    movb (%rsi), %al

    call calculadora
    ucomisd double_um, %xmm1
    je erro_busca
    inc %rdi
    mov $0, %rax
    jmp fim_busca_operando

busca_p_p:
    inc %rsi

    add $2, %rdi
    push %rsi
    call busca_operando
    pop %rsi
    movsd %xmm0, %xmm1

    movb (%rsi), %al

    call calculadora
    ucomisd double_um, %xmm1
    je erro_busca
    inc %rdi
    mov $0, %rax
    jmp fim_busca_operando

busca_p_segundo:
    add $2, %rdi
    push %rsi
    call busca_operando
    pop %rsi
    movsd %xmm0, %xmm1

    inc %rsi
    movsd (%rsi), %xmm0
    add $8, %rsi
    movb (%rsi), %al

    call calculadora
    ucomisd double_um, %xmm1
    je erro_busca
    inc %rdi
    mov $0, %rax
    jmp fim_busca_operando

busca_xy:
    inc %rsi

    add $2, %rdi
    push %rsi
    call busca_operando
    pop %rsi
    sub $16, %rsp
    movsd %xmm0, (%rsp)

    inc %rdi

    push %rsi
    call busca_operando
    pop %rsi

    movsd %xmm0, %xmm1
    movsd (%rsp), %xmm0
    add $16, %rsp

    movb (%rsi), %al

    call calculadora
    ucomisd double_um, %xmm1
    je erro_busca
    inc %rdi
    mov $0, %rax
    jmp fim_busca_operando
busca_yx:
    inc %rsi

    add $2, %rdi
    push %rsi
    call busca_operando
    pop %rsi
    sub $16, %rsp
    movsd %xmm0, (%rsp)


    inc %rdi

    push %rsi
    call busca_operando
    movsd (%rsp), %xmm1
    add $16, %rsp
    pop %rsi

    movb (%rsi), %al

    call calculadora
    ucomisd double_um, %xmm1
    je erro_busca
    inc %rdi
    mov $0, %rax
    jmp fim_busca_operando
erro_busca:
    mov $1, %rax


fim_busca_operando:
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
    cmp $1, %rcx #codigo de neg do le_inteiro
    je soma_negativo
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

    xor %r9, %r9
    xor %rdx, %rdx
    popw %dx
    cmpw $'-', %dx
    cmovne %r9, %rcx #cód de positivo
    jne fim_le_valor

mult_neg:
    negq %rax
    movq $1, %rcx #sinal de negativo para nao quebrar em -0.xxx

fim_le_valor:

    mov %rbp, %rsp
    pop %rbp
    ret



# Recebe o primeiro operando em %xmm0 o segundo em %xmm1 e
# o operador em %al. O resultado é em %xmm0 e %xmm1 tem o código de erro
calculadora:
    push %rbp
    mov %rsp, %rbp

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
    je prep_comb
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

    jmp erro_calc

    prep_soma:
    call soma
    jmp sucesso_calc

    prep_sub:
    call subtracao
    jmp sucesso_calc

    prep_mult:
    call multiplicacao
    jmp sucesso_calc

    prep_div:
    ucomisd double_zero, %xmm1
    je erro_calc
    call divisao
    jmp sucesso_calc

    prep_exp:
    finit
    call exponenciacao
    jmp sucesso_calc

    prep_comb:
    ucomisd double_zero, %xmm0
    jb erro_calc
    ucomisd double_zero, %xmm1
    jb erro_calc
    ucomisd %xmm0, %xmm1
    ja erro_calc
    call combinacao
    jmp sucesso_calc

    prep_arranjo:

    ucomisd double_zero, %xmm0
    jb erro_calc
    ucomisd double_zero, %xmm1
    jb erro_calc
    ucomisd %xmm0, %xmm1
    ja erro_calc
    call arranjo
    jmp sucesso_calc

    prep_fatorial:

    ucomisd double_zero, %xmm0
    jb erro_calc

    call fatorial
    jmp sucesso_calc

    prep_log:

    ucomisd double_zero, %xmm0
    jbe erro_calc

    ucomisd double_zero, %xmm1
    jbe erro_calc

    ucomisd double_um, %xmm1
    je erro_calc
    finit
    call logaritmo
    jmp sucesso_calc

    prep_prox_primo:
    call prox_primo
    cvtsi2sd %rax, %xmm0
    jmp sucesso_calc

    prep_inverso:
    ucomisd double_zero, %xmm0
    je erro_calc
    finit
    call inverso
    jmp sucesso_calc

    prep_raiz:
    ucomisd double_zero, %xmm0
    jb erro_calc
    call raiz
    jmp sucesso_calc

sucesso_calc:
    pxor %xmm1, %xmm1
    jmp fim_calc

erro_calc:
    movsd double_um, %xmm1

fim_calc:
    mov %rbp, %rsp
    pop %rbp
    ret
