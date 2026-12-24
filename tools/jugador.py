#!/usr/bin/env python3
"""Un buscador que juega a Zaxxon: prueba ramas en una copia de la maquina y se queda con la que mejor acaba. Lo que guarda son solo teclas: una
decision cada OCHO cuadros. La partida se repite despues desde el encendido, sin tocar la memoria (repite).

Uso: jugador.py <salida.txt> <semilla> <rondas> [partida_de_antes.txt cuantas_decisiones]
"""
import os
import random
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
from maquina import FIN_INT, Maquina  # noqa: E402

PASO = 8
LADOS = {".": (), "u": ("arriba",), "d": ("abajo",), "l": ("izquierda",), "r": ("derecha",)}
MANDOS = [a + b for a in ".udlr" for b in ".*"]


def aprieta(m, q):
    m.pulsa(*LADOS[q[0]], *(("espacio",) if q[1] == "*" else ()))


def paso(m, q):
    """Una decision. Vuelve en el `ret` de la interrupcion."""
    aprieta(m, q)
    m.vueltas(PASO)


def muerta(r):
    return r[0xE03A] or r[0xE000] & 0x84


def vale(m, r, p0, objetivo):
    v = m.puntos() - p0
    c = r[0xE176]
    v += 100 * c - (500 * (10 - c) if c < 10 else 0)
    if r[0xE008] & 0x80:
        v += 120 * r[0xE179] + 40 * r[0xE178] + (3000 if r[0xE0AA] == 0x17 else 0)
    return v


def al_azar(rnd, r):
    """Una tira de decisiones con cierta constancia."""
    o = []
    while len(o) < 9:
        a = rnd.choice("..uuddllrr")
        n = rnd.choice((1, 2, 2, 3, 4, 6))
        d = rnd.random() < .85
        o += [a + ("*." if d and i % 2 == 0 else "..")[0] for i in range(n)]
    return o[:9]


def juega(m, rondas, semilla, n=26, ruta=None, antes=()):
    rnd = random.Random(semilla)
    for q in antes:
        paso(m, q)
    hist = [(m.guarda(), list(antes), 0)]
    atasco = 0
    while True:
        s, _, _ = hist[-1]
        m.recupera(s)
        r = m.mem
        if r[0xE007] > rondas:
            break
        p0, mejor = m.puntos(), None
        for k in range(int(n * (1 + min(atasco, 6)))):
            m.recupera(s)
            t, vivo = al_azar(rnd, r), 0
            for q in t:
                paso(m, q)
                if muerta(r):
                    break
                vivo += 1
            v = vivo * 1000 + (vale(m, r, p0, 0) if vivo == len(t) else -5000)
            if mejor is None or v > mejor[0]:
                mejor = (v, t, vivo)
        if mejor[2] < len(mejor[1]) and mejor[2] < 7:
            atasco += 1
            for _ in range(min(len(hist) - 1, int(2 + 3 * atasco))):
                hist.pop()
            if atasco > 60:
                return None
            continue
        m.recupera(s)
        t = mejor[1][:4]
        for q in t:
            paso(m, q)
        hist.append((m.guarda(), t, m.puntos()))
        if len(hist) > 400:                                            # suelta memoria: los de muy atras, sin estado
            hist[-400] = (None, hist[-400][1], hist[-400][2])
        atasco = max(0, atasco - 0.34)
        if len(hist) % 25 == 0:
            print(len(hist), "ronda", r[0xE007], "fase %02X" % r[0xE00C], "trozo", r[0xE143], "puntos", m.puntos(), "comb", r[0xE176], "naves", r[0xE00B], "atasco %.1f" % atasco, flush=True)
            if ruta:
                escribe(ruta, hist)
    if ruta:
        escribe(ruta, hist)
    return [q for _, t, _ in hist for q in t]


def escribe(ruta, hist):
    t = [q for _, u, _ in hist for q in u]
    with open(ruta, "w", encoding="utf-8", newline="\n") as f:
        f.write("# Zaxxon: una decision cada %d cuadros desde el primer bucle de la partida. Lado (. u d l r) y disparo (*)\n" % PASO)
        for i in range(0, len(t), 40):
            f.write(" ".join(t[i:i + 40]) + "\n")


def lee(ruta):
    with open(ruta, encoding="utf-8") as f:
        return [q for l in f if not l.startswith("#") for q in l.split()]


if __name__ == "__main__":
    m = Maquina()
    m.enciende()
    m.empieza()
    juega(m, int(sys.argv[3]), int(sys.argv[2]), ruta=sys.argv[1], antes=lee(sys.argv[4])[:int(sys.argv[5])] if len(sys.argv) > 5 else ())
