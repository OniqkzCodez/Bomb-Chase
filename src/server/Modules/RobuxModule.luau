local RobuxModule = {}

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RobuxSpentStore = DataStoreService:GetOrderedDataStore("RobuxSpentLeaderboard")
local Spent = {}
local Receipts = {}

Players.PlayerAdded:Connect(function(player)
	local success, data = pcall(function()
		return RobuxSpentStore:GetAsync(player.UserId)
	end)

	if success and data then
		Spent[player] = data
	else
		Spent[player] = 0
	end
	
	Receipts[player] = {}
end)

Players.PlayerRemoving:Connect(function(player)
	local data = Spent[player]
	Spent[player] = nil
	Receipts[player] = nil
	if data then
		local success, err = pcall(function()
			return RobuxSpentStore:SetAsync(player.UserId, data)
		end)
		if not success then
			warn("Failed to save RobuxSpent for", player.Name, ":", err)
		end
	end
end)

RobuxModule.GetSpent = function(player)
	return Spent[player] or 0
end

RobuxModule.AddReceipt = function(player, Receipt)
	for _, receipt in Receipts[player] do
		if receipt == Receipt.PurchaseId then
			return true
		end
	end
	
	table.insert(Receipts[player], Receipt.PurchaseId)
	Spent[player] += Receipt.CurrencySpent
	print(Receipt.CurrencySpent)
	
	RobuxSpentStore:SetAsync(player.UserId, Spent[player])
	return false
end



return RobuxModule
