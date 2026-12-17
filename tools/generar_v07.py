#!/usr/bin/env python3
"""Genera Isla Prisma v0.7: base v0.6 + capa propia de detalle.

Leccion de Santiago (xd.rbxl, licencia no clara): relieve, follaje denso,
cabanas, carteles y cofres de herramientas. Nada se copia de ese archivo;
todo lo anadido aqui es geometria propia generada por este script.
Limitacion documentada: el Terrain voxel no se genera de forma fiable en un
.rbxlx por codigo, asi que el relieve se simula con capas organicas de
partes y wedges.
"""
import math
import os
import random
import xml.etree.ElementTree as ET

BASE = os.path.expanduser("~/workspace/user/files/Isla-Prisma-v0.6.rbxlx")
SALIDA = os.path.expanduser("~/workspace/your_files/Isla-Prisma-v0.7.rbxlx")
LUA = os.path.expanduser("~/workspace/your_files/Isla-Prisma-v0.7.lua")
SRC_HERRAMIENTAS = os.path.join(
    os.path.dirname(__file__), "..", "src", "ServerScriptService",
    "HerramientasServidor.server.lua")

# Enum.Material (tokens oficiales de Roblox)
MAT = {"Plastic": 256, "SmoothPlastic": 272, "Neon": 288, "Wood": 512,
       "WoodPlanks": 528, "Marble": 784, "Basalt": 788, "Slate": 800,
       "CrackedLava": 804, "Concrete": 816, "Granite": 832, "Brick": 848,
       "Pebble": 864, "Cobblestone": 880, "Rock": 896, "Sandstone": 912,
       "Metal": 1088, "Grass": 1280, "LeafyGrass": 1284, "Sand": 1296,
       "Fabric": 1312, "Snow": 1328, "Mud": 1344, "Ground": 1360,
       "Ice": 1536, "Glass": 1568}
FORMA = {"Ball": 0, "Block": 1, "Cylinder": 2}

# Centros de la v0.6 (modulo Islas): nombre, x, y, z, bioma
ZONAS = [
    ("Templo del Alba", 0, 6, 0, "templo"),
    ("Playa Prisma", 0, 6, 585, "playa"),
    ("Bosque Durmiente", -870, 6, 920, "bosque"),
    ("Desierto de Sal", -2090, 6, 450, "desierto"),
    ("Volcán Dormido", -1640, 6, -1230, "volcan"),
    ("Cueva de Eco", -770, 6, -2140, "cueva"),
    ("Tundra de Aurora", 760, 6, -1560, "tundra"),
    ("Pantano de Luciérnagas", 2060, 6, -915, "pantano"),
    ("Ciudad en Ruinas", 1720, 6, 475, "ruinas"),
    ("Cielo Fragmentado", 1230, 173, 2100, "cielo"),
    ("Núcleo de Sombra", -590, 6, 2120, "sombra"),
]
HERRAMIENTAS = ["Linterna", "Bobina", "Capa", "Teletransporte", "Luciernagas"]

rng = random.Random(20261217)
contador = [0]


def ref():
    contador[0] += 1
    return "RBXV07%05d" % contador[0]


def sub(padre, tag, nombre, texto=None):
    e = ET.SubElement(padre, tag, {"name": nombre})
    if texto is not None:
        e.text = str(texto)
    return e


def matriz(yaw=0.0, pitch=0.0, roll=0.0):
    cy, sy = math.cos(yaw), math.sin(yaw)
    cp, sp = math.cos(pitch), math.sin(pitch)
    cr, sr = math.cos(roll), math.sin(roll)
    # R = Ry * Rz * Rx (suficiente para decoracion)
    return [
        [cy * cr, cy * sr * cp - sy * sp, cy * sr * sp + sy * cp],
        [sr, cr * cp, -cr * sp],
        [-sy * cr, sy * sr * cp + cy * sp, -sy * sr * sp + cy * cp],
    ]


