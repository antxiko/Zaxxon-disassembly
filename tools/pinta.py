#!/usr/bin/env python3
"""Las pantallas de Zaxxon dibujadas desde la ROM. El juego no se ejecuta aqui: esto transcribe las rutinas que escriben en la VRAM y saca de la
ROM caracteres, colores, tiras del terreno, letreros y sprites. Quien llama da lo que en el cartucho esta en la RAM: puesto en la fase, crateres,
altura, combustible, fichas y puntos.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402

N, SAT = 0x3800, 0x3B00


class Pintor:
    def __init__(self):
        self.v = bytearray(0x4000)
        self.d = 0                                                     # por donde escribe el VDP

    def escribe(self, a, x):
        F.pon(self.v, a, x)
        self.d = a + len(x)

    def recuadro(self, a, x, filas, ancho):
        """0x4220."""
        for i in range(filas):
            self.escribe(a + 32 * i, x[i * ancho:(i + 1) * ancho])

    # ------------------------------------------------------------ la presentacion
    def titulo(self, filas=9):
        """0x417F a 0x445D: con el logotipo arriba del todo y los letreros."""
        F.vram_titulo(self.v)
        self.recuadro(0x04E4 + 32 * (9 - filas), F.B(0x7379, 24 * filas), filas, 24)
        for a, d, n in ((0x456B, 0x0647, 14), (0x4579, 0x0682, 24), (0x4591, 0x06A2, 28)):
            self.escribe(d, F.B(a, n))

    def color_titulo(self, c):
        """0x44A7."""
        self.escribe(0x078C, bytes([c]) * 20)

    # ------------------------------------------------------------ la partida
    def partida(self):
        """0x4144."""
        F.vram_juego(self.v)

    def marcadores(self, ronda=1, record=0):
        """0x4641."""
        self.escribe(0x3941, b"\x48")
        self.recuadro(0x3942, F.B(0x46B0, 9), 9, 1)
        self.escribe(0x3A41, b"\x4c")
        self.escribe(0x3A99, F.B(0x46B9, 2))
        self.ronda(ronda)
        self.recuadro(0x3801, F.B(0x46BB, 32), 4, 8)
        self.escribe(0x38A1, F.B(0x46DB, 10))
        self.escribe(0x3AD6, F.B(0x46E5, 3))
        self.cifras(0x3823, record)

    def ronda(self, n):
        """0x6C47."""
        self.escribe(0x3A9C, bytes([0x30 + n // 10 if n > 9 else 0x20, 0x30 + n % 10]))

    def cifras(self, d, n):
        """0x6BFB: seis cifras sin ceros delante."""
        self.escribe(d, b"%6d" % n)

    def regla(self, altura, tercios=(0x2108, 0x2908, 0x3108)):
        """0x4F40: la altura, en los colores de los caracteres 21 a 29."""
        for d in tercios:
            self.escribe(d, b"\x0f" * (0x48 - altura) + b"\xf0" * altura)

    def combustible(self, c):
        """0x4F78: dos puntos por casilla."""
        if c // 2 == 0:
            if c & 1:                                                  # queda la media de antes
                self.combustible_uno()
            return
        self.escribe(0x38A2, b"\x49" * (c // 2) + (b"\x4a" if c & 1 else b"\x20"))
        self.escribe(0x38AA, b"\x46")

    def combustible_uno(self):
        """0x4FEE."""
        self.escribe(0x38A2, b"\x4a")

    def tiras(self, trozo, desde, sitio, n):
        """0x5116: n tiras del trozo, desde esa, en los sitios que empiezan en `sitio`."""
        t = F.trozo(trozo) if trozo else None
        for i in range(n):
            d, s, k = F.FILAS[sitio + i]
            self.escribe(d, t[desde + i][s:s + k] if t else F.B(0x51BC, k))

    def terreno(self, k, puesto, faltan):
        """0x504D: la fortaleza k, en ese puesto de su lista y con esas tiras por entrar (22 a 1)."""
        f = F.FASES[k]
        if faltan != 22:
            self.tiras(f[puesto + 1], faltan, 0, 22 - faltan)
        self.tiras(f[puesto], 0, 22 - faltan, faltan)

    def terreno_negro(self):
        """0x4A67."""
        for d, _, k in F.FILAS:
            self.escribe(d, bytes(k))

    def crater(self, d):
        self.recuadro(d, F.B(0x67E0, 4), 2, 2)

    def bordes(self):
        """0x5272."""
        self.recuadro(0x3A62, bytes(5), 5, 1)
        self.recuadro(0x38BE, bytes(9), 9, 1)

    def marcas(self, d, n, h=0x51, l_=0x55):
        """0x5E8B."""
        for i in range(n):
            self.escribe(d + 30 * i, bytes([h, l_]))

    def tunel(self):
        """0x5E1D."""
        self.marcas(0x38BC, 12)
        self.marcas(0x39FC, 7)

    def tunel_corre(self, a, b):
        """0x5E4A: a y b, de 1 a 6."""
        self.tunel()
        self.marcas(0x389E + 30 * a, 1, 0x20, 0x20)
        if a == 6:
            self.marcas(0x39DE + 30, 1, 0x20, 0x20)
        self.marcas(0x3952 + 30 * b, 1, 0x20, 0x20)
        self.marcas(0x39FC + 30 * b, 1, 0x20, 0x20)

    def aviso(self, si):
        self.recuadro(0x382C, F.B(0x62C2 if si else 0x62BE, 4), 2, 2)

    def naves(self, n):
        """0x4A80."""
        if n < 5:
            self.escribe(0x3AD6, F.B(F.W(0x4A99 + 2 * n), 6))

    def sprites(self, fichas):
        """0x4233: los cuatro primeros bytes de las 17 fichas."""
        self.escribe(SAT, b"".join(bytes(fichas[16 * i:16 * i + 4]) for i in range(17)) + b"\xe0" * 60)


# ------------------------------------------------------------------ a imagen
def rapido(m, v, regs):
    """La VRAM como la pinta el TMS9918, con la rutina en C de tools/maquina.c."""
    import ctypes as ct
    o = (ct.c_uint8 * (256 * 192))()
    m.d.pantalla_de(o, bytes(v), bytes(regs), 1)
    return bytes(o)


def lienzo_fase(tiras, ancho=F.ANCHO):
    """Tiras (la primera, la de abajo) puestas como en la pantalla, cada una dos casillas mas alla: (indices, ancho, alto)."""
    n = len(tiras)
    an, al = 8 * (ancho + 2 * (n - 1)), 8 * n
    o = bytearray(an * al)
    for k, t in enumerate(tiras):
        for c, g in enumerate(t):
            q, z = F.B(0x7451 + 8 * g, 8), F.B(0x7C51 + 8 * g, 8)
            for y in range(8):
                i = (8 * (n - 1 - k) + y) * an + 8 * (2 * k + c)
                a, b = z[y] >> 4, z[y] & 15
                for x in range(8):
                    o[i + x] = a if q[y] & 0x80 >> x else b
    return o, an, al


def sprite(d, c, o=None, ancho=16, x0=0, y0=0, tapa=None):
    """Un sprite de 16 x 16 de la ROM (su numero va de cuatro en cuatro) en un lienzo de indices. `tapa`: lo ya puesto por sprites de delante."""
    o = bytearray(256) if o is None else o
    for y in range(16):
        w = F.b(0x8451 + 8 * d + y) << 8 | F.b(0x8451 + 8 * d + 16 + y)
        for x in range(16):
            i = (y0 + y) * ancho + x0 + x
            if w & 0x8000 >> x and 0 <= x0 + x < ancho and 0 <= i < len(o) and (tapa is None or i not in tapa):
                o[i] = c & 15
                if tapa is not None:
                    tapa.add(i)
    return o


def imagen(ix, ancho=256):
    from PIL import Image
    from vdp import PALETA
    im = Image.frombytes("P", (ancho, len(ix) // ancho), bytes(ix))
    im.putpalette([c for p in PALETA for c in p] + [0] * (768 - 48))
    return im
