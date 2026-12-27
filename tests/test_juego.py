"""El juego, ejecutado en nuestro emulador (tools/maquina.py). Hace falta la BIOS de un MSX1 (MSX_BIOS), numpy y PIL."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import numpy as np  # noqa: E402
import escenas as E  # noqa: E402
import formatos as F  # noqa: E402
import partida as P  # noqa: E402
import sonidos  # noqa: E402
from imagenes import coloca, sala  # noqa: E402
from maquina import VUELTA  # noqa: E402
from vdp import PALETA  # noqa: E402

N = P.NAVE


def vueltas(g, n, *t):
    g.pulsa(*t)
    for _ in range(n):
        g.hasta_pc(VUELTA)
    g.pulsa()


class Dibujos(unittest.TestCase):
    def test_los_decorados(self):
        """Los 92, montados por el juego (0xB4A7) y por formatos.py: 0 losetas distintas."""
        g = P.partida()
        for n in range(92):
            g.mem[P.SALA] = n
            g.llama(0xB4A7)
            self.assertEqual(bytes(g.mem[0xDE69:0xDE69 + 544]), bytes(v for f in F.decorado(n) for v in f), n)

    def test_las_salas_en_la_pantalla(self):
        """Las 92, recien pintadas por el juego, contra las imagenes de la web sin gente: 0 puntos distintos."""
        g = P.partida()
        for n in range(92):
            g.vuelve(P.BASE["partida"])
            g.mem[P.SALA] = n
            g.llama(0x4657)
            g.mem[N] = 0x90                                   # la nave, fuera
            g.llama(0xBDAE)
            g.llama(0x4540)
            g.llama(0xB4A7)
            g.llama(0xC3CC)
            i = g.indices()[:136]
            v = np.array(PALETA, np.uint8)[i]
            v[i == 0] = PALETA[1]
            self.assertEqual(int((np.asarray(sala(n, gente=False)) != v).any(axis=2).sum()), 0, n)

    def test_las_figuras(self):
        """La direccion de cada dibujo, sacada por el juego (0xC25D) y por formatos.py."""
        g = P.partida()
        for n, r in F.FIG.items():
            for k, x in enumerate(r):
                g.llama(0xC25D, a=k, bc=n, ix=0xDDC9)
                self.assertEqual(g.z.h << 8 | g.z.l, x + 2, (n, k))


class Mapa(unittest.TestCase):
    def test_la_torre_no_choca(self):
        p = coloca()
        self.assertEqual((len(p), len(set(p.values()))), (91, 91))

    def test_la_derecha_es_la_derecha(self):
        """De la sala 2, andando a la derecha se pasa a la 3."""
        g = P.partida()
        P.a_sala(g, 2, 0x32, 0x40, None, ())
        for _ in range(60):
            g.mem[0xDE39] = 3
            vueltas(g, 1, "derecha")
            if g.mem[P.SALA] != 2:
                break
        self.assertEqual(g.mem[P.SALA], 3)


class Reglas(unittest.TestCase):
    def test_empieza(self):
        g = P.partida()
        self.assertEqual((g.mem[P.SALA], P.cifras(g, P.VIDAS), bytes(g.mem[P.FUERZA:P.FUERZA + 2])), (1, 10, b"\x50\x00"))

    def test_el_truco(self):
        """O, P, E, R y A a la vez, jugando: morir no hace nada. La S lo quita."""
        for teclas, queda in (("OPERA", 10), ("OPER", 9)):
            g = P.partida()
            vueltas(g, 3, *set(teclas))
            g.llama(0x4728)
            self.assertEqual(P.cifras(g, P.VIDAS), queda, teclas)
        g = P.partida()
        vueltas(g, 3, *set("OPERA"))
        self.assertEqual((g.mem[0x4728], g.mem[0x47F8]), (0xC9, 0xC9))
        vueltas(g, 3, "S")
        self.assertEqual((g.mem[0x4728], g.mem[0x47F8]), (0, 0))

    def test_el_laser_se_calienta(self):
        """Con el disparo apretado, la nave revienta; y si no se suelta, revienta otra vez cada dos o tres vueltas."""
        g = P.partida()
        n = 0
        while P.cifras(g, P.VIDAS) == 10:
            vueltas(g, 1, "espacio")
            n += 1
        self.assertEqual(n, 236)
        vueltas(g, 17, "espacio")
        self.assertEqual(P.cifras(g, P.VIDAS), 1)

    def test_lejos_de_la_base(self):
        """A 30 salas de la base, la nave muere."""
        for d, vidas in ((29, 10), (30, 9)):
            g = P.partida()
            g.mem[P.SITIO_BASE], g.mem[P.SALA] = 5, 5 + d
            g.mem[N] &= 0xFE
            vueltas(g, 1)
            self.assertEqual(P.cifras(g, P.VIDAS), vidas, d)

    def test_subir_da_una_vida(self):
        g = P.partida()
        c = E.Camara(g)
        E.montacargas(c)
        self.assertEqual((g.mem[P.SALA], P.cifras(g, P.VIDAS), P.cifras(g, P.NIVEL)), (8, 11, 1))

    def test_la_base(self):
        """El laser le da por las lineas 0x68 a 0x6D; por la 0x70, que es maciza, no."""
        for y, dado in ((0x62, True), (0x67, True), (0x6A, False)):
            g = P.partida()
            P.a_sala(g, 3, 6, y, 0x18, ())
            r = False
            for i in range(80):
                g.mem[0xDE39] = 3
                g.mem[N + 2] = g.mem[N + 8] = y
                g.pulsa(*(["espacio"] if i < 5 else []))
                r = r or g.hasta_pc(VUELTA, 0x47F8) == 0x47F8
            self.assertEqual(r, dado, hex(y))

    def test_el_final(self):
        c = E.Camara(P.partida())
        E.final(c)
        self.assertEqual(c.g.mem[P.SALA], 0)

    def test_la_demostracion(self):
        """La grabacion acaba sola: cuanto dura y hasta que sala llega."""
        g = P.titulo()
        while not g.mem[0xDDF6]:
            g.un_cuadro()
        g.hasta_pc(VUELTA)
        n, salas = 0, []
        while g.mem[0xDDF6] and g.mem[0xDDF9] | g.mem[0xDDFA] << 8 < 0x526A and n < 20000:
            g.hasta_pc(VUELTA)
            n += 1
            if not salas or salas[-1] != g.mem[P.SALA]:
                salas.append(g.mem[P.SALA])
        print("demostracion:", n, "vueltas", salas, "vidas", bytes(g.mem[P.VIDAS:P.VIDAS + 2]))
        self.assertGreater(max(salas), 9)


class Sonido(unittest.TestCase):
    def test_la_musica_vuelve(self):
        cu, v = sonidos.graba("musica")
        self.assertEqual((len(cu), v), (6727, 775))


if __name__ == "__main__":
    unittest.main()
