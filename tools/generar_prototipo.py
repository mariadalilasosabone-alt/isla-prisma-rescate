#!/usr/bin/env python3
"""Genera el prototipo Isla Prisma: .rbxlx + .lua (mismo enfoque que generar_obby.py)."""
from pathlib import Path
from xml.sax.saxutils import escape

PROYECTO = Path.home() / "workspace/roblox/juego-ultra"
SALIDA = Path.home() / "workspace/your_files"
NOMBRE = "Prototipo-Isla-Prisma"

# carpeta, nombre, clase, tamano, posicion, color RGB, material, colision, forma
PARTES = [
    ("Plataformas", "Base", "Part", (36, 2, 36), (0, 0, 0), (106, 204, 140), "SmoothPlastic", True, None),
    ("Plataformas", "Spawn", "SpawnLocation", (8, 1, 8), (0, 1.5, 11), (240, 240, 240), "SmoothPlastic", True, None),
    ("Altar", "AltarBase", "Part", (10, 2, 10), (0, 2, -10), (95, 39, 205), "SmoothPlastic", True, None),
    ("Altar", "ZonaAltar", "Part", (10, 1, 10), (0, 3.5, -10), (72, 219, 251), "Neon", False, None),
    ("Altar", "CristalAltar", "Part", (4, 4, 4), (0, 7, -10), (72, 219, 251), "Neon", False, "Ball"),
    ("Tienda", "PadVelocidad", "Part", (8, 1, 8), (12, 1.5, 9), (255, 159, 67), "Neon", True, None),
    ("", "Oceano", "Part", (300, 2, 130), (95, -6, 0), (41, 128, 185), "SmoothPlastic", False, None),
    ("Plataformas", "Puente1", "Part", (30, 2, 10), (33, 0, 0), (190, 150, 100), "Wood", True, None),
    ("Plataformas", "Playa", "Part", (30, 2, 30), (63, 0, 0), (245, 222, 160), "SmoothPlastic", True, None),
    ("Plataformas", "Puente2", "Part", (30, 2, 10), (93, 1, 0), (190, 150, 100), "Wood", True, None),
    ("Plataformas", "Bosque", "Part", (34, 2, 34), (125, 2, 0), (46, 140, 80), "SmoothPlastic", True, None),
    ("Plataformas", "Puente3", "Part", (30, 2, 10), (157, 3, 0), (120, 110, 110), "SmoothPlastic", True, None),
    ("Plataformas", "Volcan", "Part", (34, 2, 34), (189, 4, 0), (70, 64, 70), "SmoothPlastic", True, None),
    ("", "Lava1", "Part", (10, 1, 10), (182, 5.5, -9), (255, 60, 40), "Neon", True, None),
    ("", "Lava2", "Part", (10, 1, 10), (196, 5.5, 9), (255, 60, 40), "Neon", True, None),
    ("Centinelas", "CentinelaBosque", "Part", (4, 7, 4), (125, 6.5, 0), (200, 40, 60), "Neon", False, None),
    ("Centinelas", "CentinelaVolcan", "Part", (4, 7, 4), (189, 8.5, 0), (255, 80, 30), "Neon", False, None),
]
for i, (x, z) in enumerate([(55, -8), (63, 0), (71, 8)], 1):
    PARTES.append(("Cristales", f"CristalPlaya{i}", "Part", (2.6, 2.6, 2.6), (x, 3, z),
                   (72, 219, 251), "Neon", False, "Ball"))
for i, (x, z) in enumerate([(116, -9), (125, 0), (134, 9)], 1):
    PARTES.append(("Cristales", f"CristalBosque{i}", "Part", (2.8, 2.8, 2.8), (x, 5, z),
                   (46, 230, 130), "Neon", False, "Ball"))
for i, (x, z) in enumerate([(180, -9), (189, 0), (198, 9)], 1):
    PARTES.append(("Cristales", f"CristalVolcan{i}", "Part", (3, 3, 3), (x, 7, z),
                   (255, 170, 0), "Neon", False, "Ball"))
