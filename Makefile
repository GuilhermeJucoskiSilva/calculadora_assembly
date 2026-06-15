CC = gcc
CFLAGS = -no-pie
TARGET = main
SRC = main.s


all: $(TARGET)


$(TARGET): $(SRC)
	$(CC) $(SRC) -o $(TARGET) $(CFLAGS) -g


clean:
	rm -f $(TARGET)

.PHONY: all clean
