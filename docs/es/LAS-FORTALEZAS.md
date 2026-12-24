# Las fortalezas

Pinchando se ven a tamaño real. Los recuadros marcan los **depósitos** (amarillo), los **cañones** (magenta los que tiran de frente, verde los que tiran de lado) y los **silos** (blanco). Los nombres los ponemos nosotros.

## La primera

[![la primera](../imagenes/fortaleza_1_peq.png)](../imagenes/fortaleza_1.png)

[![marcada](../imagenes/fortaleza_1_marcada_peq.png)](../imagenes/fortaleza_1_marcada.png)

![jugada entera](../imagenes/juego_fortaleza_1.gif)

*Jugada, entera.*

## La segunda

[![la segunda](../imagenes/fortaleza_2_peq.png)](../imagenes/fortaleza_2.png)

[![marcada](../imagenes/fortaleza_2_marcada_peq.png)](../imagenes/fortaleza_2_marcada.png)

## La tercera

[![la tercera](../imagenes/fortaleza_3_peq.png)](../imagenes/fortaleza_3.png)

[![marcada](../imagenes/fortaleza_3_marcada_peq.png)](../imagenes/fortaleza_3_marcada.png)

![la puerta](../imagenes/juego_puerta_roja.gif)

*Acaba en un edificio rojo. Hay que entrar por la puerta (`edificio_rojo`, 0x6803).*

## La cuarta

[![la cuarta](../imagenes/fortaleza_4_peq.png)](../imagenes/fortaleza_4.png)

[![marcada](../imagenes/fortaleza_4_marcada_peq.png)](../imagenes/fortaleza_4_marcada.png)

*Al fondo espera el robot.*

## Lo que hay en ellas

![los objetos](../imagenes/objetos.png)

![el cañón de frente](../imagenes/juego_canon_de_frente.gif)

*El cañón de frente dispara a ras de suelo.*

![el cañón de lado](../imagenes/juego_canon_de_lado.gif)

*El de lado, solo si estás hacia donde apunta.*

![los cohetes](../imagenes/juego_cohetes.gif)

*Del silo sale un cohete cuando te acercas. Antes, el polvo. El silo no se puede romper; el cohete, sí.*

![el misil](../imagenes/juego_misil.gif)

**El misil es un castigo por volar alto** (`misil_cuenta`, 0x571C). Si pasas unos cuatro segundos arriba, sale y te persigue. Aguanta siete disparos. Volando bajo no sale nunca.

![los rayos](../imagenes/juego_rayos_que_cruzan.gif)

*Dos rayos cruzan este muro. Disparar no sirve.*

![el muro de entrada](../imagenes/juego_muro_con_bloque.gif)

![desde la ronda 3](../imagenes/juego_ronda_3_rayo_fijo.gif)

*El muro de entrada, en la ronda 1 y en la 3.*

## Los ocho trozos

Las cuatro fortalezas están hechas con **ocho trozos** que se repiten en distinto orden:

| Fortaleza | Trozos |
|---|---|
| 1 | 7, 2, 3, 4, 8 |
| 2 | 7, 2, 5, 3, 8 |
| 3 | 7, 2, 4, 5, 3, 1 |
| 4 | 7, 5, 4, 6 |

![trozo 1](../imagenes/trozo_1.png)

![trozo 2](../imagenes/trozo_2.png)

![trozo 3](../imagenes/trozo_3.png)

![trozo 4](../imagenes/trozo_4.png)

![trozo 5](../imagenes/trozo_5.png)

![trozo 6](../imagenes/trozo_6.png)

![trozo 7](../imagenes/trozo_7.png)

![trozo 8](../imagenes/trozo_8.png)

*Del 1 al 8.*
