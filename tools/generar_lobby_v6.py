#!/usr/bin/env python3
"""Lobby v6 / Templo del Alba: ultradetalle con proposito.

Santiago probo el lobby v1 y dijo «buen comienzo pero te falta vastnte»:
suelo gris plano, arboles-bola, cabanas desordenadas, follaje escaso.
Esta version corrige eso con modelos 100% propios (tecnicas si, assets no):
terreno con funcion de altura e hierba verde variada, caminos trazados,
arboles con ramas y copas por capas, cabanas alineadas con tejas por
filas, templo monumental con estatuas, props densos y luz de atardecer.
Limitacion: Terrain voxel no se genera fiable en .rbxlx por codigo; el
relieve se simula con una malla de baldosas organicas con altura suave.
"""
import math
import os
import random
import xml.etree.ElementTree as ET

BASE = os.path.dirname(__file__)
SALIDA = os.path.expanduser("~/workspace/your_files/Isla-Prisma-Lobby-v6.rbxlx")
PREVIEW = os.path.expanduser(
    "~/workspace/your_files/Isla-Prisma-Lobby-v6-vista-previa.png")
SCRIPTS = [
    ("HerramientasServidor",
     os.path.join(BASE, "..", "src", "ServerScriptService",
                  "HerramientasServidor.server.lua")),
    ("LobbyAmbiente",
     os.path.join(BASE, "..", "src", "ServerScriptService",
                  "LobbyAmbiente.server.lua")),
]
MAT = {"Plastic": 256, "SmoothPlastic": 272, "Neon": 288, "Wood": 512,
       "WoodPlanks": 528, "Marble": 784, "Basalt": 788, "Slate": 800,
       "Concrete": 816, "Brick": 848, "Cobblestone": 880, "Rock": 896,
       "Sandstone": 912, "Metal": 1088, "Grass": 1280, "LeafyGrass": 1284,
       "Sand": 1296, "Fabric": 1312, "Glass": 1568}
FORMA = {"Ball": 0, "Block": 1, "Cylinder": 2}
rng = random.Random(20261217)
contador = [0]
registro = []  # (x, y, z, sx, sy, sz, color) para la vista previa
ARBOLES_POS = []  # (x, z, tipo) para el acercamiento de la vista previa

# Paleta viva y calida (la v1 era gris-azulada y apagada)
HIERBAS = [(96, 170, 76), (101, 175, 79), (91, 164, 72), (106, 180, 83),
           (98, 172, 82), (103, 177, 86)]
HOJAS = [(74, 148, 66), (92, 166, 74), (64, 132, 60), (110, 178, 82),
         (140, 186, 92), (88, 156, 96)]
HOJAS_OTONO = [(196, 132, 62), (214, 158, 72), (178, 108, 56)]
MADERA = (146, 108, 74)
MADERA_OSCURA = (104, 74, 50)
MADERA_CLARA = (176, 138, 96)
PIEDRA = (176, 168, 154)
PIEDRA_OSCURA = (138, 130, 118)
ARENA = (238, 214, 160)


def ref():
    contador[0] += 1
    return "RBXLV6%05d" % contador[0]


def sub(padre, tag, nombre, texto=None):
    e = ET.SubElement(padre, tag, {"name": nombre})
    if texto is not None:
        e.text = str(texto)
    return e


def matriz(yaw=0.0, pitch=0.0, roll=0.0):
    """Rotacion Ry(yaw) * Rx(pitch) * Rz(roll), ejes locales X/Y/Z."""
    cy, sy = math.cos(yaw), math.sin(yaw)
    cp, sp = math.cos(pitch), math.sin(pitch)
    cr, sr = math.cos(roll), math.sin(roll)
    ry = [[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]]
    rx = [[1, 0, 0], [0, cp, -sp], [0, sp, cp]]
    rz = [[cr, -sr, 0], [sr, cr, 0], [0, 0, 1]]

    def mul(a, b):
        return [[sum(a[i][k] * b[k][j] for k in range(3))
                 for j in range(3)] for i in range(3)]
    return mul(ry, mul(rx, rz))


def item(padre, clase, nombre):
    e = ET.SubElement(padre, "Item", {"class": clase, "referent": ref()})
    props = ET.SubElement(e, "Properties")
    sub(props, "string", "Name", nombre)
    return e, props


def parte(padre, nombre, pos, size, color, material="Wood", forma="Block",
          yaw=0.0, pitch=0.0, roll=0.0, colision=True, transparencia=0.0,
          clase="Part", sombra=True):
    e, props = item(padre, clase, nombre)
    sub(props, "bool", "Anchored", "true")
    sub(props, "bool", "CanCollide", "true" if colision else "false")
    sub(props, "bool", "CanTouch", "true")
    sub(props, "bool", "CanQuery", "true")
    sub(props, "bool", "CastShadow", "true" if sombra else "false")
    cf = sub(props, "CoordinateFrame", "CFrame")
    sub(cf, "X", "", round(pos[0], 3))
    sub(cf, "Y", "", round(pos[1], 3))
    sub(cf, "Z", "", round(pos[2], 3))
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
    registro.append((pos[0], pos[1], pos[2], size[0], size[1], size[2], color, nombre))
    return e


def luz(parte_e, color=(255, 196, 120), rango=20, brillo=1.4):
    e, props = item(parte_e, "PointLight", "LuzLobbyV2")
    sub(props, "float", "Brightness", brillo)
    sub(props, "float", "Range", rango)
    c = sub(props, "Color3", "Color")
    sub(c, "R", "", color[0] / 255); sub(c, "G", "", color[1] / 255)
    sub(c, "B", "", color[2] / 255)
    return e


def fuego(parte_e, tamano=4.0):
    e, props = item(parte_e, "Fire", "FuegoLobbyV2")
    sub(props, "float", "Heat", 7)
    sub(props, "float", "Size", tamano)
    c = sub(props, "Color3", "Color")
    sub(c, "R", "", 1); sub(c, "G", "", 0.52); sub(c, "B", "", 0.14)
    c2 = sub(props, "Color3", "SecondaryColor")
    sub(c2, "R", "", 1); sub(c2, "G", "", 0.86); sub(c2, "B", "", 0.42)


def humo(parte_e):
    e, props = item(parte_e, "Smoke", "HumoLobbyV2")
    sub(props, "float", "Opacity", 0.32)
    sub(props, "float", "RiseVelocity", 3.2)
    sub(props, "float", "Size", 3.5)
    c = sub(props, "Color3", "Color")
    sub(c, "R", "", 0.92); sub(c, "G", "", 0.92); sub(c, "B", "", 0.94)


def particulas(parte_e, color=(160, 240, 255), rate=14, tamano=0.55):
    e, props = item(parte_e, "ParticleEmitter", "ParticulasLobbyV2")
    sub(props, "float", "Rate", rate)
    sub(props, "bool", "Enabled", "true")
    sec = sub(props, "ColorSequence", "Color")
    for t, col in ((0, color), (1, (255, 255, 255))):
        kp = ET.SubElement(sec, "ColorSequenceKeypoint")
        sub(kp, "Time", "", t)
        c = sub(kp, "Value", "")
        sub(c, "R", "", col[0] / 255); sub(c, "G", "", col[1] / 255)
        sub(c, "B", "", col[2] / 255)
    ns = sub(props, "NumberSequence", "Size")
    for t, val in ((0, tamano), (1, 0.05)):
        kp = ET.SubElement(ns, "NumberSequenceKeypoint")
        sub(kp, "Time", "", t)
        sub(kp, "Value", "", val)
        sub(kp, "Envelope", "", 0)
    nr = sub(props, "NumberRange", "Lifetime")
    sub(nr, "Min", "", 1.4); sub(nr, "Max", "", 2.8)
    sub(props, "float", "Speed", 3)
    v = sub(props, "Vector2", "SpreadAngle")
    sub(v, "X", "", 180); sub(v, "Y", "", 180)


def particulas_v6(parte_e, color=(170, 230, 255), rate=16, tamano=0.4,
                  velocidad=8, aceleracion=(0, -18, 0), vida=(0.7, 1.3),
                  direccion=(0, 1, 0), dispersion=18):
    """Chorros y polen con direccion/gravedad (fuente, mariposas)."""
    e, props = item(parte_e, "ParticleEmitter", "ParticulasV6")
    sub(props, "float", "Rate", rate)
    sub(props, "bool", "Enabled", "true")
    sec = sub(props, "ColorSequence", "Color")
    for tt, col in ((0, color), (1, (255, 255, 255))):
        kp = ET.SubElement(sec, "ColorSequenceKeypoint")
        sub(kp, "Time", "", tt)
        c = sub(kp, "Value", "")
        sub(c, "R", "", col[0] / 255); sub(c, "G", "", col[1] / 255)
        sub(c, "B", "", col[2] / 255)
    ns = sub(props, "NumberSequence", "Size")
    for tt, val in ((0, tamano), (1, tamano * 0.35)):
        kp = ET.SubElement(ns, "NumberSequenceKeypoint")
        sub(kp, "Time", "", tt); sub(kp, "Value", "", val)
        sub(kp, "Envelope", "", 0)
    nr = sub(props, "NumberRange", "Lifetime")
    sub(nr, "Min", "", vida[0]); sub(nr, "Max", "", vida[1])
    sr = sub(props, "NumberRange", "Speed")
    sub(sr, "Min", "", velocidad * 0.8); sub(sr, "Max", "", velocidad * 1.15)
    v = sub(props, "Vector3", "Acceleration")
    sub(v, "X", "", aceleracion[0]); sub(v, "Y", "", aceleracion[1])
    sub(v, "Z", "", aceleracion[2])
    v = sub(props, "Vector3", "VelocityInheritance")
    sub(v, "X", "", 0); sub(v, "Y", "", 0); sub(v, "Z", "", 0)
    # la direccion local +Y del emisor sigue la orientacion de la parte;
    # para chorros se rota la parte emisora, aqui basta dispersion baja
    v2 = sub(props, "Vector2", "SpreadAngle")
    sub(v2, "X", "", dispersion); sub(v2, "Y", "", dispersion)
    sub(props, "float", "Drag", 0.4)
    sub(props, "float", "LightEmission", 0.55)
    sub(props, "float", "LightInfluence", 0.25)


def placa_texto(parte_e, texto, cara=5, fondo=(74, 52, 34),
                tinta=(255, 238, 200)):
    """Inscripcion legible en la cara frontal (SurfaceGui propio)."""
    gui, gp = item(parte_e, "SurfaceGui", "InscripcionV6")
    sub(gp, "token", "Face", cara)  # 5 = Front
    v = sub(gp, "Vector2", "CanvasSize")
    sub(v, "X", "", 640); sub(v, "Y", "", 160)
    sub(gp, "float", "PixelsPerStud", 42)
    et, ep = item(gui, "TextLabel", "TextoV6")
    for nom, val in (("Size", (1, 0, 1, 0)), ("Position", (0, 0, 0, 0))):
        u = sub(ep, "UDim2", nom)
        for tag, x in zip(("XS", "XO", "YS", "YO"), val):
            sub(u, tag, "", x)
    sub(ep, "string", "Text", texto)
    sub(ep, "bool", "TextScaled", "true")
    sub(ep, "bool", "TextWrapped", "true")
    sub(ep, "token", "Font", 20)  # GothamBold
    for nom, col in (("BackgroundColor3", fondo), ("TextColor3", tinta)):
        c = sub(ep, "Color3", nom)
        sub(c, "R", "", col[0] / 255); sub(c, "G", "", col[1] / 255)
        sub(c, "B", "", col[2] / 255)
    sub(ep, "float", "BackgroundTransparency", 0.08)


# ---------- terreno con funcion de altura ----------
COLINAS = [(-150, -120, 16, 70), (155, -110, 14, 65), (-165, 60, 12, 60),
           (165, 70, 13, 62), (-90, 150, 10, 55), (95, 155, 11, 58),
           (0, -175, 18, 75)]
LLANOS = [(0, 25, 78, 10.5),      # plaza y spawn
          (0, -98, 62, 17.0),     # terraza del templo
          (-108, 38, 34, 11.0), (108, 38, 34, 11.0),
          (-112, -48, 32, 12.0), (112, -48, 32, 12.0),
          (-58, 92, 30, 10.5), (58, 92, 30, 10.5),
          (92, 118, 34, 10.5)]


def suave(t):
    t = max(0.0, min(1.0, t))
    return t * t * (3 - 2 * t)


def altura(x, z):
    r = math.hypot(x, z)
    h = 10.5
    for cx, cz, amp, radio in COLINAS:
        d2 = ((x - cx) ** 2 + (z - cz) ** 2) / (radio * radio)
        h += amp * math.exp(-d2 * 1.6)
    h += 1.1 * math.sin(x * 0.045) * math.cos(z * 0.05)
    for cx, cz, radio, nivel in LLANOS:
        d = math.hypot(x - cx, z - cz)
        if d < radio * 1.45:
            h = h * (1 - suave((radio * 1.45 - d) / (radio * 0.9))) \
                + nivel * suave((radio * 1.45 - d) / (radio * 0.9))
    if r > 168:  # caida a la playa y al mar
        h = h * (1 - suave((r - 168) / 34)) + (-5) * suave((r - 168) / 34)
    return h


def terreno(lobby):
    paso = 8
    for gx in range(-200, 201, paso):
        for gz in range(-200, 201, paso):
            x = gx + rng.uniform(-0.7, 0.7)
            z = gz + rng.uniform(-0.7, 0.7)
            if math.hypot(x, z) > 200:
                continue
            h = altura(x, z)
            pendiente = abs(altura(x + 6, z) - h) + abs(altura(x, z + 6) - h)
            if h < 2.6:
                color, mat = ARENA, "Sand"
            elif pendiente > 4.6:
                color, mat = rng.choice([(150, 142, 130), (138, 132, 122)]), "Rock"
            else:
                ruido = (math.sin(x * 0.021 + z * 0.013)
                         + math.sin(x * 0.008 - z * 0.017 + 2.1)
                         + math.sin((x + z) * 0.045)) / 3
                idx = max(0, min(len(HIERBAS) - 1,
                                 int((ruido + 1) / 2 * len(HIERBAS))))
                color, mat = HIERBAS[idx], "Grass" 
            parte(lobby, "TerrenoV2", (x, h - 2.2, z),
                  (paso + 1.6, 4.6, paso + 1.6), color, mat,
                  yaw=rng.uniform(-0.06, 0.06))
    # cono rocoso bajo la isla
    for i, (radio, y) in enumerate(((196, -7), (168, -15), (132, -24),
                                    (92, -34), (48, -45))):
        parte(lobby, "BaseIslaV2", (0, y, 0), (9, radio * 2, radio * 2),
              rng.choice([(128, 116, 102), (116, 106, 94)]), "Rock",
              "Cylinder", roll=math.pi / 2)
    agua_shader(lobby)


def agua_shader(lobby):
    """Agua tipo shader: baldosas de superficie animadas por el cliente
    (AguaShader.client.lua), color por profundidad, espuma de orilla que
    avanza/retrocede y causticas sobre la arena sumergida."""
    # fondo profundo (se ve a traves de la superficie transparente)
    parte(lobby, "FondoMarV3", (0, -7.5, 0), (3, 1700, 1700),
          (16, 78, 128), "Glass", "Cylinder", roll=math.pi / 2,
          colision=False, sombra=False)
    # superficie por anillos: turquesa en la orilla -> azul profundo lejos
    claro, profundo = (86, 214, 208), (20, 96, 156)
    radio = 176.0
    while radio < 470:
        paso = 24 + (radio - 176) * 0.055
        segmentos = max(28, min(64, int(2 * math.pi * radio / (paso * 1.55))))
        t = min(1.0, (radio - 176) / 260)
        color = tuple(int(claro[i] + (profundo[i] - claro[i]) * t)
                      for i in range(3))
        for s in range(segmentos):
            ang = s / segmentos * math.tau
            x, z = math.cos(ang) * radio, math.sin(ang) * radio
            variacion = rng.randint(-7, 7)
            col = tuple(max(0, min(255, c + variacion)) for c in color)
            ancho = 2 * math.pi * radio / segmentos * 1.22
            parte(lobby, "AguaOla", (x, -1.55, z),
                  (ancho, 0.85, paso * 1.28), col, "Glass", "Block",
                  yaw=-ang + math.pi / 2, colision=False, sombra=False,
                  transparencia=0.30 + t * 0.16)
        radio += paso
    # espuma de orilla animada (avanza y retrocede con la ola)
    for i in range(72):
        ang = i / 72 * math.tau
        r = 194 + rng.uniform(-2, 2)
        parte(lobby, "EspumaOla", (math.cos(ang) * r, -0.75,
                                   math.sin(ang) * r),
              (rng.uniform(15, 23), 0.8, rng.uniform(4.5, 7)),
              (250, 253, 253), "SmoothPlastic", "Block", yaw=-ang,
              transparencia=0.45, colision=False, sombra=False)
    for i in range(48):  # segunda linea de espuma, mas afuera
        ang = i / 48 * math.tau + 0.06
        r = 208 + rng.uniform(-3, 3)
        parte(lobby, "EspumaOla", (math.cos(ang) * r, -0.95,
                                   math.sin(ang) * r),
              (rng.uniform(12, 19), 0.7, rng.uniform(3.5, 5.5)),
              (244, 250, 250), "SmoothPlastic", "Block", yaw=-ang,
              transparencia=0.58, colision=False, sombra=False)
    # causticas: patrones de luz sobre la arena sumergida
    for _ in range(110):
        ang = rng.uniform(0, math.tau)
        r = rng.uniform(178, 216)
        x, z = math.cos(ang) * r, math.sin(ang) * r
        s = rng.uniform(4, 10)
        parte(lobby, "Caustica", (x, -2.1, z), (s, 0.35, s * 0.55),
              (190, 245, 250), "Neon", "Block", yaw=rng.uniform(0, 3),
              transparencia=0.68, colision=False, sombra=False)


