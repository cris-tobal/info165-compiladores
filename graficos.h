#ifndef GRAFICOS_H
#define GRAFICOS_H

enum { C_ROJO, C_VERDE, C_AZUL, C_AMARILLO, C_BLANCO };

int g_iniciar(int ancho, int alto, const char *titulo);
void g_color(int color);
void g_relleno(int rellenar);

void g_linea(int x1, int y1, int x2, int y2);
void g_cuadro(int x1, int y1, int x2, int y2);
void g_redondo(int cx, int cy, int r);
void g_triangulo(int x1, int y1, int x2, int y2, int x3, int y3);

void g_mostrar_ventana(void);
void g_cerrar(void);

#endif