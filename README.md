# Trabalhos Programação para Interfaceamento de Hardware e Software

| Aluno                         | RA       |
| ----------------------------- | -------- |
| Caio César Jordão Paccagnella | ra138549 |
| Guilherme Jucoski da Silva    | ra138642 |

Aqui temos a implementação dos trabalhos T1 e T2 da matéria de PIHS.

O trabalho 1 é composto pelos arquivos **trab1.s** e **libcalc.s**
O trabalho 2 é composto pelos arquivos **trab2.s** e **libcalc.s**
Para auxílio da compilação dos trabalhos, temos o arquivo **Makefile**

## Trabalho 1

O trabalho 1 se consiste na implementação de um calculadora em assembly utilizando a biblioteca LIBC, a qual contém diversas operações já implementadas.

A calculadora funciona seguindo o fluxo, onde o usuário digita a informação requisitada e a envia, pressionando a tecla enter:

1. É requisitado um operando em ponto flutuante;
2. É requisitado um operador como um único caractere;
3. Caso necessário, é requisitado outro operando em ponto flutuante.

A partir da escolha do operador, podemos saber se será necessário

- Adição --> **+**
  - Requisita o segundo operando
  - Calcula a adição entre os operandos
- Subtração --> **-**
  - Requisita o segundo operando
  - Calcula a subtração do primeiro operando pelo segundo
- Multiplicação --> **\***
  - Requisita o segundo operando
  - Calcula a multiplicação entre os operandos
