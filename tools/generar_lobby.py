#!/usr/bin/env python3
"""Lobby / Templo del Alba ultradetallado, estilo aprendido de xd.rbxl.

Tecnicas replicadas (modelos 100% propios, sin copiar assets ni scripts):
paleta apagada madera/verde, paredes de tablones segmentados con vigas,
follaje de muchas piezas pequenas Grass, muebles (mesas, sillas, camas,
chimenea), antorchas con Fire, cercas, carteles, iluminacion con
Atmosphere/Bloom/SunRays/DepthOfField y pocas luces.
Limitacion: Terrain voxel no se genera fiable en .rbxlx por codigo; el
relieve se simula con capas organicas de partes.
"""
import math
import os
import random
import xml.etree.ElementTree as ET

SALIDA = os.path.expanduser("~/workspace/your_files/Isla-Prisma-Lobby.rbxlx")
SRC = os.path.join(os.path.dirname(__file__), "..", "src",
                   "ServerScriptService", "HerramientasServidor.server.lua")
MAT = {"Plastic": 256, "SmoothPlastic": 272, "Neon": 288, "Wood": 512,
       "WoodPlanks": 528, "Marble": 784, "Basalt": 788, "Slate": 800,
       "Concrete": 816, "Brick": 848, "Cobblestone": 880, "Rock": 896,
       "Sandstone": 912, "Metal": 1088, "Grass": 1280, "LeafyGrass": 1284,
       "Sand": 1296, "Fabric": 1312, "Glass": 1568}
FORMA = {"Ball": 0, "Block": 1, "Cylinder": 2}
MADERA = (108, 88, 75)
MADERA_OSCURA = (86, 66, 52)
VERDE = (127, 142, 100)
VERDE_OSCURO = (92, 118, 78)
PIEDRA = (150, 145, 135)
rng = random.Random(777)
contador = [0]


def ref():
    contador[0] += 1
    return "RBXLOB%05d" % contador[0]


def sub(padre, tag, nombre, texto=None):
    e = ET.SubElement(padre, tag, {"name": nombre})
    if texto is not None:
        e.text = str(texto)
    return e


def matriz(yaw=0.0, pitch=0.0, roll=0.0):
    cy, sy = math.cos(yaw), math.sin(yaw)
    cp, sp = math.cos(pitch), math.sin(pitch)
    cr, sr = math.cos(roll), math.sin(roll)
    return [[cy * cr, cy * sr * cp - sy * sp, cy * sr * sp + sy * cp],
            [sr, cr * cp, -cr * sp],
            [-sy * cr, sy * sr * cp + cy * sp, -sy * sr * sp + cy * cp]]


def item(padre, clase, nombre):
    e = ET.SubElement(padre, "Item", {"class": clase, "referent": ref()})
    props = ET.SubElement(e, "Properties")
    sub(props, "string", "Name", nombre)
    return e, props


def parte(padre, nombre, pos, size, color, material="Wood", forma="Block",
          yaw=0.0, pitch=0.0, roll=0.0, colision=True, transparencia=0.0,
          clase="Part"):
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


def luz(parte_e, color=(255, 200, 130), rango=18, brillo=1.3):
    e, props = item(parte_e, "PointLight", "LuzLobby")
    sub(props, "float", "Brightness", brillo)
    sub(props, "float", "Range", rango)
    c = sub(props, "Color3", "Color")
    sub(c, "R", "", color[0] / 255); sub(c, "G", "", color[1] / 255)
    sub(c, "B", "", color[2] / 255)


def fuego(parte_e):
    e, props = item(parte_e, "Fire", "FuegoLobby")
    sub(props, "float", "Heat", 6)
    sub(props, "float", "Size", 4)
    c = sub(props, "Color3", "Color")
    sub(c, "R", "", 1); sub(c, "G", "", 0.55); sub(c, "B", "", 0.15)
    c2 = sub(props, "Color3", "SecondaryColor")
    sub(c2, "R", "", 1); sub(c2, "G", "", 0.85); sub(c2, "B", "", 0.4)


def antorcha(padre, x, y, z):
    parte(padre, "AntorchaPoste", (x, y + 2.6, z), (0.55, 5.2, 0.55),
          MADERA_OSCURA, "Wood")
    cabeza = parte(padre, "AntorchaCabeza", (x, y + 5.6, z), (1.1, 1.3, 1.1),
                   (90, 60, 40), "Wood", colision=False)
    fuego(cabeza)
    luz(cabeza, rango=20)


