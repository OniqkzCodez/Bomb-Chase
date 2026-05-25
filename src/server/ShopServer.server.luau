local rs = game:GetService("ReplicatedStorage")
local players = game:GetService("Players")
local SSS = game:GetService("ServerScriptService")
local GamblingModule = require(SSS.Modules:WaitForChild("GamblingModule"))
local Purchase = rs:WaitForChild("Purchase")
local PlayerStatsModule = require(SSS.Modules:WaitForChild("PlayerStatsModule"))
local InventoryModule = require(SSS.Modules:WaitForChild("InventoryModule"))
local PityDataStore = game:GetService("DataStoreService"):GetDataStore("PityDataStore")
local Notify = rs:WaitForChild("Notify")
local MarketPlaceService = game:GetService("MarketplaceService")
local Announce = rs:WaitForChild("Announce")
local RobuxModule = require(SSS.Modules:WaitForChild("RobuxModule"))
local Inspect = rs:WaitForChild("Inspect")

local SFXEvent = rs:WaitForChild("SFXEvent")

local devProducts = {
	[3535107141] = 500,
	[3532771197] = 1000,
	[3535106398] = 2500,
	[3533247978] = 5000
}

players.PlayerAdded:Connect(function(player)
	local success, data = pcall(function()
		return PityDataStore:GetAsync(player.UserId)
	end)
	
	if success and data then
		GamblingModule.SetPity(player, data)
	elseif success and not data then
		GamblingModule.SetPity(player, player.UserId, 0)
	else
		warn("Failed to load pity for player: " .. player.Name)
	end
end)

players.PlayerRemoving:Connect(function(player)
	local success, data = pcall(function()
		return GamblingModule.GetPity(player)
	end)
	
	if success and data then
		PityDataStore:SetAsync(player.UserId, data)
	elseif success and not data then
		PityDataStore:SetAsync(player.UserId, 0)
	else
		warn("Failed to save pity for player: " .. player.Name)
	end
end)

Purchase.OnServerEvent:Connect(function(player, banner)
	local Money = PlayerStatsModule.Get(player, "Money")
	local Pity = GamblingModule.GetPity(player)
	--print(Money)
	if banner == "SkinBanner" then
		local GotAll = GamblingModule.CheckForAll(player, "SkinBanner")
		if GotAll == true then
			Announce:FireClient(player, "What the... We weren't expecting you to get all the skins. Well congrats dude!")
			return
		end
		
		if Money and Money >= 100 then
			PlayerStatsModule.Subtract(player, "Money", 100)
			if Pity < 49 then
				local Item = GamblingModule.Roll(banner)
				local Inventory = InventoryModule.Get(player)
				local finished = GamblingModule.RollAnimation(player, Item, banner)
				if finished then
					print("Finished2")
					for _, invItem in pairs(Inventory) do
						if invItem.Name == Item.Name then
							print("player rolled duplicate, returning half the price of the box.")
							GamblingModule.IncreasePity(player, 1)
							if Item.Rarity ~= "Legendary" then
								PlayerStatsModule.Add(player, "Money", 50)
								Notify:FireClient(player, Item.Name, "duplicate", 50)
							else
								PlayerStatsModule.Add(player, "Money", 250)
								GamblingModule.SetPity(player, 0)
								Notify:FireClient(player, Item.Name, "duplicate", 250)
							end
							return
						end
					end
					
					if Item.Rarity ~= "Legendary" then
						GamblingModule.IncreasePity(player, 1)
					else
						GamblingModule.SetPity(player, 0)
					end
					
					Notify:FireClient(player, Item.Name, Item.Rarity)

					InventoryModule.Add(player, Item)
				end
				
			else
				local Item = GamblingModule.RollPity(banner)
				local Inventory = InventoryModule.Get(player)
				local finished = GamblingModule.RollAnimation(player, Item, banner)
				if finished then
					for _, invItem in pairs(Inventory) do
						if invItem.Name == Item.Name then
							print("player rolled duplicate, returning half the price of the box.")
							PlayerStatsModule.Add(player, "Money", 250)
							GamblingModule.SetPity(player, 0)
							Notify:FireClient(player, Item.Name, "duplicate", 250)
							return
						end
					end
				end
				
				GamblingModule.SetPity(player, 0)
				
				Notify:FireClient(player, Item.Name, Item.Rarity)
				
				InventoryModule.Add(player, Item)
			end
		end
	elseif banner == "LimitedBanner" then
		
		
		local GotAll = GamblingModule.CheckForAll(player, "LimitedBanner")
		
		if GotAll == true then
			Announce:FireClient(player, "What the... We weren't expecting you to get all the skins. Well congrats dude!")
			return
		end
		
		if Money and Money >= 500 then
			PlayerStatsModule.Subtract(player, "Money", 500)
			
			local Item = GamblingModule.Roll(banner)
			local Inventory = InventoryModule.Get(player)
			
			local finished = GamblingModule.RollAnimation(player, Item, banner)
			if finished then
				for _, invItem in pairs(Inventory) do
					if invItem.Name == Item.Name then
						print("player rolled duplicate, returning half the price of the box.")
						if Item.Rarity ~= "Legendary" then
							PlayerStatsModule.Add(player, "Money", 250)
							Notify:FireClient(player, Item.Name, "duplicate", 250)
						else
							PlayerStatsModule.Add(player, "Money", 1250)
							Notify:FireClient(player, Item.Name, "duplicate", 1250)
						end
						return
					end
				end

				Notify:FireClient(player, Item.Name, Item.Rarity)

				InventoryModule.Add(player, Item)
			end
		end
	end
end)

MarketPlaceService.ProcessReceipt = function(receiptInfo)
	print("Receipt Recieved")
	local player = players:GetPlayerByUserId(receiptInfo.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	
	local AlreadyBought = RobuxModule.AddReceipt(player, receiptInfo)
	
	if AlreadyBought == true then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	
	SFXEvent:FireClient(player, "BuyGamepass")
	for productId, amount in pairs(devProducts) do
		if productId == receiptInfo.ProductId then
			print("Product Found")
			PlayerStatsModule.PurchasedMoney(player, amount)
		end
		
	end
	
	return Enum.ProductPurchaseDecision.NotProcessedYet
	
end

Inspect.OnServerEvent:Connect(function(player, banner)
	local Value = GamblingModule.CheckMissing(player, banner)
	if Value then
		if Value > 1 then
			Announce:FireClient(player, "You are still missing " .. Value  .. " bombs from this banner.")
		elseif Value == 1 then
			Announce:FireClient(player, "You are still missing 1 bomb from this banner.")
		else
			Announce:FireClient(player, "Congrats! You have all the skins from this banner.")
		end
	end
end)