def camino(lobby, puntos, ancho=7):
    """Camino de losas de piedra/tierra siguiendo el relieve."""
    for (x1, z1), (x2, z2) in zip(puntos, puntos[1:]):
        dist = math.hypot(x2 - x1, z2 - z1)
        n = max(2, int(dist / 5.2))
        yaw = -math.atan2(z2 - z1, x2 - x1)
        for i in range(n + 1):
            x = x1 + (x2 - x1) * i / n + rng.uniform(-0.8, 0.8)
            z = z1 + (z2 - z1) * i / n + rng.uniform(-0.8, 0.8)
            ycam = altura(x, z)
            parte(lobby, "CaminoV2", (x, ycam + 0.32, z),
                  (ancho * rng.uniform(0.85, 1.05), 0.65, 5.4),
                  rng.choice([(196, 182, 158), (186, 172, 148),
                              (204, 190, 166)]),
                  rng.choice(["Cobblestone", "Sandstone"]),
                  yaw=yaw + rng.uniform(-0.07, 0.07))
            # junta oscura entre losas + hierba asomando
            parte(lobby, "CaminoJuntaV6", (x, ycam + 0.68, z),
                  (ancho * 0.92, 0.14, 0.5), (118, 106, 88),
                  "Concrete", yaw=yaw, colision=False, sombra=False)
            if rng.random() < 0.55:
                gx = x + rng.uniform(-ancho / 2, ancho / 2)
                gz = z + rng.uniform(-2.2, 2.2)
                parte(lobby, "HierbaJuntaV6",
                      (gx, altura(gx, gz) + 1.05, gz),
                      (0.55, 1.5, 0.14), rng.choice(HOJAS),
                      "LeafyGrass", yaw=rng.uniform(0, 3),
                      pitch=rng.uniform(-0.3, 0.3), colision=False,
                      sombra=False)
            # borde de piedras apoyadas a ambos lados
            if i % 2 == 0:
                perp = math.atan2(z2 - z1, x2 - x1) + math.pi / 2
                for lado in (-1, 1):
                    bx = x + math.cos(perp) * lado * (ancho / 2 + 0.8)
                    bz = z + math.sin(perp) * lado * (ancho / 2 + 0.8)
                    s = rng.uniform(1.3, 2.1)
                    parte(lobby, "CaminoBordeV6",
                          (bx, altura(bx, bz) + s * 0.22, bz),
                          (s, s * 0.62, s * 0.85),
                          rng.choice([(150, 142, 128), (166, 156, 140)]),
                          "Rock", yaw=rng.uniform(0, 3),
                          pitch=rng.uniform(-0.2, 0.2))


CORTEZAS = [(104, 74, 50), (92, 66, 48), (116, 84, 58), (84, 60, 44),
            (126, 94, 64)]
VERDES = [(52, 122, 58), (66, 140, 66), (80, 156, 74), (96, 170, 84),
          (118, 184, 96), (140, 196, 110)]
VERDES_OSCUROS = [(38, 96, 52), (46, 110, 58), (56, 124, 64)]
PINOS = [(36, 96, 60), (44, 110, 66), (54, 124, 72), (66, 140, 80)]
OTONO = [(188, 96, 48), (206, 124, 54), (222, 154, 64), (196, 76, 52),
         (232, 182, 84)]


def segmento(lobby, origen, destino, grosor, color, nombre="RamaV3"):
    """Cilindro entre dos puntos (tronco, rama, raiz, fronda, enredadera)."""
    dx, dy, dz = (destino[0] - origen[0], destino[1] - origen[1],
                  destino[2] - origen[2])
    largo = math.sqrt(dx * dx + dy * dy + dz * dz)
    if largo < 0.05:
        return None
    yaw = -math.atan2(dz, dx)
    pitch = math.asin(max(-1, min(1, dy / largo)))
    return parte(lobby, nombre,
                 ((origen[0] + destino[0]) / 2, (origen[1] + destino[1]) / 2,
                  (origen[2] + destino[2]) / 2),
                 (largo, grosor, grosor), color, "Wood", "Cylinder",
                 yaw=yaw, roll=math.pi / 2 - pitch)


def tarjeta_hoja(lobby, pos, largo, tonos, nombre, luz_t=0.5,
                 vertical=False, yaw_base=None):
    """Hoja-tarjeta v5: pequena, densa y en capas coherentes.

    La v4 usaba tarjetas enormes (hasta 11 studs) con pitch/roll
    caoticos y se veian triangulos planos bugueados. Ahora la tarjeta
    es corta, algo mas gruesa y casi horizontal, inclinada suave hacia
    afuera desde la rama (yaw_base), como capas de hojas reales.
    Nunca una esfera."""
    idx = min(len(tonos) - 1,
              max(0, int(luz_t * len(tonos) + rng.uniform(-0.4, 0.4))))
    largo = largo * 0.5  # v6: hoja fina, no cubo
    if vertical:  # sauce: tarjeta alta y estrecha, caida suave
        size = (largo * rng.uniform(0.5, 0.68), largo * 1.5, 0.2)
        pitch = rng.uniform(-0.18, 0.18)
        roll = rng.uniform(-0.22, 0.22)
    else:
        size = (largo, largo * rng.uniform(0.52, 0.68), 0.24)
        pitch = rng.uniform(-0.34, 0.34)
        roll = rng.uniform(-0.3, 0.3)
    yaw = (yaw_base + rng.uniform(-0.55, 0.55)) if yaw_base is not None \
        else rng.uniform(0, math.tau)
    parte(lobby, nombre, pos, size, tonos[idx], "LeafyGrass", "Block",
          yaw=yaw, pitch=pitch, roll=roll, colision=False,
          transparencia=rng.uniform(0.0, 0.07), sombra=True)


def racimo(lobby, x, y, z, radio, tonos, piezas, nombre="CopaV6",
           aplastado=0.62):
    """Copa v5: muchas tarjetas pequenas agrupadas en capas con volumen.

    Distribucion en cascara suave (mas densidad en el borde, relleno
    oscuro dentro), silueta irregular y tarjetas orientadas hacia
    afuera desde el centro: se lee como follaje, no como triangulos
    sueltos. Cero circulos."""
    total = int(piezas * 1.5)  # v6: mas densidad, rebalanceado
    for _ in range(total):
        ang = rng.uniform(0, math.tau)
        elev = rng.uniform(-0.85, 1.0)
        # cascara: radio concentrado hacia afuera, con relleno interior
        r = radio * (0.35 + 0.65 * rng.random() ** 0.55)
        horiz = r * math.sqrt(max(0.08, 1 - elev * elev * 0.5))
        px = x + math.cos(ang) * horiz + rng.uniform(-0.7, 0.7)
        pz = z + math.sin(ang) * horiz + rng.uniform(-0.7, 0.7)
        py = y + elev * radio * aplastado + rng.uniform(-0.6, 0.6)
        if elev < -0.55 and rng.random() < 0.35:  # huecos de luz abajo
            continue
        largo = rng.uniform(2.7, 4.3) * (0.8 + radio / 11)
        luz_t = (elev + 1) / 2 * 0.6 + (r / max(radio, 0.1)) * 0.4
        tarjeta_hoja(lobby, (px, py, pz), largo, tonos, nombre, luz_t,
                     yaw_base=-ang)


def tronco(lobby, x, z, alto, grosor, curva=0.5):
    """Tronco ahusado por segmentos con curva e inclinacion unica.
    Devuelve (puntos del eje, cima)."""
    y = altura(x, z)
    inclinacion = rng.uniform(0, math.tau)
    deriva = rng.uniform(0.02, 0.09) * alto
    puntos = []
    px, pz = x, z
    n = 7
    for i in range(n + 1):
        t = i / n
        puntos.append((px, y + alto * t, pz))
        px += math.cos(inclinacion) * deriva / n + rng.uniform(-curva, curva) * 0.35
        pz += math.sin(inclinacion) * deriva / n + rng.uniform(-curva, curva) * 0.35
    for i in range(n):
        t = i / n
        segmento(lobby, puntos[i], puntos[i + 1],
                 grosor * (1 - t * 0.62), rng.choice(CORTEZAS), "TroncoV3")
        # nudos y parches de corteza
        if rng.random() < 0.7:
            ang = rng.uniform(0, math.tau)
            parte(lobby, "NudoV3",
                  (puntos[i][0] + math.cos(ang) * grosor * 0.42,
                   puntos[i][1] + rng.uniform(0.5, 1.6),
                   puntos[i][2] + math.sin(ang) * grosor * 0.42),
                  (0.85, 1.25, 0.5), rng.choice(CORTEZAS), "Wood", "Block",
                  yaw=-ang, pitch=rng.uniform(-0.4, 0.4), colision=False)
        # musgo en el lado sombreado
        if rng.random() < 0.4:
            ang = inclinacion + math.pi + rng.uniform(-0.8, 0.8)
            parte(lobby, "MusgoV3",
                  (puntos[i][0] + math.cos(ang) * grosor * 0.48,
                   puntos[i][1] + rng.uniform(0.3, 2.0),
                   puntos[i][2] + math.sin(ang) * grosor * 0.48),
                  (1.7, 2.3, 0.32), rng.choice(VERDES_OSCUROS),
                  "LeafyGrass", "Block", yaw=-ang,
                  pitch=rng.uniform(-0.35, 0.35), colision=False,
                  transparencia=0.08, sombra=False)
    # raices visibles que se hunden en la tierra
    for _ in range(rng.randint(5, 7)):
        ang = rng.uniform(0, math.tau)
        largo = rng.uniform(3.2, 5.4)
        destino = (x + math.cos(ang) * largo, altura(x + math.cos(ang) * largo,
                   z + math.sin(ang) * largo) - 0.7,
                   z + math.sin(ang) * largo)
        segmento(lobby, (x, y + rng.uniform(1.2, 2.4), z), destino,
                 rng.uniform(0.7, 1.1), rng.choice(CORTEZAS), "RaizV3")
    return puntos, puntos[-1]


def ramas_recursivas(lobby, origen, direccion, largo, grosor, nivel, puntas):
    """Ramas que se bifurcan con angulo natural; guarda las puntas."""
    destino = (origen[0] + direccion[0] * largo,
               origen[1] + direccion[1] * largo,
               origen[2] + direccion[2] * largo)
    segmento(lobby, origen, destino, grosor, rng.choice(CORTEZAS), "RamaV3")
    if nivel <= 0 or largo < 2.2:
        puntas.append(destino)
        return
    for _ in range(rng.randint(2, 3)):
        ang = rng.uniform(0, math.tau)
        apertura = rng.uniform(0.35, 0.8)
        nd = (direccion[0] + math.cos(ang) * apertura,
              direccion[1] + rng.uniform(0.05, 0.55),
              direccion[2] + math.sin(ang) * apertura)
        norm = math.sqrt(sum(c * c for c in nd))
        nd = tuple(c / norm for c in nd)
        ramas_recursivas(lobby, destino, nd, largo * rng.uniform(0.58, 0.75),
                         grosor * 0.62, nivel - 1, puntas)


def hojas_cayendo(parte_e, color):
    """Particulas suaves de hojas/polen cayendo (rate bajo, sin luces)."""
    e, props = item(parte_e, "ParticleEmitter", "HojasCayendoV3")
    sub(props, "float", "Rate", 2.5)
    sub(props, "bool", "Enabled", "true")
    sec = sub(props, "ColorSequence", "Color")
    for t, col in ((0, color), (1, (220, 240, 190))):
        kp = ET.SubElement(sec, "ColorSequenceKeypoint")
        sub(kp, "Time", "", t)
        c = sub(kp, "Value", "")
        sub(c, "R", "", col[0] / 255); sub(c, "G", "", col[1] / 255)
        sub(c, "B", "", col[2] / 255)
    ns = sub(props, "NumberSequence", "Size")
    for t, val in ((0, 0.55), (1, 0.3)):
        kp = ET.SubElement(ns, "NumberSequenceKeypoint")
        sub(kp, "Time", "", t); sub(kp, "Value", "", val)
        sub(kp, "Envelope", "", 0)
    nr = sub(props, "NumberRange", "Lifetime")
    sub(nr, "Min", "", 3.5); sub(nr, "Max", "", 6.5)
    sub(props, "float", "Speed", 1.2)
    v = sub(props, "Vector3", "Acceleration")
    sub(v, "X", "", 0.6); sub(v, "Y", "", -2.2); sub(v, "Z", "", 0.3)
    v2 = sub(props, "Vector2", "SpreadAngle")
    sub(v2, "X", "", 180); sub(v2, "Y", "", 180)


def arbol_frutal(lobby, x, z, tonos, fruta=None, alto=None, grosor=2.6,
                 nombre="RobleV3"):
    """Roble/arce: tronco curvo, ramas bifurcadas y copa por racimos."""
    alto = alto or rng.uniform(15, 23)
    puntos, cima = tronco(lobby, x, z, alto, grosor)
    puntas = []
    for _ in range(rng.randint(5, 7)):
        base = puntos[rng.randint(4, 6)]
        ang = rng.uniform(0, math.tau)
        direccion = (math.cos(ang) * rng.uniform(0.55, 0.95),
                     rng.uniform(0.45, 0.95),
                     math.sin(ang) * rng.uniform(0.55, 0.95))
        norm = math.sqrt(sum(c * c for c in direccion))
        direccion = tuple(c / norm for c in direccion)
        ramas_recursivas(lobby, base, direccion, rng.uniform(6.5, 9.5),
                         rng.uniform(0.85, 1.2), 2, puntas)
    radio = rng.uniform(7.5, 10.5)
    racimo(lobby, cima[0], cima[1] + radio * 0.32, cima[2], radio, tonos,
           piezas=15)
    for p in puntas:
        racimo(lobby, p[0], p[1] + 1.0, p[2], rng.uniform(3.4, 4.8), tonos,
               piezas=3)
    if fruta:
        for _ in range(16):
            ang = rng.uniform(0, math.tau)
            r = radio * rng.uniform(0.55, 1.02)
            parte(lobby, "FrutaV3",
                  (cima[0] + math.cos(ang) * r,
                   cima[1] + rng.uniform(-1.5, radio * 0.55),
                   cima[2] + math.sin(ang) * r),
                  (0.8, 1.05, 0.8), fruta, "SmoothPlastic", "Block",
                  yaw=rng.uniform(0, 3), roll=0.78, colision=False,
                  sombra=False)
    if rng.random() < 0.4:  # enredadera con hojas en el tronco
        base = puntos[1]
        for i in range(6):
            ang = i * 1.15
            parte(lobby, "EnredaderaV3",
                  (base[0] + math.cos(ang) * grosor * 0.62,
                   base[1] + i * 1.7, base[2] + math.sin(ang) * grosor * 0.62),
                  (2.3, 1.15, 0.2), rng.choice(VERDES), "LeafyGrass",
                  "Block", yaw=-ang,
                  pitch=rng.uniform(-0.3, 0.3), roll=rng.uniform(-0.3, 0.3),
                  colision=False, transparencia=0.08, sombra=False)
    if rng.random() < 0.35:
        ancla = parte(lobby, "AnclaHojasV3",
                      (cima[0], cima[1] + radio * 0.4, cima[2]),
                      (radio * 1.5, 1, radio * 1.5), tonos[-1],
                      "SmoothPlastic", "Block", colision=False,
                      transparencia=1.0, sombra=False)
        hojas_cayendo(ancla, tonos[2])


def pino(lobby, x, z):
    alto = rng.uniform(24, 34)
    puntos, cima = tronco(lobby, x, z, alto, rng.uniform(1.7, 2.2), curva=0.25)
    niveles = rng.randint(6, 7)
    for nivel in range(niveles):
        t = nivel / max(1, niveles - 1)
        cy = puntos[0][1] + alto * (0.34 + t * 0.62)
        # eje del tronco a esa altura (aprox. por interpolacion)
        idx = min(7, int((0.34 + t * 0.62) * 7))
        cx, cz = puntos[idx][0], puntos[idx][2]
        radio = 9.5 * (1 - t * 0.78) * rng.uniform(0.9, 1.1)
        ramas_n = rng.randint(4, 6)
        for i in range(ramas_n):
            ang = i / ramas_n * math.tau + rng.uniform(-0.3, 0.3) + nivel * 0.5
            destino = (cx + math.cos(ang) * radio,
                       cy - rng.uniform(0.8, 2.0) * (1 - t),
                       cz + math.sin(ang) * radio)
            segmento(lobby, (cx, cy, cz), destino, 0.55,
                     rng.choice(CORTEZAS), "RamaPinoV3")
            # agujas: racimos alargados y caidos en la punta y el medio
            for f in (0.55, 0.8, 1.0):
                px = cx + (destino[0] - cx) * f
                py = cy + (destino[1] - cy) * f
                pz = cz + (destino[2] - cz) * f
                racimo(lobby, px, py, pz, radio * 0.38, PINOS, piezas=2,
                       nombre="AgujasV6", aplastado=0.4)
        if rng.random() < 0.8:  # pinas colgando
            for _ in range(3):
                ang = rng.uniform(0, math.tau)
                parte(lobby, "PinaV3",
                      (cx + math.cos(ang) * radio * 0.85, cy - 1.6,
                       cz + math.sin(ang) * radio * 0.85),
                      (1.55, 0.78, 0.78), (120, 84, 52), "Wood",
                      "Cylinder", pitch=rng.uniform(-0.4, 0.4),
                      colision=False)
    racimo(lobby, cima[0], cima[1] + 1.6, cima[2], 2.4, PINOS, piezas=7,
           nombre="AgujasV3", aplastado=0.9)


