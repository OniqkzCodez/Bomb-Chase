local rs = game:GetService("ReplicatedStorage")
local Notify= rs:WaitForChild("Notify")

local player = game:GetService("Players").LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")
local Notifications = PlayerGui:WaitForChild("Notifications")
local List = Notifications:WaitForChild("Frame")
local Template = rs.Gui:WaitForChild("Notification")
local Gradients = rs.Gui:WaitForChild("Gradients")

local RunService = game:GetService("RunService")

local LegendaryGradient = Gradients:WaitForChild("LegendaryGradient")
local DuplicateGradient = Gradients:WaitForChild("DuplicateGradient")
local RareGradient = Gradients:WaitForChild("RareGradient")
local EpicGradient = Gradients:WaitForChild("EpicGradient")
local CommonGradient = Gradients:WaitForChild("CommonGradient")
local LimitedGradient = Gradients:WaitForChild("Limited Gradient")

local LevelToClient = rs:WaitForChild("LevelToClient")
local LevelUpUi = PlayerGui:WaitForChild("LevelUp")
local LevelUpFrame = LevelUpUi:WaitForChild("Frame")
local LevelUpText = LevelUpUi.Frame:WaitForChild("TextLabel")
local LevelUpStroke = LevelUpFrame:WaitForChild("UIStroke")
local MarketplaceService = game:GetService("MarketplaceService")

local TweenService = game:GetService('TweenService')

local AlreadyLeveling = false

local LevelTweenIn = TweenService:Create(LevelUpFrame, TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {Size = UDim2.new(0.322, 0, 0.179, 0)})
local LevelTweenOut = TweenService:Create(LevelUpFrame, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Size = UDim2.new(0, 0, 0, 0)})
local TextTweenIn = TweenService:Create(LevelUpText, TweenInfo.new(0.45, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {TextSize = 75})
local TextTweenOut = TweenService:Create(LevelUpText, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {TextSize = 0})
local LevelTweenDown = TweenService:Create(LevelUpFrame, TweenInfo.new(0.3, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {Position = UDim2.new(0.5, 0, 0.188, 0)})
local TextTweenDown = TweenService:Create(LevelUpText, TweenInfo.new(0.3, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {Position = UDim2.new(0.5, 0, 0.188, 0)})

local Announce = rs:WaitForChild("Announce")
local SFXEventBindable = rs:WaitForChild("SFXEventBindable")

local function CheckForMaxNotifs()
	if #List:GetChildren() >= 15 then
		local oldest = nil
		for _, child in pairs(List:GetChildren()) do
			if child:IsA("TextLabel") then
				if not oldest or child.LayoutOrder < oldest.LayoutOrder then
					oldest = child
				end
			end
		end
		if oldest then
			oldest:Destroy()
		end
	end
end

Notify.OnClientEvent:Connect(function(itemName, rarity, Money)
	print("got event")
	local Clone = Template:Clone()
	print(rarity)
	--SFXEventBindable:Fire("Notification")
	
	if rarity == "duplicate" then
		DuplicateGradient:Clone().Parent = Clone
	elseif rarity == "Common" then
		CommonGradient:Clone().Parent = Clone
	elseif rarity == "Rare" then
		RareGradient:Clone().Parent = Clone
	elseif rarity == "Epic" then
		EpicGradient:Clone().Parent = Clone
	elseif rarity == "Legendary" then
		LegendaryGradient:Clone().Parent = Clone
	elseif rarity == "Limited duplicate" then
		LimitedGradient:Clone().Parent = Clone
	elseif rarity == "Limited" then
		LimitedGradient:Clone().Parent = Clone
	end
		
	
	
	if rarity == "duplicate" then
		Clone.Text = "You rolled a duplicate " .. itemName .. " ($"  .. Money .. "+)"
	elseif rarity == "Limited duplicate" then
		Clone.Text = "You rolled a duplicate " .. itemName .. " ($1000+)"
	elseif rarity == "Limited" then
		Clone.Text = "YOU ROLLLED THE LIMITED " .. itemName .. "! [LIMITED]"
	elseif rarity == "Legendary" then
		Clone.Text = "YOU ROLLED THE LEGENDARY " .. itemName .. "! [LEGENDARY]"
	else
		Clone.Text = "You rolled a "..itemName .. " [" .. rarity .. "]"
	end
	
	Clone.Parent = List
	task.delay(3, function()
		Clone:Destroy()
	end)
	
	CheckForMaxNotifs()
end)

Announce.OnClientEvent:Connect(function(message)
	local Clone = Template:Clone()
	Clone.Text = message
	Clone.Parent = List
	task.delay(10, function()
		Clone:Destroy()
	end)
	--SFXEventBindable:Fire(player, "Notification")
	
	CheckForMaxNotifs()
end)

LevelToClient.OnClientEvent:Connect(function()
	if AlreadyLeveling == true then return end
	LevelUpFrame.Position = UDim2.new(0.5, 0, -0.2, 0)
	AlreadyLeveling = true 
	LevelUpFrame.Size = UDim2.new(0,0,0,0)
	LevelTweenDown:Play()
	LevelTweenIn:Play()
	LevelUpUi.Enabled = true
	
	
	local RainbowGradient = RunService.Heartbeat:Connect(function()
		LevelUpStroke.UIGradient.Rotation += 2
		--LevelUpFrame.UIGradient.Rotation += 1
		LevelUpText.UIGradient.Rotation += 3
	end)
	
	LevelTweenIn.Completed:Wait()
	task.wait(3)
	
	LevelTweenOut:Play()
	LevelTweenOut.Completed:Wait()
	RainbowGradient:Disconnect()
	LevelUpUi.Enabled = false
	AlreadyLeveling = false
	
	
end)

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, gamepassId, wasPurchased)
	if wasPurchased then
		local Clone = Template:Clone()
		Clone.Text = "Thank you for supporting us! <3"
		Clone.Parent = List
		task.delay(6, function()
			Clone:Destroy()
		end)

		CheckForMaxNotifs()
	end
end)

MarketplaceService.PromptProductPurchaseFinished:Connect(function(player, gamepassId, wasPurchased)
	if wasPurchased then
		local Clone = Template:Clone()
		Clone.Text = "Thank you for supporting us! <3"
		Clone.Parent = List
		task.delay(6, function()
			Clone:Destroy()
		end)

		CheckForMaxNotifs()
	end
end)