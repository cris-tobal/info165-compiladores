#ifndef SIMBOLOS_H
#define SIMBOLOS_H

typedef enum { T_NUM, T_BOOL, T_COLOR } Tipo;
typedef struct {
    Tipo tipo;
    int valor;
} Valor;

int ts_asignar(const char *nombre, Valor valor);
int ts_obtener(const char *nombre, Valor *valor);
void ts_liberar(void);

#endif