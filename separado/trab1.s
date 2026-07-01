.global main
.extern soma, subtracao, multiplicacao, divisao, exponenciacao, combinacao, raiz, arranjo, fatorial, logaritmo, inverso, prox_primo
.extern verifica, le_operando_c, print_double_c, le_operador, print_int
.extern errodivisao
.extern erroopnegativo
.extern erroinversozero
.extern erroordem
.extern errolog
.extern errologbase
.extern errooperador
.extern double_zero
.extern double_um

.extern operador
.extern operando
.bss
    .comm   confirmacao, 1

.data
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
    cmpb $'Y', %al
    je main_loop

    mov %rbp, %rsp
    pop %rbp
    ret

calculadora:
    push %rbp
    mov %rsp, %rbp
    finit
    call le_operando_c ## Está em operando

loop_operador:
    call le_operador
    xor %rax, %rax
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
    mov $errooperador, %rdi
    call printf
    jmp loop_operador

prep_soma:
    # Primeiro operando em operando
    movsd operando, %xmm0
    sub $16, %rsp
    movsd %xmm0, (%rsp)
    call le_operando_c
    movsd operando, %xmm1
    movsd (%rsp), %xmm0
    add $16, %rsp

    call soma               # Faz %xmm0 = %xmm0 + %xmm1
    call print_double_c
    jmp calculadora_fim

prep_sub:
    movsd operando, %xmm0
    sub $16, %rsp
    movsd %xmm0, (%rsp)
    call le_operando_c # Le operando suja o xmm0
    movsd operando, %xmm1
    movsd (%rsp), %xmm0
    add $16, %rsp


    call subtracao          # Faz %xmm0 = %xmm0 - %xmm1

    call print_double_c
    jmp calculadora_fim

prep_mult:

    movsd operando, %xmm0
    sub $16, %rsp
    movsd %xmm0, (%rsp)
    call le_operando_c
    movsd operando, %xmm1
    movsd (%rsp), %xmm0
    add $16, %rsp

    call multiplicacao

    call print_double_c

    jmp calculadora_fim


prep_div:
    sub $16, %rsp
    movsd operando, %xmm0
    movsd %xmm0, (%rsp)
    call le_operando_c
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

    call print_double_c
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
    call print_double_c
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
    call print_double_c
    jmp calculadora_fim

prep_exp:
    sub $16, %rsp
    movsd operando, %xmm0
    movsd %xmm0, (%rsp)
    call le_operando_c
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
    call print_double_c
    jmp calculadora_fim

prep_comb:
    sub $16, %rsp
    movsd operando, %xmm0
    movsd %xmm0, (%rsp)
    call le_operando_c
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
    call print_double_c
    jmp calculadora_fim

prep_arranjo:
    sub $16, %rsp
    movsd operando, %xmm0
    movsd %xmm0, (%rsp)
    call le_operando_c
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
    call print_double_c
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
    call print_double_c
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
    call le_operando_c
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

    call print_double_c
    jmp calculadora_fim

calculadora_fim:

    mov %rbp, %rsp
    pop %rbp
    ret
