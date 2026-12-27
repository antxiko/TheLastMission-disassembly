#!/usr/bin/env python3
"""La musica y los efectos: se ejecuta el motor de sonido del juego (0xC871) una vez por interrupcion, a 50 Hz, se apunta
lo que escribe en el PSG y se sintetiza. La musica es una vuelta entera: hasta que el estado de los tres canales se repite, o hasta que acaba.

Uso: sonidos.py carpeta
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import partida as P  # noqa: E402

# fichero: su partitura; la musica son tres
SONIDOS = {"musica": (0xCE5C, 0xD5FD, 0xCECB), "reventar": 0xD6D8, "laser_son": 0xD6FC, "llega_arriba": 0xD71C, "montacargas_llega": 0xD734, "montacargas_son": 0xD753,
           "suelta_bola": 0xD75E, "posarse": 0xD7A5, "despegue": 0xD7B1}
CANALES, FIN, TOCA = 0xE099, 0xE106, 0xC871


def graba(nombre, tope=50 * 400):
    """([escrituras de cada interrupcion], por cual vuelve a empezar o None)"""
    g = P.partida()
    g.llama(0xC7BD, hl=0xC7A2, de=0xC7A2, bc=0xC7A2)                                          # los tres canales, callados
    for _ in range(5):
        g.llama(TOCA)
    if nombre == "musica":
        h, d, b = SONIDOS[nombre]
        g.llama(0xC7BD, hl=h, de=d, bc=b)
    else:
        g.llama(0xC81D, a=0, hl=SONIDOS[nombre])
    g.z.iff = 0
    g.al_psg()
    out, vistos = [], {}
    for k in range(tope):
        e = bytes(g.mem[CANALES:FIN])
        if e in vistos:
            return out, vistos[e]
        vistos[e] = k
        g.llama(TOCA)
        out.append([(r, v) for _t, r, v in g.al_psg() if r < 14])
        if not any(g.mem[CANALES + 25 * c] & 0x80 for c in range(3)):
            return out, None
    raise RuntimeError("no acaba: " + nombre)


def main(d):
    import numpy as np
    from psg_sintesis import MUESTREO, a_mp3, desarrolla, sintetiza
    os.makedirs(d, exist_ok=True)
    for n in SONIDOS:
        cu, v = graba(n)
        todo, fundido = desarrolla(cu, v, hz=50, fundido=4.0)
        w = sintetiza(todo, hz=50, psg0={7: 0xB8})
        if len(w) < MUESTREO:
            w = np.concatenate([w, np.zeros(MUESTREO - len(w), np.int16)])
        a_mp3(w, os.path.join(d, n + ".mp3"), fundido, hz=50)
        print("%-16s %6.2f s, vuelve a %s, %d bytes" % (n, len(cu) / 50, v, os.path.getsize(os.path.join(d, n + ".mp3"))))


if __name__ == "__main__":
    main(sys.argv[1])
