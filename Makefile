CC = gcc
CFLAGS = -no-pie -g

TRAB1 = trab1
TRAB2 = trab2

TRAB1_SRCS = trab1.s libcalc.s
TRAB2_SRCS = trab2.s libcalc.s

all:
	$(CC) $(CFLAGS) $(TRAB1_SRCS) -o $(TRAB1)
	$(CC) $(CFLAGS) $(TRAB2_SRCS) -o $(TRAB2)

$(TRAB1):
	$(CC) $(CFLAGS) $(TRAB1_SRCS) -o $(TRAB1)

$(TRAB2):
	$(CC) $(CFLAGS) $(TRAB2_SRCS) -o $(TRAB2)

clean:
	rm -f $(TRAB1) $(TRAB2)
