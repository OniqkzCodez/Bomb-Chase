local players = game:GetService("Players")
local replicatedStorage = game:GetService("ReplicatedStorage")

local player = players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local queueView = playerGui:WaitForChild("QueueView")
local readyButton = queueView:WaitForChild("ReadyUp")

local inGameView = playerGui:WaitForChild("InGameView")
local team1Score = inGameView:WaitForChild("Team1 Score")
local team2Score = inGameView:WaitForChild("Team2 Score")
local StarterGui = game:GetService("StarterGui")

local HUD = playerGui:WaitForChild("HUD")

local leaveQueueEvent = replicatedStorage:WaitForChild("LeaveQueueEvent")
local readyUpEvent = replicatedStorage:WaitForChild("ReadyUpEvent")
local activateQueueView = replicatedStorage:WaitForChild("ActivateQueueView")
local disableQueueView = replicatedStorage:WaitForChild("DisableQueueView")
local changeScore = replicatedStorage:WaitForChild("ChangeScore")
local toggleInGameView = replicatedStorage:WaitForChild("ToggleInGameView")

local ShowTeammates = replicatedStorage:WaitForChild("ShowTeammates")
local AllyHighlight = replicatedStorage.Gui:WaitForChild("AllyHighlight")

local BlueTeamFolder = inGameView:WaitForChild("BlueTeamPlayers")
local RedTeamFolder = inGameView:WaitForChild("RedTeamPlayers")

local BombAllyEnable = replicatedStorage:WaitForChild("BombAllyEnable")

local thumbType = Enum.ThumbnailType.HeadShot
local thumbSize = Enum.ThumbnailSize.Size150x150

local SFXEventBindable = replicatedStorage:WaitForChild("SFXEventBindable")

local GG = readyButton.TextLabel:WaitForChild("GreenGradient")
local GR = readyButton.TextLabel:WaitForChild("RedGradient")

local TurnOffReset = replicatedStorage:WaitForChild("TurnOffReset")

local TweenService = game:GetService("TweenService")

local UserInputService = game:GetService("UserInputService")

local holding = false

local QuickPlay = HUD.QuickPlay:WaitForChild("Button")
local QuickPlayEvent = replicatedStorage:WaitForChild("QuickPlayEvent")


local originalSize = readyButton.Size
local shrinkScale = 0.9
local tweenInfo = TweenInfo.new(
	0.05,
	Enum.EasingStyle.Quad,
	Enum.EasingDirection.Out
)

local shrinkTween = TweenService:Create(
	readyButton,
	tweenInfo,
	{
		Size = UDim2.new(
			originalSize.X.Scale * shrinkScale,
			originalSize.X.Offset * shrinkScale,
			originalSize.Y.Scale * shrinkScale,
			originalSize.Y.Offset * shrinkScale
		)
	}
)

local expandTween = TweenService:Create(
	readyButton,
	tweenInfo,
	{ Size = originalSize }
)

local function updateReadyButton(status)
	if status == "Ready" then
		readyButton.TextLabel.Text = "Unready"
		GG.Enabled = false
		GR.Enabled = true
		
		for _, frame in ipairs(readyButton:GetChildren()) do
			if frame:IsA("Frame") then
				local FGG = frame:FindFirstChild("GreenGradient")
				local FRG = frame:FindFirstChild("RedGradient")
				
				if FGG and FRG then
					frame.GreenGradient.Enabled = false
					frame.RedGradient.Enabled = true
				end
			end
		end
		
	elseif status == "Unready" then
		GG.Enabled = true
		GR.Enabled = false
		readyButton.TextLabel.Text = "Ready"
		
		for _, frame in ipairs(readyButton:GetChildren()) do
			if frame:IsA("Frame") then
				
				local FGG = frame:FindFirstChild("GreenGradient")
				local FRG = frame:FindFirstChild("RedGradient")
				
				if FGG and FRG then
					FGG.Enabled = true
					FRG.Enabled = false
				end
			end
		end
	end
end
	
readyButton.Button.Activated:Connect(function()
	--SFXEventBindable:Fire("InventorySelect")
	if readyButton.TextLabel.Text == "Ready" then
		readyButton.TextLabel.Text = "Unready"
		GG.Enabled = false
		GR.Enabled = true

		for _, frame in ipairs(readyButton:GetChildren()) do
			if frame:IsA("Frame") then
				local FGG = frame:FindFirstChild("GreenGradient")
				local FRG = frame:FindFirstChild("RedGradient")

				if FGG and FRG then
					frame.GreenGradient.Enabled = false
					frame.RedGradient.Enabled = true
				end
			end
		end
		readyUpEvent:FireServer(true)
		
	elseif readyButton.TextLabel.Text == "Unready" then
		GG.Enabled = true
		GR.Enabled = false
		readyButton.TextLabel.Text = "Ready"

		for _, frame in ipairs(readyButton:GetChildren()) do
			if frame:IsA("Frame") then

				local FGG = frame:FindFirstChild("GreenGradient")
				local FRG = frame:FindFirstChild("RedGradient")

				if FGG and FRG then
					FGG.Enabled = true
					FRG.Enabled = false
				end
			end
		end
		readyUpEvent:FireServer(false)
	end
end)

