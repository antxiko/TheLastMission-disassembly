#!/usr/bin/env python3
"""La cinta (un .cas), en las dos direcciones.

  prepara   de la cinta a los binarios que se desensamblan:
              cargador.raw  el BIN "LAST-M", 0xDD00-0xDEF0: busca la RAM, lee el juego y lo arranca; detras, restos
              juego.raw     0x4000-0xDD00, ya del derecho: en la cinta va del ultimo byte al primero
  monta     de lo ensamblado (work/monta/*.bin) a la cinta entera, y mira que su sha256 es el de la original

La cinta son dos tonos: el nombre, y el cargador con el juego detras sin otro tono en medio.
"""
import hashlib
import os
import struct
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
W = os.path.join(RAIZ, "work")
SHA = "f63c9680004922d0d699bcbf339def38e34b66c408b77977a6bb2b24894e906e"
TONO = bytes.fromhex("1fa6debacc137d74")
NOMBRE = b"\xD0" * 10 + b"LAST-M"
BIN = struct.pack("<HHH", 0xDD00, 0xDEF0, 0xDD00)
GUIA = b"\xFF" * 256 + b"\0"
LARGO = {"cargador": 0x1F1, "juego": 0x9D01}


def lee(*r):
    with open(os.path.join(*r), "rb") as f:
        return f.read()


def bloques():
    """{numero de tono: datos}"""
    d = lee(RAIZ, "lastmission.cas").split(TONO)
    assert len(d) == 3 and not d[0]
    return dict(enumerate(d[1:]))


def prepara():
    nombre, resto = bloques()[0], bloques()[1]
    a = 6 + LARGO["cargador"]
    assert nombre == NOMBRE and resto[:6] == BIN and resto[a:a + len(GUIA)] == GUIA and len(resto) == a + len(GUIA) + LARGO["juego"]
    for n, d in (("cargador", resto[6:a]), ("juego", resto[a + len(GUIA):][::-1])):
        with open(os.path.join(W, n + ".raw"), "wb") as f:
            f.write(d)


def monta(c):
    return TONO + NOMBRE + TONO + BIN + lee(c, "cargador.bin") + GUIA + lee(c, "juego.bin")[::-1]


def main():
    if sys.argv[1] == "prepara":
        prepara()
        return 0
    t = monta(sys.argv[2])
    h = hashlib.sha256(t).hexdigest()
    print("  cinta: %d bytes  %s  %s" % (len(t), h, "IDENTICA a la original" if h == SHA else "DISTINTA"))
    return h != SHA


if __name__ == "__main__":
    sys.exit(main())
