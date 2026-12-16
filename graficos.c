#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <SDL.h>
#include "graficos.h"

static SDL_Window *ventana = NULL;
static SDL_Renderer *render = NULL;
static SDL_Texture *vista = NULL;

static int color_actual = C_BLANCO;
static int relleno_actual = 0;

static const SDL_Color Colores[] = {
    [C_ROJO] = { 255, 0, 0, 255 },
    [C_VERDE] = { 0, 255, 0, 255 },
    [C_AZUL] = { 0, 0, 255, 255 },
    [C_AMARILLO] = { 255, 255, 0, 255 },
    [C_BLANCO] = { 255, 255, 255, 255 }
};

static int preparar(void) {
    if (render == NULL) return 0;
    SDL_Color c = Colores[color_actual];
    SDL_SetRenderTarget(render, vista);
    SDL_SetRenderDrawColor(render, c.r, c.g, c.b, c.a);
    return 1;
}

static void presentar(void) {
    SDL_SetRenderTarget(render, NULL);
    SDL_RenderCopy(render, vista, NULL, NULL);
    SDL_RenderPresent(render);
    SDL_PumpEvents();
}

int g_iniciar(int ancho, int alto, const char *titulo) {
    if (SDL_Init(SDL_INIT_VIDEO) != 0) {
        fprintf(stderr, "Error al iniciar SDL: %s\n", SDL_GetError());
        return -1;
    }
    ventana = SDL_CreateWindow(titulo, SDL_WINDOWPOS_CENTERED,
                               SDL_WINDOWPOS_CENTERED, ancho, alto, 0);
    if (ventana == NULL) goto error;

    render = SDL_CreateRenderer(ventana, -1, 0);
    if (render == NULL) goto error;

    vista = SDL_CreateTexture(render, SDL_PIXELFORMAT_RGBA8888,
        SDL_TEXTUREACCESS_TARGET, ancho, alto);
    if (vista == NULL) goto error;

    /* fondo negro */
    SDL_SetRenderTarget(render, vista);
    SDL_SetRenderDrawColor(render, 0, 0, 0, 255);
    SDL_RenderClear(render);
    presentar();
    return 0;

error:
    fprintf(stderr, "Error gráfico: %s\n", SDL_GetError());
    g_cerrar();
    return -1;
}

void g_mostrar_ventana(void) {
    if (ventana == NULL) return;
    SDL_Event e;
    while (SDL_WaitEvent(&e)) {
        if (e.type == SDL_QUIT) break;
        if (e.type == SDL_WINDOWEVENT) presentar();  /* redibujar */
    }
}

void g_cerrar(void) {
    if (vista) SDL_DestroyTexture(vista);
    if (render) SDL_DestroyRenderer(render);
    if (ventana) SDL_DestroyWindow(ventana);
    vista = NULL;
    render = NULL;
    ventana = NULL;
    SDL_Quit();
}


void g_color(int color) {
    if (color >= C_ROJO && color <= C_BLANCO) color_actual = color;
}

void g_relleno(int rellenar) {
    relleno_actual = (rellenar != 0);
}


void g_linea(int x1, int y1, int x2, int y2) {
    if (!preparar()) return;
    SDL_RenderDrawLine(render, x1, y1, x2, y2);
    presentar();
}

void g_cuadro(int x1, int y1, int x2, int y2) {
    if (!preparar()) return;
    int x = x1 < x2 ? x1 : x2;
    int y = y1 < y2 ? y1 : y2;
    SDL_Rect r = { x, y, abs(x2 - x1) + 1, abs(y2 - y1) + 1 };
    if (relleno_actual) SDL_RenderFillRect(render, &r);
    else SDL_RenderDrawRect(render, &r);
    presentar();
}

void g_redondo(int cx, int cy, int r) {
    if (!preparar()) return;
    if (relleno_actual) {
        for (int dy = -r; dy <= r; dy++) {
            int dx = (int)sqrt((double)r * r - (double)dy * dy);
            SDL_RenderDrawLine(render, cx - dx, cy + dy, cx + dx, cy + dy);
        }
    } else {
        int x = r, y = 0, err = 1 - r;
        while (x >= y) {
            SDL_Point p[8] = {
                {cx + x, cy + y}, {cx + y, cy + x},
                {cx - y, cy + x}, {cx - x, cy + y},
                {cx - x, cy - y}, {cx - y, cy - x},
                {cx + y, cy - x}, {cx + x, cy - y},
            };
            SDL_RenderDrawPoints(render, p, 8);
            y++;
            if (err < 0) {
                err += 2 * y + 1;
            } else {
                x--;
                err += 2 * (y - x) + 1;
            }
        }
    }
    presentar();
}

void g_triangulo(int x1, int y1, int x2, int y2, int x3, int y3) {
    if (!preparar()) return;
    if (relleno_actual) {
        SDL_Color c = Colores[color_actual];
        SDL_Vertex v[3] = {
            { {x1, y1}, c, {0, 0} },
            { {x2, y2}, c, {0, 0} },
            { {x3, y3}, c, {0, 0} },
        };
        SDL_RenderGeometry(render, NULL, v, 3, NULL, 0);
    }
    SDL_RenderDrawLine(render, x1, y1, x2, y2);
    SDL_RenderDrawLine(render, x2, y2, x3, y3);
    SDL_RenderDrawLine(render, x3, y3, x1, y1);
    presentar();
}