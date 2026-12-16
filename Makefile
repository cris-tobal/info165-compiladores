CC      = gcc
CFLAGS  = -Wall -Wextra $(shell pkg-config --cflags sdl2)
LDLIBS  = $(shell pkg-config --libs sdl2) -lm

PROG = block
OBJS = parser.tab.o lex.yy.o simbolos.o graficos.o

all: $(PROG)

$(PROG): $(OBJS)
	$(CC) -o $@ $(OBJS) $(LDLIBS)

parser.tab.c parser.tab.h: parser.y
	bison -d parser.y

lex.yy.c: lexer.l parser.tab.h
	flex lexer.l

parser.tab.o: parser.tab.c simbolos.h graficos.h
lex.yy.o: lex.yy.c parser.tab.h
simbolos.o: simbolos.c simbolos.h
graficos.o: graficos.c graficos.h

clean:
	rm -f $(PROG) $(OBJS) parser.tab.c parser.tab.h lex.yy.c

.PHONY: all clean