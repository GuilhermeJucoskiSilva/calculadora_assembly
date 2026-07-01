.global main

.data

.bss
    .comm string_saida, 100
    .comm string_entrada, 100
    .comm tabela, 468 # 26 slots de 18 bytes
.section .rodata
    double_zero: .double 0.0
    double_um:  .double 1.0
    double_dez: .double 10.0
    mensagem_input: .asciz "PIHS/Trabalho_2 $ "
    len_mensagem_input = .-mensagem_input
    mensagem_erro: .asciz "Entrada Inválida!\n"
    len_mensagem_erro = .-mensagem_erro
    mensagem_erro_var: .asciz "Variável não declarada!\n"
    len_mensagem_erro_var = .-mensagem_erro_var
    mensagem_start: .asciz "-----===Calculadora Assembly===-----\n\n"
    len_mensagem_start = .-mensagem_start
    mensagem_exit: .asciz "---=== Até Mais ===---\n"
    len_mensagem_exit = .-mensagem_exit
    bl: .asciz "\n"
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
    call print_double

    xor %rax, %rax
    jmp fim_scan

nao_numero:
    xor %rax, %rax
    movl (%rdi), %eax
    cmpl $0x74697865, %eax # exit ao contrario kkkkkkkkk
    je exit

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

    cmpb $'\n', 1(%rdi)
    je print_var

    inc %rdi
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

    movb $1, (%rsi)
    inc %rsi
    add $2, %rdi
    push %rsi
    call busca_operando
    pop %rsi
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
    
    cmpb $'\n', 1(%rdi)
    je printa_func

    inc %rdi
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
    call le_operando
    xor %rax, %rax
    jmp fim_busca_operando

busca_letra:

    xor %rax, %rax
    movb (%rdi), %al
    sub $'a', %al # ID da letra 0 - 25

    mov $18, %rcx
    mul %rcx

    mov $tabela, %rsi
    add %rax, %rsi

    cmpb $0, (%rsi)
    je erro_letra
    cmpb $9, (%rsi)
    ja erro_letra

    cmpb $1, (%rsi)       # variável
    je busca_var

    cmpb $'(', 1(%rdi)   
    jne erro_letra        


    cmpb $2, (%rsi)
    je busca_var #busca funcao zero parâm sem operandos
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
    jmp fim_busca_operando

busca_f_zero_p:
    
    inc %rsi          
    movsd (%rsi), %xmm0  
    add $8, %rsi        
    movb (%rsi), %al     
    add $1, %rsi         
    movsd (%rsi), %xmm1  

    call calculadora
    
    mov $0, %rax
    jmp fim_busca_operando

busca_f_so_p:
    add $2, %rdi
    call le_operando
    mov $0, %rax
    jmp fim_busca_operando

busca_pc:
    add $2, %rdi
    push %rsi
    call le_operando
    pop %rsi
    
    inc %rsi
    movsd (%rsi), %xmm1
    add $8, %rsi
    movb (%rsi), %al

    call calculadora    

    mov $0, %rax
    jmp fim_busca_operando

busca_p_p:
    inc %rsi
    
    add $2, %rdi
    push %rsi
    call le_operando
    pop %rsi
    movsd %xmm0, %xmm1

    movb (%rsi), %al

    call calculadora

    mov $0, %rax
    jmp fim_busca_operando

busca_p_segundo:
    add $2, %rdi
    push %rsi
    call le_operando
    pop %rsi
    movsd %xmm0, %xmm1
    
    inc %rsi
    movsd (%rsi), %xmm0
    add $8, %rsi
    movb (%rsi), %al

    call calculadora    

    mov $0, %rax
    jmp fim_busca_operando

busca_xy:
    inc %rsi
    
    add $2, %rdi
    push %rsi
    call le_operando
    pop %rsi
    movsd %xmm0, %xmm7

    inc %rdi

    push %rsi
    call le_operando
    pop %rsi
    
    movsd %xmm0, %xmm1
    movsd %xmm7, %xmm0

    movb (%rsi), %al

    call calculadora
    mov $0, %rax
    jmp fim_busca_operando
