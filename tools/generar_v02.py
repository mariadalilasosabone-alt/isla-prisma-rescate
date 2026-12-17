#!/usr/bin/env python3
"""Genera Isla Prisma v0.2: .rbxlx + .lua + fuentes src/ desde una sola lista.

Capas v0.2 sobre el prototipo: mapa detallado (decoracion propia por codigo,
antorchas con luz, iluminacion), HUD en StarterGui, tutorial por objetivo,
mochila 1->2->3, cristales raros x5 y DataStore seguro con reintentos.
Sin assets ni sonidos de terceros; el servidor valida todo.
"""
import sys
from pathlib import Path
from xml.sax.saxutils import escape

sys.path.insert(0, str(Path(__file__).parent))
import generar_prototipo as proto

PROYECTO = Path.home() / "workspace/roblox/juego-ultra"
SALIDA = Path.home() / "workspace/your_files"
NOMBRE = "Isla-Prisma-v0.2"

PARTES = list(proto.PARTES)
# Pad de mochila en la tienda de la base.
PARTES.append(("Tienda", "PadMochila", "Part", (8, 1, 8), (-12, 1.5, 9),
               (155, 89, 245), "Neon", True, None))


def arbol(nombre, x, z, suelo_y, escala=1.0):
    PARTES.append(("Decoracion", f"Tronco{nombre}", "Part", (2, 7 * escala, 2),
                   (x, suelo_y + 3.5 * escala, z), (121, 85, 50), "Wood", True, None))
    PARTES.append(("Decoracion", f"Hojas{nombre}", "Part", (7 * escala, 7 * escala, 7 * escala),
                   (x, suelo_y + (7 + 2) * escala, z), (39, 174, 96), "SmoothPlastic", True, "Ball"))


def palmera(nombre, x, z):
    PARTES.append(("Decoracion", f"PalmeraTronco{nombre}", "Part", (2, 8, 2),
                   (x, 5, z), (160, 120, 80), "Wood", True, None))
    PARTES.append(("Decoracion", f"PalmeraHojas{nombre}", "Part", (8, 4, 8),
                   (x, 10, z), (60, 200, 110), "SmoothPlastic", True, "Ball"))


def roca(nombre, x, y, z, tam=5):
    PARTES.append(("Decoracion", f"Roca{nombre}", "Part", (tam, tam, tam),
                   (x, y, z), (100, 95, 105), "SmoothPlastic", True, "Ball"))


def antorcha(nombre, x, suelo_y, z):
    PARTES.append(("Decoracion", f"AntorchaPoste{nombre}", "Part", (1, 5, 1),
                   (x, suelo_y + 2.5, z), (90, 60, 40), "Wood", True, None))
    PARTES.append(("Decoracion", f"AntorchaLlama{nombre}", "Part", (1.6, 1.6, 1.6),
                   (x, suelo_y + 5.6, z), (255, 170, 60), "Neon", False, "Ball"))


def cristal_decor(nombre, x, y, z, color):
    PARTES.append(("Decoracion", f"CristalDecor{nombre}", "Part", (2.2, 3.4, 2.2),
                   (x, y, z), color, "Neon", False, "Ball"))


def arbusto(nombre, x, suelo_y, z, color=(46, 180, 100)):
    PARTES.append(("Decoracion", f"Arbusto{nombre}", "Part", (3.4, 2.6, 3.4),
                   (x, suelo_y + 1.2, z), color, "SmoothPlastic", True, "Ball"))


