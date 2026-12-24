#!/usr/bin/env python3
"""Los GIF jugados. El cartucho corre desde el encendido con las teclas de tools/*.txt; cada vuelta la pinta tools/camara.py desde la ROM y la compara
con la VRAM de la maquina. No se toca la memoria.   Uso: escenas.py <carpeta> [partida|cortas|sueltas]
"""
import json
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
import jugador as J  # noqa: E402
from camara import Camara, gif  # noqa: E402
from maquina import BUCLE, Maquina  # noqa: E402

# (nombre, primera decision, ultima) de la partida larga. Cada decision son ocho cuadros
PARTIDA = [("juego_empieza", -1, 90), ("juego_muro_con_bloque", 88, 160), ("juego_fortaleza_1", 88, 735), ("juego_misil", 246, 275), ("juego_cazas", 735, 910),
           ("juego_rayos_que_cruzan", 1195, 1275), ("juego_platillos", 1624, 1838), ("juego_puerta_roja", 2500, 2600), ("juego_tunel", 2593, 2716),
           ("juego_robot_muere_por_el_misil", 3147, 3310), ("juego_nave_de_regalo", 2650, 2675)]
CORTAS = [("juego_robot_muere_por_el_brazo", "robot_brazo", 3147, None), ("juego_robot_se_va", "robot_se_va", 3147, None), ("juego_sin_combustible", "sin_combustible", 655, None)]


class Rodaje:
    """Una maquina con camara, desde el encendido hasta el primer bucle de la partida, y luego decisiones."""

    def __init__(self, graba=False, cada=1):
        self.m = Maquina()
        assert self.m.hasta(0x4010) is not None
        self.c = Camara(self.m, cada, graba)
        self.i = -1

    def empieza(self):
        self.c.corre(0x4488)
        self.m.pulsa("espacio")
        self.c.corre(0x449F)
        self.m.pulsa()
        self.c.corre(BUCLE)
        self.i = 0

    def decide(self, q):
        J.aprieta(self.m, q)
        self.c.corre(vueltas=J.PASO)
        self.i += 1

    def toma(self):
        t, self.c.t = self.c.t, []
        return t


def informe(c, n, res):
    res[n] = [c.vistas, c.distintos]
    print("%-32s %6d imagenes cotejadas, %d puntos distintos" % (n, c.vistas, c.distintos), flush=True)
    with open(os.path.join(RAIZ, "work", "cotejo.json"), "w", encoding="utf-8") as f:
        json.dump(res, f, indent=1)


def recorta(d, sec, tomas, car, tope=None):
    """Una pasada por las decisiones, guardando las ventanas."""
    guardadas = {n: [] for n, _, _ in tomas}
    d.c.graba = True
    if any(a < 0 for _, a, _ in tomas):
        d.empieza()
        t = d.toma()
        for n, a, _ in tomas:
            if a < 0:
                guardadas[n] += t[-200:]
    else:
        d.c.graba = False
        d.empieza()
        d.c.t = []
    for i, q in enumerate(sec[:tope]):
        d.c.graba = any(a <= i < b for _, a, b in tomas)
        d.decide(q)
        t = d.toma()
        for n, a, b in tomas:
            if a <= i < b:
                guardadas[n] += t
            if i == b - 1:
                x = gif(guardadas.pop(n), os.path.join(car, n + ".gif"), pausa=60)
                print("  %-32s %d imagenes, %.1f s" % ((n,) + x), flush=True)


def partida(car, res):
    sec = J.lee(os.path.join(AQUI, "partida.txt"))
    d = Rodaje()
    vent = PARTIDA + [tuple(v) for v in json.load(open(os.path.join(AQUI, "ventanas.json"), encoding="utf-8"))]
    recorta(d, sec, vent, car)
    informe(d.c, "partida", res)


def cortas(car, res):
    for n, f, a, b in CORTAS:
        sec = J.lee(os.path.join(AQUI, f + ".txt"))
        d = Rodaje()
        recorta(d, sec, [(n, a, b or len(sec))], car)
        informe(d.c, n, res)


def sueltas(car, res):
    d = Rodaje(True)                                                   # el titulo y la demostracion: nadie toca nada
    d.c.corre(0x473A)
    print("  titulo", gif(d.toma(), os.path.join(car, "juego_titulo.gif")))
    d.c.corre(0x408D)
    print("  demo", gif(d.toma(), os.path.join(car, "juego_demostracion.gif"), pausa=60))
    informe(d.c, "titulo_y_demostracion", res)
    d = Rodaje(True)                                                   # sin tocar los mandos: tres muros y GAME OVER
    d.empieza()
    d.toma()
    d.c.graba = False
    n = 0
    while d.c.corre(0x6963, 0x49E4) == 0x6963:
        n += 1
        d.c.graba = n == 1 or n == 3
        if n == 2:
            print("  muerte", gif(d.toma(), os.path.join(car, "juego_nave_perdida.gif"), pausa=60))
    assert n == 3, n
    d.c.corre(0x408D)
    print("  fin", gif(d.toma(), os.path.join(car, "juego_game_over.gif"), pausa=60))
    informe(d.c, "game_over", res)
    d = Rodaje()                                                       # STOP
    d.empieza()
    sec = J.lee(os.path.join(AQUI, "partida.txt"))
    for i, q in enumerate(sec[:125]):
        d.c.graba = i >= 105
        d.decide(q)
    for k, q in ((3, "stop"), (120, None), (3, "stop"), (1, None)):
        d.m.pulsa(*([q] if q else []))
        d.c.corre(cuadros=k)
    for q in sec[125:145]:
        d.decide(q)
    print("  pausa", gif(d.toma(), os.path.join(car, "juego_pausa.gif"), pausa=30))
    informe(d.c, "pausa", res)


if __name__ == "__main__":
    car = sys.argv[1] if len(sys.argv) > 1 else os.path.join(RAIZ, "work", "web")
    ruta = os.path.join(RAIZ, "work", "cotejo.json")
    res = json.load(open(ruta, encoding="utf-8")) if os.path.exists(ruta) else {}
    for n, f in (("sueltas", sueltas), ("cortas", cortas), ("partida", partida)):
        if len(sys.argv) < 3 or sys.argv[2] == n:
            f(car, res)
