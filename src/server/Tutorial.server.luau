local DataStoreService = game:GetService("DataStoreService")
local playerDataStore = DataStoreService:GetDataStore("TutorialData")
local rs = game:GetService("ReplicatedStorage")
local TutorialEvent = rs:WaitForChild("TutorialEvent")
local TutorialEventBindable = rs:WaitForChild("TutorialEventBindable")
local SSS = game:GetService("ServerScriptService")
local TutorialModule = require(SSS.Modules:WaitForChild("TutorialModule"))

game.Players.PlayerAdded:Connect(function(player)
	if not TutorialModule.hasCompleted(player) then
		TutorialModule.start(player)
	else
		print(player.Name .. " has already completed the tutorial. Skipping.")
	end
end)


