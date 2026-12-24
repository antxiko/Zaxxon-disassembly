#!/usr/bin/env python3
"""Las imagenes que salen de la ROM sin ejecutar el juego: fortalezas enteras, caracteres, sprites y sus animaciones.

Uso: imagenes.py <carpeta>
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import pinta as P  # noqa: E402
from vdp import PALETA  # noqa: E402

NEGRO, AZUL = 1, 4
# de donde salen los objetos: caracter de su esquina de arriba a la izquierda (0x67D8) y lo que es
OBJETOS = {0xA7: "deposito", 0xAB: "de frente", 0xFC: "de lado", 0x5C: "de lado", 0x4B: "silo"}
MARCA = {"deposito": 11, "de frente": 13, "de lado": 3, "silo": 15}


def amplia(im, k):
    from PIL import Image
    return im.resize((im.width * k, im.height * k), Image.NEAREST)


def guarda(o, ancho, ruta, k=4):
    amplia(P.imagen(bytes(o), ancho), k).save(ruta)


def reduce(im, k):
    from PIL import Image
    return im.convert("RGB").resize((im.width // k, im.height // k), Image.BOX)


def anima(cuadros, ruta, k=4):
    """[(indices, ancho, cuadros del MSX)] a un GIF."""
    ims = [amplia(P.imagen(bytes(o), a), k) for o, a, _ in cuadros]
    t, dur, ini = 0, [], 0
    for _, _, n in cuadros:
        t += n
        dur.append(max(2, round(t * 100 / 60) - ini) * 10)
        ini = round(t * 100 / 60)
    ims[0].save(ruta, save_all=True, append_images=ims[1:], duration=dur, loop=0, optimize=False, disposal=1)


# ------------------------------------------------------------------ el terreno
def objetos(n):
    """[(clase, tira, casilla)] del trozo n; las tiras, de arriba abajo."""
    o = []
    for f, t in enumerate(F.trozo(n)):
        for c, g in enumerate(t):
            if g in OBJETOS:
                o.append((OBJETOS[g], f, c))
    return o


def recuadra(o, an, x, y, w, h, c):
    for i in range(w):
        for j in (0, h - 1):
            if 0 <= y + j < len(o) // an and 0 <= x + i < an:
                o[(y + j) * an + x + i] = c
    for j in range(h):
        for i in (0, w - 1):
            if 0 <= y + j < len(o) // an and 0 <= x + i < an:
                o[(y + j) * an + x + i] = c


def fortaleza(k, marcada=False):
    """La fortaleza k (0 a 3) entera, sin los trozos vacios. Lo que esta fuera del terreno, negro."""
    trozos = [n for n in F.FASES[k] if n]
    tiras = [t for n in trozos for t in F.trozo(n)[::-1]]
    o, an, al = P.lienzo_fase(tiras)
    if marcada:
        for q, n in enumerate(trozos):
            for clase, f, c in objetos(n):
                k2 = 22 * q + 21 - f
                x, y = 8 * (2 * k2 + c), 8 * (len(tiras) - 1 - k2)
                for g in (2, 3):
                    recuadra(o, an, x - g, y - g, 16 + 2 * g, (16 if clase != "silo" else 8) + 2 * g, MARCA[clase])
    return o, an


def plano(n):
    """El trozo n como esta en la ROM: 22 tiras de 41 casillas, una debajo de otra."""
    o = bytearray(41 * 8 * 22 * 8)
    for f, t in enumerate(F.trozo(n)):
        q, an, _ = P.lienzo_fase([t])
        o[f * 8 * an:(f + 1) * 8 * an] = q
    return o, 41 * 8


def terreno(car):
    from PIL import Image
    for k in range(4):
        for m, suf in ((False, ""), (True, "_marcada")):
            o, an = fortaleza(k, m)
            im = P.imagen(o, an)
            im.save(os.path.join(car, "fortaleza_%d%s.png" % (k + 1, suf)))
            reduce(im, 3).save(os.path.join(car, "fortaleza_%d%s_peq.png" % (k + 1, suf)))
    for n in range(1, 9):
        o, an, _ = P.lienzo_fase(F.trozo(n)[::-1])
        guarda(o, an, os.path.join(car, "trozo_%d.png" % n), 1)
    o, an = plano(7)
    guarda(o, an, os.path.join(car, "trozo_7_como_en_la_rom.png"), 2)
    im = Image.new("P", (256, 192 * 1))                                # en que sitio de la pantalla cae cada tira
    p = P.Pintor()
    p.partida()
    p.terreno_negro()
    for i, (d, s, n) in enumerate(F.FILAS):
        for c in range(n):
            f, x = divmod(d + c - P.N, 32)
            im.paste((4, 5)[i & 1], (8 * x, 8 * f, 8 * x + 8, 8 * f + 8))
    im.putpalette([c for q in PALETA for c in q] + [0] * 720)
    amplia(im, 2).save(os.path.join(car, "las_22_tiras.png"))


# ------------------------------------------------------------------ caracteres y sprites
def tablas(car):
    from PIL import Image, ImageDraw
    from vdp import PALETA as K
    for nombre, n0, cuantos, dib, col in (("caracteres", 0, 256, 0x7451, 0x7C51), ("letras_del_titulo", 0x20, 224, 0x6C71, None)):
        filas = (cuantos + 15) // 16
        im = Image.new("RGB", (16 * 36 + 28, filas * 36 + 4), (45, 45, 45))
        d = ImageDraw.Draw(im)
        for i in range(cuantos):
            f, c = divmod(i, 16)
            if c == 0:
                d.text((2, f * 36 + 12), "%02X" % (n0 + i), fill=(255, 255, 0))
            x, y = 28 + 36 * c, 4 + 36 * f
            for j in range(8):
                q, z = F.b(dib + 8 * i + j), F.b(col + 8 * i + j) if col else 0xF1
                for h in range(8):
                    d.rectangle((x + 4 * h, y + 4 * j, x + 4 * h + 3, y + 4 * j + 3), fill=K[z >> 4 if q & 0x80 >> h else z & 15])
        im.save(os.path.join(car, nombre + ".png"))
    im = Image.new("RGB", (11 * 56 + 4, 5 * 68 + 4), (60, 60, 90))
    d = ImageDraw.Draw(im)
    for i in range(55):
        f, c = divmod(i, 11)
        x, y = 4 + 56 * c, 4 + 68 * f
        d.text((x, y), "%02X" % (4 * i), fill=(255, 255, 0))
        im.paste(amplia(P.imagen(P.sprite(4 * i, 15), 16), 3).convert("RGB"), (x, y + 12))
    im.save(os.path.join(car, "sprites.png"))


def junta(sp, an, al, fondo=NEGRO):
    """Varios sprites en su sitio: [(dibujo, color, x, y)]. El primero, delante, como en el TMS9918."""
    o, tapa = bytearray([fondo]) * (an * al), set()
    for d, c, x, y in sp:
        P.sprite(d, c, o, an, x, y, tapa)
    return o


def hoja(lista, an, al, ruta, fondo=NEGRO, k=4, por_fila=None):
    """Varios dibujos en fila."""
    n = por_fila or len(lista)
    fil = (len(lista) + n - 1) // n
    o = bytearray([fondo]) * (an * n * al * fil)
    for i, sp in enumerate(lista):
        q = junta(sp, an, al, fondo)
        f, c = divmod(i, n)
        for y in range(al):
            j = (f * al + y) * an * n + c * an
            o[j:j + an] = q[y * an:(y + 1) * an]
    guarda(o, an * n, ruta, k)


NAVE = [[(0, 4), (8, 12), (16, 20)], [(0x20, 0x24), (0x28, 0x2C), (0x30, 0x34)], [(0x38, 0x3C), (0x40, 0x44), (0x48, 0x4C)], [(0x70, 0x74), (0x78, 0x7C), (0x80, 0x84)]]
ROBOT = [tuple(F.B(0x5F2A + 7 * i, 7)) for i in range(7)]


def figuras(car):
    r = lambda n: os.path.join(car, n)                                 # noqa: E731
    dos = lambda a, b, c=15, e=8: [(a, c, 4, 4), (b, e, 4, 4)]         # noqa: E731
    e2 = F.b(0x4C72 + 16 + 3)                                          # el color de las partes rojas
    hoja([dos(*p, 15, e2) for fila in NAVE[:3] for p in fila], 24, 24, r("nave.png"), por_fila=3)
    hoja([[(a, c, 4, 4), (b_, e2, 4, 4)] for c in (15, 11, 8) for a, b_ in NAVE[3]], 24, 24, r("nave_en_el_tunel.png"), por_fila=3)
    hoja([[(d, c, 4, 4)] for d, c in ((0x50, 15), (0x54, 7), (0x58, 9), (0x5C, 11), (0x60, 13), (0x64, 3), (0x68, 15), (0x68, 11), (0x68, 8))], 24, 24, r("enemigos.png"), por_fila=3)
    hoja([[(0x90, 15, 4, 4), (0x94, 15, 20, 4)], [(0x90, 6, 4, 4), (0x94, 6, 20, 4)]], 40, 24, r("misil.png"), AZUL)
    hoja([[(0x88, 15, 4, 4)], [(0x8C, 15, 4, 4)]], 24, 24, r("cohete.png"), AZUL)
    hoja([[(0x98, 15, 4, 4)], [(0x9C, 14, 4, 4)]], 24, 24, r("rayos.png"), AZUL)
    b_ = F.B(0x561E, 32)
    hoja([[(b_[2], b_[3], 4, 4), (b_[18], b_[19], 4, 4 + b_[16] - b_[0])]], 24, 28, r("bloque.png"), AZUL)
    hoja([[(0xA8, 15, 4, 4)]], 24, 24, r("satelite.png"))
    hoja([[(0x1C, 15, 4, 4)], [(0x6C, 15, 4, 4)]], 24, 24, r("disparos.png"), AZUL)
    # el color de la tabla es blanco, pero 0x5F89 lo cambia por negro en cuanto se ve
    x0, y0 = min(p[1] for p in ROBOT), min(p[0] for p in ROBOT)
    hoja([[(p[2], 1, 4 + p[1] - x0, 4 + p[0] - y0) for p in ROBOT[:6]],
          [(p[2], 1, 4 + p[1] - x0, 4 + p[0] - y0) for p in ROBOT[:6]] + [(ROBOT[6][2], 9, 4 + ROBOT[6][1] - x0, 4 + ROBOT[6][0] - y0)]], 64, 48, r("robot.png"), 7)
    q, a, _ = P.lienzo_fase([F.B(0x67E0, 2)], 2)
    q2, _, _ = P.lienzo_fase([F.B(0x67E2, 2)], 2)
    guarda(q + q2, a, r("crater.png"))
    lado = []
    for (g0, g1), (g2, g3) in (((0xA7, 0xA8), (0xA9, 0xAA)), ((0xAB, 0xAC), (0xAD, 0xAE)), ((0x5C, 0x5E), (0x5D, 0x5F)), ((0xFC, 0xFE), (0xFD, 0xFF)), ((0x4B, 0x4E), (0x40, 0x40))):
        q, a, _ = P.lienzo_fase([bytes([g0, g1])], 2)
        q2, _, _ = P.lienzo_fase([bytes([g2, g3])], 2)
        lado.append(q + q2)
    o = bytearray([AZUL]) * (24 * len(lado) * 24)
    for i, q in enumerate(lado):
        for y in range(16):
            j = (y + 4) * 24 * len(lado) + 24 * i + 4
            o[j:j + 16] = q[16 * y:16 * y + 16]
    guarda(o, 24 * len(lado), r("objetos.png"))
    q, a, _ = P.lienzo_fase([F.B(0x62C2, 2)], 2)
    q2, _, _ = P.lienzo_fase([F.B(0x62C4, 2)], 2)
    guarda(q + q2, a, r("aviso.png"), 6)


def animaciones(car):
    r = lambda n: os.path.join(car, n)                                 # noqa: E731
    d = F.B(0x6B1A, 7)[::-1]                                           # B4 y luego la lista al reves; once cuadros cada uno
    colores = (15, 11, 8, 14, 13, 9, 7, 3)
    s = []
    for i, x in enumerate([0xB4] + list(d)):
        for j in range(11):                                            # cada cuadro, un color al azar (0x69B9): aqui, uno detras de otro
            s.append((junta([(x, colores[(i * 11 + j) % 8], 4, 4)], 24, 24), 24, 1))
    anima([(a, b, 2) for a, b, _ in s[::2]], r("anima_nave_estalla.gif"), 8)   # al doble, como en el juego (R1 bit 0)
    e = F.B(0x6B25, 3)[::-1]
    anima([(junta([(x, 15, 4, 4)], 24, 24), 24, 7) for x in e] + [(bytes([NEGRO]) * 576, 24, 20)], r("anima_enemigo_estalla.gif"))
    anima([(junta([(0x90, c, 4, 4), (0x94, c, 20, 4)], 40, 24, AZUL), 40, 2) for c in (15, 6)], r("anima_misil.gif"))
    anima([(junta([(x, 14, 4, 4)], 24, 24, AZUL), 24, 3) for x in (0x98, 0x9C)], r("anima_rayo_fijo.gif"))
    anima([(junta([(0x5C, c, 4, 4)], 24, 24), 24, 2) for c in (10, 15)], r("anima_platillo.gif"))
    p = P.Pintor()
    p.partida()
    p.marcadores()
    c = []
    for h in list(range(0x40, 0x0F, -1)) + list(range(0x11, 0x40)):
        p.regla(h)
        c.append((recorte(p.v, 0, 80, 32, 80), 32, 3))
    anima(c, r("anima_regla_de_altura.gif"), 3)
    c = []
    for k in list(range(16, 0, -1)):
        p.combustible(k)
        c.append((recorte(p.v, 0, 40, 96, 8), 96, 12))
    anima(c, r("anima_combustible.gif"), 3)


def pantalla(v):
    """SCREEN 2 sin sprites, en Python."""
    o = bytearray(256 * 192)
    for f in range(24):
        t = f // 8 * 0x800
        for c in range(32):
            g = v[P.N + 32 * f + c] * 8 + t
            for y in range(8):
                q, k = v[g + y], v[0x2000 + g + y]
                for x in range(8):
                    o[(8 * f + y) * 256 + 8 * c + x] = k >> 4 if q & 0x80 >> x else k & 15
    return o


def recorte(v, x, y, an, al):
    o = pantalla(v)
    return b"".join(bytes(o[(y + j) * 256 + x:(y + j) * 256 + x + an]) for j in range(al))


def pantallas(car):
    p = P.Pintor()
    p.titulo()
    o = bytearray(256 * 192)
    for i, g in enumerate(p.v[0x400:0x700]):
        for y in range(8):
            q = p.v[0x800 + 8 * g + y]
            for x in range(8):
                if q & 0x80 >> x:
                    o[(i // 32 * 8 + y) * 256 + i % 32 * 8 + x] = 15
    guarda(o, 256, os.path.join(car, "pantalla_titulo.png"), 2)
    for n, k, puesto, faltan in (("pantalla_fortaleza", 0, 2, 9), ("pantalla_puerta_roja", 2, 5, 3), ("pantalla_robot", 3, 4, 21)):
        p = P.Pintor()
        p.partida()
        p.marcadores()
        p.regla(0x40)
        if puesto + 1 < len(F.FASES[k]):
            p.terreno(k, puesto, faltan)
        else:
            p.tiras(F.FASES[k][puesto], 0, 0, 22)
        p.bordes()
        guarda(pantalla(p.v), 256, os.path.join(car, n + ".png"), 2)
    p = P.Pintor()
    p.partida()
    p.marcadores()
    p.regla(0x40)
    c = []
    a = b = 0
    for i in range(6):
        a, b = a % 6 + 1, b % 6 + 1
        p.tunel_corre(a, b)
        c.append((pantalla(p.v), 256, 6))
    anima(c, os.path.join(car, "anima_tunel.gif"), 1)


def fallos(car):
    """Antes y despues de los dos descuidos con la VRAM: 0x4A44 borra en la direccion 0 y 0x4F60 pinta un byte de mas."""
    from PIL import Image
    for n, a, d, corte, puesto, faltan in (("fallo_tejados", (0x0000, 0x0020), bytes(2), (24, 8, 152, 80), 1, 5), ("fallo_mancha_de_la_regla", (0x2150,), b"\xf0", (120, 8, 240, 64), 1, 4)):
        im = Image.new("RGB", ((corte[2] - corte[0]) * 4, (corte[3] - corte[1]) * 8 + 8), (255, 255, 255))
        for k in range(2):
            p = P.Pintor()
            p.partida()
            p.terreno(0, puesto, faltan)
            if k:
                for q in a:
                    p.escribe(q, d)
            t = amplia(P.imagen(bytes(pantalla(p.v))).crop(corte), 4).convert("RGB")
            im.paste(t, (0, k * (t.height + 8)))
        im.save(os.path.join(car, n + ".png"))


if __name__ == "__main__":
    car = sys.argv[1] if len(sys.argv) > 1 else "work/web"
    os.makedirs(car, exist_ok=True)
    for f in (terreno, tablas, figuras, animaciones, pantallas, fallos):
        f(car)
