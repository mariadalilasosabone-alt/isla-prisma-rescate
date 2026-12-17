#!/usr/bin/env python3
"""Genera Isla Prisma v0.3: .rbxlx + .lua + fuentes src/.

Capas v0.3 sobre la v0.2 (rama sistema-v03): zonas Cueva (150) y Cielo (300)
con centinelas propios, ingreso pasivo del altar con tope, evento temporal
"Lluvia de cristales" (entregas x2), HUD con ingreso/evento y DataStore
compatible hacia atras. Sin assets ni sonidos de terceros; manda el servidor.
La v0.2 aun no esta probada en Studio: nada de esto se une a main todavia.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import generar_v02 as v02

PROYECTO = Path.home() / "workspace/roblox/juego-ultra"
SALIDA = Path.home() / "workspace/your_files"
NOMBRE = "Isla-Prisma-v0.3"

PARTES = []
for datos in v02.PARTES:
    if datos[1] == "Oceano":  # el mapa crece hacia el este: oceano mas largo
        datos = ("", "Oceano", "Part", (430, 2, 130), (150, -6, 0),
                 (41, 128, 185), "SmoothPlastic", False, None)
    PARTES.append(datos)


def parte(carpeta, nombre, tam, pos, color, material="SmoothPlastic",
          colision=True, forma=None):
    PARTES.append((carpeta, nombre, "Part", tam, pos, color, material,
                   colision, forma))


def antorcha(nombre, x, suelo_y, z):
    parte("Decoracion", f"AntorchaPoste{nombre}", (1, 5, 1),
          (x, suelo_y + 2.5, z), (90, 60, 40), "Wood")
    parte("Decoracion", f"AntorchaLlama{nombre}", (1.6, 1.6, 1.6),
          (x, suelo_y + 5.6, z), (255, 170, 60), "Neon", False, "Ball")


def roca(nombre, x, y, z, tam=5, color=(100, 95, 105)):
    parte("Decoracion", f"Roca{nombre}", (tam, tam, tam), (x, y, z),
          color, "SmoothPlastic", True, "Ball")


def cristal_decor(nombre, x, y, z, color):
    parte("Decoracion", f"CristalDecor{nombre}", (2.2, 3.4, 2.2), (x, y, z),
          color, "Neon", False, "Ball")


# Puentes y plataformas nuevas: escalon de 1 stud por zona, como las demas.
parte("Plataformas", "Puente4", (30, 2, 10), (221, 5, 0), (105, 100, 120))
parte("Plataformas", "Cueva", (34, 2, 34), (253, 6, 0), (74, 66, 96))
parte("Plataformas", "Puente5", (30, 2, 10), (285, 7, 0), (210, 220, 240))
parte("Plataformas", "Cielo", (34, 2, 34), (317, 8, 0), (235, 242, 255))
for i, (x, z) in enumerate([(244, -9), (253, 0), (262, 9)], 1):
    parte("Cristales", f"CristalCueva{i}", (3.2, 3.2, 3.2), (x, 9, z),
          (170, 90, 255), "Neon", False, "Ball")
for i, (x, z) in enumerate([(308, -9), (317, 0), (326, 9)], 1):
    parte("Cristales", f"CristalCielo{i}", (3.4, 3.4, 3.4), (x, 11, z),
          (255, 120, 200), "Neon", False, "Ball")
parte("Centinelas", "CentinelaCueva", (4, 7, 4), (253, 10.5, 0),
      (140, 60, 220), "Neon", False)
parte("Centinelas", "CentinelaCielo", (4, 7, 4), (317, 12.5, 0),
      (255, 60, 170), "Neon", False)
# Decoracion Cueva: rocas oscuras, cristales violetas y antorchas.
roca("Cueva1", 240, 9.5, 12, 5, (80, 74, 96))
roca("Cueva2", 266, 9.5, -12, 5, (80, 74, 96))
roca("Cueva3", 266, 9, 12, 4, (92, 86, 110))
cristal_decor("Cueva1", 242, 8.6, -6, (170, 90, 255))
cristal_decor("Cueva2", 264, 8.6, 6, (170, 90, 255))
antorcha("Cueva1", 240, 7, -4)
antorcha("Cueva2", 266, 7, 4)
# Decoracion Cielo: nubes propias, cristales rosas y antorchas.
for i, (x, z) in enumerate([(304, 12), (330, -12), (330, 12)], 1):
    parte("Decoracion", f"Nube{i}", (9, 3.4, 7), (x, 10.4, z),
          (255, 255, 255), "SmoothPlastic", False, "Ball")
cristal_decor("Cielo1", 306, 10.6, -6, (255, 120, 200))
cristal_decor("Cielo2", 328, 10.6, 6, (255, 120, 200))
antorcha("Cielo1", 304, 9, -4)
antorcha("Cielo2", 330, 9, 4)
for i, (x, y) in enumerate([(214, 6), (230, 6), (278, 8), (294, 8)], 7):
    antorcha(f"Puente{i}", x, y, -4.2)


def tabla_lua():
    filas = []
    for carpeta, nombre, clase, tam, pos, color, material, colision, forma in PARTES:
        filas.append(
            '\t{ carpeta = "%s", nombre = "%s", clase = "%s", tamano = {%s}, '
            'posicion = {%s}, color = {%d, %d, %d}, material = "%s", colision = %s, forma = %s },'
            % (carpeta, nombre, clase,
               ", ".join(str(v) for v in tam), ", ".join(str(v) for v in pos),
               color[0], color[1], color[2], material,
               "true" if colision else "false",
               f'"{forma}"' if forma else "nil"))
    return "\n".join(filas)


def reemplazar(texto, viejo, nuevo, veces=1):
    assert texto.count(viejo) >= veces, f"no encontrado: {viejo[:70]!r}"
    return texto.replace(viejo, nuevo, veces)


def hud_v03():
    hud = v02.HUD_LUA
    hud = reemplazar(hud, "-- Isla Prisma v0.2: HUD del jugador",
                     "-- Isla Prisma v0.3: HUD del jugador")
    hud = reemplazar(
        hud,
        'local objetivo = etiqueta("Objetivo"',
        'local ingreso = etiqueta("Ingreso", UDim2.new(0, 12, 0, 132), '
        'UDim2.new(0.3, -16, 0, 44),\n'
        '\t"Altar: +0/min", Color3.fromRGB(30, 110, 70))\n'
        'local evento = etiqueta("Evento", UDim2.new(0.31, 0, 0, 12), '
        'UDim2.new(0.29, 0, 0, 52),\n'
        '\t"", Color3.fromRGB(150, 40, 130))\n'
        'evento.Visible = false\n'
        'local objetivo = etiqueta("Objetivo"')
    hud = reemplazar(
        hud,
        '\tobjetivo.Text = jugador:GetAttribute("Objetivo")',
        '\tingreso.Text = "Altar: +" .. (jugador:GetAttribute("IngresoPasivo") or 0) .. "/min"\n'
        '\tlocal textoEvento = jugador:GetAttribute("Evento") or ""\n'
        '\tevento.Text = textoEvento\n'
        '\tevento.Visible = textoEvento ~= ""\n'
        '\tobjetivo.Text = jugador:GetAttribute("Objetivo")')
    hud = reemplazar(
        hud,
        '"CostoVelocidad", "CostoMochila", "Objetivo" }',
        '"CostoVelocidad", "CostoMochila", "Objetivo", "IngresoPasivo", "Evento" }')
    return hud


def servidor_v03(hud):
    s = v02.SERVIDOR_LUA
    s = reemplazar(s, "-- Isla Prisma: Rescate de Cristales v0.2 (detalle sobre el prototipo)",
                   "-- Isla Prisma: Rescate de Cristales v0.3 (Cueva, Cielo, ingreso pasivo y evento)")
    s = reemplazar(
        s,
        '\tVolcan = { valor = 80, peso = 3 },\n}',
        '\tVolcan = { valor = 80, peso = 3 },\n'
        '\tCueva = { valor = 150, peso = 3 },\n'
        '\tCielo = { valor = 300, peso = 4 },\n}')
    s = reemplazar(
        s,
        '\tCentinelaVolcan = { zona = "Volcan", velocidad = 12, radio = 36 },\n}',
        '\tCentinelaVolcan = { zona = "Volcan", velocidad = 12, radio = 36 },\n'
        '\tCentinelaCueva = { zona = "Cueva", velocidad = 12, radio = 36 },\n'
        '\tCentinelaCielo = { zona = "Cielo", velocidad = 12.5, radio = 36 },\n}')
    s = reemplazar(
        s,
        'local MULTIPLICADOR_RARO = 5\n',
        'local MULTIPLICADOR_RARO = 5\n'
        'local INGRESO_POR_ENTREGAS = 5 -- 1 moneda/min por cada 5 entregas\n'
        'local INGRESO_TOPE = 30 -- maximo de monedas por minuto\n'
        'local EVENTO_ESPERA = 300 -- segundos entre lluvias de cristales\n'
        'local EVENTO_DURACION = 45 -- segundos de entregas x2\n'
        'local multiplicadorEvento = 1\n'
        'local textoEvento = ""\n')
    s = reemplazar(
        s,
        'letrero(raiz:WaitForChild("Plataformas"):WaitForChild("Spawn"),',
        'letrero(raiz:WaitForChild("Plataformas"):WaitForChild("Cueva"), '
        '"CUEVA: 150 - CENTINELA VIOLETA")\n'
        'letrero(raiz:WaitForChild("Plataformas"):WaitForChild("Cielo"), '
        '"CIELO: 300 - SOLO PARA RAPIDOS")\n'
        'letrero(raiz:WaitForChild("Plataformas"):WaitForChild("Spawn"),')
    # Ingreso pasivo: calculo y atributo para el HUD.
    s = reemplazar(
        s,
        'local function actualizarHud(jugador)',
        'local function ingresoPorMinuto(jugador)\n'
        '\tlocal stats = jugador:FindFirstChild("leaderstats")\n'
        '\tif not stats then return 0 end\n'
        '\treturn math.min(INGRESO_TOPE,\n'
        '\t\tmath.floor(stats.Entregas.Value / INGRESO_POR_ENTREGAS))\n'
        'end\n\n'
        'local function actualizarHud(jugador)')
    s = reemplazar(
        s,
        '\tjugador:SetAttribute("Objetivo", datos.objetivo)\nend',
        '\tjugador:SetAttribute("Objetivo", datos.objetivo)\n'
        '\tjugador:SetAttribute("IngresoPasivo", ingresoPorMinuto(jugador))\n'
        '\tjugador:SetAttribute("Evento", textoEvento)\nend')
    # Guardado compatible: campo nuevo con valor por defecto 0.
    s = reemplazar(s, '\t\tnivelVelocidad = 0, capacidad = 1, carga = {}, ultimoPad = 0,',
                   '\t\tnivelVelocidad = 0, capacidad = 1, carga = {}, ultimoPad = 0,\n'
                   '\t\tingresoTotal = 0,')
    s = reemplazar(s, '\t\tcapacidad = datos.capacidad,\n\t}',
                   '\t\tcapacidad = datos.capacidad,\n'
                   '\t\tingresoTotal = datos.ingresoTotal,\n\t}')
    s = reemplazar(
        s,
        '\t\t\tdatos.capacidad = math.clamp(tonumber(registro.capacidad) or 1, 1, CAPACIDAD_MAXIMA)',
        '\t\t\tdatos.capacidad = math.clamp(tonumber(registro.capacidad) or 1, 1, CAPACIDAD_MAXIMA)\n'
        '\t\t\tdatos.ingresoTotal = math.max(0, tonumber(registro.ingresoTotal) or 0)')
    s = reemplazar(
        s,
        'datos.objetivo = "Objetivo: sigue rescatando cristales, prueba el Bosque y el Volcan"',
        'datos.objetivo = "Objetivo: sigue rescatando cristales, prueba la Cueva y el Cielo"')
    # Objetivo tras comprar mochila: guiar a las zonas nuevas.
    s = reemplazar(
        s,
        '\tdatos.capacidad += 1\n\tprint(jugador.Name .. " compro mochila capacidad " .. datos.capacidad)',
        '\tdatos.capacidad += 1\n'
        '\tdatos.objetivo = "Objetivo: cruza el Volcan hasta la Cueva (150) y el Cielo (300)"\n'
        '\tprint(jugador.Name .. " compro mochila capacidad " .. datos.capacidad)')
    # Altar: multiplicador del evento, decidido por el servidor.
    s = reemplazar(s, '\tlocal valor = valorTotal(datos)\n\tlocal cantidad = #datos.carga',
                   '\tlocal valor = valorTotal(datos) * multiplicadorEvento\n'
                   '\tlocal cantidad = #datos.carga')
    # Bucles de ingreso pasivo y evento, antes del print final.
    s = reemplazar(
        s,
        'print("Isla Prisma v0.2 listo: recoge cristales y entregalos en el altar")',
        'task.spawn(function()\n'
        '\twhile true do\n'
        '\t\ttask.wait(60)\n'
        '\t\tfor jugador, datos in pairs(datosJugador) do\n'
        '\t\t\tlocal pago = ingresoPorMinuto(jugador)\n'
        '\t\t\tlocal stats = jugador:FindFirstChild("leaderstats")\n'
        '\t\t\tif pago > 0 and stats then\n'
        '\t\t\t\tstats.Monedas.Value += pago\n'
        '\t\t\t\tdatos.ingresoTotal += pago\n'
        '\t\t\t\tactualizarHud(jugador)\n'
        '\t\t\tend\n'
        '\t\tend\n'
        '\tend\n'
        'end)\n\n'
        'local function anunciarEvento(texto)\n'
        '\ttextoEvento = texto\n'
        '\tfor jugador in pairs(datosJugador) do\n'
        '\t\tjugador:SetAttribute("Evento", texto)\n'
        '\tend\n'
        'end\n\n'
        'task.spawn(function()\n'
        '\ttask.wait(90) -- primera lluvia pronto, para poder probarla\n'
        '\twhile true do\n'
        '\t\tmultiplicadorEvento = 2\n'
        '\t\tfor restante = EVENTO_DURACION, 1, -1 do\n'
        '\t\t\tanunciarEvento("LLUVIA DE CRISTALES: entregas x2 (" .. restante .. "s)")\n'
        '\t\t\ttask.wait(1)\n'
        '\t\tend\n'
        '\t\tmultiplicadorEvento = 1\n'
        '\t\tanunciarEvento("")\n'
        '\t\tprint("Isla Prisma: termino la lluvia de cristales")\n'
        '\t\ttask.wait(EVENTO_ESPERA)\n'
        '\tend\n'
        'end)\n\n'
        'print("Isla Prisma v0.3 listo: recoge cristales y entregalos en el altar")')
    s = s.replace("__TABLA__", tabla_lua()).replace("__HUD__", hud)
    return s


def main():
    hud = hud_v03()
    servidor = servidor_v03(hud)
    assert "]]>" not in servidor and "]]>" not in hud
    assert "]==]" not in hud
    v02.PARTES = PARTES  # el generador XML de la v0.2 usa su lista global
    SALIDA.mkdir(parents=True, exist_ok=True)
    (SALIDA / f"{NOMBRE}.lua").write_text(servidor, encoding="utf-8")
    (SALIDA / f"{NOMBRE}.rbxlx").write_text(
        v02.generar_rbxlx(servidor, hud), encoding="utf-8")
    (PROYECTO / "src/ServerScriptService/IslaPrismaServidor.server.lua").write_text(
        servidor, encoding="utf-8")
    (PROYECTO / "src/StarterGui/HudCliente.client.lua").write_text(hud, encoding="utf-8")
    print(f"partes={len(PARTES)} servidor={len(servidor)} bytes hud={len(hud)} bytes")


if __name__ == "__main__":
    main()
