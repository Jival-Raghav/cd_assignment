%{
#include <stdio.h>
#include <string.h>

// define node so parser.tab.h understands it
typedef struct node {
    char label[20];
    struct node *left, *right;
} node;

#include "parser.tab.h"
%}

%%
"if"        return IF;
"else"      return ELSE;
"while"     return WHILE;
"do"        return DO;
"for"       return FOR;

">"         return GT;
"<"         return LT;
"="         return ASSIGN;
"+"         return PLUS;
"-"         return MINUS;

"{"         return LBRACE;
"}"         return RBRACE;
"("         return LPAREN;
")"         return RPAREN;
";"         return SEMI;

[0-9]+      { yylval.str = strdup(yytext); return NUM; }
[a-zA-Z]+   { yylval.str = strdup(yytext); return ID; }

[ \t\n]     ;
.           return yytext[0];
%%
