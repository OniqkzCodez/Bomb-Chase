local InventoryModule = {}

local inventory = {}

local rs = game:GetService('ReplicatedStorage')
local LoadInv = rs:WaitForChild("LoadInv")
local AddItem = rs:WaitForChild("AddItem")
local Bombs = rs:WaitForChild("Bombs")
local Default = Bombs:WaitForChild("Default")

local players = game:GetService("Players")
local SFXEvent = rs:WaitForChild("SFXEvent")

InventoryModule.Set = function(player, data)
	inventory[player] = data
	--print(inventory[player])
	
	for _, item in ipairs(inventory[player]) do
		if item.Equipped == nil then
			item.Equipped = false
		end
		
		if item.Description == nil then
			item.Description = "Bugged please report"
		end
		
		--Oniqkz here! I'm setting item.Description to "Bugged please report" in case we forget any descriptions.
		--When that happens we can get the name of the item and set the description below. Have a good one!
		
		if item.Description == "Bugged please report" then
			if item.Name == "Default" then
				item.Description = "Bombs Away!"
			end
		end
		
		if item.Name == "Default" or item.Object == nil then
			item.Object = "Default"
		end
		
		if item.Name == "Default" and item.Rarity == nil then
			item.Rarity = "Common"
		end
		
		if item.Name == "Pumpkin Lantern" then
			item.Name = "Pumpkin"
			item.Object = "Pumpkin Lantern"
		end
	end
	
	LoadInv:FireClient(player, "Skin", inventory[player])
end

InventoryModule.Get = function(player)
	--print(inventory[player])
	return inventory[player]
end

InventoryModule.Add = function(player, item)
	if inventory[player] then
		table.insert(inventory[player], item)
		AddItem:FireClient(player, item)
	end
end

InventoryModule.Clear = function(player)
	inventory[player] = {}
end

InventoryModule.Equip = function(player, item)
--	print(item)
	if inventory[player] then
		for _, invItem in ipairs(inventory[player]) do
			if invItem.Name == item then
				if invItem.Equipped == true then
					invItem.Equipped = true
					SFXEvent:FireClient(player, "InventorySelect")
				else
					invItem.Equipped = true
					SFXEvent:FireClient(player, "Select")
				end
			else
				invItem.Equipped = false
			end
		end
	end
end

InventoryModule.CheckForEquipped = function(player, itemName)
	--print(itemName)
	if inventory[player] then
		for _, invItem in ipairs(inventory[player]) do
			if invItem.Name == itemName then
				--print(invItem.Name)
				--print(invItem.Equipped)
				return invItem.Equipped
			end
		end
	end
	
	return nil
end

InventoryModule.GetEquipped = function(player, Type)
	if inventory[player] then
		for _, invItem in ipairs(inventory[player]) do
			if invItem.Equipped == true and invItem.ItemType == Type then
				return invItem.Object
			end
		end
	end
	return nil
end

players.PlayerRemoving:Connect(function(player)
	inventory[player] = nil
end)

return InventoryModule