def item(padre, clase, nombre):
    e = ET.SubElement(padre, "Item", {"class": clase, "referent": ref()})
    props = ET.SubElement(e, "Properties")
    sub(props, "string", "Name", nombre)
    return e, props


def carpeta(padre, nombre):
    e, _ = item(padre, "Folder", nombre)
    return e


def parte(padre, nombre, pos, size, color, material="SmoothPlastic",
          forma="Block", yaw=0.0, pitch=0.0, roll=0.0, colision=True,
          transparencia=0.0, clase="Part"):
    e, props = item(padre, clase, nombre)
    sub(props, "bool", "Anchored", "true")
    sub(props, "bool", "CanCollide", "true" if colision else "false")
    sub(props, "bool", "CanTouch", "true")
    sub(props, "bool", "CanQuery", "true")
    sub(props, "bool", "CastShadow", "true")
    cf = sub(props, "CoordinateFrame", "CFrame")
    sub(cf, "X", "", pos[0]); sub(cf, "Y", "", pos[1]); sub(cf, "Z", "", pos[2])
    m = matriz(yaw, pitch, roll)
    for i in range(3):
        for j in range(3):
            sub(cf, "R%d%d" % (i, j), "", round(m[i][j], 6))
    v = sub(props, "Vector3", "size")
    sub(v, "X", "", size[0]); sub(v, "Y", "", size[1]); sub(v, "Z", "", size[2])
    sub(props, "Color3uint8", "Color3uint8",
        (color[0] << 16) | (color[1] << 8) | color[2])
    sub(props, "token", "Material", MAT[material])
    if clase == "Part":
        sub(props, "token", "shape", FORMA[forma])
    if transparencia:
        sub(props, "float", "Transparency", transparencia)
    return e


def luz(parte_e, color, rango=16, brillo=1.4):
    e, props = item(parte_e, "PointLight", "LuzV07")
    sub(props, "float", "Brightness", brillo)
    sub(props, "float", "Range", rango)
    c = sub(props, "Color3", "Color")
    sub(c, "R", "", color[0] / 255); sub(c, "G", "", color[1] / 255)
    sub(c, "B", "", color[2] / 255)
    return e


# Paletas por bioma: suelo, relieve, follaje, tronco, techo
PALETAS = {
    "templo": ((96, 180, 110), (120, 130, 120), (70, 170, 90), (110, 78, 50), (180, 70, 60)),
    "playa": ((240, 220, 160), (230, 205, 140), (60, 190, 110), (150, 110, 70), (70, 160, 200)),
    "bosque": ((70, 150, 80), (90, 120, 90), (40, 130, 60), (90, 62, 40), (120, 80, 50)),
    "desierto": ((238, 205, 140), (220, 180, 115), (110, 170, 90), (140, 110, 70), (200, 120, 70)),
    "volcan": ((70, 62, 66), (55, 48, 52), (200, 90, 50), (60, 45, 45), (90, 60, 60)),
    "cueva": ((95, 90, 115), (75, 70, 95), (150, 120, 255), (70, 65, 85), (110, 95, 140)),
    "tundra": ((235, 245, 250), (205, 225, 240), (90, 160, 140), (100, 75, 55), (150, 80, 70)),
    "pantano": ((80, 120, 70), (70, 100, 65), (90, 160, 80), (75, 70, 50), (100, 110, 70)),
    "ruinas": ((165, 155, 140), (140, 132, 120), (100, 150, 90), (120, 100, 80), (160, 90, 70)),
    "cielo": ((200, 230, 245), (235, 245, 255), (170, 220, 190), (150, 120, 90), (255, 180, 220)),
    "sombra": ((55, 45, 75), (45, 38, 62), (150, 80, 200), (50, 42, 60), (80, 55, 110)),
}
MAT_SUELO = {"playa": "Sand", "desierto": "Sand", "tundra": "Snow",
             "volcan": "Basalt", "cueva": "Slate", "sombra": "Slate",
             "ruinas": "Concrete", "pantano": "Mud", "cielo": "SmoothPlastic"}