def arbol(padre, x, y, z, tipo="pino"):
    alto = rng.uniform(11, 17)
    for i in range(4):  # tronco segmentado
        parte(padre, "Tronco", (x + rng.uniform(-0.3, 0.3),
                                y + (i + 0.5) * alto / 4, z),
              (1.7 - i * 0.25, alto / 4 + 0.3, 1.7 - i * 0.25),
              MADERA_OSCURA, "Wood", "Cylinder", roll=math.pi / 2)
    if tipo == "pino":
        for nivel in range(5):
            s = 12 - nivel * 1.9
            for _ in range(4):
                parte(padre, "RamaPino",
                      (x + rng.uniform(-2, 2), y + alto * 0.55 + nivel * 2.6,
                       z + rng.uniform(-2, 2)),
                      (s * rng.uniform(0.7, 1), rng.uniform(1.2, 2.2),
                       s * rng.uniform(0.7, 1)),
                      VERDE if nivel % 2 else VERDE_OSCURO, "Grass",
                      "Ball", colision=False)
    else:  # arce: copa de muchas piezas pequenas
        for _ in range(22):
            ang, radio = rng.uniform(0, math.tau), rng.uniform(0, 6)
            parte(padre, "HojaArce",
                  (x + math.cos(ang) * radio,
                   y + alto + rng.uniform(-1, 4.5),
                   z + math.sin(ang) * radio),
                  (rng.uniform(2.4, 4.4), rng.uniform(1.2, 2.4),
                   rng.uniform(2.4, 4.4)),
                  rng.choice([VERDE, VERDE_OSCURO, (150, 160, 105)]),
                  "Grass", "Ball", colision=False)


def arbusto(padre, x, y, z):
    for _ in range(5):
        parte(padre, "Arbusto", (x + rng.uniform(-1.6, 1.6),
                                 y + rng.uniform(0.8, 2),
                                 z + rng.uniform(-1.6, 1.6)),
              (rng.uniform(2, 3.6), rng.uniform(1.2, 2), rng.uniform(2, 3.6)),
              rng.choice([VERDE, VERDE_OSCURO]), "Grass", "Ball",
              colision=False)


def mesa(padre, x, y, z, yaw):
    parte(padre, "Mesa", (x, y + 2.6, z), (7, 0.5, 4), MADERA, "WoodPlanks",
          yaw=yaw)
    for dx in (-3, 3):
        for dz in (-1.5, 1.5):
            parte(padre, "MesaPata",
                  (x + dx * math.cos(yaw) - dz * math.sin(yaw), y + 1.3,
                   z + dx * math.sin(yaw) + dz * math.cos(yaw)),
                  (0.5, 2.6, 0.5), MADERA_OSCURA, "Wood")


def silla(padre, x, y, z, yaw):
    parte(padre, "Silla", (x, y + 1.6, z), (2.2, 0.4, 2.2), MADERA,
          "WoodPlanks", yaw=yaw)
    parte(padre, "SillaRespaldo",
          (x - math.sin(yaw) * 1, y + 3.1, z - math.cos(yaw) * 1),
          (2.2, 3, 0.4), MADERA, "WoodPlanks", yaw=yaw)


