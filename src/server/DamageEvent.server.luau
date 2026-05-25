local replicatedStorage = game:GetService("ReplicatedStorage")

local damageEvent = replicatedStorage.DamageEvent
local debounce = {}

local damageTypes = {
	Normal = 5,
	DoubleDamage = 10,
	HighDamage = 20,
	Instakill = math.huge,
}

local function applyDamage(player, damageType)
	if debounce[player] then return end
	
	local damage = tonumber(damageType) or damageTypes[damageType] or damageTypes.Normal
	local character = player.Character
	if not character then return end
	
	local humanoid = character:FindFirstChild("Humanoid")
	if not humanoid then return end
	
	if damage > 0 then
		debounce[player] = true
		task.delay(0.1, function() debounce[player] = nil end)
	end
	
	humanoid:TakeDamage(damage)
end

damageEvent.OnServerEvent:Connect(applyDamage)