busca_yx:
    inc %rsi
    
    add $2, %rdi
    push %rsi
    call le_operando
    pop %rsi
    movsd %xmm0, %xmm1
    
    inc %rdi

    push %rsi
    call le_operando
    pop %rsi

    movb (%rsi), %al

    call calculadora
    mov $0, %rax
    jmp fim_busca_operando
erro_letra:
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
    #ucomisd %xmm2, %xmm0
    #jb soma_negativo ##negativo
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
    call divisao
    jmp sucesso_calc

    prep_exp:
    call exponenciacao
    jmp sucesso_calc

    prep_comb:
    call combinacao
    cvtsi2sd %rax, %xmm0
    jmp sucesso_calc

    prep_arranjo:

    call arranjo
    cvtsi2sd %rax, %xmm0
    jmp sucesso_calc

    prep_fatorial:

    call fatorial
    cvtsi2sd %rax, %xmm0
    jmp sucesso_calc

    prep_log:

    call logaritmo
    jmp sucesso_calc

    prep_prox_primo:
    call prox_primo
    cvtsi2sd %rax, %xmm0
    jmp sucesso_calc

    prep_inverso:
    call inverso
    jmp sucesso_calc

    prep_raiz:
    call raiz
    jmp sucesso_calc

sucesso_calc:
    pxor %xmm1, %xmm1
    jmp fim_calc

erro_calc:
    movsd double_um, %xmm0

fim_calc:
    mov %rbp, %rsp
    pop %rbp
    ret

# f -> endereço rsi
# ler 1 bytes
# descobrir op code
# dependendo do tipo a gente vai ler de um jeito

# ============================================================================
# Tabela de OpCodes da Estrutura de Memória
# ----------------------------------------------------------------------------
# 0 - Vazio / Nulo
#     Posição de memória sem declaração válida. Qualquer tentativa de acessar
#     uma letra associada a este opcode gera uma mensagem de erro.
#     Exemplo: (qualquer letra não definida)
#
# 1 - Variável Simples
#     Armazena um valor de ponto flutuante (8 bytes) imediatamente após o
#     opcode. O valor é estático.
#     Exemplo: a = 5
#
# 2 - Função sem Parâmetros
#     Funciona como uma variável estática durante a busca, retornando um valor
#     constante sem realizar operações.
#     Exemplo: f() = 20
#
# 3 - Função sem Parâmetros (Expressão)
#     Armazena operando 1, operador e operando 2. A expressão é avaliada toda
#     vez que a função é chamada.
#     Exemplo: f() = 20 + 10
#
# 4 - Função Identidade
#     Retorna exatamente o parâmetro recebido, ignorando quaisquer operadores
#     ou valores adicionais.
#     Exemplo: f(x) = x
#
# 5 - Função (Parâmetro + Constante)
#     A expressão inicia com o parâmetro, seguida de um operador matemático e
#     uma constante.
#     Exemplo: f(x) = x + 2
#
# 6 - Função (Parâmetro + Parâmetro)
#     O parâmetro é utilizado em ambos os operandos da operação.
#     Exemplo: f(x) = x * x
#
# 7 - Função (Constante + Parâmetro)
#     A expressão inicia com uma constante, seguida do operador e do parâmetro.
#     Exemplo: f(x) = 2 + x
#
# 8 - Função com 2 Parâmetros (Ordem XY)
#     Utiliza os dois parâmetros exatamente na ordem em que foram declarados.
#     Exemplo: f(x, y) = x - y
#
# 9 - Função com 2 Parâmetros (Ordem YX)
#     Utiliza os dois parâmetros na ordem inversa da declaração.
#     Exemplo: f(x, y) = y - x
# ============================================================================