def palmera(lobby, x, z):
    y = altura(x, z)
    alto = rng.uniform(17, 25)
    hacia_mar = math.atan2(z, x) + rng.uniform(-0.5, 0.5)
    puntos = []
    px, pz = x, z
    n = 8
    for i in range(n + 1):
        t = i / n
        puntos.append((px, y + alto * t, pz))
        avance = (t * t) * 7.5 / n * 2.2
        px += math.cos(hacia_mar) * avance
        pz += math.sin(hacia_mar) * avance
    for i in range(n):
        t = i / n
        segmento(lobby, puntos[i], puntos[i + 1], 1.9 - t * 0.8,
                 rng.choice([(150, 124, 92), (138, 112, 82)]), "TroncoPalmeraV3")
        # anillos de la palmera
        parte(lobby, "AnilloPalmeraV3", puntos[i], (2.15 - t * 0.8, 0.5,
              2.15 - t * 0.8), (122, 100, 72), "Wood", "Cylinder",
              roll=math.pi / 2, colision=False)
    cima = puntos[-1]
    for _ in range(5):  # cocos
        ang = rng.uniform(0, math.tau)
        parte(lobby, "CocoV3",
              (cima[0] + math.cos(ang) * 1.3, cima[1] - 1.1,
               cima[2] + math.sin(ang) * 1.3), (1.25, 1.5, 1.25),
              (104, 132, 66), "SmoothPlastic",
              "Block", yaw=rng.uniform(0, 3), roll=0.6, colision=False)
    for i in range(rng.randint(9, 12)):  # frondas arqueadas por segmentos
        ang = i / 10 * math.tau + rng.uniform(-0.25, 0.25)
        largo = rng.uniform(11, 15)
        prev = cima
        for s in range(1, 7):
            t = s / 6
            destino = (cima[0] + math.cos(ang) * largo * t,
                       cima[1] + math.sin(t * math.pi * 0.62) * 4.6 - t * t * 6.5,
                       cima[2] + math.sin(ang) * largo * t)
            segmento(lobby, prev, destino, 0.42 - t * 0.2,
                     rng.choice(VERDES[2:]), "FrondaV3")
            # foliolos a los lados de la fronda
            for lado in (-1, 1):
                if rng.random() < 0.25:
                    parte(lobby, "FolioloV3",
                          (destino[0] + math.cos(ang + lado * 1.35) * 1.7,
                           destino[1] - 0.35,
                           destino[2] + math.sin(ang + lado * 1.35) * 1.7),
                          (3.4 - t * 1.4, 0.32, 1.15), rng.choice(VERDES),
                          "LeafyGrass", yaw=-(ang + lado * 0.9),
                          pitch=0.5, colision=False, sombra=False)
            prev = destino


def sauce(lobby, x, z):
    alto = rng.uniform(14, 19)
    puntos, cima = tronco(lobby, x, z, alto, 2.9, curva=0.7)
    racimo(lobby, cima[0], cima[1] + 3.2, cima[2], rng.uniform(8, 10.5),
           VERDES, piezas=14, nombre="CopaSauceV6", aplastado=0.5)
    for _ in range(15):  # ramas colgantes con hojas
        ang = rng.uniform(0, math.tau)
        r = rng.uniform(5.5, 9.5)
        sx, sz = cima[0] + math.cos(ang) * r, cima[2] + math.sin(ang) * r
        sy = cima[1] + rng.uniform(1.5, 4.5)
        largo = rng.uniform(6, 11)
        prev = (sx, sy, sz)
        for s in range(1, 5):
            t = s / 4
            destino = (sx + math.sin(t * 5 + ang) * 0.8, sy - largo * t,
                       sz + math.cos(t * 4 + ang) * 0.8)
            segmento(lobby, prev, destino, 0.34, rng.choice(VERDES[1:]),
                     "ColganteSauceV3")
            tarjeta_hoja(lobby, destino, rng.uniform(3.0, 4.6), VERDES,
                         "HojaSauceV4", rng.uniform(0.25, 0.9),
                         vertical=True)
            prev = destino


def arbol_caido(lobby, x, z):
    y = altura(x, z)
    ang = rng.uniform(0, math.tau)
    largo = rng.uniform(20, 30)
    prev = (x, y + 1.6, z)
    for i in range(1, 7):
        t = i / 6
        destino = (x + math.cos(ang) * largo * t,
                   altura(x + math.cos(ang) * largo * t,
                          z + math.sin(ang) * largo * t) + 1.5 - t * 0.5,
                   z + math.sin(ang) * largo * t)
        segmento(lobby, prev, destino, 2.6 - t * 1.3,
                 rng.choice(CORTEZAS), "TroncoCaidoV3")
        if rng.random() < 0.8:  # musgo encima
            parte(lobby, "MusgoV3", (destino[0], destino[1] + 1.1, destino[2]),
                  (rng.uniform(2.5, 4.5), 0.8, rng.uniform(2, 3.5)),
                  rng.choice(VERDES), "LeafyGrass", "Block",
                  yaw=rng.uniform(0, 3), pitch=rng.uniform(-0.3, 0.3),
                  colision=False, transparencia=0.08, sombra=False)
        if i in (3, 5):  # ramas rotas hacia arriba
            puntas = []
            ramas_recursivas(lobby, destino,
                             (rng.uniform(-0.4, 0.4), 1, rng.uniform(-0.4, 0.4)),
                             rng.uniform(5, 8), 0.8, 1, puntas)
            for p in puntas:
                racimo(lobby, p[0], p[1] + 0.8, p[2], 3.4, VERDES, piezas=5)
        prev = destino
    for _ in range(5):  # hongos en el tronco caido
        t = rng.random()
        hx, hz = x + math.cos(ang) * largo * t, z + math.sin(ang) * largo * t
        parte(lobby, "HongoV3", (hx, altura(hx, hz) + 2.6, hz),
              (1.9, 0.9, 1.9), rng.choice([(214, 92, 76), (232, 210, 170)]),
              "SmoothPlastic", "Block", yaw=rng.uniform(0, 3), roll=0.5,
              colision=False)


def tocon(lobby, x, z):
    y = altura(x, z)
    alto = rng.uniform(2.2, 3.6)
    parte(lobby, "ToconV3", (x, y + alto / 2, z), (alto, 3.4, 3.4),
          rng.choice(CORTEZAS), "Wood", "Cylinder", roll=math.pi / 2)
    for i, radio in enumerate((3.1, 2.3, 1.5, 0.8)):  # anillos de edad
        parte(lobby, "AnilloToconV3", (x, y + alto + 0.06 + i * 0.05, z),
              (0.22, radio, radio),
              (222, 196, 152) if i % 2 == 0 else (196, 166, 122),
              "Wood", "Cylinder", roll=math.pi / 2, colision=False)
    for _ in range(5):
        ang = rng.uniform(0, math.tau)
        segmento(lobby, (x, y + 1.0, z),
                 (x + math.cos(ang) * 3.6, altura(x + math.cos(ang) * 3.6,
                  z + math.sin(ang) * 3.6) - 0.5, z + math.sin(ang) * 3.6),
                 0.8, rng.choice(CORTEZAS), "RaizV3")
    if rng.random() < 0.6:  # brote nuevo saliendo del tocon
        arbol_frutal(lobby, x + 2.6, z + 1.4, VERDES, alto=rng.uniform(7, 10),
                     grosor=1.2)


def arbol(lobby, x, z, tipo="roble"):
    ARBOLES_POS.append((x, z, tipo))
    if tipo == "pino":
        pino(lobby, x, z)
    elif tipo == "palmera":
        palmera(lobby, x, z)
    elif tipo == "sauce":
        sauce(lobby, x, z)
    elif tipo == "otono":
        arbol_frutal(lobby, x, z, OTONO, fruta=(240, 200, 90))
    elif tipo == "joven":
        arbol_frutal(lobby, x, z, VERDES, alto=rng.uniform(8, 12), grosor=1.4)
    elif tipo == "frutal":
        arbol_frutal(lobby, x, z, VERDES,
                     fruta=rng.choice([(232, 84, 84), (255, 170, 70),
                                       (190, 120, 230)]))
    else:
        arbol_frutal(lobby, x, z, VERDES)


def arbusto(lobby, x, z):
    y = altura(x, z)
    racimo(lobby, x, y + 1.9, z, rng.uniform(2.6, 3.8), VERDES, piezas=5,
           nombre="ArbustoV3", aplastado=0.72)
    if rng.random() < 0.65:
        for _ in range(7):
            ang = rng.uniform(0, math.tau)
            parte(lobby, "FlorArbustoV3",
                  (x + math.cos(ang) * rng.uniform(1.4, 3.1),
                   y + rng.uniform(2.2, 4.0),
                   z + math.sin(ang) * rng.uniform(1.4, 3.1)),
                  (0.7, 0.7, 0.7),
                  rng.choice([(255, 130, 170), (255, 214, 100),
                              (255, 255, 255), (255, 110, 110)]),
                  "SmoothPlastic", "Block", yaw=rng.uniform(0, 3),
                  pitch=0.7, roll=0.7, colision=False, sombra=False)


def follaje(lobby, ocupados):
    def libre(x, z, margen=13):
        if math.hypot(x, z - 25) < 66 or (abs(x) < 52 and z < -38):
            return False
        return all(math.hypot(x - ox, z - oz) > margen
                   for ox, oz in ocupados)
    puestos = 0
    intentos = 0
    while puestos < 33 and intentos < 900:
        intentos += 1
        ang, radio = rng.uniform(0, math.tau), rng.uniform(58, 178)
        x, z = math.cos(ang) * radio, math.sin(ang) * radio
        if not libre(x, z) or altura(x, z) < 3.4:
            continue
        radio_isla = math.hypot(x, z)
        if radio_isla > 152 and rng.random() < 0.75:
            tipo = "palmera"
        else:
            tipo = rng.choice(["roble", "roble", "roble", "pino", "pino",
                               "otono", "frutal", "joven", "sauce"])
        arbol(lobby, x, z, tipo)
        ocupados.append((x, z))
        puestos += 1
    for _ in range(5):  # v5: sin arboles caidos (se veian bugueados)
        ang, radio = rng.uniform(0, math.tau), rng.uniform(80, 165)
        x, z = math.cos(ang) * radio, math.sin(ang) * radio
        if libre(x, z, 16) and altura(x, z) > 3.4:
            tocon(lobby, x, z)
            arbusto(lobby, x + 5, z + 3)
            ocupados.append((x, z))
    for _ in range(7):  # tocones con anillos
        ang, radio = rng.uniform(0, math.tau), rng.uniform(62, 175)
        x, z = math.cos(ang) * radio, math.sin(ang) * radio
        if libre(x, z, 10) and altura(x, z) > 3.4:
            tocon(lobby, x, z)
            ocupados.append((x, z))
    for _ in range(64):
        ang, radio = rng.uniform(0, math.tau), rng.uniform(46, 184)
        x, z = math.cos(ang) * radio, math.sin(ang) * radio
        if libre(x, z, 8) and altura(x, z) > 3:
            arbusto(lobby, x, z)
    for _ in range(140):  # hierba alta: 2 briznas finas por mata
        ang, radio = rng.uniform(0, math.tau), rng.uniform(20, 188)
        x, z = math.cos(ang) * radio, math.sin(ang) * radio
        h = altura(x, z)
        if h < 2.8 or math.hypot(x, z - 25) < 60:
            continue
        for _ in range(2):
            bx, bz = x + rng.uniform(-1.1, 1.1), z + rng.uniform(-1.1, 1.1)
            alto = rng.uniform(2.2, 3.8)
            parte(lobby, "BriznaV4", (bx, altura(bx, bz) + alto / 2, bz),
                  (rng.uniform(0.55, 0.95), alto, 0.14), rng.choice(HOJAS),
                  "LeafyGrass", "Block", yaw=rng.uniform(0, math.tau),
                  pitch=rng.uniform(-0.28, 0.28),
                  roll=rng.uniform(-0.3, 0.3), colision=False,
                  transparencia=rng.uniform(0.05, 0.18), sombra=False)
    for _ in range(32):  # helechos: frondas arqueadas por segmentos
        ang, radio = rng.uniform(0, math.tau), rng.uniform(52, 184)
        x, z = math.cos(ang) * radio, math.sin(ang) * radio
        h = altura(x, z)
        if h < 3.2 or not libre(x, z, 7):
            continue
        for f in range(rng.randint(5, 7)):
            fa = f / 6 * math.tau + rng.uniform(-0.3, 0.3)
            largo = rng.uniform(3.6, 5.6)
            prev = (x, h + 0.5, z)
            for s in range(1, 4):
                tt = s / 3
                destino = (x + math.cos(fa) * largo * tt,
                           h + 0.5 + math.sin(tt * math.pi * 0.72) * 2.6,
                           z + math.sin(fa) * largo * tt)
                segmento(lobby, prev, destino, 0.3 - tt * 0.12,
                         rng.choice(VERDES[1:]), "HelechoV4")
                tarjeta_hoja(lobby, destino, rng.uniform(2.2, 3.4),
                             VERDES, "FolioloHelechoV4",
                             rng.uniform(0.3, 0.95))
                prev = destino
    for _ in range(80):  # flores: petalos cruzados, sin circulos
        ang, radio = rng.uniform(0, math.tau), rng.uniform(24, 186)
        x, z = math.cos(ang) * radio, math.sin(ang) * radio
        h = altura(x, z)
        if h < 3 or math.hypot(x, z - 25) < 58:
            continue
        color = rng.choice([(255, 150, 195), (255, 226, 120),
                            (205, 175, 255), (255, 255, 255)])
        segmento(lobby, (x, h, z), (x, h + 1.5, z), 0.22,
                 rng.choice(VERDES[1:]), "TalloFlorV4")
        for giro in (0, math.pi / 2):
            parte(lobby, "FlorV4", (x, h + 1.75, z), (1.5, 0.28, 0.62),
                  color, "Neon", "Block", yaw=giro + rng.uniform(-0.3, 0.3),
                  pitch=0.45, colision=False, sombra=False)
    for _ in range(68):  # rocas apoyadas: base hundida, musgo, contacto
        ang, radio = rng.uniform(0, math.tau), rng.uniform(48, 192)
        x, z = math.cos(ang) * radio, math.sin(ang) * radio
        h = altura(x, z)
        s = rng.uniform(2.4, 7.5)
        alto_r = s * rng.uniform(0.5, 0.8)
        # sombra de contacto alargada al este, pegada al suelo
        parte(lobby, "RocaContactoV6", (x + s * 0.55, h + 0.16, z + s * 0.16),
              (s * 1.7, 0.16, s * 1.05), (36, 56, 58), "SmoothPlastic",
              yaw=-0.18, colision=False, transparencia=0.58, sombra=False)
        # cuerpo principal hundido 45% (nada flotando) + hombro secundario
        parte(lobby, "RocaV4", (x, h + alto_r * 0.28, z),
              (s, alto_r, s * rng.uniform(0.65, 1.05)),
              rng.choice([(152, 146, 136), (140, 134, 124), (164, 156, 142)]),
              "Rock", "Block", yaw=rng.uniform(0, math.tau),
              pitch=rng.uniform(-0.16, 0.16), roll=rng.uniform(-0.16, 0.16))
        parte(lobby, "RocaHombroV6",
              (x + rng.uniform(-s * 0.3, s * 0.3), h + alto_r * 0.62,
               z + rng.uniform(-s * 0.25, s * 0.25)),
              (s * 0.55, alto_r * 0.55, s * 0.5),
              rng.choice([(160, 152, 140), (146, 140, 130)]), "Rock",
              yaw=rng.uniform(0, 3), pitch=rng.uniform(-0.25, 0.25))
        if rng.random() < 0.75:  # musgo en la cara sombreada y arriba
            parte(lobby, "RocaMusgoV6",
                  (x - s * 0.3, h + alto_r * 0.72, z + rng.uniform(-1, 1)),
                  (s * 0.55, 0.5, s * 0.5), rng.choice(VERDES_OSCUROS),
                  "LeafyGrass", yaw=rng.uniform(0, 3),
                  pitch=rng.uniform(-0.3, 0.3), colision=False,
                  transparencia=0.1, sombra=False)
        for _ in range(2):  # piedritas al pie
            px, pz = x + rng.uniform(-s, s), z + rng.uniform(-s, s)
            parte(lobby, "RocaPieV6", (px, altura(px, pz) + 0.35, pz),
                  (rng.uniform(0.8, 1.6), 0.7, rng.uniform(0.7, 1.3)),
                  (156, 148, 136), "Rock", yaw=rng.uniform(0, 3))
    for _ in range(42):  # hongos con sombrero angular
        ang, radio = rng.uniform(0, math.tau), rng.uniform(60, 180)
        x, z = math.cos(ang) * radio, math.sin(ang) * radio
        h = altura(x, z)
        if h < 3.4:
            continue
        parte(lobby, "HongoPieV4", (x, h + 0.8, z), (0.8, 1.6, 0.8),
              (240, 232, 214), "SmoothPlastic", "Cylinder", roll=math.pi / 2,
              colision=False)
        parte(lobby, "HongoV4", (x, h + 1.9, z), (2.7, 1.15, 2.7),
              rng.choice([(214, 92, 76), (196, 120, 70)]), "SmoothPlastic",
              "Block", yaw=rng.uniform(0, 3), roll=0.5, colision=False)

