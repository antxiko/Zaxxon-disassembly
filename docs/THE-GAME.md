# The game

![the game starts](imagenes/juego_empieza.gif)

The ship flies diagonally and has **altitude**. The shadow and the ruler on the left tell you how high you are: H, up; L, down.

## One round, seven stages

| | |
|---|---|
| 1 | a [fortress](THE-FORTRESSES.html) |
| 2 | [space](SPACE.html), with fighters |
| 3 | another fortress |
| 4 | space, with saucers |
| 5 | another fortress, ending at a door |
| 6 | the tunnel, with fighters |
| 7 | the last fortress, and the [robot](THE-ROBOT.html) |

And then again from the first, harder. **There is no ending**: after round 99 comes 1.

## The controls

| | |
|---|---|
| Up | climb |
| Down | dive |
| Left, right | sideways, diagonally |
| Space, GRAPH or button | shoot |
| STOP | pause |

**The ship is clumsy on purpose.** If you push one way for a good while, when you change it goes on for a few steps the way it was going.

## The fuel

![blowing up tanks](imagenes/juego_depositos.gif)

*You refuel by blowing up tanks.*

![the fuel](imagenes/anima_combustible.gif)

Over the fortress one point goes every six seconds, and in space every four. There are 16. Each tank gives two.

![out of fuel](imagenes/juego_sin_combustible.gif)

*When it runs out, the ship can no longer climb, and falls.*

## The points

| | |
|---|---|
| Tank or cannon | 150 |
| Fighter, saucer, missile or rocket | 200 |
| Satellite | 1,000 |
| Robot | 1,000 |

At **20,000 points** you get a ship, just once.

![the extra ship](imagenes/juego_nave_de_regalo.gif)

## Losing

![losing a ship](imagenes/juego_nave_perdida.gif)

*In a fortress you go back one section.*

![game over](imagenes/juego_game_over.gif)

## What changes with the rounds

- **Enemies shoot more.** In round 1, five times out of every sixteen they could; from the 7th on, always.
- The fuel lasts less.
- The robot moves faster.
- From the 3rd on, on top of the walls there is **a ray** where there used to be a block.

We played **eight whole rounds without losing a ship**, with the keys alone: 183,950 points in 59 minutes. The moves are chosen by a program of ours, and are in `tools/partida.txt`.
