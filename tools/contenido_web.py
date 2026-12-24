#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Zaxxon'
EDITOR = 'Sega'
ANIO = 1985
REPOSITORIO = 'https://github.com/antxiko/Zaxxon-disassembly'
SHA1 = 'd88f33ee40839f87cdce6cc4820e1dd192a01776'
TAM = 32768
CODIGO = 11331
DATOS = 21437
RUTINAS = 683
INSTRUCCIONES = 5327
COMENTARIOS = 2677


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Zaxxon</em> es un juego de Sega de 1985 para MSX. Todos los derechos sobre el juego siguen siendo de sus titulares. '
       'Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se distribuye.',
 'en': '<em>Zaxxon</em> is a 1985 Sega game for the MSX. All rights in the game remain with their holders. This is preservation, '
       'study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Zaxxon - desensamblado comentado',
        'claim': 'La nave que vuela en diagonal sobre las fortalezas, la versi&oacute;n japonesa para MSX. Aqu&iacute; '
                 'est&aacute;n <b>las cuatro fortalezas enteras</b> y c&oacute;mo se hace esa perspectiva: <b>el suelo no se '
                 'mueve, se vuelve a pintar</b>. Y sus secretos: <b>las dos maneras de matar al robot</b>, los disparos que '
                 '<b>no cuentan</b> y los tejados que se rompen solos.',
        'ficha': ['Sega - <b>(c) 1981, 1985</b>',
                  'editado por <b>Pony Canyon</b>',
                  '<b>32 KB</b>',
                  '<b>MSX</b>',
                  'Volcado <b>d88f33ee...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro. Lo jugado, solo con las teclas.'},
 'en': {'titulo': 'Zaxxon - commented disassembly',
        'claim': 'The ship that flies diagonally over the fortresses, the Japanese version for the MSX. Here are <b>the four '
                 'fortresses whole</b> and how that perspective is made: <b>the ground does not move, it is painted again</b>. '
                 'And its secrets: <b>the two ways to kill the robot</b>, the shots that <b>do not count</b> and the roofs that '
                 'break by themselves.',
        'ficha': ['Sega - <b>(c) 1981, 1985</b>',
                  'published by <b>Pony Canyon</b>',
                  '<b>32 KB</b>',
                  '<b>MSX</b>',
                  'Dump <b>d88f33ee...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on an emulator of ours. What is played is played with the keys alone.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'the seven stages, the controls, the fuel and the points',
   'las siete fases, los controles, el combustible y los puntos'),
  ('THE-FORTRESSES.html',
   'LAS-FORTALEZAS.html',
   'The fortresses',
   'Las fortalezas',
   'the four of them whole, and what shoots at you',
   'las cuatro enteras, y qu&eacute; te dispara'),
  ('SPACE.html',
   'EL-ESPACIO.html',
   'Space and the tunnel',
   'El espacio y el t&uacute;nel',
   'the fighters, the saucers, the satellite and the tunnel',
   'los cazas, los platillos, el sat&eacute;lite y el t&uacute;nel'),
  ('THE-ROBOT.html',
   'EL-ROBOT.html',
   'The robot',
   'El robot',
   'the two ways to kill it, and what happens if you do not',
   'las dos maneras de matarlo, y qu&eacute; pasa si no'),
  ('THE-PICTURES.html',
   'LOS-DIBUJOS.html',
   'The pictures',
   'Los dibujos',
   'the screens, the ship and the sprites',
   'las pantallas, la nave y los sprites'),
  ('THE-SOUND.html',
   'EL-SONIDO.html',
   'The sound',
   'El sonido',
   'the music and the effects, in MP3',
   'la m&uacute;sica y los efectos, en MP3'),
  ('THE-TEXTS.html', 'LOS-TEXTOS.html', 'The texts', 'Los textos', 'all of them, translated', 'todos, traducidos')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'the shots that do not count, the broken roofs, the leftovers and the other copies',
   'los disparos que no cuentan, los tejados rotos, los restos y las otras copias')],
 [('THE-PERSPECTIVE.html',
   'LA-PERSPECTIVA.html',
   'The perspective',
   'La perspectiva',
   'how the diagonal view is made on an MSX',
   'c&oacute;mo se hace la vista en diagonal en un MSX'),
  ('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'rebuilding the ROM, the figures and the memory',
   'rehacer la ROM, las cifras y la memoria')]]

VIEJAS = {}

LOGOTIPO = 'pantalla_titulo.png'
