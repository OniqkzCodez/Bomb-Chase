local players = game:GetService("Players")
local replicatedFirst = game:GetService("ReplicatedFirst")
local runService = game:GetService("RunService")
local contentProvider = game:GetService("ContentProvider")

local player = players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local playerScripts = player:WaitForChild("PlayerScripts")

replicatedFirst:RemoveDefaultLoadingScreen()

local load = replicatedFirst:WaitForChild("Load")
load.Parent = playerGui

local background = load:WaitForChild("Background")

local speed = 1
local amplitude = 0.1

background.BackgroundTransparency = 0
background.ImageTransparency = 0

local connection = runService.RenderStepped:Connect(function()
	local t = os.clock() * speed
	local targetPos = UDim2.new(0.5 + (math.sin(t) * amplitude), 0, 0.5 + (math.sin(t * 2) * (amplitude / 2)), 0)
	background.Position = background.Position:Lerp(targetPos, 0.1)
end)

local assets = {game:GetService("ReplicatedStorage"), game:GetService("Workspace")}

local success = pcall(function()
	contentProvider:PreloadAsync(assets)
end)

if success then
	
	local hud = playerGui:WaitForChild("HUD")
	local duration = 1

	local buttonsHolder = hud:WaitForChild("ButtonsHolder")
	local buttons = {}

	for _, child in ipairs(buttonsHolder:GetChildren()) do
		if child:IsA("ImageButton") then
			child.ImageTransparency = 1
			local uiScale = child:FindFirstChild("ButtonScale")
			if uiScale then
				uiScale.Scale = 0
			end
			table.insert(buttons, child)
		end
	end

	hud.Enabled = true
	

	local maxOrder = 0
	for _, btn in ipairs(buttons) do
		if btn.LayoutOrder > maxOrder then maxOrder = btn.LayoutOrder end
	end

	local fadeStart = os.clock()
	local animationDuration = 1.0

	while os.clock() - fadeStart < animationDuration + 0.5 do
		local elapsed = os.clock() - fadeStart
		local mainAlpha = math.clamp(elapsed / duration, 0, 1)

		for _, btn in ipairs(buttons) do
			btn.ImageTransparency = 1 - mainAlpha

			local stepDuration = 0.15
			local delay = btn.LayoutOrder * stepDuration
			local btnProgress = math.clamp((elapsed - delay) / stepDuration, 0, 1)

			local uiScale = btn:FindFirstChild("ButtonScale")
			if uiScale then
				uiScale.Scale = btnProgress
			end
		end
		runService.RenderStepped:Wait()
	end

	for i = 1, #buttons do
		buttons[i].ImageTransparency = 0
		local uiScale = buttons[i]:FindFirstChild("ButtonScale")
		if uiScale then
			uiScale.Scale = 1
		end
	end

	local topBar = playerScripts:WaitForChild("TopBar UiHandler")
	topBar.Enabled = true
	
	task.wait(0.5)
	local start = os.clock()

	while os.clock() - start < duration do
		local t = (os.clock() - start) / duration
		background.BackgroundTransparency = t
		background.ImageTransparency = t
		runService.RenderStepped:Wait()
	end
	

	background.BackgroundTransparency = 1
	background.ImageTransparency = 1

	task.wait(0.5)
	connection:Disconnect()
	load:Destroy()


end