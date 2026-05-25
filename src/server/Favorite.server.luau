--local DataStoreService = game:GetService("DataStoreService")
--local FavoriteDataStore = DataStoreService:GetDataStore("FavoriteDataStore")
--local players = game:GetService("Players")
--local rs = game:GetService("ReplicatedStorage")
--local FavoriteEvent = rs:WaitForChild("FavoriteEvent")

--local FavoritedTable = {}

--players.PlayerAdded:Connect(function(player)
--	local success, hasFavorited = pcall(function()
--		return FavoriteDataStore:GetAsync(player.UserId)
--	end)
--	if not success or hasFavorited == nil then
--		hasFavorited = false
--	end
--	FavoritedTable[player.UserId] = hasFavorited
--	FavoriteEvent:FireClient(player, hasFavorited)
--end)

--FavoriteEvent.OnServerEvent:Connect(function(player, value)
--	FavoritedTable[player.UserId] = value
--end)

--players.PlayerRemoving:Connect(function(player)
--	local value = FavoritedTable[player.UserId]
--	FavoritedTable[player.UserId] = nil
--	local success = pcall(function()
--		return FavoriteDataStore:SetAsync(player.UserId, value)
--	end)
--end)
