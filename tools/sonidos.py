#!/usr/bin/env python3
"""Las musicas y los ruidos, sacados ejecutando el motor del cartucho: la peticion en 0xE7B0 y luego la rutina de cada cuadro (0xA769), sesenta veces
por segundo. Lo que escribe en el PSG va a tools/psg_sintesis.py.

Uso: sonidos.py <carpeta_mp3>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402
from bios import Msx  # noqa: E402

PIEZAS = [("musica_fortaleza", 0x81), ("musica_game_start", 0x8A), ("musica_ronda", 0x8F), ("motor_espacio", 0x88), ("alarma_combustible", 0x89), ("fx_disparo", 0x84),
          ("fx_disparo_enemigo", 0x8C), ("fx_explosion", 0x86), ("fx_nave_estalla", 0x85), ("fx_robot", 0x87), ("fx_rayos", 0x8D), ("fx_misil", 0x8E),
          ("fx_enemigo_a_tiro", 0x8B), ("fx_83_que_nadie_pide", 0x83), ("resto_barrido", 0xB673)]
# la melodia de 81 da la vuelta en 372 cuadros y las otras dos voces en 384: se van separando y no vuelven a juntarse hasta 32 vueltas despues
CORTE = {"musica_fortaleza": (5400, 480), "fx_robot": (300, 60)}
VOCES = [0xE7B5 + 32 * i for i in range(7)]


class Motor(Msx):
    def __init__(self):
        super().__init__(F.ROM, 0x4000)
        self.escr = []
        self.mem[0xE7A0:0xE7AF] = F.B(0x4135, 15)
        self.llama(0xAD9A)

    def _bios(self):
        if self.pc == 0x0093:
            self.escr.append((self.a & 15, self.e))
        super()._bios()

    def pide(self, n):
        if n < 0x100:
            self.mem[0xE7B0] = n
        else:                                                          # una pieza que no esta en la tabla: como el sonido 84, con otra cabecera
            self.escr = []
            self.mem[0xE7B0] = 0x80
            self.h, self.l, self.d, self.e = n >> 8, n & 255, 0xE7, 0xB5
            self.llama(0xA9EB)

    def cuadro(self, altura=0):
        self.escr = []
        self.mem[0xE198] = altura
        self.llama(0xA769)
        return self.escr

    def suena(self):
        return any(self.mem[v] & 0x80 for v in VOCES)


CALLA = [(8, 0), (9, 0), (10, 0)]


def captura(n):
    """(cuadros, cuadro al que vuelve o None)."""
    m = Motor()
    m.pide(n)
    out, vistos = [], {}
    if n == 0x88:                                                      # el tono sale de la altura: de arriba abajo y vuelta, un punto cada tres cuadros
        for h in list(range(49)) + list(range(47, 0, -1)):
            out += [list(m.cuadro(h)) for _ in range(3)]
        return out, None
    while True:
        out.append(list(m.cuadro()))
        if not m.suena():
            return out + [CALLA], None
        e = bytes(m.mem[0xE7A0:0xE8A0])
        if e in vistos:
            return out, vistos[e]
        vistos[e] = len(out)
        assert len(out) < 30000, hex(n)


def mp3s(carpeta):
    import psg_sintesis as ps
    os.makedirs(carpeta, exist_ok=True)
    for n, d in PIEZAS:
        c, vuelta = captura(d)
        assert not ps.sonido_mudo(c), n
        print("%-24s %02X %5d cuadros, %5.1f s%s" % (n, d, len(c), len(c) / 60,
              "" if vuelta is None else ", vuelve al %d (%.1f s de bucle)" % (vuelta, (len(c) - vuelta) / 60)), flush=True)
        if n in CORTE:                                                 # no acaban: se cortan ahi, con ocho o dos segundos de fundido
            c, k = c[:CORTE[n][0]], CORTE[n][1]
        else:
            c, k = ps.desarrolla(c, vuelta)
        ps.a_mp3(ps.sintetiza(c + [[]] * (0 if k else 12), 60, {7: 0xB8}), os.path.join(carpeta, n + ".mp3"), k)


if __name__ == "__main__":
    mp3s(sys.argv[1] if len(sys.argv) > 1 else "work/web")
