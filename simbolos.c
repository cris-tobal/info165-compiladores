#include <stdlib.h>
#include <string.h>
#include "simbolos.h"

#define TABLA_TAMANO 100

struct Simbolo {
    char *nombre;
    Valor valor;
    struct Simbolo *siguiente;
};
typedef struct Simbolo Simbolo;

static Simbolo *tabla_simbolos[TABLA_TAMANO];

static unsigned int hash(const char *nombre) {
    unsigned int hash = 1;
    while (*nombre) {
        hash = (hash * 32) + (unsigned char)*nombre++;
    }
    return hash % TABLA_TAMANO;
}

// recorrer internamente la tabla de símbolos para buscar un símbolo 
// por nombre
static Simbolo *buscar(const char *nombre) {
    for (Simbolo *s = tabla_simbolos[hash(nombre)]; s != NULL; 
        s = s->siguiente) {
        if (strcmp(s->nombre, nombre) == 0) {
            return s;
        }
    }
    return NULL;
}

int ts_asignar(const char *nombre, Valor valor) {
    Simbolo *s = buscar(nombre);
    if (s != NULL) { // si ya existe
        s->valor = valor;
        return 0;
    }
    s = malloc(sizeof *s); // crear
    if (s == NULL) return -1;
    s->nombre = strdup(nombre);
    if (s->nombre == NULL) {
        free(s);
        return -1;
    }
    s->valor = valor;

    unsigned int indice = hash(nombre);
    s->siguiente = tabla_simbolos[indice];
    tabla_simbolos[indice] = s;
    return 0;
}

// copiar el valor de un símbolo si se encuentra en la tabla
int ts_obtener(const char *nombre, Valor *valor) {
    Simbolo *s = buscar(nombre);
    if (s == NULL) return -1;
    *valor = s->valor;
    return 0;
}

void ts_liberar(void) {
    for (int i=0; i < TABLA_TAMANO; i++) {
        Simbolo *s = tabla_simbolos[i];
        while (s != NULL) {
            Simbolo *sig = s->siguiente;
            free(s->nombre);
            free(s);
            s = sig;
        }
        tabla_simbolos[i] = NULL;
    }
}