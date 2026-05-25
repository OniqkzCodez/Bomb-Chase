local rs = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local players = game:GetService("Players")
local player = players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local SFXEvent = rs:WaitForChild("SFXEvent")
local SFXEventBindable = rs:WaitForChild("SFXEventBindable")

local SFX = SoundService:WaitForChild("OverallSFX")
local OpenUi = SFX:WaitForChild("OpenUi")
local CloseUi = SFX:WaitForChild("CloseUi")
local Purchase = SFX:WaitForChild("Purchase")
local InventorySelect = SFX:WaitForChild("InventorySelect")
local BuyGamepass = SFX:WaitForChild("BuyGamepass")
local notification = SFX:WaitForChild("notification")
local LevelUp = SFX:WaitForChild("LevelUp")
local ResultsIn = SFX:WaitForChild("ResultsIn")
local CountdownTick = SFX:WaitForChild("CountdownTick")
local CountdownFinish = SFX:WaitForChild("CountdownFinish")
local BombMusic = SFX:WaitForChild("BombMusic")
local Impact = SFX:WaitForChild("Impact")
local OtherImpact = SFX:WaitForChild("OtherImpact")
local Select = SFX:WaitForChild("Select")
local Heartbeat = SFX:WaitForChild("Heartbeat")


local BackgroundMusic = SoundService:WaitForChild("BackgroundMusic")
local CookingJazz = BackgroundMusic:WaitForChild("Cooking Jazz")
local OceanEyes = BackgroundMusic:WaitForChild("Ocean Eyes")

local Hud = playerGui:WaitForChild("HUD")

local ButtonsHolder = Hud:WaitForChild("ButtonsHolder")

local Shop = playerGui.Shop:WaitForChild("Container")
local LimitedPurchase = Shop.Outer.Inner.ScrollingFrame.BoostedSkinBanner:WaitForChild("Buy")
local TopPurchase = Shop.Outer.Inner.ScrollingFrame.SkinBanner:WaitForChild("Buy")
local ShopExit = Shop.Header:WaitForChild("ExitButton")

local Inventory = playerGui.Inventory:WaitForChild("Main")
local InventoryExit = Inventory.Header:WaitForChild("ExitButton")

local GamepassShop = playerGui:WaitForChild("GamepassShop"):WaitForChild("Container")
local GamepassExit = GamepassShop.Header:WaitForChild("ExitButton")
local GamepassScrolling = GamepassShop.Outer.Inner:WaitForChild("ScrollingFrame")

local Codes = playerGui:WaitForChild("Codes")
local CodesExit = Codes.Main:WaitForChild("Header"):WaitForChild("ExitButton")

local TweenService = game:GetService("TweenService")

local TweenInfo1 = TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)

local SoundFirst = true



local function playSFX(soundWanted)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end

	local sound = soundWanted:Clone()
	sound.RollOffMode = Enum.RollOffMode.Linear
	sound.RollOffMinDistance = 10
	sound.RollOffMaxDistance = 100
	sound.Parent = root
	sound:Play()
	sound.Ended:Once(function() sound:Destroy() end)
end

local function endSFX(soundWanted)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	
	local soundName = soundWanted.Name
	local sound = root:FindFirstChild(soundName)
	if sound then
		sound:Stop()
		sound:Destroy()
	end
end

local function playMusic(soundWanted)
	CookingJazz.Volume = 0.8
end

local function endMusic(soundWanted)
	CookingJazz.Volume = 0
end





for _, button in ipairs(ButtonsHolder:GetChildren()) do
	if button:IsA("ImageButton") then
		button.Activated:Connect(function()
			playSFX(OpenUi)
		end)
	end
end

for _, button in ipairs({LimitedPurchase, TopPurchase}) do
	button.Activated:Connect(function()
		playSFX(Purchase)
	end)
end

for _, button in ipairs ({ShopExit, InventoryExit, GamepassExit, CodesExit}) do
	button.Activated:Connect(function()
		playSFX(CloseUi)
	end)
end

for _, frame in ipairs(GamepassScrolling:GetChildren()) do
	if frame:IsA("Frame") then
		local button = frame:FindFirstChild("Buy")
		if button then
			button.Activated:Connect(function()
				playSFX(Purchase)
			end)
		end
		
		if frame.Name == "Coins" then
			for _, imageButton in ipairs(frame:GetChildren()) do
				if imageButton:IsA("ImageButton") then
					imageButton.Activated:Connect(function()
						playSFX(InventorySelect)
					end)
				end
			end
		end
	end
end

SFXEvent.OnClientEvent:Connect(function(SoundName)
	if SoundName == "BuyGamepass" then
		playSFX(BuyGamepass) 
	elseif SoundName == "LevelUp" then
		playSFX(LevelUp) 
	elseif SoundName == "BackgroundMusic" then
		playMusic(CookingJazz)
		endSFX(BombMusic)
	elseif SoundName == "EndBackgroundMusic" then
		endMusic(CookingJazz)
	elseif SoundName == "InventorySelect" then
		playSFX(InventorySelect) 
	elseif SoundName == "Select" then
		playSFX(Select)
	elseif SoundName == "EndHeartbeat" then
		endSFX(Heartbeat)
	end
end)

SFXEventBindable.Event:Connect(function(SoundName)
	--print(SoundName)
	if SoundName == "InventorySelect" then
		playSFX(InventorySelect) 
	elseif SoundName == "Notification" then
		playSFX(notification)
	elseif SoundName == "ResultsIn" then
		playSFX(ResultsIn) 
	elseif SoundName == "CountdownTick" then
		playSFX(CountdownTick) 
	elseif SoundName == "CountdownFinish" then
		playSFX(CountdownFinish) 
	elseif SoundName == "Impact" then
		playSFX(Impact) 
	elseif SoundName == "OtherImpact" then
		playSFX(OtherImpact) 
	elseif SoundName == "BuyGamepass" then
		playSFX(BuyGamepass) 
	elseif SoundName == "OpenUi" then
		playSFX(OpenUi) 
	end
end)