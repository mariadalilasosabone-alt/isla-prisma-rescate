#!/usr/bin/env python3
"""Genera Isla Prisma v0.4: rediseno visual ultra detallado.

Santiago abrio la v0.3 en Studio y dijo "esta horrible": bloques planos de
colores. Esta version rehace TODO lo visual sin tocar la jugabilidad v0.3
(mecanicas, economia, DataStore, evento, ingreso pasivo):

- Islas organicas en capas con materiales reales (Grass, Sand, Rock, Slate,
  WoodPlanks, Cobblestone, Marble, Neon, Glass), acantilados y espuma.
- Zonas con identidad: Playa, Bosque, Volcan, Cueva y Cielo.
- Altar-templo con escalinata, columnas, arco y cristal gigante girando.
- Puentes de tablones con barandas y cuerdas, caminos de piedra, farolas.
- Iluminacion cinematografica (Atmosphere, Bloom, SunRays, ColorCorrection,
  DepthOfField) en el .rbxlx y tambien creada por codigo si se usa el .lua.
- Cristales con forma de gema, centinelas con ojos y anillo, HUD con
  degradados y bordes.
Todo propio, sin assets ni sonidos de terceros. Meta: menos de 1500 partes.
"""
import math
import random
import sys
from pathlib import Path
from xml.sax.saxutils import escape

sys.path.insert(0, str(Path(__file__).parent))
import generar_v03 as v03  # noqa: F401  (servidor/HUD v0.3 como base)

PROYECTO = Path.home() / "workspace/roblox/juego-ultra"
SALIDA = Path.home() / "workspace/your_files"
NOMBRE = "Isla-Prisma-v0.4"
rng = random.Random(20261217)

MATERIAL_TOKEN = {
    "Plastic": 256, "SmoothPlastic": 272, "Neon": 288, "Wood": 512,
    "WoodPlanks": 528, "Marble": 784, "Basalt": 788, "Slate": 800,
    "CrackedLava": 804, "Concrete": 816, "Granite": 832, "Brick": 848,
    "Pebble": 864, "Cobblestone": 880, "Rock": 896, "Sandstone": 912,
    "Concrete": 816, "Pavement": 836, "Metal": 1088, "Grass": 1280, "LeafyGrass": 1284, "Sand": 1296,
    "Fabric": 1312, "Snow": 1328, "Ground": 1360, "Ice": 1536, "Glass": 1568,
}
FORMA_TOKEN = {"Block": 0, "Ball": 1, "Cylinder": 2}

# Cada parte: dict con carpeta, nombre, clase, tam, pos, color, material,
# colision, forma, rot (grados XYZ), transp, luz (color, brillo, rango) o None,
# fx (tipo de particulas: fuego/humo/brillo/ceniza/niebla) o None.
PARTES = []
_contador_nombres = {}


def parte(carpeta, nombre, tam, pos, color, material="SmoothPlastic",
          colision=True, forma=None, clase="Part", rot=(0, 0, 0), transp=0,
          luz=None, fx=None, unico=False):
    if not unico:
        n = _contador_nombres.get(nombre, 0) + 1
        _contador_nombres[nombre] = n
        if n > 1:
            nombre = f"{nombre}{n}"
    PARTES.append(dict(carpeta=carpeta, nombre=nombre, clase=clase, tam=tam,
                       pos=pos, color=color, material=material,
                       colision=colision, forma=forma, rot=rot, transp=transp,
                       luz=luz, fx=fx))
    return nombre


def disco(carpeta, nombre, diametro, grosor, pos, color, material,
          colision=True, transp=0):
    """Cilindro vertical (eje Y): disco para islas, plazas y nubes planas."""
    return parte(carpeta, nombre, (grosor, diametro, diametro), pos, color,
                 material, colision, "Cylinder", rot=(0, 0, 90), transp=transp)


def bola(carpeta, nombre, tam, pos, color, material="SmoothPlastic",
         colision=True, transp=0, luz=None, fx=None):
    return parte(carpeta, nombre, tam, pos, color, material, colision,
                 "Ball", transp=transp, luz=luz, fx=fx)


def roca(x, y, z, tam=5, color=(105, 100, 112), material="Rock"):
    bola("Decoracion", "Roca", (tam, tam * rng.uniform(0.7, 1.0), tam),
         (x, y, z), color, material, True)


def antorcha(x, suelo_y, z, escala=1.0):
    parte("Decoracion", "AntorchaPoste", (0.7, 4.6 * escala, 0.7),
          (x, suelo_y + 2.3 * escala, z), (96, 64, 38), "Wood")
    parte("Decoracion", "AntorchaCopa", (1.5, 0.8, 1.5),
          (x, suelo_y + 4.8 * escala, z), (70, 70, 80), "Metal")
    bola("Decoracion", "AntorchaLlama", (1.5, 2.0, 1.5),
         (x, suelo_y + 5.8 * escala, z), (255, 176, 66), "Neon", False,
         luz=((255, 170, 80), 1.6, 15), fx="fuego")


def farola(x, suelo_y, z):
    parte("Decoracion", "FarolaPoste", (0.6, 6.4, 0.6),
          (x, suelo_y + 3.2, z), (52, 56, 68), "Metal")
    bola("Decoracion", "FarolaGlobo", (1.7, 1.7, 1.7),
         (x, suelo_y + 6.9, z), (255, 226, 160), "Glass", False, transp=0.25,
         luz=((255, 214, 150), 1.5, 16))
    parte("Decoracion", "FarolaTecho", (2.4, 0.5, 2.4),
          (x, suelo_y + 7.9, z), (52, 56, 68), "Metal", False, clase="WedgePart")


def gema(carpeta, nombre, x, y, z, color, escala=1.0, luz=False, unico=False):
    """Cristal con forma de gema: dos cuñas (arriba/abajo) + nucleo brillante."""
    parte(carpeta, nombre, (2.4 * escala, 3.6 * escala, 2.4 * escala),
          (x, y, z), color, "Glass", False, clase="WedgePart",
          rot=(0, 45, 0), transp=0.15, unico=unico,
          luz=(color, 1.1, 11) if luz else None, fx="brillo")
    parte("Decoracion", "GemaPunta", (1.7 * escala, 2.2 * escala, 1.7 * escala),
          (x, y - 2.6 * escala, z), color, "Glass", False, clase="WedgePart",
          rot=(180, 45, 0), transp=0.15)


def arbol(x, z, suelo_y, escala=1.0, tono=0):
    verdes = [(39, 174, 96), (34, 160, 84), (52, 188, 104), (28, 146, 76)]
    verde = verdes[tono % len(verdes)]
    parte("Decoracion", "Tronco", (1.8 * escala, 6.5 * escala, 1.8 * escala),
          (x, suelo_y + 3.2 * escala, z), (110, 76, 46), "Wood")
    parte("Decoracion", "Rama", (0.8, 3.4 * escala, 0.8),
          (x + 1.1 * escala, suelo_y + 6.2 * escala, z), (110, 76, 46),
          "Wood", False, rot=(0, 0, -38))
    bola("Decoracion", "Copa", (7.4 * escala, 6.4 * escala, 7.4 * escala),
         (x, suelo_y + 9.2 * escala, z), verde, "LeafyGrass", True)
    bola("Decoracion", "Copa", (4.8 * escala, 4.2 * escala, 4.8 * escala),
         (x + 2.6 * escala, suelo_y + 7.6 * escala, z + 1.4 * escala),
         verdes[(tono + 1) % len(verdes)], "LeafyGrass", False)
    bola("Decoracion", "Copa", (4.2 * escala, 3.8 * escala, 4.2 * escala),
         (x - 2.4 * escala, suelo_y + 8.0 * escala, z - 1.6 * escala),
         verdes[(tono + 2) % len(verdes)], "LeafyGrass", False)


def palmera(x, z, suelo_y, escala=1.0, inclinacion=1):
    # Tronco curvo por segmentos.
    px, py = x, suelo_y
    for i in range(5):
        parte("Decoracion", "PalmeraTronco", (1.5, 2.6, 1.5),
              (px, py + 1.2, z), (168, 128, 84), "Wood", True,
              rot=(0, 0, inclinacion * (6 + i * 5)))
        px += inclinacion * (0.35 + i * 0.16) * escala
        py += 2.25 * escala
    tope_x, tope_y = px, py + 0.6
    bola("Decoracion", "Cocos", (1.6, 1.6, 1.6), (tope_x, tope_y, z),
         (96, 72, 40), "Wood", False)
    for ang in range(0, 360, 51):
        rad = math.radians(ang)
        parte("Decoracion", "PalmeraHoja", (7.6 * escala, 0.35, 2.0),
              (tope_x + math.cos(rad) * 3.4 * escala,
               tope_y + 0.9 - abs(math.sin(rad)) * 0.4,
               z + math.sin(rad) * 3.4 * escala),
              (58, 196, 108), "LeafyGrass", False, rot=(0, -ang, -24))


def flor(x, suelo_y, z, color):
    parte("Decoracion", "Tallo", (0.28, 1.3, 0.28), (x, suelo_y + 0.65, z),
          (46, 160, 80), "SmoothPlastic", False)
    bola("Decoracion", "Flor", (0.95, 0.7, 0.95), (x, suelo_y + 1.45, z),
         color, "Neon", False)


def arbusto(x, suelo_y, z, escala=1.0, color=(46, 180, 100)):
    bola("Decoracion", "Arbusto", (3.6 * escala, 2.7 * escala, 3.6 * escala),
         (x, suelo_y + 1.25 * escala, z), color, "LeafyGrass", True)
    bola("Decoracion", "Arbusto", (2.4 * escala, 1.9 * escala, 2.4 * escala),
         (x + 1.5 * escala, suelo_y + 0.95 * escala, z + 0.8), color,
         "LeafyGrass", False)


def isla(cx, cz, top_y, radio, mat_top, color_top, mat_borde, color_borde,
         mat_roca=(96, 90, 104), flotante=False):
    """Isla organica en capas: superficie, borde de arena/roca y cono inferior."""
    disco("Plataformas", "IslaSuperficie", radio * 2, 2.4,
          (cx, top_y - 1.2, cz), color_top, mat_top)
    disco("Decoracion", "IslaBorde", radio * 2 + 3.4, 2.0,
          (cx, top_y - 2.6, cz), color_borde, mat_borde, False)
    capas = 5 if not flotante else 6
    for i in range(capas):
        f = 1 - (i + 1) / (capas + 1.5)
        disco("Decoracion", "IslaCono", max(4, radio * 2 * f), 3.2,
              (cx + rng.uniform(-1, 1), top_y - 5 - i * 3.1,
               cz + rng.uniform(-1, 1)),
              mat_roca if i % 2 == 0 else tuple(
                  max(0, c - 14) for c in mat_roca), "Rock", False)
    # Rocas del acantilado y espuma en el agua.
    for ang in range(0, 360, 36):
        rad = math.radians(ang + rng.uniform(-8, 8))
        rx, rz = cx + math.cos(rad) * (radio + 0.6), cz + math.sin(rad) * (radio + 0.6)
        if abs(rz) < 6.5 and (rx < cx - radio + 4 or rx > cx + radio - 4):
            continue  # no tapar la entrada/salida de los puentes
        roca(rx, top_y - rng.uniform(1.2, 2.6), rz, rng.uniform(2.6, 4.6))
    if not flotante:
        disco("Decoracion", "Espuma", radio * 2 + 7, 0.5,
              (cx, -4.55, cz), (240, 250, 255), "SmoothPlastic", False,
              transp=0.45)


