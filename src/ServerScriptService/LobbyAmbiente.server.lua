-- Isla Prisma Lobby v2: vida ambiental propia.
-- Gira el Cristal Madre, orbita sus fragmentos y respira su luz.
local RunService = game:GetService("RunService")

local lobby = workspace:WaitForChild("IslaPrisma")
	:WaitForChild("DetalleV07")
	:WaitForChild("LobbyTemploDelAlba")
local cristal = lobby:WaitForChild("CristalMadreV2")
local luz = cristal:FindFirstChildOfClass("PointLight")
local fragmentos = {}
for _, hijo in lobby:GetChildren() do
	if hijo.Name == "FragmentoMadreV2" then
		table.insert(fragmentos, hijo)
	end
end

local centro = cristal.Position
local tiempo = 0
RunService.Heartbeat:Connect(function(dt)
	tiempo += dt
	cristal.CFrame = CFrame.new(centro + Vector3.new(0, math.sin(tiempo * 0.9) * 0.8, 0))
		* CFrame.Angles(0, tiempo * 0.45, 0)
	if luz then
		luz.Brightness = 2.3 + math.sin(tiempo * 1.7) * 0.45
	end
	for i, fragmento in fragmentos do
		local ang = tiempo * 0.55 + (i - 1) * (math.pi * 2 / math.max(1, #fragmentos))
		local pos = centro + Vector3.new(math.cos(ang) * 13, math.sin(tiempo * 1.3 + i) * 1.6, math.sin(ang) * 13)
		fragmento.CFrame = CFrame.new(pos) * CFrame.Angles(tiempo * 0.8 + i, ang, 0)
	end
end)
