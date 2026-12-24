#!/usr/bin/env python3
"""Lo que hay en la ROM de Zaxxon, leido con las mismas reglas que el juego. Sin dependencias."""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
with open(os.path.join(RAIZ, "zaxxon.rom"), "rb") as _f:
    ROM = _f.read()


def b(a):
    return ROM[a - 0x4000]


def W(a):
    return b(a) | b(a + 1) << 8


def B(a, n):
    return ROM[a - 0x4000:a - 0x4000 + n]


def pon(v, d, datos):
    v[d:d + len(datos)] = datos


# ------------------------------------------------------------------ la pantalla
def registros(a):
    """Ocho parejas (valor, registro + 80), como las manda 0x4030."""
    r = bytearray(8)
    for i in range(8):
        r[b(a + 2 * i + 1) & 7] = b(a + 2 * i)
    return bytes(r)


REGS_JUEGO, REGS_TITULO = registros(0x4042), registros(0x4052)


def vram_juego(v=None):
    """0x41A1: los tres tercios iguales, y los sprites. Los nombres, a cero (0x4200)."""
    v = bytearray(0x4000) if v is None else v
    pon(v, 0x3800, bytes(0x300))
    for t in (0, 0x800, 0x1000):
        pon(v, t, B(0x7451, 0x800))
        pon(v, 0x2000 + t, B(0x7C51, 0x800))
    pon(v, 0x1800, B(0x8451, 0x6E0))
    pon(v, 0x3B00, b"\xe0" * 0x80)
    return v


def vram_titulo(v):
    """0x417F, 0x41F6 y 0x420A."""
    pon(v, 0x800, bytes(8))
    pon(v, 0x900, B(0x6C71, 0x708))
    pon(v, 0x780, b"\xf0" * 0x20)
    pon(v, 0x400, bytes(0x300))
    pon(v, 0x700, b"\xe0" * 0x80)
    return v


# ------------------------------------------------------------------ los mapas: tiras de 41 casillas, 22 por trozo
ANCHO, ALTO, MAPAS = 0x29, 0x16, 0x8B32
FILAS = [(W(0x5145 + 4 * i), b(0x5147 + 4 * i), b(0x5148 + 4 * i)) for i in range(22)]   # (direccion en la VRAM, casillas que se salta, casillas)
FASES = [B(a, n) for a, n in ((0x519E, 7), (0x51A6, 7), (0x51AE, 7), (0x51B6, 5))]       # sin el FF; el trozo 0 es el vacio


def trozo(n):
    """Las 22 tiras del trozo n (1 a 8); el 0, blancos (0x51BC)."""
    if n == 0:
        return [b"\x20" * ANCHO] * ALTO
    return [B(MAPAS + (n - 1) * ANCHO * ALTO + ANCHO * i, ANCHO) for i in range(ALTO)]


def fase(k):
    """Las tiras de la fortaleza k, de la primera que se ve (abajo) a la ultima."""
    o = []
    for n in FASES[k]:
        o += trozo(n)[::-1]
    return o


SONIDOS = {b(0xA7A8 + i): W(0xA7B8 + 2 * i) for i in range(16)}
PIEZAS = [W(0xAEF1 + 2 * i) for i in range(16)]
