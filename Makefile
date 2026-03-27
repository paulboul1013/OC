FILES = lexer.c parser.c main.c

main: $(FILES)
	$(CC) $(CFLAGS) $(FILES) -o main

lexer.c lexer.h: lexer.l
	flex --outfile=lexer.c --header-file=lexer.h --nodefault \
		--reentrant --bison-bridge --nounistd --noyywrap --never-interactive --warn lexer.l


parser.c parser.h: parser.y lexer.c
	bison --output=parser.c --defines=parser.h parser.y

clean:
	rm -f *.o *~ lexer.c lexer.h parser.c parser.h main