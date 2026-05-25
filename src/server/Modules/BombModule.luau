local BombModule = {}

local RS = game:GetService("ReplicatedStorage")
local Plrs = game:GetService("Players")
local SSS = game:GetService("ServerScriptService")

local PlayerStatsModule = require(SSS.Modules:WaitForChild("PlayerStatsModule"))
local bombExplode = RS:WaitForChild("BombExplode")
local countdown = RS.Gui:WaitForChild("Countdown")
--local BombModel = RS:WaitForChild("ToolBomb")
local getMap = RS:WaitForChild("GetMap")
local BombHighlight = RS.Gui:WaitForChild("BombHighlight")
local GhostTool = RS:WaitForChild("GhostTool")

local BombModels = RS:WaitForChild("Bombs")

local BombEffect1 = RS:WaitForChild("BombEffect1")
local BombEffect2 = RS:WaitForChild("BombEffect2")

local BombEffects = workspace.VFX:WaitForChild("BombEffects")

local MarketplaceService = game:GetService("MarketplaceService")
local SFXEventBindable = RS:WaitForChild("SFXEventBindable")
local SFXEvent = RS:WaitForChild("SFXEvent")

local endbombeffects = RS:WaitForChild("endbombeffects")

local SpecialBombs = {
	--["Banana"] = "Banana",
	--["Blue Ornament"] = "Christmas",
	--["Red Ornament"] = "Christmas",
	--["White Ornament"] = "Christmas",
	--["Christmas Tree"] = "Christmas",
	--["Shiny Christmas Tree"] = "Christmas",
	--["Pumpkin Lantern"] = "Halloween",
	--["Thanksgiving"] = "Thanksgiving",
	--["Nuclear"] = "Void",
	--["Radiant Violet"] = "Void",
	--["Void"] = "Void",
	--["Radioactive Green"] = "Void", 
	--["Light"] = "Heaven",
	--["Black Lantern"] = "Halloween",
	--["Black Void"] = "Void",
	--["Corrupted"] = "Void", 
	--["Corrupted Pink"] = "Void",
	--["Cracked Lava"] = "Lava",
	--["Cracked Soul"] = "Lava",
	--["Cracked Energy"] = "Lava",
	--["Crimson Void"] = "Void",
	--["Transparent"] = "Heaven",
	--["Golden and Majestic"] = "Heaven",
	--["Golden"] = "Heaven",
	--["Neon"] = "Hell",
	--["Neon Blue"] = "Hell",
	--["Neon Yellow"] = "Hell",
	--["Neon Red"] = "Hell",
	--["Neon Green"] = "Hell",
	--["Orange Void"] = "Void",
	--["Pizza"] = "Pizza",
	--["Silver and Majestic"] = "Heaven",
	--["Tripmine"] = "Void",
	--["White Void"] = "Void"
	
}

local bombs = {}
local bombConns = {}
local hitboxConns = {}
local bombPassCache = {}

local GetBombEvent = RS:WaitForChild("GetBombEvent")

local GetTeam = RS:WaitForChild("GetTeam")
local BombAllyEnable = RS:WaitForChild("BombAllyEnable")
local GetAllPlayers = RS:WaitForChild("GetAllPlayers")

local InventoryModule = require(SSS.Modules:WaitForChild("InventoryModule"))

local function initMap(mapName)
	if not bombs[mapName] then
		bombs[mapName] = {time = 20, active = false, currentHolder = nil, lastHolder = nil}
	end
end

local function cleanupCountdown(mapName)
	local holder = bombs[mapName].currentHolder
	if holder and holder.Character then
		local cd = holder.Character:FindFirstChild("Countdown")
		if cd then cd:Destroy() end
	end
end

local function cleanupBomb(mapName)
	local holder = bombs[mapName].currentHolder
	if holder and holder.Character then
		local Model = holder.Character:FindFirstChild("GhostTool")
		if Model then Model:Destroy() end
	end
end

local function cleanupHighlight(mapName)
	local holder = bombs[mapName].currentHolder
	if holder and holder.Character then
		local Highlight = holder.Character:FindFirstChild("BombHighlight")
		if Highlight then Highlight:Destroy() end
	end
end

local function explode(plr)
	local Map = getMap:Invoke(plr)
	if not Map then return end
	local char = plr.Character
	if char then
		local hum = char:FindFirstChild("Humanoid")
		local hrp = char:FindFirstChild("HumanoidRootPart")
		
		SFXEventBindable:Fire(plr, "Explosion")
		
		local Explode = Instance.new("Explosion")
		Explode.BlastRadius = 20
		Explode.BlastPressure = 500000
		Explode.DestroyJointRadiusPercent = 0
		Explode.Position = char.HumanoidRootPart.Position
		Explode.Parent = workspace
		cleanupBomb(Map)
		
		if hum then hum.Health = 0 end
	end
end

