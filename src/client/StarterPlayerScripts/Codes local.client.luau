local rs = game:GetService("ReplicatedStorage")
local CodeEvent = rs:WaitForChild("CodeEvent")

local player = game.Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local Codes = playerGui:WaitForChild("Codes")
local Outer = Codes.Main:WaitForChild("Outer")
local Redeem = Outer.Inner:WaitForChild("Redeem")
local Textbox = Outer.Inner:WaitForChild("TextBox")

local SFXEventBindable = rs:WaitForChild("SFXEventBindable")

local TweenService = game:GetService("TweenService")
local tweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local ExitButton = Codes.Main.Header:WaitForChild("ExitButton")

local OriginalSize = UDim2.new(0.364, 0,0.156, 0)
local newSize = UDim2.new(0.3, 0,0.13, 0)

local CodeButton = playerGui:WaitForChild("HUD"):WaitForChild("CodeButton")

local ShopContainer = playerGui:WaitForChild("Shop"):WaitForChild("Container")
local GamepassShop = playerGui:WaitForChild("GamepassShop")
local Inventory = playerGui:WaitForChild("Inventory"):WaitForChild("Main")

CodeEvent.OnClientEvent:Connect(function(value)
	if value == "AlreadyClaimed" then
		Redeem.TextLabel.Text = "Already Claimed!"
		Redeem.Active = false
		task.wait(0.5)
		Redeem.Active = true
		Redeem.TextLabel.Text = "Redeem"
	elseif value == "Invalid" then
		Redeem.TextLabel.Text = "Invalid!"
		Redeem.Active = false
		task.wait(0.5)
		Redeem.Active = true
		Redeem.TextLabel.Text = "Redeem"
	elseif value == "Success" then
		Redeem.TextLabel.Text = "Success!"
		SFXEventBindable:Fire("BuyGamepass")
		Redeem.Active = false
		task.wait(0.5)
		Redeem.Active = true
		Redeem.TextLabel.Text = "Redeem"
	end
end)

Redeem.Activated:Connect(function()
	print("Activated")
	CodeEvent:FireServer(Textbox.Text)
	SFXEventBindable:Fire("InventorySelect")
end)

Redeem.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		TweenService:Create(Redeem, tweenInfo, {Size = newSize}):Play()
	end
end)

Redeem.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		TweenService:Create(Redeem, tweenInfo, {Size = OriginalSize}):Play()
	end
end)

ExitButton.Activated:Connect(function()
	Codes.Enabled = false
end)

CodeButton.Activated:Connect(function()
	SFXEventBindable:Fire("OpenUi")
	Codes.Enabled = not Codes.Enabled
	
	if Codes.Enabled == true then
		ShopContainer.Visible = false
		GamepassShop.Enabled = false
		Inventory.Visible = false
	end
end)

