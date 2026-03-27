%{
    #include <stdio.h>
    #include "parser.h"
%}

%%

[ \r\n\t]* { continue; /*skip blanks.*/}
[0-9]+ { sscanf(yytext,"%d", &yylval->value);
        return TOKEN_NUMBER; }

[a-z]+ { yylval->name = strdup(yytext);
        return TOKEN_IDENT;}

"="         {return TOKEN_ASSIGN;}
";"         {return TOKEN_SEMICOLON;}
"*"         {return TOKEN_STAR;}
"/"         {return TOKEN_SLASH;}
"+"         {return TOKEN_PLUS;}
"("         {return TOKEN_LPAREN;}
")"         {return TOKEN_RPAREN;}
.           {continue; /*ignore unexpected characters*/}


