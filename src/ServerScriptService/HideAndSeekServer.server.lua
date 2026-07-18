local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CONFIG = {
	IntermissionTime = 15,
	HideTime = 20,
	SeekTime = 120,
	MinPlayers = 1, -- Change to 2 before publishing if desired.
	TagDistance = 10,
}

local rng = Random.new()
local roundActive = false
local seeker = nil
local activeHiders = {}
local touchConnections = {}

local statusEvent = ReplicatedStorage:FindFirstChild("HideAndSeekStatus") or Instance.new("RemoteEvent")
statusEvent.Name = "HideAndSeekStatus"
statusEvent.Parent = ReplicatedStorage

local roleEvent = ReplicatedStorage:FindFirstChild("HideAndSeekRole") or Instance.new("RemoteEvent")
roleEvent.Name = "HideAndSeekRole"
roleEvent.Parent = ReplicatedStorage

local function makePart(parent, name, position, size, color, material)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Position = position
	part.Size = size
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function buildWorld()
	if workspace:FindFirstChild("HideAndSeekWorld") then
		return workspace.HideAndSeekWorld
	end

	local world = Instance.new("Folder")
	world.Name = "HideAndSeekWorld"
	world.Parent = workspace

	makePart(world, "LobbyFloor", Vector3.new(0, 2, -125), Vector3.new(55, 2, 45), Color3.fromRGB(85, 170, 255), Enum.Material.SmoothPlastic)
	local lobbySpawn = makePart(world, "LobbySpawn", Vector3.new(0, 5, -125), Vector3.new(8, 1, 8), Color3.fromRGB(255, 255, 255), Enum.Material.Neon)
	lobbySpawn.Transparency = 0.35

	makePart(world, "ArenaFloor", Vector3.new(0, 0, 20), Vector3.new(180, 2, 180), Color3.fromRGB(90, 170, 90), Enum.Material.Grass)
	makePart(world, "NorthWall", Vector3.new(0, 14, -70), Vector3.new(182, 28, 2), Color3.fromRGB(70, 90, 110), Enum.Material.Slate)
	makePart(world, "SouthWall", Vector3.new(0, 14, 110), Vector3.new(182, 28, 2), Color3.fromRGB(70, 90, 110), Enum.Material.Slate)
	makePart(world, "WestWall", Vector3.new(-90, 14, 20), Vector3.new(2, 28, 182), Color3.fromRGB(70, 90, 110), Enum.Material.Slate)
	makePart(world, "EastWall", Vector3.new(90, 14, 20), Vector3.new(2, 28, 182), Color3.fromRGB(70, 90, 110), Enum.Material.Slate)

	local seekerSpawn = makePart(world, "SeekerSpawn", Vector3.new(0, 4, -52), Vector3.new(7, 1, 7), Color3.fromRGB(255, 90, 90), Enum.Material.Neon)
	seekerSpawn.Transparency = 0.25

	local hiderSpawns = Instance.new("Folder")
	hiderSpawns.Name = "HiderSpawns"
	hiderSpawns.Parent = world
	local spawnPositions = {
		Vector3.new(-70, 4, 85), Vector3.new(70, 4, 85), Vector3.new(-70, 4, -35),
		Vector3.new(70, 4, -35), Vector3.new(-10, 4, 85), Vector3.new(35, 4, 40),
		Vector3.new(-40, 4, 25), Vector3.new(10, 4, 5),
	}
	for index, position in ipairs(spawnPositions) do
		local spawn = makePart(hiderSpawns, "Spawn" .. index, position, Vector3.new(5, 1, 5), Color3.fromRGB(255, 220, 80), Enum.Material.Neon)
		spawn.Transparency = 0.5
		spawn.CanCollide = false
	end

	local obstacles = {
		{Vector3.new(-55, 8, -25), Vector3.new(20, 16, 8), Color3.fromRGB(160, 95, 60)},
		{Vector3.new(55, 6, -18), Vector3.new(25, 12, 10), Color3.fromRGB(110, 75, 170)},
		{Vector3.new(-30, 5, 30), Vector3.new(10, 10, 30), Color3.fromRGB(230, 150, 55)},
		{Vector3.new(25, 7, 58), Vector3.new(35, 14, 9), Color3.fromRGB(50, 145, 180)},
		{Vector3.new(-65, 4, 72), Vector3.new(18, 8, 18), Color3.fromRGB(220, 80, 100)},
		{Vector3.new(62, 10, 78), Vector3.new(14, 20, 14), Color3.fromRGB(245, 195, 65)},
		{Vector3.new(4, 5, 22), Vector3.new(18, 10, 18), Color3.fromRGB(80, 185, 130)},
	}
	for index, data in ipairs(obstacles) do
		makePart(world, "HideObstacle" .. index, data[1], data[2], data[3], Enum.Material.WoodPlanks)
	end

	-- Small climbable-looking platforms and cover pieces.
	for index = 1, 10 do
		local x = rng:NextNumber(-75, 75)
		local z = rng:NextNumber(-45, 95)
		makePart(world, "Crate" .. index, Vector3.new(x, 3, z), Vector3.new(7, 6, 7), Color3.fromRGB(135, 90, 50), Enum.Material.WoodPlanks)
	end

	return world
end

local world = buildWorld()

local function broadcast(text, timeLeft)
	statusEvent:FireAllClients(text, timeLeft or 0)
end

local function getRoot(player)
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart")
end

