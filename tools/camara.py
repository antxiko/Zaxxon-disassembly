#!/usr/bin/env python3
"""Una camara para la partida: en cada vuelta pinta la pantalla desde la ROM (tools/pinta.py) y la compara, punto a punto, con la VRAM del cartucho
ejecutado (tools/maquina.py). Guarda lo pintado desde la ROM, con el cuadro del MSX en que sale.

Se mira cuando el juego ha acabado de pintar: antes de su `halt`, y al final de cada interrupcion mientras espera.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import pinta as P  # noqa: E402
from maquina import FIN_INT  # noqa: E402

NEGRO = bytes([0, 0]) + bytes(range(2, 256))                           # el 0 (transparente) y el 1 son el mismo negro
MIRA = (0x40F9, 0x478F, 0x4374, 0x4487)                                # los `halt`
ESPERAS = ((0x4124, 0x4134), (0x444C, 0x445D), (0x4488, 0x449F), (0x47A9, 0x47DD))
E = dict(carga_titulo=0x40A2, partida=0x4144, marcadores=0x4644, ronda=0x4922, cifras=0x6BFB, regla=0x4F4F, regla_blanca=0x4F60, combustible=0x4F78, uno=0x4FEE, tiras=0x5116,
         crater_medio=0x520E, crater_uno=0x521A, crater_fuera=0x5247, crater=0x5267, bordes=0x5278, negro=0x4A67, negro2=0x69A6, estrella=0x5D84, tira_cielo=0x5D63, tunel=0x5E1D, hueco=0x5E85, aviso_no=0x62A1,
         aviso_si=0x62B2, naves=0x4A80, sprites=0x4233, color=0x44D9, logo=0x442A, letras=0x4466, letras2=0x4472, letras3=0x447E, game=0x46FB, start=0x4722, start_no=0x4730,
         over=0x49ED, parpadeo=0x5DBC, medio=0x696F, borra_crater=0x4A57)
CUAL = {v: k for k, v in E.items()}


class Camara:
    def __init__(self, m, cada=1, graba=True):
        self.m, self.cada, self.graba = m, cada, graba
        self.p = P.Pintor()
        self.vistas = self.distintos = 0
        self.t, self.malas = [], []
        self.cielo = self.blanca = 0

    def copia(self):
        """La VRAM de ahora, para empezar a mitad de partida (los cotejos empiezan desde ahi)."""
        self.p.v = bytearray(self.m.vram)

    def corre(self, *finales, cuadros=None, vueltas=None):
        """Hasta una de las direcciones `finales`, o esos cuadros, o esas interrupciones acabadas."""
        m = self.m
        fin = m.cuadro + cuadros if cuadros else None
        for a in set(CUAL) | set(MIRA) | {FIN_INT} | set(finales):
            m._para[a] = 1
        try:
            while fin is None or m.cuadro < fin:
                m.d.corre(4)
                q = m._parado.value
                if q < 0:
                    continue
                if q in CUAL:
                    self.apunta(CUAL[q])
                if q in MIRA or q == FIN_INT and self.esperando():
                    self.ve()
                if q in finales:
                    return q
                if q == FIN_INT and vueltas is not None:
                    vueltas -= 1
                    if not vueltas:
                        return q
        finally:
            for a in set(CUAL) | set(MIRA) | {FIN_INT} | set(finales):
                m._para[a] = 0

    def esperando(self):
        """El programa interrumpido estaba en una espera (0x4122, 0x444C) o en el titulo. Encima de su direccion la BIOS deja diez parejas."""
        a = self.m.w(self.m.z.sp + 22)
        return any(x <= a < y for x, y in ESPERAS)

    def apunta(self, q):
        """Lo que el juego va a pintar, pintado aqui."""
        p, z, r = self.p, self.m.z, self.m.mem
        w = lambda a: r[a] | r[a + 1] << 8                             # noqa: E731
        if q == "carga_titulo":
            F.vram_titulo(p.v)
        elif q == "partida":
            p.partida()
        elif q == "marcadores":
            p.marcadores(r[0xE007], int("%02x%02x%02x" % (r[0xE003], r[0xE002], r[0xE001])))
        elif q == "ronda":
            p.ronda(r[0xE007] % 99 + 1)
        elif q == "cifras":
            p.cifras(z.de, int("%02x%02x%02x" % tuple(r[z.hl - i] for i in range(3))))
        elif q == "regla":
            p.escribe(z.de, b"\x0f" * (0x48 - r[0xE139]))
            self.blanca = p.d
        elif q == "regla_blanca":                                      # vuelve a leer la altura, que la interrupcion puede haber cambiado: a veces mancha el caracter 2A
            p.escribe(self.blanca, b"\xf0" * r[0xE139])
        elif q == "combustible":
            p.combustible(r[0xE176])
        elif q == "uno":
            p.combustible_uno()
        elif q == "medio":
            p.escribe(0x38A2, b"\x20")
        elif q == "tiras":                                             # la primera vez, el trozo que entra; la segunda, el de abajo
            k = {2: 0, 8: 1, 32: 2, 128: 3}[r[0xE00C] & 0xAA]
            if z.ix == 0x5145 and r[0xE142] != 22 or r[0xE142] == 22:
                p.terreno(k, r[0xE143], r[0xE142])
        elif q == "crater_medio":                                      # de uno en uno: la interrupcion puede limpiar los bordes entre medias
            p.escribe(z.de, F.B(0x67E0, 2))
        elif q == "crater_uno":
            p.crater(z.de)
        elif q == "crater_fuera":
            p.recuadro(z.de, bytes(4), 2, 2)
        elif q == "crater":
            p.crater(z.de)
        elif q == "borra_crater":
            p.recuadro(z.de, bytes(4), 2, 2)
        elif q == "bordes":
            p.bordes()
        elif q in ("negro", "negro2"):
            p.terreno_negro()
        elif q == "tira_cielo":
            self.cielo = z.de
        elif q == "estrella":                                          # al azar, con el registro R: se toma lo que sale
            assert z.b in (0x20, 0x80, 0x8D)
            p.escribe(self.cielo, bytes([z.b]))
            self.cielo += 1
        elif q == "parpadeo":
            p.escribe(z.de, (b"\x60" if r[0xE14D] else b"\xf0") * 8)
        elif q == "tunel":
            p.tunel()
        elif q == "hueco":
            p.marcas(z.de, 1, 0x20, 0x20)
        elif q in ("aviso_no", "aviso_si"):
            p.aviso(q == "aviso_si")
        elif q == "naves":
            p.naves(r[z.hl])
        elif q == "sprites":
            p.sprites(r[0xE010:0xE120])
        elif q == "color":
            p.color_titulo(z.h)
        elif q == "logo":
            p.recuadro(z.de, F.B(0x7379, 24 * z.b), z.b, 24)
        elif q in ("letras", "letras2", "letras3"):
            a, d, n = {"letras": (0x456B, 0x0647, 14), "letras2": (0x4579, 0x0682, 24), "letras3": (0x4591, 0x06A2, 28)}[q]
            p.escribe(d, F.B(a, n))
        elif q == "game":
            p.escribe(0x392B, F.B(0x470A, 10))
        elif q == "start":
            p.escribe(0x392D, F.B(0x470F, 5))
        elif q == "start_no":
            p.escribe(0x392D, bytes(5))
        elif q == "over":
            p.escribe(0x390C, F.B(0x49FD, 9))

    def ve(self):
        m = self.m
        regs = bytearray(F.REGS_JUEGO if m.vr[0] & 2 else F.REGS_TITULO)
        regs[1] = m.vr[1]
        ix = P.rapido(m, self.p.v, regs)
        self.vistas += 1
        a, b = ix.translate(NEGRO), m.indices().translate(NEGRO)
        if a != b:
            k = sum(x != y for x, y in zip(a, b))
            self.distintos += k
            if len(self.malas) < 50:
                self.malas.append((m.cuadro, k, ix, bytes(m.indices())))
        if self.graba and self.vistas % self.cada == 0:
            self.t.append((m.cuadro, ix))


def gif(t, ruta, corte=None, escala=1, fin=None, pausa=0):
    """[(cuadro del MSX, indices)] a un GIF al ritmo del MSX: 60 cuadros por segundo, en centesimas acumuladas. `corte`: (x0, y0, x1, y1)."""
    from PIL import Image
    t = list(t)
    fin = fin or t[-1][0] + 1
    ims, ini = [], []
    for c, ix in t:
        im = P.imagen(ix)
        if corte:
            im = im.crop(corte)
        if escala > 1:
            im = im.resize((im.width * escala, im.height * escala), Image.NEAREST)
        if ims and ims[-1].tobytes() == im.tobytes():
            continue
        if ini and round((c - ini[0]) * 100 / 60) - round((ini[-1] - ini[0]) * 100 / 60) < 2:
            continue                                                   # los GIF no bajan de dos centesimas
        ims.append(im)
        ini.append(c)
    c0 = ini[0]
    cs = [round((c - c0) * 100 / 60) for c in ini + [fin]]
    dur = [max(2, b - a) * 10 for a, b in zip(cs, cs[1:])]
    dur[-1] += pausa * 10
    ims[0].save(ruta, save_all=True, append_images=ims[1:], duration=dur, loop=0, optimize=False, disposal=1)
    return len(ims), sum(dur) / 1000
