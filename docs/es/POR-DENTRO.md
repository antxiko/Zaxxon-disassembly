# Por dentro

## Rehacer la ROM

La imagen no se distribuye. Con la tuya en la raíz como `zaxxon.rom` (32.768 bytes, sha1 `d88f33ee40839f87cdce6cc4820e1dd192a01776`):

    make comprueba    # el sha256 del volcado
    make              # el listado, el reensamblado byte a byte y las comprobaciones
    make test         # las pruebas (las del juego necesitan gcc y una BIOS de MSX)
    make web          # las páginas, con Jekyll

## Las cifras

| | |
|---|---|
| bytes | 32.768 |
| de ellos, código | 11.331 |
| y datos, con nombre | 21.437 |
| bytes sin identificar | 0 |
| instrucciones | 5.327 |
| instrucciones comentadas | 2.677 (50,3 %) |
| rutinas y etiquetas | 683 |

## Las comprobaciones

**434.530 pantallas** pintadas desde la ROM y comparadas con el cartucho ejecutado: 0 puntos distintos. Ahí están las ocho rondas enteras.

El ritmo está medido en nuestro emulador, no en un MSX.

## Los parientes

El motor de sonido es de la casa. Tiene trozos iguales en otros juegos de Sega: el que más, Champion Boxing, con 468 bytes de 1.549, y después G.P. World, con 422. El resto del programa no se parece a ninguno que hayamos mirado.

## La memoria

| Zona | Qué hay |
|---|---|
| 0xE000 | el estado de la partida |
| 0xE001 | el récord y los puntos |
| 0xE007 | la ronda |
| 0xE00B | las naves |
| 0xE00C | la fase |
| 0xE010 | la nave, los disparos y los enemigos, 16 bytes cada uno |
| 0xE139 | la altura |
| 0xE140 | por dónde va el suelo |
| 0xE150 | los diez cráteres |
| 0xE176 | el combustible |
