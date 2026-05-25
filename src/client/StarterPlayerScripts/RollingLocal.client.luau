local players = game:GetService("Players")
local player = players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local Rolling = playerGui:WaitForChild("Rolling")
local TweenService = game:GetService("TweenService")
local rs = game:GetService("ReplicatedStorage")
local RollingLocal = rs:WaitForChild("RollingLocal")
local FlashFrame = Rolling:WaitForChild("Flash")
local Darken = Rolling:WaitForChild("Darken")
local Shop = playerGui:WaitForChild("Shop")
local Purchase2 = Shop.Container.Outer.Inner.ScrollingFrame.BoostedSkinBanner:WaitForChild("Buy")
local Purchase1 = Shop.Container.Outer.Inner.ScrollingFrame.SkinBanner:WaitForChild("Buy")

local Gradients = rs.Gui:WaitForChild("Gradients")

local template = rs.Gui:WaitForChild("RollingTemplate")
local scrollingFrame = Rolling:WaitForChild("ScrollingFrame")
local FirstClone = template:Clone()
FirstClone.Parent = scrollingFrame
local templateAbsolute = FirstClone.AbsoluteSize.Y
FirstClone:Destroy()

local InspectCommon = Gradients:WaitForChild("InspectCommon")
local InspectRare = Gradients:WaitForChild("InspectRare")
local InspectEpic = Gradients:WaitForChild("InspectEpic")
local InspectLegendary = Gradients:WaitForChild("InspectLegend")
local InspectLimited = Gradients:WaitForChild("InspectLimited")
local RunService = game:GetService('RunService')

local SoundBindable = rs:WaitForChild("SFXEventBindable")

local Highlight = Rolling:WaitForChild("Highlight")

local flashTweenInfo = TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local index = 130
local function Flash(sound)
	if sound then
		SoundBindable:Fire("OtherImpact")
	end
	FlashFrame.BackgroundTransparency = 0
	local flashTween = TweenService:Create(FlashFrame, flashTweenInfo, {BackgroundTransparency = 1})
	flashTween:Play()
end

RunService.Heartbeat:Connect(function()
	Highlight.UIStroke.UIGradient.Rotation += 1
end)

local SoundService = game:GetService('SoundService')

