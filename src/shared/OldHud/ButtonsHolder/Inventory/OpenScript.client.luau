local player = game.Players.LocalPlayer
local gui = player.PlayerGui
local main = gui:WaitForChild("Inventory"):WaitForChild("Main")

script.Parent.MouseButton1Click:Connect(function()
	main.Visible = not main.Visible
end)