PARTES += [
    ("Decoracion", "Tronco1", "Part", (2, 7, 2), (114, 6.5, -12), (121, 85, 50), "Wood", True, None),
    ("Decoracion", "Hojas1", "Part", (7, 7, 7), (114, 12, -12), (39, 174, 96), "SmoothPlastic", True, "Ball"),
    ("Decoracion", "Tronco2", "Part", (2, 7, 2), (136, 6.5, 12), (121, 85, 50), "Wood", True, None),
    ("Decoracion", "Hojas2", "Part", (7, 7, 7), (136, 12, 12), (39, 174, 96), "SmoothPlastic", True, "Ball"),
    ("Decoracion", "Roca1", "Part", (5, 5, 5), (178, 7.5, 12), (100, 95, 105), "SmoothPlastic", True, "Ball"),
    ("Decoracion", "Roca2", "Part", (5, 5, 5), (200, 7.5, -12), (100, 95, 105), "SmoothPlastic", True, "Ball"),
    ("Decoracion", "PalmeraTronco", "Part", (2, 8, 2), (54, 5, 11), (160, 120, 80), "Wood", True, None),
    ("Decoracion", "PalmeraHojas", "Part", (8, 4, 8), (54, 10, 11), (60, 200, 110), "SmoothPlastic", True, "Ball"),
]

MATERIAL_TOKEN = {"Plastic": 256, "SmoothPlastic": 272, "Neon": 288, "Wood": 512}
FORMA_TOKEN = {"Block": 0, "Ball": 1, "Cylinder": 2}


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


