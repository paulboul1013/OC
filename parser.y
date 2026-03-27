%{
    #include <string.h>
    #include "parser.h"
    #include "lexer.h"

    #define emit printf

    typedef struct {
        char *name;
        int offset;
    } symbol_t;

    symbol_t symbol_table[100];
    int symbol_count = 0;
    int current_offset = -8; // 第一個變數放在 RBP-8

    int get_offset(char *name) {
        for (int i = 0; i < symbol_count; i++) {
            if (symbol_table[i].name && strcmp(symbol_table[i].name, name) == 0) return symbol_table[i].offset;
        }
        return 0; // 找不到
    }

    int define_variable(char *name) {
        int offset = get_offset(name);
        if (offset != 0) return offset;
        
        symbol_table[symbol_count].name = name;
        symbol_table[symbol_count].offset = current_offset;
        symbol_count++;
        current_offset -= 8; // 下一個變數減 8
        return symbol_table[symbol_count-1].offset;
    }

    void yyerror(yyscan_t scanner ,const char *msg){
        fprintf(stderr,"Error: %s\n",msg);
    }
%}

%pure-parser
%lex-param {void *scanner}
%parse-param {void *scanner}

%union{
    int value;
    char *name;
}

%token TOKEN_LPAREN "("
%token TOKEN_RPAREN ")"
%token TOKEN_PLUS "+"
%token TOKEN_STAR "*"
%token TOKEN_SLASH "/"
%token <value> TOKEN_NUMBER "number"
%token <name> TOKEN_IDENT "identifier"
%token TOKEN_ASSIGN "="
%token TOKEN_SEMICOLON ";"

%type <void> input
%left "+"
%left "*" "/"

%%

input:
    {emit(".global main\n");
     emit("main:\n");
     emit(" push %%rbp\n");
     emit(" mov %%rsp, %%rbp\n");
     emit(" sub $256, %%rsp\n");}

    stmts expr {emit (" pop %%rax\n");
                emit (" leave\n");
                emit (" ret\n");
                emit (".section .note.GNU-stack,\"\",@progbits\n");}

stmts:
    /* empty */
    | stmts stmt

stmt:
    TOKEN_IDENT "=" expr ";" {
        int offset = define_variable($1);
        emit(" pop %%rax\n");
        emit(" mov %%rax, %d(%%rbp)\n", offset);
    }

expr:
    "number" {emit(" push $%d\n", $1);}
    | "identifier" {
        int offset = get_offset($1);
        if (offset == 0) yyerror(scanner, "Undefined variable");
        emit(" push %d(%%rbp)\n", offset);
    }
    | expr "+" expr {emit (" pop %%rbx\n");
                    emit (" pop %%rax\n");
                    emit (" add %%rbx,%%rax\n");
                    emit (" push %%rax\n");}

    | expr "*" expr {emit (" pop %%rbx\n");
                    emit (" pop %%rax\n");
                    emit (" imul %%rbx, %%rax\n");
                    emit (" push %%rax\n");}

    | expr "/" expr {emit (" pop %%rbx\n");
                    emit (" pop %%rax\n");
                    emit (" xor %%rdx,%%rdx\n");
                    emit (" div %%rbx\n");
                    emit (" push %%rax\n");}

    | "(" expr ")"   {/*no action*/}