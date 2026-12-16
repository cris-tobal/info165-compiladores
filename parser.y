%{
#include <stdio.h>
#include <stdlib.h>
int yylex(void);
extern int yylineno;
void yyerror(const char *s);

int lex_errores = 0;
%}

%code requires {
    #include "simbolos.h"
    #include "graficos.h"
}

%union {
    int intval;
    char *strval;
    Valor val;
}

%code {
    static const char *nombre_tipo(Tipo t) {
        switch (t) {
            case T_NUM: return "un número";
            case T_BOOL: return "si/no";
            case T_COLOR: return "un color";
        }
        return "?";
    }

    static int verificar(Valor v, Tipo esperado, const char *instr,
     int pos) {
        if (v.tipo == esperado) return 1;
        fprintf(stderr, "Error en línea %d: '%s', argumento %d: "
                "se esperaba %s y se recibió %s\n",
                yylineno, instr, pos,
                nombre_tipo(esperado), nombre_tipo(v.tipo));   
        return 0;
    }

    static int verificar_nros(const Valor *args, int n, const char *instr) {
        int ok = 1;
        for (int i = 0; i < n; i++) {
            ok &= verificar(args[i], T_NUM, instr, i + 1);
        }
        return ok;
    }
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

%type <val> expr cte

%%

S
    : DIBUJAR { if (g_iniciar(800, 600, "BLOCK") != 0) YYABORT; }
     instrucciones FIN { YYACCEPT; }
;

instrucciones
    : instrucciones instruccion
    | %empty
;

instruccion
    : LINEA '(' expr ',' expr ',' expr ',' expr ')' {
        Valor args[] = {$3, $5, $7, $9};
        if (!verificar_nros(args, 4, "linea")) YYERROR;
        g_linea(args[0].valor, args[1].valor, args[2].valor, args[3].valor);
    }
    | CUADRO '(' expr ',' expr ',' expr ',' expr ')' {
        Valor args[] = {$3, $5, $7, $9};
        if (!verificar_nros(args, 4, "cuadro")) YYERROR;
        g_cuadro(args[0].valor, args[1].valor, args[2].valor, args[3].valor);
    }
    | REDONDO '(' expr ',' expr ',' expr ')' {
        Valor args[] = {$3, $5, $7};
        if (!verificar_nros(args, 3, "redondo")) YYERROR;
        g_redondo(args[0].valor, args[1].valor, args[2].valor);
    }
    | TRIANGULO '(' expr ',' expr ',' expr ',' expr ',' expr ',' expr ')' {
        Valor args[] = {$3, $5, $7, $9, $11, $13};
        if (!verificar_nros(args, 6, "triangulo")) YYERROR;
        g_triangulo(args[0].valor, args[1].valor, args[2].valor, args[3].valor, args[4].valor, args[5].valor);
    }
    | COLOR '(' expr ')' {
        if (!verificar($3, T_COLOR, "color", 1)) YYERROR;
        g_color($3.valor);
    }
    | RELLENO '(' expr ')' {
        if (!verificar($3, T_BOOL, "relleno", 1)) YYERROR;
        g_relleno($3.valor);
    }
    | ASIGNAR ID '=' cte {
        ts_asignar($2, $4);
        free($2);
    }
;

cte
    : NUM_CTE   { $$ = (Valor){T_NUM, $1};      }
    | BOOL_CTE  { $$ = (Valor){T_BOOL, $1};     }
    | COLOR_CTE { $$ = (Valor){T_COLOR, $1};    }
;

expr
    : cte
    | ID {
        if (ts_obtener($1, &$$) != 0) {
            char msg[150];
            snprintf(msg, sizeof msg, "Variable '%s' no declarada", $1);
            yyerror(msg);
            free($1);
            YYERROR;
        }
        free($1);
    }
;

%%

void yyerror(const char *s) {
    fprintf(stderr, "Error en línea %d: %s\n", yylineno, s);
}

int main(void) {
    int resultado = yyparse();
    if (resultado == 0 && lex_errores > 0) resultado = 1;
    if (resultado == 0) g_mostrar_ventana();
    g_cerrar();
    ts_liberar();
    return resultado;
}