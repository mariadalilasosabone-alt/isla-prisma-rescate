-- Isla Prisma v0.3: HUD del jugador (LocalScript en StarterGui).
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
local ingreso = etiqueta("Ingreso", UDim2.new(0, 12, 0, 132), UDim2.new(0.3, -16, 0, 44),
	"Altar: +0/min", Color3.fromRGB(30, 110, 70))
local evento = etiqueta("Evento", UDim2.new(0.31, 0, 0, 12), UDim2.new(0.29, 0, 0, 52),
	"", Color3.fromRGB(150, 40, 130))
evento.Visible = false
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
	ingreso.Text = "Altar: +" .. (jugador:GetAttribute("IngresoPasivo") or 0) .. "/min"
	local textoEvento = jugador:GetAttribute("Evento") or ""
	evento.Text = textoEvento
	evento.Visible = textoEvento ~= ""
	objetivo.Text = jugador:GetAttribute("Objetivo") or "Objetivo: recoge un cristal"
end

stats.Monedas.Changed:Connect(actualizar)
for _, atributo in ipairs({ "CargaCantidad", "CargaValor", "Capacidad",
	"CostoVelocidad", "CostoMochila", "Objetivo", "IngresoPasivo", "Evento" }) do
	jugador:GetAttributeChangedSignal(atributo):Connect(actualizar)
end
actualizar()
