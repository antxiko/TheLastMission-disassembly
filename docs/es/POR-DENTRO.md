# Por dentro

## Las cifras

| | |
|---|---|
| Volcado | sha1 `f27ff6241b0663c7fcf0a53a1639063a745834a3` |
| Bytes en los listados | 40.690 |
| Código | 9.153 bytes |
| Datos, todos con nombre | 31.537 bytes |
| Instrucciones | 4.373, comentadas 4.373: el 100,0 % |

Reensamblados, los dos listados dan **la cinta original byte a byte**.

Unas 460 instrucciones están comentadas a mano. Las demás las comenta un programa nuestro a partir de los nombres puestos a mano a rutinas, variables y campos.

## La cinta

- `cargador.asm`: lo que se carga con `BLOAD"CAS:",R`. Busca en qué ranura hay memoria y lee el juego. **Está grabado del último byte al primero**, sin otro tono en medio, y el borde cambia de rojo a blanco en cada byte.
- `juego.asm`: el juego, de 0x4000 a 0xDD00.

## Cómo está hecho

Lo que se mueve son fichas de 33 bytes, y caben 12: la nave, la base y diez para los demás. Hay **46 tipos de dibujo** y **siete rutinas** de movimiento. Cada enemigo lleva un guion que dice qué rutina usa y, si hace la ronda, por dónde.

La nave es lo único que va con sprites. La base, los enemigos y el láser se pintan en el fondo, y por eso el láser puede mirar qué tiene delante leyendo la pantalla.

Cada sala es una ficha de pocos bytes: cuatro salidas, quién hay y qué rutinas propias tiene. Los decorados se montan con piezas que se repiten.

| En `juego.asm` | |
|---|---|
| `vuelta` (0x405E) | la vuelta principal |
| `mueve_al_jugador` (0x40E4) | la nave y la base |
| `dispara` (0x4289) | el láser, que se calienta |
| `se_posa` (0x454E) | posarse en la base |
| `gasta_fuerza` (0x46E9) | gastar fuerza |
| `muere` (0x4728) | perder una vida, y el truco |
| `final` (0x4925) | el mensaje final |
| `graba_demo` (0x4A0A) | la demostración grabada |
| `rotulo_que_gira` (0x5297) | el rótulo que gira |
| `sube_de_planta` (0x5487) | el montacargas |
| `laser_da_en_algo` (0x5A41) | a quién da el láser |
| `monta_decorado` (0xB4A7) | montar un decorado |
| `g_al_azar` (0xB7E8) | el enemigo que anda al azar |
| `g_persigue` (0xB8CB) | el que persigue |
| `g_misil` (0xB9B0) | los misiles |
| `g_canon` (0xBA13) | los cañones |

## Comprobado

- Los 92 decorados, dibujados con los datos, contra la pantalla que pinta el juego: **0 puntos distintos**.
- La dirección de cada dibujo de los 46 tipos, igual a la que calcula el juego.
- El truco, el calor, la distancia a la base, el montacargas, el láser contra la base, la demostración entera y el final, ejecutados.

**Sin comprobar:** no lo hemos jugado de principio a fin ni en un MSX de verdad.

## Rehacerlo

Pon tu cinta en la raíz como `lastmission.cas` y ejecuta `make`. Con la BIOS de un MSX1 en la variable `MSX_BIOS`, `make imagenes`, `make gif`, `make sonidos` y `make test_juego` rehacen lo demás.
