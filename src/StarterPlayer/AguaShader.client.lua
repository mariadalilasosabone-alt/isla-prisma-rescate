-- Isla Prisma Lobby v3: agua tipo shader, animada en el cliente.
-- Olas por senos en capas sobre baldosas de superficie, espuma de orilla
-- que avanza y retrocede, y causticas que brillan sobre la arena.
-- Sin costo de red: cada cliente anima su copia; servidor no interviene.
local RunService = game:GetService("RunService")

local lobby = workspace:WaitForChild("IslaPrisma")
	:WaitForChild("DetalleV07")
	:WaitForChild("LobbyTemploDelAlba")

local olas = {}
local espumas = {}
local causticas = {}
for _, hijo in lobby:GetChildren() do
	if hijo:IsA("BasePart") then
		if hijo.Name == "AguaOla" then
			table.insert(olas, { parte = hijo, base = hijo.CFrame })
		elseif hijo.Name == "EspumaOla" then
			local pos = hijo.Position
			table.insert(espumas, {
				parte = hijo,
				ang = math.atan2(pos.Z, pos.X),
				radio = math.sqrt(pos.X * pos.X + pos.Z * pos.Z),
				y = pos.Y,
				giro = hijo.CFrame - hijo.CFrame.Position,
			})
		elseif hijo.Name == "Caustica" then
			table.insert(causticas, {
				parte = hijo,
				base = hijo.CFrame,
				tamano = hijo.Size,
				fase = (hijo.Position.X * 0.37 + hijo.Position.Z * 0.53) % (math.pi * 2),
			})
		end
	end
end

local tiempo = 0
local cuadro = 0
RunService.RenderStepped:Connect(function(dt)
	tiempo += dt
	cuadro += 1
	-- olas cada cuadro (suave), espuma y causticas cada dos (ahorro)
	for _, ola in olas do
		local p = ola.base.Position
		local h = math.sin(p.X * 0.045 + tiempo * 1.6) * 0.34
			+ math.sin(p.Z * 0.062 - tiempo * 1.15) * 0.27
			+ math.sin((p.X + p.Z) * 0.024 + tiempo * 0.7) * 0.42
		local inclinacionX = math.cos(p.Z * 0.062 - tiempo * 1.15) * 0.045
		local inclinacionZ = math.cos(p.X * 0.045 + tiempo * 1.6) * 0.05
		ola.parte.CFrame = CFrame.new(p.X, p.Y + h, p.Z)
			* CFrame.Angles(inclinacionX, 0, inclinacionZ)
	end
	if cuadro % 2 ~= 0 then
		return
	end
	for _, espuma in espumas do
		local avance = math.sin(tiempo * 0.85 + espuma.ang * 3) * 3.6
		local r = espuma.radio + avance
		espuma.parte.CFrame = CFrame.new(
			math.cos(espuma.ang) * r,
			espuma.y + math.sin(tiempo * 1.7 + espuma.ang * 5) * 0.22,
			math.sin(espuma.ang) * r
		) * espuma.giro
		espuma.parte.Transparency = 0.32 + 0.3 * (0.5 + 0.5 * math.sin(tiempo * 0.85 + espuma.ang * 3))
	end
	for _, caustica in causticas do
		local brillo = 0.5 + 0.5 * math.sin(tiempo * 2.3 + caustica.fase)
		caustica.parte.Transparency = 0.82 - brillo * 0.38
		local escala = 0.85 + brillo * 0.35
		caustica.parte.Size = Vector3.new(
			caustica.tamano.X * escala,
			caustica.tamano.Y,
			caustica.tamano.Z * escala
		)
	end
end)
