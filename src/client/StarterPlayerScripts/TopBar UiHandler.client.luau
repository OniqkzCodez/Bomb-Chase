local replicatedStorage = game:GetService("ReplicatedStorage")
local players = game:GetService("Players")
local lighting = game:GetService("Lighting")
local tweenService = game:GetService("TweenService")
local runService = game:GetService("RunService")
local Octree = require(script.Parent:WaitForChild("WindController"):WaitForChild("WindShake"):WaitForChild("Octree"))

local player = players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local packages = replicatedStorage:WaitForChild("Packages")
local Icon = require(packages:WaitForChild("TopbarPlus"))

local settingsRemote = replicatedStorage:WaitForChild("SettingsRemote")
local treesSnowStorage = replicatedStorage:WaitForChild("Trees_Snow")
local treesGrassStorage = replicatedStorage:FindFirstChild("Trees_Grass_Storage")

if not treesGrassStorage then
	treesGrassStorage = Instance.new("Folder")
	treesGrassStorage.Name = "Trees_Grass_Storage"
	treesGrassStorage.Parent = replicatedStorage
end

local envGrass = workspace:WaitForChild("Grass")
local envSnow = replicatedStorage:WaitForChild("Snow")
local lobby = workspace:WaitForChild("Lobby")
local lobbyTrees = lobby:WaitForChild("Trees_Grass")

local settingsGui = playerGui:WaitForChild("Settings")
local container = settingsGui:WaitForChild("Container")
local scrollingFrame = container:WaitForChild("ScrollingFrame")
local treesFrame = scrollingFrame:WaitForChild("Trees")
local snowFrame = scrollingFrame:WaitForChild("Snow")
local UiEffect = require(script.Parent.Modules:WaitForChild("UiEffect"))

local treesEnabled = true
local shadowsEnabled = true
local studsEnabled = true
local timeEnabled = true
local snowEnabled = false
local musicEnabled = true
local originalContainerPos = container.Position
local debounce = false
local treesRandomized = false

local cachedTreeParts = {}
local cachedTreeTextures = {}
local lightOctree = Octree.new()
local cachedLights = {}
local originalRanges = {}
local cacheInitialized = false

local SoundService = game:GetService("SoundService")
local BackgroundMusic = SoundService:WaitForChild("BackgroundMusic")

local Volumes = {
	["Cooking Jazz"] = 0.8,
	["Ocean Eyes"] = 0.25,
}

local function initCache()
	if cacheInitialized then return end
	
	local function cacheHierarchy(parent)
		for _, v in ipairs(parent:GetDescendants()) do
			if v:IsA("BasePart") then
				table.insert(cachedTreeParts, v)
			elseif v:IsA("Texture") then
				table.insert(cachedTreeTextures, v)
			end
		end
	end
	
	cacheHierarchy(lobbyTrees)
	cacheHierarchy(treesGrassStorage)
	if treesSnowStorage then cacheHierarchy(treesSnowStorage) end
	
	local lobbyModel = workspace:FindFirstChild("Lobby")
	local lightPosts = lobbyModel and lobbyModel:FindFirstChild("LightPosts")
	if lightPosts then
		for _, v in ipairs(lightPosts:GetDescendants()) do
			if v:IsA("PointLight") then
				table.insert(cachedLights, v)
				originalRanges[v] = v.Range
				if v.Parent and v.Parent:IsA("BasePart") then
					lightOctree:CreateNode(v.Parent.Position, v)
				end
			end
		end
	end

	cacheInitialized = true
end

local collectionService = game:GetService("CollectionService")
local WIND_SHAKE_TAG = "WindShake"

local function shouldShake(part)
	if not part:IsA("BasePart") then return false end
	local color = part.Color
	local c1 = Color3.fromRGB(98, 46, 0)
	local c2 = Color3.fromRGB(98, 92, 78)
	
	-- Check if color matches exactly (Color3 comparison can be tricky with floating point, but fromRGB creates consistent values)
	if math.abs(color.R - c1.R) < 0.01 and math.abs(color.G - c1.G) < 0.01 and math.abs(color.B - c1.B) < 0.01 then return false end
	if math.abs(color.R - c2.R) < 0.01 and math.abs(color.G - c2.G) < 0.01 and math.abs(color.B - c2.B) < 0.01 then return false end
	
	return true
end