def cabana(padre, x, y, z, yaw, nombre):
    cos, sin = math.cos(yaw), math.sin(yaw)

    def L(dx, dy, dz):
        return (x + dx * cos - dz * sin, y + dy, z + dx * sin + dz * cos)

    parte(padre, nombre + "Suelo", L(0, 0.4, 0), (24, 0.8, 18),
          (134, 105, 82), "WoodPlanks", yaw=yaw)
    # paredes de tablones segmentados con vigas (tecnica de xd.rbxl)
    for dz, largo in ((-8.7, 24), (8.7, 24)):
        for i in range(6):
            dx = -10 + i * 4
            if dz > 0 and abs(dx) < 3:
                continue  # puerta
            parte(padre, nombre + "Tablon", L(dx, 5, dz), (3.9, 9.2, 0.6),
                  MADERA, "WoodPlanks", yaw=yaw)
        parte(padre, nombre + "Viga", L(0, 9.8, dz), (24.6, 1, 1),
              MADERA_OSCURA, "Wood", yaw=yaw)
        parte(padre, nombre + "VigaBaja", L(0, 1.2, dz), (24.6, 1, 1),
              MADERA_OSCURA, "Wood", yaw=yaw)
    for dx in (-11.7, 11.7):
        for i in range(4):
            parte(padre, nombre + "Tablon", L(dx, 5, -6.4 + i * 4.3),
                  (0.6, 9.2, 4.2), MADERA, "WoodPlanks", yaw=yaw)
    for dx in (-11.7, 11.7):
        for dz in (-8.7, 8.7):
            parte(padre, nombre + "Esquina", L(dx, 5, dz), (1.3, 10, 1.3),
                  MADERA_OSCURA, "Wood", yaw=yaw)
    # techo a dos aguas de tablones + cumbrera
    for lado in (-1, 1):
        for i in range(5):
            parte(padre, nombre + "Techo",
                  L(lado * (2.2 + i * 2.6), 14.6 - i * 1.55, 0),
                  (3.4, 0.55, 21), (104, 78, 60), "WoodPlanks", yaw=yaw,
                  pitch=lado * 0.54)
    parte(padre, nombre + "Cumbrera", L(0, 16.2, 0), (2, 1, 21.5),
          MADERA_OSCURA, "Wood", yaw=yaw)
    parte(padre, nombre + "Chimenea", L(7, 15, -4), (2.4, 8, 2.4),
          (140, 95, 80), "Brick", yaw=yaw)
    # ventanas con marco y luz calida
    for dx in (-7, 7):
        parte(padre, nombre + "Marco", L(dx, 6, 9.05), (4.4, 4.4, 0.35),
              MADERA_OSCURA, "Wood", yaw=yaw)
        v = parte(padre, nombre + "Ventana", L(dx, 6, 9.15), (3.6, 3.6, 0.2),
                  (255, 228, 165), "Glass", yaw=yaw, transparencia=0.2)
        luz(v, rango=16)
    # porche con postes, baranda y escalon
    parte(padre, nombre + "Porche", L(0, 0.9, 12.5), (20, 0.7, 7),
          (134, 105, 82), "WoodPlanks", yaw=yaw)
    for dx in (-9, -3, 3, 9):
        parte(padre, nombre + "Poste", L(dx, 5, 15.6), (0.8, 8.4, 0.8),
              MADERA_OSCURA, "Wood", yaw=yaw)
    parte(padre, nombre + "TechoPorche", L(0, 9.6, 12.8), (21, 0.5, 8.5),
          (104, 78, 60), "WoodPlanks", yaw=yaw, pitch=0.22)
    for dx in (-6.5, 6.5):
        parte(padre, nombre + "Baranda", L(dx, 3.4, 15.6), (6, 0.5, 0.5),
              MADERA, "Wood", yaw=yaw)
    # interior: mesa, sillas, cama, chimenea interior
    mesa(padre, *L(-5, 0.8, -2), yaw)
    silla(padre, *L(-5, 0.8, 1.6), yaw + math.pi)
    silla(padre, *L(-5, 0.8, -5.6), yaw)
    parte(padre, nombre + "Cama", L(7.5, 1.6, -5), (5, 1.4, 9),
          (120, 90, 70), "WoodPlanks", yaw=yaw)
    parte(padre, nombre + "Colcha", L(7.5, 2.5, -3.6), (4.6, 0.5, 6),
          (170, 80, 80), "Fabric", yaw=yaw)
    parte(padre, nombre + "Almohada", L(7.5, 2.6, -8), (3.6, 0.7, 2),
          (240, 238, 230), "Fabric", yaw=yaw)
    parte(padre, nombre + "Hogar", L(10.6, 3, 3), (2, 6, 6),
          (130, 100, 90), "Brick", yaw=yaw)
    brasa = parte(padre, nombre + "Brasa", L(9.4, 1.6, 3), (1.2, 1.4, 3),
                  (255, 140, 60), "Neon", yaw=yaw, colision=False)
    fuego(brasa)
    luz(brasa, rango=18)