# Base: antorchas del altar, cristales decorativos y arbustos.
antorcha("Altar1", -7, 1, -14)
antorcha("Altar2", 7, 1, -14)
cristal_decor("Base1", -15, 2.6, -4, (72, 219, 251))
cristal_decor("Base2", 15, 2.6, -4, (155, 89, 245))
arbusto("Base1", -15, 1, 14)
arbusto("Base2", 15, 1, 14)
# Playa: mas palmeras, rocas y arbustos.
palmera("2", 72, -11)
palmera("3", 52, -12)
roca("Playa1", 74, 2.5, 10, 4)
arbusto("Playa1", 58, 1, 12, (90, 200, 120))
antorcha("Playa1", 50, 1, -4)
antorcha("Playa2", 76, 1, 4)
# Bosque: mas arboles y cristales verdes.
arbol("3", 112, 12, 3, 0.9)
arbol("4", 138, -12, 3, 1.1)
arbol("5", 125, 14, 3, 0.8)
cristal_decor("Bosque1", 110, 4.6, -6, (46, 230, 130))
cristal_decor("Bosque2", 140, 4.6, 6, (46, 230, 130))
arbusto("Bosque1", 118, 3, -13)
antorcha("Bosque1", 110, 3, 4)
antorcha("Bosque2", 140, 3, -4)
# Volcan: rocas, cristales naranjas y antorchas.
roca("3", 176, 7.5, -13, 4)
roca("4", 202, 7.5, 13, 4)
cristal_decor("Volcan1", 174, 6.6, 6, (255, 170, 0))
cristal_decor("Volcan2", 204, 6.6, -6, (255, 120, 40))
antorcha("Volcan1", 174, 5, -4)
antorcha("Volcan2", 204, 5, 4)
# Postes de los puentes (guia visual, sin bloquear el paso central).
for i, (x, y) in enumerate([(24, 1), (42, 1), (84, 2), (102, 2), (148, 4), (166, 4)], 1):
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


HUD_LUA = '''-- Isla Prisma v0.2: HUD del jugador (LocalScript en StarterGui).
-- Solo muestra datos: monedas y entregas de leaderstats, y atributos que
-- pone el servidor (carga, capacidad, costos, objetivo). No decide nada.

local Players = game:GetService("Players")
local jugador = Players.LocalPlayer
local guiJugador = jugador:WaitForChild("PlayerGui")
if guiJugador:FindFirstChild("HudIslaPrisma") then return end

local gui = Instance.new("ScreenGui")
gui.Name = "HudIslaPrisma"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = guiJugador

local function etiqueta(nombre, posicion, tamano, texto, fondo)
	local marco = Instance.new("TextLabel")
	marco.Name = nombre
	marco.Position = posicion
	marco.Size = tamano
	marco.BackgroundColor3 = fondo
	marco.BackgroundTransparency = 0.25
	marco.TextColor3 = Color3.fromRGB(255, 255, 255)
	marco.Font = Enum.Font.GothamBold
	marco.TextScaled = true
	marco.Text = texto
	local esquina = Instance.new("UICorner")
	esquina.CornerRadius = UDim.new(0, 12)
	esquina.Parent = marco
	local limite = Instance.new("UITextSizeConstraint")
	limite.MaxTextSize = 26
	limite.MinTextSize = 13
	limite.Parent = marco
	marco.Parent = gui
	return marco
end

local monedas = etiqueta("Monedas", UDim2.new(0, 12, 0, 12), UDim2.new(0.3, -16, 0, 52),
	"Monedas: 0", Color3.fromRGB(120, 80, 0))
local carga = etiqueta("Carga", UDim2.new(0, 12, 0, 72), UDim2.new(0.3, -16, 0, 52),
	"Cristales: 0/1", Color3.fromRGB(20, 90, 120))
local mejoras = etiqueta("Mejoras", UDim2.new(0.62, 0, 0, 12), UDim2.new(0.36, -12, 0, 76),
	"Velocidad: -", Color3.fromRGB(70, 40, 120))
local objetivo = etiqueta("Objetivo", UDim2.new(0.05, 0, 1, -76), UDim2.new(0.9, 0, 0, 58),
	"Objetivo: recoge un cristal", Color3.fromRGB(20, 20, 40))

local stats = jugador:WaitForChild("leaderstats")
local function actualizar()
	monedas.Text = "Monedas: " .. stats.Monedas.Value
	local cantidad = jugador:GetAttribute("CargaCantidad") or 0
	local capacidad = jugador:GetAttribute("Capacidad") or 1
	local valor = jugador:GetAttribute("CargaValor") or 0
	if cantidad > 0 then
		carga.Text = "Cristales: " .. cantidad .. "/" .. capacidad .. " (+" .. valor .. ")"
	else
		carga.Text = "Cristales: 0/" .. capacidad
	end
	local costoVel = jugador:GetAttribute("CostoVelocidad") or 0
	local costoMoc = jugador:GetAttribute("CostoMochila") or 0
	local textoVel = costoVel > 0 and ("Velocidad: " .. costoVel) or "Velocidad: MAX"
	local textoMoc = costoMoc > 0 and ("Mochila: " .. costoMoc) or "Mochila: MAX"
	mejoras.Text = textoVel .. "  |  " .. textoMoc
	objetivo.Text = jugador:GetAttribute("Objetivo") or "Objetivo: recoge un cristal"
end

stats.Monedas.Changed:Connect(actualizar)
for _, atributo in ipairs({ "CargaCantidad", "CargaValor", "Capacidad",
	"CostoVelocidad", "CostoMochila", "Objetivo" }) do
	jugador:GetAttributeChangedSignal(atributo):Connect(actualizar)
end
actualizar()
'''

