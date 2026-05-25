local settingsButton = script.Parent
local menuGui = settingsButton.Parent.Parent.Parent
local settingsTab = menuGui:FindFirstChild("SettingsTab")

settingsButton.MouseButton1Click:Connect(function()
    if settingsTab then
        settingsTab.Visible = true
    end
end)

