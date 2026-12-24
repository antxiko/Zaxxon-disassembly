"""Lo que se dice del juego, ejecutandolo. Hace falta la BIOS de un MSX1 japones (MSX_BIOS) y gcc: sin ellos, falla."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import escenas as E  # noqa: E402
import formatos as F  # noqa: E402
import jugador as J  # noqa: E402
import mide  # noqa: E402
import sonidos  # noqa: E402
from maquina import BUCLE, Maquina  # noqa: E402


def lee(n):
    return J.lee(os.path.join(RAIZ, "tools", n + ".txt"))


PARTIDA = lee("partida")


def record(r):
    return int("%02x%02x%02x" % (r[0xE003], r[0xE002], r[0xE001]))


class Pantalla(unittest.TestCase):
    def test_partida_punto_a_punto(self):
        """La primera fortaleza, los cazas y media segunda fortaleza, pintadas desde la ROM."""
        d = E.Rodaje()
        d.empieza()
        for q in PARTIDA[:1300]:
            d.decide(q)
        self.assertGreater(d.c.vistas, 12000)
        self.assertEqual(d.c.distintos, 0)

    def test_titulo_y_demostracion_punto_a_punto(self):
        d = E.Rodaje()
        self.assertEqual(d.c.corre(0x473A, cuadros=5000), 0x473A)
        self.assertEqual(d.c.corre(0x408D, cuadros=9000), 0x408D)
        self.assertEqual(d.c.distintos, 0)


class Juego(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.res = mide.todo()

    def test_la_vuelta_entera(self):
        self.assertGreaterEqual(self.res["partida"]["ronda"], 3)

    def test_solo_hay_tres_premios(self):
        self.assertEqual({int(k) for k in self.res["premios"]}, {150, 200, 1000})

    def test_el_robot_solo_cuenta_el_primer_disparo(self):
        g = self.res["golpes_robot"]
        self.assertEqual(g["cuentan (0x6502)"], g["hueco del brazo, primer disparo"])
        self.assertGreater(g["hueco del brazo, otro disparo"], 0)

    def test_la_prisa_de_la_ronda_10_se_pierde(self):
        """Aqui si se toca la memoria: el numero de ronda."""
        self.assertEqual(list(self.res["ritmo_ronda_10"].values()), [16, 18])

    def test_los_disparos_por_ronda(self):
        si, _, n = self.res["disparan"][1].split()
        self.assertAlmostEqual(int(si) / int(n), 5 / 16, delta=.05)

    def test_robot_por_el_brazo_y_robot_que_se_va(self):
        self.assertEqual((self.res["robot_brazo"]["puntos"], self.res["robot_se_va"]["puntos"]), (22650, 21650))
        self.assertEqual((self.res["robot_brazo"]["ronda"], self.res["robot_se_va"]["ronda"]), (2, 2))

    def test_nave_de_regalo(self):
        m = Maquina()
        m.enciende()
        m.empieza()
        antes = None
        for q in PARTIDA[:2700]:
            J.paso(m, q)
            if m.mem[0xE00B] == 4:
                break
            antes = m.puntos()
        self.assertLess(antes, 20000)
        self.assertGreaterEqual(m.puntos(), 20000)

    def test_al_morir_vuelve_al_trozo_de_antes_y_el_record_se_queda(self):
        m = Maquina()
        r = m.mem
        m.enciende()
        m.empieza()
        for q in PARTIDA[:300]:
            J.paso(m, q)
        m.pulsa()
        trozo, p = r[0xE143], m.puntos()
        self.assertEqual(trozo, 2)
        self.assertIsNotNone(m.hasta(0x4989))
        trozo = r[0xE143]
        self.assertEqual(m.hasta(BUCLE), BUCLE)
        self.assertEqual((r[0xE143], r[0xE142], r[0xE176], r[0xE00B]), (trozo - 1, 22, 16, 2))
        self.assertIsNotNone(m.hasta(0x49DA, tope=60000))
        p = m.puntos()
        self.assertIsNotNone(m.hasta(0x4488))
        self.assertEqual(record(r), p)
        m.empieza()
        self.assertEqual((record(r), m.puntos()), (p, 0))

    def test_los_dos_descuidos_con_la_vram(self):
        """Los tejados pierden dos lineas al preparar la fase 3 (0x4A44), y la regla pinta un byte de mas en la ronda 4 (0x4F60)."""
        m = Maquina()
        m.enciende()
        m.empieza()
        tejado, borde = bytes(m.vram[0x20:0x28]), m.vram[0x2150]
        self.assertEqual((tejado, borde), (F.B(0x7451 + 32, 8), 0x44))
        visto = []
        for i, q in enumerate(PARTIDA[:12100]):
            J.paso(m, q)
            v = (bytes(m.vram[0x20:0x28]), m.vram[0x2150])
            if v != (tejado, borde):
                tejado, borde = v
                visto.append((i, m.mem[0xE007], m.mem[0xE00C] & 0xFE, v))
        self.assertEqual([x[1:] for x in visto], [(1, 0x08, (bytes(2) + F.B(0x7453 + 32, 6), 0x44)), (4, 0x20, (bytes(2) + F.B(0x7453 + 32, 6), 0xF0))])

    def test_sin_combustible_se_cae(self):
        m = Maquina()
        r = m.mem
        m.enciende()
        m.empieza()
        for q in lee("sin_combustible"):
            J.paso(m, q)
            if r[0xE03A]:
                break
        self.assertEqual((r[0xE03A], r[0xE035]), (2, 48))
        self.assertLessEqual(r[0xE176], 1)


class Sonido(unittest.TestCase):
    def test_la_melodia_se_separa(self):
        """La voz que canta da la vuelta en 372 cuadros; las otras dos, en 384."""
        m = sonidos.Motor()
        m.pide(0x81)
        v = [[], [], []]
        for _ in range(4000):
            m.cuadro()
            for i in range(3):
                a = 0xE7B5 + 32 * (4 + i)
                v[i].append(bytes(m.mem[a + 3:a + 11]))
        n = []
        for x in v:
            k = [i for i, y in enumerate(x) if i > 700 and y == x[1500]]       # la primera vuelta trae la entrada
            n.append({b - a for a, b in zip(k, k[1:])})
        self.assertEqual(n, [{372}, {384}, {384}])

    def test_todos_suenan(self):
        for n, d in sonidos.PIEZAS:
            c, _ = sonidos.captura(d)
            self.assertTrue(any(r in (8, 9, 10) and v & 15 for e in c for r, v in e), n)

    def test_el_82_es_silencio(self):
        c, _ = sonidos.captura(0x82)
        self.assertFalse(any(r in (8, 9, 10) and v & 15 for e in c for r, v in e))


class Rom(unittest.TestCase):
    def test_registros(self):
        m = Maquina()
        m.enciende()
        self.assertEqual(bytes(m.vr)[2:7], F.REGS_TITULO[2:7])
        m.empieza()
        self.assertEqual(bytes(m.vr)[2:7], F.REGS_JUEGO[2:7])


if __name__ == "__main__":
    unittest.main()