class Marco:
    """Marco local: X derecha, Y arriba, Z frente; yaw gira el conjunto."""

    def __init__(self, lobby, x, y, z, yaw):
        self.lobby, self.x, self.y, self.z, self.yaw = lobby, x, y, z, yaw
        self.cos, self.sin = math.cos(yaw), math.sin(yaw)

    def pos(self, dx, dy, dz):
        return (self.x + dx * self.cos + dz * self.sin, self.y + dy,
                self.z - dx * self.sin + dz * self.cos)

    def p(self, nombre, dx, dy, dz, size, color, material="Wood",
          forma="Block", yaw=0.0, pitch=0.0, roll=0.0, colision=True,
          transparencia=0.0, clase="Part", sombra=True):
        return parte(self.lobby, nombre, self.pos(dx, dy, dz), size, color,
                     material, forma, yaw=self.yaw + yaw, pitch=pitch, roll=roll,
                     colision=colision, transparencia=transparencia,
                     clase=clase, sombra=sombra)


def caja_detallada(m, dx, dy, dz, tam=3.6, nombre="CajaV6"):
    """Caja con tapa, listones, esquinas y asa: no un cubo pelado."""
    m.p(nombre, dx, dy + tam / 2, dz, (tam, tam, tam),
        (186, 146, 98), "WoodPlanks")
    m.p(nombre + "Tapa", dx, dy + tam + 0.28, dz,
        (tam + 0.5, 0.55, tam + 0.5), MADERA_CLARA, "WoodPlanks")
    for ox in (-tam / 2, tam / 2):
        m.p(nombre + "Esquina", dx + ox, dy + tam / 2, dz + tam / 2 + 0.06,
            (0.55, tam, 0.3), MADERA_OSCURA, colision=False)
    m.p(nombre + "Liston", dx, dy + tam * 0.55, dz + tam / 2 + 0.08,
        (tam, 0.6, 0.28), MADERA, "WoodPlanks", colision=False)
    m.p(nombre + "Asa", dx, dy + tam + 0.95, dz, (1.8, 0.35, 0.5),
        MADERA_OSCURA, colision=False)


def maceta(m, dx, dy, dz):
    """Maceta de barro con tierra, hojas y flores."""
    m.p("MacetaV6", dx, dy + 1.0, dz, (2.0, 2.3, 2.3),
        (172, 96, 70), "Brick", "Cylinder", roll=__import__("math").pi / 2)
    m.p("MacetaBordeV6", dx, dy + 2.2, dz, (0.55, 2.7, 2.7),
        (188, 110, 82), "Brick", "Cylinder", roll=__import__("math").pi / 2,
        colision=False)
    m.p("MacetaTierraV6", dx, dy + 2.35, dz, (0.35, 2.2, 2.2),
        (92, 68, 48), "Ground" if "Ground" in MAT else "Concrete",
        "Cylinder", roll=__import__("math").pi / 2, colision=False)
    for i in range(4):
        ang = i / 4 * 6.283
        m.p("MacetaHojaV6", dx + __import__("math").cos(ang) * 0.8,
            dy + 3.3, dz + __import__("math").sin(ang) * 0.8,
            (1.9, 0.85, 0.18), VERDES[i % len(VERDES)], "LeafyGrass",
            yaw=-ang, pitch=0.55, colision=False, sombra=False)
    for i in range(2):
        m.p("MacetaFlorV6", dx + (i - 1) * 0.8, dy + 4.0, dz + (i % 2) * 0.7,
            (0.75, 0.75, 0.75),
            [(255, 130, 170), (255, 214, 100), (255, 110, 110)][i],
            "SmoothPlastic", yaw=0.6, roll=0.6, colision=False, sombra=False)


def pajaro(m, dx, dy, dz, yaw=0.0):
    """Pajaro simple posado: cuerpo, cabeza, pico, cola y alas."""
    cuerpo = (96, 140, 196)
    m.p("PajaroCuerpoV6", dx, dy + 0.85, dz, (2.3, 1.35, 1.35), cuerpo,
        "SmoothPlastic", yaw=yaw, pitch=0.18, colision=False)
    m.p("PajaroPechoV6", dx + 0.75, dy + 0.65, dz, (1.2, 1.0, 1.15),
        (240, 240, 235), "SmoothPlastic", yaw=yaw, colision=False)
    m.p("PajaroCabezaV6", dx + 1.25, dy + 1.75, dz, (1.05, 1.05, 1.05),
        cuerpo, "SmoothPlastic", yaw=yaw + 0.6, roll=0.6, colision=False)
    m.p("PajaroPicoV6", dx + 2.05, dy + 1.65, dz, (0.95, 0.4, 0.45),
        (250, 180, 70), "SmoothPlastic", yaw=yaw, clase="WedgePart",
        colision=False)
    m.p("PajaroColaV6", dx - 1.7, dy + 1.15, dz, (1.9, 0.28, 0.95),
        (70, 110, 170), "SmoothPlastic", yaw=yaw, pitch=-0.45,
        colision=False)
    for lado in (-1, 1):
        m.p("PajaroAlaV6", dx - 0.15, dy + 1.05, dz + lado * 0.78,
            (1.9, 0.85, 0.22), (80, 122, 182), "SmoothPlastic",
            yaw=yaw, roll=lado * 0.35, colision=False)
        m.p("PajaroPataV6", dx + 0.25, dy + 0.18, dz + lado * 0.35,
            (0.16, 0.4, 0.16), (90, 70, 50), colision=False)


def mesa(m, dx, dy, dz):
    for i in range(4):  # tablero de listones con juntas
        m.p("MesaListonV6", dx, dy + 2.5, dz - 1.65 + i * 1.1,
            (7.4, 0.5, 1.02), MADERA_CLARA if i % 2 else MADERA,
            "WoodPlanks")
    m.p("MesaFaldonV6", dx, dy + 2.0, dz + 1.85, (6.8, 0.85, 0.4),
        MADERA, "WoodPlanks")
    m.p("MesaFaldonV6", dx, dy + 2.0, dz - 1.85, (6.8, 0.85, 0.4),
        MADERA, "WoodPlanks")
    for ox in (-3.2, 3.2):
        for oz in (-1.6, 1.6):
            m.p("MesaPataV2", dx + ox, dy + 1.25, dz + oz,
                (0.6, 2.5, 0.6), MADERA_OSCURA)
            m.p("MesaPieV6", dx + ox, dy + 0.22, dz + oz,
                (1.0, 0.45, 1.0), MADERA_OSCURA)
    m.p("MesaTravesanoV6", dx, dy + 0.8, dz, (6.4, 0.45, 0.45),
        MADERA_OSCURA)
    # mantel y objetos con sentido sobre la mesa
    m.p("MesaMantelV6", dx - 1.6, dy + 2.82, dz, (3.4, 0.16, 3.2),
        (214, 96, 88), "Fabric", colision=False)
    m.p("MesaJarraV6", dx - 2.2, dy + 3.55, dz - 0.7, (1.35, 0.95, 0.95),
        (150, 190, 210), "Glass", "Cylinder", roll=3.14159 / 2,
        transparencia=0.25, colision=False)
    for i in range(3):
        m.p("MesaFrutaV6", dx - 1.0 + i * 0.75, dy + 3.25, dz + 0.8,
            (0.72, 0.72, 0.72),
            [(240, 110, 90), (250, 180, 80), (150, 210, 110)][i],
            "SmoothPlastic", yaw=0.6, roll=0.6, colision=False)
    m.p("MesaLibroV6", dx + 2.3, dy + 2.95, dz + 0.5, (2.2, 0.4, 1.6),
        (120, 90, 170), "SmoothPlastic", yaw=0.35, colision=False)


def silla(m, dx, dy, dz, giro=0.0):
    for i in range(3):
        m.p("SillaListonV6", dx - 0.78 + i * 0.78, dy + 1.55, dz,
            (0.72, 0.4, 2.3), MADERA_CLARA if i % 2 else MADERA,
            "WoodPlanks")
    for ox in (-0.95, 0.95):
        for oz in (-0.95, 0.95):
            m.p("SillaPataV6", dx + ox, dy + 0.75, dz + oz,
                (0.38, 1.55, 0.38), MADERA_OSCURA)
    for ox in (-0.95, 0.95):  # postes del respaldo
        m.p("SillaPosteV6", dx + ox, dy + 3.2, dz - 1.05,
            (0.42, 3.6, 0.42), MADERA_OSCURA)
    for i in range(3):  # lamas del respaldo
        m.p("SillaRespaldoV2", dx, dy + 2.7 + i * 1.05, dz - 1.05,
            (2.3, 0.72, 0.34), MADERA, "WoodPlanks", pitch=-0.08)
    m.p("SillaCojinV6", dx, dy + 1.9, dz + 0.1, (2.0, 0.35, 2.0),
        (110, 168, 120), "Fabric", colision=False)


def cabana(lobby, x, z, yaw, nombre, color_techo=(168, 84, 62)):
    y = altura(x, z)
    m = Marco(lobby, x, y, z, yaw)
    # cimiento de piedra y suelo de tablones
    m.p(nombre + "Cimiento", 0, 0.7, 0, (27, 1.6, 21), PIEDRA_OSCURA,
        "Cobblestone")
    for i in range(7):
        m.p(nombre + "Suelo", -11.4 + i * 3.8, 1.75, 0, (3.7, 0.5, 19.4),
            rng.choice([MADERA_CLARA, MADERA]), "WoodPlanks")
    # paredes: tablones horizontales alineados con vigas y esquinas
    for fila in range(7):
        dy = 3.1 + fila * 1.32
        tono = rng.choice([MADERA, MADERA_CLARA, (156, 116, 80)])
        for dz in (-9.3, 9.3):  # frente y fondo, hueco de puerta al frente
            if dz > 0:
                m.p(nombre + "Tablon", -8.2, dy, dz, (9.6, 1.24, 0.65),
                    tono, "WoodPlanks")
                m.p(nombre + "Tablon", 8.2, dy, dz, (9.6, 1.24, 0.65),
                    tono, "WoodPlanks")
                if fila >= 5:
                    m.p(nombre + "Dintel", 0, dy, dz, (7, 1.24, 0.65),
                        tono, "WoodPlanks")
            else:
                m.p(nombre + "Tablon", 0, dy, dz, (25.6, 1.24, 0.65),
                    tono, "WoodPlanks")
        for dx in (-12.6, 12.6):
            m.p(nombre + "Tablon", dx, dy, 0, (0.65, 1.24, 18),
                tono, "WoodPlanks")
    for dx in (-12.8, 12.8):
        for dz in (-9.5, 9.5):
            m.p(nombre + "Esquina", dx, 6.4, dz, (1.5, 10.6, 1.5),
                MADERA_OSCURA)
    for dz in (-9.5, 9.5):
        m.p(nombre + "VigaAlta", 0, 12.1, dz, (26.8, 1.1, 1.1), MADERA_OSCURA)
        m.p(nombre + "VigaBaja", 0, 2.2, dz, (26.8, 1.0, 1.0), MADERA_OSCURA)
    # hastiales triangulares
    for dx in (-12.6, 12.6):
        for nivel in range(4):
            m.p(nombre + "Hastial", dx, 12.9 + nivel * 1.55, 0,
                (0.65, 1.5, 17.5 - nivel * 4.2), MADERA, "WoodPlanks")
    # techo a dos aguas: tejas por filas, cumbrera y aleros
    pendiente = 0.62
    for lado in (-1, 1):
        for fila in range(6):
            t = fila / 5
            dx = lado * (13.6 - t * 12.4)
            dy = 12.3 + t * 6.4
            for seg in range(5):
                dz = -8.8 + seg * 4.4
                m.p(nombre + "Teja", dx, dy, dz, (3.6, 0.5, 4.5),
                    tuple(min(255, c + rng.randint(-14, 14))
                          for c in color_techo),
                    "Slate", roll=-lado * pendiente)
    m.p(nombre + "Cumbrera", 0, 19.3, 0, (2.2, 1.1, 22.6), MADERA_OSCURA)
    # chimenea con humo
    chim = m.p(nombre + "Chimenea", 7.5, 17.5, -4, (2.6, 9, 2.6),
               (156, 104, 86), "Brick")
    humo(chim)
    # puerta abierta y ventanas calidas con marco y contraventanas
    m.p(nombre + "Puerta", -3.4, 5.6, 10.6, (0.5, 7.6, 4.6), MADERA_OSCURA,
        "WoodPlanks", roll=0.0)
    for dx in (-8.2, 8.2):
        m.p(nombre + "MarcoVentana", dx, 7.2, 9.75, (4.8, 4.8, 0.4),
            MADERA_OSCURA)
        v = m.p(nombre + "Ventana", dx, 7.2, 9.95, (4.0, 4.0, 0.22),
                (255, 216, 140), "Glass", transparencia=0.15,
                colision=False)
        if dx < 0:
            luz(v, rango=20, brillo=1.25)
        m.p(nombre + "CrucetaV", dx, 7.2, 10.1, (0.35, 4.0, 0.3),
            MADERA_OSCURA, colision=False)
        m.p(nombre + "CrucetaH", dx, 7.2, 10.1, (4.0, 0.35, 0.3),
            MADERA_OSCURA, colision=False)
        for lado in (-1, 1):
            m.p(nombre + "Contraventana", dx + lado * 3.4, 7.2, 9.8,
                (1.9, 4.4, 0.35), (96, 138, 96), "WoodPlanks")
            # cortina recogida a cada lado del cristal
            m.p(nombre + "CortinaV6", dx + lado * 1.55, 7.3, 10.18,
                (1.05, 3.9, 0.22), (232, 214, 190), "Fabric",
                roll=lado * 0.1, colision=False)
        m.p(nombre + "CortinaBarraV6", dx, 9.35, 10.18, (4.6, 0.3, 0.3),
            MADERA_OSCURA, colision=False)
        m.p(nombre + "AlfeizarV6", dx, 4.85, 10.15, (5.4, 0.5, 1.1),
            MADERA_CLARA, "WoodPlanks")
        maceta(m, dx - 1.5, 5.1, 10.35)
        maceta(m, dx + 1.6, 5.1, 10.35)
    for dx in (-12.95, 12.95):  # ventana lateral
        m.p(nombre + "VentanaLateral", dx, 7.2, 0, (0.25, 3.8, 4.2),
            (255, 216, 140), "Glass", transparencia=0.15, colision=False)
    # porche completo
    for i in range(5):
        m.p(nombre + "PorcheSuelo", -9.6 + i * 4.8, 1.7, 13.2,
            (4.7, 0.5, 7.6), MADERA_CLARA, "WoodPlanks")
    for dx in (-11, -3.7, 3.7, 11):
        m.p(nombre + "PorchePoste", dx, 6.2, 16.4, (0.95, 9.4, 0.95),
            MADERA_OSCURA)
    for fila in range(3):
        m.p(nombre + "PorcheTecho", 0, 11.6 - fila * 0.9, 11.6 + fila * 2.6,
            (25, 0.45, 3.2), color_techo, "Slate", pitch=0.34)
    for dx in (-7.4, 7.4):
        m.p(nombre + "Baranda", dx, 4.2, 16.4, (6.6, 0.5, 0.5), MADERA)
        for i in range(5):
            m.p(nombre + "Barrote", dx - 2.8 + i * 1.4, 3.1, 16.4,
                (0.32, 2.4, 0.32), MADERA_OSCURA)
    for paso in range(3):
        m.p(nombre + "Escalon", 0, 1.35 - paso * 0.55, 17.6 + paso * 1.5,
            (8, 0.55, 1.7), PIEDRA, "Cobblestone")
    farol = m.p(nombre + "FarolPorche", 4.6, 8.6, 16.2, (1.1, 1.5, 1.1),
                (255, 214, 140), "Neon", colision=False)
    luz(farol, rango=19, brillo=1.5)
    # interior amueblado
    mesa(m, -6, 2.0, -2)
    silla(m, -6, 2.0, 1.8)
    silla(m, -6, 2.0, -5.8)
    m.p(nombre + "Cama", 8, 3.0, -5, (5.4, 1.5, 9.4), MADERA, "WoodPlanks")
    m.p(nombre + "Colcha", 8, 4.0, -3.4, (5, 0.55, 6.4),
        rng.choice([(178, 92, 92), (92, 128, 178), (110, 168, 120)]),
        "Fabric")
    m.p(nombre + "Almohada", 8, 4.1, -8.2, (3.8, 0.8, 2.2),
        (246, 242, 232), "Fabric")
    m.p(nombre + "Estanteria", -11.6, 6.4, 4, (1.2, 8.6, 9), MADERA_OSCURA)
    for fila in range(3):
        for i in range(5):
            m.p(nombre + "Libro", -10.9, 3.8 + fila * 2.7, 1 + i * 1.6,
                (0.9, 2.0, 1.15),
                rng.choice([(196, 92, 84), (92, 140, 196), (120, 180, 110),
                            (232, 190, 100)]), "SmoothPlastic",
                colision=False)
    m.p(nombre + "Hogar", 11.4, 5.2, 3.5, (2.2, 7, 6.4), (150, 108, 92),
        "Brick")
    brasa = m.p(nombre + "Brasa", 10.1, 3.2, 3.5, (1.3, 1.6, 3.4),
                (255, 146, 62), "Neon", colision=False)
    fuego(brasa, 3.2)
    luz(brasa, rango=18, brillo=1.4)
    # barriles y cajas junto a la pared
    for dx, dz in ((-14.5, 8), (-14.5, 4.6), (14.5, 7)):
        barril(m, dx, 0, dz)
    caja_detallada(m, 14.6, 0.4, 2.5, 3.6, nombre + "CajaV6")
    caja_detallada(m, 14.6, 4.35, 2.5, 2.7, nombre + "CajaAltaV6")
    # letrero legible sobre la puerta y pajaro en la cumbrera
    letrero = m.p(nombre + "LetreroV6", 0, 11.0, 10.15, (9.5, 2.3, 0.5),
                  (96, 68, 44), "WoodPlanks")
    placa_texto(letrero, nombre.replace("Cabana", "Cabaña ")
                .replace("Rescatista", "Rescatista ")
                .replace("TiendaPrisma", "Tienda Prisma")
                .replace("TallerPrisma", "Taller Prisma"))
    pajaro(m, -6.5, 20.0, 0, yaw=0.5)
    maceta(m, -5.8, 1.9, 15.2)
    maceta(m, 5.8, 1.9, 15.2)
    return y


