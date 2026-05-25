local playButton = script.Parent
local menuGui = playButton.Parent.Parent.Parent

playButton.MouseButton1Click:Connect(function()
    menuGui.Visible = false
end)