def cerca(padre, x1, z1, x2, z2, y):
    dist = math.hypot(x2 - x1, z2 - z1)
    n = max(2, int(dist / 6))
    yaw = math.atan2(z2 - z1, x2 - x1)
    for i in range(n + 1):
        x = x1 + (x2 - x1) * i / n
        z = z1 + (z2 - z1) * i / n
        parte(padre, "CercaPoste", (x, y + 2, z), (0.6, 4, 0.6),
              MADERA_OSCURA, "Wood")
    for alto in (1.6, 3.2):
        parte(padre, "CercaRiel", ((x1 + x2) / 2, y + alto, (z1 + z2) / 2),
              (dist, 0.45, 0.45), MADERA, "Wood", yaw=-yaw)


def cartel(padre, nombre, x, y, z, yaw):
    for dx in (-5, 5):
        parte(padre, nombre + "Poste",
              (x + dx * math.cos(yaw), y + 4, z + dx * math.sin(yaw)),
              (0.8, 8, 0.8), MADERA_OSCURA, "Wood")
    parte(padre, nombre, (x, y + 8.6, z), (15, 5, 0.7),
          (92, 70, 52), "WoodPlanks", yaw=yaw)
    parte(padre, nombre + "Marco", (x, y + 11.4, z), (15.6, 0.7, 0.9),
          MADERA_OSCURA, "Wood", yaw=yaw)


def cofre(padre, herramienta, n, x, y, z, yaw):
    parte(padre, "CofreV07_%s_%d" % (herramienta, n), (x, y + 1.6, z),
          (5, 3.2, 3.6), (140, 95, 55), "WoodPlanks", yaw=yaw)
    parte(padre, "CofreTapaV07", (x, y + 3.6, z), (5.4, 1.1, 4),
          (110, 72, 42), "Wood", yaw=yaw)
    parte(padre, "CofreBandaV07", (x, y + 2.2, z), (5.3, 0.7, 3.9),
          (255, 205, 90), "Metal", yaw=yaw, colision=False)
    gema = parte(padre, "CofreGemaV07", (x, y + 5.4, z), (1.6, 2.2, 1.6),
                 (120, 240, 255), "Neon", "Ball", colision=False)
    luz(gema, (140, 230, 255), 14, 1.1)


def efecto_luz(padre, clase, nombre, props):
    e, p = item(padre, clase, nombre)
    for tag, nom, val in props:
        if tag == "Color3":
            c = sub(p, "Color3", nom)
            sub(c, "R", "", val[0]); sub(c, "G", "", val[1]); sub(c, "B", "", val[2])
        else:
            sub(p, tag, nom, val)
    return e


