local SSS = game:GetService("ServerScriptService")
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local InventoryDataStore = DataStoreService:GetDataStore("InventoryDataStore")
local InventoryModule = require(SSS.Modules:WaitForChild("InventoryModule"))
local rs = game:GetService('ReplicatedStorage')
local LoadInv = rs:WaitForChild("LoadInv")
local GetInventory = rs:WaitForChild("GetInventory")
local EquipItem = rs:WaitForChild("EquipItem")
local CheckForEquipped = rs:WaitForChild("CheckForEquipped")
local Bombs = rs:WaitForChild("Bombs")
local Default = Bombs:WaitForChild("Default")

Players.PlayerAdded:Connect(function(player)
	
	local success, data = pcall(function()
		return InventoryDataStore:GetAsync(player.UserId)
	end)
	
	if success and data then
		InventoryModule.Set(player, data)
	else
		InventoryModule.Set(player, {})
		InventoryModule.Add(player, {Name = "Default", ItemType = "Skin", Description = "Bombs Away!", Equipped = true, Object = "Default", Rarity = "Common"})
	end
end)

Players.PlayerRemoving:Connect(function(player)
	local success, data = pcall(function()
		return InventoryModule.Get(player)
	end)
	
	if success and data then
		InventoryDataStore:SetAsync(player.UserId, data)
		--print(data)
	else
		warn("Failed to save inventory for player: " .. player.Name)
	end
end)

GetInventory.OnServerInvoke = function(player)
	return InventoryModule.Get(player)
end


EquipItem.OnServerEvent:Connect(function(player, item)
	InventoryModule.Equip(player, item)
end)

CheckForEquipped.OnServerInvoke = function(player, item)
	return InventoryModule.CheckForEquipped(player, item)
end