SERVIDOR_LUA = '''-- Isla Prisma: Rescate de Cristales v0.2 (detalle sobre el prototipo)
-- Pon este codigo en un Script dentro de ServerScriptService y pulsa Play.
-- Si el mapa ya existe (archivo .rbxlx), no lo duplica: solo activa el juego.
-- Mecanica: recoge cristales (mochila 1->2->3), cargalos (pesan), entregalos
-- en el altar, esquiva centinelas, compra velocidad y mochila. Cristales
-- raros x5 ocasionales. Progreso guardado con DataStore seguro.
-- Todo lo valida el servidor: valores, costos, distancias y tiempos.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local DataStoreService = game:GetService("DataStoreService")

local PARTES = {
__TABLA__
}

local HUD_FUENTE = [==[
__HUD__
]==]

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
local COSTOS_MOCHILA = { [2] = 250, [3] = 600 }
local CAPACIDAD_MAXIMA = 3
local PROBABILIDAD_RARO = 0.12
local MULTIPLICADOR_RARO = 5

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

Lighting.ClockTime = 15.5
Lighting.Brightness = 2.5
Lighting.Ambient = Color3.fromRGB(90, 95, 120)
Lighting.OutdoorAmbient = Color3.fromRGB(140, 150, 175)
Lighting.FogColor = Color3.fromRGB(170, 200, 230)
Lighting.FogStart = 220
Lighting.FogEnd = 520

local function letrero(parte, texto, alto)
	if not parte then return end
	local gui = parte:FindFirstChild("Letrero")
	if not gui then
		gui = Instance.new("BillboardGui")
		gui.Name = "Letrero"
		gui.Size = UDim2.new(0, 260, 0, 56)
		gui.StudsOffset = Vector3.new(0, alto or 4, 0)
		gui.AlwaysOnTop = true
		local etiqueta = Instance.new("TextLabel")
		etiqueta.Size = UDim2.new(1, 0, 1, 0)
		etiqueta.BackgroundTransparency = 0.35
		etiqueta.BackgroundColor3 = Color3.fromRGB(20, 20, 40)
		etiqueta.TextColor3 = Color3.fromRGB(255, 255, 255)
		etiqueta.TextScaled = true
		etiqueta.Font = Enum.Font.GothamBold
		etiqueta.Parent = gui
		gui.Parent = parte
	end
	gui.TextLabel.Text = texto
end

letrero(raiz:WaitForChild("Altar"):WaitForChild("ZonaAltar"), "1. ENTREGA CRISTALES AQUI")
letrero(raiz:WaitForChild("Tienda"):WaitForChild("PadVelocidad"), "VELOCIDAD +2 (desde 50)")
letrero(raiz:WaitForChild("Tienda"):WaitForChild("PadMochila"), "MOCHILA +1 (desde 250)")
letrero(raiz:WaitForChild("Plataformas"):WaitForChild("Playa"), "PLAYA: cristal = 10")
letrero(raiz:WaitForChild("Plataformas"):WaitForChild("Bosque"), "BOSQUE: 30 - CUIDADO, CENTINELA")
letrero(raiz:WaitForChild("Plataformas"):WaitForChild("Volcan"), "VOLCAN: 80 - PELIGRO, LAVA")
letrero(raiz:WaitForChild("Plataformas"):WaitForChild("Spawn"),
	"TUTORIAL: cruza el puente, recoge un cristal y traelo al altar", 7)

for _, parte in ipairs(raiz:WaitForChild("Decoracion"):GetChildren()) do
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
end

local plantillaHud = StarterGui:FindFirstChild("HudCliente")
if not plantillaHud then
	plantillaHud = Instance.new("LocalScript")
	plantillaHud.Name = "HudCliente"
	plantillaHud.Source = HUD_FUENTE
	plantillaHud.Parent = StarterGui
end

local almacen = nil
if game.PlaceId ~= 0 then
	local ok, resultado = pcall(function()
		return DataStoreService:GetDataStore("IslaPrismaV1")
	end)
	if ok then
		almacen = resultado
	else
		warn("Isla Prisma: DataStore no disponible, la sesion sigue sin guardado")
	end
else
	warn("Isla Prisma: lugar sin publicar, guardado desactivado en esta sesion")
end

local function conReintentos(accion, descripcion)
	for intento = 1, 3 do
		local ok, resultado = pcall(accion)
		if ok then
			return true, resultado
		end
		warn("Isla Prisma: " .. descripcion .. " fallo (intento " .. intento .. ")")
		if intento < 3 then
			task.wait(2 ^ intento)
		end
	end
	return false, nil
end

local datosJugador = {}

local function costoVelocidad(datos)
	if datos.nivelVelocidad >= NIVEL_MAXIMO then return 0 end
	return COSTO_BASE * (datos.nivelVelocidad + 1)
end

local function costoMochila(datos)
	if datos.capacidad >= CAPACIDAD_MAXIMA then return 0 end
	return COSTOS_MOCHILA[datos.capacidad + 1] or 0
end

local function pesoTotal(datos)
	local peso = 0
	for _, entrada in ipairs(datos.carga) do
		peso += entrada.peso
	end
	return peso
end

local function valorTotal(datos)
	local valor = 0
	for _, entrada in ipairs(datos.carga) do
		valor += entrada.valor
	end
	return valor
end

local function actualizarHud(jugador)
	local datos = datosJugador[jugador]
	if not datos then return end
	jugador:SetAttribute("CargaCantidad", #datos.carga)
	jugador:SetAttribute("CargaValor", valorTotal(datos))
	jugador:SetAttribute("Capacidad", datos.capacidad)
	jugador:SetAttribute("CostoVelocidad", costoVelocidad(datos))
	jugador:SetAttribute("CostoMochila", costoMochila(datos))
	jugador:SetAttribute("Objetivo", datos.objetivo)
end

local function aplicarVelocidad(jugador)
	local datos = datosJugador[jugador]
	local personaje = jugador.Character
	local humanoide = personaje and personaje:FindFirstChildOfClass("Humanoid")
	if datos and humanoide then
		humanoide.WalkSpeed = math.max(6,
			VELOCIDAD_BASE + datos.nivelVelocidad * 2 - pesoTotal(datos) * 2)
	end
end

local hogarCristal = {}
local colorCristal = {}
local tamanoCristal = {}
local function devolverCristal(cristal)
	local soldadura = cristal:FindFirstChild("SoldaduraCarga")
	if soldadura then soldadura:Destroy() end
	cristal.Anchored = true
	cristal.CanTouch = false
	cristal.Transparency = 1
	local letreroRaro = cristal:FindFirstChild("Letrero")
	if letreroRaro then letreroRaro.Enabled = false end
	task.delay(6, function()
		if cristal.Parent then
			cristal.CFrame = hogarCristal[cristal]
			local raro = math.random() < PROBABILIDAD_RARO
			cristal:SetAttribute("Raro", raro)
			if raro then
				cristal.Color = Color3.fromRGB(255, 215, 0)
				cristal.Size = Vector3.new(3.6, 3.6, 3.6)
				letrero(cristal, "CRISTAL RARO x5", 3.4)
				cristal.Letrero.Enabled = true
			else
				cristal.Color = colorCristal[cristal]
				cristal.Size = tamanoCristal[cristal]
			end
			cristal.Transparency = 0
			cristal.CanTouch = true
			cristal:SetAttribute("Tomado", false)
		end
	end)
end

local function quitarCarga(jugador)
	local datos = datosJugador[jugador]
	if not datos or #datos.carga == 0 then return end
	for _, entrada in ipairs(datos.carga) do
		devolverCristal(entrada.cristal)
	end
	datos.carga = {}
	aplicarVelocidad(jugador)
	actualizarHud(jugador)
end

local function jugadorDe(hit)
	local personaje = hit and hit.Parent
	if not personaje then return nil end
	if not personaje:FindFirstChildOfClass("Humanoid") then return nil end
	return Players:GetPlayerFromCharacter(personaje)
end

local function guardarJugador(jugador)
	local datos = datosJugador[jugador]
	local stats = jugador:FindFirstChild("leaderstats")
	if not almacen or not datos or not stats or not datos.cargado then return end
	local registro = {
		monedas = stats.Monedas.Value,
		entregas = stats.Entregas.Value,
		nivelVelocidad = datos.nivelVelocidad,
		capacidad = datos.capacidad,
	}
	conReintentos(function()
		almacen:SetAsync("jugador_" .. jugador.UserId, registro)
	end, "guardar a " .. jugador.Name)
end

local function prepararJugador(jugador)
	if datosJugador[jugador] then return end
	local datos = {
		nivelVelocidad = 0, capacidad = 1, carga = {}, ultimoPad = 0,
		cargado = false,
		objetivo = "Objetivo: cruza el puente y recoge un cristal de la Playa",
	}
	datosJugador[jugador] = datos
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	for _, nombre in ipairs({ "Monedas", "Entregas", "Velocidad" }) do
		local valor = Instance.new("IntValue")
		valor.Name = nombre
		valor.Parent = stats
	end
	stats.Parent = jugador
	if almacen then
		local ok, registro = conReintentos(function()
			return almacen:GetAsync("jugador_" .. jugador.UserId)
		end, "cargar a " .. jugador.Name)
		if ok and type(registro) == "table" then
			stats.Monedas.Value = math.max(0, tonumber(registro.monedas) or 0)
			stats.Entregas.Value = math.max(0, tonumber(registro.entregas) or 0)
			datos.nivelVelocidad = math.clamp(tonumber(registro.nivelVelocidad) or 0, 0, NIVEL_MAXIMO)
			datos.capacidad = math.clamp(tonumber(registro.capacidad) or 1, 1, CAPACIDAD_MAXIMA)
			stats.Velocidad.Value = datos.nivelVelocidad
			if datos.nivelVelocidad > 0 or stats.Entregas.Value > 0 then
				datos.objetivo = "Objetivo: sigue rescatando cristales, prueba el Bosque y el Volcan"
			end
		end
		datos.cargado = ok
	else
		datos.cargado = false
	end
	actualizarHud(jugador)
	task.delay(1, function()
		local guiJugador = jugador:FindFirstChild("PlayerGui")
		if guiJugador and not guiJugador:FindFirstChild("HudCliente")
			and not guiJugador:FindFirstChild("HudIslaPrisma") then
			plantillaHud:Clone().Parent = guiJugador
		end
	end)
	jugador.CharacterAdded:Connect(function(personaje)
		task.wait(0.2)
		aplicarVelocidad(jugador)
		local humanoide = personaje:WaitForChild("Humanoid")
		humanoide.Died:Connect(function()
			quitarCarga(jugador)
		end)
	end)
	if jugador.Character then
		aplicarVelocidad(jugador)
	end
end

Players.PlayerAdded:Connect(prepararJugador)
for _, jugador in ipairs(Players:GetPlayers()) do
	task.spawn(prepararJugador, jugador)
end
Players.PlayerRemoving:Connect(function(jugador)
	guardarJugador(jugador)
	quitarCarga(jugador)
	datosJugador[jugador] = nil
end)
game:BindToClose(function()
	for _, jugador in ipairs(Players:GetPlayers()) do
		guardarJugador(jugador)
	end
end)
task.spawn(function()
	while true do
		task.wait(120)
		for _, jugador in ipairs(Players:GetPlayers()) do
			guardarJugador(jugador)
		end
	end
end)

for _, cristal in ipairs(raiz:WaitForChild("Cristales"):GetChildren()) do
	if cristal:IsA("BasePart") then
		hogarCristal[cristal] = cristal.CFrame
		colorCristal[cristal] = cristal.Color
		tamanoCristal[cristal] = cristal.Size
		cristal:SetAttribute("Tomado", false)
		cristal:SetAttribute("Raro", false)
		local zona = string.match(cristal.Name, "^Cristal(%a+)")
		cristal.Touched:Connect(function(hit)
			if cristal:GetAttribute("Tomado") then return end
			local jugador = jugadorDe(hit)
			if not jugador then return end
			local datos = datosJugador[jugador]
			if not datos or #datos.carga >= datos.capacidad then return end
			local personaje = jugador.Character
			local raizPersonaje = personaje and personaje:FindFirstChild("HumanoidRootPart")
			if not raizPersonaje then return end
			if (raizPersonaje.Position - cristal.Position).Magnitude > 12 then return end
			cristal:SetAttribute("Tomado", true)
			local raro = cristal:GetAttribute("Raro") == true
			local valor = ZONAS[zona].valor * (raro and MULTIPLICADOR_RARO or 1)
			table.insert(datos.carga, {
				cristal = cristal, zona = zona, valor = valor, peso = ZONAS[zona].peso,
			})
			cristal.Anchored = false
			cristal.CanCollide = false
			cristal.CanTouch = false
			cristal.CFrame = raizPersonaje.CFrame * CFrame.new(0, 3.4 + #datos.carga * 1.9, 0)
			local soldadura = Instance.new("WeldConstraint")
			soldadura.Name = "SoldaduraCarga"
			soldadura.Part0 = raizPersonaje
			soldadura.Part1 = cristal
			soldadura.Parent = cristal
			if datos.objetivo:find("recoge un cristal") then
				datos.objetivo = "Objetivo: lleva el cristal al altar de la isla base"
			end
			aplicarVelocidad(jugador)
			actualizarHud(jugador)
			print(jugador.Name .. " carga un cristal de " .. zona .. " por " .. valor)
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
	if not datos or #datos.carga == 0 then return end
	local valor = valorTotal(datos)
	local cantidad = #datos.carga
	quitarCarga(jugador)
	local stats = jugador:FindFirstChild("leaderstats")
	if stats then
		stats.Monedas.Value += valor
		stats.Entregas.Value += cantidad
	end
	if datos.objetivo:find("altar") then
		datos.objetivo = "Objetivo: con 50 monedas pisa el pad naranja de VELOCIDAD"
	end
	actualizarHud(jugador)
	print(jugador.Name .. " entrego " .. cantidad .. " cristal(es) por " .. valor .. " monedas")
end)

local function conectarPad(nombre, comprar)
	raiz:WaitForChild("Tienda"):WaitForChild(nombre).Touched:Connect(function(hit)
		local jugador = jugadorDe(hit)
		if not jugador then return end
		local datos = datosJugador[jugador]
		if not datos then return end
		local ahora = os.clock()
		if ahora - datos.ultimoPad < 1 then return end
		datos.ultimoPad = ahora
		comprar(jugador, datos)
		actualizarHud(jugador)
	end)
end

conectarPad("PadVelocidad", function(jugador, datos)
	local costo = costoVelocidad(datos)
	if costo == 0 then return end
	local stats = jugador:FindFirstChild("leaderstats")
	if not stats or stats.Monedas.Value < costo then
		print(jugador.Name .. " necesita " .. costo .. " monedas para velocidad")
		return
	end
	stats.Monedas.Value -= costo
	datos.nivelVelocidad += 1
	stats.Velocidad.Value = datos.nivelVelocidad
	if datos.objetivo:find("VELOCIDAD") then
		datos.objetivo = "Objetivo: prueba el Bosque (30) y ahorra para la MOCHILA (250)"
	end
	aplicarVelocidad(jugador)
	print(jugador.Name .. " compro velocidad nivel " .. datos.nivelVelocidad)
end)

conectarPad("PadMochila", function(jugador, datos)
	local costo = costoMochila(datos)
	if costo == 0 then return end
	local stats = jugador:FindFirstChild("leaderstats")
	if not stats or stats.Monedas.Value < costo then
		print(jugador.Name .. " necesita " .. costo .. " monedas para la mochila")
		return
	end
	stats.Monedas.Value -= costo
	datos.capacidad += 1
	print(jugador.Name .. " compro mochila capacidad " .. datos.capacidad)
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
		if not centinela:FindFirstChild("LuzCentinela") then
			local luz = Instance.new("PointLight")
			luz.Name = "LuzCentinela"
			luz.Color = Color3.fromRGB(255, 60, 60)
			luz.Brightness = 1.5
			luz.Range = 12
			luz.Parent = centinela
		end
		task.spawn(function()
			while centinela.Parent do
				local paso = task.wait(0.15)
				local objetivo = nil
				local mejorDistancia = config.radio
				for jugador, datos in pairs(datosJugador) do
					local llevaDeZona = false
					for _, entrada in ipairs(datos.carga) do
						if entrada.zona == config.zona then
							llevaDeZona = true
							break
						end
					end
					if llevaDeZona and jugador.Character then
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
				local delta = Vector3.new(destino.X - centinela.Position.X, 0,
					destino.Z - centinela.Position.Z)
				if delta.Magnitude > 1 then
					local avance = math.min(delta.Magnitude, config.velocidad * paso)
					centinela.Position += delta.Unit * avance
				end
				if objetivo then
					local raizPersonaje = objetivo.Character.HumanoidRootPart
					if (raizPersonaje.Position - centinela.Position).Magnitude < 5 then
						print("El centinela de " .. config.zona .. " atrapo a " .. objetivo.Name)
						quitarCarga(objetivo)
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

print("Isla Prisma v0.2 listo: recoge cristales y entregalos en el altar")
'''


