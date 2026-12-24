"""Lo que el reensamblado no puede cazar. Sin numpy ni PIL ni BIOS: solo la ROM y el listado."""
import collections
import hashlib
import json
import os
import re
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402


def lee(*r):
    with open(os.path.join(RAIZ, *r), encoding="utf-8") as f:
        return f.read()


ASM, NOTAS = lee("src", "zaxxon.asm"), lee("src", "zaxxon.notes")
INS = [(int(m.group(2), 16), re.sub(r"\s+", " ", m.group(1).strip()), ";" in m.group(3))
       for m in re.finditer(r"^\t(?!def[bwms])([^;\n]+?)\s*;([0-9a-f]{4})(.*)$", ASM, re.M)]
POR_DIR = {a: t for a, t, _ in INS}
DATOS = [(int(a, 16), int(b, 16)) for a, b in re.findall(r"^D 0x([0-9A-F]{4}) 0x([0-9A-F]{4})", NOTAS, re.M)]


def palabra(d):
    return [hex(i + 0x4000) for i in range(len(F.ROM) - 1) if F.ROM[i] | F.ROM[i + 1] << 8 == d]


class Listado(unittest.TestCase):
    def test_la_rom(self):
        self.assertEqual(hashlib.sha256(F.ROM).hexdigest(), "34266e4d5b767d57f5adbb9708e9c06eced071bd321b5f5a7f9eaf255cac32c7")
        self.assertEqual((F.ROM[:2], F.W(0x4002)), (b"AB", 0x4010))

    def test_mitad_comentada(self):
        self.assertEqual(len(INS), 5327)
        self.assertGreaterEqual(sum(c for _, _, c in INS), len(INS) // 2)

    def test_las_llamadas_tienen_nombre(self):
        self.assertEqual(re.findall(r"call (?:n?[zc],|p[oe]?,|m,)?L_[0-9A-F]{4}", ASM), [])

    def test_notas_en_su_sitio(self):
        donde = [int(x, 16) for x in re.findall(r"^C 0x([0-9A-F]{4})", NOTAS, re.M)]
        self.assertEqual([hex(d) for d in donde if d not in POR_DIR], [])
        self.assertEqual([hex(d) for d, n in collections.Counter(donde).items() if n > 1], [])

    def test_ni_un_byte_sin_explicar(self):
        t = json.loads(lee("work", "zaxxon.trace.json"))
        dueno = bytearray(0x8000)
        for k, a, b in t["blocks"]:
            if k == "c":
                dueno[a - 0x4000:b - 0x4000] = b"\x01" * (b - a)
        self.assertEqual(sum(dueno), 11331)
        for a, b in DATOS:
            self.assertFalse(any(dueno[a - 0x4000:b - 0x4000]), hex(a))
            dueno[a - 0x4000:b - 0x4000] = b"\x02" * (b - a)
        self.assertEqual(dueno.count(0), 0)

    def test_sin_restos_de_otros(self):
        for r in [("src", "zaxxon.notes"), ("Makefile",), ("LICENSE",)] + [("tools", x) for x in (
                "pinta.py", "camara.py", "imagenes.py", "escenas.py", "jugador.py", "maquina.py", "maquina.c", "sonidos.py", "formatos.py", "mide.py")]:
            t = lee(*r).lower()
            for x in ("butamaru", "hal lab", "swing", "gpworld", "g.p. world", "dokidoki", "limpiador", "edificio de", "fachada_", "consola"):
                self.assertNotIn(x, t, r)

    def test_nadie_llama(self):
        """Ninguna palabra de la ROM vale estas direcciones, ni salta a ellas nadie."""
        for d in (0x49C1, 0x50A9, 0xE622, 0xE64A, 0xAC53, 0xA762, 0xA763, 0xA766, 0xB673):
            self.assertEqual(palabra(d), [], hex(d))
        self.assertEqual(palabra(0x453A), ["0x5733", "0x6677"])        # casualidad: 0x5733 es `ld a,(0E145h)` y 0x6677 lo mismo
        self.assertEqual((POR_DIR[0x5733], POR_DIR[0x6677]), ("ld a,(0e145h)", "ld a,(0e145h)"))

    def test_sonidos_que_nadie_pide(self):
        """Los numeros que el juego escribe en 0xE7B0: falta el 83."""
        n = set()
        for (a, t, _), (_, s, _) in zip(INS, INS[1:]):
            if s == "ld (0e7b0h),a" and re.match(r"ld a,0?[0-9a-f]+h$", t):
                n.add(int(re.match(r"ld a,0?([0-9a-f]+)h", t).group(1), 16))
        self.assertEqual(sorted(n - {0x80}), [0x81, 0x82, 0x84, 0x86, 0x87, 0x88, 0x89, 0x8A, 0x8B, 0x8C, 0x8D, 0x8E, 0x8F, 0x90])
        self.assertEqual((POR_DIR[0x697F], POR_DIR[0x6988]), ("ld b,085h", "ld b,082h"))     # el 85 va por B
        self.assertEqual(sorted(F.SONIDOS), list(range(0x81, 0x91)))

    def test_la_prisa_de_la_ronda_10_se_pierde(self):
        self.assertEqual((POR_DIR[0x6B6E], POR_DIR[0x6B71], POR_DIR[0x6B77], POR_DIR[0x6B78]), ("cp 00ah", "cp 010h", "dec (hl)", "dec (hl)"))
        self.assertEqual((POR_DIR[0x4A1A], POR_DIR[0x45D0], POR_DIR[0x45D2]), ("call empieza_fase", "ld a,012h", "ld (0e134h),a"))

    def test_el_platillo_usa_la_altura_por_el_lado(self):
        self.assertEqual((POR_DIR[0x5C70], POR_DIR[0x5C73], POR_DIR[0x5C79], POR_DIR[0x5C85]),
                         ("add a,(ix+006h)", "ld (ix+00dh),a", "ld a,(ix+005h)", "ld (ix+00dh),a"))


class Datos(unittest.TestCase):
    def test_fases(self):
        self.assertEqual([list(x) for x in F.FASES], [[0, 7, 2, 3, 4, 8, 0], [0, 7, 2, 5, 3, 8, 0], [0, 7, 2, 4, 5, 3, 1], [0, 7, 5, 4, 6]])
        self.assertEqual([F.b(a) for a in (0x51A5, 0x51AD, 0x51B5, 0x51BB)], [0xFF] * 4)
        self.assertEqual(F.MAPAS + 8 * F.ANCHO * F.ALTO, 0xA762)

    def test_sitios(self):
        """Cada tira, una fila mas abajo y dos casillas mas a la izquierda, hasta que el borde la corta."""
        x = [(d - 0x3800) % 32 - s for d, s, _ in F.FILAS]
        self.assertEqual([a - b for a, b in zip(x, x[1:])], [2] * 21)
        self.assertEqual([(d - 0x3800) // 32 for d, _, _ in F.FILAS], list(range(1, 23)))

    def test_objetos(self):
        n = {0xA7: [], 0xAB: [], 0x4B: [], 0x5C: [], 0xFC: []}
        for t in range(1, 9):
            x = b"".join(F.trozo(t))
            for g in n:
                n[g].append(x.count(bytes([g])))
        self.assertEqual(n[0xA7], [2, 5, 7, 4, 2, 0, 2, 4])
        self.assertEqual(n[0xAB], [2, 3, 1, 2, 1, 0, 0, 0])
        self.assertEqual(n[0x4B], [0, 3, 3, 0, 0, 0, 0, 0])
        self.assertEqual([a + b for a, b in zip(n[0x5C], n[0xFC])], [0, 2, 2, 0, 0, 0, 0, 1])

    def test_premios(self):
        self.assertEqual([int("%02x%02x%02x" % tuple(F.B(0x6BBC + 3 * i, 3)[::-1])) for i in range(3)], [150, 1000, 200])

    def test_textos(self):
        self.assertEqual((F.B(0x456B, 14), F.B(0x4579, 24), F.B(0x4591, 28)), (b"PUSH SPACE KEY", b"ORIGINAL GAME:[\\]^_ 1981", b"REPROGRAMMED GAME:[\\]^_ 1985"))
        self.assertEqual((F.B(0x46B9, 2), F.B(0x46BB, 32)), (b"RD", b"H1 SCORE       0SCORE          0"))
        self.assertEqual((F.B(0x470A, 10), F.B(0x49FD, 9)), (b"GAME START", b"GAME OVER"))

    def test_colores_del_titulo(self):
        """Dos veces la misma tabla de 49, y el indice vuelve a cero con el primer 70."""
        self.assertEqual(F.B(0x4509, 49), F.B(0x453A, 49))
        self.assertEqual(F.B(0x4509, 49).index(0x70), 48)


if __name__ == "__main__":
    unittest.main()
