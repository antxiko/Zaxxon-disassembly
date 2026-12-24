# Secretos y fallos

**No hay claves ni trucos.** El juego solo mira las flechas, la barra, GRAPH, STOP y el mando. Pero hay unas cuantas cosas que no se cuentan.

## Al robot no le cuentan todos los disparos

Solo el primero de los cuatro. Y si no lo matas, pasas de ronda igual. Está en [el robot](EL-ROBOT.html).

## Vuela bajo

El misil que persigue **solo sale si pasas unos cuatro segundos en lo alto**. En la parte baja de la regla no aparece.

## Los tejados se rompen

![los tejados](../imagenes/fallo_tejados.png)

*Arriba, como deben ser; debajo, como quedan.*

Al empezar cada fase, el juego borra los diez cráteres que caben en la pantalla, **también los que no se han usado** (`borra_crateres`, 0x4A44). Esos no tienen sitio apuntado, y lo que borra es la punta de los tejados. Desde la tercera fase, o desde la primera nave perdida, les faltan dos líneas.

## La mancha

![la mancha](../imagenes/fallo_mancha_de_la_regla.png)

*Arriba, bien; debajo, con dos rayas blancas en el suelo.*

La regla de la altura mira lo alto que vas dos veces. Si la nave sube **justo en medio**, pinta una línea de más, y cae en un dibujo del suelo. En ocho rondas nos pasó una vez.

## La prisa que no llega

En las rondas 10 a 15, el suelo **tenía que ir más rápido**. El programa lo cambia, pero al preparar la fase lo vuelve a dejar como estaba. Lo comprobamos poniendo la ronda a mano.

## Los bloques de adorno

![el bloque](../imagenes/juego_bloque_en_el_hueco.gif)

En las rondas 1 y 2 hay bloques sobre los muros. Según el programa, **no se choca con ellos**: nadie los mira. En la partida la nave pasa por encima de uno y no le ocurre nada.

## Los restos

- **Dos sonidos** que no se oyen: están en [el sonido](EL-SONIDO.html).
- Una rutina para encender la pantalla y otra para volver al primer trozo, que nadie llama.
- Tres dibujos que nadie usa.
- **«RDH1» no es una clave.** Se ve al mirar los bytes del cartucho, pero son dos letreros seguidos: RD, de ronda, y HI SCORE, escrito con un 1 porque el juego no tiene la letra I.

## La copia estropeada

![terreno estropeado](../imagenes/volcado_jp_casillas.png)

*A la izquierda, el nuestro; a la derecha, el otro.*

Circula otro volcado, el marcado «(JP)», con **trece casillas del suelo cambiadas** por trozos de cañón y de ladrillo. Además, donde decía PUSH SPACE KEY pone SEGAS 1985:

![el título de esa copia](../imagenes/copia_jp_segas.png)

De él salen las siete cintas italianas que hemos mirado, con sus trece casillas: «Zaxy», «Thunder Sky», «Space Harrier 2», «Air Battle» y tres veces «Planetoids». A la mayoría le borraron el título. La última se inventó otro:

![Planetoids](../imagenes/copia_planetoids.png)

*«Paseo espacial por el planeta salvaje: Armor IV».*

## Otras copias

![Sharp y Epcom](../imagenes/copia_sharp_epcom.png)

*La de Sharp y Epcom, sin las líneas de Sega.*

![traducida](../imagenes/copia_traduccion_wave.png)

*Una traducción al castellano.*

El Zaxxon europeo, en cinta, **es otro programa**: no comparten ni una rutina.

*Las copias las hemos comparado byte a byte, sin ejecutarlas. El título de cada una está pintado desde sus datos.*
