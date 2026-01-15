CC = gcc
CFLAGS = -Wall -Wextra -Iinclude -fPIC

SRC = src/packetbuf.c $(wildcard stubs/*.c)
OBJ = $(SRC:.c=.o)

TEST_SRC = tests/test.c
TEST_OBJ = $(TEST_SRC:.c=.o)

all: slice.o 
#slice_test

slice.o: $(OBJ)
	ld -r -o slice.o $(OBJ)

slice_test: $(OBJ) $(TEST_OBJ)
	$(CC) $(CFLAGS) -o slice_test $(OBJ) $(TEST_OBJ)

# Test while keeping stubs untouched
#TEST_SRC = tests/ipc_scenarios.c
#TEST_OBJ = $(TEST_SRC:.c=.o)

#slice_test: $(OBJ) $(TEST_OBJ)
#	$(CC) -o $@ $(OBJ) $(TEST_OBJ)

#tests/%.o: tests/%.c
#	$(CC) $(CFLAGS) -c -o $@ $<

#test: slice_test
#	./slice_test || true

clean:
	rm -f src/*.o stubs/*.o tests/*.o slice.o slice_test