LUA = '''-- Isla Prisma: Rescate de Cristales (PROTOTIPO de la mecanica principal)
-- Pon este codigo en un Script dentro de ServerScriptService y pulsa Play.
-- Si el mapa ya existe (archivo .rbxlx), no lo duplica: solo activa el juego.
-- Mecanica: recoge un cristal, cargalo (pesado = mas lento), entregalo en el
-- altar por monedas, esquiva al centinela de cada zona y compra velocidad.
-- Todo lo valida el servidor: valores, costos, distancias y tiempos.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local PARTES = {
__TABLA__
}

local ZONAS = {
	Playa = { valor = 10, peso = 1 },
	Bosque = { valor = 30, peso = 2 },
	Volcan = { valor = 80, peso = 3 },
}
local CENTINELAS = {
	CentinelaBosque = { zona = "Bosque", velocidad = 11.5, radio = 36 },
	CentinelaVolcan = { zona = "Volcan", velocidad = 12, radio = 36 },
}
local VELOCIDAD_BASE = 16
local COSTO_BASE = 50
local NIVEL_MAXIMO = 10

local function carpeta(padre, nombre)
	local f = padre:FindFirstChild(nombre)
	if not f then
		f = Instance.new("Folder")
		f.Name = nombre
		f.Parent = padre
	end
	return f
end

local raiz = Workspace:FindFirstChild("IslaPrisma")
if not raiz then
	raiz = Instance.new("Folder")
	raiz.Name = "IslaPrisma"
	raiz.Parent = Workspace
	for _, datos in ipairs(PARTES) do
		local padre = raiz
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
		parte.Parent = padre
	end
	print("Isla Prisma: mapa creado")
end

local function letrero(parte, texto)
	if not parte or parte:FindFirstChild("Letrero") then return end
	local gui = Instance.new("BillboardGui")
	gui.Name = "Letrero"
	gui.Size = UDim2.new(0, 220, 0, 50)
	gui.StudsOffset = Vector3.new(0, 4, 0)
	gui.AlwaysOnTop = true
	local etiqueta = Instance.new("TextLabel")
	etiqueta.Size = UDim2.new(1, 0, 1, 0)
	etiqueta.BackgroundTransparency = 0.35
	etiqueta.BackgroundColor3 = Color3.fromRGB(20, 20, 40)
	etiqueta.TextColor3 = Color3.fromRGB(255, 255, 255)
	etiqueta.TextScaled = true
	etiqueta.Font = Enum.Font.GothamBold
	etiqueta.Text = texto
	etiqueta.Parent = gui
	gui.Parent = parte
end

letrero(raiz:WaitForChild("Altar"):WaitForChild("ZonaAltar"), "ENTREGA CRISTALES")
letrero(raiz:WaitForChild("Tienda"):WaitForChild("PadVelocidad"), "VELOCIDAD +2")
letrero(raiz:WaitForChild("Plataformas"):WaitForChild("Playa"), "PLAYA: 10")
letrero(raiz:WaitForChild("Plataformas"):WaitForChild("Bosque"), "BOSQUE: 30 - CUIDADO")
letrero(raiz:WaitForChild("Plataformas"):WaitForChild("Volcan"), "VOLCAN: 80 - PELIGRO")

local datosJugador = {}

local function aplicarVelocidad(jugador)
	local datos = datosJugador[jugador]
	local personaje = jugador.Character
	local humanoide = personaje and personaje:FindFirstChildOfClass("Humanoid")
	if datos and humanoide then
		humanoide.WalkSpeed = math.max(6, VELOCIDAD_BASE + datos.nivelVelocidad * 2 - datos.peso * 2)
	end
end

local hogarCristal = {}
local function devolverCristal(cristal)
	local soldadura = cristal:FindFirstChild("SoldaduraCarga")
	if soldadura then soldadura:Destroy() end
	cristal.Anchored = true
	cristal.CanTouch = false
	cristal.Transparency = 1
	task.delay(6, function()
		if cristal.Parent then
			cristal.CFrame = hogarCristal[cristal]
			cristal.Transparency = 0
			cristal.CanTouch = true
			cristal:SetAttribute("Tomado", false)
		end
	end)
end

local function quitarCarga(jugador, devolver)
	local datos = datosJugador[jugador]
	if not datos or not datos.cargando then return end
	local cristal = datos.cargando
	datos.cargando = nil
	datos.zona = nil
	datos.valor = 0
	datos.peso = 0
	if devolver then
		devolverCristal(cristal)
	end
	aplicarVelocidad(jugador)
end

local function jugadorDe(hit)
	local personaje = hit and hit.Parent
	if not personaje then return nil end
	if not personaje:FindFirstChildOfClass("Humanoid") then return nil end
	return Players:GetPlayerFromCharacter(personaje)
end

local function prepararJugador(jugador)
	if datosJugador[jugador] then return end
	datosJugador[jugador] = { nivelVelocidad = 0, cargando = nil, zona = nil, valor = 0, peso = 0, ultimoPad = 0 }
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	for _, nombre in ipairs({ "Monedas", "Entregas", "Velocidad" }) do
		local valor = Instance.new("IntValue")
		valor.Name = nombre
		valor.Parent = stats
	end
	stats.Parent = jugador
	jugador.CharacterAdded:Connect(function(personaje)
		task.wait(0.2)
		aplicarVelocidad(jugador)
		local humanoide = personaje:WaitForChild("Humanoid")
		humanoide.Died:Connect(function()
			quitarCarga(jugador, true)
		end)
	end)
end

Players.PlayerAdded:Connect(prepararJugador)
for _, jugador in ipairs(Players:GetPlayers()) do
	prepararJugador(jugador)
end
Players.PlayerRemoving:Connect(function(jugador)
	quitarCarga(jugador, true)
	datosJugador[jugador] = nil
end)

for _, cristal in ipairs(raiz:WaitForChild("Cristales"):GetChildren()) do
	if cristal:IsA("BasePart") then
		hogarCristal[cristal] = cristal.CFrame
		cristal:SetAttribute("Tomado", false)
		local zona = string.match(cristal.Name, "^Cristal(%a+)")
		cristal.Touched:Connect(function(hit)
			if cristal:GetAttribute("Tomado") then return end
			local jugador = jugadorDe(hit)
			if not jugador then return end
			local datos = datosJugador[jugador]
			if not datos or datos.cargando then return end
			local personaje = jugador.Character
			local raizPersonaje = personaje and personaje:FindFirstChild("HumanoidRootPart")
			if not raizPersonaje then return end
			if (raizPersonaje.Position - cristal.Position).Magnitude > 12 then return end
			cristal:SetAttribute("Tomado", true)
			datos.cargando = cristal
			datos.zona = zona
			datos.valor = ZONAS[zona].valor
			datos.peso = ZONAS[zona].peso
			cristal.Anchored = false
			cristal.CanCollide = false
			cristal.CanTouch = false
			cristal.CFrame = raizPersonaje.CFrame * CFrame.new(0, 4, 0)
			local soldadura = Instance.new("WeldConstraint")
			soldadura.Name = "SoldaduraCarga"
			soldadura.Part0 = raizPersonaje
			soldadura.Part1 = cristal
			soldadura.Parent = cristal
			aplicarVelocidad(jugador)
			print(jugador.Name .. " carga un cristal de " .. zona)
		end)
	end
end

local ultimoAltar = {}
raiz:WaitForChild("Altar"):WaitForChild("ZonaAltar").Touched:Connect(function(hit)
	local jugador = jugadorDe(hit)
	if not jugador then return end
	local ahora = os.clock()
	if ultimoAltar[jugador] and ahora - ultimoAltar[jugador] < 1 then return end
	ultimoAltar[jugador] = ahora
	local datos = datosJugador[jugador]
	if not datos or not datos.cargando then return end
	local valor = datos.valor
	quitarCarga(jugador, true)
	local stats = jugador:FindFirstChild("leaderstats")
	if stats then
		stats.Monedas.Value += valor
		stats.Entregas.Value += 1
	end
	print(jugador.Name .. " entrego un cristal por " .. valor .. " monedas")
end)

raiz:WaitForChild("Tienda"):WaitForChild("PadVelocidad").Touched:Connect(function(hit)
	local jugador = jugadorDe(hit)
	if not jugador then return end
	local datos = datosJugador[jugador]
	if not datos then return end
	local ahora = os.clock()
	if ahora - datos.ultimoPad < 1 then return end
	datos.ultimoPad = ahora
	if datos.nivelVelocidad >= NIVEL_MAXIMO then return end
	local costo = COSTO_BASE * (datos.nivelVelocidad + 1)
	local stats = jugador:FindFirstChild("leaderstats")
	if not stats or stats.Monedas.Value < costo then
		print(jugador.Name .. " necesita " .. costo .. " monedas para velocidad")
		return
	end
	stats.Monedas.Value -= costo
	datos.nivelVelocidad += 1
	stats.Velocidad.Value = datos.nivelVelocidad
	aplicarVelocidad(jugador)
	print(jugador.Name .. " compro velocidad nivel " .. datos.nivelVelocidad)
end)

for _, nombre in ipairs({ "Lava1", "Lava2" }) do
	raiz:WaitForChild(nombre).Touched:Connect(function(hit)
		local humanoide = hit and hit.Parent and hit.Parent:FindFirstChildOfClass("Humanoid")
		if humanoide then
			humanoide.Health = 0
		end
	end)
end

for _, centinela in ipairs(raiz:WaitForChild("Centinelas"):GetChildren()) do
	local config = CENTINELAS[centinela.Name]
	if config and centinela:IsA("BasePart") then
		local hogar = centinela.Position
		local luz = Instance.new("PointLight")
		luz.Color = Color3.fromRGB(255, 60, 60)
		luz.Brightness = 1.5
		luz.Range = 12
		luz.Parent = centinela
		task.spawn(function()
			while centinela.Parent do
				local paso = task.wait(0.15)
				local objetivo = nil
				local mejorDistancia = config.radio
				for jugador, datos in pairs(datosJugador) do
					if datos.cargando and datos.zona == config.zona and jugador.Character then
						local raizPersonaje = jugador.Character:FindFirstChild("HumanoidRootPart")
						if raizPersonaje then
							local distancia = (raizPersonaje.Position - hogar).Magnitude
							if distancia < mejorDistancia then
								mejorDistancia = distancia
								objetivo = jugador
							end
						end
					end
				end
				local destino = hogar
				if objetivo then
					destino = objetivo.Character.HumanoidRootPart.Position
				end
				local delta = Vector3.new(destino.X - centinela.Position.X, 0, destino.Z - centinela.Position.Z)
				if delta.Magnitude > 1 then
					local avance = math.min(delta.Magnitude, config.velocidad * paso)
					centinela.Position += delta.Unit * avance
				end
				if objetivo then
					local raizPersonaje = objetivo.Character.HumanoidRootPart
					if (raizPersonaje.Position - centinela.Position).Magnitude < 5 then
						print("El centinela de " .. config.zona .. " atrapo a " .. objetivo.Name)
						quitarCarga(objetivo, true)
					end
				end
			end
		end)
	end
end

task.spawn(function()
	while true do
		task.wait(0.5)
		for jugador in pairs(datosJugador) do
			local personaje = jugador.Character
			local raizPersonaje = personaje and personaje:FindFirstChild("HumanoidRootPart")
			if raizPersonaje and raizPersonaje.Position.Y < -20 then
				raizPersonaje.CFrame = CFrame.new(0, 5, 11)
			end
		end
	end
end)

print("Isla Prisma listo: recoge un cristal y entregalo en el altar")
'''

