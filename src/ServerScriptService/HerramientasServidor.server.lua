-- Isla Prisma v0.7: cofres de herramientas y carteles, todo propio.
-- El servidor valida distancia, enfriamiento y duracion de cada efecto.
local Players = game:GetService("Players")
local mapa = workspace:WaitForChild("IslaPrisma")
local detalle = mapa:WaitForChild("DetalleV07")

local COFRE_ENFRIAMIENTO = 90
local ultimoUso = {} -- [player] = { [cofre] = os.clock() }

local function personaje(player)
	local c = player.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local root = c and c:FindFirstChild("HumanoidRootPart")
	if h and h.Health > 0 and root then
		return c, h, root
	end
	return nil
end

local function rotulo(parte, texto, altura, distancia)
	local gui = Instance.new("BillboardGui")
	gui.Name = "RotuloV07"
	gui.Size = UDim2.fromOffset(220, 44)
	gui.StudsOffsetWorldSpace = Vector3.new(0, altura, 0)
	gui.MaxDistance = distancia
	gui.AlwaysOnTop = true
	gui.Parent = parte
	local etiqueta = Instance.new("TextLabel")
	etiqueta.Size = UDim2.fromScale(1, 1)
	etiqueta.BackgroundColor3 = Color3.fromRGB(18, 24, 38)
	etiqueta.BackgroundTransparency = 0.25
	etiqueta.TextColor3 = Color3.fromRGB(255, 255, 255)
	etiqueta.Font = Enum.Font.GothamBold
	etiqueta.TextScaled = true
	etiqueta.Text = texto
	etiqueta.Parent = gui
	local borde = Instance.new("UICorner")
	borde.CornerRadius = UDim.new(0, 8)
	borde.Parent = etiqueta
end

local function luzTemporal(root, nombre, color, rango, segundos)
	local vieja = root:FindFirstChild(nombre)
	if vieja then
		vieja:Destroy()
	end
	local luz = Instance.new("PointLight")
	luz.Name = nombre
	luz.Color = color
	luz.Range = rango
	luz.Brightness = 2
	luz.Parent = root
	task.delay(segundos, function()
		if luz.Parent then
			luz:Destroy()
		end
	end)
end

local efectos = {}

function efectos.Linterna(player, _c, _h, root)
	luzTemporal(root, "LinternaV07", Color3.fromRGB(255, 236, 180), 34, 60)
end

function efectos.Luciernagas(player, _c, _h, root)
	luzTemporal(root, "LuciernagasV07", Color3.fromRGB(190, 255, 140), 22, 60)
	local viejo = root:FindFirstChild("LuciernagasFxV07")
	if viejo then
		viejo:Destroy()
	end
	local emisor = Instance.new("ParticleEmitter")
	emisor.Name = "LuciernagasFxV07"
	emisor.Color = ColorSequence.new(Color3.fromRGB(210, 255, 150))
	emisor.Size = NumberSequence.new(0.35)
	emisor.Rate = 6
	emisor.Lifetime = NumberRange.new(1.5, 2.5)
	emisor.Speed = NumberRange.new(2, 4)
	emisor.SpreadAngle = Vector2.new(180, 180)
	emisor.Parent = root
	task.delay(60, function()
		if emisor.Parent then
			emisor:Destroy()
		end
	end)
end

function efectos.Bobina(player, _c, h, _root)
	local extra = 8
	h.WalkSpeed += extra
	task.delay(20, function()
		if h.Parent then
			h.WalkSpeed = math.max(16, h.WalkSpeed - extra)
		end
	end)
end

function efectos.Capa(player, c, _h, _root)
	local guardado = {}
	for _, parte in c:GetDescendants() do
		if parte:IsA("BasePart") and parte.Name ~= "HumanoidRootPart" then
			guardado[parte] = parte.Transparency
			parte.Transparency = math.max(parte.Transparency, 0.75)
		end
	end
	task.delay(15, function()
		for parte, valor in guardado do
			if parte.Parent then
				parte.Transparency = valor
			end
		end
	end)
end

function efectos.Teletransporte(player, _c, _h, root)
	local destino = root.Position + root.CFrame.LookVector * 40 + Vector3.new(0, 6, 0)
	root.CFrame = CFrame.new(destino, destino + root.CFrame.LookVector)
end

local nombresBonitos = {
	Linterna = "🔦 Linterna (60 s)",
	Bobina = "🌀 Bobina de velocidad (20 s)",
	Capa = "🧥 Capa invisible (15 s)",
	Teletransporte = "✨ Teletransporte corto",
	Luciernagas = "🪲 Luciérnagas que iluminan (60 s)",
}

local carteles = {
	CartelV07_Bienvenida = "🏝️ Isla Prisma: rescata cristales y revive las islas",
	CartelV07_Tutorial1 = "1️⃣ Agarra un cristal brillante",
	CartelV07_Tutorial2 = "2️⃣ Cárgalo hasta el altar, ¡escapa del guardián!",
	CartelV07_Tutorial3 = "3️⃣ Gana monedas y mejora velocidad y mochila",
	CartelV07_Construccion = "🚧 Zona de construcción: aquí nacerán nuevas tiendas",
	CartelV07_Cofres = "🧰 Cofres de herramientas: tócalos para usarlas",
}

for _, parte in detalle:GetDescendants() do
	if parte:IsA("BasePart") then
		local textoCartel = carteles[parte.Name]
		if textoCartel then
			rotulo(parte, textoCartel, 7, 90)
		end
		local herramienta = parte.Name:match("^CofreV07_(%a+)_")
		if herramienta and efectos[herramienta] then
			rotulo(parte, nombresBonitos[herramienta], 4.5, 55)
			local colorOriginal = parte.Color
			parte.Touched:Connect(function(hit)
				local player = Players:GetPlayerFromCharacter(hit.Parent)
				if not player then
					return
				end
				local c, h, root = personaje(player)
				if not root or (root.Position - parte.Position).Magnitude > 14 then
					return
				end
				ultimoUso[player] = ultimoUso[player] or {}
				local ahora = os.clock()
				if (ultimoUso[player][parte] or 0) + COFRE_ENFRIAMIENTO > ahora then
					return
				end
				ultimoUso[player][parte] = ahora
				efectos[herramienta](player, c, h, root)
				parte.Color = Color3.fromRGB(255, 215, 90)
				task.delay(2, function()
					if parte.Parent then
						parte.Color = colorOriginal
					end
				end)
			end)
		end
	end
end

Players.PlayerRemoving:Connect(function(player)
	ultimoUso[player] = nil
end)
