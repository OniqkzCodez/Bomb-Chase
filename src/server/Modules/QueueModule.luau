local QueueModule = {}

local queues = {}
local playerLookup = {}

local function initMap(mapName)
	if not queues[mapName] then
		queues[mapName] = {Team1 = {}, Team2 = {}}
	end
end

QueueModule.RemoveFromQueue = function(plr)
	local info = playerLookup[plr]
	if not info then return end
	local team = queues[info.map] and queues[info.map][info.team]
	if team then
		local idx = table.find(team, plr)
		if idx then table.remove(team, idx) end
	end
	playerLookup[plr] = nil
end

QueueModule.AddToQueue = function(plr, team, mapName)
	initMap(mapName)
	QueueModule.RemoveFromQueue(plr)
	
	local targetTeam = team == "Left" and "Team1" or "Team2"
	table.insert(queues[mapName][targetTeam], plr)
	playerLookup[plr] = {map = mapName, team = targetTeam}
end

QueueModule.GetQueue = function(mapName)
	initMap(mapName)
	return queues[mapName].Team1, queues[mapName].Team2
end

QueueModule.CheckExisting = function(plr)
	return playerLookup[plr] ~= nil
end

QueueModule.GetPlayerTeam = function(plr, mapName)
	local info = playerLookup[plr]
	if info and info.map == mapName then return info.team end
	return nil
end

QueueModule.ClearQueue = function(mapName)
	initMap(mapName)
	for _, plr in ipairs(queues[mapName].Team1) do playerLookup[plr] = nil end
	for _, plr in ipairs(queues[mapName].Team2) do playerLookup[plr] = nil end
	queues[mapName].Team1 = {}
	queues[mapName].Team2 = {}
end

QueueModule.AddMap = function(mapName)
	initMap(mapName)
end

return QueueModule
