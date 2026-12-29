# Secrets and bugs

## OPERA makes you immortal

While playing, hold **O, P, E, R and A together**. From then on dying does nothing: you neither lose the life nor go back. The carrier is not lost either if the laser hits it.

The game writes a single byte at the start of those two routines (0x4728 and 0x47F8 in `juego.asm`): a "return" where there was nothing. The **S** key takes it off. We have checked it by running it.

## Ten lives at once

![too hot](imagenes/calor.gif)

When the laser reaches its limit, the ship blows up. But **the temperature does not drop when you die**. If you keep holding fire, the new ship shoots, is at the limit and blows up again. **You lose a life every second**, and in under ten you are back at the title.

Let go of fire as soon as it explodes.

## The laser cannot see solid lines

![from the ground](imagenes/desde_el_suelo.gif)

The laser moves on until it meets something painted. So as not to bump into itself, if what it meets is a line filled from end to end, it takes it for **another laser** and does nothing (0x4397).

The carrier can be hit on almost every line, except the solid one. And that is exactly the one in range when the ship is **sitting on the ground**.

## Energy starts at 0000

The panel says `FUERZA 0000` at the start, but you have 5,000. The number is not written until you use up the first four points, and then it jumps to 4996.

## A three-minute demo

The demo is 1,024 key presses stored on the tape, and it lasts **three minutes and twenty seconds**. It goes from room 1 to 26, with the carrier, and up the floors. It ends because **the last key recorded is ESC**.

The program that recorded it is still there (0x4A30), but nobody calls it any more.

## What was left on the tape

At the end of the game there are pieces of the memory they were working with:

- A program for recording the game onto tape.
- Some lines of BASIC that say `PULSA RETURN`, `LAST-MISION` and `TECLEE MASTER`. With a single S.
- A piece of MSX-DOS, with the name of `COMMAND COM`.

`LAST-MISION` can also be read in the loader.

## They forgot the A

The title shows the keys to go up, sideways, fire and quit. The one to go down is missing. It is **A**.

## The editions

- **One copy is misread.** In the TSX that goes around as the good one (v0.8.1), two bytes differ, at 0xAE94. They say how many pieces the backdrop of **room 71** has: 8 in the other copies and 136 in that one. On reaching the surface it paints rubbish. The other ten copies we looked at agree with each other, and those are the ones we work with.
- In Italian magazines from 1988 and 1989 it appears under other names: *Seeker*, *Capsule* and *Semag*.
- The MSX2 version, on disk and in 256 colours, has [its own site](https://antxiko.github.io/LastMissionMSX2-disassembly/). It is the same game, with several of these bugs fixed.