def relieve(padre, cx, cy, cz, bioma, pal):
    mat = MAT_SUELO.get(bioma, "Grass")
    for i in range(16):
        ang = i / 16 * math.tau + rng.uniform(-0.1, 0.1)
        radio = rng.uniform(125, 175)
        x, z = cx + math.cos(ang) * radio, cz + math.sin(ang) * radio
        alto = rng.uniform(10, 30)
        parte(padre, "ColinaV07", (x, cy + alto / 2 - 4, z),
              (rng.uniform(45, 80), alto, rng.uniform(45, 80)),
              pal[1], mat, "Ball", yaw=rng.uniform(0, 3))
    for i in range(8):  # acantilados de wedges
        ang = rng.uniform(0, math.tau)
        radio = rng.uniform(150, 190)
        x, z = cx + math.cos(ang) * radio, cz + math.sin(ang) * radio
        parte(padre, "AcantiladoV07", (x, cy + 9, z), (26, 26, 18),
              pal[1], "Rock", clase="WedgePart", yaw=-ang)
    for i in range(10):  # playa / borde suave
        ang = i / 10 * math.tau + 0.3
        x, z = cx + math.cos(ang) * 185, cz + math.sin(ang) * 185
        parte(padre, "OrillaV07", (x, cy - 1.5, z), (70, 3, 46),
              pal[0], "Sand" if bioma not in ("tundra", "cielo") else "Snow",
              "Cylinder", yaw=ang, roll=math.pi / 2)


def arbol(padre, x, y, z, bioma, pal):
    tipo = rng.choice(["copa", "pino", "palmera", "hongo"])
    if bioma == "playa":
        tipo = "palmera"
    if bioma in ("tundra", "bosque"):
        tipo = rng.choice(["pino", "copa"])
    if bioma == "cueva":
        tipo = "hongo"
    alto = rng.uniform(9, 15)
    parte(padre, "TroncoV07", (x, y + alto / 2, z), (alto, 1.8, 1.8),
          pal[3], "Wood", "Cylinder", roll=math.pi / 2,
          pitch=rng.uniform(-0.08, 0.08))
    if tipo == "palmera":
        for i in range(6):
            ang = i / 6 * math.tau
            parte(padre, "HojaPalmeraV07",
                  (x + math.cos(ang) * 5, y + alto + 1.5, z + math.sin(ang) * 5),
                  (11, 0.5, 2.6), pal[2], "LeafyGrass", yaw=-ang,
                  pitch=0.45, colision=False)
    elif tipo == "pino":
        for nivel in range(3):
            parte(padre, "CopaPinoV07", (x, y + alto + nivel * 3.4, z),
                  (11 - nivel * 3, 5, 11 - nivel * 3), pal[2], "LeafyGrass",
                  "Ball", colision=False)
    elif tipo == "hongo":
        parte(padre, "SombreroHongoV07", (x, y + alto, z), (9, 3.5, 9),
              pal[2], "Neon", "Ball", colision=False)
    else:
        for dx, dy, dz, s in ((0, 2, 0, 11), (-4, 0, 2, 8), (4, 0.5, -2, 8)):
            parte(padre, "CopaV07", (x + dx, y + alto + dy, z + dz),
                  (s, s * 0.8, s), pal[2], "LeafyGrass", "Ball", colision=False)


