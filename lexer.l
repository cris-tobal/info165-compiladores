%{
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
#include "parser.tab.h"

extern int lex_errores;
%}

%option noyywrap yylineno

DIGITO          [0-9]
LETRA_MAYUS     [A-Z]
ID              {LETRA_MAYUS}{DIGITO}*
WS              [\t \n]+

%%

    /* Palabras reservadas */
"dibujar"       { return DIBUJAR;   }
"fin"           { return FIN;       }
"linea"         { return LINEA;     }
"cuadro"        { return CUADRO;    }
"redondo"       { return REDONDO;   }
"triangulo"     { return TRIANGULO; }
"color"         { return COLOR;     }
"relleno"       { return RELLENO;   }
"asignar"       { return ASIGNAR;   }

    /* Constantes color */
"rojo"      { yylval.intval = C_ROJO;       return COLOR_CTE;   }
"verde"     { yylval.intval = C_VERDE;      return COLOR_CTE;   }
"azul"      { yylval.intval = C_AZUL;       return COLOR_CTE;   }
"amarillo"  { yylval.intval = C_AMARILLO;   return COLOR_CTE;   }
"blanco"    { yylval.intval = C_BLANCO;     return COLOR_CTE;   }

    /* Constantes booleanas (si|no) */
"si"        { yylval.intval = 1;           return BOOL_CTE;     }
"no"        { yylval.intval = 0;           return BOOL_CTE;     }

    /* Constantes enteras */
{DIGITO}+   { yylval.intval = atoi(yytext); return NUM_CTE;  }

    /* Identificadores */
{ID}        { yylval.strval = strdup(yytext);   return ID;      }

    /* Símbolos */
"("|")"|","|"="     { return yytext[0]; }

{WS}            { /* nada */    }
.   { 
        fprintf(stderr, "Error léxico: "
                "carácter no reconocido '%s' en la línea %d\n",
                yytext, yylineno);  
        lex_errores++;
    }
