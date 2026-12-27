#!/usr/bin/env python3
"""Las figuras, los decorados y las salas, leidos de los datos del juego (work/juego.raw) igual que los lee el codigo."""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
with open(os.path.join(RAIZ, "work", "juego.raw"), "rb") as _f:
    M = bytes(0x4000) + _f.read()

FIGURAS, DECORADOS, TABLA_DECORADOS, PIEZAS = 0x5654, 0x9B71, 0xB352, 0x943F
SALAS, LOSETAS, COLORES, LETRA, COLOR_LETRA, SPRITES = 0x5C27, 0x843F, 0x8C3F, 0xC4E2, 0xC642, 0x690C
FILAS, NSALAS = 17, 91


def w(a):
    return M[a] | M[a + 1] << 8


def _figuras():
    """{tipo: [direccion del dibujo de cada postura]}. Cada lista acaba donde empieza otra."""
    ini, a, tope = [], FIGURAS, 0xFFFF
    while a < tope:
        ini.append(w(a))
        tope = min(tope, w(a))
        a += 2
    out, marcas = {}, set(ini)
    for n, p in enumerate(ini):
        r, a = [], p
        while (a == p or a not in marcas) and a < 0x57D4 and 0x6900 <= w(a) < 0x843F:
            r.append(w(a))
            a += 2
        out[n] = r
    return out


FIG = _figuras()


def dibujo(d):
    """(ancho, alto, [filas de colores, 0 es transparente])."""
    info, p = w(d), d + 2
    alto, col = M[info] & 0x7F, M[info + 1]
    if M[info] & 0x80:
        g = [[M[info + 2 + y] >> 4 if M[p + y * col + x // 8] & 0x80 >> (x & 7) else 0 for x in range(col * 8)] for y in range(alto)]
        return col * 8, alto, g
    return None


def loseta(n):
    return M[LOSETAS + 8 * n:LOSETAS + 8 * n + 8], M[COLORES + 8 * n:COLORES + 8 * n + 8]


def decorado(n):
    """El mapa de losetas de la sala n, como lo monta 0xB4A7."""
    m = [[0] * 32 for _ in range(FILAS)]
    p = DECORADOS + w(TABLA_DECORADOS + 2 * n)
    for k in range(M[p]):
        x, y, z = M[p + 1 + 4 * k], M[p + 2 + 4 * k], PIEZAS + w(p + 3 + 4 * k)
        an, al = M[z], M[z + 1]
        for j in range(al):
            for i in range(an):
                v, q = M[z + 2 + j * an + i], (y + j) * 32 + x + i
                if v and q < FILAS * 32:
                    m[q // 32][q % 32] = v
    return m


def sala(n):
    """([arriba, derecha, abajo, izquierda], [los siete bytes de cada uno], [rutinas propias])"""
    p = w(SALAS + 2 * n)
    q = p + 5
    gente = [bytes(M[q + 7 * k:q + 7 * k + 7]) for k in range(M[p + 4])]
    q += 7 * len(gente)
    return list(M[p:p + 4]), gente, [w(q + 1 + 2 * k) for k in range(M[q])]