def follaje(padre, cx, cy, cz, bioma, pal):
    for _ in range(20):
        ang, radio = rng.uniform(0, math.tau), rng.uniform(55, 150)
        arbol(padre, cx + math.cos(ang) * radio, cy,
              cz + math.sin(ang) * radio, bioma, pal)
    for _ in range(34):
        ang, radio = rng.uniform(0, math.tau), rng.uniform(35, 165)
        x, z = cx + math.cos(ang) * radio, cz + math.sin(ang) * radio
        clase = rng.choice(["arbusto", "flor", "roca", "hierba"])
        if clase == "arbusto":
            parte(padre, "ArbustoV07", (x, cy + 1.4, z), (4, 3, 4),
                  pal[2], "LeafyGrass", "Ball", colision=False)
        elif clase == "flor":
            parte(padre, "TalloV07", (x, cy + 1, z), (0.35, 2, 0.35),
                  (60, 160, 80), "SmoothPlastic", colision=False)
            parte(padre, "FlorV07", (x, cy + 2.3, z), (1.5, 1.5, 1.5),
                  rng.choice([(255, 120, 180), (255, 220, 90),
                              (170, 140, 255), (255, 255, 255)]),
                  "Neon", "Ball", colision=False)
        elif clase == "roca":
            parte(padre, "RocaV07", (x, cy + 1.2, z),
                  (rng.uniform(3, 6), rng.uniform(2, 4), rng.uniform(3, 6)),
                  pal[1], "Rock", "Ball", yaw=rng.uniform(0, 3))
        else:
            parte(padre, "HierbaV07", (x, cy + 1.1, z), (2.6, 2.2, 0.4),
                  pal[2], "LeafyGrass", yaw=rng.uniform(0, 3), colision=False)


def cabana(padre, x, y, z, yaw, pal, nombre="CabanaV07"):
    cos, sin = math.cos(yaw), math.sin(yaw)

    def local(dx, dy, dz):
        return (x + dx * cos - dz * sin, y + dy, z + dx * sin + dz * cos)

    madera, techo = (150, 105, 65), pal[4]
    parte(padre, nombre + "Base", local(0, 0.5, 0), (18, 1, 14),
          (130, 95, 60), "WoodPlanks", yaw=yaw)
    # paredes trasera y laterales; frontal con hueco de puerta
    parte(padre, nombre + "Pared", local(0, 5, -6.5), (18, 9, 1),
          madera, "WoodPlanks", yaw=yaw)
    for lado in (-8.5, 8.5):
        parte(padre, nombre + "Pared", local(lado, 5, 0), (1, 9, 14),
              madera, "WoodPlanks", yaw=yaw)
    for dx in (-6, 6):
        parte(padre, nombre + "Pared", local(dx, 5, 6.5), (6, 9, 1),
              madera, "WoodPlanks", yaw=yaw)
    parte(padre, nombre + "Dintel", local(0, 8.2, 6.5), (6, 2.6, 1),
          madera, "WoodPlanks", yaw=yaw)
    for lado in (-1, 1):  # techo a dos aguas
        parte(padre, nombre + "Techo", local(lado * 4.6, 11.6, 0),
              (11, 0.8, 16.5), techo, "WoodPlanks", yaw=yaw, pitch=lado * 0.62)
    parte(padre, nombre + "Chimenea", local(5.5, 13, -3), (2, 6, 2),
          (140, 80, 70), "Brick", yaw=yaw)
    ventana = parte(padre, nombre + "Ventana", local(-6, 5.5, 7.1),
                    (3.4, 3.4, 0.3), (255, 230, 160), "Glass", yaw=yaw,
                    transparencia=0.25)
    luz(ventana, (255, 220, 160), 18, 1.2)
    parte(padre, nombre + "Porche", local(0, 0.8, 10), (14, 0.7, 6),
          (140, 100, 62), "WoodPlanks", yaw=yaw)
    for dx in (-6, 6):
        parte(padre, nombre + "Poste", local(dx, 4, 12.5), (0.8, 7, 0.8),
              madera, "Wood", yaw=yaw)
    parte(padre, nombre + "Toldo", local(0, 7.8, 10.5), (15, 0.5, 7),
          techo, "Fabric", yaw=yaw, pitch=0.25)
    parte(padre, nombre + "Caja", local(7.5, 1.8, 10), (3, 3, 3),
          (165, 120, 75), "WoodPlanks", yaw=yaw + 0.4)
    parte(padre, nombre + "Barril", local(-7.5, 2, 10), (3.4, 4, 3.4),
          (130, 90, 55), "Wood", "Cylinder", roll=math.pi / 2)


