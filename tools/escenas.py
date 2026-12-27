#!/usr/bin/env python3
"""Los GIF: el juego ejecutado (tools/maquina.py) y las imagenes que pinta el haz, a su ritmo (50 cuadros por segundo).

Para llegar a cada escena se escribe en la memoria la situacion de partida; TOCADO dice que en cada una.
Uso: escenas.py carpeta [escena ...]
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pantalla  # noqa: E402
import partida as P  # noqa: E402
from maquina import VUELTA  # noqa: E402


class Camara:
    def __init__(self, g, borde=0):
        self.g, self.im, self.t, self.k, self.borde = g, [], [], 0, borde   # borde: puntos de borde que se ven alrededor

    def foto(self):
        i = np.frombuffer(bytes(self.g.cuadro), np.uint8).reshape(192, 256)
        if self.borde:
            i = np.pad(i, self.borde, constant_values=self.g.vr[7] & 15 or 1)
        if not self.im or (i != self.im[-1]).any():
            self.im.append(i.copy())
            self.t.append(self.k)
        self.k += 1

    def cuadros(self, n):
        for _ in range(n):
            self.g.un_cuadro()
            self.foto()

    def hasta(self, *pcs, tope=20000):
        """Hasta que el juego pase por una de esas direcciones."""
        for _ in range(tope):
            r = self.g.un_cuadro(*pcs)
            if r is not None and r in pcs:
                return r
            self.foto()
        raise RuntimeError("no llega a " + " ".join("%04X" % p for p in pcs))

    def vueltas(self, n=1):
        for _ in range(n):
            self.hasta(VUELTA)

    def guarda(self, ruta, escala=2, cola=1.0):
        """El GIF cuenta en centesimas y un cuadro son dos."""
        t = [2 * k for k in self.t] + [2 * self.k + int(100 * cola)]
        ims = [pantalla.a_imagen(i, escala) for i in self.im]
        ims[0].save(ruta, save_all=True, append_images=ims[1:], duration=[10 * (b - a) for a, b in zip(t, t[1:])], loop=0, disposal=1, optimize=False)
        print("%-26s %5d imagenes %6.1f s %6d KB" % (os.path.basename(ruta), len(ims), t[-1] / 100, os.path.getsize(ruta) // 1024), flush=True)


N = P.NAVE


def _teclas(c, *pasos):
    for t, n in pasos:
        c.g.pulsa(*t)
        c.vueltas(n)
    c.g.pulsa()


def _corta(c):
    c.im, c.t, c.k = [], [], 0


def _hasta(c, cond, tope=400, cola=20):
    for _ in range(tope):
        c.vueltas()
        if cond():
            break
    else:
        raise AssertionError("no pasa")
    c.vueltas(cola)


def _ve(c, n, x, y, base=None, solo=None):
    P.a_sala(c.g, n, x, y, base, solo)
    _corta(c)


def titulo(c):
    c.cuadros(50 * 12)


def demo(c):
    """Sin tocar nada, el titulo acaba en la demostracion."""
    for _ in range(50 * 200):
        c.g.un_cuadro()
        if c.g.mem[0xDDF6]:
            break
    c.cuadros(50 * 3)
    _corta(c)
    c.cuadros(50 * 25)


def separarse(c):
    _ve(c, 2, 0x1E, 0x40, 0x1D, ())
    _hasta(c, lambda: c.g.mem[N] & 1, 80, 10)
    _teclas(c, (("izquierda",), 8), (("derecha",), 14), (("arriba",), 14), (("derecha",), 6), ((), 10), (("izquierda",), 6), ((), 60))


def laser(c):
    _ve(c, 18, 0x10, 0x30)
    _teclas(c, (("espacio",), 30), ((), 20), (("espacio",), 30), ((), 30))


def calor(c):
    c.g.mem[P.CALOR] = 0xA8
    _ve(c, 1, 0x1E, 0x40, 0x1D)
    v = P.cifras(c.g, P.VIDAS)
    c.g.pulsa("espacio")
    _hasta(c, lambda: P.cifras(c.g, P.VIDAS) < v, 400, 0)
    c.g.pulsa()
    c.vueltas(20)


def montacargas(c):
    _ve(c, 7, 0x32, 0x50, 0x31, ())
    _hasta(c, lambda: c.g.mem[N] & 1, 80, 4)
    c.g.pulsa("derecha")
    _hasta(c, lambda: c.g.mem[P.SALA] == 8, 200, 40)


def ladrillos(c):
    _ve(c, 17, 0x34, 0x3C, None, (6,))
    c.g.pulsa("izquierda")
    while c.g.mem[N + 6] != 6:
        c.vueltas()
    for y in (0x40, 0x50, 0x5E):
        for _ in range(26):
            c.g.pulsa("espacio", *(["arriba"] if c.g.mem[N + 2] > y else []))
            c.vueltas()
    c.g.pulsa("izquierda", "arriba")
    c.vueltas(40)
    c.g.pulsa()


def bola(c):
    _ve(c, 23, 0x32, 0x5C)
    c.vueltas(110)


def base_perdida(c):
    _ve(c, 3, 0x06, 0x64, 0x18, ())
    for i in range(12):
        c.g.mem[0xDE39] = 3                                   # sin gravedad, para que no baje de esa linea
        c.g.pulsa(*(["espacio"] if i < 4 else []))
        c.vueltas()
    c.g.pulsa()
    c.vueltas(60)


def desde_el_suelo(c):
    """Pegada al suelo, la nave dispara a la linea maciza de la base: el laser se para y no le hace nada."""
    _ve(c, 3, 0x06, 0x66, 0x18, ())
    c.vueltas(16)
    c.g.pulsa("espacio")
    c.vueltas(40)
    c.g.pulsa()
    c.vueltas(20)


def _sala(n, x, y, v):
    def e(c):
        _ve(c, n, x, y)
        g = c.g
        for _ in range(v):                                    # la nave se queda a media altura
            g.pulsa(*(["arriba"] if g.mem[N + 2] > y else []))
            c.vueltas()
        g.pulsa()
    return e


def superficie(c):
    c.g.mem[0x4728] = 0xC9                                    # lo que pone el truco: la nave no muere
    _ve(c, 71, 0x04, 0x30)
    g = c.g
    for _ in range(900):
        g.pulsa("derecha", "espacio", *(["arriba"] if g.mem[N + 2] > 0x28 else []))
        c.vueltas()
        if g.mem[P.SALA] == 74:
            break
    g.pulsa()


def final(c):
    c.g.mem[0x4728] = 0xC9
    _ve(c, 90, 0x28, 0x30)
    g = c.g
    g.pulsa("derecha")
    for _ in range(50 * 80):
        c.cuadros(1)
        if g.mem[P.SALA] == 91:
            g.pulsa()
        if g.mem[P.SALA] == 0:                               # ha vuelto al titulo
            break


NADA = "nada"
SITIO = "la sala y el sitio de la nave"
SOLO = SITIO + ", y se ha quitado a los enemigos"
ESCENAS = {
    "titulo": (P.titulo, titulo, NADA), "demo": (P.titulo, demo, NADA), "separarse": (P.partida, separarse, SOLO), "laser": (P.partida, laser, SITIO), "calor": (P.partida, calor, "la temperatura del laser"),
    "montacargas": (P.partida, montacargas, SOLO), "ladrillos": (P.partida, ladrillos, SOLO), "bola": (P.partida, bola, SITIO), "base_perdida": (P.partida, base_perdida, SOLO), "desde_el_suelo": (P.partida, desde_el_suelo, SOLO),
    "enemigos": (P.partida, _sala(31, 8, 0x40, 120), SITIO), "enemigos2": (P.partida, _sala(47, 6, 0x50, 120), SITIO), "enemigos3": (P.partida, _sala(67, 0x34, 0x20, 120), SITIO),
    "superficie": (P.partida, superficie, SITIO + ", y el truco puesto"), "canones": (P.partida, _sala(81, 0x06, 0x20, 140), SITIO), "final": (P.partida, final, SITIO + ", y el truco puesto"),
}
TOCADO = {k: v[2] for k, v in ESCENAS.items()}


def main(d, cuales):
    os.makedirs(d, exist_ok=True)
    for n in cuales or ESCENAS:
        monta, juega, _t = ESCENAS[n]
        c = Camara(monta())
        try:
            juega(c)
        except (AssertionError, RuntimeError, StopIteration) as e:
            print("MAL", n, repr(e))
        if c.im:
            c.guarda(os.path.join(d, n + ".gif"))


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2:])
