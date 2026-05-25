local button = script.Parent
local rs = game:GetService("ReplicatedStorage")
local AdminCommand = rs:WaitForChild("AdminCommand")
local players = game:GetService("Players")
local player = players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")
local AdminPanel = PlayerGui:WaitForChild("AdminPanel")

local Textbox = AdminPanel.Frame:WaitForChild("TextBox")
local rs = game:GetService("ReplicatedStorage")
local AdminCommand = rs:WaitForChild("AdminCommand")
local OpenAdminBar = rs:WaitForChild("OpenAdminBar")
local player = game.Players.LocalPlayer

local Admins = {
	["Oniqkz"] = true,
	["TheRealCheeseNRGL"] = true,
	["KiddyParkerz"] = true,
	["Toss_Play"] = true
}

local function CheckAdmin(player)
	return Admins[player.Name]
end

Textbox.FocusLost:Connect(function()
	local command = Textbox.Text
	AdminCommand:FireServer(command)
	Textbox.Text = ""
end)

button.MouseButton1Click:Connect(function()
	if not CheckAdmin(player) then return end
	AdminPanel.Enabled = not AdminPanel.Enabled
end)

if not CheckAdmin(player) then
	button.Visible = false
end

-- NOTE I AM NOT CHECKING IF THE PLAYER IS A ADMIN HERE, I am simply preventing everyone who isnt a admin from opening the gui (without hacks)
--The admin check is secured on the server side to ensure that even if hackers open it they cant utilize it. 
