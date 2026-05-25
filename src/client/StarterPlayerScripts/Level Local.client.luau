local replicatedStorage = game:GetService("ReplicatedStorage")
local player = game.Players.LocalPlayer
local LevelToLocal = replicatedStorage:WaitForChild("LevelToLocal")
local gui = player:WaitForChild("PlayerGui")
local Hud = gui:WaitForChild("HUD")
local Bar = Hud:WaitForChild("Bar")
local Fill = Bar:WaitForChild("Fill")	
local FillGradient = Fill:WaitForChild("UIGradient")
local Text = Bar:WaitForChild("TextLabel")
local XPSymbol = Hud:WaitForChild("XPSymbol")
local TweenService = game:GetService("TweenService")

local FillTween = TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
local DrainTween = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local FillTween2 = TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
local AlreadyTween = nil

local SFXEventBindable = replicatedStorage:WaitForChild('SFXEventBindable')

Bar.Visible = true

LevelToLocal.OnClientEvent:Connect(function(LevelUp, Current, Max, interupt)
	print("LevelToLocal")
	local Ratio = Current / Max
	if AlreadyTween and interupt == nil then AlreadyTween:Cancel() end
		
	if LevelUp == true then
		AlreadyTween = TweenService:Create(Fill, FillTween, {Size = UDim2.new(1, 0, 1, 0)})
		AlreadyTween:Play()
		AlreadyTween.Completed:Wait()
		
		AlreadyTween = TweenService:Create(Fill, DrainTween, {Size = UDim2.new(0, 0, 1, 0)})
		AlreadyTween:Play()
		AlreadyTween.Completed:Wait()
		
		Text.Text = Current .. " / " .. Max .. " XP"
	end
	
	Text.Text = Current .. " / " .. Max .. " XP"
	AlreadyTween = TweenService:Create(Fill, FillTween, {Size = UDim2.new(Ratio, 0, 1, 0)})
	AlreadyTween:Play()
end)

game:GetService("RunService").Heartbeat:Connect(function()
	FillGradient.Rotation += 3
	XPSymbol.UIGradient.Rotation += 3
end)