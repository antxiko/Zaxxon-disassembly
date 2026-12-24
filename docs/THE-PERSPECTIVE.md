# The perspective

An MSX cannot tilt a drawing or scroll the screen diagonally. Zaxxon manages it with a very simple trick.

## Straight strips, laid like stairs

In the cartridge, the ground is **straight**:

![as it is in the ROM](imagenes/trozo_7_como_en_la_rom.png)

*A section just as it comes in the cartridge: 22 strips, one below another. The wall looks crooked.*

When it is painted, each strip goes **one row down and two squares to the left** of the one before (`DATA_sitios`, 0x5145):

![where each strip falls](imagenes/las_22_tiras.png)

![the same section](imagenes/trozo_7.png)

*And the same section now shows diagonally, with the wall straight.*

## The ground does not move

**There is no scrolling.** At each step all 22 strips are painted again, starting one further on (`pinta_terreno`, 0x504D). The ground jumps 16 pixels to the left and 8 down, about three times every two seconds.

It is not so noticeable because the ship, the shots and the enemies do move smoothly: they are sprites.

## High or far

Climbing moves the ship up the screen. So does moving away. **Without the shadow or the ruler there is no telling them apart**, and the game lives off that.

![the ruler](imagenes/anima_regla_de_altura.gif)

*The ruler does not move: its drawings change colour, line by line.*

## The game looks at the screen

The walls, the tanks, the cannons and the silos **are not objects**: they are part of the drawing of the ground. To know whether you have crashed, or what you have hit, the program **reads from the screen** what is underneath and looks it up in a list.

That is why, when you destroy something, it draws a crater on top, and has to paint it again at every step.

## The tunnel

![the tunnel](imagenes/anima_tunel.gif)

*The walls are marks that stay still. What runs is the gap between them.*
