# El robot

![el robot](../imagenes/robot.png)

*Sin el misil y con él. Aquí está entero: en el juego se ven menos trozos a la vez, porque el MSX no pinta más de cuatro sprites por línea.*

Espera al final de la última fortaleza. Avanza dieciséis pasos, **lanza el misil** y se va.

## Se le mata de dos maneras

![por el misil](../imagenes/juego_robot_muere_por_el_misil.gif)

**Quince disparos al misil**, mientras todavía lo lleva encima (`misil_del_robot`, 0x656F). Son 200 puntos más.

![por el hueco](../imagenes/juego_robot_muere_por_el_brazo.gif)

**Veintidós disparos al hueco redondo** del centro.

Los disparos, además, lo empujan.

## Y si no lo matas

![se va](../imagenes/juego_robot_se_va.gif)

**No pasa nada.** Se marcha, suena la misma música y empieza la ronda siguiente, sin los 1.000 puntos (`robot_fuera`, 0x60C1).

## Por qué cuesta tanto

Al robot **solo le cuenta el primero de tus cuatro disparos**. Si le da otro, casi nunca se entera. En nuestras partidas, 91 disparos al hueco contaron y 53 no. Es un fallo: el juego mira siempre el estado del primero, aunque haya acertado otro.
