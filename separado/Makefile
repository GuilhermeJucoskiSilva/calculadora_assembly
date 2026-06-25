# Nome do executável final
TARGET = trab1

# Compilador e flags
CC = gcc
CFLAGS = -no-pie -g

# Seus arquivos fonte
SRCS = trab1.s libcalc.s

# Regra padrão
all:
	$(CC) $(CFLAGS) $(SRCS) -o $(TARGET)

# Regra para limpar o executável
clean:
	rm -f $(TARGET)