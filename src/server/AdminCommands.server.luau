local rs = game:GetService('ReplicatedStorage')
local AdminCommand = rs:WaitForChild("AdminCommand")
local Players = game:GetService("Players")
local SSS = game:GetService("ServerScriptService")
local BombModule = require(SSS.Modules:WaitForChild("BombModule"))
local PlayerStatsModule = require(SSS.Modules:WaitForChild("PlayerStatsModule"))
local TimeoutModule = require(SSS.Modules:WaitForChild("TimeoutModule"))
local GetMap = rs:WaitForChild("GetMap")
local WarningHighlight = rs.Gui:WaitForChild("WarningHighlight")
local GamblingModule = require(SSS.Modules:WaitForChild("GamblingModule"))
local InventoryModule = require(SSS.Modules:WaitForChild("InventoryModule"))
local Announce = rs:WaitForChild("Announce")
local Notify = rs:WaitForChild("Notify")

local Admins = {
	["Oniqkz"] = true,
	["TheRealCheeseNRGL"] = true,
	["KiddyParkerz"] = true,
	["Toss_Play"] = true,
}

local function CheckAdmin(player)
	return Admins[player.Name]
end

AdminCommand.OnServerEvent:Connect(function(player, command)
			
	if not CheckAdmin(player) then return end
--	print('c1')
	if not command then return end
--	print('c2')
	if command == nil or command == "" then return end
--	print('c3')
	
	local args = string.split(command, " ")
	
	if args[1]:lower() == "notify" then
		local message = table.concat(args, " ", 3)
		print(message)

		if args[2]:lower() == "server" then
			--print("server")
			for _, Nplayer in ipairs(Players:GetPlayers()) do
				Announce:FireClient(Nplayer, message)
			end
		else
			--print("other")
			local MessagingPlayer = args[2]
			for _, player in ipairs(Players:GetPlayers()) do
				if player.Name == MessagingPlayer then
					Announce:FireClient(player, message)
				end
			end
		end
		
		return
	elseif args[1]:lower() == "bomb" then
		local name = args[2]
		local player = Players:FindFirstChild(name)
		if player then
			local Map = GetMap:Invoke(player)
			if Map then
				BombModule.GiveBomb(player, Map)
			end
		end
	elseif args[1]:lower() == "kick" then
		local name = args[2]
		local player = Players:FindFirstChild(name)
		if player then
			player:Kick("You have been kicked by an admin.")
		end
	elseif args[1]:lower() == "clear" then
		local name = args[2]
		local player = Players:FindFirstChild(name)
		if player then
			InventoryModule.Clear(player)
		end
	end
	
	
	local name = args[3]
	if not name then return end
--	print("c4")
	local SelectedPlayer = Players:FindFirstChild(name)
	if not SelectedPlayer then return end
--	print("c5")
	
	if args[1]:lower() == "add" then
		local stat = args[2]:lower()
		if stat == "level" then
			local amount = tonumber(args[4])
			if SelectedPlayer and amount then
				PlayerStatsModule.Add(SelectedPlayer, "Level", amount)
				print("Added Level")
			end
		elseif stat == "xp" then
			local amount = tonumber(args[4])
			if SelectedPlayer and amount then
				PlayerStatsModule.Add(SelectedPlayer, "XP", amount)
			end
		elseif stat == "wins" then
			local amount = tonumber(args[4])
			if SelectedPlayer and amount then
				PlayerStatsModule.Add(SelectedPlayer, "Wins", amount)
			end
		elseif stat == "kills" then
			local amount = tonumber(args[4])
			if SelectedPlayer and amount then
				PlayerStatsModule.Add(SelectedPlayer, "Kills", amount)
			end
		elseif stat == "streak" then
			local amount = tonumber(args[4])
			if SelectedPlayer and amount then
				PlayerStatsModule.Add(SelectedPlayer, "Streak", amount)
			end
		elseif stat == "timeout" then
			local amount = tonumber(args[4])
			if SelectedPlayer and amount then
				TimeoutModule.Timeout(SelectedPlayer, amount)
				local TimeLeft = TimeoutModule.CheckTime(SelectedPlayer)
				if TimeLeft > 0 then
					local char = SelectedPlayer.Character
					if char then
						local clone = WarningHighlight:Clone()
						clone.Parent = char
					end
				end
			end
		elseif stat == "money" then
			local amount = tonumber(args[4])
			if SelectedPlayer and amount then
				PlayerStatsModule.Add(SelectedPlayer, "Money", amount)
			end
		end
	elseif args[1]:lower() == "give" then
		local category= args[2]:lower()
		if category == "skin" then
			local NewName = table.concat(args, " ", 4)
			local item = GamblingModule.GetItem(NewName)
			if item then
				local Inventory = InventoryModule.Get(SelectedPlayer)
				for _, invItem in pairs(Inventory) do
					if invItem.Name == item.Name then
						print("player already has this item")
						return
					end
				end
				
				Notify:FireClient(SelectedPlayer, item.Name, item.Rarity)
				InventoryModule.Add(SelectedPlayer, item)
				
			end
		end
	end
	
end)
