-- Isla Prisma: Rescate de Cristales (PROTOTIPO de la mecanica principal)
-- Pon este codigo en un Script dentro de ServerScriptService y pulsa Play.
-- Si el mapa ya existe (archivo .rbxlx), no lo duplica: solo activa el juego.
-- Mecanica: recoge un cristal, cargalo (pesado = mas lento), entregalo en el
-- altar por monedas, esquiva al centinela de cada zona y compra velocidad.
-- Todo lo valida el servidor: valores, costos, distancias y tiempos.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local PARTES = {
	{ carpeta = "Plataformas", nombre = "Base", clase = "Part", tamano = {36, 2, 36}, posicion = {0, 0, 0}, color = {106, 204, 140}, material = "SmoothPlastic", colision = true, forma = nil },
	{ carpeta = "Plataformas", nombre = "Spawn", clase = "SpawnLocation", tamano = {8, 1, 8}, posicion = {0, 1.5, 11}, color = {240, 240, 240}, material = "SmoothPlastic", colision = true, forma = nil },
	{ carpeta = "Altar", nombre = "AltarBase", clase = "Part", tamano = {10, 2, 10}, posicion = {0, 2, -10}, color = {95, 39, 205}, material = "SmoothPlastic", colision = true, forma = nil },
	{ carpeta = "Altar", nombre = "ZonaAltar", clase = "Part", tamano = {10, 1, 10}, posicion = {0, 3.5, -10}, color = {72, 219, 251}, material = "Neon", colision = false, forma = nil },
	{ carpeta = "Altar", nombre = "CristalAltar", clase = "Part", tamano = {4, 4, 4}, posicion = {0, 7, -10}, color = {72, 219, 251}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Tienda", nombre = "PadVelocidad", clase = "Part", tamano = {8, 1, 8}, posicion = {12, 1.5, 9}, color = {255, 159, 67}, material = "Neon", colision = true, forma = nil },
	{ carpeta = "", nombre = "Oceano", clase = "Part", tamano = {300, 2, 130}, posicion = {95, -6, 0}, color = {41, 128, 185}, material = "SmoothPlastic", colision = false, forma = nil },
	{ carpeta = "Plataformas", nombre = "Puente1", clase = "Part", tamano = {30, 2, 10}, posicion = {33, 0, 0}, color = {190, 150, 100}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Plataformas", nombre = "Playa", clase = "Part", tamano = {30, 2, 30}, posicion = {63, 0, 0}, color = {245, 222, 160}, material = "SmoothPlastic", colision = true, forma = nil },
	{ carpeta = "Plataformas", nombre = "Puente2", clase = "Part", tamano = {30, 2, 10}, posicion = {93, 1, 0}, color = {190, 150, 100}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Plataformas", nombre = "Bosque", clase = "Part", tamano = {34, 2, 34}, posicion = {125, 2, 0}, color = {46, 140, 80}, material = "SmoothPlastic", colision = true, forma = nil },
	{ carpeta = "Plataformas", nombre = "Puente3", clase = "Part", tamano = {30, 2, 10}, posicion = {157, 3, 0}, color = {120, 110, 110}, material = "SmoothPlastic", colision = true, forma = nil },
	{ carpeta = "Plataformas", nombre = "Volcan", clase = "Part", tamano = {34, 2, 34}, posicion = {189, 4, 0}, color = {70, 64, 70}, material = "SmoothPlastic", colision = true, forma = nil },
	{ carpeta = "", nombre = "Lava1", clase = "Part", tamano = {10, 1, 10}, posicion = {182, 5.5, -9}, color = {255, 60, 40}, material = "Neon", colision = true, forma = nil },
	{ carpeta = "", nombre = "Lava2", clase = "Part", tamano = {10, 1, 10}, posicion = {196, 5.5, 9}, color = {255, 60, 40}, material = "Neon", colision = true, forma = nil },
	{ carpeta = "Centinelas", nombre = "CentinelaBosque", clase = "Part", tamano = {4, 7, 4}, posicion = {125, 6.5, 0}, color = {200, 40, 60}, material = "Neon", colision = false, forma = nil },
	{ carpeta = "Centinelas", nombre = "CentinelaVolcan", clase = "Part", tamano = {4, 7, 4}, posicion = {189, 8.5, 0}, color = {255, 80, 30}, material = "Neon", colision = false, forma = nil },
	{ carpeta = "Cristales", nombre = "CristalPlaya1", clase = "Part", tamano = {2.6, 2.6, 2.6}, posicion = {55, 3, -8}, color = {72, 219, 251}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Cristales", nombre = "CristalPlaya2", clase = "Part", tamano = {2.6, 2.6, 2.6}, posicion = {63, 3, 0}, color = {72, 219, 251}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Cristales", nombre = "CristalPlaya3", clase = "Part", tamano = {2.6, 2.6, 2.6}, posicion = {71, 3, 8}, color = {72, 219, 251}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Cristales", nombre = "CristalBosque1", clase = "Part", tamano = {2.8, 2.8, 2.8}, posicion = {116, 5, -9}, color = {46, 230, 130}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Cristales", nombre = "CristalBosque2", clase = "Part", tamano = {2.8, 2.8, 2.8}, posicion = {125, 5, 0}, color = {46, 230, 130}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Cristales", nombre = "CristalBosque3", clase = "Part", tamano = {2.8, 2.8, 2.8}, posicion = {134, 5, 9}, color = {46, 230, 130}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Cristales", nombre = "CristalVolcan1", clase = "Part", tamano = {3, 3, 3}, posicion = {180, 7, -9}, color = {255, 170, 0}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Cristales", nombre = "CristalVolcan2", clase = "Part", tamano = {3, 3, 3}, posicion = {189, 7, 0}, color = {255, 170, 0}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Cristales", nombre = "CristalVolcan3", clase = "Part", tamano = {3, 3, 3}, posicion = {198, 7, 9}, color = {255, 170, 0}, material = "Neon", colision = false, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "Tronco1", clase = "Part", tamano = {2, 7, 2}, posicion = {114, 6.5, -12}, color = {121, 85, 50}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "Hojas1", clase = "Part", tamano = {7, 7, 7}, posicion = {114, 12, -12}, color = {39, 174, 96}, material = "SmoothPlastic", colision = true, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "Tronco2", clase = "Part", tamano = {2, 7, 2}, posicion = {136, 6.5, 12}, color = {121, 85, 50}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "Hojas2", clase = "Part", tamano = {7, 7, 7}, posicion = {136, 12, 12}, color = {39, 174, 96}, material = "SmoothPlastic", colision = true, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "Roca1", clase = "Part", tamano = {5, 5, 5}, posicion = {178, 7.5, 12}, color = {100, 95, 105}, material = "SmoothPlastic", colision = true, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "Roca2", clase = "Part", tamano = {5, 5, 5}, posicion = {200, 7.5, -12}, color = {100, 95, 105}, material = "SmoothPlastic", colision = true, forma = "Ball" },
	{ carpeta = "Decoracion", nombre = "PalmeraTronco", clase = "Part", tamano = {2, 8, 2}, posicion = {54, 5, 11}, color = {160, 120, 80}, material = "Wood", colision = true, forma = nil },
	{ carpeta = "Decoracion", nombre = "PalmeraHojas", clase = "Part", tamano = {8, 4, 8}, posicion = {54, 10, 11}, color = {60, 200, 110}, material = "SmoothPlastic", colision = true, forma = "Ball" },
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
