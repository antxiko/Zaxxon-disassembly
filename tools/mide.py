#!/usr/bin/env python3
"""Lo que se mide ejecutando el cartucho con las partidas guardadas: que se ejecuta y que se lee, premios, disparos del enemigo por ronda y las dos
rarezas del robot y de la ronda 10. Deja work/medidas.json.   Uso: mide.py
"""
import collections
import json
import os
import re
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
import jugador as J  # noqa: E402
from maquina import BUCLE, Maquina  # noqa: E402

PARTIDAS = ("partida", "robot_brazo", "robot_se_va", "sin_combustible")


def instrucciones():
    o = set()
    with open(os.path.join(RAIZ, "src", "zaxxon.asm"), encoding="utf-8") as f:
        for l_ in f:
            m = re.match(r"^\t(?!def[bw])\S.*;([0-9a-f]{4})", l_)
            if m:
                o.add(int(m.group(1), 16))
    return o


def tramos(s):
    o = []
    for a in sorted(s):
        if o and a - o[-1][1] <= 4:
            o[-1][1] = a
        else:
            o.append([a, a])
    return ["%04X-%04X" % tuple(x) for x in o]


def sin_mandos(m):
    """El titulo, la demostracion entera, otra vez el titulo, una partida sin tocar nada, STOP y GAME OVER."""
    m.enciende()
    assert m.hasta(0x473A) and m.hasta(0x408D)
    m.hasta(0x4488)
    m.empieza()
    m.pulsa("stop")
    m.cuadros(20)
    m.pulsa()
    m.cuadros(60)
    m.pulsa("stop")
    m.cuadros(20)
    m.pulsa()
    assert m.hasta(0x49DA, tope=40000) and m.hasta(0x4488)


def juega(m, sec, donde=None):
    """Repite una partida; en `donde`, {direccion: funcion} que se llama al ir a ejecutarla."""
    m.enciende()
    m.empieza()
    for d in donde or {}:
        m._para[d] = 1
    m._para[0x4360] = 1
    for q in sec:
        J.aprieta(m, q)
        n = J.PASO
        while n:
            m.d.corre(4)
            p = m._parado.value
            if p == 0x4360:
                n -= 1
            elif p >= 0:
                donde[p]()
    m._para[0x4360] = 0
    for d in donde or {}:
        m._para[d] = 0


def todo():
    m, r, res = Maquina(), None, {}
    r = m.mem
    visto, leido = set(), set()

    def suma():
        visto.update(a for a in range(0x4000, 0xC000) if m.visto[a])
        leido.update(a for a in range(0x4000, 0xC000) if m.leido[a])

    sin_mandos(m)
    suma()
    res["record_despues"] = m.puntos()
    premios, tira = collections.Counter(), collections.defaultdict(lambda: [0, 0])
    golpes = collections.Counter()
    for n in PARTIDAS:
        sec = J.lee(os.path.join(AQUI, n + ".txt"))
        t = {}

        def premio():
            premios[{0: 150, 1: 1000, 2: 200}[m.z.c]] += 1

        def si():
            tira[r[0xE007]][0] += 1

        def no():
            tira[r[0xE007]][1] += 1

        def golpe():                                                   # 0x6493: un disparo ha dado en un trozo del robot
            primero = m.z.iy == 0xE060 or r[0xE06A] != 0
            golpes["%s, %s" % ("hueco del brazo" if r[m.z.ix + 2] == 0xCC else "otro trozo", "primer disparo" if primero else "otro disparo")] += 1

        def cuenta():
            golpes["cuentan (0x6502)"] += 1

        juega(m, sec, {0x6B80: premio, 0x6B3D: si, 0x6B44: no, 0x6B4B: no, 0x6B52: no, 0x6493: golpe, 0x6502: cuenta} if n != "robot_se_va" else {})
        suma()
        t = {"decisiones": len(sec), "cuadros": m.cuadro, "puntos": m.puntos(), "ronda": r[0xE007], "naves": r[0xE00B]}
        res[n] = t
        print(n, t, flush=True)
    res["premios"] = dict(premios)
    res["disparan"] = {k: "%d de %d" % (a, a + b) for k, (a, b) in sorted(tira.items())}
    res["golpes_robot"] = dict(golpes)
    ins = instrucciones()
    res["instrucciones"] = [len(ins & visto), len(ins)]
    res["sin_ejecutar"] = tramos(ins - visto)
    res["sin_leer"] = [x for x in tramos({a for a in range(0x4000, 0xB792) if a not in leido})]
    # la ronda 10: esto SI toca la memoria (el numero de ronda), en el robot de la primera
    sec = J.lee(os.path.join(AQUI, "robot_se_va.txt"))
    juega(m, sec[:3300])
    r[0xE007] = 9
    ritmo = {}
    for q in sec[3300:]:
        J.paso(m, q)
        if r[0xE007] == 10:
            break
    assert r[0xE007] == 10
    s = m.guarda()
    ritmo["al volver de 0x6B54"] = None
    m.recupera(s)
    ritmo["ronda 10, en marcha"] = r[0xE134]
    m2 = [q for q in sec[3300:]]
    juega(m, sec[:3300])
    r[0xE007] = 9
    m._para[0x6B79] = 1
    for q in m2:
        J.aprieta(m, q)
        m.d.corre(8)
        if m._parado.value == 0x6B79:
            break
    m._para[0x6B79] = 0
    ritmo["al volver de 0x6B54"] = r[0xE134]
    res["ritmo_ronda_10"] = ritmo
    with open(os.path.join(RAIZ, "work", "medidas.json"), "w", encoding="utf-8") as f:
        json.dump(res, f, indent=1, ensure_ascii=False)
    return res


if __name__ == "__main__":
    print(json.dumps(todo(), indent=1, ensure_ascii=False))