local function rollToIndex(rolled, item)

	local HighlightColor
	if item.Rarity == "Common" then
		HighlightColor = Color3.fromRGB(134, 245, 124)
	elseif item.Rarity == "Rare" then
		HighlightColor = Color3.fromRGB(114, 183, 249)
	elseif item.Rarity == "Epic" then
		HighlightColor = Color3.fromRGB(207, 151, 247)
	elseif item.Rarity == "Legendary" then
		HighlightColor = Color3.fromRGB(254, 0, 0)
	elseif item.Rarity == "Limited" then
		HighlightColor = Color3.fromRGB(136, 0, 237)
	end

	local HighlightTween = TweenService:Create(Highlight, TweenInfo.new(8, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {BackgroundColor3 = HighlightColor})
	local DarkenTween = TweenService:Create(Darken, TweenInfo.new(8, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {BackgroundColor3 = HighlightColor})

	scrollingFrame.CanvasPosition = Vector2.new(0, 0)

	task.wait()

	local itemCenterY = rolled.AbsolutePosition.Y + (rolled.AbsoluteSize.Y / 2)
	local scrollFrameCenterY = scrollingFrame.AbsolutePosition.Y + (scrollingFrame.AbsoluteSize.Y / 2)

	local targetCanvasY = scrollingFrame.CanvasPosition.Y + (itemCenterY - scrollFrameCenterY)

	local tween = TweenService:Create(
		scrollingFrame,
		TweenInfo.new(5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		{ CanvasPosition = Vector2.new(0, targetCanvasY) }
	)

	tween:Play()
	HighlightTween:Play()
	DarkenTween:Play()
	tween.Completed:Wait()
	return true
end


local function SetGradient(item, TextLabel)
	
	if item.Rarity == "Common" then
		TextLabel.Shadow.UIGradient.Color = InspectCommon.Color
		TextLabel.Shadow.NameLabel.UIGradient.Color = InspectCommon.Color
		TextLabel.Shadow.UIStroke.UIGradient.Color = InspectCommon.Color
		TextLabel.Shadow.NameLabel.UIStroke.UIGradient.Color = InspectCommon.Color
	elseif item.Rarity == "Rare" then
		TextLabel.Shadow.UIGradient.Color = InspectRare.Color
		TextLabel.Shadow.NameLabel.UIGradient.Color = InspectRare.Color
		TextLabel.Shadow.UIStroke.UIGradient.Color = InspectRare.Color
		TextLabel.Shadow.NameLabel.UIStroke.UIGradient.Color = InspectRare.Color
		
	elseif item.Rarity == "Epic" then
		TextLabel.Shadow.UIGradient.Color = InspectEpic.Color
		TextLabel.Shadow.NameLabel.UIGradient.Color = InspectEpic.Color
		TextLabel.Shadow.UIStroke.UIGradient.Color = InspectEpic.Color
		TextLabel.Shadow.NameLabel.UIStroke.UIGradient.Color = InspectEpic.Color
	elseif item.Rarity == "Legendary" then
		TextLabel.Shadow.UIGradient.Color = InspectLegendary.Color
		TextLabel.Shadow.NameLabel.UIGradient.Color = InspectLegendary.Color
		TextLabel.Shadow.UIStroke.UIGradient.Color = InspectLegendary.Color
		TextLabel.Shadow.NameLabel.UIStroke.UIGradient.Color = InspectLegendary.Color
	elseif item.Rarity == "Limited" then
		TextLabel.Shadow.UIGradient.Color = InspectLimited.Color
		TextLabel.Shadow.NameLabel.UIGradient.Color = InspectLimited.Color
		TextLabel.Shadow.UIStroke.UIGradient.Color = InspectLimited.Color
		TextLabel.Shadow.NameLabel.UIStroke.UIGradient.Color = InspectLimited.Color
	end
end


local FadeInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local FadeInTween = TweenService:Create(Darken, FadeInfo, {BackgroundTransparency = 0.5})
local FadeOutTween = TweenService:Create(Darken, FadeInfo, {BackgroundTransparency = 1})

RollingLocal.OnClientEvent:Connect(function(item, FakeTable, banner)
	--print(FakeTable)
	print("Got Local")
	Purchase1.Active = false
	Purchase2.Active = false
	Highlight.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	FlashFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	Darken.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	Flash(false)
	local rolled
	for i, fake in ipairs(FakeTable) do
		--print(fake.Name)
		if i == index then
			local clone = template:Clone()
			clone.Name = item.Name
			clone.Shadow.Text = item.Name
			clone.Shadow.NameLabel.Text = item.Name
			SetGradient(item, clone)
			clone.LayoutOrder = i
			clone.Parent = scrollingFrame
			rolled = clone
		else
			local clone = template:Clone()
			clone.Name = fake.Name
			clone.Shadow.Text = fake.Name
			clone.Shadow.NameLabel.Text = fake.Name
			SetGradient(fake, clone)
			clone.LayoutOrder = i
			clone.Parent = scrollingFrame
		end
		
		
	end
	Darken.Visible = true
	scrollingFrame.Visible = true
	Rolling.Highlight.Visible = true
	local Finished = rollToIndex(rolled, item)
	if Finished == true then
		print("Finished1")
		
		if item.Rarity == "Common" then
			FlashFrame.BackgroundColor3 = Color3.fromRGB(8, 255, 0)
		elseif item.Rarity == "Rare" then
			FlashFrame.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
		elseif item.Rarity == "Epic" then
			FlashFrame.BackgroundColor3 = Color3.fromRGB(255, 0, 255)
		elseif item.Rarity == "Legendary" then
			FlashFrame.BackgroundColor3 = Color3.fromRGB(254, 0, 0)
		elseif item.Rarity == "Limited" then
			FlashFrame.BackgroundColor3 = Color3.fromRGB(136, 0, 237)
		end
		Flash(true)
		Darken.Visible = false
		scrollingFrame.Visible = false
		Rolling.Highlight.Visible = false
		for _, child in ipairs(scrollingFrame:GetChildren()) do
			if child:IsA("Frame") then
				child:Destroy()
			end
		end
		
		Purchase1.Active = true
		Purchase2.Active = true
	end
end)



