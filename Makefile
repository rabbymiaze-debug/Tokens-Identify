# ============================================================
# Makefile - HTML Syntax Analyzer
# Compiler Design Project (C + Flex + Bison)
# ============================================================

CC      = gcc
CFLAGS  = -Wall -w
TARGET  = analyzer.exe

all: $(TARGET)

$(TARGET): lex.yy.c parser.tab.c parser.tab.h main.c
	$(CC) $(CFLAGS) -o $(TARGET) lex.yy.c parser.tab.c main.c

parser.tab.c parser.tab.h: parser.y
	bison -d parser.y

lex.yy.c: lexer.l parser.tab.h
	flex lexer.l

run: $(TARGET)
	./$(TARGET) input.html

clean:
	rm -f lex.yy.c parser.tab.c parser.tab.h $(TARGET)

.PHONY: all run clean