contador = [0]


def ref():
    contador[0] += 1
    return f"RBX{contador[0]}"


def item_parte(datos, sangria):
    carpeta, nombre, clase, tam, pos, color, material, colision, forma = datos
    s = " " * sangria
    color_uint = 0xFF000000 + (color[0] << 16) + (color[1] << 8) + color[2]
    lineas = [
        f'{s}<Item class="{clase}" referent="{ref()}">',
        f"{s} <Properties>",
        f'{s}  <string name="Name">{escape(nombre)}</string>',
        f'{s}  <bool name="Anchored">true</bool>',
        f'{s}  <bool name="CanCollide">{"true" if colision else "false"}</bool>',
        f'{s}  <bool name="CanQuery">true</bool>',
        f'{s}  <bool name="CanTouch">true</bool>',
        f'{s}  <CoordinateFrame name="CFrame">',
        f"{s}   <X>{pos[0]}</X><Y>{pos[1]}</Y><Z>{pos[2]}</Z>",
        f"{s}   <R00>1</R00><R01>0</R01><R02>0</R02>",
        f"{s}   <R10>0</R10><R11>1</R11><R12>0</R12>",
        f"{s}   <R20>0</R20><R21>0</R21><R22>1</R22>",
        f"{s}  </CoordinateFrame>",
        f'{s}  <Vector3 name="size"><X>{tam[0]}</X><Y>{tam[1]}</Y><Z>{tam[2]}</Z></Vector3>',
        f'{s}  <Color3uint8 name="Color3uint8">{color_uint}</Color3uint8>',
        f'{s}  <token name="Material">{MATERIAL_TOKEN[material]}</token>',
    ]
    if forma:
        lineas.append(f'{s}  <token name="Shape">{FORMA_TOKEN[forma]}</token>')
    if clase == "SpawnLocation":
        lineas.append(f'{s}  <bool name="Neutral">true</bool>')
    lineas += [f"{s} </Properties>", f"{s}</Item>"]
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


