.global main
.extern print_double
.extern cvtf2s
.extern verifica_operador
.extern verifica_numero
.extern busca_operando
.extern le_operando
.extern le_int
.extern calculadora
.extern double_zero
.extern double_um
.extern double_dez
.extern mensagem_erro
.extern len_mensagem_erro
.extern bl
.extern errodivisao

.extern string_saida
.extern string_entrada
.extern tabela

.data
.section .rodata
    mensagem_input: .asciz "PIHS/Trabalho_2 $ "
    len_mensagem_input = .-mensagem_input
    mensagem_start: .asciz "-----===Calculadora Assembly===-----\n\n"
    len_mensagem_start = .-mensagem_start
    mensagem_exit: .asciz "---=== Até Mais ===---\n"
    len_mensagem_exit = .-mensagem_exit
.text
main:
    push %rbp
    mov %rsp, %rbp

    mov $1, %rax
    mov $0, %rdi
    mov $len_mensagem_start, %rdx
    mov $mensagem_start, %rsi
    syscall

loop_scan:
    mov $string_saida, %rdi
    mov $0, %al
    mov $100, %rcx
    rep stosb
    mov $0, %al
    mov $100, %rcx
    mov $string_entrada, %rdi
    rep stosb
    # Isso aqui é para limpar a memória
    # Tava ficando lixo na variável de saída, daí tava dando merda

    call scan
    cmp $1, %rax
    jne loop_scan

    mov $1, %rax
    mov $0, %rdi
    mov $len_mensagem_exit, %rdx
    mov $mensagem_exit, %rsi
    syscall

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
    mov $100, %rdx
    syscall

    mov $string_entrada, %rdi
    call verifica_numero
    cmp $0, %rax
    je numero

    jmp nao_numero

numero:
    call le_operando
corpo_calc:
    xor %rax, %rax
    mov (%rdi), %al
    call verifica_operador
    cmp $1, %rax
    je erro_entrada
    xor %rax, %rax
    mov (%rdi), %al
    cmp $1, %rcx
    jne calcula

pega_segundo_op: # Aqui o segundo op pode ser var ou func
    inc %rdi
    cmpb $'\n', (%rdi)
    je erro_entrada
    push %rax
    sub $16, %rsp
    movsd %xmm0, (%rsp)
    call busca_operando
    cmp $1, %rax
    je erro_entrada
    movsd %xmm0, %xmm1
    movsd (%rsp), %xmm0
    add $16, %rsp
    pop %rax

calcula:
    call calculadora
    ucomisd double_um, %xmm1
    je erro_entrada
    call print_double

    xor %rax, %rax
    jmp fim_scan

nao_numero:
    xor %rax, %rax
    movl (%rdi), %eax
    cmpl $0x74697865, %eax # exit ao contrario kkkkkkkkk
    je exit

    cmpb $'a', (%rdi)
    jb erro_entrada
    cmpb $'z', (%rdi)
    ja erro_entrada

    cmpb $'(', 1(%rdi)
    je funcoes

var:
    cmpb $'=', 1(%rdi)
    je def_var
le_var:

    call busca_operando
    cmp $1, %rax
    je erro_entrada

    cmpb $'\n', (%rdi)
    je print_var

    jmp corpo_calc

print_var:
    call print_double
    xor %rax, %rax
    jmp fim_scan

def_var:
    xor %rax, %rax
    movb (%rdi), %al
    sub $'a', %al
    mov $18, %rcx
    mul %rcx

    mov $tabela, %rsi
    add %rax, %rsi

    add $2, %rdi
    push %rsi
    cmpb $'\n', (%rdi)
    je erro_entrada
    call busca_operando
    cmpb $'\n', (%rdi)
    je fim_def_var

    movb (%rdi), %al
    push %rax
    call verifica_operador
    cmp $1, %rax
    je erro_entrada

    cmp $1, %rcx
    jne calc_def_var

    inc %rdi
    sub $16, %rsp
    movsd %xmm0, (%rsp)

    call busca_operando
    cmp $1, %rax
    je erro_entrada
    movsd %xmm0, %xmm1
    movsd (%rsp), %xmm0
    add $16, %rsp

calc_def_var:
    pop %rax
    call calculadora
    ucomisd double_um, %xmm1
    je erro_entrada

fim_def_var:
    pop %rsi
    movb $1, (%rsi)
    inc %rsi
    movsd %xmm0, (%rsi)

    xor %rax, %rax
    jmp fim_scan