def camino(x1, z1, x2, z2, y, n=7):
    for i in range(n):
        f = (i + 0.5) / n
        disco("Decoracion", "PiedraCamino", rng.uniform(2.6, 3.6), 0.35,
              (x1 + (x2 - x1) * f + rng.uniform(-0.5, 0.5), y + 0.18,
               z1 + (z2 - z1) * f + rng.uniform(-0.5, 0.5)),
              (168, 162, 158), "Cobblestone", False)


def puente(x1, y1, x2, y2, nombre):
    """Puente de tablones con vigas, postes, cuerdas y farolas."""
    largo = x2 - x1
    n = int(largo // 2.4)
    for i in range(n + 1):
        f = i / n
        x = x1 + largo * f
        y = y1 + (y2 - y1) * f
        parte("Plataformas", f"Tablon{nombre}", (2.15, 0.55, 9.4),
              (x, y - 0.28, 0), (176, 132, 84) if i % 2 else (190, 144, 92),
              "WoodPlanks", True)
    for lado in (-4.45, 4.45):
        parte("Decoracion", "VigaPuente", (largo, 0.8, 0.8),
              ((x1 + x2) / 2, (y1 + y2) / 2 - 0.95, lado), (120, 86, 52), "Wood",
              False, rot=(0, 0, math.degrees(math.atan2(y2 - y1, largo))))
        # Cuerda superior e inferior como cilindros finos inclinados.
        for alto in (2.5, 1.45):
            parte("Decoracion", "Cuerda", (math.hypot(largo, y2 - y1), 0.22, 0.22),
                  ((x1 + x2) / 2, (y1 + y2) / 2 + alto, lado),
                  (214, 196, 160), "Fabric" if "Fabric" in MATERIAL_TOKEN else "SmoothPlastic",
                  False, "Cylinder",
                  rot=(0, 0, math.degrees(math.atan2(y2 - y1, largo))))
        for i in range(0, n + 1, 3):
            f = i / n
            parte("Decoracion", "PostePuente", (0.55, 2.9, 0.55),
                  (x1 + largo * f, y1 + (y2 - y1) * f + 1.45, lado),
                  (120, 86, 52), "Wood", False)
    farola(x1 + 2.5, y1, -4.45)
    farola(x2 - 2.5, y2, 4.45)


# ---------------------------------------------------------------- mapa v0.4
# Anclas de jugabilidad intactas: centros, alturas de superficie, cristales,
# centinelas, pads, altar y lava en las mismas posiciones que la v0.3.
ZONAS_POS = {  # nombre: (cx, superficie_y, radio)
    "Base": (0, 1, 19), "Playa": (63, 1, 17), "Bosque": (125, 3, 19),
    "Volcan": (189, 5, 19), "Cueva": (253, 7, 19), "Cielo": (317, 9, 19),
}

# Oceano con transparencia y brillo, mas una capa profunda.
parte("", "Oceano", (470, 2, 190), (160, -5.6, 0), (32, 140, 205), "Glass",
      False, transp=0.32, unico=True)
parte("", "OceanoProfundo", (470, 2, 190), (160, -8.4, 0), (14, 82, 150),
      "SmoothPlastic", False, unico=True)
for i in range(26):  # olas suaves
    parte("Decoracion", "Ola", (rng.uniform(6, 13), 0.35, 1.1),
          (rng.uniform(-40, 360), -4.45, rng.choice([-1, 1]) * rng.uniform(26, 82)),
          (225, 245, 255), "Glass", False, transp=0.55,
          rot=(0, rng.uniform(-14, 14), 0))

# --- Isla base: pradera, plaza de piedra, templo-altar y puestos de tienda.
isla(0, 0, 1, 19, "Grass", (92, 196, 110), "Sand", (238, 220, 168))
disco("Decoracion", "Plaza", 25, 0.4, (0, 1.2, 2), (176, 170, 164),
      "Cobblestone", False)
disco("Decoracion", "PlazaAnillo", 27.5, 0.3, (0, 1.12, 2), (150, 144, 140),
      "Slate", False)
camino(0, 11, 0, -4, 1.35, 6)
camino(2, 6, 17, 2, 1.35, 5)
parte("Plataformas", "Base", (36, 2, 36), (0, 0, 0), (92, 196, 110), "Grass",
      True, unico=True)
parte("Plataformas", "Spawn", (8, 1, 8), (0, 1.5, 11), (245, 245, 250),
      "Marble", True, clase="SpawnLocation", unico=True)
disco("Decoracion", "SpawnAnillo", 11, 0.35, (0, 1.35, 11), (72, 219, 251),
      "Neon", False, transp=0.35)

# Templo del altar: escalinata, plataforma de marmol, columnas y arco.
for i in range(4):
    parte("Altar", "Escalon", (15 - i * 1.6, 0.55, 2.2),
          (0, 1.3 + i * 0.55, -3.4 - i * 1.7), (228, 224, 216), "Marble")
parte("Altar", "AltarBase", (13, 1.6, 12), (0, 2.6, -11), (216, 210, 202),
      "Marble", True, unico=True)
parte("Altar", "ZonaAltar", (10, 0.7, 10), (0, 3.75, -11), (72, 219, 251),
      "Neon", False, transp=0.25, unico=True)
for sx in (-6.2, 6.2):
    for sz in (-15.8, -6.4):
        parte("Altar", "ColumnaBase", (2.2, 0.8, 2.2), (sx, 3.8, sz),
              (200, 194, 186), "Marble")
        parte("Altar", "Columna", (1.7, 9.5, 1.7), (sx, 8.9, sz),
              (232, 228, 220), "Marble", True, "Cylinder", rot=(0, 0, 90))
        parte("Altar", "ColumnaCapitel", (2.3, 0.8, 2.3), (sx, 14.0, sz),
              (200, 194, 186), "Marble")
        antorcha(sx * 1.28, 1, sz)
parte("Altar", "ArcoViga", (15.5, 1.3, 2.4), (0, 14.9, -15.8), (222, 216, 208),
      "Marble")
parte("Altar", "ArcoViga", (15.5, 1.3, 2.4), (0, 14.9, -6.4), (222, 216, 208),
      "Marble")
for sx in (-6.2, 6.2):
    parte("Altar", "ArcoLateral", (2.4, 1.3, 12), (sx, 14.9, -11.1),
          (222, 216, 208), "Marble")
parte("Altar", "TechoTemplo", (17.5, 3.4, 8.2), (0, 16.9, -14.6),
      (124, 84, 190), "Slate", False, clase="WedgePart", rot=(0, 0, 0))
parte("Altar", "TechoTemplo", (17.5, 3.4, 8.2), (0, 16.9, -7.4),
      (140, 96, 205), "Slate", False, clase="WedgePart", rot=(0, 180, 0))
gema("Altar", "CristalAltar", 0, 8.6, -11, (72, 219, 251), 1.9, luz=True, unico=True)
disco("Altar", "AltarAnilloLuz", 8.5, 0.35, (0, 4.25, -11), (160, 240, 255),
      "Neon", False, transp=0.4)

# Puestos de tienda con toldo sobre cada pad.
for nombre, px, color_toldo in (("PadVelocidad", 12, (255, 159, 67)),
                                ("PadMochila", -12, (155, 89, 245))):
    disco("Tienda", "PuestoSuelo", 12.5, 0.4, (px, 1.2, 9), (196, 160, 112),
          "WoodPlanks", False)
    parte("Tienda", nombre, (8, 1, 8), (px, 1.5, 9), color_toldo, "Neon",
          True, transp=0.12, unico=True)
    for dx in (-4.6, 4.6):
        for dz in (-4.6, 4.6):
            parte("Tienda", "PuestoPoste", (0.6, 7.6, 0.6),
                  (px + dx, 5.0, 9 + dz), (120, 86, 52), "Wood", False)
    for i in range(5):  # toldo a rayas
        parte("Tienda", "Toldo", (2.3, 0.35, 11.6),
              (px - 4.6 + i * 2.3, 9.15, 9),
              color_toldo if i % 2 == 0 else (250, 248, 244), "Fabric", False,
              rot=(10, 0, 0))
    parte("Tienda", "Mostrador", (7.6, 1.8, 1.6), (px, 2.6, 13.2),
          (146, 104, 64), "WoodPlanks")
    gema("Decoracion", "GemaTienda", px, 4.6, 13.2, color_toldo, 0.55, luz=False)
    farola(px + (6.4 if px > 0 else -6.4), 1, 4.6)

arbol(-15, -13, 1, 0.95, 1)
arbol(15.5, -14, 1, 0.8, 2)
arbusto(-15, 1, 14)
arbusto(15, 1, 15)
for i in range(14):
    ang = rng.uniform(0, 6.28)
    flor(math.cos(ang) * rng.uniform(11, 16.5), 1,
         math.sin(ang) * rng.uniform(11, 16.5),
         rng.choice([(255, 110, 170), (255, 210, 80), (170, 130, 255),
                     (255, 255, 255)]))

# Puentes entre zonas.
puente(17, 1, 47, 1, "1")
puente(79, 1, 107, 3, "2")
puente(143, 3, 171, 5, "3")
puente(207, 5, 235, 7, "4")
puente(271, 7, 299, 9, "5")
for nombre, cx, y in (("Puente1", 32, 1), ("Puente2", 93, 2),
                      ("Puente3", 157, 4), ("Puente4", 221, 6),
                      ("Puente5", 285, 8)):
    parte("Plataformas", nombre, (31, 1.6, 9.6), (cx, y - 1.15, 0),
          (140, 102, 66), "WoodPlanks", True, unico=True)

# --- Playa: arena, palmeras curvas, sombrillas, rocas y conchas.
isla(63, 0, 1, 17, "Sand", (246, 226, 172), "Sand", (238, 214, 154))
parte("Plataformas", "Playa", (30, 2, 30), (63, 0, 0), (246, 226, 172),
      "Sand", True, unico=True)
palmera(52, -11, 1, 1.0, 1)
palmera(74, 11, 1, 1.1, -1)
palmera(70, -13, 1, 0.85, 1)
palmera(55, 12.5, 1, 0.9, -1)
for sx, sz, color in ((58, -13.5, (255, 105, 120)), (73, 13.5, (80, 190, 235))):
    parte("Decoracion", "SombrillaPoste", (0.4, 6.4, 0.4), (sx, 4.2, sz),
          (240, 240, 240), "SmoothPlastic", False, rot=(0, 0, 9))
    parte("Decoracion", "Sombrilla", (8.6, 1.5, 8.6), (sx + 0.6, 7.6, sz),
          color, "Fabric", False, "Cylinder", rot=(0, 0, 99))
    parte("Decoracion", "Toalla", (5.4, 0.22, 3.2), (sx, 1.15, sz + 2.6),
          (255, 255, 255), "Fabric", False, rot=(0, 18, 0))
for i in range(9):
    roca(rng.uniform(50, 76), 1.4, rng.choice([-1, 1]) * rng.uniform(10, 15),
         rng.uniform(1.6, 3.2), (176, 168, 156), "Sandstone")
    bola("Decoracion", "Concha", (0.9, 0.55, 0.9),
         (rng.uniform(50, 76), 1.25, rng.uniform(-14, 14)),
         rng.choice([(255, 205, 220), (255, 240, 220), (210, 190, 255)]),
         "Marble", False)
arbusto(50, 1, -7, 0.8, (90, 200, 120))
antorcha(50, 1, -5)
antorcha(76, 1, 5)

# --- Bosque: arboles variados, hongos, flores y niebla suave.
isla(125, 0, 3, 19, "Grass", (62, 172, 92), "Ground", (116, 92, 64),
     mat_roca=(92, 98, 88))
parte("Plataformas", "Bosque", (34, 2, 34), (125, 2, 0), (62, 172, 92),
      "Grass", True, unico=True)
camino(109, 0, 141, 0, 3, 9)
for i, (tx, tz, esc) in enumerate([(112, -12, 1.1), (138, 12, 1.25),
                                   (114, 13, 0.9), (140, -13, 1.0),
                                   (125, -15, 0.85), (125, 15.5, 1.15),
                                   (133, -14.5, 0.75)]):
    arbol(tx, tz, 3, esc, i)
for i in range(8):
    hx, hz = rng.uniform(110, 140), rng.choice([-1, 1]) * rng.uniform(7, 15)
    parte("Decoracion", "HongoTallo", (0.9, 1.5, 0.9), (hx, 3.75, hz),
          (245, 238, 224), "SmoothPlastic", False)
    bola("Decoracion", "HongoSombrero", (2.5, 1.5, 2.5), (hx, 4.8, hz),
         rng.choice([(232, 70, 70), (170, 90, 255), (255, 150, 70)]),
         "SmoothPlastic", False)
for i in range(18):
    flor(rng.uniform(109, 141), 3, rng.choice([-1, 1]) * rng.uniform(6, 16),
         rng.choice([(255, 110, 170), (255, 220, 90), (190, 150, 255)]))
for i in range(6):
    bola("Decoracion", "Niebla", (13, 2.6, 9),
         (rng.uniform(110, 140), 4.6, rng.choice([-1, 1]) * rng.uniform(8, 14)),
         (235, 248, 240), "Glass", False, transp=0.78, fx="niebla")
arbusto(116, 3, -7)
arbusto(134, 3, 7)
antorcha(110, 3, -5)
antorcha(140, 3, 5)

# --- Volcan: basalto, cono con crater, rios de lava con luz y ceniza.
isla(189, 0, 5, 19, "Basalt", (74, 68, 80), "Rock", (88, 80, 92),
     mat_roca=(58, 52, 66))
parte("Plataformas", "Volcan", (34, 2, 34), (189, 4, 0), (74, 68, 80),
      "Basalt", True, unico=True)
for i in range(5):  # cono del volcan detras de la zona jugable
    disco("Decoracion", "ConoVolcan", 30 - i * 4.6, 3.4,
          (189, 6.2 + i * 2.7, -25), (66 - i * 4, 60 - i * 4, 74 - i * 4),
          "Basalt", False)
disco("Decoracion", "Crater", 9.5, 1.2, (189, 19.6, -25), (255, 92, 36),
      "Neon", False, transp=0.1)
bola("Decoracion", "HumoVolcan", (7, 5, 7), (189, 23.6, -25),
     (120, 116, 126), "Glass", False, transp=0.55, fx="ceniza")
parte("", "Lava1", (10, 1, 10), (182, 5.5, -9), (255, 76, 32), "CrackedLava",
      True, transp=0.05, unico=True, luz=((255, 110, 50), 1.8, 18), fx="fuego")
parte("", "Lava2", (10, 1, 10), (196, 5.5, 9), (255, 76, 32), "CrackedLava",
      True, transp=0.05, unico=True, luz=((255, 110, 50), 1.8, 18), fx="fuego")
for i, (lx, lz, ang) in enumerate([(178, -13, 24), (200, 13, -30),
                                   (189, 14.5, 8)]):
    parte("Decoracion", "RioLava", (13, 0.5, 2.6), (lx, 5.25, lz),
          (255, 104, 40), "Neon", False, transp=0.08, rot=(0, ang, 0),
          luz=((255, 120, 55), 1.4, 14), fx="fuego")
for i in range(10):
    roca(rng.uniform(174, 204), 6.2, rng.choice([-1, 1]) * rng.uniform(9, 16),
         rng.uniform(2.4, 5), (62, 56, 72), "Basalt")
gema("Decoracion", "GemaVolcan", 176, 7.4, 7, (255, 150, 40), 0.8)
gema("Decoracion", "GemaVolcan", 202, 7.4, -7, (255, 110, 50), 0.8)
antorcha(174, 5, -5)
antorcha(204, 5, 5)

# --- Cueva: entrada de rocas, estalactitas y cristales con luz.
isla(253, 0, 7, 19, "Slate", (96, 88, 122), "Rock", (80, 74, 100),
     mat_roca=(70, 64, 92))
parte("Plataformas", "Cueva", (34, 2, 34), (253, 6, 0), (96, 88, 122),
      "Slate", True, unico=True)
for i, ang in enumerate(range(-70, 251, 32)):  # arco de rocas de la entrada
    rad = math.radians(ang)
    roca(253 + math.cos(rad) * 13.5, 12.5 + math.sin(rad) * 6.5, -15.5,
         rng.uniform(4.4, 6.4), (78, 72, 102), "Rock")
parte("Decoracion", "CuevaFondo", (26, 13, 2.4), (253, 12.5, -17.4),
      (66, 60, 92), "Slate", False)
for i in range(9):  # estalactitas
    parte("Decoracion", "Estalactita", (1.7, rng.uniform(4, 7.5), 1.7),
          (rng.uniform(240, 266), 19.5, rng.uniform(-16, -9)),
          (104, 98, 130), "Rock", False, clase="WedgePart", rot=(180, 30, 0))
for i in range(7):  # estalagmitas y cristales brillantes
    gx, gz = rng.uniform(239, 267), rng.choice([-1, 1]) * rng.uniform(8, 15)
    gema("Decoracion", "GemaCueva", gx, 9.6, gz, (176, 96, 255),
         rng.uniform(0.7, 1.15), luz=(i % 2 == 0))
for i in range(8):
    roca(rng.uniform(238, 268), 8.2, rng.choice([-1, 1]) * rng.uniform(10, 16),
         rng.uniform(2.2, 4.4), (84, 78, 108), "Rock")
bola("Decoracion", "NieblaCueva", (16, 3, 10), (253, 9.2, -11),
     (190, 170, 235), "Glass", False, transp=0.8, fx="niebla")
antorcha(240, 7, -5)
antorcha(266, 7, 5)

# --- Cielo: isla flotante, nubes, arcos y cristales rosas.
isla(317, 0, 9, 19, "Grass", (140, 222, 168), "Snow", (246, 250, 255),
     mat_roca=(168, 182, 205), flotante=True)
parte("Plataformas", "Cielo", (34, 2, 34), (317, 8, 0), (140, 222, 168),
      "Grass", True, unico=True)
for i in range(11):
    nx = rng.uniform(292, 344)
    nz = rng.choice([-1, 1]) * rng.uniform(14, 30)
    bola("Decoracion", "Nube", (rng.uniform(9, 15), 3.6, rng.uniform(7, 10)),
         (nx, rng.uniform(6.5, 12), nz), (255, 255, 255), "Glass", False,
         transp=0.32)
for i, (nx, nz) in enumerate([(306, 13), (328, -13), (330, 12), (304, -13)]):
    bola("Decoracion", "Nube", (9.5, 3.4, 7.5), (nx, 10.2, nz),
         (255, 255, 255), "Glass", False, transp=0.28)
for sx in (-7.5, 7.5):  # arco del cielo
    parte("Decoracion", "ArcoCielo", (1.6, 11, 1.6), (317 + sx, 14.5, -13),
          (245, 240, 252), "Marble", False, "Cylinder", rot=(0, 0, 90))
parte("Decoracion", "ArcoCieloViga", (17.5, 1.4, 2.2), (317, 20.4, -13),
      (245, 240, 252), "Marble", False)
gema("Decoracion", "GemaCielo", 317, 23.2, -13, (255, 120, 200), 1.15)
gema("Decoracion", "GemaCielo", 306, 11.4, -7, (255, 140, 215), 0.8)
gema("Decoracion", "GemaCielo", 328, 11.4, 7, (255, 140, 215), 0.8)
arbol(307, 12.5, 9, 0.8, 0)
arbol(327, -12.5, 9, 0.7, 3)
for i in range(10):
    flor(rng.uniform(303, 331), 9, rng.choice([-1, 1]) * rng.uniform(7, 15),
         rng.choice([(255, 150, 210), (255, 255, 255), (190, 170, 255)]))
antorcha(304, 9, -5)
antorcha(330, 9, 5)


# ------------------------------------------------- mundo gigante: actividades
# Islas laterales conectadas + actividades jugables (recompensas en servidor).
def puente_z(x, z1, y1, z2, y2):
    largo = abs(z2 - z1)
    n = int(largo // 2.4)
    for i in range(n + 1):
        f = i / n
        parte("Plataformas", "TablonLateral", (9.4, 0.55, 2.15),
              (x, y1 + (y2 - y1) * f - 0.28, z1 + (z2 - z1) * f),
              (176, 132, 84) if i % 2 else (190, 144, 92), "WoodPlanks", True)
    for lado in (-4.45, 4.45):
        for alto in (2.5, 1.45):
            parte("Decoracion", "Cuerda", (0.22, 0.22, math.hypot(largo, y2 - y1)),
                  (x + lado, (y1 + y2) / 2 + alto, (z1 + z2) / 2),
                  (214, 196, 160), "Fabric", False, "Cylinder",
                  rot=(90 + math.degrees(math.atan2(y2 - y1, largo)), 0, 0))
        for i in range(0, n + 1, 3):
            f = i / n
            parte("Decoracion", "PostePuente", (0.55, 2.9, 0.55),
                  (x + lado, y1 + (y2 - y1) * f + 1.45, z1 + (z2 - z1) * f),
                  (120, 86, 52), "Wood", False)
    farola(x - 4.45, y1, z1 + (4 if z2 > z1 else -4))
    farola(x + 4.45, y2, z2 - (4 if z2 > z1 else -4))


def cofre(x, y, z, rot_y=0):
    parte("Actividades", "Cofre", (3.2, 2.0, 2.4), (x, y + 1.0, z),
          (128, 84, 44), "WoodPlanks", True, rot=(0, rot_y, 0))
    parte("Actividades", "CofreTapa", (3.4, 0.9, 2.6), (x, y + 2.35, z),
          (104, 66, 34), "Wood", False, rot=(0, rot_y, 0))
    gema("Decoracion", "GemaCofre", x, y + 3.6, z, (255, 214, 80), 0.5)


def trampolin(x, y, z, color=(255, 110, 170)):
    disco("Actividades", "Trampolin", 7.5, 0.7, (x, y + 0.35, z), color,
          "Neon", True, transp=0.1)
    disco("Decoracion", "TrampolinBorde", 8.6, 0.5, (x, y + 0.15, z),
          (250, 250, 252), "SmoothPlastic", False)


def anillo(n, x, y, z, color, rot_y=0):
    # Centro tocable semitransparente + aro de segmentos brillantes.
    parte("Actividades", f"Anillo{n}", (0.7, 9.5, 9.5), (x, y, z), color,
          "Glass", False, "Cylinder", rot=(0, rot_y, 90), transp=0.72,
          unico=True, fx="brillo")
    for ang in range(0, 360, 30):
        rad = math.radians(ang)
        parte("Decoracion", "AroAnillo", (0.85, 2.7, 0.85),
              (x + math.sin(math.radians(rot_y)) * math.cos(rad) * 5.1,
               y + math.sin(rad) * 5.1,
               z + math.cos(math.radians(rot_y)) * math.cos(rad) * 5.1),
              color, "Neon", False, rot=(0, rot_y, ang))


# Puerto de Pesca (sur de la Playa): muelle, barco, cajas y pad de pesca.
isla(63, 58, 1, 15, "Sand", (246, 226, 172), "Sand", (238, 214, 154))
puente_z(63, 16, 1, 45, 1)
for i in range(7):
    parte("Plataformas", "Muelle", (8.6, 0.55, 2.3), (63, 0.75, 66 + i * 2.45),
          (176, 132, 84) if i % 2 else (190, 144, 92), "WoodPlanks", True)
for px in (59.4, 66.6):
    for pz in (68, 74, 80):
        parte("Decoracion", "Pilote", (0.8, 6.5, 0.8), (px, -1.6, pz),
              (110, 78, 48), "Wood", False)
parte("Actividades", "PadPesca", (7, 0.8, 7), (63, 1.45, 79),
      (60, 190, 235), "Neon", True, transp=0.15, unico=True)
for i, (bx, bz) in enumerate([(54, 52), (72, 52), (55, 63), (71, 64)]):
    parte("Decoracion", "Caja", (2.6, 2.6, 2.6), (bx, 2.3, bz),
          (170, 128, 80), "WoodPlanks", True, rot=(0, i * 17, 0))
    parte("Decoracion", "Barril", (2.2, 3.0, 2.2), (bx + 3.2, 2.5, bz),
          (140, 96, 58), "Wood", True, "Cylinder", rot=(0, 0, 90))
# Barco propio amarrado al muelle.
parte("Decoracion", "BarcoCasco", (5.5, 3.2, 15), (72.5, -2.6, 76),
      (146, 84, 52), "WoodPlanks", False, clase="WedgePart", rot=(0, 0, 0))
parte("Decoracion", "BarcoCubierta", (5.2, 0.5, 13.5), (72.5, -0.8, 76),
      (196, 152, 102), "WoodPlanks", False)
parte("Decoracion", "BarcoMastil", (0.55, 13, 0.55), (72.5, 5.6, 76),
      (110, 78, 48), "Wood", False)
parte("Decoracion", "BarcoVela", (0.3, 8.5, 6.5), (72.5, 6.4, 79.2),
      (252, 250, 246), "Fabric", False, clase="WedgePart", rot=(0, 90, 0))
palmera(53, 50, 1, 0.95, 1)
palmera(73, 66, 1, 0.85, -1)
farola(58, 1, 58)
farola(68, 1, 58)
cofre(52, 1, 66, 25)

# Isla de la Carrera (norte del Bosque): circuito de 8 anillos.
isla(125, -62, 3, 17, "Grass", (96, 210, 130), "Sand", (238, 220, 168),
     mat_roca=(92, 98, 88))
puente_z(125, -18, 3, -47, 3)
parte("Actividades", "PadCarrera", (8, 0.8, 8), (125, 3.45, -48),
      (255, 210, 60), "Neon", True, transp=0.12, unico=True)
disco("Decoracion", "PistaCarrera", 27, 0.35, (125, 3.18, -63),
      (196, 190, 182), "Pavement" if "Pavement" in MATERIAL_TOKEN else "Concrete",
      False)
ANILLOS = [(125, 8.5, -54, 0), (136, 9.5, -60, 45), (137, 10.5, -71, 90),
           (126, 11.5, -77, 135), (114, 10.5, -72, 90), (113, 9.5, -60, 45),
           (125, 12.5, -63, 0), (125, 8.5, -50, 0)]
COLORES_ANILLO = [(255, 110, 170), (255, 170, 60), (120, 230, 120),
                  (80, 200, 255), (176, 96, 255), (255, 110, 110),
                  (255, 230, 90), (120, 255, 230)]
for i, (ax, ay, az, ry) in enumerate(ANILLOS, 1):
    anillo(i, ax, ay, az, COLORES_ANILLO[i - 1], ry)
trampolin(118, 3, -52)
trampolin(132, 3, -52, (80, 200, 255))
arbol(112, -74, 3, 0.9, 1)
arbol(138, -74, 3, 0.9, 2)
cofre(138, 3, -50, -20)
farola(119, 3, -46)
farola(131, 3, -46)

# Mirador y tobogan (sur del Bosque): torre alta con vista y bajada larga.
isla(125, 58, 3, 14, "Grass", (82, 196, 118), "Ground", (116, 92, 64),
     mat_roca=(92, 98, 88))
puente_z(125, 18, 3, 46, 3)
for dx in (-3.4, 3.4):
    for dz in (-3.4, 3.4):
        parte("Decoracion", "TorrePata", (1.1, 17, 1.1),
              (125 + dx, 11.5, 52 + dz), (120, 86, 52), "Wood", True)
parte("Plataformas", "Mirador", (11, 1, 11), (125, 20.4, 52),
      (176, 132, 84), "WoodPlanks", True, unico=True)
for lado in (-5.2, 5.2):
    parte("Decoracion", "MiradorBaranda", (11, 0.4, 0.4),
          (125, 22.3, 52 + lado), (120, 86, 52), "Wood", False)
    parte("Decoracion", "MiradorBaranda", (0.4, 0.4, 11),
          (125 + lado, 22.3, 52), (120, 86, 52), "Wood", False)
for i in range(9):  # escalera de caracol simple
    ang = math.radians(i * 42)
    parte("Decoracion", "EscalonTorre", (3.4, 0.5, 2.2),
          (125 + math.cos(ang) * 4.6, 4.6 + i * 1.85, 52 + math.sin(ang) * 4.6),
          (190, 144, 92), "WoodPlanks", True, rot=(0, -i * 42, 0))
parte("Actividades", "Tobogan", (5.2, 1.1, 34), (125, 12.2, 72),
      (255, 110, 170), "SmoothPlastic", True, clase="WedgePart",
      rot=(24, 0, 0), unico=True)
for lado in (-2.9, 2.9):
    parte("Decoracion", "ToboganBorde", (0.6, 1.7, 34),
          (125 + lado, 12.9, 72), (255, 190, 220), "SmoothPlastic", False,
          clase="WedgePart", rot=(24, 0, 0))
disco("Decoracion", "PiscinaTobogan", 13, 0.8, (125, 3.4, 90),
      (80, 200, 255), "Glass", False, transp=0.3)
trampolin(116, 3, 66)
trampolin(134, 3, 66, (120, 230, 120))
arbol(114, 50, 3, 0.85, 0)
cofre(136, 3, 48, 15)
farola(119, 3, 44)
farola(131, 3, 44)

# Campo de Tiro de Luz (norte del Volcan): dianas que se tocan con clic.
isla(189, -58, 5, 15, "Slate", (110, 104, 128), "Rock", (88, 80, 92),
     mat_roca=(58, 52, 66))
puente_z(189, -18, 5, -45, 5)
for i, (dx, dz, alto) in enumerate([(-9, -66, 9), (0, -70, 12), (9, -66, 9),
                                    (-6, -58, 14), (6, -58, 14)], 1):
    parte("Decoracion", "DianaPoste", (0.7, alto, 0.7),
          (189 + dx, 5 + alto / 2, dz), (90, 84, 100), "Metal", False)
    parte("Actividades", f"Diana{i}", (6.4, 6.4, 0.7),
          (189 + dx, 5 + alto + 3.2, dz), (245, 245, 250), "SmoothPlastic",
          False, "Cylinder", rot=(90, 0, 0), unico=True)
    parte("Decoracion", "DianaAnillo", (4.4, 4.4, 0.85),
          (189 + dx, 5 + alto + 3.2, dz + 0.12), (232, 70, 70),
          "SmoothPlastic", False, "Cylinder", rot=(90, 0, 0))
    parte("Decoracion", "DianaCentro", (2.2, 2.2, 1.0),
          (189 + dx, 5 + alto + 3.2, dz + 0.22), (255, 214, 80), "Neon",
          False, "Cylinder", rot=(90, 0, 0), fx="brillo")
cofre(178, 5, -48, 30)
antorcha(182, 5, -46)
antorcha(196, 5, -46)

# Cofres escondidos por el mundo y pad de mision diaria en la base.
for cx_, cy_, cz_, ry in [(16, 1, -16, 0), (76, 1, -14, 40), (112, 3, 15, -25),
                          (202, 5, 14, 20), (266, 7, -13, -35),
                          (330, 9, 13, 15)]:
    cofre(cx_, cy_, cz_, ry)
parte("Actividades", "PadMision", (7, 0.8, 7), (0, 1.45, 17.5),
      (120, 230, 120), "Neon", True, transp=0.12, unico=True)
trampolin(-16, 1, 6, (120, 230, 120))
trampolin(317, 9, 14, (255, 150, 210))

# Cristales jugables con forma de gema (mismas posiciones que la v0.3).
CRISTALES = [
    ("CristalPlaya", [(55, 3.2, -8), (63, 3.2, 0), (71, 3.2, 8)],
     (72, 219, 251), 0.95),
    ("CristalBosque", [(116, 5.2, -9), (125, 5.2, 0), (134, 5.2, 9)],
     (46, 230, 130), 1.0),
    ("CristalVolcan", [(180, 7.2, -9), (189, 7.2, 0), (198, 7.2, 9)],
     (255, 170, 0), 1.05),
    ("CristalCueva", [(244, 9.2, -9), (253, 9.2, 0), (262, 9.2, 9)],
     (176, 96, 255), 1.1),
    ("CristalCielo", [(308, 11.2, -9), (317, 11.2, 0), (326, 11.2, 9)],
     (255, 120, 200), 1.15),
]
for base, posiciones, color, escala in CRISTALES:
    for i, (x, y, z) in enumerate(posiciones, 1):
        disco("Decoracion", "PedestalCristal", 4.6, 0.55, (x, y - 2.75, z),
              (200, 196, 190), "Marble", False)
        gema("Cristales", f"{base}{i}", x, y, z, color, escala, luz=True, unico=True)

# Centinelas: cuerpo principal (se mueve por codigo; ojos/anillo se sueldan).
CENTINELAS = [
    ("CentinelaBosque", (125, 6.5, 0), (200, 40, 60)),
    ("CentinelaVolcan", (189, 8.5, 0), (255, 80, 30)),
    ("CentinelaCueva", (253, 10.5, 0), (150, 70, 230)),
    ("CentinelaCielo", (317, 12.5, 0), (255, 60, 170)),
]
for nombre, pos, color in CENTINELAS:
    parte("Centinelas", nombre, (4, 7, 4), pos, color, "Neon", False,
          transp=0.08, unico=True, luz=((255, 70, 70), 1.7, 14), fx="brillo")


# ------------------------------------------------------------------- HUD v0.4
def hud_v04():
    hud = v03.hud_v03()
    hud = hud.replace("-- Isla Prisma v0.3: HUD del jugador",
                      "-- Isla Prisma v0.4: HUD del jugador (degradados y bordes)")
    hud = hud.replace(
        """	local esquina = Instance.new("UICorner")
	esquina.CornerRadius = UDim.new(0, 12)
	esquina.Parent = marco""",
        """	local esquina = Instance.new("UICorner")
	esquina.CornerRadius = UDim.new(0, 14)
	esquina.Parent = marco
	local degradado = Instance.new("UIGradient")
	degradado.Color = ColorSequence.new(
		Color3.new(math.min(1, fondo.R * 1.45 + 0.08),
			math.min(1, fondo.G * 1.45 + 0.08),
			math.min(1, fondo.B * 1.45 + 0.08)),
		Color3.new(fondo.R * 0.55, fondo.G * 0.55, fondo.B * 0.55))
	degradado.Rotation = 90
	degradado.Parent = marco
	local borde = Instance.new("UIStroke")
	borde.Color = Color3.fromRGB(255, 255, 255)
	borde.Transparency = 0.55
	borde.Thickness = 1.6
	borde.Parent = marco""")
    hud = hud.replace('monedas.Text = "Monedas: " .. stats.Monedas.Value',
                      'monedas.Text = "\\240\\159\\170\\153 Monedas: " .. stats.Monedas.Value')
    hud = hud.replace('carga.Text = "Cristales: " .. cantidad',
                      'carga.Text = "\\240\\159\\146\\142 Cristales: " .. cantidad')
    hud = hud.replace('carga.Text = "Cristales: 0/" .. capacidad',
                      'carga.Text = "\\240\\159\\146\\142 Cristales: 0/" .. capacidad')
    hud = hud.replace('ingreso.Text = "Altar: +"',
                      'ingreso.Text = "\\240\\159\\143\\155 Altar: +"')
    hud = hud.replace('evento.Text = textoEvento',
                      'evento.Text = textoEvento ~= "" and '
                      '("\\240\\159\\140\\167 " .. textoEvento) or ""')
    hud = hud.replace('local textoVel = costoVel > 0 and ("Velocidad: " .. costoVel) or "Velocidad: MAX"',
                      'local textoVel = costoVel > 0 and ("\\226\\154\\161 Velocidad: " .. costoVel) or "\\226\\154\\161 Velocidad: MAX"')
    hud = hud.replace('local textoMoc = costoMoc > 0 and ("Mochila: " .. costoMoc) or "Mochila: MAX"',
                      'local textoMoc = costoMoc > 0 and ("\\240\\159\\142\\146 Mochila: " .. costoMoc) or "\\240\\159\\142\\146 Mochila: MAX"')
    hud = hud.replace(
        'objetivo.Text = jugador:GetAttribute("Objetivo") or "Objetivo: recoge un cristal"',
        'objetivo.Text = "\\240\\159\\142\\175 " .. '
        '(jugador:GetAttribute("Objetivo") or "Objetivo: recoge un cristal")')
    hud = hud.replace(
        'local objetivo = etiqueta("Objetivo"',
        'local mision = etiqueta("Mision", UDim2.new(0.05, 0, 1, -138), '
        'UDim2.new(0.9, 0, 0, 52),\n'
        '\t"Mision diaria", Color3.fromRGB(24, 96, 52))\n'
        'local objetivo = etiqueta("Objetivo"', 1)
    hud = hud.replace(
        '\tobjetivo.Text =',
        '\tmision.Text = "\\240\\159\\147\\133 " .. '
        '(jugador:GetAttribute("Mision") or "Mision diaria")\n'
        '\tobjetivo.Text =', 1)
    hud = hud.replace(
        '"CostoVelocidad", "CostoMochila", "Objetivo", "IngresoPasivo", "Evento" }',
        '"CostoVelocidad", "CostoMochila", "Objetivo", "IngresoPasivo", "Evento", "Mision" }')
    return hud



ACTIVIDADES_LUA = '''-- Actividades v0.4: carrera de anillos, pesca, tiro al blanco, cofres,
-- trampolines y mision diaria. Toda recompensa la decide el servidor con
-- distancia, tiempos y enfriamientos validados aqui.
local actividades = raiz:WaitForChild("Actividades")

local function pagar(jugador, monedas, motivo)
	local stats = jugador:FindFirstChild("leaderstats")
	if stats and monedas > 0 then
		stats.Monedas.Value += monedas
		print(jugador.Name .. " gano " .. monedas .. " monedas: " .. motivo)
	end
	actualizarHud(jugador)
end

local function cercaDe(jugador, parte, distancia)
	local personaje = jugador.Character
	local raizPersonaje = personaje and personaje:FindFirstChild("HumanoidRootPart")
	return raizPersonaje
		and (raizPersonaje.Position - parte.Position).Magnitude <= distancia
end

-- Carrera de anillos: pisa el pad, pasa los 8 anillos en orden y cobra
-- segun tu tiempo. El servidor lleva el orden y el cronometro.
local carrera = {}
local padCarrera = actividades:WaitForChild("PadCarrera")
letrero(padCarrera, "CARRERA DE ANILLOS: pisa para empezar", 6)
padCarrera.Touched:Connect(function(hit)
	local jugador = jugadorDe(hit)
	if not jugador or carrera[jugador] then return end
	if not cercaDe(jugador, padCarrera, 12) then return end
	carrera[jugador] = { siguiente = 1, inicio = os.clock() }
	jugador:SetAttribute("Evento", "Carrera: pasa el anillo 1 de 8")
	print(jugador.Name .. " empezo la carrera de anillos")
end)
for i = 1, 8 do
	local anillo = actividades:WaitForChild("Anillo" .. i)
	anillo.CanTouch = true
	anillo.Touched:Connect(function(hit)
		local jugador = jugadorDe(hit)
		local estado = jugador and carrera[jugador]
		if not estado or estado.siguiente ~= i then return end
		if not cercaDe(jugador, anillo, 14) then return end
		if i < 8 then
			estado.siguiente = i + 1
			jugador:SetAttribute("Evento",
				"Carrera: anillo " .. i .. " de 8, sigue al " .. (i + 1))
		else
			local tiempo = os.clock() - estado.inicio
			carrera[jugador] = nil
			local premio = math.clamp(math.floor(220 - tiempo * 2), 40, 200)
			jugador:SetAttribute("Evento", "")
			pagar(jugador, premio,
				"carrera de anillos en " .. string.format("%.1f", tiempo) .. "s")
			progresoMision(jugador, "anillos")
		end
	end)
end

-- Pesca de cristales: pisa el pad para lanzar, espera el aviso y pisa otra
-- vez a tiempo para atrapar. El servidor decide el momento y el premio.
local pesca = {}
local padPesca = actividades:WaitForChild("PadPesca")
letrero(padPesca, "PESCA DE CRISTALES: pisa para lanzar", 6)
padPesca.Touched:Connect(function(hit)
	local jugador = jugadorDe(hit)
	if not jugador or not cercaDe(jugador, padPesca, 12) then return end
	local ahora = os.clock()
	local estado = pesca[jugador]
	if not estado then
		pesca[jugador] = { listo = ahora + math.random(3, 7), vence = 0 }
		jugador:SetAttribute("Evento", "Pesca: esperando... no te muevas del pad")
		task.delay(pesca[jugador].listo - ahora, function()
			if pesca[jugador] and pesca[jugador].vence == 0 then
				pesca[jugador].vence = os.clock() + 2.5
				jugador:SetAttribute("Evento", "Pesca: AHORA pisa el pad otra vez")
			end
		end)
	elseif estado.vence > 0 then
		pesca[jugador] = nil
		jugador:SetAttribute("Evento", "")
		if ahora <= estado.vence then
			pagar(jugador, math.random(18, 45), "pesca de cristales")
			progresoMision(jugador, "pesca")
		else
			print(jugador.Name .. " perdio el cristal de pesca")
		end
	end
end)

-- Tiro al blanco de luz: clic en las dianas, con enfriamiento por jugador.
local ultimoTiro = {}
for i = 1, 5 do
	local diana = actividades:WaitForChild("Diana" .. i)
	local clic = Instance.new("ClickDetector")
	clic.MaxActivationDistance = 90
	clic.Parent = diana
	letrero(diana, "DIANA: haz clic", 6)
	clic.MouseClick:Connect(function(jugador)
		local ahora = os.clock()
		if ultimoTiro[jugador] and ahora - ultimoTiro[jugador] < 4 then return end
		if not cercaDe(jugador, diana, 95) then return end
		ultimoTiro[jugador] = ahora
		pagar(jugador, 12, "tiro al blanco de luz")
	end)
end

-- Cofres escondidos: 25 monedas, una vez por jugador y sesion.
local cofresAbiertos = {}
for _, cofre in ipairs(actividades:GetChildren()) do
	if cofre:IsA("BasePart") and cofre.Name == "Cofre" then
		cofre.Touched:Connect(function(hit)
			local jugador = jugadorDe(hit)
			if not jugador or not cercaDe(jugador, cofre, 12) then return end
			cofresAbiertos[jugador] = cofresAbiertos[jugador] or {}
			if cofresAbiertos[jugador][cofre] then return end
			cofresAbiertos[jugador][cofre] = true
			pagar(jugador, 25, "cofre escondido")
			progresoMision(jugador, "cofres")
		end)
	end
end

-- Trampolines: impulso vertical decidido por el servidor.
for _, trampolin in ipairs(actividades:GetChildren()) do
	if trampolin:IsA("BasePart") and trampolin.Name == "Trampolin" then
		local ultimoSalto = {}
		trampolin.Touched:Connect(function(hit)
			local jugador = jugadorDe(hit)
			if not jugador then return end
			local ahora = os.clock()
			if ultimoSalto[jugador] and ahora - ultimoSalto[jugador] < 1 then
				return
			end
			ultimoSalto[jugador] = ahora
			local raizPersonaje = jugador.Character
				and jugador.Character:FindFirstChild("HumanoidRootPart")
			if raizPersonaje then
				local v = raizPersonaje.AssemblyLinearVelocity
				raizPersonaje.AssemblyLinearVelocity =
					Vector3.new(v.X, 82, v.Z)
			end
		end)
	end
end

-- Mision diaria: reclamar 150 en el pad verde si esta completa.
local padMision = actividades:WaitForChild("PadMision")
letrero(padMision, "MISION DIARIA: reclama aqui", 6)
padMision.Touched:Connect(function(hit)
	local jugador = jugadorDe(hit)
	local datos = jugador and datosJugador[jugador]
	if not datos or not cercaDe(jugador, padMision, 12) then return end
	local m = asegurarMision(datos)
	if m.reclamada then return end
	if m.entregas >= 5 and m.anillos >= 1 and m.pesca >= 2 and m.cofres >= 1 then
		m.reclamada = true
		pagar(jugador, 150, "mision diaria")
		jugador:SetAttribute("Mision", textoMision(jugador))
		guardarJugador(jugador)
	else
		jugador:SetAttribute("Mision", textoMision(jugador))
	end
end)

'''

MISION_LUA = '''
local function fechaHoy()
	return os.date("!%Y-%m-%d")
end

local function asegurarMision(datos)
	if not datos.mision or datos.mision.fecha ~= fechaHoy() then
		datos.mision = { fecha = fechaHoy(), entregas = 0, anillos = 0,
			pesca = 0, cofres = 0, reclamada = false }
	end
	return datos.mision
end

local function textoMision(jugador)
	local datos = datosJugador[jugador]
	if not datos then return "" end
	local m = asegurarMision(datos)
	if m.reclamada then
		return "Mision diaria completada. Vuelve manana"
	end
	return string.format(
		"Mision diaria: entregas %d/5, anillos %d/1, pesca %d/2, cofres %d/1"
		.. " -> reclama 150 en el pad verde",
		math.min(m.entregas, 5), math.min(m.anillos, 1),
		math.min(m.pesca, 2), math.min(m.cofres, 1))
end

local function progresoMision(jugador, campo, cantidad)
	local datos = datosJugador[jugador]
	if not datos then return end
	local m = asegurarMision(datos)
	m[campo] = (m[campo] or 0) + (cantidad or 1)
	jugador:SetAttribute("Mision", textoMision(jugador))
end

'''

# --------------------------------------------------------------- servidor v0.4
def tabla_lua():
    filas = []
    for d in PARTES:
        luz = "nil"
        if d["luz"]:
            (r, g, b), brillo, rango = d["luz"]
            luz = "{ color = {%d, %d, %d}, brillo = %s, rango = %s }" % (
                r, g, b, brillo, rango)
        filas.append(
            '\t{ carpeta = "%s", nombre = "%s", clase = "%s", tamano = {%s}, '
            'posicion = {%s}, color = {%d, %d, %d}, material = "%s", '
            'colision = %s, forma = %s, rotacion = {%s}, transparencia = %s, '
            'luz = %s, fx = %s },'
            % (d["carpeta"], d["nombre"], d["clase"],
               ", ".join(str(v) for v in d["tam"]),
               ", ".join(str(v) for v in d["pos"]),
               d["color"][0], d["color"][1], d["color"][2], d["material"],
               "true" if d["colision"] else "false",
               f'"{d["forma"]}"' if d["forma"] else "nil",
               ", ".join(str(v) for v in d["rot"]), d["transp"], luz,
               f'"{d["fx"]}"' if d["fx"] else "nil"))
    return "\n".join(filas)


AYUDANTES_LUA = '''
local function aplicarLuz(parte, datos)
	if not datos.luz or parte:FindFirstChild("LuzVisual") then return end
	local luz = Instance.new("PointLight")
	luz.Name = "LuzVisual"
	luz.Color = Color3.fromRGB(datos.luz.color[1], datos.luz.color[2], datos.luz.color[3])
	luz.Brightness = datos.luz.brillo
	luz.Range = datos.luz.rango
	luz.Parent = parte
end

local TEXTURAS_FX = {
	fuego = "rbxasset://textures/particles/fire_main.dds",
	humo = "rbxasset://textures/particles/smoke_main.dds",
	brillo = "rbxasset://textures/particles/sparkles_main.dds",
	ceniza = "rbxasset://textures/particles/smoke_main.dds",
	niebla = "rbxasset://textures/particles/smoke_main.dds",
}

local function aplicarFx(parte, datos)
	if not datos.fx or parte:FindFirstChild("FxVisual") then return end
	local emisor = Instance.new("ParticleEmitter")
	emisor.Name = "FxVisual"
	emisor.Texture = TEXTURAS_FX[datos.fx] or TEXTURAS_FX.brillo
	emisor.LightEmission = datos.fx == "niebla" and 0 or 0.85
	emisor.Rate = datos.fx == "fuego" and 14 or (datos.fx == "brillo" and 7 or 4)
	emisor.Lifetime = NumberRange.new(0.7, 1.5)
	emisor.Speed = NumberRange.new(datos.fx == "fuego" and 2.4 or 0.7,
		datos.fx == "fuego" and 3.8 or 1.4)
	emisor.SpreadAngle = Vector2.new(24, 24)
	emisor.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, datos.fx == "niebla" and 5 or 1.1),
		NumberSequenceKeypoint.new(1, datos.fx == "niebla" and 8 or 0.25),
	})
	emisor.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, datos.fx == "niebla" and 0.72 or 0.25),
		NumberSequenceKeypoint.new(1, 1),
	})
	emisor.Color = ColorSequence.new(parte.Color)
	emisor.Parent = parte
end

local function iluminacionCinematografica()
	Lighting.ClockTime = 17.35 -- hora dorada
	Lighting.Brightness = 2.6
	Lighting.Ambient = Color3.fromRGB(96, 92, 124)
	Lighting.OutdoorAmbient = Color3.fromRGB(152, 148, 178)
	Lighting.FogColor = Color3.fromRGB(196, 206, 235)
	Lighting.FogStart = 260
	Lighting.FogEnd = 640
	Lighting.GlobalShadows = true
	Lighting.EnvironmentDiffuseScale = 0.65
	Lighting.EnvironmentSpecularScale = 0.9
	local function efecto(clase, nombre, propiedades)
		local e = Lighting:FindFirstChild(nombre)
		if not e then
			e = Instance.new(clase)
			e.Name = nombre
			e.Parent = Lighting
		end
		for propiedad, valor in pairs(propiedades) do
			e[propiedad] = valor
		end
	end
	efecto("Atmosphere", "AtmosferaPrisma", {
		Density = 0.32, Offset = 0.18,
		Color = Color3.fromRGB(214, 226, 248),
		Decay = Color3.fromRGB(96, 116, 168), Glare = 0.35, Haze = 1.6,
	})
	efecto("BloomEffect", "BrilloPrisma", {
		Intensity = 0.55, Size = 42, Threshold = 0.82,
	})
	efecto("SunRaysEffect", "RayosPrisma", { Intensity = 0.14, Spread = 0.75 })
	efecto("ColorCorrectionEffect", "ColorPrisma", {
		Brightness = 0.03, Contrast = 0.09, Saturation = 0.16,
		TintColor = Color3.fromRGB(255, 244, 228),
	})
	efecto("DepthOfFieldEffect", "FocoPrisma", {
		FarIntensity = 0.32, FocusDistance = 90, InFocusRadius = 70,
		NearIntensity = 0.08,
	})
	efecto("Sky", "CieloPrisma", {
		CelestialBodiesShown = true, SunAngularSize = 13, MoonAngularSize = 9,
	})
end
iluminacionCinematografica()
'''

CONSTRUCTOR_VIEJO = '''	local padre = raiz
		if datos.carpeta ~= "" then
			padre = carpeta(raiz, datos.carpeta)
		end
		local parte = Instance.new(datos.clase)
		parte.Name = datos.nombre
		parte.Size = Vector3.new(datos.tamano[1], datos.tamano[2], datos.tamano[3])
		parte.Position = Vector3.new(datos.posicion[1], datos.posicion[2], datos.posicion[3])
		parte.Color = Color3.fromRGB(datos.color[1], datos.color[2], datos.color[3])
		parte.Material = Enum.Material[datos.material]
		parte.Anchored = true
		parte.CanCollide = datos.colision
		if datos.forma then
			parte.Shape = Enum.PartType[datos.forma]
		end
		if datos.clase == "SpawnLocation" then
			parte.Neutral = true
		end
		parte.Parent = padre'''

CONSTRUCTOR_NUEVO = '''	local padre = raiz
		if datos.carpeta ~= "" then
			padre = carpeta(raiz, datos.carpeta)
		end
		local parte = Instance.new(datos.clase)
		parte.Name = datos.nombre
		parte.Size = Vector3.new(datos.tamano[1], datos.tamano[2], datos.tamano[3])
		parte.CFrame = CFrame.new(datos.posicion[1], datos.posicion[2], datos.posicion[3])
			* CFrame.Angles(math.rad(datos.rotacion[1]), math.rad(datos.rotacion[2]),
				math.rad(datos.rotacion[3]))
		parte.Color = Color3.fromRGB(datos.color[1], datos.color[2], datos.color[3])
		parte.Material = Enum.Material[datos.material]
		parte.Transparency = datos.transparencia or 0
		parte.Anchored = true
		parte.CanCollide = datos.colision
		parte.CastShadow = datos.transparencia < 0.6
		if datos.forma and parte:IsA("Part") then
			parte.Shape = Enum.PartType[datos.forma]
		end
		if datos.clase == "SpawnLocation" then
			parte.Neutral = true
		end
		aplicarLuz(parte, datos)
		aplicarFx(parte, datos)
		parte.Parent = padre'''

DECOR_LUCES_VIEJO = '''for _, parte in ipairs(raiz:WaitForChild("Decoracion"):GetChildren()) do
	if parte:IsA("BasePart") and not parte:FindFirstChild("LuzDecor") then
		if string.match(parte.Name, "^AntorchaLlama") then
			local luz = Instance.new("PointLight")
			luz.Name = "LuzDecor"
			luz.Color = Color3.fromRGB(255, 170, 80)
			luz.Brightness = 1.4
			luz.Range = 14
			luz.Parent = parte
		elseif string.match(parte.Name, "^CristalDecor") then
			local luz = Instance.new("PointLight")
			luz.Name = "LuzDecor"
			luz.Color = parte.Color
			luz.Brightness = 0.8
			luz.Range = 10
			luz.Parent = parte
		end
	end
end'''

DECOR_LUCES_NUEVO = '''-- Si el mapa vino del .rbxlx, las luces/particulas ya vienen en el archivo;
-- este repaso solo rellena lo que falte usando la misma tabla.
do
	local porNombre = {}
	for _, datos in ipairs(PARTES) do
		if datos.luz or datos.fx then
			porNombre[datos.nombre] = datos
		end
	end
	for _, parte in ipairs(raiz:GetDescendants()) do
		if parte:IsA("BasePart") and porNombre[parte.Name] then
			aplicarLuz(parte, porNombre[parte.Name])
			aplicarFx(parte, porNombre[parte.Name])
		end
	end
end

-- Cristal gigante del altar: flota y gira sobre el templo.
task.spawn(function()
	local cristal = raiz:WaitForChild("Altar"):WaitForChild("CristalAltar")
	local base = cristal.CFrame
	local t = 0
	while cristal.Parent do
		local paso = task.wait(0.05)
		t += paso
		cristal.CFrame = CFrame.new(base.Position + Vector3.new(0, math.sin(t * 1.4) * 0.55, 0))
			* CFrame.Angles(0, t * 0.7, 0)
	end
end)

-- Modelo propio de centinela: ojos brillantes y anillo, soldados al cuerpo
-- para que se muevan con el sin tocar su logica de persecucion.
local function vestirCentinela(centinela)
	if centinela:FindFirstChild("OjoIzquierdo") then return end
	local function pieza(nombre, tamano, desplazamiento, color, forma)
		local p = Instance.new("Part")
		p.Name = nombre
		p.Size = tamano
		p.Color = color
		p.Material = Enum.Material.Neon
		p.Anchored = false
		p.CanCollide = false
		p.CanTouch = false
		p.Massless = true
		if forma then p.Shape = forma end
		p.CFrame = centinela.CFrame * CFrame.new(desplazamiento)
		local soldadura = Instance.new("WeldConstraint")
		soldadura.Part0 = centinela
		soldadura.Part1 = p
		soldadura.Parent = p
		p.Parent = centinela
		return p
	end
	pieza("OjoIzquierdo", Vector3.new(0.85, 0.85, 0.4),
		Vector3.new(-1.05, 1.7, -2.05), Color3.fromRGB(255, 240, 160),
		Enum.PartType.Ball)
	pieza("OjoDerecho", Vector3.new(0.85, 0.85, 0.4),
		Vector3.new(1.05, 1.7, -2.05), Color3.fromRGB(255, 240, 160),
		Enum.PartType.Ball)
	local anillo = pieza("AnilloCentinela", Vector3.new(0.45, 7.6, 7.6),
		Vector3.new(0, -0.4, 0), centinela.Color, Enum.PartType.Cylinder)
	anillo.Transparency = 0.35
	pieza("CoronaCentinela", Vector3.new(2.6, 2.2, 2.6),
		Vector3.new(0, 4.4, 0), centinela.Color, nil)
end
for _, centinela in ipairs(raiz:WaitForChild("Centinelas"):GetChildren()) do
	if centinela:IsA("BasePart") then
		vestirCentinela(centinela)
	end
end'''


def servidor_v04(hud):
    s = v03.servidor_v03(v03.hud_v03())
    s = s.replace(
        "-- Isla Prisma: Rescate de Cristales v0.3 (Cueva, Cielo, ingreso pasivo y evento)",
        "-- Isla Prisma: Rescate de Cristales v0.4 (rediseno visual ultra detallado)\n"
        "-- Jugabilidad v0.3 intacta; cambia el mapa, la iluminacion y el HUD.")
    s = s.replace("local raiz = Workspace:FindFirstChild(\"IslaPrisma\")",
                  AYUDANTES_LUA + "\nlocal raiz = Workspace:FindFirstChild(\"IslaPrisma\")", 1)
    assert CONSTRUCTOR_VIEJO in s
    s = s.replace(CONSTRUCTOR_VIEJO, CONSTRUCTOR_NUEVO, 1)
    s = s.replace('''Lighting.ClockTime = 15.5
Lighting.Brightness = 2.5
Lighting.Ambient = Color3.fromRGB(90, 95, 120)
Lighting.OutdoorAmbient = Color3.fromRGB(140, 150, 175)
Lighting.FogColor = Color3.fromRGB(170, 200, 230)
Lighting.FogStart = 220
Lighting.FogEnd = 520''',
                  "-- Iluminacion cinematografica aplicada arriba (hora dorada).")
    assert DECOR_LUCES_VIEJO in s
    s = s.replace(DECOR_LUCES_VIEJO, DECOR_LUCES_NUEVO, 1)
    s = s.replace("cristal.Size = Vector3.new(3.6, 3.6, 3.6)",
                  "cristal.Size = Vector3.new(3.3, 5.0, 3.3)")
    s = s.replace('print("Isla Prisma v0.3 listo: recoge cristales y entregalos en el altar")',
                  ACTIVIDADES_LUA + '\nprint("Isla Prisma v0.4 listo: mundo gigante y actividades")')
    # Mision diaria: helpers antes de actualizarHud y atributo para el HUD.
    s = s.replace("local function actualizarHud(jugador)",
                  MISION_LUA + "\nlocal function actualizarHud(jugador)", 1)
    s = s.replace('\tjugador:SetAttribute("Evento", textoEvento)\nend',
                  '\tjugador:SetAttribute("Evento", textoEvento)\n'
                  '\tjugador:SetAttribute("Mision", textoMision(jugador))\nend', 1)
    # Guardado de la mision (compatible: registros viejos sin mision cargan nil).
    s = s.replace("\t\tingresoTotal = datos.ingresoTotal,\n\t}",
                  "\t\tingresoTotal = datos.ingresoTotal,\n"
                  "\t\tmision = datos.mision,\n\t}", 1)
    s = s.replace("\t\t\tdatos.ingresoTotal = math.max(0, tonumber(registro.ingresoTotal) or 0)",
                  "\t\t\tdatos.ingresoTotal = math.max(0, tonumber(registro.ingresoTotal) or 0)\n"
                  "\t\t\tif type(registro.mision) == \"table\" then datos.mision = registro.mision end", 1)
    # Las entregas del altar cuentan para la mision diaria.
    s = s.replace("\t\tstats.Entregas.Value += cantidad",
                  "\t\tstats.Entregas.Value += cantidad\n"
                  "\t\tprogresoMision(jugador, \"entregas\", cantidad)", 1)
    # Letreros de las islas de actividades.
    s = s.replace('letrero(raiz:WaitForChild("Plataformas"):WaitForChild("Spawn"),',
                  'letrero(raiz:WaitForChild("Actividades"):WaitForChild("PadPesca"), "PUERTO DE PESCA", 9)\n'
                  'letrero(raiz:WaitForChild("Actividades"):WaitForChild("PadCarrera"), "ISLA DE LA CARRERA", 9)\n'
                  'letrero(raiz:WaitForChild("Plataformas"):WaitForChild("Spawn"),', 1)
    # La base v0.3 ya trae su tabla y HUD incrustados: se sustituyen por los v0.4.
    import re
    s, n = re.subn(r"local PARTES = \{.*?\n\}\n",
                   lambda _m: "local PARTES = {\n" + tabla_lua() + "\n}\n", s,
                   count=1, flags=re.S)
    assert n == 1, "tabla PARTES no sustituida"
    s, n = re.subn(r"local HUD_FUENTE = \[==\[.*?\]==\]",
                   lambda _m: "local HUD_FUENTE = [==[\n" + hud + "\n]==]", s,
                   count=1, flags=re.S)
    assert n == 1, "HUD incrustado no sustituido"
    return s


# --------------------------------------------------------------------- .rbxlx
_contador_ref = [0]


def ref():
    _contador_ref[0] += 1
    return f"RBX{_contador_ref[0]}"


def matriz_rotacion(rx, ry, rz):
    ax, ay, az = (math.radians(v) for v in (rx, ry, rz))
    cx, sx = math.cos(ax), math.sin(ax)
    cy, sy = math.cos(ay), math.sin(ay)
    cz, sz = math.cos(az), math.sin(az)
    # R = Ry * Rx * Rz (orden visual suficiente para decoracion)
    return [
        [cy * cz + sy * sx * sz, -cy * sz + sy * sx * cz, sy * cx],
        [cx * sz, cx * cz, -sx],
        [-sy * cz + cy * sx * sz, sy * sz + cy * sx * cz, cy * cx],
    ]


FX_XML = {
    "fuego": ("fire_main.dds", 14, 0.85, 2.4, 3.8),
    "humo": ("smoke_main.dds", 4, 0.0, 0.7, 1.4),
    "brillo": ("sparkles_main.dds", 7, 0.85, 0.7, 1.4),
    "ceniza": ("smoke_main.dds", 4, 0.0, 0.7, 1.4),
    "niebla": ("smoke_main.dds", 4, 0.0, 0.7, 1.4),
}


def item_parte(d, sangria):
    s = " " * sangria
    r, g, b = d["color"]
    color_uint = 0xFF000000 + (r << 16) + (g << 8) + b
    m = matriz_rotacion(*d["rot"])
    lineas = [
        f'{s}<Item class="{d["clase"]}" referent="{ref()}">',
        f"{s} <Properties>",
        f'{s}  <string name="Name">{escape(d["nombre"])}</string>',
        f'{s}  <bool name="Anchored">true</bool>',
        f'{s}  <bool name="CanCollide">{"true" if d["colision"] else "false"}</bool>',
        f'{s}  <bool name="CanQuery">true</bool>',
        f'{s}  <bool name="CanTouch">true</bool>',
        f'{s}  <bool name="CastShadow">{"true" if d["transp"] < 0.6 else "false"}</bool>',
        f'{s}  <CoordinateFrame name="CFrame">',
        f'{s}   <X>{d["pos"][0]}</X><Y>{d["pos"][1]}</Y><Z>{d["pos"][2]}</Z>',
    ]
    for i in range(3):
        lineas.append(
            f"{s}   <R{i}0>{m[i][0]:.6f}</R{i}0><R{i}1>{m[i][1]:.6f}</R{i}1>"
            f"<R{i}2>{m[i][2]:.6f}</R{i}2>")
    lineas += [
        f"{s}  </CoordinateFrame>",
        f'{s}  <Vector3 name="size"><X>{d["tam"][0]}</X><Y>{d["tam"][1]}</Y>'
        f'<Z>{d["tam"][2]}</Z></Vector3>',
        f'{s}  <Color3uint8 name="Color3uint8">{color_uint}</Color3uint8>',
        f'{s}  <token name="Material">{MATERIAL_TOKEN[d["material"]]}</token>',
        f'{s}  <float name="Transparency">{d["transp"]}</float>',
    ]
    if d["forma"] and d["clase"] == "Part":
        lineas.append(f'{s}  <token name="Shape">{FORMA_TOKEN[d["forma"]]}</token>')
    if d["clase"] == "SpawnLocation":
        lineas.append(f'{s}  <bool name="Neutral">true</bool>')
    lineas.append(f"{s} </Properties>")
    if d["luz"]:
        (lr, lg, lb), brillo, rango = d["luz"]
        lineas += [
            f'{s} <Item class="PointLight" referent="{ref()}">',
            f"{s}  <Properties>",
            f'{s}   <string name="Name">LuzVisual</string>',
            f'{s}   <float name="Brightness">{brillo}</float>',
            f'{s}   <float name="Range">{rango}</float>',
            f'{s}   <Color3 name="Color"><R>{lr/255:.4f}</R><G>{lg/255:.4f}</G>'
            f"<B>{lb/255:.4f}</B></Color3>",
            f"{s}  </Properties>",
            f"{s} </Item>",
        ]
    if d["fx"]:
        textura, rate, emision, vmin, vmax = FX_XML[d["fx"]]
        tam0, tam1 = (5, 8) if d["fx"] == "niebla" else (1.1, 0.25)
        tr0 = 0.72 if d["fx"] == "niebla" else 0.25
        lineas += [
            f'{s} <Item class="ParticleEmitter" referent="{ref()}">',
            f"{s}  <Properties>",
            f'{s}   <string name="Name">FxVisual</string>',
            f'{s}   <Content name="Texture">'
            f"<url>rbxasset://textures/particles/{textura}</url></Content>",
            f'{s}   <float name="Rate">{rate}</float>',
            f'{s}   <float name="LightEmission">{emision}</float>',
            f'{s}   <NumberRange name="Lifetime">0.7 1.5</NumberRange>',
            f'{s}   <NumberRange name="Speed">{vmin} {vmax}</NumberRange>',
            f'{s}   <Vector2 name="SpreadAngle"><X>24</X><Y>24</Y></Vector2>',
            f'{s}   <NumberSequence name="Size">0 {tam0} 0 1 {tam1} 0</NumberSequence>',
            f'{s}   <NumberSequence name="Transparency">0 {tr0} 0 1 1 0</NumberSequence>',
            f'{s}   <ColorSequence name="Color">0 {r/255:.4f} {g/255:.4f} '
            f"{b/255:.4f} 0</ColorSequence>",
            f"{s}  </Properties>",
            f"{s} </Item>",
        ]
    lineas.append(f"{s}</Item>")
    return "\n".join(lineas)


def carpeta_xml(nombre, hijos, sangria):
    s = " " * sangria
    return "\n".join([
        f'{s}<Item class="Folder" referent="{ref()}">',
        f"{s} <Properties>",
        f'{s}  <string name="Name">{escape(nombre)}</string>',
        f"{s} </Properties>",
        hijos,
        f"{s}</Item>",
    ])


def efecto_xml(clase, nombre, props):
    lineas = [f'  <Item class="{clase}" referent="{ref()}">',
              "   <Properties>",
              f'    <string name="Name">{nombre}</string>']
    for tipo, prop, valor in props:
        if tipo == "Color3":
            r, g, b = valor
            lineas.append(f'    <Color3 name="{prop}"><R>{r/255:.4f}</R>'
                          f"<G>{g/255:.4f}</G><B>{b/255:.4f}</B></Color3>")
        elif tipo == "bool":
            lineas.append(f'    <bool name="{prop}">'
                          f'{"true" if valor else "false"}</bool>')
        else:
            lineas.append(f'    <float name="{prop}">{valor}</float>')
    lineas += ["   </Properties>", "  </Item>"]
    return "\n".join(lineas)


def generar_rbxlx(servidor, hud):
    _contador_ref[0] = 0
    por_carpeta, sueltas = {}, []
    for d in PARTES:
        if d["carpeta"]:
            por_carpeta.setdefault(d["carpeta"], []).append(d)
        else:
            sueltas.append(d)
    hijos_raiz = []
    for nombre in ("Plataformas", "Altar", "Tienda", "Cristales",
                   "Centinelas", "Actividades", "Decoracion"):
        hijos = "\n".join(item_parte(d, 7) for d in por_carpeta[nombre])
        hijos_raiz.append(carpeta_xml(nombre, hijos, 6))
    hijos_raiz += [item_parte(d, 6) for d in sueltas]
    raiz = carpeta_xml("IslaPrisma", "\n".join(hijos_raiz), 5)
    efectos = "\n".join([
        efecto_xml("Atmosphere", "AtmosferaPrisma", [
            ("float", "Density", 0.32), ("float", "Offset", 0.18),
            ("Color3", "Color", (214, 226, 248)),
            ("Color3", "Decay", (96, 116, 168)),
            ("float", "Glare", 0.35), ("float", "Haze", 1.6)]),
        efecto_xml("BloomEffect", "BrilloPrisma", [
            ("float", "Intensity", 0.55), ("float", "Size", 42),
            ("float", "Threshold", 0.82)]),
        efecto_xml("SunRaysEffect", "RayosPrisma", [
            ("float", "Intensity", 0.14), ("float", "Spread", 0.75)]),
        efecto_xml("ColorCorrectionEffect", "ColorPrisma", [
            ("float", "Brightness", 0.03), ("float", "Contrast", 0.09),
            ("float", "Saturation", 0.16),
            ("Color3", "TintColor", (255, 244, 228))]),
        efecto_xml("DepthOfFieldEffect", "FocoPrisma", [
            ("float", "FarIntensity", 0.32), ("float", "FocusDistance", 90),
            ("float", "InFocusRadius", 70), ("float", "NearIntensity", 0.08)]),
        efecto_xml("Sky", "CieloPrisma", [
            ("bool", "CelestialBodiesShown", True),
            ("float", "SunAngularSize", 13), ("float", "MoonAngularSize", 9)]),
    ])
    return f'''<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">
 <External>null</External>
 <External>nil</External>
 <Meta name="ExplicitAutoJoints">true</Meta>
 <Item class="Workspace" referent="{ref()}">
  <Properties>
   <string name="Name">Workspace</string>
   <float name="Gravity">196.2</float>
  </Properties>
{raiz}
 </Item>
 <Item class="Lighting" referent="{ref()}">
  <Properties>
   <string name="Name">Lighting</string>
   <float name="Brightness">2.6</float>
   <float name="ClockTime">17.35</float>
   <bool name="GlobalShadows">true</bool>
   <Color3 name="Ambient"><R>0.376471</R><G>0.360784</G><B>0.486275</B></Color3>
   <Color3 name="OutdoorAmbient"><R>0.596078</R><G>0.580392</G><B>0.698039</B></Color3>
   <Color3 name="FogColor"><R>0.768627</R><G>0.807843</G><B>0.921569</B></Color3>
   <float name="FogStart">260</float>
   <float name="FogEnd">640</float>
   <float name="EnvironmentDiffuseScale">0.65</float>
   <float name="EnvironmentSpecularScale">0.9</float>
  </Properties>
{efectos}
 </Item>
 <Item class="Players" referent="{ref()}">
  <Properties>
   <string name="Name">Players</string>
  </Properties>
 </Item>
 <Item class="StarterGui" referent="{ref()}">
  <Properties>
   <string name="Name">StarterGui</string>
  </Properties>
  <Item class="LocalScript" referent="{ref()}">
   <Properties>
    <string name="Name">HudCliente</string>
    <ProtectedString name="Source"><![CDATA[{hud}]]></ProtectedString>
    <bool name="Disabled">false</bool>
   </Properties>
  </Item>
 </Item>
 <Item class="ServerScriptService" referent="{ref()}">
  <Properties>
   <string name="Name">ServerScriptService</string>
  </Properties>
  <Item class="Script" referent="{ref()}">
   <Properties>
    <string name="Name">IslaPrismaServidor</string>
    <ProtectedString name="Source"><![CDATA[{servidor}]]></ProtectedString>
    <bool name="Disabled">false</bool>
   </Properties>
  </Item>
 </Item>
</roblox>
'''


def vista_previa(ruta):
    """Render de evidencia con PIL: vista lateral y cenital del mapa."""
    from PIL import Image, ImageDraw, ImageFont
    W, H = 1800, 980
    img = Image.new("RGB", (W, H), (150, 205, 240))
    d = ImageDraw.Draw(img, "RGBA")
    try:
        fuente = ImageFont.truetype(
            "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 30)
        fuente_chica = ImageFont.truetype(
            "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 21)
    except OSError:
        fuente = fuente_chica = ImageFont.load_default()
    # Degradado de cielo hora dorada.
    for y in range(H):
        f = y / H
        d.line([(0, y), (W, y)],
               fill=(int(120 + 110 * f), int(185 + 35 * f), int(240 - 60 * f)))
    d.ellipse([W - 300, 40, W - 150, 190], fill=(255, 214, 120, 235))
    # Vista lateral (X horizontal, Y vertical), ordenada por Z.
    def sx(x):
        return 40 + (x + 45) / 405 * (W - 80)

    def sy(y):
        return 640 - (y + 12) / 52 * 560
    for p in sorted((p for p in PARTES if abs(p["pos"][2]) < 24),
                    key=lambda p: -p["pos"][2]):
        x, y, z = p["pos"]
        tx, ty, tz = p["tam"]
        if p["forma"] == "Cylinder" and p["rot"] == (0, 0, 90):
            tx, ty = ty, tx
        r, g, b = p["color"]
        alfa = int(255 * (1 - p["transp"] * 0.75))
        caja = [sx(x - tx / 2), sy(y + ty / 2), sx(x + tx / 2), sy(y - ty / 2)]
        if p["forma"] == "Ball":
            d.ellipse(caja, fill=(r, g, b, alfa))
        else:
            d.rectangle(caja, fill=(r, g, b, alfa))
    for nombre, (cx, top, _r) in ZONAS_POS.items():
        d.text((sx(cx), sy(top + 17)), nombre.upper(), fill=(255, 255, 255),
               font=fuente_chica, anchor="mm", stroke_width=2,
               stroke_fill=(30, 40, 70))
    d.text((40, 24), "Isla Prisma v0.4 - vista lateral (evidencia del mapa)",
           fill=(255, 255, 255), font=fuente, stroke_width=2,
           stroke_fill=(30, 40, 70))
    # Vista cenital abajo.
    def tx_(x):
        return 40 + (x + 45) / 405 * (W - 80)

    def tz_(z):
        return 700 + (z + 100) / 205 * 250
    d.rectangle([30, 690, W - 30, 965], fill=(24, 110, 175, 255))
    for p in sorted(PARTES, key=lambda p: p["pos"][1]):
        x, y, z = p["pos"]
        tx, ty, tz = p["tam"]
        if p["forma"] == "Cylinder" and p["rot"] == (0, 0, 90):
            tx, tz = ty, ty
        r, g, b = p["color"]
        caja = [tx_(x - tx / 2), tz_(z - tz / 2), tx_(x + tx / 2), tz_(z + tz / 2)]
        if p["forma"] == "Ball":
            d.ellipse(caja, fill=(r, g, b, 235))
        else:
            d.rectangle(caja, fill=(r, g, b, 235))
    d.text((40, 700), "Vista cenital", fill=(255, 255, 255), font=fuente_chica,
           stroke_width=2, stroke_fill=(20, 50, 90))
    img.save(ruta)


def main():
    hud = hud_v04()
    servidor = servidor_v04(hud)
    assert "]]>" not in servidor and "]]>" not in hud
    assert "]==]" not in hud
    assert len(PARTES) < 1500, len(PARTES)
    SALIDA.mkdir(parents=True, exist_ok=True)
    (SALIDA / f"{NOMBRE}.lua").write_text(servidor, encoding="utf-8")
    (SALIDA / f"{NOMBRE}.rbxlx").write_text(
        generar_rbxlx(servidor, hud), encoding="utf-8")
    (PROYECTO / "src/ServerScriptService/IslaPrismaServidor.server.lua").write_text(
        servidor, encoding="utf-8")
    (PROYECTO / "src/StarterGui/HudCliente.client.lua").write_text(
        hud, encoding="utf-8")
    vista_previa(SALIDA / "Isla-Prisma-v0.4-vista-previa.png")
    luces = sum(1 for p in PARTES if p["luz"])
    fx = sum(1 for p in PARTES if p["fx"])
    print(f"partes={len(PARTES)} luces={luces} emisores={fx} "
          f"servidor={len(servidor)} bytes hud={len(hud)} bytes")


if __name__ == "__main__":
    main()
