local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local statusEvent = ReplicatedStorage:WaitForChild("HideAndSeekStatus")
local roleEvent = ReplicatedStorage:WaitForChild("HideAndSeekRole")

local gui = Instance.new("ScreenGui")
gui.Name = "HideAndSeekUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "StatusPanel"
panel.AnchorPoint = Vector2.new(0.5, 0)
panel.Position = UDim2.fromScale(0.5, 0.035)
panel.Size = UDim2.fromOffset(520, 95)
panel.BackgroundColor3 = Color3.fromRGB(24, 31, 47)
panel.BackgroundTransparency = 0.1
panel.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 18)
corner.Parent = panel

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(102, 190, 255)
stroke.Thickness = 3
stroke.Parent = panel

local statusLabel = Instance.new("TextLabel")
statusLabel.BackgroundTransparency = 1
statusLabel.Position = UDim2.fromOffset(15, 8)
statusLabel.Size = UDim2.new(1, -30, 0, 47)
statusLabel.Font = Enum.Font.GothamBold
statusLabel.Text = "Welcome to Hide and Seek!"
statusLabel.TextColor3 = Color3.new(1, 1, 1)
statusLabel.TextScaled = true
statusLabel.TextWrapped = true
statusLabel.Parent = panel

local roleLabel = Instance.new("TextLabel")
roleLabel.BackgroundTransparency = 1
roleLabel.Position = UDim2.fromOffset(15, 59)
roleLabel.Size = UDim2.new(0.72, -20, 0, 25)
roleLabel.Font = Enum.Font.GothamMedium
roleLabel.Text = "ROLE: LOBBY"
roleLabel.TextColor3 = Color3.fromRGB(125, 210, 255)
roleLabel.TextScaled = true
roleLabel.TextXAlignment = Enum.TextXAlignment.Left
roleLabel.Parent = panel

local timerLabel = Instance.new("TextLabel")
timerLabel.BackgroundTransparency = 1
timerLabel.AnchorPoint = Vector2.new(1, 0)
timerLabel.Position = UDim2.new(1, -15, 0, 58)
timerLabel.Size = UDim2.fromOffset(120, 27)
timerLabel.Font = Enum.Font.GothamBlack
timerLabel.Text = ""
timerLabel.TextColor3 = Color3.fromRGB(255, 226, 90)
timerLabel.TextScaled = true
timerLabel.Parent = panel

statusEvent.OnClientEvent:Connect(function(message, seconds)
	statusLabel.Text = tostring(message)
	timerLabel.Text = seconds and seconds > 0 and (tostring(seconds) .. "s") or ""
end)

roleEvent.OnClientEvent:Connect(function(role)
	roleLabel.Text = "ROLE: " .. string.upper(role)
	if role == "Seeker" then
		roleLabel.TextColor3 = Color3.fromRGB(255, 90, 90)
	elseif role == "Hider" then
		roleLabel.TextColor3 = Color3.fromRGB(100, 255, 145)
	elseif role == "Found" then
		roleLabel.TextColor3 = Color3.fromRGB(255, 180, 75)
	else
		roleLabel.TextColor3 = Color3.fromRGB(125, 210, 255)
	end
end)