def generar_rbxlx(lua):
    por_carpeta, sueltas = {}, []
    for datos in PARTES:
        if datos[0]:
            por_carpeta.setdefault(datos[0], []).append(datos)
        else:
            sueltas.append(datos)
    hijos_raiz = []
    for nombre_carpeta in ("Plataformas", "Altar", "Tienda", "Cristales", "Centinelas", "Decoracion"):
        hijos = "\n".join(item_parte(d, 7) for d in por_carpeta[nombre_carpeta])
        hijos_raiz.append(carpeta_xml(nombre_carpeta, hijos, 6))
    hijos_raiz += [item_parte(d, 6) for d in sueltas]
    raiz = carpeta_xml("IslaPrisma", "\n".join(hijos_raiz), 5)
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
   <float name="Brightness">2</float>
   <float name="ClockTime">14</float>
  </Properties>
 </Item>
 <Item class="Players" referent="{ref()}">
  <Properties>
   <string name="Name">Players</string>
  </Properties>
 </Item>
 <Item class="ServerScriptService" referent="{ref()}">
  <Properties>
   <string name="Name">ServerScriptService</string>
  </Properties>
  <Item class="Script" referent="{ref()}">
   <Properties>
    <string name="Name">IslaPrismaServidor</string>
    <ProtectedString name="Source"><![CDATA[{lua}]]></ProtectedString>
    <bool name="Disabled">false</bool>
   </Properties>
  </Item>
 </Item>
</roblox>
'''


def main():
    lua = LUA.replace("__TABLA__", tabla_lua())
    assert "]]>" not in lua
    (SALIDA / f"{NOMBRE}.lua").write_text(lua, encoding="utf-8")
    (SALIDA / f"{NOMBRE}.rbxlx").write_text(generar_rbxlx(lua), encoding="utf-8")
    destino = PROYECTO / "src/ServerScriptService/PrototipoServidor.server.lua"
    destino.write_text(lua, encoding="utf-8")
    print(f"partes={len(PARTES)} lua={len(lua)} bytes")


if __name__ == "__main__":
    main()