def cartel(padre, nombre, x, y, z, yaw):
    parte(padre, nombre + "Poste", (x, y + 3, z), (0.7, 6, 0.7),
          (110, 78, 50), "Wood")
    parte(padre, nombre, (x, y + 7, z), (13, 4.4, 0.6),
          (70, 50, 35), "WoodPlanks", yaw=yaw)


def cofre(padre, herramienta, n, x, y, z, yaw):
    base = parte(padre, "CofreV07_%s_%d" % (herramienta, n), (x, y + 1.6, z),
                 (5, 3.2, 3.6), (140, 95, 55), "WoodPlanks", yaw=yaw)
    parte(padre, "CofreTapaV07", (x, y + 3.6, z), (5.4, 1.1, 4),
          (110, 72, 42), "Wood", yaw=yaw)
    parte(padre, "CofreBandaV07", (x, y + 2.2, z), (5.3, 0.7, 3.9),
          (255, 205, 90), "Metal", yaw=yaw, colision=False)
    gema = parte(padre, "CofreGemaV07", (x, y + 5.2, z), (1.6, 2.2, 1.6),
                 (120, 240, 255), "Neon", "Ball", colision=False)
    luz(gema, (140, 230, 255), 14, 1.1)
    return base


def main():
    arbol_xml = ET.parse(BASE)
    raiz = arbol_xml.getroot()

    def nombre(item_e):
        for p in item_e.findall("./Properties/*"):
            if p.get("name") == "Name":
                return p.text
        return "?"

    workspace = next(i for i in raiz.findall("./Item")
                     if i.get("class") == "Workspace")
    isla = next(i for i in workspace.findall("./Item")
                if nombre(i) == "IslaPrisma")
    detalle = carpeta(isla, "DetalleV07")

    n_cofre = 0
    for indice, (nom, cx, cy, cz, bioma) in enumerate(ZONAS):
        pal = PALETAS[bioma]
        zona = carpeta(detalle, "Detalle_" + bioma)
        relieve(zona, cx, cy, cz, bioma, pal)
        follaje(zona, cx, cy, cz, bioma, pal)
        # construcciones: 2 cabanas por isla (refugios en zonas duras)
        for k in range(2):
            ang = rng.uniform(0, math.tau)
            cabana(zona, cx + math.cos(ang) * 95, cy,
                   cz + math.sin(ang) * 95, rng.uniform(0, math.tau), pal,
                   "RefugioV07_" if bioma in ("volcan", "cueva", "sombra")
                   else "CabanaV07_")
        cartel(zona, "CartelZonaV07_" + bioma, cx + 28, cy, cz + 28, 0.7)
        for k in range(2):
            n_cofre += 1
            ang = rng.uniform(0, math.tau)
            cofre(zona, HERRAMIENTAS[(indice * 2 + k) % len(HERRAMIENTAS)],
                  n_cofre, cx + math.cos(ang) * 70, cy,
                  cz + math.sin(ang) * 70, rng.uniform(0, math.tau))

    # Extras del templo: tutorial, construccion y carteles con texto (script)
    extra = carpeta(detalle, "TemploExtraV07")
    cartel(extra, "CartelV07_Bienvenida", 0, 6, 42, 0)
    cartel(extra, "CartelV07_Tutorial1", -18, 6, 58, 0.3)
    cartel(extra, "CartelV07_Tutorial2", 18, 6, 74, -0.3)
    cartel(extra, "CartelV07_Tutorial3", -18, 6, 90, 0.3)
    cartel(extra, "CartelV07_Cofres", 34, 6, 42, -0.6)
    # zona de construccion: plataforma, andamios y cajas
    parte(extra, "ObraPlataformaV07", (95, 6.6, -40), (46, 1.2, 34),
          (150, 140, 125), "Concrete")
    cartel(extra, "CartelV07_Construccion", 95, 7, -18, 0)
    for dx in (-20, 20):
        for dz in (-14, 14):
            parte(extra, "AndamioPosteV07", (95 + dx, 15, -40 + dz),
                  (1, 17, 1), (160, 120, 80), "Wood")
    for nivel in (12, 20):
        parte(extra, "AndamioTablaV07", (95, nivel, -54), (44, 0.7, 3),
              (170, 130, 85), "WoodPlanks")
        parte(extra, "AndamioTablaV07", (95, nivel, -26), (44, 0.7, 3),
              (170, 130, 85), "WoodPlanks")
    for i in range(8):
        parte(extra, "ObraCajaV07",
              (82 + rng.uniform(0, 26), 8.7 + (i % 2) * 3.2,
               -48 + rng.uniform(0, 16)), (3.2, 3.2, 3.2),
              (175, 135, 90), "WoodPlanks", yaw=rng.uniform(0, 1))
    # faro y muelle en la Playa
    playa = carpeta(detalle, "FaroYMuelleV07")
    for nivel in range(6):
        parte(playa, "FaroV07", (60, 10 + nivel * 7, 700),
              (13 - nivel, 7, 13 - nivel),
              (245, 245, 245) if nivel % 2 == 0 else (220, 70, 60),
              "Concrete", "Cylinder", roll=math.pi / 2)
    lampara = parte(playa, "FaroLamparaV07", (60, 55, 700), (7, 6, 7),
                    (255, 240, 170), "Neon", "Ball", colision=False)
    luz(lampara, (255, 240, 180), 60, 2.2)
    parte(playa, "FaroTechoV07", (60, 60, 700), (10, 5, 10),
          (60, 60, 80), "Slate", clase="WedgePart")
    for i in range(9):
        parte(playa, "MuelleV07", (-40, 5.4, 760 + i * 9), (14, 0.8, 8.4),
              (140, 100, 62), "WoodPlanks")
        for lado in (-6, 6):
            parte(playa, "MuellePosteV07", (-40 + lado, 2.5, 760 + i * 9),
                  (1.2, 7, 1.2), (110, 78, 50), "Wood")

    # Version 7 y script de herramientas
    rep = next(i for i in raiz.findall("./Item")
               if i.get("class") == "ReplicatedStorage")
    for i in rep.findall("./Item"):
        if nombre(i) == "Version":
            for p in i.findall("./Properties/*"):
                if p.get("name") == "Value":
                    p.text = "7"
    sss = next(i for i in raiz.findall("./Item")
               if i.get("class") == "ServerScriptService")
    with open(SRC_HERRAMIENTAS, encoding="utf-8") as f:
        fuente = f.read()
    script_e, props = item(sss, "Script", "HerramientasServidor")
    sub(props, "ProtectedString", "Source", fuente)

    arbol_xml.write(SALIDA, encoding="utf-8", xml_declaration=True)
    with open(LUA, "w", encoding="utf-8") as f:
        f.write("-- Isla Prisma v0.7: script de herramientas y carteles.\n"
                "-- El mundo completo va en Isla-Prisma-v0.7.rbxlx (base v0.6\n"
                "-- + capa de detalle propia). Este .lua es el respaldo del\n"
                "-- sistema nuevo; los demas scripts viven dentro del .rbxlx\n"
                "-- y en src/ del repo.\n\n")
        f.write(fuente)
    print("v0.7 escrita:", SALIDA, "partes anadidas aprox:", contador[0])


if __name__ == "__main__":
    main()