def main():
    raiz = ET.Element("roblox", {"version": "4"})
    ws, wsp = item(raiz, "Workspace", "Workspace")
    sub(wsp, "bool", "StreamingEnabled", "true")
    sub(wsp, "int", "StreamingMinRadius", 64)
    sub(wsp, "int", "StreamingTargetRadius", 360)
    isla, _ = item(ws, "Folder", "IslaPrisma")
    detalle, _ = item(isla, "Folder", "DetalleV07")
    lobby, _ = item(detalle, "Folder", "LobbyTemploDelAlba")

    # Isla con relieve en capas organicas (simulacion de terreno)
    for radio, alto, color, mat in ((210, 10, (96, 84, 70), "Rock"),
                                    (185, 14, (120, 140, 95), "Grass"),
                                    (160, 18, VERDE, "Grass"),
                                    (132, 22, (140, 155, 110), "Grass")):
        parte(lobby, "EstratoLobby", (0, alto / 2 - 8, 0),
              (alto, radio * 2, radio * 2), color, mat, "Cylinder",
              roll=math.pi / 2)
    for i in range(26):  # colinas del borde
        ang = i / 26 * math.tau + rng.uniform(-0.08, 0.08)
        radio = rng.uniform(140, 175)
        alto = rng.uniform(12, 34)
        parte(lobby, "ColinaLobby",
              (math.cos(ang) * radio, alto / 2 - 2, math.sin(ang) * radio),
              (rng.uniform(42, 72), alto, rng.uniform(42, 72)),
              rng.choice([VERDE, VERDE_OSCURO, (135, 150, 105)]),
              "Grass", "Ball")
    for i in range(14):  # acantilados
        ang = rng.uniform(0, math.tau)
        parte(lobby, "AcantiladoLobby",
              (math.cos(ang) * 188, 6, math.sin(ang) * 188), (30, 30, 20),
              (125, 118, 108), "Rock", clase="WedgePart", yaw=-ang)
    # oceano y espuma
    parte(lobby, "OceanoLobby", (0, -3, 0), (3, 900, 900),
          (52, 140, 170), "Glass", "Cylinder", roll=math.pi / 2,
          transparencia=0.35, colision=False)
    for i in range(30):
        ang = i / 30 * math.tau
        parte(lobby, "EspumaLobby",
              (math.cos(ang) * 205, -0.8, math.sin(ang) * 205),
              (46, 1.2, 10), (245, 250, 250), "SmoothPlastic", "Ball",
              yaw=-ang, transparencia=0.3, colision=False)
    # plaza central de piedra con patron
    for anillo, radio in enumerate((16, 30, 44, 58)):
        n = 14 + anillo * 8
        for i in range(n):
            ang = i / n * math.tau
            parte(lobby, "PlazaPiedra",
                  (math.cos(ang) * radio, 14.3, math.sin(ang) * radio),
                  (11, 0.7, 11),
                  (168, 160, 148) if (i + anillo) % 2 else (150, 142, 130),
                  "Cobblestone", yaw=-ang)
    parte(lobby, "PlazaCentro", (0, 14.3, 0), (1.4, 30, 30),
          (175, 168, 155), "Marble", "Cylinder", roll=math.pi / 2)
    # caminos de piedra a las cabanas
    for ang in (0.6, 2.2, 3.8, 5.4):
        for paso in range(9):
            radio = 66 + paso * 8
            parte(lobby, "CaminoPiedra",
                  (math.cos(ang) * radio + rng.uniform(-1, 1), 14.2,
                   math.sin(ang) * radio + rng.uniform(-1, 1)),
                  (6.5, 0.6, 5), (160, 152, 140), "Cobblestone",
                  yaw=-ang + rng.uniform(-0.15, 0.15))
    Y = 14
    # templo del Cristal Madre
    for nivel in range(4):
        parte(lobby, "TemploEscalon", (0, Y + nivel * 1.6, -52 + nivel * 3),
              (64 - nivel * 8, 1.6, 10), (170, 162, 150), "Marble")
    for dx in (-24, -12, 12, 24):
        parte(lobby, "TemploColumna", (dx, Y + 17, -58), (4.5, 30, 4.5),
              (225, 220, 208), "Marble", "Cylinder", roll=math.pi / 2)
        parte(lobby, "TemploCapitel", (dx, Y + 32.8, -58), (6.5, 2, 6.5),
              (200, 192, 175), "Marble")
    parte(lobby, "TemploTecho", (0, Y + 36, -58), (62, 3, 26),
          (150, 90, 70), "Brick")
    parte(lobby, "TemploFronton", (0, Y + 41, -58), (44, 8, 22),
          (170, 162, 150), "Marble", clase="WedgePart")
    altar = parte(lobby, "AltarLobby", (0, Y + 4, -52), (12, 8, 12),
                  (190, 182, 168), "Marble")
    cristal = parte(lobby, "CristalMadre", (0, Y + 17, -52), (7, 15, 7),
                    (120, 240, 255), "Neon", "Ball", colision=False)
    luz(cristal, (140, 230, 255), 55, 2.4)
    for i in range(8):
        ang = i / 8 * math.tau
        parte(lobby, "FragmentoMadre",
              (math.cos(ang) * 11, Y + 14 + (i % 3) * 3,
               -52 + math.sin(ang) * 11), (2, 3.4, 2),
              (150, 235, 255), "Neon", "Ball", colision=False)
    for dx in (-30, 30):
        antorcha(lobby, dx, Y, -40)
    # cabanas de rescatistas y tiendas
    cabana(lobby, -95, Y, 55, 0.7, "CabanaRescatista1")
    cabana(lobby, 95, Y, 55, -0.7, "CabanaRescatista2")
    cabana(lobby, -105, Y, -55, 2.2, "TiendaPrisma")
    cabana(lobby, 105, Y, -55, -2.2, "TallerPrisma")
    # puestos de mercado
    for x, z, yaw, color in ((-45, 78, 0.2, (200, 90, 80)),
                             (45, 78, -0.2, (80, 150, 190)),
                             (0, 98, 0, (230, 180, 80))):
        parte(lobby, "PuestoMesa", (x, Y + 3, z), (16, 1, 7), MADERA,
              "WoodPlanks", yaw=yaw)
        for dx in (-7, 7):
            parte(lobby, "PuestoPoste",
                  (x + dx * math.cos(yaw), Y + 6, z + dx * math.sin(yaw)),
                  (0.8, 12, 0.8), MADERA_OSCURA, "Wood")
        for i in range(4):
            parte(lobby, "PuestoToldo",
                  (x + (-6 + i * 4) * math.cos(yaw), Y + 12.4,
                   z + (-6 + i * 4) * math.sin(yaw)), (4.2, 0.5, 10),
                  color if i % 2 else (245, 240, 230), "Fabric", yaw=yaw,
                  pitch=0.18)
        for i in range(6):
            parte(lobby, "PuestoCristal",
                  (x - 6 + i * 2.4, Y + 4.4, z), (1.4, 2, 1.4),
                  rng.choice([(120, 240, 255), (255, 215, 90),
                              (200, 150, 255)]), "Neon", "Ball",
                  colision=False)
    # follaje denso
    for _ in range(46):
        ang, radio = rng.uniform(0, math.tau), rng.uniform(78, 150)
        x, z = math.cos(ang) * radio, math.sin(ang) * radio
        if abs(z + 52) < 30 and abs(x) < 45:
            continue
        arbol(lobby, x, Y, z, rng.choice(["pino", "arce"]))
    for _ in range(70):
        ang, radio = rng.uniform(0, math.tau), rng.uniform(62, 155)
        arbusto(lobby, math.cos(ang) * radio, Y, math.sin(ang) * radio)
    for _ in range(90):
        ang, radio = rng.uniform(0, math.tau), rng.uniform(60, 158)
        x, z = math.cos(ang) * radio, math.sin(ang) * radio
        parte(lobby, "HierbaLobby", (x, Y + 0.9, z), (2.2, 1.8, 0.35),
              rng.choice([VERDE, VERDE_OSCURO]), "Grass",
              yaw=rng.uniform(0, 3), colision=False)
        if rng.random() < 0.4:
            parte(lobby, "FlorLobby", (x, Y + 2, z), (1.2, 1.2, 1.2),
                  rng.choice([(255, 150, 190), (255, 225, 120),
                              (200, 170, 255)]), "Neon", "Ball",
                  colision=False)
    for _ in range(36):
        ang, radio = rng.uniform(0, math.tau), rng.uniform(70, 170)
        parte(lobby, "RocaLobby", (math.cos(ang) * radio, Y + 1,
                                   math.sin(ang) * radio),
              (rng.uniform(3, 7), rng.uniform(2, 4.5), rng.uniform(3, 7)),
              (140, 135, 128), "Rock", "Ball", yaw=rng.uniform(0, 3))
    # cercas, antorchas de plaza, bancos y farolas
    cerca(lobby, -70, 110, -25, 128, Y)
    cerca(lobby, 25, 128, 70, 110, Y)
    cerca(lobby, -130, 20, -118, 80, Y)
    cerca(lobby, 118, 80, 130, 20, Y)
    for i in range(8):
        ang = i / 8 * math.tau + 0.4
        antorcha(lobby, math.cos(ang) * 62, Y, math.sin(ang) * 62)
    for x, z, yaw in ((-38, 30, 0.8), (38, 30, -0.8), (-38, -18, 2.2),
                      (38, -18, -2.2)):
        parte(lobby, "BancoLobby", (x, Y + 1.8, z), (9, 0.6, 3), MADERA,
              "WoodPlanks", yaw=yaw)
        parte(lobby, "BancoRespaldo", (x, Y + 3.6, z), (9, 2.6, 0.5),
              MADERA, "WoodPlanks", yaw=yaw)
    # zona de construccion / tutorial
    parte(lobby, "ObraPlataformaLobby", (78, Y + 0.6, 118), (42, 1.2, 30),
          (155, 148, 138), "Concrete")
    for dx in (-19, 19):
        for dz in (-13, 13):
            parte(lobby, "AndamioPosteLobby", (78 + dx, Y + 9, 118 + dz),
                  (1, 17, 1), (160, 120, 80), "Wood")
    for nivel in (Y + 9, Y + 16):
        parte(lobby, "AndamioTablaLobby", (78, nivel, 105), (40, 0.7, 3),
              (170, 130, 85), "WoodPlanks")
    for i in range(9):
        parte(lobby, "ObraCajaLobby",
              (66 + rng.uniform(0, 24), Y + 2.8 + (i % 2) * 3.2,
               110 + rng.uniform(0, 14)), (3.2, 3.2, 3.2),
              (175, 135, 90), "WoodPlanks", yaw=rng.uniform(0, 1))
    # carteles y cofres (los lee HerramientasServidor)
    cartel(lobby, "CartelV07_Bienvenida", 0, Y, 66, 0)
    cartel(lobby, "CartelV07_Tutorial1", -24, Y, 84, 0.3)
    cartel(lobby, "CartelV07_Tutorial2", 24, Y, 96, -0.3)
    cartel(lobby, "CartelV07_Tutorial3", -24, Y, 108, 0.3)
    cartel(lobby, "CartelV07_Cofres", 52, Y, 62, -0.6)
    cartel(lobby, "CartelV07_Construccion", 78, Y, 96, 0)
    herramientas = ["Linterna", "Bobina", "Capa", "Teletransporte",
                    "Luciernagas"]
    for i, h in enumerate(herramientas):
        ang = i / len(herramientas) * math.tau + 0.9
        cofre(lobby, h, 100 + i, math.cos(ang) * 52, Y,
              math.sin(ang) * 52, -ang)
    # spawn
    spawn, sprops = item(lobby, "SpawnLocation", "SpawnLobby")
    sub(sprops, "bool", "Anchored", "true")
    sub(sprops, "bool", "CanCollide", "true")
    cf = sub(sprops, "CoordinateFrame", "CFrame")
    sub(cf, "X", "", 0); sub(cf, "Y", "", Y + 1); sub(cf, "Z", "", 34)
    for i in range(3):
        for j in range(3):
            sub(cf, "R%d%d" % (i, j), "", 1 if i == j else 0)
    v = sub(sprops, "Vector3", "size")
    sub(v, "X", "", 12); sub(v, "Y", "", 1); sub(v, "Z", "", 12)
    sub(sprops, "Color3uint8", "Color3uint8", (120 << 16) | (200 << 8) | 190)
    sub(sprops, "token", "Material", MAT["Marble"])
    sub(sprops, "bool", "Neutral", "true")

    # iluminacion estilo xd.rbxl (valores de tecnica, no assets)
    lighting, lprops = item(raiz, "Lighting", "Lighting")
    sub(lprops, "float", "Brightness", 2)
    sub(lprops, "float", "ClockTime", 15.5)
    sub(lprops, "bool", "GlobalShadows", "true")
    for nom, val in (("Ambient", (0.42, 0.44, 0.46)),
                     ("OutdoorAmbient", (0.45, 0.47, 0.48))):
        c = sub(lprops, "Color3", nom)
        sub(c, "R", "", val[0]); sub(c, "G", "", val[1]); sub(c, "B", "", val[2])
    efecto_luz(lighting, "Atmosphere", "Atmosphere",
               [("float", "Density", 0.225), ("float", "Offset", 0.25),
                ("Color3", "Color", (0.78, 0.78, 0.78)),
                ("Color3", "Decay", (0.42, 0.44, 0.49)),
                ("float", "Glare", 1), ("float", "Haze", 1)])
    efecto_luz(lighting, "BloomEffect", "Bloom",
               [("float", "Intensity", 1), ("float", "Size", 24),
                ("float", "Threshold", 2)])
    efecto_luz(lighting, "SunRaysEffect", "SunRays",
               [("float", "Intensity", 0.01), ("float", "Spread", 0.1)])
    efecto_luz(lighting, "DepthOfFieldEffect", "DepthOfField",
               [("float", "FarIntensity", 0.1), ("float", "NearIntensity", 0.75),
                ("float", "FocusDistance", 0.05),
                ("float", "InFocusRadius", 30)])
    efecto_luz(lighting, "Sky", "Sky", [])
    sss, _ = item(raiz, "ServerScriptService", "ServerScriptService")
    with open(SRC, encoding="utf-8") as f:
        fuente = f.read()
    script_e, props = item(sss, "Script", "HerramientasServidor")
    sub(props, "ProtectedString", "Source", fuente)
    ET.ElementTree(raiz).write(SALIDA, encoding="utf-8", xml_declaration=True)
    print("lobby escrito:", SALIDA, "items aprox:", contador[0])


if __name__ == "__main__":
    main()
