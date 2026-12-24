# El juego

![empieza la partida](../imagenes/juego_empieza.gif)

La nave vuela en diagonal y tiene **altura**. La sombra y la regla de la izquierda dicen lo alto que vas: H, arriba; L, abajo.

## Una ronda, siete fases

| | |
|---|---|
| 1 | una [fortaleza](LAS-FORTALEZAS.html) |
| 2 | el [espacio](EL-ESPACIO.html), con cazas |
| 3 | otra fortaleza |
| 4 | el espacio, con platillos |
| 5 | otra fortaleza, que acaba en una puerta |
| 6 | el túnel, con cazas |
| 7 | la última fortaleza, y el [robot](EL-ROBOT.html) |

Y otra vez desde la primera, más difícil. **No hay final**: después de la ronda 99 viene la 1.

## Los controles

| | |
|---|---|
| Arriba | subir |
| Abajo | bajar |
| Izquierda, derecha | a los lados, en diagonal |
| Espacio, GRAPH o botón | disparar |
| STOP | pausa |

**La nave es torpe a propósito.** Si empujas un buen rato hacia un lado, al cambiar sigue unos pasos por donde iba.

## El combustible

![volar depósitos](../imagenes/juego_depositos.gif)

*Se repone volando depósitos.*

![el combustible](../imagenes/anima_combustible.gif)

Sobre la fortaleza se gasta un punto cada seis segundos, y en el espacio cada cuatro. Hay 16. Cada depósito da dos.

![sin combustible](../imagenes/juego_sin_combustible.gif)

*Al acabarse, la nave deja de subir y cae.*

## Los puntos

| | |
|---|---|
| Depósito o cañón | 150 |
| Caza, platillo, misil o cohete | 200 |
| Satélite | 1.000 |
| Robot | 1.000 |

A los **20.000 puntos** te dan una nave, una sola vez.

![la nave de regalo](../imagenes/juego_nave_de_regalo.gif)

## Perder

![perder una nave](../imagenes/juego_nave_perdida.gif)

*En una fortaleza se vuelve un trozo atrás.*

![fin de la partida](../imagenes/juego_game_over.gif)

## Lo que cambia con las rondas

- **Los enemigos disparan más.** En la ronda 1, cinco veces de cada dieciséis que pueden; desde la 7, siempre.
- El combustible dura menos.
- El robot se mueve más deprisa.
- Desde la 3, encima de los muros hay **un rayo** donde antes había un bloque.

Hemos jugado **ocho rondas enteras sin perder una nave**, solo con las teclas: 183.950 puntos en 59 minutos. Las jugadas las elige un programa nuestro, y están en `tools/partida.txt`.