def barril(m, dx, dy, dz):
    m.p("BarrilV2", dx, dy + 2.1, dz, (3.4, 4.2, 3.4), (150, 112, 76),
        "WoodPlanks", "Cylinder", roll=math.pi / 2)
    for i in range(6):  # duelas verticales alrededor
        ang = i / 6 * math.tau
        m.p("BarrilDuelaV6", dx + math.cos(ang) * 1.68, dy + 2.1,
            dz + math.sin(ang) * 1.68, (0.62, 4.0, 0.24),
            MADERA_CLARA if i % 2 else MADERA, "WoodPlanks",
            yaw=-ang + math.pi / 2, colision=False)
    for alto in (0.85, 2.1, 3.35):
        m.p("BarrilAroV2", dx, dy + alto, dz, (0.5, 3.66, 3.66),
            (84, 78, 84), "Metal", "Cylinder", roll=math.pi / 2,
            colision=False)
    m.p("BarrilTapaV6", dx, dy + 4.35, dz, (0.45, 3.15, 3.15),
        MADERA_CLARA, "WoodPlanks", "Cylinder", roll=math.pi / 2,
        colision=False)
    m.p("BarrilAsaV6", dx, dy + 4.85, dz, (1.7, 0.3, 0.45),
        MADERA_OSCURA, colision=False)


def estatua(m, dx, dy, dz):
    # pedestal escalonado con moldura e inscripcion
    m.p("EstatuaBaseV2", dx, dy + 1.1, dz, (7.4, 2.2, 7.4), PIEDRA_OSCURA,
        "Cobblestone")
    m.p("EstatuaMolduraV6", dx, dy + 2.55, dz, (6.5, 0.8, 6.5), PIEDRA,
        "Marble")
    pedestal = m.p("EstatuaPedestalV6", dx, dy + 4.3, dz, (5.6, 2.8, 5.6),
                   (196, 188, 172), "Marble")
    placa_texto(pedestal, "GUARDIÁN DEL ALBA",
                fondo=(150, 142, 128), tinta=(70, 60, 48))
    # tunica con pliegues, cinturon y pecho
    for i in range(5):
        m.p("EstatuaPliegueV6", dx - 1.9 + i * 0.95, dy + 9.0, dz + 1.55,
            (0.72, 7.6, 0.55), (186, 178, 164) if i % 2 else PIEDRA,
            "Marble", pitch=0.06)
    m.p("EstatuaCuerpoV2", dx, dy + 9.5, dz, (4.4, 8.6, 3.6), PIEDRA,
        "Marble")
    m.p("EstatuaCinturonV6", dx, dy + 12.6, dz, (4.9, 1.0, 4.0),
        (196, 150, 92), "Sandstone")
    m.p("EstatuaPechoV2", dx, dy + 14.6, dz, (5.6, 3.2, 4.2), PIEDRA,
        "Marble")
    m.p("EstatuaCapaV6", dx, dy + 11.8, dz - 2.35, (5.2, 9.5, 0.7),
        (150, 160, 176), "Slate", pitch=0.1)
    # cabeza con rostro, pelo y corona de puntas
    m.p("EstatuaCuelloV6", dx, dy + 16.7, dz, (2.0, 1.6, 2.0), PIEDRA,
        "Marble", "Cylinder", roll=math.pi / 2)
    m.p("EstatuaCabezaV2", dx, dy + 18.6, dz, (3.3, 3.7, 3.3), PIEDRA,
        "Marble", "Block", yaw=0.6, roll=0.6)
    m.p("EstatuaNarizV6", dx, dy + 18.3, dz + 1.85, (0.7, 1.5, 0.7),
        (186, 178, 164), "Marble", clase="WedgePart")
    for lado in (-1, 1):
        ojo = m.p("EstatuaOjoV6", dx + lado * 0.85, dy + 19.0, dz + 1.68,
                  (0.55, 0.55, 0.3), (120, 240, 255), "Neon",
                  colision=False)
        m.p("EstatuaPeloV6", dx + lado * 1.75, dy + 18.4, dz - 0.3,
            (0.8, 3.6, 2.6), (150, 142, 130), "Marble")
    m.p("EstatuaCoronaV2", dx, dy + 20.9, dz, (3.9, 1.0, 3.9),
        (232, 196, 110), "Metal", "Cylinder", roll=math.pi / 2)
    for i in range(6):
        ang = i / 6 * math.tau
        m.p("EstatuaPuntaCoronaV6", dx + math.cos(ang) * 1.75,
            dy + 21.9, dz + math.sin(ang) * 1.75, (0.65, 1.6, 0.65),
            (232, 196, 110), "Metal", clase="WedgePart", yaw=-ang)
    for lado in (-1, 1):
        # brazo articulado: hombro, antebrazo hacia la gema y mano
        m.p("EstatuaHombroV6", dx + lado * 3.3, dy + 15.2, dz,
            (2.0, 2.0, 2.0), PIEDRA, "Marble", yaw=0.6, roll=0.6)
        m.p("EstatuaBrazoV2", dx + lado * 3.9, dy + 12.4, dz + 0.7,
            (1.6, 5.6, 1.6), PIEDRA, "Marble", roll=lado * 0.3)
        m.p("EstatuaAntebrazoV6", dx + lado * 2.2, dy + 10.6, dz + 2.2,
            (1.35, 4.4, 1.35), PIEDRA, "Marble", roll=-lado * 0.85,
            pitch=0.35)
        m.p("EstatuaManoV6", dx + lado * 0.85, dy + 11.4, dz + 3.0,
            (1.25, 1.25, 1.25), PIEDRA, "Marble", yaw=0.6, roll=0.6)
        m.p("EstatuaPieV6", dx + lado * 1.25, dy + 5.95, dz + 1.9,
            (1.7, 0.8, 3.2), PIEDRA, "Marble")
    gema = m.p("EstatuaGemaV2", dx, dy + 12.3, dz + 3.1, (1.7, 2.6, 1.2),
               (120, 240, 255), "Neon", "Block", yaw=0.6, roll=0.6, colision=False)
    luz(gema, (140, 230, 255), 15, 0.9)


def templo(lobby):
    y = altura(0, -98)
    m = Marco(lobby, 0, y, -98, 0)
    # terraza y escalinata ancha hacia la plaza (frente +Z)
    m.p("TemploTerrazaV2", 0, 1.2, 0, (96, 2.6, 64), PIEDRA, "Cobblestone")
    for i in range(13):  # juntas de la terraza
        m.p("TemploJuntaV6", -45 + i * 7.5, 2.56, 0, (0.45, 0.16, 62),
            (128, 120, 108), "Concrete", colision=False, sombra=False)
    for paso in range(7):
        ancho_e = 58 - paso * 1.5
        m.p("TemploEscalonV2", 0, 1.9 - paso * 0.62, 34 + paso * 3.1,
            (ancho_e, 1.15, 3.4),
            (196, 188, 172) if paso % 2 else PIEDRA, "Marble")
        # alfombra de piedra roja con borde dorado en el centro
        m.p("TemploAlfombraV6", 0, 2.56 - paso * 0.62, 34 + paso * 3.1,
            (15, 0.3, 3.45), (158, 62, 66), "Fabric", colision=False)
        for lado in (-1, 1):
            m.p("TemploAlfombraBordeV6", lado * 8.1,
                2.6 - paso * 0.62, 34 + paso * 3.1, (1.1, 0.34, 3.45),
                (222, 188, 110), "Metal", colision=False)
        for i in range(7):  # juntas verticales de cada escalon
            m.p("TemploEscalonJuntaV6", -ancho_e / 2 + 5 + i * (ancho_e - 10) / 6,
                2.52 - paso * 0.62, 34 + paso * 3.1, (0.4, 0.18, 3.2),
                (128, 120, 108), "Concrete", colision=False, sombra=False)
    for lado in (-1, 1):
        m.p("TemploBarandaV2", lado * 30, 4.4, 40, (2.2, 2.2, 26),
            PIEDRA_OSCURA, "Marble", pitch=0.2)
        estatua(m, lado * 34, 2.4, 26)
        antorcha(lobby, lado * 25, y + 2.4, -58)
    # plataforma, columnas altas con capiteles y entablamento
    m.p("TemploPlataformaV2", 0, 3.4, -4, (78, 2.2, 48), PIEDRA, "Marble")
    for dx in (-33, -20, -7, 7, 20, 33):
        m.p("TemploBaseColumnaV2", dx, 5.6, 16, (6.4, 2.2, 6.4),
            PIEDRA_OSCURA, "Marble")
        m.p("TemploColumnaV2", dx, 22, 16, (4.6, 31, 4.6),
            (222, 214, 198), "Marble", "Cylinder", roll=math.pi / 2)
        for s in range(8):  # estrias verticales de la columna
            ang = s / 8 * math.tau
            m.p("TemploEstriaV6", dx + math.cos(ang) * 2.32, 22,
                16 + math.sin(ang) * 2.32, (0.55, 29.5, 0.4),
                (196, 188, 172), "Marble", yaw=-ang + math.pi / 2,
                colision=False, sombra=False)
        for anillo in (10, 22, 34):
            m.p("TemploAnilloV2", dx, anillo, 16, (1.1, 5.3, 5.3),
                (214, 204, 184), "Marble", "Cylinder", roll=math.pi / 2)
        m.p("TemploCapitelV2", dx, 38.6, 16, (7, 2.4, 7), PIEDRA, "Marble")
    for dx in (-36, 36):  # columnas laterales
        for dz in (2, -12, -24):
            m.p("TemploColumnaLateralV2", dx, 22, dz, (4.6, 31, 4.6),
                (222, 214, 198), "Marble", "Cylinder", roll=math.pi / 2)
            m.p("TemploBaseLateralV6", dx, 5.6, dz, (6.4, 2.2, 6.4),
                PIEDRA_OSCURA, "Marble")
            m.p("TemploCapitelLateralV6", dx, 38.6, dz, (7, 2.4, 7),
                PIEDRA, "Marble")
    m.p("TemploEntablamentoV2", 0, 41.4, 16, (84, 3.4, 9), PIEDRA, "Marble")
    m.p("TemploFrisoV2", 0, 44.2, 16, (84, 2.2, 9.6),
        (196, 150, 92), "Sandstone")
    for i in range(11):  # gemas del friso
        g = m.p("TemploGemaFrisoV2", -35 + i * 7, 44.2, 21.1,
                (1.7, 2.4, 0.8), (120, 240, 255), "Neon", "Block", yaw=0.6, roll=0.6,
                colision=False)
    # techo a dos aguas y fronton
    for lado in (-1, 1):
        for fila in range(5):
            t = fila / 4
            m.p("TemploTejaV2", 0, 46.4 + t * 7.5, 16 - lado * (4 + t * 22),
                (88, 0.8, 7.5), tuple(min(255, c + rng.randint(-12, 12))
                                      for c in (172, 92, 70)),
                "Slate", pitch=lado * 0.32)
    m.p("TemploCumbreraV2", 0, 54.6, -8, (90, 1.6, 3), MADERA_OSCURA)
    for nivel in range(4):
        m.p("TemploFrontonV2", 0, 46 + nivel * 2.1, 17.5,
            (72 - nivel * 17, 2.1, 2.4), PIEDRA, "Marble")
    # muro trasero con vitral brillante
    m.p("TemploMuroV2", 0, 21, -26, (78, 34, 3), (214, 204, 186), "Marble")
    for fila in range(6):  # hiladas de piedra con juntas
        m.p("TemploHiladaV6", 0, 7.5 + fila * 5.4, -24.42,
            (77, 0.45, 0.3), (168, 158, 142), "Concrete",
            colision=False, sombra=False)
        for i in range(8):
            m.p("TemploMuroJuntaV6",
                -34 + i * 9.7 + (4.8 if fila % 2 else 0),
                10.2 + fila * 5.4, -24.42, (0.45, 5.0, 0.3),
                (168, 158, 142), "Concrete", colision=False, sombra=False)
    # vitral con marco completo, arco y cristales de colores
    vitral = m.p("TemploVitralV2", 0, 26, -24.2, (17, 24, 0.6),
                 (120, 205, 240), "Neon", transparencia=0.3, colision=False)
    luz(vitral, (150, 225, 255), 38, 1.0)
    for lado in (-1, 1):
        m.p("TemploVitralMarcoV6", lado * 9.3, 26, -23.9, (1.7, 26, 1.1),
            MADERA_OSCURA)
    m.p("TemploVitralMarcoV6", 0, 39.2, -23.9, (20.3, 1.9, 1.1),
        MADERA_OSCURA)
    m.p("TemploVitralMarcoV6", 0, 12.8, -23.9, (20.3, 1.9, 1.1),
        MADERA_OSCURA)
    for i in range(9):  # arco de dovelas sobre el vitral
        ang = math.pi * i / 8
        m.p("TemploVitralArcoV6", math.cos(ang) * 10.6,
            39.6 + math.sin(ang) * 4.6, -23.9, (3.4, 2.0, 1.2),
            PIEDRA, "Marble", roll=ang - math.pi / 2)
    colores_vitral = [(120, 205, 240), (250, 200, 110), (240, 150, 190),
                      (150, 230, 180)]
    for fila in range(4):
        for col in range(4):
            m.p("TemploCristalVitralV6", -6.4 + col * 4.3,
                17.5 + fila * 5.7, -23.82, (3.7, 5.1, 0.35),
                colores_vitral[(fila + col) % 4], "Glass",
                transparencia=0.35, colision=False, sombra=False)
    for i in range(4):
        m.p("TemploVitralBarraV2", -6.4 + i * 4.3, 26, -23.8,
            (0.7, 24, 0.5), MADERA_OSCURA, colision=False)
    for i in range(3):
        m.p("TemploVitralBarraHV6", 0, 20.4 + i * 5.7, -23.8,
            (17, 0.7, 0.5), MADERA_OSCURA, colision=False)
    # altar y Cristal Madre gigante
    for nivel in range(3):
        m.p("AltarNivelV2", 0, 5.4 + nivel * 1.7, -2,
            (30 - nivel * 6, 1.7, 24 - nivel * 5), PIEDRA, "Marble")
    m.p("AltarV2", 0, 12.4, -2, (11, 5.6, 11), (206, 198, 182), "Marble")
    cristal = m.p("CristalMadreV2", 0, 27, -2, (8.5, 19, 8.5),
                  (110, 238, 255), "Neon", "Block", yaw=0.6, roll=0.6, colision=False)
    luz(cristal, (140, 232, 255), 58, 1.7)
    particulas(cristal, (150, 240, 255), rate=20, tamano=0.7)
    for i in range(8):
        ang = i / 8 * math.tau
        frag = m.p("FragmentoMadreV2", math.cos(ang) * 13,
                   24 + (i % 3) * 3.4, -2 + math.sin(ang) * 13,
                   (2.2, 4.2, 2.2), (160, 240, 255), "Neon", "Block", yaw=0.6, roll=0.6,
                   colision=False)
    for dx in (-18, 18):
        antorcha(lobby, dx, y + 4.4, -76)
    for i in range(6):  # ofrendas: cuencos con cristales y flores
        ang = i / 6 * math.tau + 0.4
        ox, oz = math.cos(ang) * 13.5, -2 + math.sin(ang) * 10.5
        m.p("AltarCuencoV6", ox, 10.6, oz, (1.5, 3.6, 3.6),
            (196, 150, 92), "Metal", "Cylinder", roll=math.pi / 2)
        m.p("AltarOfrendaV6", ox, 11.9, oz, (1.5, 2.2, 1.5),
            [(120, 240, 255), (255, 215, 90), (255, 150, 195)][i % 3],
            "Neon", yaw=0.6, roll=0.6, colision=False)
    pajaro(m, -30, 43.6, 16, yaw=0.8)
    pajaro(m, 27, 43.6, 16, yaw=-0.6)
    return y


