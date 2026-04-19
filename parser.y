%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct node {
    char label[20];
    struct node *left, *right;
} node;

// create AST node
node* mknode(char *label, node *l, node *r) {
    node* n = (node*)malloc(sizeof(node));
    strcpy(n->label, label);
    n->left = l;
    n->right = r;
    return n;
}

// traversals
void preorder(node *root) {
    if (!root) return;
    printf("%s ", root->label);
    preorder(root->left);
    preorder(root->right);
}

void postorder(node *root) {
    if (!root) return;
    postorder(root->left);
    postorder(root->right);
    printf("%s ", root->label);
}

int yylex();
void yyerror(char *s);

node *root;
%}

%union {
    char *str;
    node *nd;
}

%token IF ELSE WHILE DO FOR
%token GT LT PLUS MINUS ASSIGN
%token LBRACE RBRACE LPAREN RPAREN SEMI
%token <str> ID NUM

%type <nd> stmt expr cond stmt_list simple_stmt

%%

program:
    stmt { root = $1; }
;

simple_stmt:
    ID ASSIGN expr
    { $$ = mknode("=", mknode($1,NULL,NULL), $3); }
;

stmt:
      IF LPAREN cond RPAREN LBRACE stmt_list RBRACE
        { $$ = mknode("if", $3, $6); }

    | IF LPAREN cond RPAREN LBRACE stmt_list RBRACE ELSE LBRACE stmt_list RBRACE
        { $$ = mknode("if-else", $3, mknode("seq", $6, $10)); }

    | WHILE LPAREN cond RPAREN LBRACE stmt_list RBRACE
        { $$ = mknode("while", $3, $6); }

    | DO LBRACE stmt_list RBRACE WHILE LPAREN cond RPAREN SEMI
        { $$ = mknode("do-while", $7, $3); }

    | FOR LPAREN simple_stmt SEMI cond SEMI simple_stmt RPAREN LBRACE stmt_list RBRACE
    { $$ = mknode("for", $3, mknode("seq", $5, mknode("seq", $7, $10))); }

    | ID ASSIGN expr SEMI
        { $$ = mknode("=", mknode($1,NULL,NULL), $3); }
;

stmt_list:
      stmt
        { $$ = $1; }

    | stmt_list stmt
        { $$ = mknode("seq", $1, $2); }
;

cond:
      expr GT expr
        { $$ = mknode(">", $1, $3); }

    | expr LT expr
        { $$ = mknode("<", $1, $3); }
;

expr:
      expr PLUS expr
        { $$ = mknode("+", $1, $3); }

    | expr MINUS expr
        { $$ = mknode("-", $1, $3); }

    | ID
        { $$ = mknode($1, NULL, NULL); }

    | NUM
        { $$ = mknode($1, NULL, NULL); }
;

%%

int main() {
    printf("Enter input:\n");
    yyparse();

    printf("\nPreorder:\n");
    preorder(root);

    printf("\n\nPostorder:\n");
    postorder(root);

    printf("\n");
    return 0;
}

void yyerror(char *s) {
    printf("Error: %s\n", s);
}
