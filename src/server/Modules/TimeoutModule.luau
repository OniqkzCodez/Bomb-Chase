local TimeoutModule = {}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local untimed = ReplicatedStorage:WaitForChild("Untimed")

local playerProfiles = {}
local timeoutThreads = {}

local function startCountdown(player)
	local profile = playerProfiles[player]
	if not profile then return end
	
	if timeoutThreads[player] then
		task.cancel(timeoutThreads[player])
	end
	
	timeoutThreads[player] = task.spawn(function()
		while profile.Data.Timeout > 0 do
			task.wait(1)
			profile.Data.Timeout = profile.Data.Timeout - 1
			if profile.Data.Timeout <= 0 then
				profile.Data.Timeout = 0
				timeoutThreads[player] = nil
				untimed:Fire(player)
				break
			end
		end
	end)
end

TimeoutModule.Init = function(player, profile)
	playerProfiles[player] = profile
	if profile.Data.Timeout > 0 then
		startCountdown(player)
	end
end

TimeoutModule.Cleanup = function(player)
	if timeoutThreads[player] then
		task.cancel(timeoutThreads[player])
		timeoutThreads[player] = nil
	end
	playerProfiles[player] = nil
end

TimeoutModule.Timeout = function(player, time)
	local profile = playerProfiles[player]
	if profile then
		profile.Data.Timeout = profile.Data.Timeout + time
		startCountdown(player)
	end
end

TimeoutModule.CheckTime = function(player)
	local profile = playerProfiles[player]
	if profile then
		return profile.Data.Timeout
	end
	
	local attempts = 0
	while not playerProfiles[player] and attempts < 50 do
		task.wait(0.1)
		attempts = attempts + 1
	end
	
	profile = playerProfiles[player]
	return profile and profile.Data.Timeout or 0
end

TimeoutModule.SetTime = function(player, time)
	local profile = playerProfiles[player]
	if profile then
		profile.Data.Timeout = time
		if time > 0 then
			startCountdown(player)
		end
	end
end

return TimeoutModule
