local rs = game:GetService("ReplicatedStorage")
local codeEvent = rs:WaitForChild("CodeEvent")
local DataStoreService = game:GetService('DataStoreService')
local codeDataStore = DataStoreService:GetDataStore("CodeDataStore")
local players = game:GetService("Players")
local PlayerStatModule = require(game:GetService("ServerScriptService").Modules:WaitForChild("PlayerStatsModule"))
local announce = rs:WaitForChild("Announce")
local Group = 7571440

local claimedcodes = {}

local codes = {
	["release!"] = {Type = "Money", Value = 1000}
}

local function Reward(player, reward)
	if reward.Type == "Money" then
		PlayerStatModule.Add(player, "Money", reward.Value)
		announce:FireClient(player, "You claimed $" .. reward.Value .. "!", Color3.new(0, 1, 0))
	elseif reward.Type == "XP" then
		PlayerStatModule.Add(player, "XP", reward.Value)
		announce:FireClient(player, "You claimed " .. reward.Value .. " XP!", Color3.new(0, 1, 0))
	end
	
end

players.PlayerAdded:Connect(function(player)
	local success, data = pcall(function()
		return codeDataStore:GetAsync(player.UserId)
	end)
	
	if success and data then
--		print(data)
		if data == true then
			data = {}
		end
		claimedcodes[player] = data
	elseif not success then
		player:Kick("You have been kicked to preserve data, attempt to contact a developer if the issue continues.")
	elseif success and not data then
		claimedcodes[player] = {}
	end
end)

players.PlayerRemoving:Connect(function(player)
	local data = claimedcodes[player]
	claimedcodes[player] = nil
	if data then
		codeDataStore:SetAsync(player.UserId, data)
	end
end)

codeEvent.OnServerEvent:Connect(function(player, code)
	if player:IsInGroupAsync(Group) then
		local NonsensitiveCode = code:lower()
		for _, v in pairs(claimedcodes[player]) do
			if v == NonsensitiveCode then
				codeEvent:FireClient(player, "AlreadyClaimed")
				announce:FireClient(player, "You have already claimed this code!", Color3.new(1, 0, 0))
				return
			end
		end
		
		if codes[NonsensitiveCode] then
			print(claimedcodes[player])
			Reward(player, codes[NonsensitiveCode])
			table.insert(claimedcodes[player], NonsensitiveCode)
			codeEvent:FireClient(player, "Success")
			codeDataStore:SetAsync(player.UserId, claimedcodes[player])
		else
			codeEvent:FireClient(player, "Invalid")
		end
	else
		announce:FireClient(player, "You must join the group to redeem codes!", Color3.new(1, 0, 0))
	end
	
end)