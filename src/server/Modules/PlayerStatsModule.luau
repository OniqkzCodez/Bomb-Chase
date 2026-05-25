local PlayerStatsModule = {}
local playerProfiles = {}
local vipCache = {}

local baseXp = 50
local scaling = 1

local rs = game:GetService("ReplicatedStorage")
local MoneyChange = rs:WaitForChild("MoneyChange")

local UpdateLevelVisuals = rs.Bindables:WaitForChild("UpdateLevelVisuals")
local Gradients = rs.Gui:WaitForChild("Gradients")
local BlueGradient = Gradients:WaitForChild("BlueGradient")
local PinkGradient = Gradients:WaitForChild("PinkGradient")
local RedGradient = Gradients:WaitForChild("RedGradient")
local YellowGradient = Gradients:WaitForChild("YellowGradient")
local RainbowGradient = Gradients:WaitForChild("RainbowGradient")
local MarketPlaceService = game:GetService("MarketplaceService")

local LevelToLocal = rs:WaitForChild("LevelToLocal")

local TweenService = game:GetService("TweenService")

local Announce = rs:WaitForChild("Announce")
local LevelToClient = rs:WaitForChild("LevelToClient")

local SFXEvent = rs:WaitForChild("SFXEvent")

local tweenInfo = TweenInfo.new(
	0.5, -- time per color
	Enum.EasingStyle.Linear,
	Enum.EasingDirection.InOut
)

local Rainbow = {}

local colors = {
	Color3.fromRGB(255, 0, 0),   -- Red
	Color3.fromRGB(255, 127, 0), -- Orange
	Color3.fromRGB(255, 255, 0), -- Yellow
	Color3.fromRGB(0, 255, 0),   -- Green
	Color3.fromRGB(0, 255, 255), -- Cyan
	Color3.fromRGB(0, 0, 255),   -- Blue
	Color3.fromRGB(139, 0, 255), -- Purple
}


local function ApplyColor(player, value)
	--print("Applying color")
	local char = player.Character
	if not char then return end
	
	local hrp = char:WaitForChild("HumanoidRootPart")
	local PlayerDisplay = hrp:WaitForChild("Player Display")
	if PlayerDisplay then
		
		local LevelText = PlayerDisplay:WaitForChild("Level Text")
		if LevelText then
			local ExistingG = LevelText:FindFirstChildOfClass("UIGradient")
			
			if ExistingG then
				ExistingG:Destroy()
			end
			
			if Rainbow[player] then 
				task.cancel(Rainbow[player])
				Rainbow[player] = nil
			end
			
			if value then
				LevelText.TextColor3 = Color3.fromRGB(255, 255, 255)
				if value <= 9 or value == nil then
				elseif value >= 10 and value <= 24 then
					local Clone = BlueGradient:Clone()
					Clone.Parent = LevelText
				elseif value >= 25 and value <= 49 then
					local Clone = YellowGradient:Clone()
					Clone.Parent = LevelText
				elseif value >= 50 and value <= 74 then
					local Clone = PinkGradient:Clone()
					Clone.Parent = LevelText
				elseif value >= 75 and value <= 99 then
					local Clone = RedGradient:Clone()
					Clone.Parent = LevelText
				elseif value >= 100 then
					local Clone = RainbowGradient:Clone()
					Clone.Parent = LevelText
					
					Rainbow[player] = task.spawn(function()
						while true do
							for _, color in ipairs(colors) do
								LevelText = PlayerDisplay:FindFirstChild("Level Text") 
								if LevelText then
									local tween = TweenService:Create(
										LevelText,
										tweenInfo,
										{ TextColor3 = color }
									)
									tween:Play()
									tween.Completed:Wait()
								end
							end
						end
					end)
				end
			end
		end
	end
end

local function checkForLevelUp(player, interupt, sound)
--	print("Called")
	local profile = playerProfiles[player]
	if not profile then return end
	
