-- ======================
-- TOGGLE DISTANCE ESP
-- ======================

if _G.DISTANCE_ESP then
	_G.DISTANCE_ESP = false
	print("Distance ESP: OFF")

	if _G._DISTANCE_TEXTS then
		for _, txt in pairs(_G._DISTANCE_TEXTS) do
			pcall(function()
				txt:Remove()
			end)
		end
	end

	_G._DISTANCE_TEXTS = {}
	return
end

_G.DISTANCE_ESP = true
print("Distance ESP: ON")

-- ======================
-- DISTANCE ESP (BAJO JUGADOR)
-- ======================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

_G._DISTANCE_TEXTS = _G._DISTANCE_TEXTS or {}
local distances = _G._DISTANCE_TEXTS
local gunDrops = {}

-- ======================
-- TRACK GUNDROP UNA VEZ
-- ======================

local function trackGun(obj)
	if obj.Name == "GunDrop" and obj:IsA("BasePart") then
		gunDrops[obj] = true
	end
end

Workspace.ChildAdded:Connect(trackGun)
Workspace.ChildRemoved:Connect(function(obj)
	if gunDrops[obj] then
		gunDrops[obj] = nil
	end
end)

for _, obj in ipairs(Workspace:GetChildren()) do
	trackGun(obj)
end

-- ======================
-- ROLE CHECKS
-- ======================

local function hasGun(player)
	local function check(container)
		if not container then return false end
		for _, t in ipairs(container:GetChildren()) do
			if t:IsA("Tool") and (t.Name == "Gun" or t.Name == "Pistol") then
				return true
			end
		end
	end
	return check(player.Character) or check(player:FindFirstChild("Backpack"))
end

local function hasKnife(player)
	local function check(container)
		if not container then return false end
		for _, t in ipairs(container:GetChildren()) do
			if t:IsA("Tool") and t.Name == "Knife" then
				return true
			end
		end
	end
	return check(player.Character) or check(player:FindFirstChild("Backpack"))
end

local function clearAll()
	for _, text in pairs(distances) do
		pcall(function()
			text:Remove()
		end)
	end
	_G._DISTANCE_TEXTS = {}
	distances = _G._DISTANCE_TEXTS
end

-- ======================
-- LOOP
-- ======================

RunService.RenderStepped:Connect(function()

	if not _G.DISTANCE_ESP then
		return
	end

	if not _G.InnocentESP and not _G.SheriffESP and not _G.MurderESP and not _G.GunESP then
		clearAll()
		return
	end

	if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
		return
	end

	local myRoot = LocalPlayer.Character.HumanoidRootPart

	-- Ocultar todos primero
	for _, txt in pairs(distances) do
		txt.Visible = false
	end

	-- ======================
	-- JUGADORES
	-- ======================
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then

			local root = plr.Character.HumanoidRootPart
			local pos, visible = Camera:WorldToViewportPoint(root.Position - Vector3.new(0,3,0))

			local color

			if _G.MurderESP and hasKnife(plr) then
				color = Color3.fromRGB(255,0,0)
			elseif _G.SheriffESP and hasGun(plr) then
				color = Color3.fromRGB(0,0,255)
			elseif _G.InnocentESP and not hasGun(plr) and not hasKnife(plr) then
				color = Color3.fromRGB(0,255,0)
			end

			if visible and color then
				local distance = math.floor((root.Position - myRoot.Position).Magnitude)

				if not distances[plr] then
					local txt = Drawing.new("Text")
					txt.Size = 16
					txt.Center = true
					txt.Outline = true
					distances[plr] = txt
				end

				local txt = distances[plr]
				txt.Text = distance .. " m"
				txt.Position = Vector2.new(pos.X, pos.Y)
				txt.Color = color
				txt.Visible = true
			end
		end
	end

	-- ======================
	-- GUNDROP
	-- ======================
	if _G.GunESP then
		for obj in pairs(gunDrops) do
			if obj and obj.Parent then

				local pos, visible = Camera:WorldToViewportPoint(obj.Position - Vector3.new(0,2,0))

				if visible then
					local distance = math.floor((obj.Position - myRoot.Position).Magnitude)

					if not distances[obj] then
						local txt = Drawing.new("Text")
						txt.Size = 16
						txt.Center = true
						txt.Outline = true
						distances[obj] = txt
					end

					local txt = distances[obj]
					txt.Text = distance .. " studs"
					txt.Position = Vector2.new(pos.X, pos.Y)
					txt.Color = Color3.fromRGB(255,255,0)
					txt.Visible = true
				end
			end
		end
	end
end)
