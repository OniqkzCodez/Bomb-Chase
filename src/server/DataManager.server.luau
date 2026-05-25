local players = game:GetService("Players")
local serverScriptService = game:GetService("ServerScriptService")
local dataStoreService = game:GetService("DataStoreService")
local replicatedStorage = game:GetService("ReplicatedStorage")

local profileStore = require(serverScriptService.Packages:WaitForChild("ProfileStore"))
local playerStatsModule = require(serverScriptService.Modules:WaitForChild("PlayerStatsModule"))
local timeoutModule = require(serverScriptService.Modules:WaitForChild("TimeoutModule"))

local oldStores = {
	Level = dataStoreService:GetOrderedDataStore("Level"),
	XP = dataStoreService:GetOrderedDataStore("XP"),
	Wins = dataStoreService:GetOrderedDataStore("Wins"),
	Kills = dataStoreService:GetOrderedDataStore("Kills"),
	Streak = dataStoreService:GetOrderedDataStore("Streak"),
	Timeout = dataStoreService:GetDataStore("Timeouts"),
	WinsKills = dataStoreService:GetDataStore("WinsKills"),
}

local playerDataTemplate = {
	Level = 1,
	XP = 0,
	Wins = 0,
	Kills = 0,
	Streak = 0,
	Timeout = 0,
	Migrated = false,
	Settings = { Trees = true, Shadows = true, Studs = true, Time = true, Snow = false, Music = true},
	Money = 0,
}

local playerProfileStore = profileStore.New("PlayerData", playerDataTemplate)
local profiles = {}

local bindables = replicatedStorage:WaitForChild("Bindables")
local settingsLoaded = bindables:WaitForChild("SettingsLoaded")
local updateSettings = bindables:WaitForChild("UpdateSettings")

local function getProfile(player)
	return profiles[player]
end

local function tryGetAsync(store, key)
	local success, data = pcall(function()
		return store:GetAsync(key)
	end)
	return success and data or nil
end

local function migrateNumericStat(profile, statName, oldValue)
	if oldValue and oldValue > profile.Data[statName] then
		profile.Data[statName] = oldValue
	end
end

local function migrateOldData(player, profile)
	if profile.Data.Migrated then return end

	local userId = player.UserId

	migrateNumericStat(profile, "Level", tryGetAsync(oldStores.Level, userId))
	migrateNumericStat(profile, "XP", tryGetAsync(oldStores.XP, userId))
	migrateNumericStat(profile, "Streak", tryGetAsync(oldStores.Streak, userId))

	local oldWins = tryGetAsync(oldStores.Wins, userId)
	local oldWinsKills = tryGetAsync(oldStores.WinsKills, userId .. "_Wins")
	local bestWins = math.max(oldWins or 0, oldWinsKills or 0, profile.Data.Wins)
	if bestWins > profile.Data.Wins then
		profile.Data.Wins = bestWins
	end

	local oldKills = tryGetAsync(oldStores.Kills, userId)
	local oldKillsWK = tryGetAsync(oldStores.WinsKills, userId .. "_Kills")
	local bestKills = math.max(oldKills or 0, oldKillsWK or 0, profile.Data.Kills)
	if bestKills > profile.Data.Kills then
		profile.Data.Kills = bestKills
	end

	local oldTimeout = tryGetAsync(oldStores.Timeout, userId)
	if oldTimeout and oldTimeout > 0 then
		profile.Data.Timeout = oldTimeout
	end

	profile.Data.Migrated = true
end

local function setupLeaderstats(player, profile)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local wins = Instance.new("IntValue")
	wins.Name = "Wins"
	wins.Value = profile.Data.Wins
	wins.Parent = leaderstats

	local kills = Instance.new("IntValue")
	kills.Name = "Kills"
	kills.Value = profile.Data.Kills
	kills.Parent = leaderstats
end

updateSettings.Event:Connect(function(player, newSettings)
	local profile = profiles[player]
	if not profile or not profile.Data.Settings then return end
	if type(newSettings) ~= "table" then return end

	for key, value in pairs(newSettings) do
		if profile.Data.Settings[key] ~= nil then
			profile.Data.Settings[key] = value
		end
	end
end)

local function onPlayerAdded(player)
	local profile = playerProfileStore:StartSessionAsync(tostring(player.UserId), {
		Cancel = function()
			return player.Parent ~= players
		end,
	})

	if not profile then
		player:Kick("Failed to load data. Please rejoin.")
		return
	end

	profile.OnSessionEnd:Connect(function()
		profiles[player] = nil
		player:Kick("Session ended. Please rejoin.")
	end)

	if player.Parent ~= players then
		profile:EndSession()
		return
	end

	profile:Reconcile()
	profile:AddUserId(player.UserId)
	migrateOldData(player, profile)
	profiles[player] = profile

	settingsLoaded:Fire(player, profile.Data.Settings)

	playerStatsModule.Init(player, profile)
	timeoutModule.Init(player, profile)
	setupLeaderstats(player, profile)
end

local function onPlayerRemoving(player)
	playerStatsModule.Cleanup(player)
	timeoutModule.Cleanup(player)
	local profile = profiles[player]
	if profile then
		profile:EndSession()
		profiles[player] = nil
	end
end

players.PlayerAdded:Connect(onPlayerAdded)
players.PlayerRemoving:Connect(onPlayerRemoving)

for _, player in ipairs(players:GetPlayers()) do
	task.spawn(onPlayerAdded, player)
end