local function manageWindShakeTags(root, enable)
	for _, desc in ipairs(root:GetDescendants()) do
		if shouldShake(desc) then
			if enable then
				if not collectionService:HasTag(desc, WIND_SHAKE_TAG) then
					collectionService:AddTag(desc, WIND_SHAKE_TAG)
				end
			else
				if collectionService:HasTag(desc, WIND_SHAKE_TAG) then
					collectionService:RemoveTag(desc, WIND_SHAKE_TAG)
				end
			end
		end
	end
end

initCache()

-- Initial cleanup: Ensure everything in storage has NO tags, and lobby has tags if appropriate
manageWindShakeTags(treesGrassStorage, false)
if treesSnowStorage then manageWindShakeTags(treesSnowStorage, false) end

if treesEnabled then
	manageWindShakeTags(lobbyTrees, true)
end

local function moveTrees(enabled)
	if enabled then
		local sourceStorage = snowEnabled and treesSnowStorage or treesGrassStorage
		local storageChildren = sourceStorage:GetChildren()
		for i = 1, #storageChildren do storageChildren[i].Parent = lobbyTrees end
		
		-- Apply tags to the trees now in the lobby
		manageWindShakeTags(lobbyTrees, true)

		task.spawn(function()
			if not player.Character then return end
			
			local parts = cachedTreeParts
			local textures = cachedTreeTextures

			if not treesRandomized then
				for i = 1, #parts do
					local v = parts[i]
					v.Orientation = Vector3.new(v.Orientation.X, math.random(0, 360), v.Orientation.Z)
				end
				treesRandomized = true
			end

			local duration = 0.25
			local start = os.clock()
			while os.clock() - start < duration do
				local t = (os.clock() - start) / duration
				for i = 1, #parts do parts[i].Transparency = 1 - t end
				for i = 1, #textures do textures[i].Transparency = 1 - (0.3 * t) end
				runService.Heartbeat:Wait()
			end
			for i = 1, #parts do parts[i].Transparency = 0 end
			for i = 1, #textures do textures[i].Transparency = 0.7 end
		end)
	else
		-- Remove tags BEFORE moving them back
		manageWindShakeTags(lobbyTrees, false)
		
		local parts = cachedTreeParts
		local textures = cachedTreeTextures

		local duration = 0.25
		local start = os.clock()
		while os.clock() - start < duration do
			local t = (os.clock() - start) / duration
			for i = 1, #parts do parts[i].Transparency = t end
			for i = 1, #textures do textures[i].Transparency = 0.7 + (0.3 * t) end
			runService.Heartbeat:Wait()
		end

		for i = 1, #parts do parts[i].Transparency = 1 end
		for i = 1, #textures do textures[i].Transparency = 1 end

		local treeChildren = lobbyTrees:GetChildren()
		local targetStorage = snowEnabled and treesSnowStorage or treesGrassStorage
		for i = 1, #treeChildren do treeChildren[i].Parent = targetStorage end
		treesRandomized = false
	end
end

local function applySnow(enabled)
	if snowEnabled == enabled then return end

	if treesEnabled then
		moveTrees(false)
	end


	snowEnabled = enabled

	local targetFog = enabled and 750 or 9999
	local targetDensity = enabled and 0.1 or 0
	local targetCover = enabled and 0.8 or 0

	local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	tweenService:Create(lighting, tweenInfo, {FogEnd = targetFog}):Play()

	local terrainClouds = workspace.Terrain:FindFirstChildOfClass("Clouds")
	if terrainClouds then
		tweenService:Create(terrainClouds, tweenInfo, {Density = targetDensity, Cover = targetCover}):Play()
	end

	local grassItems = envGrass:GetChildren()
	local snowItems = envSnow:GetChildren()
	for i = 1, #grassItems do grassItems[i].Parent = envSnow end
	for i = 1, #snowItems do snowItems[i].Parent = envGrass end

	if treesEnabled then
		task.wait(0.1)
		moveTrees(true)
	end
end

local function applyTrees(enabled)
	treesEnabled = enabled
	moveTrees(enabled)
end

local function applyStuds(enabled)
	studsEnabled = enabled
	local surface = enabled and Enum.SurfaceType.Studs or Enum.SurfaceType.Smooth
	local descendants = workspace:GetDescendants()
	for i = 1, #descendants do
		local object = descendants[i]
		if object:IsA("BasePart") and object.Material ~= Enum.Material.Neon then
			object.TopSurface = surface
			object.BottomSurface = surface
			object.LeftSurface = surface
			object.RightSurface = surface
			object.FrontSurface = surface
			object.BackSurface = surface
		end
	end