- Divisão --> **/**
  - Requisita o segundo operando
  - O segundo operando correponde ao divisor e não pode ser zero
  - Calcula a divisão do primeiro operando pelo segundo
- Exponenciação --> **^**
  - Requisita o segundo operando o qual corresponde ao expoente
  - Calcula o primeiro operando elevado ao segundo operando
- Combinação Simples --> **c**
  - Requisita o segundo operando
  - O primeiro operando deve ser maior que o segundo
  - Ambos devem ser positivos.
  - Calcula a combinação simples entre o primeiro operando e o segundo
- Arranjo Simples --> **a**
  - Requisita o segundo operando
  - O primeiro operando deve ser maior que o segundo
  - Ambos devem ser positivos
  - Calcula o arranjo simples entre o primeiro operando e o segundo
- Fatorial --> **!**
  - O operando deve ser positivo
  - Calcula o fatorial do único operando
- Raiz Quadrada --> **r**
  - O operando deve ser positivo
  - Calcula a raiz quadrada do único operando
- Logaritmo --> **l**
  - Requisita o segundo operando
  - O primeiro operando, que corresponde ao logaritmando, deve ser maior que zero
  - O segundo operando, que corresponde à base, deve ser positivo e diferente de um
  - Calcula o logaritmo do primeiro operando à base do segundo operando
- Próximo Primo --> **p**
  - Encontra o próximo número primo do próximo operando

Caso umas das restrições seja desrespeitada, um erro é exibido na tela.

Ao final de um cálculo, o programa pergunta ao usuário se ele deseja realizar outra operação. O usuário deve responder com "y" ou "n". Em caso de resposta positiva, o programa é executado novamente, já em caso negativo, o programa é encerrado.

### Exemplos

```
  Digite um operando: 15.3
  Escolha o operador: +
  Digite um operando 12.4
  Resultado: 27.7
  Deseja realiza outra operação (Y/N): N
```

## Organização do trabalho

Por motivos de melhor organização, funções auxiliares foram movidas ao arquivo **libcalc.s**. Essas funções são exportadas para o arquivo **trab1.s**

O arquivo **trab1.s** contém apenas a repetição principal do funcionamento do programa.

## Como compilar e executar

Para compilar o programa, podemos usar o compilador **as** e o ligador **ld**, ou apenas o compilador e ligador **gcc**.

Porém, utilizamos funções da LIBC dentro dos arquivos **trab1.s** e **libcalc.s**. Então, a compilação e ligação utilizando **as** e **ld** seria mais complexa.

Por esse motivo, utilizamos o **gcc** que faz o serviço completo gerando o nosso executável final.

Para compilar escrevemos **gcc** seguido de: os nomes dos arquivos fonte, a flag -o e o nome do arquivo final. Devemos utilizar também a flag **-no-pie** por conta da maneira da utilização de variáveis em memória.

```bash
gcc trab1.s libcalc.s -o trab1 -no-pie
```

Após a execução desse comando, temos o arquivos executável **trab1**

Para conseguir executar o programa, o sistema operacional do computador deve ser Linux. Ele é executado no terminal, digitando ./trab1

## Trabalho 2

O segundo trabalho da disciplina se consiste no aprimoramento do primeiro trabalho.

- Eliminando a utilização da biblioteca LIBC
- Lendo a entrada do usuário em apenas uma linha
- Implementando Variáveis
- Implementando Funções

### Eliminação da utilização da biblioteca LIBC

Foi implementado funções que utilizam chamadas de sistemas para fazerem operações de leituras de entrada e exibição de saídas na tela.

### Leitura da entrada em apenas uma linha

A calculadora segue com as mesmas 12 operações explicadas anteriormente, porém, o fluxo segue um modelo onde o usuário digita a expressão inteira em uma única linha e o resultado é exibido na linha seguinte.

A expressão não deve conter espaços entre os itens da expressão.

```
  $ 2+2 # Válido
  $ 2 + 2 # Inválido
```

Caso a expressão esteja com problema de sintaxe ou com parâmetro inválidos para a operação, são exibidos erros de **Entrada Inválida**

Operadores que só necessitam de um operando são escritos com o operando antes e o operador em seguida

### Exemplos

```
  $ 2+2
  4.0

  $ 9l3
  2.0

  $ 15p
  17.0
```

## Variáveis

Podemos também definir e ler variáveis.

O nome de uma variável é composto por apenas uma única letra de **a-z**

A definição de uma variável quando é escrito o nome da variável seguido do caractere **"="**

Uma variável só pode ser utilizada depois da sua definição.

Após isso, seu valor é salvo em uma região de memória.

Após o sinal de igualdade, podemos adicionar um valor, uma expressão, uma variável ou uma função.

```
  a=20
  a=10*5
  a=a+8
  a=b # b é uma variável
  a=f() # f é uma função
```

Uma variável pode ser lida sozinha, utilizada em uma expressão ou como parâmetro de função

```
  $ a+2
  $ f(a)
  $ a
```

## Funções

Também podemos declarar e chamar funções. Uma função se consiste do nome da função, que é apenas um caractere, seguido de a abertura de parênteses, a adição de nenuhm, um ou dois parâmetros, separados por vírgula caso sejam utilizados dois, e por fim o fechamento do parênteses.

A declaração de uma função é feita com o nome da função e seus parâmetro e o caractere seguinte do ")" deve ser um **"="**

Depois do simbolo de igualdade podemos ter um valor fixo, uma expressão fixa, um parâmetro isolado ou uma operação com os parâmetros.

```
  $ f()=20
  $ f()=10+20
  $ g(x)=x
  $ g(x)=x+2
  $ g(x)=2+x
  $ g(x)=x+x
  $ h(x,y)=x
  $ h(x,y)=x+2
  $ h(x,y)=2+x
  $ h(x,y)=x+x
  $ h(x,y)=y+2
  $ h(x,y)=2+y
  $ h(x,y)=y+y
  $ h(x,y)=x+y
  $ h(x,y)=y+x
```

Para uma chamada de função, passamos os valores dos parâmetro dentro dos parênteses da função. Um parâmetro pode ser um valor, uma variável ou outra chamada de função

```
  $ g=5
  $ b(x,y)=x+y
  $ c(x,y)=x-y
  $ j(x,y)=x*y
  $ j(b(10,g),c(g,15)) # é uma construção válida
```

Caso a chamada ou definição de função esteja com problemas de sintáxe, é disparado um erro de entrada

## Organização do trabalho

Novamente, as funções auxiliares foram inseridas no arquivo **libcalc.s** e apenas o fluxo principal no arquivo **trab2.s**

## Como compilar e rodar

Apesar do segundo trabalho não utilizar nenhuma função da LIBC, as funções auxiliares estão no mesmo arquivo de biblioteca que o primeiro trabalho. Portanto, também compilaremos utilizando o gcc.

```bash
gcc trab2.s libcalc.s -o trab2 -no-pie
```

Novamente, para executar **./trab2** no terminal.

# Makefile

Para simplificação da compilação dos trabalhos, foi criado um arquivo **Makefile** para automatizar esse processo.

Ao digitar o comando `make` no terminal ambos os trabalhos são compilados.

Ao digitar o comando `make clean` no terminal ambos os arquivos executáveis são excluídos.
