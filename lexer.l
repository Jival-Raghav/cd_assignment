%{
#include <stdio.h>
#include <string.h>
#include "parser.tab.h"
%}

%%
"int"       return INT;
"char"      return CHAR;
"if"        return IF;
"else"      return ELSE;
"while"     return WHILE;
"do"        return DO;
"for"       return FOR;
"main"      return MAIN;

"++"        return INC;

">"         return GT;
"<"         return LT;
"="         return ASSIGN;
"+"         return PLUS;
"-"         return MINUS;
"*"         return MUL;

"{"         return LBRACE;
"}"         return RBRACE;
"("         return LPAREN;
")"         return RPAREN;
";"         return SEMI;
","         return COMMA;
"["         return LBRACKET;
"]"         return RBRACKET;

[0-9]+      { yylval.str = strdup(yytext); return NUM; }
[a-zA-Z_][a-zA-Z0-9_]* { yylval.str = strdup(yytext); return ID; }

[ \t\n]     ;
.           return yytext[0];
%%