end

local function applyShadows(enabled)
	shadowsEnabled = enabled
	lighting.GlobalShadows = enabled
end

local function applyMusic(enabled)
	musicEnabled = enabled
	if enabled == true then
		for _, child in (BackgroundMusic:GetChildren()) do
			if child:IsA("Sound") then
				local Volume = Volumes[child.Name]
				if Volume then
					child.Volume = Volume
				end
			end
		end
	else
		for _, child in (BackgroundMusic:GetChildren()) do
			if child:IsA("Sound") then
				child.Volume = 0
			end
		end
	end
end

local function applyTime(enabled)
	timeEnabled = enabled
	
	local targetTime = enabled and 14 or 20
	local tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	tweenService:Create(lighting, tweenInfo, {ClockTime = targetTime}):Play()

	if not enabled then
		task.spawn(function()
			local fadeDuration = 2
			local fadeStart = os.clock()
			
			while (os.clock() - fadeStart < fadeDuration) and not timeEnabled do
				local elapsed = os.clock() - fadeStart
				local alpha = tweenService:GetValue(math.clamp(elapsed / fadeDuration, 0, 1), Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				local currentBrightness = 1.5 * alpha
				
				for i = 1, #cachedLights do 
					local light = cachedLights[i]
					light.Brightness = currentBrightness
					light.Range = originalRanges[light]
				end
				runService.Heartbeat:Wait()
			end
			
			if timeEnabled then return end

			for i = 1, #cachedLights do 
				local light = cachedLights[i]
				light.Brightness = 1.5
				light.Range = originalRanges[light]
			end

			local breathingStartTime = os.clock()
			local activeBreathingLights = {} 
			
			while not timeEnabled do
				local char = players.LocalPlayer.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				
				if root then
					for i = 1, #activeBreathingLights do
						local light = activeBreathingLights[i]
						if light and originalRanges[light] then
							light.Brightness = 1.5
							light.Range = originalRanges[light]
						end
					end
					table.clear(activeBreathingLights)
					
					local nearby = lightOctree:RadiusSearch(root.Position, 160)
					
					local relativeTime = os.clock() - breathingStartTime
					local cosTime = math.cos(relativeTime * (math.pi / 6))
					local sinTime = math.sin(relativeTime * (math.pi / 6))
					
					local breathingBrightness = 1.375 + 0.125 * cosTime 
					local rangeOffset = 2.5 * sinTime

					for i = 1, #nearby do
						local light = nearby[i]
						if light and originalRanges[light] then
							light.Brightness = breathingBrightness
							light.Range = originalRanges[light] + rangeOffset
							table.insert(activeBreathingLights, light)
						end
					end
				end
				task.wait(0.05)
			end
		end)
	else
		task.spawn(function()
			local activeFadeLights = {}
			for i = 1, #cachedLights do
				local light = cachedLights[i]
				if light.Brightness > 0 then
					table.insert(activeFadeLights, {
						Light = light,
						StartBrightness = light.Brightness,
						StartRange = light.Range,
						TargetRange = originalRanges[light]
					})
				end
			end
			
			local fadeDuration = 2
			local fadeStart = os.clock()
			
			while (os.clock() - fadeStart < fadeDuration) and timeEnabled do
				local elapsed = os.clock() - fadeStart
				local alpha = tweenService:GetValue(math.clamp(elapsed / fadeDuration, 0, 1), Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				local mult = 1 - alpha 
				
				for i = 1, #activeFadeLights do
					local data = activeFadeLights[i]
					data.Light.Brightness = data.StartBrightness * mult
					data.Light.Range = data.StartRange + (data.TargetRange - data.StartRange) * alpha 
				end
				runService.Heartbeat:Wait()
			end
			
			if timeEnabled then
				for i = 1, #cachedLights do 
					cachedLights[i].Brightness = 0 
					if originalRanges[cachedLights[i]] then
						cachedLights[i].Range = originalRanges[cachedLights[i]]
					end
				end
			end
		end)
	end
end

local function updateButtonVisibility(uiElement, enabled)
	local onBtn = uiElement:FindFirstChild("ON")
	local offBtn = uiElement:FindFirstChild("OFF")
	if onBtn then onBtn.Visible = enabled end
	if offBtn then offBtn.Visible = not enabled end
end

local function updateUiState()
	updateButtonVisibility(treesFrame, treesEnabled)
	updateButtonVisibility(snowFrame, snowEnabled)
	updateButtonVisibility(scrollingFrame:FindFirstChild("Shadow"), shadowsEnabled)
	updateButtonVisibility(scrollingFrame:FindFirstChild("Stud"), studsEnabled)
	updateButtonVisibility(scrollingFrame:FindFirstChild("Time"), timeEnabled)
	updateButtonVisibility(scrollingFrame:FindFirstChild("Music"), musicEnabled)
end

local function bindSettingButton(frame, callback)
	if not frame then return end
	local onBtn = frame:FindFirstChild("ON")
	local offBtn = frame:FindFirstChild("OFF")
	if onBtn then
		local click = onBtn:FindFirstChildWhichIsA("GuiButton")
		if click then UiEffect.Bind(click, function() callback(false) end, onBtn) end
	end
	if offBtn then
		local click = offBtn:FindFirstChildWhichIsA("GuiButton")
		if click then UiEffect.Bind(click, function() callback(true) end, offBtn) end
	end
end

local function syncSettings()
	settingsRemote:FireServer({
		Trees = treesEnabled, 
		Shadows = shadowsEnabled, 
		Studs = studsEnabled, 
		Time = timeEnabled,
		Snow = snowEnabled,
		Music = musicEnabled
	})
	updateUiState()
end

local toggleDebounce = false
local function toggleSetting(setting, value)
	if toggleDebounce then return end
	toggleDebounce = true
	task.delay(0.6, function() toggleDebounce = false end)

	if setting == "Trees" then applyTrees(value)
	elseif setting == "Shadows" then applyShadows(value)
	elseif setting == "Studs" then applyStuds(value)
	elseif setting == "Time" then applyTime(value)
	elseif setting == "Snow" then applySnow(value)
	elseif setting == "Music" then applyMusic(value)
	end
	syncSettings()
end

local settingsIcon = Icon.new():setLabel("Settings")
settingsIcon:bindEvent("selected", function()
	if debounce or container.Visible then return end
	debounce = true
	UiEffect.AnimateContainer(container, true, originalContainerPos)
	settingsIcon:setLabel("Close")
	task.wait(0.5)
	debounce = false
end)
settingsIcon:bindEvent("deselected", function()
	if debounce or not container.Visible then return end
	debounce = true
	UiEffect.AnimateContainer(container, false, originalContainerPos)
	settingsIcon:setLabel("Settings")
	task.wait(0.5)
	debounce = false
end)

bindSettingButton(treesFrame, function(val) toggleSetting("Trees", val) end)
bindSettingButton(snowFrame, function(val) toggleSetting("Snow", val) end)
bindSettingButton(scrollingFrame:FindFirstChild("Shadow"), function(val) toggleSetting("Shadows", val) end)
bindSettingButton(scrollingFrame:FindFirstChild("Stud"), function(val) toggleSetting("Studs", val) end)
bindSettingButton(scrollingFrame:FindFirstChild("Time"), function(val) toggleSetting("Time", val) end)
bindSettingButton(scrollingFrame:FindFirstChild("Music"), function(val) toggleSetting("Music", val) end)

local exitFrame = container:WaitForChild("ExitFrame")
local exitButton = exitFrame:FindFirstChildWhichIsA("GuiButton")
if exitButton then
	UiEffect.Bind(exitButton, function()
		if not debounce then settingsIcon:deselect() end
	end, exitFrame)
end

settingsRemote.OnClientEvent:Connect(function(settings)
	if not settings then return end
	if settings.Snow ~= nil and settings.Snow ~= snowEnabled then applySnow(settings.Snow) end
	if settings.Trees ~= nil and settings.Trees ~= treesEnabled then applyTrees(settings.Trees) end
	if settings.Studs ~= nil and settings.Studs ~= studsEnabled then applyStuds(settings.Studs) end
	if settings.Shadows ~= nil and settings.Shadows ~= shadowsEnabled then applyShadows(settings.Shadows) end
	if settings.Time ~= nil and settings.Time ~= timeEnabled then applyTime(settings.Time) end
	if settings.Music ~= nil and settings.Music ~= musicEnabled then applyMusic(settings.Music) end
	updateUiState()
end)