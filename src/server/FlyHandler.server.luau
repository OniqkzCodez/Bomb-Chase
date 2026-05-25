--local Players = game:GetService("Players")
--local RS = game:GetService("ReplicatedStorage")

--local Remote = RS:WaitForChild("RemoteEvents"):WaitForChild("FlyRemote")
--local CraterModule = require(RS.Modules:WaitForChild("CraterModule"))

--local PlayerCooldowns = {}
--local ToolConfigCache = {}

--setmetatable(PlayerCooldowns, {__mode = "k"})
--setmetatable(ToolConfigCache, {__mode = "k"})

--local PROTECTED_NAMES = {
--	["Baseplate"] = false,
--	["SpawnLocation"] = true,
--	["Terrain"] = true
--}

--local function getToolConfig(tool)
--	if ToolConfigCache[tool] then return ToolConfigCache[tool] end
--	if not tool:IsA("Tool") then return nil end
--	if tool.Name ~= "Fly" then return nil end
	
--	local config = {
--		CraterCooldown = 0
--	}
	
--	local configFolder = tool:FindFirstChild("Configuration")
--	if configFolder then
--		config.CraterCooldown = configFolder:FindFirstChild("CraterCooldown") 
--			and configFolder.CraterCooldown.Value or 0
--	end
	
--	ToolConfigCache[tool] = config
--	tool.Destroying:Connect(function() ToolConfigCache[tool] = nil end)
--	return config
--end

--local function isPartProtected(part)
--	return CraterModule.IsProtected(part)
--end

--local function handleCrater(player, hitPos, hitNormal, hitPart, impactSpeed)
--	local char = player.Character
--	if not char then return end
	
--	local tool = char:FindFirstChildOfClass("Tool")
--	if not tool then return end
	
--	local config = getToolConfig(tool)
--	if not config then return end
	
--	if typeof(hitPos) ~= "Vector3" then return end
--	if typeof(hitNormal) ~= "Vector3" then return end
--	if typeof(impactSpeed) ~= "number" then impactSpeed = 50 end
	
--	impactSpeed = math.clamp(impactSpeed, 0, 300)
	
--	local actualPart = nil
--	if typeof(hitPart) == "Instance" and hitPart:IsA("BasePart") then
--		actualPart = hitPart
--	end
	
--	if actualPart and isPartProtected(actualPart) then
--		actualPart = nil
--	end
	
--	CraterModule.CreateCrater(hitPos, hitNormal, actualPart, impactSpeed, 0.375)
--end

--Remote.OnServerEvent:Connect(handleCrater)

--Players.PlayerRemoving:Connect(function(player)
--	PlayerCooldowns[player] = nil
--end)
