local dataStoreService = game:GetService("DataStoreService")
local players = game:GetService("Players")
local replicatedStorage = game:GetService("ReplicatedStorage")

local nameCache = {}

local config = {
	{
		name = "Kills",
		store = dataStoreService:GetOrderedDataStore("KillsLeaderboard"),
		frame = replicatedStorage:WaitForChild("LeaderboardFrameKills"),
		holder = workspace:WaitForChild("LeaderBoardKills").GlobalLeaderboard.LeaderboardGUI.Main.Holder,
		stat = "Kills"
	},
	{
		name = "Wins",
		store = dataStoreService:GetOrderedDataStore("WinsLeaderboard"),
		frame = replicatedStorage:WaitForChild("LeaderboardFrameWins"),
		holder = workspace:WaitForChild("LeaderboardWins").GlobalLeaderboard.LeaderboardGUI.Main.Holder,
		stat = "Wins"
	},
	{
		name = "Kills",
		store = dataStoreService:GetOrderedDataStore("KillsLeaderboard"),
		frame = replicatedStorage:WaitForChild("LeaderboardFrameKills"),
		holder = workspace:WaitForChild("LeaderBoardKills2").GlobalLeaderboard.LeaderboardGUI.Main.Holder,
		stat = "Kills"
	},
	{
		name = "Wins",
		store = dataStoreService:GetOrderedDataStore("WinsLeaderboard"),
		frame = replicatedStorage:WaitForChild("LeaderboardFrameWins"),
		holder = workspace:WaitForChild("LeaderboardWins2").GlobalLeaderboard.LeaderboardGUI.Main.Holder,
		stat = "Wins"
	},
	{
		name = "Robux",
		store = dataStoreService:GetOrderedDataStore("RobuxSpentLeaderboard"),
		frame = replicatedStorage:WaitForChild("LeaderboardFrameSpent"),
		holder = workspace:WaitForChild("DonationLeaderboard").GlobalLeaderboard.LeaderboardGUI.Main.Holder,
		stat = "Spent"
	}
	
}

local function playerExists(holder, username)
	for _, child in pairs(holder:GetChildren()) do
		local playerLabel = child:FindFirstChild("Player")
		if playerLabel and playerLabel.Text == username then
			return true
		end
	end
	return false
end

local function createEntry(cfg, username, value, rank)
	local frame = cfg.frame:Clone()
	frame.Player.Text = username
	frame[cfg.stat].Text = value
	frame.Rank.Text = "#" .. rank
	frame.Parent = cfg.holder
end

local function updateLeaderboard(cfg)
	local success, err = pcall(function()
		local data = cfg.store:GetSortedAsync(false, 100)
		local page = data:GetCurrentPage()
		
		local displayedRank = 1
		for _, entry in ipairs(page) do
			local userId = tonumber(entry.key)
			if not userId then continue end
			
			local username = nameCache[userId]
			if not username then
				local nameSuccess, result = pcall(function()
					return players:GetNameFromUserIdAsync(userId)
				end)
				if not nameSuccess then continue end
				nameCache[userId] = result
				username = result
			end
			
			if not playerExists(cfg.holder, username) and entry.value then
				createEntry(cfg, username, entry.value, displayedRank)
				displayedRank += 1
			end
		end
	end)
	
	if not success then warn("[Leaderboard] " .. cfg.name .. ": " .. tostring(err)) end
end

local savedStores = {}

local function savePlayerStats()
	for _, player in pairs(players:GetPlayers()) do
		local leaderstats = player:FindFirstChild("leaderstats")
		if not leaderstats then continue end
		local uid = player.UserId

		for _, cfg in ipairs(config) do
			local storeKey = cfg.name
			if savedStores[storeKey] then continue end

			local stat = leaderstats:FindFirstChild(cfg.stat)
			if stat then
				pcall(function()
					cfg.store:SetAsync(uid, stat.Value)
				end)
			end
		end

		savedStores = {}
	end
end

local function clearHolders()
	for _, cfg in ipairs(config) do
		for _, frame in pairs(cfg.holder:GetChildren()) do
			if frame:IsA("Frame") then
				frame:Destroy()
			end
		end
	end
end

while true do
	savePlayerStats()
	clearHolders()
	
	for _, cfg in ipairs(config) do
		updateLeaderboard(cfg)
	end
	
	task.wait(60)
end