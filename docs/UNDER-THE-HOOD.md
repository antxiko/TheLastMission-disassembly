# Under the hood

## The figures

| | |
|---|---|
| Dump | sha1 `f27ff6241b0663c7fcf0a53a1639063a745834a3` |
| Bytes in the listings | 40,690 |
| Code | 9,153 bytes |
| Data, all of it named | 31,537 bytes |
| Instructions | 4,373, commented 4,373: 100.0% |

Reassembled, the two listings give **the original tape byte for byte**.

About 460 instructions are commented by hand. The rest are commented by a program of ours, from the names given by hand to routines, variables and fields.

## The tape

- `cargador.asm`: what `BLOAD"CAS:",R` loads. It finds which slot has memory and reads the game. **It is recorded from the last byte to the first**, with no other tone in between, and the border switches from red to white on every byte.
- `juego.asm`: the game, from 0x4000 to 0xDD00.

## How it is built

Whatever moves is a 33-byte record, and there is room for 12: the ship, the carrier and ten for everyone else. There are **46 types of drawing** and **seven movement routines**. Each enemy carries a script that says which routine it uses and, if it is on patrol, which way it goes.

The ship is the only thing made of sprites. The carrier, the enemies and the laser are painted on the background, and that is why the laser can tell what is in front of it by reading the screen.

Each room is a record of a few bytes: four exits, who is there and which routines of its own it has. The backdrops are put together from repeated pieces.

| In `juego.asm` | |
|---|---|
| `vuelta` (0x405E) | the main loop |
| `mueve_al_jugador` (0x40E4) | the ship and its carrier |
| `dispara` (0x4289) | the laser, which heats up |
| `se_posa` (0x454E) | landing on the carrier |
| `gasta_fuerza` (0x46E9) | using up energy |
| `muere` (0x4728) | losing a life, and the cheat |
| `final` (0x4925) | the final message |
| `graba_demo` (0x4A0A) | the recorded demo |
| `rotulo_que_gira` (0x5297) | the spinning title |
| `sube_de_planta` (0x5487) | the lift |
| `laser_da_en_algo` (0x5A41) | what the laser hits |
| `monta_decorado` (0xB4A7) | building a backdrop |
| `g_al_azar` (0xB7E8) | the enemy that wanders |
| `g_persigue` (0xB8CB) | the one that chases you |
| `g_misil` (0xB9B0) | the missiles |
| `g_canon` (0xBA13) | the guns |

## Checked

- The 92 backdrops, drawn from the data, against the screen the game paints: **0 different dots**.
- The address of every picture of the 46 types, equal to the one the game works out.
- The cheat, the heat, the distance to the carrier, the lift, the laser against the carrier, the whole demo and the ending, all run.

**Not checked:** we have not played it from start to finish, nor on a real MSX.

## Rebuilding it

Put your tape in the root as `lastmission.cas` and run `make`. With an MSX1 BIOS in the `MSX_BIOS` variable, `make imagenes`, `make gif`, `make sonidos` and `make test_juego` rebuild the rest.
