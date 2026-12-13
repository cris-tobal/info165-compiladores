%{
#include <stdio.h>
int yylex(void);
void yyerror(const char *s);
%}

%code requires {
    enum { C_ROJO, C_VERDE, C_AZUL, C_AMARILLO, C_BLANCO };
}

%union {
    int intval;
    char *strval;
}

%token DIBUJAR
%token FIN
%token LINEA
%token CUADRO
%token REDONDO
%token TRIANGULO
%token COLOR
%token RELLENO
%token ASIGNAR

%token <intval> COLOR_CTE
%token <intval> BOOL_CTE
%token <intval> NUM_CTE
%token <strval> ID

%type <intval> num_exp bool_exp color_exp

%% 

S:
    DIBUJAR instrucciones FIN   { YYACCEPT; }
;

instrucciones:
    instrucciones instruccion 
    | 
    instruccion
;

instruccion:
    LINEA '(' num_exp ',' num_exp ',' num_exp ',' num_exp ')'
    |
    CUADRO '(' num_exp ',' num_exp ',' num_exp ',' num_exp ')' 
;

num_exp:
    NUM_CTE    
    |
    ID
;

%%

void yyerror(const char *s) {
    fprintf(stderr, "Error %s\n", s);
}

int main(void) {
    return yyparse();
}