readyButton.Button.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		shrinkTween:Play()
		expandTween:Cancel()
	end
end)

readyButton.Button.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		shrinkTween:Cancel()
		expandTween:Play()
	end
end)

activateQueueView.OnClientEvent:Connect(function()
	queueView.Enabled = true
	QuickPlay.Parent.Visible = false	
	QuickPlay.Parent.Active = false
end)

disableQueueView.OnClientEvent:Connect(function()
	print("Disabled")
	queueView.Enabled = false
	QuickPlay.Parent.Visible = true
	QuickPlay.Parent.Active = true
end)

changeScore.OnClientEvent:Connect(function(score1, score2)
	team1Score.Text = score1
	team2Score.Text = score2
end)

local function getThumbnail(player)
	-- Construct the Roblox headshot URL for the ImageLabel
	return "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150"
end


toggleInGameView.OnClientEvent:Connect(function(value, blue, red)
	if value == nil then
		inGameView.Enabled = not inGameView.Enabled
		for _, thing in ipairs(HUD:GetChildren()) do
			thing.Visible = not thing.Visible
			--print("Not")
			--print(thing.Name)
		end
	else
		inGameView.Enabled = value
		for _, thing in ipairs(HUD:GetChildren()) do
			thing.Visible = not value
			--print("YEa")
			--print(thing.Name)
		end
	end

	if not blue or not red then return end
	
	for i, imageFrame in ipairs(BlueTeamFolder:GetChildren()) do
		if imageFrame:IsA("ImageLabel") then
			local plr = blue[i]
			if plr then
				imageFrame.Image = getThumbnail(plr)
				imageFrame.ImageColor3 = Color3.new(1, 1, 1)
			else
				imageFrame.Image = ""
				imageFrame.ImageTransparency = 1
				imageFrame.BackgroundTransparency = 1
				imageFrame.UIStroke.Transparency = 1
			end
		end
	end


	for i, imageFrame in ipairs(RedTeamFolder:GetChildren()) do
		if imageFrame:IsA("ImageLabel") then
			local plr = red[i]
			if plr then
				imageFrame.Image = getThumbnail(plr)
				imageFrame.ImageColor3 = Color3.new(1, 1, 1)
			else
				imageFrame.Image = ""
				imageFrame.ImageTransparency = 1
				imageFrame.BackgroundTransparency = 1
				imageFrame.UIStroke.Transparency = 1
			end
		end
	end
end)





readyUpEvent.OnClientEvent:Connect(updateReadyButton)

ShowTeammates.OnClientEvent:Connect(function(team, value)
	if value == true then
		for _, plr in team do
			if plr ~= player then
				local char = plr.Character
				if not char then continue end
				
				local already = char:FindFirstChild("AllyHighlight")
				if already then
					already:Destroy()
				end

				local Clone = AllyHighlight:Clone()
				Clone.Parent = char
			end
		end
	elseif value == false then
		for _, plr in team do
			if plr ~= player then
				local char = plr.Character
				if not char then continue end
				local already = char:FindFirstChild("AllyHighlight")
				if already then
					already:Destroy()
				end
			end

		end
	end
end)

BombAllyEnable.OnClientEvent:Connect(function(holder, value)
	if not holder then return end
	if holder == player then return end
	local char = holder.Character
	if not char then return end
	local already = char:FindFirstChild("BombHighlight")
	
	if already then
		if value == true then
			print("Fill 0.6")
			already.FillTransparency = 0.6
			already.FillColor = Color3.fromRGB(0, 152, 255)
			already.DepthMode = "AlwaysOnTop"
			already.OutlineColor = Color3.fromRGB(0, 217, 239)
		else
			already.FillTransparency = 1
			already.DepthMode = "Occluded"
			already.OutlineColor = Color3.fromRGB(255, 2, 0)
			print("Fill 1")
		end
	end
end)

TurnOffReset.OnClientEvent:Connect(function(value)
	StarterGui:SetCore("ResetButtonCallback", value)
end)

QuickPlay.Activated:Connect(function()
	QuickPlayEvent:FireServer()
end)