def antorcha(lobby, x, y, z):
    parte(lobby, "AntorchaPosteV2", (x, y + 3.1, z), (0.7, 6.2, 0.7),
          MADERA_OSCURA, "Wood")
    parte(lobby, "AntorchaBaseV2", (x, y + 0.5, z), (2.2, 1, 2.2),
          PIEDRA_OSCURA, "Cobblestone")
    for i in range(3):  # abrazaderas del poste
        parte(lobby, "AntorchaAbrazaderaV6", (x, y + 1.6 + i * 2.1, z),
              (1.05, 0.5, 1.05), (84, 78, 84), "Metal", colision=False)
    copa = parte(lobby, "AntorchaCopaV6", (x, y + 6.55, z),
                 (1.7, 3.1, 3.1), (96, 84, 76), "Metal", "Cylinder",
                 roll=math.pi / 2)
    cabeza = parte(lobby, "AntorchaCabezaV2", (x, y + 7.5, z),
                   (1.6, 1.5, 1.6), (70, 46, 30), "Wood", colision=False)
    fuego(cabeza, 4.6)
    humo(cabeza)
    luz(cabeza, rango=24, brillo=1.45)


def farola(lobby, x, z, con_luz=True):
    y = altura(x, z)
    parte(lobby, "FarolaBaseV2", (x, y + 0.55, z), (2.5, 1.1, 2.5),
          PIEDRA_OSCURA, "Cobblestone")
    parte(lobby, "FarolaBase2V6", (x, y + 1.45, z), (1.7, 0.8, 1.7),
          (96, 100, 108), "Metal")
    parte(lobby, "FarolaPosteV2", (x, y + 5.4, z), (0.62, 7.6, 0.62),
          (70, 74, 82), "Metal")
    for alto in (3.2, 5.6, 8.2):  # anillos del poste
        parte(lobby, "FarolaAnilloV6", (x, y + alto, z), (0.55, 1.15, 1.15),
              (96, 100, 108), "Metal", "Cylinder", roll=math.pi / 2,
              colision=False)
    # jaula del farol: esquinas, cristal calido y halo translucido
    for ox in (-1.05, 1.05):
        for oz in (-1.05, 1.05):
            parte(lobby, "FarolaEsquinaV6", (x + ox, y + 10.1, z + oz),
                  (0.34, 2.9, 0.34), (60, 64, 72), "Metal", colision=False)
    parte(lobby, "FarolaMarcoBajoV6", (x, y + 8.75, z), (2.7, 0.5, 2.7),
          (60, 64, 72), "Metal")
    farol = parte(lobby, "FarolaLuzV2", (x, y + 10.1, z), (1.85, 2.45, 1.85),
                  (255, 222, 158), "Neon", colision=False)
    if con_luz:
        luz(farol, rango=26, brillo=1.55)
    parte(lobby, "FarolaHaloV6", (x, y + 10.1, z), (3.6, 3.6, 3.6),
          (255, 226, 170), "Neon", yaw=0.6, roll=0.6, colision=False,
          transparencia=0.82, sombra=False)
    parte(lobby, "FarolaTechoV2", (x, y + 11.95, z), (3.6, 1.15, 3.6),
          (84, 88, 96), "Metal", clase="WedgePart")
    parte(lobby, "FarolaPuntaV6", (x, y + 12.95, z), (0.5, 1.3, 0.5),
          (232, 196, 110), "Metal", clase="WedgePart", colision=False)


def cerca(lobby, x1, z1, x2, z2):
    dist = math.hypot(x2 - x1, z2 - z1)
    n = max(2, int(dist / 6.5))
    yaw = -math.atan2(z2 - z1, x2 - x1)
    for i in range(n + 1):
        x = x1 + (x2 - x1) * i / n
        z = z1 + (z2 - z1) * i / n
        parte(lobby, "CercaPosteV2", (x, altura(x, z) + 2.2, z),
              (0.72, 4.6, 0.72), MADERA_OSCURA, "Wood", yaw=yaw)
        parte(lobby, "CercaPuntaV2", (x, altura(x, z) + 4.8, z),
              (1.0, 0.9, 1.0), MADERA, "Wood", clase="WedgePart", yaw=yaw)
    for alto in (1.7, 3.5):
        mx, mz = (x1 + x2) / 2, (z1 + z2) / 2
        parte(lobby, "CercaRielV2", (mx, altura(mx, mz) + alto, mz),
              (dist, 0.52, 0.52), MADERA, "Wood", yaw=yaw)


def cartel(lobby, nombre, x, z, yaw):
    y = altura(x, z)
    m = Marco(lobby, x, y, z, yaw)
    for dx in (-6.4, 6.4):
        m.p(nombre + "Poste", dx, 4.6, 0, (0.95, 9.2, 0.95), MADERA_OSCURA)
    for fila in range(4):
        m.p(nombre, 0, 7.15 + fila * 1.62, 0, (17, 1.55, 0.8),
            (122, 92, 64) if fila % 2 else (112, 82, 56), "WoodPlanks")
    for ox in (-7.6, 7.6):
        for oy in (7.0, 12.2):
            m.p(nombre + "ClavoV6", ox, oy, 0.55, (0.5, 0.5, 0.35),
                (84, 78, 84), "Metal", colision=False)
    m.p(nombre + "MarcoAlto", 0, 13.1, 0, (18, 0.9, 1.1), MADERA_OSCURA)
    m.p(nombre + "MarcoBajo", 0, 6.1, 0, (18, 0.9, 1.1), MADERA_OSCURA)
    for fila in range(2):
        m.p(nombre + "Tejadillo", 0, 14.1 - fila * 0.8, 1.2 + fila * 1.7,
            (18.6, 0.45, 2.6), (168, 84, 62), "Slate", pitch=0.42)


def cofre(lobby, herramienta, n, x, z, yaw):
    y = altura(x, z)
    m = Marco(lobby, x, y, z, yaw)
    m.p("CofrePedestalV2", 0, 0.8, 0, (8.6, 1.6, 7), PIEDRA, "Cobblestone")
    m.p("CofrePedestalMolduraV6", 0, 1.75, 0, (9.3, 0.55, 7.7),
        (196, 188, 172), "Marble")
    placa = m.p("CofreInscripcionV6", 0, 0.85, 3.62, (6.8, 1.35, 0.35),
                (96, 68, 44), "WoodPlanks", colision=False)
    placa_texto(placa, herramienta.upper())
    m.p("CofreV07_%s_%d" % (herramienta, n), 0, 3.4, 0, (5.6, 3.6, 4.1),
        (158, 106, 60), "WoodPlanks")
    for dx in (-1.9, 0, 1.9):
        m.p("CofreTablonV2", dx, 3.4, 2.12, (1.7, 3.5, 0.28),
            MADERA_CLARA, "WoodPlanks", colision=False)
    m.p("CofreTapaV2", 0, 5.7, 0, (6.1, 1.3, 4.6), (122, 80, 46), "Wood")
    m.p("CofreTapaCurvaV2", 0, 6.55, 0, (5.4, 0.9, 3.9), (138, 92, 54),
        "Wood", "Cylinder", roll=math.pi / 2)
    for dx in (-2.2, 2.2):
        m.p("CofreBandaV2", dx, 4.4, 0, (0.85, 4.9, 4.45),
            (255, 208, 96), "Metal", colision=False)
    for dx in (-2.2, 2.2):  # bisagras traseras y remaches
        m.p("CofreBisagraV6", dx, 5.9, -2.35, (1.5, 1.15, 0.45),
            (84, 78, 84), "Metal", colision=False)
        for oy in (3.2, 5.6):
            m.p("CofreRemacheV6", dx, oy, 2.32, (0.5, 0.5, 0.35),
                (84, 78, 84), "Metal", colision=False)
    m.p("CofreCerraduraV2", 0, 4.9, 2.35, (1.5, 1.9, 0.5),
        (255, 208, 96), "Metal", colision=False)
    m.p("CofreOjoCerraduraV6", 0, 4.75, 2.68, (0.45, 0.85, 0.25),
        (70, 58, 40), "Metal", colision=False)
    for lado in (-1, 1):  # asas laterales
        m.p("CofreAsaV6", lado * 3.05, 4.1, 0, (0.4, 0.45, 2.2),
            (84, 78, 84), "Metal", colision=False)
    gema = m.p("CofreGemaV2", 0, 8.6, 0, (1.9, 2.7, 1.9),
               (120, 240, 255), "Neon", "Block", yaw=0.6, roll=0.6, colision=False)
    luz(gema, (140, 230, 255), 17, 1.3)
    particulas(gema, (150, 240, 255), rate=7, tamano=0.4)


def plaza(lobby):
    """Plaza v6: adoquines con juntas, mosaico con gemas, bordes con
    moldura, drenajes, hojas caidas y fuente de dos niveles con
    chorros en arco. Nada de discos planos sin sentido."""
    y = altura(0, 25)
    # base escalonada con moldura perimetral
    for radio, alto, color in ((64, 1.0, (182, 170, 150)),
                               (52, 1.35, (192, 180, 158)),
                               (38, 1.7, (202, 190, 168))):
        parte(lobby, "PlazaDiscoV2", (0, y + alto / 2, 25),
              (alto, radio * 2, radio * 2), color, "Cobblestone",
              "Cylinder", roll=math.pi / 2)
        n = int(radio * 1.15)
        for i in range(n):  # moldura: bloques del borde con junta
            ang = i / n * math.tau
            x, z = math.cos(ang) * radio, 25 + math.sin(ang) * radio
            parte(lobby, "PlazaMolduraV6", (x, y + alto + 0.28, z),
                  (2 * math.pi * radio / n * 0.88, 0.6, 1.7),
                  (214, 204, 184) if i % 2 else (196, 186, 166),
                  "Marble", yaw=-ang + math.pi / 2)
    # adoquines por anillos con juntas y variacion de tono
    tonos_adoquin = [(214, 202, 180), (204, 192, 170), (196, 182, 160),
                     (220, 208, 188), (188, 176, 154)]
    for anillo, radio in enumerate((15, 22, 29, 36, 44, 52, 59)):
        n = 14 + anillo * 7
        for i in range(n):
            ang = (i + (anillo % 2) * 0.5) / n * math.tau
            x, z = math.cos(ang) * radio, 25 + math.sin(ang) * radio
            ancho_a = 2 * math.pi * radio / n
            parte(lobby, "PlazaAdoquinV6", (x, y + 1.92, z),
                  (ancho_a * 0.86, 0.5, 6.1),
                  tonos_adoquin[(i * 3 + anillo * 7) % len(tonos_adoquin)],
                  "Cobblestone" if (i + anillo) % 3 else "Marble",
                  yaw=-ang + math.pi / 2)
            if (i + anillo) % 9 == 0:  # gema incrustada en el anillo
                parte(lobby, "PlazaGemaIncrustadaV6", (x, y + 2.24, z),
                      (1.5, 0.35, 1.5),
                      [(120, 240, 255), (255, 215, 90),
                       (205, 160, 255)][anillo % 3], "Neon",
                      yaw=-ang + 0.6, roll=0.6, colision=False, sombra=False)
    # mosaico central: petalos de piedra y cristal sobre pedestal
    parte(lobby, "PlazaMosaicoV2", (0, y + 2.0, 25), (1.1, 24, 24),
          (104, 178, 188), "Marble", "Cylinder", roll=math.pi / 2)
    for i in range(12):
        ang = i / 12 * math.tau
        x, z = math.cos(ang) * 9.2, 25 + math.sin(ang) * 9.2
        parte(lobby, "PlazaPetaloV6", (x, y + 2.62, z), (5.6, 0.4, 2.6),
              (150, 220, 226) if i % 2 else (240, 226, 196), "Marble",
              yaw=-ang, colision=False)
    parte(lobby, "PlazaPedestalV6", (0, y + 3.4, 25), (1.9, 7.6, 7.6),
          (196, 188, 172), "Marble", "Cylinder", roll=math.pi / 2)
    parte(lobby, "PlazaPedestalMolduraV6", (0, y + 4.5, 25),
          (0.7, 8.6, 8.6), (222, 214, 198), "Marble", "Cylinder",
          roll=math.pi / 2)
    gema = parte(lobby, "PlazaGemaV2", (0, y + 7.6, 25), (3.2, 5.2, 3.2),
                 (110, 232, 255), "Neon", "Block", yaw=0.6, roll=0.6,
                 colision=False)
    luz(gema, (140, 230, 255), 28, 1.35)
    particulas(gema, (150, 240, 255), rate=9, tamano=0.42)
    # drenajes con rejilla en el anillo exterior
    for i in range(8):
        ang = i / 8 * math.tau + 0.39
        x, z = math.cos(ang) * 55.5, 25 + math.sin(ang) * 55.5
        parte(lobby, "PlazaDrenajeV6", (x, y + 2.2, z), (5.2, 0.3, 3.2),
              (74, 78, 86), "Metal", yaw=-ang + math.pi / 2,
              colision=False, sombra=False)
        for b in range(4):
            parte(lobby, "PlazaRejillaV6",
                  (x + math.cos(ang + math.pi / 2) * (b - 1.5) * 1.25,
                   y + 2.42,
                   z + math.sin(ang + math.pi / 2) * (b - 1.5) * 1.25),
                  (0.55, 0.22, 2.9), (120, 126, 134), "Metal",
                  yaw=-ang + math.pi / 2, colision=False, sombra=False)
    # hojas y petalos caidos sobre los adoquines
    for _ in range(90):
        ang, radio = rng.uniform(0, math.tau), rng.uniform(13, 60)
        x, z = math.cos(ang) * radio, 25 + math.sin(ang) * radio
        parte(lobby, "PlazaHojaCaidaV6", (x, y + 2.28, z),
              (rng.uniform(1.0, 1.9), 0.14, rng.uniform(0.6, 1.1)),
              rng.choice([(214, 150, 84), (188, 110, 66), (150, 190, 96),
                          (255, 180, 205)]), "LeafyGrass",
              yaw=rng.uniform(0, 3), colision=False, sombra=False,
              transparencia=0.12)
    fuente_v6(lobby)
    for i in range(8):
        ang = i / 8 * math.tau + 0.35
        farola(lobby, math.cos(ang) * 60, 25 + math.sin(ang) * 60,
               con_luz=(i % 2 == 0))
    for x, z, yaw in ((-34, 52, 0.7), (34, 52, -0.7), (-34, -2, 2.4),
                      (34, -2, -2.4), (0, 76, 0)):
        banco_v6(lobby, x, z, yaw)


def banco_v6(lobby, x, z, yaw):
    """Banco con listones, patas de hierro, respaldo y cojin."""
    m = Marco(lobby, x, altura(x, z), z, yaw)
    for i in range(4):
        m.p("BancoTablaV2", 0, 2.35, -1.65 + i * 1.1, (10.5, 0.45, 1.0),
            MADERA_CLARA if i % 2 else MADERA, "WoodPlanks")
    for i in range(3):
        m.p("BancoRespaldoV2", 0, 4.1 + i * 1.35, -2.25 - i * 0.22,
            (10.5, 0.95, 0.42), MADERA, "WoodPlanks", pitch=-0.18)
    for dx in (-4.6, 4.6):
        m.p("BancoPataV6", dx, 1.15, 1.35, (0.75, 2.3, 0.75),
            (64, 68, 76), "Metal")
        m.p("BancoPataTraseraV6", dx, 2.9, -2.35, (0.75, 5.9, 0.75),
            (64, 68, 76), "Metal", pitch=0.1)
        m.p("BancoApoyabrazosV6", dx, 4.15, -0.2, (0.8, 0.45, 4.6),
            MADERA_OSCURA, "WoodPlanks")
        m.p("BancoPieV6", dx, 0.3, 0.2, (1.15, 0.6, 4.9),
            PIEDRA_OSCURA, "Cobblestone")
    m.p("BancoCojinV6", -2.4, 2.78, 0.15, (4.2, 0.4, 3.4),
        (178, 92, 92), "Fabric", colision=False)
    m.p("BancoLibroV6", 2.8, 2.82, 0.3, (2.1, 0.38, 1.55),
        (92, 140, 196), "SmoothPlastic", yaw=0.4, colision=False)


