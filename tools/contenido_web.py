#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'The Last Mission'
EDITOR = 'Opera Soft'
ANIO = 1987
REPOSITORIO = 'https://github.com/antxiko/TheLastMission-disassembly'
SHA1 = 'f27ff6241b0663c7fcf0a53a1639063a745834a3'
TAM = 40690
CODIGO = 9153
DATOS = 31537
RUTINAS = 504
INSTRUCCIONES = 4373
COMENTARIOS = 4373


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>The Last Mission</em> es un juego de Opera Soft de 1987 para MSX. Todos los derechos sobre el juego siguen siendo de '
       'sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': '<em>The Last Mission</em> is a 1987 Opera Soft game for the MSX. All rights in the game remain with their holders. This '
       'is preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'The Last Mission - desensamblado comentado',
        'claim': 'Una nave, su base con orugas y diez plantas hasta la superficie. Aqu&iacute; est&aacute; <b>el mapa entero, 91 '
                 'salas que encajan una con otra</b>. Y sus secretos: <b>cinco teclas que te hacen inmortal</b>, un l&aacute;ser '
                 'que <b>no ve lo que tiene delante si la l&iacute;nea es maciza</b> y una demostraci&oacute;n grabada de '
                 'm&aacute;s de tres minutos.',
        'ficha': ['Opera Soft - <b>1987</b>',
                  '<b>91</b> salas',
                  '<b>cinta</b>',
                  '<b>MSX</b>, 64 KB',
                  'Volcado <b>f27ff624...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>los datos de la cinta</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro. A muchas escenas se llega escribiendo en la memoria la sala y el '
                 'sitio de la nave.'},
 'en': {'titulo': 'The Last Mission - commented disassembly',
        'claim': 'A ship, its tracked carrier and ten floors up to the surface. Here is <b>the whole map, 91 rooms that fit '
                 'together</b>. And its secrets: <b>five keys that make you immortal</b>, a laser that <b>cannot see what is in '
                 'front of it if the line is solid</b> and a recorded demo more than three minutes long.',
        'ficha': ['Opera Soft - <b>1987</b>', '<b>91</b> rooms', '<b>tape</b>', '<b>MSX</b>, 64 KB', 'Dump <b>f27ff624...</b>'],
        'aviso': "<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>the tape's own "
                 'data</b> or from <b>running it</b> on an emulator of ours. Many scenes are reached by writing the room and the '
                 "ship's position into memory."}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'the keys, the ship and its carrier, the laser and the ending',
   'las teclas, la nave y su base, el l&aacute;ser y el final'),
  ('THE-MAP.html',
   'EL-MAPA.html',
   'The map',
   'El mapa',
   'the 91 rooms, the lifts and the restart points',
   'las 91 salas, los montacargas y d&oacute;nde se vuelve a empezar'),
  ('THE-DANGERS.html',
   'LOS-PELIGROS.html',
   'The dangers',
   'Los peligros',
   'forty enemies, walls, missiles and guns',
   'cuarenta enemigos, muros, misiles y ca&ntilde;ones'),
  ('THE-SOUND.html',
   'EL-SONIDO.html',
   'The sound',
   'El sonido',
   'the music and eight effects',
   'la m&uacute;sica y ocho efectos'),
  ('THE-TEXTS.html',
   'LOS-TEXTOS.html',
   'The texts',
   'Los textos',
   'everything it writes, translated',
   'todo lo que escribe, traducido')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'the OPERA cheat, the blind laser and what was left on the tape',
   'el truco de OPERA, el l&aacute;ser ciego y lo que qued&oacute; en la cinta')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'the backwards tape and how the rooms are built',
   'la cinta al rev&eacute;s y c&oacute;mo est&aacute;n hechas las salas')]]

VIEJAS = {}

LOGOTIPO = 'pantalla_titulo.png'