def generar_rbxlx(servidor_lua, hud_lua):
    proto.contador[0] = 0
    por_carpeta, sueltas = {}, []
    for datos in PARTES:
        if datos[0]:
            por_carpeta.setdefault(datos[0], []).append(datos)
        else:
            sueltas.append(datos)
    hijos_raiz = []
    for nombre_carpeta in ("Plataformas", "Altar", "Tienda", "Cristales", "Centinelas", "Decoracion"):
        hijos = "\n".join(proto.item_parte(d, 7) for d in por_carpeta[nombre_carpeta])
        hijos_raiz.append(proto.carpeta_xml(nombre_carpeta, hijos, 6))
    hijos_raiz += [proto.item_parte(d, 6) for d in sueltas]
    raiz = proto.carpeta_xml("IslaPrisma", "\n".join(hijos_raiz), 5)
    ref = proto.ref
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
   <float name="Brightness">2.5</float>
   <float name="ClockTime">15.5</float>
   <Color3 name="Ambient"><R>0.352941</R><G>0.372549</G><B>0.470588</B></Color3>
   <Color3 name="OutdoorAmbient"><R>0.54902</R><G>0.588235</G><B>0.686275</B></Color3>
   <Color3 name="FogColor"><R>0.666667</R><G>0.784314</G><B>0.901961</B></Color3>
   <float name="FogStart">220</float>
   <float name="FogEnd">520</float>
  </Properties>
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
    <ProtectedString name="Source"><![CDATA[{hud_lua}]]></ProtectedString>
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
    <ProtectedString name="Source"><![CDATA[{servidor_lua}]]></ProtectedString>
    <bool name="Disabled">false</bool>
   </Properties>
  </Item>
 </Item>
</roblox>
'''


def main():
    servidor = SERVIDOR_LUA.replace("__TABLA__", tabla_lua()).replace("__HUD__", HUD_LUA)
    assert "]]>" not in servidor and "]]>" not in HUD_LUA
    assert "]==]" not in HUD_LUA
    (SALIDA / f"{NOMBRE}.lua").write_text(servidor, encoding="utf-8")
    (SALIDA / f"{NOMBRE}.rbxlx").write_text(generar_rbxlx(servidor, HUD_LUA), encoding="utf-8")
    (PROYECTO / "src/ServerScriptService/IslaPrismaServidor.server.lua").write_text(
        servidor, encoding="utf-8")
    (PROYECTO / "src/StarterGui/HudCliente.client.lua").write_text(HUD_LUA, encoding="utf-8")
    print(f"partes={len(PARTES)} servidor={len(servidor)} bytes hud={len(HUD_LUA)} bytes")


if __name__ == "__main__":
    main()
