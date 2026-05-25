local players = game:GetService("Players")
local player = players.LocalPlayer
local rs = game:GetService("ReplicatedStorage")
local playerGui = player:WaitForChild("PlayerGui")
local HUD = playerGui:WaitForChild("HUD")
local MoneyCounter = HUD.Frame:WaitForChild("MoneyCounter")
local MoneyChange = rs:WaitForChild("MoneyChange")

MoneyCounter.Parent.Visible = true

MoneyChange.OnClientEvent:Connect(function(Money)
	if Money ~= nil then
		MoneyCounter.Text = "$" .. Money
	end
end)