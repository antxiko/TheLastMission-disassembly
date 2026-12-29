# Secretos y fallos

## OPERA te hace inmortal

Jugando, aprieta **O, P, E, R y A a la vez**. Desde ese momento morir no hace nada: ni se pierde la vida ni se vuelve atrás. Tampoco se pierde la base si le da el láser.

El juego escribe un solo byte al principio de esas dos rutinas (0x4728 y 0x47F8 de `juego.asm`): un «vuelve» donde no había nada. La tecla **S** lo quita. Está comprobado ejecutándolo.

## Las diez vidas, de golpe

![demasiado caliente](../imagenes/calor.gif)

Cuando el láser llega al tope, la nave revienta. Pero **la temperatura no baja al morir**. Si sigues con el fuego apretado, la nave nueva dispara, está al tope y revienta otra vez. **Se va una vida cada segundo**, y en menos de diez estás en el título.

Hay que soltar el fuego en cuanto explota.

## El láser no ve las líneas macizas

![desde el suelo](../imagenes/desde_el_suelo.gif)

El láser avanza hasta que encuentra algo pintado. Para no chocar consigo mismo, si lo que encuentra es una línea llena de punta a punta, piensa que es **otro láser** y no le hace nada (0x4397).

A la base se le puede dar por casi todas sus líneas, menos por la que es maciza. Y esa es justo la que queda a tiro con la nave **posada en el suelo**.

## La fuerza empieza en 0000

El marcador dice `FUERZA 0000` al empezar, pero tienes 5.000. El número no se escribe hasta que gastas los primeros cuatro puntos, y entonces salta a 4996.

## Una demostración de tres minutos

La demostración son 1.024 pulsaciones guardadas en la cinta, y dura **tres minutos y veinte segundos**. Pasa de la 1 a la 26, con la base, y sube de planta. Acaba porque **la última tecla grabada es ESC**.

El programa que la grababa sigue ahí (0x4A30), pero ya no lo llama nadie.

## Lo que quedó en la cinta

Al final del juego hay trozos de la memoria con la que trabajaban:

- Un programa para grabar el juego en cinta.
- Unas líneas de BASIC que dicen `PULSA RETURN`, `LAST-MISION` y `TECLEE MASTER`. Con una sola S.
- Un trozo de MSX-DOS, con el nombre de `COMMAND COM`.

En el cargador también se lee `LAST-MISION`.

## Se te olvidó la A

El título enseña las teclas para subir, ir a los lados, disparar y abandonar. La de bajar no sale. Es la **A**.

## Las ediciones

- **Hay una copia mal leída.** En la TSX que circula como buena (v0.8.1) cambian dos bytes, en 0xAE94. Son los que dicen cuántas piezas tiene el decorado de la **sala 71**: 8 en las demás copias y 136 en esa. Al llegar a la superficie pinta basura. Las otras diez copias que hemos mirado coinciden entre sí, y con esas trabajamos.
- En revistas italianas de 1988 y 1989 sale con otros nombres: *Seeker*, *Capsule* y *Semag*.
- La versión para MSX2, en disco y con 256 colores, tiene [su propia web](https://antxiko.github.io/LastMissionMSX2-disassembly/es/). Es el mismo juego, con varios de estos fallos arreglados.