local function teleport(player, destination)
	local root = getRoot(player)
	if root and destination then
		root.CFrame = destination.CFrame + Vector3.new(0, 4, 0)
	end
end

local function setFrozen(player, frozen)
	local root = getRoot(player)
	if root then
		root.Anchored = frozen
	end
end

local function sendToLobby(player)
	teleport(player, world.LobbySpawn)
	roleEvent:FireClient(player, "Lobby")
end

local function clearTouchConnections()
	for _, connection in ipairs(touchConnections) do
		connection:Disconnect()
	end
	table.clear(touchConnections)
end

local function hidersRemaining()
	local count = 0
	for player, alive in pairs(activeHiders) do
		if alive and player.Parent == Players then
			count += 1
		end
	end
	return count
end

local function tagHider(player)
	if not roundActive or not activeHiders[player] then
		return
	end
	activeHiders[player] = nil
	roleEvent:FireClient(player, "Found")
	sendToLobby(player)
	broadcast(player.DisplayName .. " was found! " .. hidersRemaining() .. " hider(s) remain.", 0)
	local stats = seeker and seeker:FindFirstChild("leaderstats")
	if stats then
		stats.Coins.Value += 5
	end
end

local function connectSeekerTouch(player)
	local character = player.Character
	if not character then return end
	for _, part in ipairs(character:GetDescendants()) do
		if part:IsA("BasePart") then
			local connection = part.Touched:Connect(function(hit)
				local targetCharacter = hit:FindFirstAncestorOfClass("Model")
				local target = targetCharacter and Players:GetPlayerFromCharacter(targetCharacter)
				if not target or not activeHiders[target] then return end
				local seekerRoot = getRoot(player)
				local targetRoot = getRoot(target)
				if seekerRoot and targetRoot and (seekerRoot.Position - targetRoot.Position).Magnitude <= CONFIG.TagDistance then
					tagHider(target)
				end
			end)
			table.insert(touchConnections, connection)
		end
	end
end

local function addSeekerHighlight(player)
	local character = player.Character
	if not character then return end
	local highlight = Instance.new("Highlight")
	highlight.Name = "SeekerHighlight"
	highlight.FillColor = Color3.fromRGB(255, 55, 55)
	highlight.OutlineColor = Color3.new(1, 1, 1)
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Parent = character
end

local function countdown(label, seconds, stopWhenAllFound)
	for remaining = seconds, 1, -1 do
		if stopWhenAllFound and hidersRemaining() == 0 then
			return false
		end
		broadcast(label, remaining)
		task.wait(1)
	end
	return true
end

local function setupLeaderstats(player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	stats.Parent = player
	local wins = Instance.new("IntValue")
	wins.Name = "Wins"
	wins.Parent = stats
	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Parent = stats
	player.CharacterAdded:Connect(function()
		task.wait(0.25)
		if not roundActive then sendToLobby(player) end
	end)
end

Players.PlayerAdded:Connect(setupLeaderstats)
for _, player in ipairs(Players:GetPlayers()) do setupLeaderstats(player) end

Players.PlayerRemoving:Connect(function(player)
	activeHiders[player] = nil
	if player == seeker then roundActive = false end
end)

local function award(player, wins, coins)
	local stats = player and player:FindFirstChild("leaderstats")
	if stats then
		stats.Wins.Value += wins
		stats.Coins.Value += coins
	end
end

local function playRound(players)
	roundActive = true
	activeHiders = {}
	seeker = players[rng:NextInteger(1, #players)]

	local spawns = world.HiderSpawns:GetChildren()
	local spawnIndex = 1
	for _, player in ipairs(players) do
		if player == seeker then
			teleport(player, world.SeekerSpawn)
			setFrozen(player, true)
			roleEvent:FireClient(player, "Seeker")
			addSeekerHighlight(player)
		else
			activeHiders[player] = true
			teleport(player, spawns[spawnIndex])
			spawnIndex = (spawnIndex % #spawns) + 1
			roleEvent:FireClient(player, "Hider")
		end
	end

	-- Solo Studio testing gets a short demonstration round.
	if #players == 1 then
		broadcast("Solo test: explore the arena!", 10)
		setFrozen(seeker, false)
		task.wait(10)
	else
		countdown("Hide! The seeker is " .. seeker.DisplayName, CONFIG.HideTime, false)
		setFrozen(seeker, false)
		connectSeekerTouch(seeker)
		countdown("Seek!", CONFIG.SeekTime, true)
	end

	roundActive = false
	clearTouchConnections()
	setFrozen(seeker, false)

	if #players > 1 and hidersRemaining() == 0 then
		broadcast(seeker.DisplayName .. " found everyone and wins!", 0)
		award(seeker, 1, 25)
	else
		broadcast("The hiders survived and win!", 0)
		for player, alive in pairs(activeHiders) do
			if alive then award(player, 1, 20) end
		end
	end

	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character then
			local highlight = player.Character:FindFirstChild("SeekerHighlight")
			if highlight then highlight:Destroy() end
			sendToLobby(player)
		end
	end
	activeHiders = {}
	seeker = nil
	task.wait(5)
end

while true do
	while #Players:GetPlayers() < CONFIG.MinPlayers do
		broadcast("Waiting for players...", 0)
		task.wait(2)
	end
	countdown("Next round starts soon", CONFIG.IntermissionTime, false)
	local players = Players:GetPlayers()
	if #players >= CONFIG.MinPlayers then
		playRound(players)
	end
end