funcoes:

    mov %rdi, %rsi
    inc %rsi ## rsi aponta para o primeiro (

loop_procura_igual:
    inc %rsi
    cmpb $'\n', (%rsi)
    je erro_entrada
    cmpb $')', (%rsi)
    jne loop_procura_igual
    cmpb $'=', 1(%rsi)
    je def_func

le_func:

    call busca_operando
    cmp $1, %rax
    je erro_entrada

    cmpb $'\n', (%rdi)
    je printa_func

    jmp corpo_calc


printa_func:
    call print_double
    xor %rax, %rax
    jmp fim_scan

def_func:
    xor %rax, %rax
    movb (%rdi), %al
    sub $'a', %al
    mov $18, %rcx
    mul %rcx

    mov $tabela, %rsi
    add %rax, %rsi
    push %rsi ## %rsi tem o endereço da func

    add $2, %rdi
    cmpb $')', (%rdi)
    je func_zero_p
    cmpb $'z', (%rdi)
    ja erro_entrada
    cmpb $'a', (%rdi)
    jb erro_entrada

    xor %rdx, %rdx
    movb (%rdi), %dl # %dl tem o primeiro parametro

    inc %rdi
    cmpb $')', (%rdi)
    je func_um_p
    cmpb $',', (%rdi)
    jne erro_entrada

    inc %rdi

    cmpb $'z', (%rdi)
    ja erro_entrada
    cmpb $'a', (%rdi)
    jb erro_entrada

    xor %rcx, %rcx
    movb (%rdi), %cl # %cl tem o segundo parametro

    inc %rdi
    cmpb $')', (%rdi)
    je func_dois_p

    jmp erro_entrada

func_zero_p:
    add $2, %rdi

    call verifica_numero
    cmp $1, %rax
    je erro_entrada

    call le_operando ## xmm0 tem o op1
    cmpb $'\n', (%rdi)
    je func_zero_p_sem_operador
    jmp func_zero_p_com_operador

func_zero_p_sem_operador:
    pop %rsi
    movb $2, (%rsi)
    inc %rsi
    movsd %xmm0, (%rsi)

    xor %rax, %rax
    jmp fim_scan

func_zero_p_com_operador:
    call verifica_operador
    cmp $1, %rax
    je erro_entrada
    movb (%rdi), %al
    cmp $0, %rcx
    je func_zero_p_com_operador_escreve

    inc %rdi
    xor %rcx, %rcx
    mov %al, %cl
    call verifica_numero
    cmp $1, %rax
    je erro_entrada
    mov %cl, %al

    sub $16, %rsp
    movsd %xmm0, (%rsp)
    push %rax
    call le_operando
    pop %rax
    movsd %xmm0, %xmm1
    movsd (%rsp), %xmm0
    add $16, %rsp
    jmp func_zero_p_com_operador_escreve

func_zero_p_com_operador_escreve:

    pop %rsi
    movb $3, (%rsi)
    add $1, %rsi
    movsd %xmm0, (%rsi)
    add $8, %rsi
    movb %al, (%rsi)
    add $1, %rsi
    movsd %xmm1, (%rsi)
    xor %rax, %rax
    jmp fim_scan

func_um_p:
    add $2, %rdi
    cmp %dl, (%rdi)
    je func_p_primeiro
    call verifica_numero
    cmp $1, %rax
    je erro_entrada

    push %rdx
    call le_operando
    pop %rdx
    cmpb $'\n', (%rdi)
    je func_zero_p_sem_operador ## Se é um f(x)=20
    movb (%rdi), %al
    push %rax ## Empilha o operador
    call verifica_operador
    cmp $1, %rax
    je erro_entrada
    pop %rax
    cmp $0, %rcx
    je func_zero_p_com_operador_escreve ## f(x)=20l


    inc %rdi
    cmp %dl, (%rdi)
    je func_p_segundo

    push %rax
    call verifica_numero
    cmp $1, %rax
    je erro_entrada

    #f()=20+20
    sub $16, %rsp
    movsd %xmm0, (%rsp)
    call le_operando
    movsd %xmm0, %xmm1
    movsd (%rsp), %xmm0
    add $16, %rsp

    pop %rax
    jmp func_zero_p_com_operador_escreve


