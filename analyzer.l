%{
#include <stdio.h>

/* Define los tokens como enum.
 */
enum tokens {
    dibujar = 1313,
    linea,
    redondo,
    asignar,
    fin,
    token_id,   
    token_const,    
    parentesis_apertura,
    parentesis_cierre,
    coma,
    igual
};
%}

digito      [0-9]
letra_mayus [A-Z]
id          {letra_mayus}{digito}*
const       {digito}+

%%
"dibujar"     return (dibujar);
"linea"       return (linea);
"redondo"     return (redondo);
"asignar"     return (asignar);
"fin"         return (fin);

{id}          return (token_id);
{const}       return (token_const);
"("         return (parentesis_apertura);
")"         return (parentesis_cierre);
","         return (coma);
"="         return (igual);
%%

int yywrap() {
    printf("WRAP");
    return 1;
}

int main() {
    int token;
    while ((token = yylex())) {
        printf("Token ID detected: %d, Text: %s\n", token, yytext);
    }
    return 0;
}