def fuente_v6(lobby):
    """Fuente de dos niveles: borde tallado por bloques, agua con
    espuma, chorros en arco con particulas y gema sobre pedestal."""
    fx, fz = -46, 62
    fy = altura(fx, fz)
    # cuenco inferior: anillo de bloques tallados con junta
    for i in range(22):
        ang = i / 22 * math.tau
        x, z = fx + math.cos(ang) * 10.2, fz + math.sin(ang) * 10.2
        parte(lobby, "FuenteBloqueV6", (x, fy + 2.0, z),
              (2.95, 4.0, 2.3),
              (206, 196, 178) if i % 2 else (188, 178, 160), "Marble",
              yaw=-ang + math.pi / 2)
        parte(lobby, "FuenteRelieveV6",
              (fx + math.cos(ang) * 11.45, fy + 2.5,
               fz + math.sin(ang) * 11.45), (1.5, 2.0, 0.45),
              (222, 214, 198), "Marble", yaw=-ang + math.pi / 2,
              colision=False)
    parte(lobby, "FuenteBordeV2", (fx, fy + 4.25, fz), (1.0, 23.4, 23.4),
          (222, 214, 198), "Marble", "Cylinder", roll=math.pi / 2)
    parte(lobby, "FuenteFondoV6", (fx, fy + 1.1, fz), (1.6, 20.5, 20.5),
          (120, 170, 190), "Marble", "Cylinder", roll=math.pi / 2)
    agua = parte(lobby, "FuenteAguaV2", (fx, fy + 3.75, fz),
                 (0.7, 19.6, 19.6), (86, 184, 222), "Glass", "Cylinder",
                 roll=math.pi / 2, transparencia=0.28, colision=False)
    for i in range(26):  # espuma donde caen los chorros
        ang = i / 26 * math.tau + rng.uniform(-0.08, 0.08)
        r = rng.uniform(6.8, 9.0)
        parte(lobby, "FuenteEspumaV6",
              (fx + math.cos(ang) * r, fy + 4.18, fz + math.sin(ang) * r),
              (rng.uniform(1.6, 2.8), 0.3, rng.uniform(0.9, 1.5)),
              (250, 253, 253), "SmoothPlastic", yaw=-ang,
              transparencia=0.4, colision=False, sombra=False)
    # pedestal central con estrias y cuenco superior
    parte(lobby, "FuentePedestalV6", (fx, fy + 5.2, fz), (3.2, 6.4, 6.4),
          (196, 188, 172), "Marble", "Cylinder", roll=math.pi / 2)
    for i in range(8):
        ang = i / 8 * math.tau
        parte(lobby, "FuenteEstriaV6",
              (fx + math.cos(ang) * 3.05, fy + 6.6, fz + math.sin(ang) * 3.05),
              (0.6, 5.6, 0.45), (172, 164, 148), "Marble",
              yaw=-ang + math.pi / 2, colision=False, sombra=False)
    parte(lobby, "FuentePilarV2", (fx, fy + 8.6, fz), (4.6, 3.1, 3.1),
          PIEDRA, "Marble", "Cylinder", roll=math.pi / 2)
    for i in range(14):
        ang = i / 14 * math.tau
        x, z = fx + math.cos(ang) * 5.6, fz + math.sin(ang) * 5.6
        parte(lobby, "FuenteBloqueAltoV6", (x, fy + 10.9, z),
              (2.6, 2.3, 1.8), (206, 196, 178) if i % 2 else (190, 180, 162),
              "Marble", yaw=-ang + math.pi / 2)
    parte(lobby, "FuenteBordeAltoV6", (fx, fy + 12.25, fz),
          (0.8, 13.6, 13.6), (222, 214, 198), "Marble", "Cylinder",
          roll=math.pi / 2)
    parte(lobby, "FuenteAguaAltaV6", (fx, fy + 11.95, fz),
          (0.6, 11.4, 11.4), (96, 196, 232), "Glass", "Cylinder",
          roll=math.pi / 2, transparencia=0.25, colision=False)
    # gema central sobre pedestalito, con chorro vertical
    parte(lobby, "FuentePedestalGemaV6", (fx, fy + 13.6, fz),
          (2.4, 3.4, 3.4), (196, 188, 172), "Marble", "Cylinder",
          roll=math.pi / 2)
    chorro = parte(lobby, "FuenteGemaV2", (fx, fy + 16.6, fz),
                   (2.1, 3.3, 2.1), (130, 226, 255), "Neon", "Block",
                   yaw=0.6, roll=0.6, colision=False)
    luz(chorro, (150, 225, 255), 22, 1.1)
    particulas_v6(chorro, (180, 235, 255), rate=26, tamano=0.38,
                  velocidad=11, aceleracion=(0, -20, 0), vida=(0.8, 1.25),
                  dispersion=10)
    # chorros en arco: emisores inclinados en el borde del cuenco alto
    for i in range(8):
        ang = i / 8 * math.tau + 0.39
        ex, ez = fx + math.cos(ang) * 5.9, fz + math.sin(ang) * 5.9
        emisor = parte(lobby, "FuenteChorroV6", (ex, fy + 12.5, ez),
                       (0.9, 0.9, 0.9), (150, 220, 250), "Glass",
                       yaw=-ang, pitch=0.85, colision=False,
                       transparencia=0.55, sombra=False)
        particulas_v6(emisor, (185, 238, 255), rate=15, tamano=0.34,
                      velocidad=9.5, aceleracion=(0, -21, 0),
                      vida=(0.65, 1.0), dispersion=7)
        # boquilla de laton de cada chorro
        parte(lobby, "FuenteBoquillaV6", (ex, fy + 12.35, ez),
              (1.15, 0.8, 1.15), (196, 150, 92), "Metal", yaw=-ang,
              colision=False)
    # reflejo suave: lamina clara sobre el agua inferior
    parte(lobby, "FuenteReflejoV6", (fx + 2.5, fy + 4.16, fz - 2),
          (7.5, 0.16, 3.2), (255, 240, 210), "Neon", yaw=0.5,
          transparencia=0.72, colision=False, sombra=False)
    pajaro(Marco(lobby, fx, fy, fz, 0), 10.4, 5.0, 3.5, yaw=2.6)


def puesto(lobby, x, z, yaw, color, nombre):
    y = altura(x, z)
    m = Marco(lobby, x, y, z, yaw)
    for i in range(4):
        m.p(nombre + "Mesa", -6.8 + i * 4.55, 3.1, 0, (4.4, 0.6, 8),
            MADERA_CLARA, "WoodPlanks")
    for dx in (-8.6, 8.6):
        for dz in (-3.4, 3.4):
            m.p(nombre + "Poste", dx, 6.4, dz, (0.85, 12.8, 0.85),
                MADERA_OSCURA)
    for fila in range(4):
        for seg in range(5):
            m.p(nombre + "Toldo", -8 + seg * 4, 13.6 - fila * 0.85,
                -4.6 + fila * 3.0, (4.1, 0.45, 3.6),
                color if (seg + fila) % 2 else (248, 242, 230),
                "Fabric", pitch=0.3)
    for seg in range(10):  # flecos del toldo
        m.p(nombre + "FlecoV6", -8.6 + seg * 1.9, 11.55, 5.35,
            (1.15, 1.7, 0.3), color if seg % 2 else (248, 242, 230),
            "Fabric", pitch=0.12, colision=False)
    m.p(nombre + "VigaFrenteV6", 0, 12.35, 5.1, (18.6, 0.7, 0.7),
        MADERA_OSCURA)
    letrero = m.p(nombre + "LetreroV6", 0, 10.9, 5.45, (11, 2.2, 0.45),
                  (96, 68, 44), "WoodPlanks")
    placa_texto(letrero, nombre.replace("Puesto", "Puesto de "))
    for lado in (-1, 1):  # telas colgando a los lados
        m.p(nombre + "TelaV6", lado * 9.0, 8.6, 1.5, (0.35, 6.4, 5.2),
            color, "Fabric", roll=lado * 0.06, colision=False)
    for i in range(9):  # mercancia: cristales, frutas y pociones
        dx = -7.5 + i * 1.9
        if i % 3 == 0:
            m.p(nombre + "Cristal", dx, 4.6, rng.uniform(-2.4, 2.4),
                (1.35, 2.2, 1.35),
                rng.choice([(120, 240, 255), (255, 215, 90),
                            (205, 160, 255)]), "Neon", "Block", yaw=0.6, roll=0.6,
                colision=False)
        elif i % 3 == 1:
            m.p(nombre + "Fruta", dx, 4.15, rng.uniform(-2.4, 2.4),
                (1.5, 1.5, 1.5),
                rng.choice([(240, 110, 90), (250, 180, 80),
                            (150, 210, 110)]), "SmoothPlastic", "Block", yaw=0.6, roll=0.6,
                colision=False)
        else:
            m.p(nombre + "Pocion", dx, 4.5, rng.uniform(-2.4, 2.4),
                (2.0, 1.05, 1.05),
                rng.choice([(120, 220, 190), (240, 150, 220)]),
                "Glass", "Cylinder", roll=math.pi / 2, transparencia=0.25,
                colision=False)
    # bandejas, frascos con tapa, rollos de tela y balanza
    for i in range(3):
        m.p(nombre + "BandejaV6", -6 + i * 6, 3.62, 2.9, (5.2, 0.35, 2.6),
            MADERA_OSCURA, "WoodPlanks", colision=False)
    for i in range(6):
        dx = -7.5 + i * 3.0
        m.p(nombre + "FrascoV6", dx, 4.55, -2.9, (1.9, 1.15, 1.15),
            [(120, 220, 190), (240, 150, 220), (255, 205, 110)][i % 3],
            "Glass", "Cylinder", roll=math.pi / 2, transparencia=0.3,
            colision=False)
        m.p(nombre + "FrascoTapaV6", dx, 5.65, -2.9, (0.45, 1.3, 1.3),
            (196, 150, 92), "Metal", "Cylinder", roll=math.pi / 2,
            colision=False)
    for i in range(4):
        m.p(nombre + "RolloTelaV6", -6.5 + i * 2.1, 4.35, 0.2,
            (4.6, 1.05, 1.05),
            [(206, 92, 82), (86, 152, 196), (232, 182, 84),
             (140, 200, 140)][i], "Fabric", "Cylinder",
            roll=math.pi / 2, yaw=math.pi / 2, colision=False)
    m.p(nombre + "BalanzaPosteV6", 7.8, 5.6, 2.6, (0.4, 4.4, 0.4),
        (84, 78, 84), "Metal", colision=False)
    m.p(nombre + "BalanzaBrazoV6", 7.8, 7.7, 2.6, (5.6, 0.35, 0.35),
        (84, 78, 84), "Metal", colision=False)
    for lado in (-1, 1):
        m.p(nombre + "BalanzaPlatilloV6", 7.8 + lado * 2.6, 6.55, 2.6,
            (0.4, 2.3, 2.3), (196, 150, 92), "Metal", "Cylinder",
            roll=math.pi / 2, colision=False)
        m.p(nombre + "BalanzaCuerdaV6", 7.8 + lado * 2.6, 7.15, 2.6,
            (0.16, 1.1, 0.16), MADERA_OSCURA, colision=False)
    barril(m, -11.5, 0, 2.5)
    barril(m, 11.5, 0, -2.5)
    caja_detallada(m, 11.6, 0.1, 3.2, 3.8, nombre + "CajaV6")
    maceta(m, -10.8, 0.1, 6.4)
    pajaro(m, -7.5, 14.6, -3.5, yaw=0.9)


