%{
#include <stdio.h>

enum tokens {
    DIBUJAR = 1313,
    LINEA,
    REDONDO, 
    ASIGNAR, 
    FIN, 
    ID,
    CONST,
    PARENTESIS_APERTURA, 
    PARENTESIS_CIERRE, 
    COMA,
    IGUAL, 
    TOKEN_ERROR 
};
%}

digito          [0-9]
letra_mayus     [A-Z]
id              {letra_mayus}{digito}*
const           {digito}+

%%
"dibujar"       return (DIBUJAR);
"linea"         return (LINEA);
"redondo"       return (REDONDO);
"asignar"       return (ASIGNAR);
"fin"           return (FIN);

{id}            return (ID);
{const}         return (CONST);
"("             return (PARENTESIS_APERTURA);
")"             return (PARENTESIS_CIERRE);
","             return (COMA);
"="             return (IGUAL);

.               return (TOKEN_ERROR);
%%

int yywrap() {
    return 1;
}

int main() {
    int token;
    while ((token = yylex())) {
        if (token >= DIBUJAR && token <= FIN)
            printf("Palabra clave");
        else if (token == ID)
            printf("Identificador");
        else if (token == CONST)
            printf("Constante");
        else if (token >= PARENTESIS_APERTURA && token <= IGUAL)
            printf("Símbolo");
        else
            printf("Error, carácter no reconocido por analizador");
        printf(" -- Input: %s\n", yytext);
    }
    return 0;
}