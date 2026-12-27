#!/usr/bin/env python3
"""Lo que hace falta para llevar la partida a una escena: variables, fichas y salas (los nombres, en src/variables.txt)."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from maquina import VUELTA, Maquina  # noqa: E402

SALA, FUERZA, CALOR, NIVEL, VIDAS, SITIO_BASE = 0xE08D, 0xDE3A, 0xDE34, 0x5D50, 0x5D55, 0x5D58
NAVE, BASE_, LARGO = 0xDC3C, 0xDC5D, 0x21
BASE = {}


def titulo():
    """El juego recien arrancado: va a empezar a girar el rotulo."""
    if "titulo" not in BASE:
        BASE["g"] = BASE.get("g") or Maquina()
        g = BASE["g"].carga()
        g.hasta_pc(0x5297)
        BASE["titulo"] = g.guarda()
    g = BASE["g"].vuelve(BASE["titulo"])
    g.pulsa()
    return g


def partida():
    """El principio de la partida, en la sala 1, con la nave sobre la base."""
    if "partida" not in BASE:
        g = titulo()
        for _ in range(30):
            g.un_cuadro()
        g.pulsa("S")
        g.hasta_pc(VUELTA)
        g.pulsa()
        for _ in range(10):
            g.hasta_pc(VUELTA)
        BASE["partida"] = g.guarda()
    g = BASE["g"].vuelve(BASE["partida"])
    g.pulsa()
    return g


def fichas(g, tipo=None):
    r = [NAVE + LARGO * k for k in range(12) if g.mem[NAVE + LARGO * k] & 0x80]
    return [f for f in r if tipo is None or g.mem[f + 5] == tipo or g.mem[f + 0xB] == tipo]


def cifras(g, a):
    return int(bytes(g.mem[a:a + 2]).decode())


def a_sala(g, n, x, y, base=None, solo=None):
    """Monta la sala n con las rutinas del juego (0x4657 y 0xB63D) y pone la nave en X, Y. base: su columna, o None si se ha quedado en la sala de antes.

    solo: los tipos de enemigo que se quedan; None, todos."""
    g.llama(0x4657)
    g.mem[SALA] = n
    for d in (1, 7):
        g.mem[NAVE + d], g.mem[NAVE + d + 1] = x, y
    g.mem[NAVE] = 0xC0
    g.mem[SITIO_BASE:SITIO_BASE + 5] = bytes([n - 1, 1, 0, 0x1D, 0x68] if base is None else [n, 1, 0, base, 0x68])
    piso = sorted({v[1] for v in __import__("imagenes").coloca().values()}, reverse=True).index(__import__("imagenes").coloca()[n][1])
    g.mem[NIVEL:NIVEL + 2] = b"%02d" % piso
    g.llama(0xB63D, ix=NAVE)
    if solo is not None:
        for f in fichas(g):
            if f not in (NAVE, BASE_) and g.mem[f + 0xB] not in solo:
                g.mem[f] = 0
    for _ in range(2):
        g.hasta_pc(VUELTA)
