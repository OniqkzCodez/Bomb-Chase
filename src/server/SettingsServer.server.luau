local replicatedStorage = game:GetService("ReplicatedStorage")

local settingsRemote = replicatedStorage:WaitForChild("SettingsRemote")
local bindables = replicatedStorage:WaitForChild("Bindables")
local settingsLoaded = bindables:WaitForChild("SettingsLoaded")
local updateSettings = bindables:WaitForChild("UpdateSettings")

settingsLoaded.Event:Connect(function(player, settings)
	settingsRemote:FireClient(player, settings)
end)

settingsRemote.OnServerEvent:Connect(function(player, newSettings)
	if type(newSettings) == "table" then
		updateSettings:Fire(player, newSettings)
	end
end)