local function getBombEffect(bombName)
	local SpecificEffect
	for name, effect in pairs(SpecialBombs) do
		if name == bombName then
			SpecificEffect = effect
		end
	end
	
	if SpecificEffect then
		for _, effect in ipairs(BombEffects:GetChildren()) do
			if SpecificEffect == effect.Name then
				return effect
			end
		end
	end

	return nil
	
	
end

BombModule.GiveBomb = function(plr, mapName)
	if not plr then return end
	
	initMap(mapName)
	
	local newMap = getMap:Invoke(plr)
	if mapName ~= newMap then return end
	
	local currentCd
	local currentModel
	local currentHighlight
	
	if bombs[mapName].currentHolder then
		local char = bombs[mapName].currentHolder.Character
		local oldbackpack = bombs[mapName].currentHolder:WaitForChild("Backpack")
		local backpack = plr:WaitForChild("Backpack")
		if char then
			--print("Found Character")
			local OldHumanoid = char:FindFirstChild("Humanoid")
			currentCd = char:FindFirstChild("Countdown")
			currentHighlight = char:FindFirstChild("BombHighlight")
			currentModel = char:FindFirstChild("GhostTool") or oldbackpack:FindFirstChild("GhostTool")
			
			if OldHumanoid then 
				OldHumanoid.WalkSpeed = 20
			end
			
			if currentCd then currentCd.Parent = plr.Character end
			if currentHighlight then 
				currentHighlight.FillTransparency = 1
				currentHighlight.Parent = plr.Character 
				--print("Fill transparency 1")
			end
			
			if currentModel then 
				currentModel.Parent = oldbackpack
				currentModel:Destroy()
			end
			
			GetBombEvent:FireClient(bombs[mapName].currentHolder, false)
		end
	end
	
	local newChar = plr.Character
	local newHumanoid = newChar:FindFirstChild("Humanoid")
	
	if newHumanoid then 
		newHumanoid.WalkSpeed = 26
	end
	
	bombs[mapName].lastHolder = bombs[mapName].currentHolder
	bombs[mapName].currentHolder = plr
	bombs[mapName].active = true
	GetBombEvent:FireClient(plr, true)
	
	if hitboxConns[mapName] then
		hitboxConns[mapName]:Disconnect()
		hitboxConns[mapName] = nil
	end
	
	local team1, team2 = GetAllPlayers:Invoke(plr)
	local team = GetTeam:Invoke(plr, mapName)
	local isTeam1 = (team == "Team1")

	for _, p in ipairs(team1) do
		BombAllyEnable:FireClient(p, plr, isTeam1)
	end

	for _, p in ipairs(team2) do
		BombAllyEnable:FireClient(p, plr, not isTeam1)
	end
	
	local char = plr.Character
	if not char then return end
	
	local hitbox = char:WaitForChild("PlayerHitbox", 5)
	if not hitbox then return end
	
	if not currentCd then
		local clone = countdown:Clone()
		clone.Parent = char
		countdown.TextLabel.Text = "15"
	end
	if not currentHighlight then
		local clone = BombHighlight:Clone()
		clone.FillTransparency = 1
		clone.Parent = char
	end
	
	local clone = GhostTool:Clone()
	
	local Skin = InventoryModule.GetEquipped(plr, "Skin")
	print(Skin)
	local Model = BombModels:FindFirstChild(Skin)
	if Skin and Model then
		--print("Found Skin and Model")
		local SkinClone = Model:Clone()
		local Handle = clone:FindFirstChild("Handle")
		
		if bombPassCache[plr] == nil then
			local success, owns = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(plr.UserId, 1704331811)
			end)
			bombPassCache[plr] = success and owns or false
		end

		if bombPassCache[plr] then
			SkinClone:ScaleTo(1.6)
		end
		
		if Handle then
			--print("Found Handle")
			Handle.Anchored = false
			Handle.CanCollide = false
			Handle:PivotTo(SkinClone.PrimaryPart.CFrame)
			
			local Fuse = SkinClone:FindFirstChild("Fuse")
			if Fuse then
				--print("Found Fuse")
				local Effect = getBombEffect(Skin)
				
				if Effect == nil then
					local BE1 = BombEffect1:Clone()
					local BE2 = BombEffect2:Clone()
					BE1.Parent = Fuse
					BE2.Parent = Fuse
				else
					local C1 = Effect:Clone()
					for _, v in pairs(C1:GetChildren()) do
						if v:IsA("ParticleEmitter") then
							v.Enabled = true
							v.Parent = Handle
						elseif v:IsA("Attachment") then
							v.Parent = Fuse
							for _, child in ipairs(v:GetChildren()) do
								if child:IsA("ParticleEmitter") then
									child.Enabled = true
								end
							end
						end 
					end
					
					C1:Destroy()
				end
			end
			
			for _, part in ipairs(SkinClone:GetChildren()) do
				--print("Got SkinClone")
				if part:IsA("BasePart") or part:IsA("MeshPart") then
					print("Base or Meshpart")
					part.Anchored = false
					part.CanCollide = false
					part.Parent = clone
					
					local WeldConstraint = Instance.new("WeldConstraint")
					WeldConstraint.Part0 = Handle
					WeldConstraint.Part1 = part
					WeldConstraint.Parent = Handle
					
				elseif part:IsA("Model") then
					--print("Model")
					for _, p in ipairs(part:GetChildren()) do
						if p:IsA("BasePart") or p:IsA("MeshPart") then
							p.Anchored = false
							p.CanCollide = false
							p.Parent = clone
							
							local WeldConstraint = Instance.new("WeldConstraint")
							WeldConstraint.Part0 = Handle
							WeldConstraint.Part1 = p
							WeldConstraint.Parent = Handle
						elseif p:IsA("Model") then
							for _, pp in ipairs(p:GetChildren()) do
								if pp:IsA("BasePart") or pp:IsA("MeshPart") then
									pp.Anchored = false
									pp.CanCollide = false
									pp.Parent = clone
									
									local WeldConstraint = Instance.new("WeldConstraint")
									WeldConstraint.Part0 = Handle
									WeldConstraint.Part1 = pp
									WeldConstraint.Parent = Handle
								end
							end
						end
					end
				end
				
			
			end
		end
	end
	
	local backpack = plr:WaitForChild("Backpack")
	clone.Parent = backpack
	clone.Parent = char
	
	task.wait(0.8)
	
	hitboxConns[mapName] = hitbox.Touched:Connect(function(touched)
		if touched.Name ~= "PlayerHitbox" then return end
		if bombs[mapName].active == false then 
			hitboxConns[mapName]:Disconnect()
			return
		end
		
		local ePlr = Plrs:GetPlayerFromCharacter(touched.Parent)
		if ePlr and ePlr ~= plr then
			local NewTeam = GetTeam:Invoke(ePlr, mapName)
			local OldTeam = GetTeam:Invoke(plr, mapName)
			
			if NewTeam == OldTeam or NewTeam == nil or OldTeam == nil then return end
			
			BombModule.GiveBomb(ePlr, mapName)
		end
	end)
	
	