func_p_primeiro: # f(x)=x! x+2 x+x
    inc %rdi
    cmpb $'\n', (%rdi)
    je func_so_p
    xor %rax, %rax
    movb (%rdi), %al
    push %rax
    call verifica_operador
    cmp $1, %rax
    je erro_entrada
    pop %rax
    cmp $0, %rcx
    je func_p_primeiro_escreve

    inc %rdi
    cmpb %dl, (%rdi)
    je func_p_primeiro_segundo

    push %rax
    call verifica_numero
    cmp $1, %rax
    je erro_entrada
    call le_operando

    pop %rax
    jmp func_p_primeiro_escreve


func_so_p:
    pop %rsi
    movb $4, (%rsi)

    xor %rax, %rax
    jmp fim_scan


func_p_primeiro_escreve:
    pop %rsi
    movb $5, (%rsi)
    inc %rsi
    movsd %xmm0, (%rsi)
    add $8, %rsi
    movb %al, (%rsi)

    xor %rax, %rax
    jmp fim_scan


func_p_primeiro_segundo:
    pop %rsi
    movb $6, (%rsi)
    inc %rsi
    movb %al, (%rsi) ## 6+

func_p_segundo:
    pop %rsi
    movb $7, (%rsi)
    inc %rsi
    movsd %xmm0, (%rsi)
    add $8, %rsi
    movb %al, (%rsi)

    xor %rax, %rax
    jmp fim_scan

func_dois_p:
    add $2, %rdi
    call verifica_numero
    cmp $0, %rax
    je func_dois_p_um_inutil

    cmpb %dl, (%rdi)
    je func_xy
    cmpb %cl, (%rdi)
    je func_yx

    jmp erro_entrada ## Não é X nem Y mas é letra

func_dois_p_um_inutil: ## f(x,y) -> f(x) f(y) f()
    push %rdx
    push %rcx
    push %rdi
    call le_operando
    cmpb $'\n', (%rdi)
    je func_zero_p_sem_operador
    inc %rdi
    call verifica_numero
    cmp $0, %rax
    pop %rdi
    je func_zero_p
    pop %rcx
    pop %rdx
    cmpb %cl, (%rdi)
    cmove %rcx, %rdx # Passa o segundo parametro para o primeiro e único
    je func_um_p
    cmpb %dl, (%rdi)
    je func_um_p
    jmp erro_entrada ## O segundo op não é num nem X nem Y

func_xy:
    inc %rdi
    cmpb $'\n', (%rdi)
    je func_so_p
    push %rcx
    movb (%rdi), %al
    push %rax
    call verifica_operador
    cmp $1, %rax
    je erro_entrada
    cmp $0, %rcx
    pop %rax
    je func_p_primeiro_escreve ## não precisa do segundo operando
    pop %rcx
    inc %rdi
    cmp %cl, (%rdi)
    je func_xy_escreve
    cmp %dl, (%rdi)
    je func_p_primeiro_segundo

    push %rax
    call verifica_numero
    cmp $1, %rax
    je erro_entrada

    # Não usa Y
    call le_operando
    pop %rax
    jmp func_p_primeiro_escreve

func_xy_escreve:
    pop %rsi
    movb $8, (%rsi)
    inc %rsi
    movb %al, (%rsi)

    xor %rax, %rax
    jmp fim_scan

func_yx:

    inc %rdi
    cmpb $'\n', (%rdi)
    cmove %rcx, %rdx
    je func_so_p
    push %rcx
    movb (%rdi), %al
    push %rax
    call verifica_operador
    cmp $1, %rax
    je erro_entrada
    cmp $0, %rcx
    pop %rax
    je func_p_primeiro_escreve ## não precisa do segundo operando
    pop %rcx
    inc %rdi
    cmp %dl, (%rdi)
    je func_yx_escreve
    cmp %cl, (%rdi)
    cmove %rcx, %rdx
    je func_p_primeiro_segundo

    push %rax
    call verifica_numero
    cmp $1, %rax
    je erro_entrada

    # Não usa X
    call le_operando
    pop %rax
    jmp func_p_primeiro_escreve

func_yx_escreve:
    pop %rsi
    movb $9, (%rsi)
    inc %rsi
    movb %al, (%rsi)

    xor %rax, %rax  # código para loopar
    jmp fim_scan


exit:
    mov $1, %rax
    jmp fim_scan


erro_entrada:
    mov $1, %rax
    mov $len_mensagem_erro, %rdx
    mov $1, %rdi
    mov $mensagem_erro, %rsi
    syscall

    xor %rax, %rax  # Código para loopar

fim_scan:
    mov %rbp, %rsp
    pop %rbp
    ret
