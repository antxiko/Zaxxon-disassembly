# Secrets and bugs

**There are no codes or cheats.** The game only looks at the arrows, the space bar, GRAPH, STOP and the joystick. But there are a few things it does not tell you.

## The robot does not count every shot

Only the first of the four. And if you do not kill it, you still go on to the next round. It is in [the robot](THE-ROBOT.html).

## Fly low

The missile that chases you **only comes out if you spend some four seconds high up**. In the lower part of the ruler it does not appear.

## The roofs break

![the roofs](imagenes/fallo_tejados.png)

*Top, as they should be; bottom, as they end up.*

At the start of each stage, the game erases the ten craters that fit on the screen, **including the ones not used** (`borra_crateres`, 0x4A44). Those have no place noted down, and what it erases is the tip of the roofs. From the third stage, or from the first ship lost, two lines are missing.

## The stain

![the stain](imagenes/fallo_mancha_de_la_regla.png)

*Top, right; bottom, with two white lines on the ground.*

The altitude ruler looks at how high you are twice. If the ship climbs **right in between**, it paints one line too many, and it falls on a drawing of the ground. In eight rounds it happened to us once.

## The hurry that never comes

In rounds 10 to 15 the ground **was meant to go faster**. The program changes it, but when it gets the stage ready it puts it back as it was. We checked by setting the round by hand.

## The blocks that are for show

![the block](imagenes/juego_bloque_en_el_hueco.gif)

In rounds 1 and 2 there are blocks on the walls. According to the program, **you do not crash into them**: nothing looks at them. In our game the ship goes over one and nothing happens to it.

## The leftovers

- **Two sounds** that are never heard: they are in [the sound](THE-SOUND.html).
- A routine to switch the screen on and another to go back to the first section, which nothing calls.
- Three drawings nothing uses.
- **"RDH1" is not a code.** You see it when you look at the cartridge's bytes, but it is two labels in a row: RD, for round, and HI SCORE, written with a 1 because the game does not have the letter I.

## The damaged copy

![damaged ground](imagenes/volcado_jp_casillas.png)

*On the left, ours; on the right, the other.*

There is another dump going round, the one marked "(JP)", with **thirteen squares of the ground changed** for bits of cannon and brick. Also, where it said PUSH SPACE KEY it says SEGAS 1985:

![that copy's title](imagenes/copia_jp_segas.png)

The seven Italian tapes we looked at come from it, thirteen squares and all: "Zaxy", "Thunder Sky", "Space Harrier 2", "Air Battle" and three times "Planetoids". Most had their title erased. The last one made up another:

![Planetoids](imagenes/copia_planetoids.png)

*"A space walk on the wild planet: Armor IV".*

## Other copies

![Sharp and Epcom](imagenes/copia_sharp_epcom.png)

*The Sharp and Epcom one, without Sega's lines.*

![translated](imagenes/copia_traduccion_wave.png)

*A translation into Spanish.*

The European Zaxxon, on tape, **is another program**: they do not share a single routine.

*We compared the copies byte by byte, without running them. Each one's title is painted from its data.*