def construccion(lobby):
    x, z = 92, 118
    y = altura(x, z)
    m = Marco(lobby, x, y, z, -0.35)
    m.p("ObraPlataformaV2", 0, 0.8, 0, (46, 1.6, 34), (172, 164, 150),
        "Concrete")
    # estructura de casa a medio construir
    for fila in range(4):
        m.p("ObraMuroV2", -8, 3.4 + fila * 1.35, -10, (22, 1.28, 0.65),
            MADERA, "WoodPlanks")
        m.p("ObraMuroV2", -19, 3.4 + fila * 1.35, 0, (0.65, 1.28, 20),
            MADERA_CLARA, "WoodPlanks")
    for dx in (-19, -8, 3):
        m.p("ObraVigaV2", dx, 7.5, -10, (1.2, 12, 1.2), MADERA_OSCURA)
        m.p("ObraVigaV2", dx, 7.5, 8, (1.2, 12, 1.2), MADERA_OSCURA)
    for i in range(5):
        m.p("ObraViguetaV2", -16 + i * 5, 13.8, -1, (1.0, 1.0, 21),
            MADERA_OSCURA)
    # andamio con tablones y escalera
    for dx in (10, 20):
        for dz in (-12, 10):
            m.p("AndamioPosteV2", dx, 9, dz, (0.9, 17, 0.9),
                (168, 128, 84), "Wood")
    for nivel in (7.5, 14.5):
        for i in range(4):
            m.p("AndamioTablaV2", 15, nivel, -9 + i * 6, (11.5, 0.6, 5.6),
                MADERA_CLARA, "WoodPlanks")
    for i in range(7):
        m.p("EscaleraPeldañoV2", 24.5, 1.8 + i * 2.0, -8 + i * 0.4,
            (4.6, 0.5, 1.1), MADERA, "WoodPlanks")
    for lado in (-1, 1):
        m.p("EscaleraLargueroV2", 24.5 + lado * 2.3, 8.2, -6.8,
            (0.55, 16.5, 0.55), MADERA_OSCURA, pitch=0.24)
    # materiales: pilas de tablones, ladrillos, carretilla y cajas
    for pila in range(3):
        for i in range(5):
            m.p("PilaTablonesV2", -14 + pila * 9, 2.2 + i * 0.85, 12.5,
                (8.5, 0.75, 2.6), rng.choice([MADERA, MADERA_CLARA]),
                "WoodPlanks")
    for fila in range(4):
        for i in range(6):
            m.p("LadrilloV2", 8 + (i % 3) * 3.4, 2.1 + fila * 1.15,
                13.5 + (i // 3) * 2.2, (3.1, 1.05, 1.9),
                rng.choice([(186, 104, 84), (172, 94, 76)]), "Brick")
    m.p("CarretillaV2", -2, 2.6, 14, (6.5, 2.2, 4.2), (110, 150, 110),
        "Metal", pitch=0.12)
    m.p("CarretillaRuedaV2", -5.6, 1.5, 14, (0.7, 3, 3), (70, 70, 76),
        "Metal", "Cylinder", roll=math.pi / 2)
    for i in range(6):
        caja_detallada(m, rng.uniform(-18, 18), 1.6 + (i % 2) * 3.55,
                       rng.uniform(6, 14), 3.4, "ObraCajaV6")


def carreta(lobby, x, z, yaw):
    y = altura(x, z)
    m = Marco(lobby, x, y, z, yaw)
    for i in range(5):
        m.p("CarretaTablaV2", -4.4 + i * 2.2, 4.4, 0, (2.1, 0.55, 9),
            MADERA_CLARA, "WoodPlanks")
    for dz in (-4.4, 4.4):
        m.p("CarretaLadoV2", 0, 6.1, dz, (11, 3.2, 0.55), MADERA,
            "WoodPlanks")
    for dx in (-5.4, 5.4):
        m.p("CarretaFrenteV2", dx, 6.1, 0, (0.55, 3.2, 9), MADERA,
            "WoodPlanks")
    for dz in (-4.4, 4.4):  # listones horizontales de los laterales
        for alto in (5.2, 6.9):
            m.p("CarretaListonV6", 0, alto, dz + (0.35 if dz > 0 else -0.35),
                (11.2, 0.55, 0.3), MADERA_CLARA, "WoodPlanks",
                colision=False)
    for dx in (-3.6, 3.6):
        for dz in (-5.1, 5.1):
            # rueda de radios: aro segmentado, buje y 6 radios
            for seg in range(10):
                ang = seg / 10 * math.tau
                m.p("CarretaAroV6", dx + math.cos(ang) * 2.55,
                    2.7 + math.sin(ang) * 2.55, dz, (1.75, 0.75, 0.75),
                    MADERA_OSCURA, "Wood", roll=ang + math.pi / 2)
            for radio_i in range(6):
                ang = radio_i / 6 * math.tau
                m.p("CarretaRadioV6", dx + math.cos(ang) * 1.3,
                    2.7 + math.sin(ang) * 1.3, dz, (2.7, 0.42, 0.42),
                    MADERA, "Wood", roll=ang, colision=False)
            m.p("CarretaEjeV2", dx, 2.7, dz, (1.15, 1.7, 1.7),
                (90, 86, 90), "Metal", "Cylinder", roll=math.pi / 2)
    for i in range(6):
        m.p("CarretaCristalV2", rng.uniform(-4, 4), 6.4, rng.uniform(-3, 3),
            (1.7, 2.6, 1.7),
            rng.choice([(120, 240, 255), (255, 215, 90), (205, 160, 255)]),
            "Neon", "Block", yaw=0.6, roll=0.6, colision=False)
    for lado in (-1, 1):
        m.p("CarretaTiroV2", 8.6, 3.6, lado * 2.2, (6.5, 0.55, 0.55),
            MADERA_OSCURA, pitch=0.18)


def vida_v6(lobby):
    """Mariposas con alas, polen flotando y pajaros en tejados."""
    for i in range(14):
        ang, radio = rng.uniform(0, math.tau), rng.uniform(55, 150)
        x, z = math.cos(ang) * radio, math.sin(ang) * radio
        y = altura(x, z) + rng.uniform(3.5, 7)
        if math.hypot(x, z - 25) < 58:
            x, z = x * 1.5, z * 1.5
            y = altura(x, z) + 5
        m = Marco(lobby, x, y, z, rng.uniform(0, math.tau))
        color = [(255, 150, 195), (255, 205, 90), (170, 200, 255),
                 (255, 140, 110)][i % 4]
        m.p("MariposaCuerpoV6", 0, 0, 0, (1.5, 0.4, 0.4), (70, 60, 70),
            "SmoothPlastic", colision=False, sombra=False)
        for lado in (-1, 1):
            m.p("MariposaAlaV6", -0.1, 0.35, lado * 0.95,
                (1.7, 0.14, 1.75), color, "SmoothPlastic",
                roll=lado * 0.65, colision=False, sombra=False,
                transparencia=0.15)
            m.p("MariposaAlaBajaV6", -0.85, 0.2, lado * 0.8,
                (1.25, 0.14, 1.35), color, "SmoothPlastic",
                roll=lado * 0.5, colision=False, sombra=False,
                transparencia=0.2)
    for x, z in ((-70, 70), (70, 70), (-70, -30), (70, -30), (0, 95)):
        ancla = parte(lobby, "AnclaPolenV6",
                      (x, altura(x, z) + 7, z), (46, 1, 46),
                      (255, 240, 190), "SmoothPlastic", colision=False,
                      transparencia=1.0, sombra=False)
        particulas_v6(ancla, (255, 238, 180), rate=7, tamano=0.3,
                      velocidad=1.6, aceleracion=(0.7, 0.35, 0.2),
                      vida=(3.5, 6.5), dispersion=180)


def efecto_luz(padre, clase, nombre, props):
    e, p = item(padre, clase, nombre)
    for tag, nom, val in props:
        if tag == "Color3":
            c = sub(p, "Color3", nom)
            sub(c, "R", "", val[0]); sub(c, "G", "", val[1])
            sub(c, "B", "", val[2])
        else:
            sub(p, tag, nom, val)
    return e



def sombras_falsas(lobby):
    """Oclusion ambiental falsa v5: parches oscuros azulados alargados
    hacia el este (sol bajo de atardecer al oeste) bajo copas,
    cabanas, templo, mercado y obra. Refuerzan las sombras reales
    Future sin costo de luces."""
    color = (36, 56, 58)
    def parche(x, z, largo, ancho, yaw=-0.18, transp=0.62):
        parte(lobby, "SombraFalsaV6", (x, altura(x, z) + 0.3, z),
              (largo, 0.18, ancho), color, "SmoothPlastic", "Block",
              yaw=yaw, colision=False, transparencia=transp, sombra=False)
    tamanos = {"pino": (30, 13), "roble": (34, 19), "frutal": (30, 17),
               "otono": (30, 17), "sauce": (32, 19), "palmera": (26, 10),
               "joven": (20, 12)}
    for x, z, tipo in ARBOLES_POS:
        largo, ancho = tamanos.get(tipo, (28, 16))
        parche(x + largo * 0.34, z + largo * 0.1, largo, ancho)
        parche(x + 3, z + 1, ancho * 0.9, ancho * 0.8, transp=0.56)
    for x, z in ((-108, 38), (108, 38), (-112, -48), (112, -48)):
        parche(x + 14, z + 4, 52, 34)          # cabanas
        parche(x + 4, z + 2, 34, 28, transp=0.54)
    parche(16, -84, 96, 62, transp=0.58)       # templo
    parche(0, 25, 78, 78, transp=0.48)          # plaza (suave)
    for x, z in ((-58, 92), (58, 92), (0, 122)):
        parche(x + 8, z + 3, 30, 20)           # puestos
    parche(100, 112, 44, 32)                   # construccion
    for x, z in ((-44, 118), (70, -18)):
        parche(x + 7, z + 2, 24, 14)           # carretas


def vista_previa():
    from PIL import Image, ImageDraw
    img = Image.new("RGB", (2400, 780), (86, 150, 190))
    d = ImageDraw.Draw(img)
    # cenital (izquierda)
    for x, y, z, sx, sy, sz, color, nombre in sorted(registro, key=lambda p: p[1]):
        if nombre in ('OceanoV2', 'FondoMarV3'):
            continue
        cx, cy = 330 + x * 1.5, 390 + z * 1.5
        if nombre in ('PlazaDiscoV2', 'PlazaMosaicoV2', 'FuenteBordeV2',
                      'FuenteAguaV2', 'SpawnPlataformaV2'):
            r = sz * 0.75
            d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=color)
            continue
        rx, rz = max(1.1, sx * 0.72), max(1.1, sz * 0.72)
        d.rectangle([cx - rx, cy - rz, cx + rx, cy + rz], fill=color)
    d.text((24, 18), "Lobby v6 - cenital", fill=(255, 255, 255))

    def panel(x0, cx0, cz0, radio, escala, titulo, ybase=735, k=8.2):
        for fila in range(780):  # cielo calido
            f = fila / 780
            d.line([(x0, fila), (x0 + 580, fila)],
                   fill=(int(255 - 72 * f), int(216 - 62 * f),
                         int(172 - 22 * f)))
        for r, tono in ((120, (255, 232, 186)), (78, (255, 246, 210)),
                        (46, (255, 252, 230))):
            d.ellipse([x0 + 470 - r, 130 - r, x0 + 470 + r, 130 + r],
                      fill=tono)
        for x, y, z, sx, sy, sz, color, nombre in sorted(
                registro, key=lambda p: p[2]):
            if abs(x - cx0) > radio or abs(z - cz0) > radio:
                continue
            if nombre in ('FondoMarV3', 'AguaOla', 'Caustica', 'BaseIslaV2',
                          'AnclaPolenV6', 'AnclaHojasV3', 'FarolaHaloV6'):
                continue
            cx = x0 + 290 + (x - cx0) * escala
            cy = ybase - y * k
            rx, ry = max(1.1, sx * escala * 0.46), max(1.1, sy * k * 0.46)
            if "Copa" in nombre or "Hoja" in nombre or "Agujas" in nombre \
                    or "Arbusto" in nombre or "Foliolo" in nombre:
                d.polygon([(cx - rx, cy), (cx, cy - ry * 0.55),
                           (cx + rx, cy), (cx, cy + ry * 0.55)], fill=color)
            else:
                d.rectangle([cx - rx, cy - ry, cx + rx, cy + ry], fill=color)
        d.text((x0 + 22, 18), titulo, fill=(60, 40, 20))

    # plaza en cenital cercana: adoquines, mosaico, drenajes y fuente
    d.rectangle([660, 0, 1240, 780], fill=(96, 170, 76))
    for x, y, z, sx, sy, sz, color, nombre in sorted(registro, key=lambda p: p[1]):
        if abs(x) > 70 or abs(z - 25) > 70:
            continue
        if nombre in ('FondoMarV3', 'AguaOla', 'Caustica', 'BaseIslaV2',
                      'SombraFalsaV6', 'AnclaPolenV6'):
            continue
        cx, cy = 950 + x * 4.0, 400 + (z - 25) * 4.0
        if nombre in ('PlazaDiscoV2', 'PlazaMosaicoV2', 'FuenteBordeV2',
                      'FuenteAguaV2', 'FuenteBordeAltoV6',
                      'FuenteAguaAltaV6'):
            r = sz * 2.0
            d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=color)
            continue
        rx, rz = max(1.2, sx * 1.85), max(1.2, sz * 1.85)
        d.rectangle([cx - rx, cy - rz, cx + rx, cy + rz], fill=color)
    d.text((682, 18), "Lobby v6 - plaza: adoquines, mosaico y fuente",
           fill=(255, 255, 255))
    panel(1240, -46, 62, 23, 10.5, "Lobby v6 - fuente de dos niveles",
          ybase=765, k=17.0)
    panel(1820, 0, -78, 62, 4.4, "Lobby v6 - templo sin lavado",
          ybase=760, k=6.4)
    img.save(PREVIEW)


def main():
    raiz = ET.Element("roblox", {"version": "4"})
    ws, wsp = item(raiz, "Workspace", "Workspace")
    sub(wsp, "bool", "StreamingEnabled", "true")
    sub(wsp, "int", "StreamingMinRadius", 64)
    sub(wsp, "int", "StreamingTargetRadius", 320)
    isla, _ = item(ws, "Folder", "IslaPrisma")
    detalle, _ = item(isla, "Folder", "DetalleV07")
    lobby, _ = item(detalle, "Folder", "LobbyTemploDelAlba")

    terreno(lobby)
    # caminos: spawn -> plaza -> templo, y ramales a cabanas/mercado/obra
    camino(lobby, [(0, 150), (0, 112), (0, 78), (0, 44)], ancho=9)
    camino(lobby, [(0, 8), (0, -28), (0, -52)], ancho=10)
    camino(lobby, [(-30, 48), (-66, 46), (-92, 40)])
    camino(lobby, [(30, 48), (66, 46), (92, 40)])
    camino(lobby, [(-36, 2), (-74, -22), (-96, -42)])
    camino(lobby, [(36, 2), (74, -22), (96, -42)])
    camino(lobby, [(-24, 72), (-46, 88), (-58, 92)])
    camino(lobby, [(24, 72), (46, 88), (58, 92)])
    camino(lobby, [(40, 84), (70, 104), (86, 114)])
    camino(lobby, [(0, 150), (-34, 146), (-70, 132), (-104, 104)], ancho=6)
    plaza(lobby)
    templo(lobby)
    cabana(lobby, -108, 38, math.pi / 2 - 0.35, "CabanaRescatista1",
           (168, 84, 62))
    cabana(lobby, 108, 38, -math.pi / 2 + 0.35, "CabanaRescatista2",
           (92, 128, 150))
    cabana(lobby, -112, -48, math.pi / 2 + 0.5, "TiendaPrisma",
           (110, 150, 96))
    cabana(lobby, 112, -48, -math.pi / 2 - 0.5, "TallerPrisma",
           (150, 110, 150))
    puesto(lobby, -58, 92, 0.25, (206, 92, 82), "PuestoCristales")
    puesto(lobby, 58, 92, -0.25, (86, 152, 196), "PuestoPociones")
    puesto(lobby, 0, 122, 0, (232, 182, 84), "PuestoFrutas")
    construccion(lobby)
    carreta(lobby, -44, 118, 0.5)
    carreta(lobby, 70, -18, -1.1)
    ocupados = [(-108, 38), (108, 38), (-112, -48), (112, -48),
                (-58, 92), (58, 92), (0, 122), (92, 118), (0, -98),
                (0, 25), (-46, 62)]
    follaje(lobby, ocupados)
    vida_v6(lobby)
    sombras_falsas(lobby)
    # cercas y farolas de caminos
    cerca(lobby, -78, 128, -34, 140)
    cerca(lobby, 34, 140, 66, 128)
    cerca(lobby, -140, 8, -128, 66)
    cerca(lobby, 128, 66, 140, 8)
    cerca(lobby, -128, -86, -84, -104)
    cerca(lobby, 84, -104, 128, -86)
    for x, z in ((-9, 128), (9, 104), (-9, 66), (9, -16), (-40, 58),
                 (40, 58), (-80, 30), (80, 30), (-84, -34), (84, -34)):
        farola(lobby, x, z)
    for x, z in ((-20, -44), (20, -44), (-58, 76), (58, 76)):
        antorcha(lobby, x, altura(x, z), z)
    # carteles tutorial y cofres (los lee HerramientasServidor)
    cartel(lobby, "CartelV07_Bienvenida", -13, 132, 0.15)
    cartel(lobby, "CartelV07_Tutorial1", 14, 108, -0.15)
    cartel(lobby, "CartelV07_Tutorial2", -14, 84, 0.15)
    cartel(lobby, "CartelV07_Tutorial3", 14, 60, -0.15)
    cartel(lobby, "CartelV07_Cofres", 44, 30, -0.7)
    cartel(lobby, "CartelV07_Construccion", 66, 100, -0.35)
    herramientas = ["Linterna", "Bobina", "Capa", "Teletransporte",
                    "Luciernagas"]
    for i, h in enumerate(herramientas):
        ang = i / len(herramientas) * math.tau + 0.55
        cofre(lobby, h, 100 + i, math.cos(ang) * 47, 25 + math.sin(ang) * 47,
              -ang + math.pi / 2)
    # spawn mirando al templo
    sy = altura(0, 142)
    parte(lobby, "SpawnPlataformaV2", (0, sy + 0.5, 142), (20, 1.1, 20),
          PIEDRA, "Cobblestone", "Cylinder", roll=math.pi / 2)
    spawn, sprops = item(lobby, "SpawnLocation", "SpawnLobby")
    sub(sprops, "bool", "Anchored", "true")
    sub(sprops, "bool", "CanCollide", "true")
    cf = sub(sprops, "CoordinateFrame", "CFrame")
    sub(cf, "X", "", 0); sub(cf, "Y", "", sy + 1.6); sub(cf, "Z", "", 142)
    m = matriz(yaw=math.pi)
    for i in range(3):
        for j in range(3):
            sub(cf, "R%d%d" % (i, j), "", round(m[i][j], 6))
    v = sub(sprops, "Vector3", "size")
    sub(v, "X", "", 13); sub(v, "Y", "", 1); sub(v, "Z", "", 13)
    sub(sprops, "Color3uint8", "Color3uint8", (110 << 16) | (210 << 8) | 200)
    sub(sprops, "token", "Material", MAT["Marble"])
    sub(sprops, "bool", "Neutral", "true")

    # luz calida de atardecer (la v1 era gris y apagada)
    lighting, lprops = item(raiz, "Lighting", "Lighting")
    sub(lprops, "token", "Technology", 3)  # Future: luz y sombras suaves
    sub(lprops, "float", "Brightness", 2.95)
    sub(lprops, "float", "ClockTime", 17.65)  # sol bajo: sombras largas
    sub(lprops, "float", "GeographicLatitude", 24)
    sub(lprops, "bool", "GlobalShadows", "true")
    sub(lprops, "float", "ShadowSoftness", 0.22)  # sombras definidas
    sub(lprops, "float", "EnvironmentDiffuseScale", 0.52)
    sub(lprops, "float", "EnvironmentSpecularScale", 0.7)
    sub(lprops, "float", "ExposureCompensation", 0.02)
    for nom, val in (("Ambient", (0.33, 0.36, 0.43)),  # sombra fresca azulada
                     ("OutdoorAmbient", (0.4, 0.44, 0.5)),
                     ("FogColor", (1.0, 0.80, 0.60))):
        c = sub(lprops, "Color3", nom)
        sub(c, "R", "", val[0]); sub(c, "G", "", val[1]); sub(c, "B", "", val[2])
    sub(lprops, "float", "FogStart", 430)  # niebla solo lejos, no lava sombras
    sub(lprops, "float", "FogEnd", 1450)
    efecto_luz(lighting, "Atmosphere", "Atmosphere",
               [("float", "Density", 0.17), ("float", "Offset", 0.42),
                ("Color3", "Color", (1.0, 0.84, 0.66)),
                ("Color3", "Decay", (0.72, 0.56, 0.44)),
                ("float", "Glare", 1.05), ("float", "Haze", 1.15)])
    efecto_luz(lighting, "BloomEffect", "Bloom",
               [("float", "Intensity", 0.5), ("float", "Size", 34),
                ("float", "Threshold", 1.08)])
    efecto_luz(lighting, "SunRaysEffect", "SunRays",
               [("float", "Intensity", 0.13), ("float", "Spread", 0.68)])
    efecto_luz(lighting, "ColorCorrectionEffect", "ColorCorrection",
               [("float", "Brightness", 0.0), ("float", "Contrast", 0.2),
                ("float", "Saturation", 0.29),
                ("Color3", "TintColor", (1.0, 0.93, 0.82))])
    efecto_luz(lighting, "DepthOfFieldEffect", "DepthOfField",
               [("float", "FarIntensity", 0.08), ("float", "NearIntensity", 0.4),
                ("float", "FocusDistance", 0.05),
                ("float", "InFocusRadius", 42)])
    efecto_luz(lighting, "Sky", "Sky",
               [("float", "CelestialBodiesShown", 1),
                ("float", "StarCount", 2500)])
    sp, _ = item(raiz, "StarterPlayer", "StarterPlayer")
    sps, _ = item(sp, "StarterPlayerScripts", "StarterPlayerScripts")
    with open(os.path.join(BASE, "..", "src", "StarterPlayer",
                           "AguaShader.client.lua"), encoding="utf-8") as f:
        fuente_agua = f.read()
    agua_e, aprops = item(sps, "LocalScript", "AguaShader")
    sub(aprops, "ProtectedString", "Source", fuente_agua)
    sss, _ = item(raiz, "ServerScriptService", "ServerScriptService")
    for nombre, ruta in SCRIPTS:
        with open(ruta, encoding="utf-8") as f:
            fuente = f.read()
        script_e, props = item(sss, "Script", nombre)
        sub(props, "ProtectedString", "Source", fuente)
    ET.ElementTree(raiz).write(SALIDA, encoding="utf-8", xml_declaration=True)
    vista_previa()
    print("lobby v6 escrito:", SALIDA, "items:", contador[0],
          "partes registradas:", len(registro))


if __name__ == "__main__":
    main()
