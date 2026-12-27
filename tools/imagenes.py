#!/usr/bin/env python3
"""Las imagenes de la web, dibujadas desde los datos de la cinta (tools/formatos.py): el mapa, las 91 salas y los enemigos.

Uso: imagenes.py carpeta
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
from vdp import PALETA  # noqa: E402
from PIL import Image, ImageDraw, ImageFont  # noqa: E402

P = [tuple(c) for c in PALETA]
NOMBRE = {3: "tornillo", 4: "peonza", 5: "ojo", 6: "ladrillos", 8: "huevo_azul", 9: "calavera_roja", 10: "aspa", 11: "huevo_blanco", 12: "medusa", 13: "aletas", 14: "bola_verde", 15: "platillo",
          16: "bola_amarilla", 17: "rayo", 18: "rayo_vertical", 19: "pinza", 20: "rombo", 21: "montacargas", 22: "bola_roja", 24: "bola_rejilla", 25: "anillo_rojo", 26: "medusa_roja", 27: "roca",
          28: "bola_azul", 29: "carrete", 30: "anillo_amarillo", 31: "calavera_verde", 32: "bombilla", 33: "lazo", 34: "bola", 35: "huevo_verde", 36: "huevo_verde_2", 37: "anillo_verde", 38: "roca_2",
          39: "globo", 40: "misil", 41: "misil_2", 42: "canon", 43: "bala", 45: "opera_soft"}


def pinta_figura(im, d, x, y, s=1):
    an, al, g = F.dibujo(d)
    for r in range(al):
        for c in range(an):
            if g[r][c]:
                im.paste(P[g[r][c]], (x + c * s, y + r * s, x + c * s + s, y + r * s + s))
    return an, al


def sala(n, gente=True):
    m = F.decorado(n)
    im = Image.new("RGB", (256, F.FILAS * 8))
    px = im.load()
    for f in range(F.FILAS):
        for c in range(32):
            pat, col = F.loseta(m[f][c])
            for y in range(8):
                for x in range(8):
                    px[c * 8 + x, f * 8 + y] = P[(col[y] >> 4 if pat[y] & 0x80 >> x else col[y] & 15) or 1]
    if gente and n:
        for g in F.sala(n)[1]:
            v = F.FIG.get(g[1])
            if v:
                pinta_figura(im, v[min(g[2], len(v) - 1)], g[3] * 4, g[4])
    return im


def coloca():
    """{sala: (columna, fila)}, con las salidas de cada ficha: la torre no choca en ningun sitio."""
    pos, q = {1: (0, 0)}, [1]
    while q:
        n = q.pop(0)
        for v, (a, b) in zip(F.sala(n)[0], ((0, -1), (1, 0), (0, 1), (-1, 0))):
            p = (pos[n][0] + a, pos[n][1] + b)
            if v and v not in pos:
                pos[v] = p
                q.append(v)
            elif v:
                assert pos[v] == p, (n, v)
    return pos


def mapa(idioma="es"):
    """La torre en su sitio, y la superficie, que mide 22 salas, partida en tres filas encima."""
    k = ("es", "en").index(idioma)
    W, H, TI = 262, 164, 44
    pos = coloca()
    torre = {n: p for n, p in pos.items() if n < 70}
    x0, y0 = min(p[0] for p in torre.values()), min(p[1] for p in torre.values())
    ancho = max(p[0] for p in torre.values()) - x0 + 1
    im = Image.new("RGB", (ancho * W + 6, 2 * TI + 3 * H + (max(p[1] for p in torre.values()) - y0 + 1) * H + 6), (24, 24, 32))
    d, gr, ti = ImageDraw.Draw(im), ImageFont.load_default(size=19), ImageFont.load_default(size=28)
    ent, tra = set(F.M[0x5D27:0x5D32]), set(F.M[0x5D34:0x5D34 + F.M[0x5D33]])

    def una(n, x, y):
        im.paste(sala(n), (x, y))
        d.text((x, y + 139), str(n), P[15], font=gr)
        r = ([("vuelta a empezar", "restart point")[k]] if n in ent else []) + ([("trampilla", "hatch")[k]] if n in tra else [])
        d.text((x + 40, y + 139), "   ".join(r), P[11], font=gr)
    d.text((8, 6), ("LA SUPERFICIE, de izquierda a derecha", "THE SURFACE, from left to right")[k], P[11], font=ti)
    for n in range(70, 92):
        i = n - 70
        una(n, 6 + (i % ancho) * W, TI + 6 + (i // ancho) * H)
    y1 = 2 * TI + 3 * H + 6
    d.text((8, y1 - TI + 4), ("LA BASE SUBTERRANEA, de abajo arriba", "THE UNDERGROUND BASE, from the bottom up")[k], P[11], font=ti)
    for n, (x, y) in torre.items():
        una(n, 6 + (x - x0) * W, y1 + (y - y0) * H)
    return im


def tira(n, s=3):
    v = list(dict.fromkeys(F.FIG[n]))
    v = [d for d in v if F.dibujo(d)[1] < 64]              # detras de la ultima figura ya no hay posturas
    an, al = max(F.dibujo(d)[0] for d in v), max(F.dibujo(d)[1] for d in v)
    por = max(1, min(len(v), 900 // ((an + 4) * s)))
    im = Image.new("RGB", ((an + 4) * s * por, (al + 4) * s * -(-len(v) // por)), (70, 70, 110))
    for i, d in enumerate(v):
        pinta_figura(im, d, ((an + 4) * (i % por) + 2) * s, ((al + 4) * (i // por) + 2) * s, s)
    return im


def main(c):
    os.makedirs(os.path.join(c, "salas"), exist_ok=True)

    def g(n, im):
        im.quantize(64, dither=Image.Dither.NONE).save(os.path.join(c, n + ".png"), optimize=True)
    for n in range(92):
        g("salas/sala_%02d" % n, sala(n))
    for suf, i in (("", "es"), ("_en", "en")):
        m = mapa(i)
        g("mapa" + suf, m)
        g("mapa%s_peq" % suf, m.resize((m.width // 2, m.height // 2), Image.LANCZOS))
    for n, x in NOMBRE.items():
        g("fig_" + x, tira(n))
    import numpy as np
    import pantalla
    import partida
    j = partida.titulo()
    for _ in range(573):
        j.un_cuadro()
    pantalla.a_imagen(np.frombuffer(bytes(j.cuadro), np.uint8).reshape(192, 256), 2).save(os.path.join(c, "pantalla_titulo.png"), optimize=True)


if __name__ == "__main__":
    main(sys.argv[1])
