.global main
.extern calculadora     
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
    