end

BombModule.StartTimer = function(mapName)
	initMap(mapName)
	bombs[mapName].active = false
	
	if bombConns[mapName] then
		task.cancel(bombConns[mapName])
		bombConns[mapName] = nil
	end
	
	bombs[mapName].active = true
	bombs[mapName].time = 15
	
	bombConns[mapName] = task.spawn(function()
		while bombs[mapName].active do
			task.wait(1)
			bombs[mapName].time -= 1
			if bombs[mapName].time ~=  0 then
				local player = bombs[mapName].currentHolder
				if player and player.Character then
					local char = player.Character
					if char then
						local hrp = char:FindFirstChild("HumanoidRootPart")
						if hrp then
							SFXEventBindable:Fire(hrp, "BombBeep")
						end
					end
				end
			end
			
			local holder = bombs[mapName].currentHolder
			if holder and holder.Character then
				local cd = holder.Character:FindFirstChild("Countdown")
				if cd and cd:FindFirstChild("TextLabel") then
					cd.TextLabel.Text = bombs[mapName].time
				end
			end
			
			if bombs[mapName].time <= 3 then
				if holder and holder.Character then
					local cd = holder.Character:FindFirstChild("Countdown")
					if cd and cd:FindFirstChild("TextLabel") then
						cd.TextLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
					end
				end
			end
			
			if bombs[mapName].time <= 0 then
				if holder then
					cleanupCountdown(mapName)
					cleanupHighlight(mapName)
					bombExplode:Fire(holder)
					explode(holder)
					
					local lastHolder = bombs[mapName].lastHolder
					if lastHolder then
						PlayerStatsModule.Add(lastHolder, "Kills", 1)
						PlayerStatsModule.Add(lastHolder, "XP", 25)
						PlayerStatsModule.Add(lastHolder, "Money",  10)
					end
				end
				
				bombs[mapName].time = 15
				bombs[mapName].currentHolder = nil
				bombs[mapName].lastHolder = nil
				break
			end
		end
		bombConns[mapName] = nil
	end)
end

BombModule.Deactive = function(mapName)
	print("Deactive")
	initMap(mapName)
	bombs[mapName].active = false
	cleanupCountdown(mapName)
	cleanupHighlight(mapName)
	cleanupBomb(mapName)
	bombs[mapName].time = 15
	bombs[mapName].currentHolder = nil
	bombs[mapName].lastHolder = nil
	
	if hitboxConns[mapName] then
		hitboxConns[mapName]:Disconnect()
		print("Disconnected")
		hitboxConns[mapName] = nil
	end
end

BombModule.GetCurrent = function(mapName)
	return bombs[mapName] and bombs[mapName].currentHolder
end

Plrs.PlayerRemoving:Connect(function(player)
	bombPassCache[player] = nil
end)

return BombModule
