local rs = game:GetService("ReplicatedStorage")
local players = game:GetService("Players")
local TutorialEvent = rs:WaitForChild("TutorialEvent")
local player = players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")
local TutorialGui = PlayerGui:WaitForChild("Tutorial")
local Text = TutorialGui.Frame.Textbox:WaitForChild("TextLabel")
local Gradient = TutorialGui.Frame.Textbox.UIStroke:WaitForChild("UIGradient")

TutorialEvent.OnClientEvent:Connect(function(active, message)
	if active == true then 
		Text.Visible = true
		TutorialGui.Enabled = true
	else
		Text.Visible = false
		TutorialGui.Enabled = true
	end
	
	Text.Text = message
end)