--	print("C1")
	
	local requiredXP = math.floor(baseXp * (profile.Data.Level ^ scaling))
	
	if requiredXP > 1000 then
		requiredXP = 1000
	end
	
	
	if profile.Data.XP >= requiredXP then
		
		if sound then
			SFXEvent:FireClient(player, "LevelUp")
		end
		
		print(profile.Data.XP)
		profile.Data.XP -= requiredXP
		profile.Data.Level += 1
		profile.Data.Money += 500
		MoneyChange:FireClient(player, profile.Data.Money)
		UpdateLevelVisuals:Fire(player, profile.Data.Level)
		LevelToClient:FireClient(player, profile.Data.Level)
		ApplyColor(player, profile.Data.Level)
		LevelToLocal:FireClient(player, true, profile.Data.XP, requiredXP, interupt)
		checkForLevelUp(player, false, true)
	else
		ApplyColor(player, profile.Data.Level)
		if interupt == nil then
			LevelToLocal:FireClient(player, false, profile.Data.XP, requiredXP)
		end
	end
end

local function updateLeaderstats(player, stat, value)
	local leaderstats = player:FindFirstChild("leaderstats")
	if leaderstats then
		local statValue = leaderstats:FindFirstChild(stat)
		if statValue then
			statValue.Value = value
		end
	end
end

PlayerStatsModule.Init = function(player, profile)
	playerProfiles[player] = profile
	local success, owns = pcall(function()
		return MarketPlaceService:UserOwnsGamePassAsync(player.UserId, 1688604569)
	end)
	vipCache[player] = success and owns or false
end

PlayerStatsModule.RefreshVip = function(player)
	vipCache[player] = true
end

PlayerStatsModule.Cleanup = function(player)
	playerProfiles[player] = nil
	vipCache[player] = nil
	if Rainbow[player] then
		task.cancel(Rainbow[player])
		Rainbow[player] = nil
	end
end

PlayerStatsModule.Get = function(player, stat)
	local profile = playerProfiles[player]
	if profile and profile.Data[stat] ~= nil then
		return profile.Data[stat]
	end
	return nil
end

PlayerStatsModule.ApplyColor = function(player, value)
	ApplyColor(player, value)
end

PlayerStatsModule.Set = function(player, stat, value)
	local profile = playerProfiles[player]
	if profile and profile.Data[stat] ~= nil then
		profile.Data[stat] = value
		print(stat)
		updateLeaderstats(player, stat, value)
	end
end

PlayerStatsModule.Add = function(player, stat, value)
	local profile = playerProfiles[player]
	if profile and profile.Data[stat] ~= nil then
		local isVip = vipCache[player]
		if stat == "XP" then
			if isVip then
				profile.Data[stat] += (value * 2)
			else
				profile.Data[stat] = profile.Data[stat] + value
			end
			checkForLevelUp(player, nil, true)
		elseif stat == "Level" then
			profile.Data[stat] = profile.Data[stat] + value
			ApplyColor(player, profile.Data.Level)
			UpdateLevelVisuals:Fire(player, profile.Data.Level)
		elseif stat == "Money" then
			if isVip then
				profile.Data[stat] = profile.Data[stat] + (value * 2)
			else
				profile.Data[stat] = profile.Data[stat] + value
			end
			MoneyChange:FireClient(player, profile.Data.Money)
		else
			profile.Data[stat] = profile.Data[stat] + value
		end
			
		
		
		updateLeaderstats(player, stat, profile.Data[stat])
	end
end

PlayerStatsModule.Subtract = function(player, stat, value)
	local profile = playerProfiles[player]
	if profile and profile.Data[stat] ~= nil then
		profile.Data[stat] = profile.Data[stat] - value
		if stat == "Level" then
			ApplyColor(player, profile.Data.Level)
			UpdateLevelVisuals:Fire(player, profile.Data.Level)
		elseif stat == "Money" then
			MoneyChange:FireClient(player, profile.Data.Money)
		end
		updateLeaderstats(player, stat, profile.Data[stat])
	end
end

PlayerStatsModule.GetProfile = function(player)
	return playerProfiles[player]
end

PlayerStatsModule.CheckForLevel = function(player)
--	print("yeah")
	checkForLevelUp(player, nil, true)
end

PlayerStatsModule.PurchasedMoney = function(player, amount)
	local profile = playerProfiles[player]
	if profile then
		profile.Data.Money += amount
		MoneyChange:FireClient(player, profile.Data.Money)
	end
end

return PlayerStatsModule
