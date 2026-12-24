# La perspectiva

Un MSX no sabe inclinar un dibujo ni desplazar la pantalla en diagonal. Zaxxon lo consigue con un truco muy sencillo.

## Tiras rectas, colocadas en escalera

En el cartucho, el suelo está **recto**:

![como está en la ROM](../imagenes/trozo_7_como_en_la_rom.png)

*Un trozo tal como viene en el cartucho: 22 tiras, una debajo de otra. El muro parece torcido.*

Al pintarlo, cada tira va **una fila más abajo y dos casillas más a la izquierda** que la anterior (`DATA_sitios`, 0x5145):

![dónde cae cada tira](../imagenes/las_22_tiras.png)

![el mismo trozo](../imagenes/trozo_7.png)

*Y el mismo trozo ya se ve en diagonal, con el muro derecho.*

## El suelo no se mueve

**No hay desplazamiento.** En cada paso se vuelven a pintar las 22 tiras enteras, empezando una más adelante (`pinta_terreno`, 0x504D). El suelo da un salto de 16 puntos a la izquierda y 8 hacia abajo, unas tres veces cada dos segundos.

No se nota tanto porque la nave, los disparos y los enemigos sí van suaves: son sprites.

## Alto o lejos

Subir mueve la nave hacia arriba en la pantalla. Alejarse, también. **Sin la sombra o la regla no hay manera de distinguirlo**, y de eso vive el juego.

![la regla](../imagenes/anima_regla_de_altura.gif)

*La regla no se mueve: cambian de color sus dibujos, línea a línea.*

## El juego mira la pantalla

Los muros, los depósitos, los cañones y los silos **no son objetos**: son parte del dibujo del suelo. Para saber si has chocado, o a qué le has dado, el programa **lee de la pantalla** lo que hay debajo y lo busca en una lista.

Por eso, cuando destruyes algo, dibuja encima un cráter, y tiene que volver a pintarlo en cada paso.

## El túnel

![el túnel](../imagenes/anima_tunel.gif)

*Las paredes son marcas quietas. Lo que corre es el hueco entre ellas.*
