local replicatedStorage = game:GetService("ReplicatedStorage")
local players = game:GetService("Players")
local serverScriptService = game:GetService("ServerScriptService")

local hitboxModule = require(serverScriptService.Modules:WaitForChild("HitboxModule"))
local timeoutModule = require(serverScriptService.Modules:WaitForChild("TimeoutModule"))
local playerStatsModule = require(serverScriptService.Modules:WaitForChild("PlayerStatsModule"))
local ringRotation = require(serverScriptService.Modules:WaitForChild("RingRotation"))
local UpdateLevelVisuals = replicatedStorage.Bindables:WaitForChild("UpdateLevelVisuals")
local ApplyDirt = replicatedStorage:WaitForChild("ApplyDirtEffect")
local TurnOffReset = replicatedStorage:WaitForChild("TurnOffReset")
local AnswerUi = replicatedStorage.Gui:WaitForChild("AnswerUi")
local MoneyChange = replicatedStorage:WaitForChild("MoneyChange")

local warningHighlight = replicatedStorage.Gui:WaitForChild("WarningHighlight")
local hitboxSize = vector.create(4, 3, 2)
local tileHitboxSize = vector.create(2, 6, 1.5)
local MarketplaceService = game:GetService("MarketplaceService")

local PlayerDisplay = replicatedStorage.Gui:WaitForChild("Player Display")
local Gradients = replicatedStorage.Gui:WaitForChild("Gradients")
local VIPGradient = Gradients:WaitForChild("VIPGradient")
local RunService = game:GetService("RunService")

local SFXEvent = replicatedStorage:WaitForChild("SFXEvent")

local Announce = replicatedStorage:WaitForChild("Announce")

local VIPConns = {}


local function setupCharacter(player, character)
	if not character then return end
	
	local hrp = character:WaitForChild("HumanoidRootPart")
	
	local playerHitbox = hitboxModule.Create(player, hitboxSize, true, hrp, hrp.CFrame)
	playerHitbox.Name = "PlayerHitbox"
	
	local tileHitbox = hitboxModule.Create(player, tileHitboxSize, true, hrp, hrp.CFrame)
	tileHitbox.Name = "TileHitbox"
	
	local timeout = timeoutModule.CheckTime(player)
	if timeout > 0 then
		local clone = warningHighlight:Clone()
		clone.Parent = character
	end
	
	ApplyDirt:FireClient(player, character)
	
	local playerDisplay = PlayerDisplay:Clone()
	playerDisplay.Parent = hrp
	playerDisplay.Adornee = hrp
	local NameText = playerDisplay:WaitForChild("Name Text")
	local LevelText = playerDisplay:WaitForChild("Level Text")
	local Level = playerStatsModule.Get(player, "Level")
	if Level ~= nil then
		LevelText.Text = "Level " .. Level
		playerStatsModule.ApplyColor(player, Level)
		playerStatsModule.CheckForLevel(player)
	else
		LevelText.Text = "Loading..."
		while not playerStatsModule.Get(player, "Level") do
			task.wait(0.1)
		end
		local Level = playerStatsModule.Get(player, "Level")
		LevelText.Text = "Level " .. Level
		playerStatsModule.ApplyColor(player, Level)
		playerStatsModule.CheckForLevel(player)
		
	end
	NameText.Text = player.Name
	local success, owns = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, 1688604569)
	end)
	
	if owns then
		local Clone = VIPGradient:Clone()
		Clone.Parent = NameText
		
		if VIPConns[player] ~= nil then
			VIPConns[player]:Disconnect()
		end
		
		VIPConns[player] = RunService.Heartbeat:Connect(function()
			Clone.Rotation += 1.5
		end)
	end
	
	
	local AnswerClone = AnswerUi:Clone()
	AnswerClone.Adornee = character:WaitForChild("Head")
	AnswerClone.Parent = character
	AnswerClone.Enabled = false
	
	local Money = playerStatsModule.Get(player, "Money")
	MoneyChange:FireClient(player, Money)
	
end

local function onPlayerAdded(player)
	SFXEvent:FireClient(player, "BackgroundMusic")
	player.CharacterAdded:Connect(function(character)
		setupCharacter(player, character)
	end)
end

players.PlayerAdded:Connect(onPlayerAdded)

players.PlayerRemoving:Connect(function(player)
	if VIPConns[player] then
		VIPConns[player]:Disconnect()
		VIPConns[player] = nil
	end
end)

UpdateLevelVisuals.Event:Connect(function(player, level)
	local character = player.Character
	if not character then return end
	
	local hrp = character:FindFirstChild("HumanoidRootPart")
	local playerDisplay = hrp and hrp:FindFirstChild("Player Display")
	if not playerDisplay then return end
	
	local levelText = playerDisplay:FindFirstChild("Level Text")
	if not levelText then return end
	
	levelText.Text = "Level " .. level
end)

ringRotation.init()

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, gamePassId, wasPurchased)
	if not wasPurchased then return end
	if gamePassId ~= 1688604569 then return end

	local character = player.Character
	if not character then return end

	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	local playerDisplay = hrp:FindFirstChild("Player Display")
	if not playerDisplay then return end

	local nameText = playerDisplay:FindFirstChild("Name Text")
	if not nameText then return end

	if nameText:FindFirstChild("VIPGradient") then return end

	local clone = VIPGradient:Clone()
	clone.Parent = nameText

	if VIPConns[player] then
		VIPConns[player]:Disconnect()
	end

	VIPConns[player] = RunService.Heartbeat:Connect(function()
		clone.Rotation += 1.5
	end)
end)