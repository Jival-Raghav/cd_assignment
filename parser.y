%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int error_flag = 0;

int yylex();
void yyerror(char *s);

/* ---------------- SYMBOL TABLE ---------------- */

struct symbol {
    char name[50];
    char type[20];
} symtab[100];

int symcount = 0;
char current_type[20];

void insert(char *name) {
    for(int i = 0; i < symcount; i++) {
        if(strcmp(symtab[i].name, name) == 0)
            return;
    }

    strcpy(symtab[symcount].name, name);
    strcpy(symtab[symcount].type, current_type);
    symcount++;
}

int lookup(char *name) {
    for(int i = 0; i < symcount; i++) {
        if(strcmp(symtab[i].name, name) == 0)
            return 1;
    }
    return 0;
}

void print_table() {
    printf("\nSymbol Table:\n");
    printf("Name\tType\n");
    for(int i = 0; i < symcount; i++) {
        printf("%s\t%s\n", symtab[i].name, symtab[i].type);
    }
}
%}

%union {
    char *str;
}

%token INT CHAR IF ELSE WHILE DO FOR MAIN
%token GT LT PLUS MINUS MUL ASSIGN INC
%token LBRACE RBRACE LPAREN RPAREN SEMI COMMA
%token LBRACKET RBRACKET
%token <str> ID NUM

%type <str> simple_assign

%%

program:
    INT MAIN LPAREN RPAREN LBRACE stmt_list RBRACE
;

stmt_list:
      stmt_list stmt
    | stmt
;

stmt:
      declaration
    | assignment
    | if_stmt
    | while_stmt
    | dowhile_stmt
    | for_stmt
;

declaration:
      type decl_list SEMI
;

type:
      INT  { strcpy(current_type, "int"); }
    | CHAR { strcpy(current_type, "char"); }
;

decl_list:
      decl_list COMMA decl
    | decl
;

decl:
      ID { insert($1); }
    | ID ASSIGN expr { insert($1); }
    | ID LBRACKET NUM RBRACKET { insert($1); }
;

assignment:
      ID ASSIGN expr SEMI {
            if(!lookup($1)) {
                printf("Error: %s undeclared\n", $1);
                error_flag = 1;
            }
      }
;

simple_assign:
      ID ASSIGN expr {
            if(!lookup($1)) {
                printf("Error: %s undeclared\n", $1);
                error_flag = 1;
            }
      }
;

if_stmt:
      IF LPAREN cond RPAREN block
    | IF LPAREN cond RPAREN block ELSE block
;

while_stmt:
      WHILE LPAREN cond RPAREN block
;

dowhile_stmt:
      DO block WHILE LPAREN cond RPAREN SEMI
;

for_stmt:
      FOR LPAREN simple_assign SEMI cond SEMI simple_assign RPAREN block
;

block:
      LBRACE stmt_list RBRACE
;

cond:
      expr GT expr
    | expr LT expr
;

expr:
      expr PLUS expr
    | expr MINUS expr
    | expr MUL expr
    | ID {
            if(!lookup($1)) {
                printf("Error: %s undeclared\n", $1);
                error_flag = 1;
            }
        }
    | NUM
;

%%

void yyerror(char *s) {
    printf("Syntax Error\n");
    error_flag = 1;
}

int main() {
    yyparse();

    if (error_flag == 0) {
        printf("Valid C Program\n");
        print_table();
    }

    return 0;
}

