# Zaxxon - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Zaxxon** (Sega / Pony Canyon, 1985) para MSX, un cartucho de 32 KB.

- **100 %** del binario explicado: 11.331 bytes de código y 21.437 de datos con nombre; ni un byte sin asignar.
- **50,3 %** de las instrucciones comentadas, 683 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- Las cuatro fortalezas enteras, con todo lo que hay en ellas: [LAS FORTALEZAS](docs/es/LAS-FORTALEZAS.md). Cómo se hace una vista en diagonal en un MSX: [LA PERSPECTIVA](docs/es/LA-PERSPECTIVA.md).
- Las dos maneras de matar al robot: [EL ROBOT](docs/es/EL-ROBOT.md). Los tejados que se rompen y otros hallazgos: [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md).
- Cada imagen y cada sonido sale de leer la ROM o de ejecutarla en un MSX emulado por nosotros.

La web: <https://antxiko.github.io/Zaxxon-disassembly/es/>
(en inglés: <https://antxiko.github.io/Zaxxon-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `zaxxon.rom` (sha1 `d88f33ee...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
