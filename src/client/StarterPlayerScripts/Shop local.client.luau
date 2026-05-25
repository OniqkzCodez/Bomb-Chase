local rs = game:GetService("ReplicatedStorage")

local ShopPerson = workspace:WaitForChild("ShopKeeper")
local ShopPrompt = ShopPerson:WaitForChild("ShopPrompt")

local DialogueGui = ShopPerson:WaitForChild("DialogueGui")
local Dialogue = DialogueGui.Frame:WaitForChild("Dialogue")

local players = game:GetService("Players")
local player = players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")
local Bombs = rs:WaitForChild("Bombs")

local ShopGui = PlayerGui:WaitForChild("Shop")
local Container = ShopGui:WaitForChild("Container")
local SkinBannerButton = Container.Outer.Inner.ScrollingFrame.SkinBanner:WaitForChild("Buy")
local LimitedBannerButton = Container.Outer.Inner.ScrollingFrame.BoostedSkinBanner:WaitForChild("Buy")
local ExitButton = Container.Header:WaitForChild("ExitButton")


--local BombIcon = rs.Gui:WaitForChild("BombIcon")
local InspectLegend = rs.Gui.Gradients.InspectLegend
local InspectLimited = rs.Gui.Gradients.InspectLimited
local InspectRare = rs.Gui.Gradients.InspectRare
local InspectEpic = rs.Gui.Gradients.InspectEpic
local InspectCommon = rs.Gui.Gradients.InspectCommon

local InvMain = PlayerGui:WaitForChild("Inventory").Main
local Codes = PlayerGui:WaitForChild("Codes")

local Inspect = rs:WaitForChild("Inspect")
local HUD = PlayerGui:WaitForChild("HUD")
local ShopButton = HUD.ButtonsHolder:WaitForChild("Shop")
local GamepassButton = HUD.ButtonsHolder:WaitForChild("Gamepasses")

local CoinShopPrompt = HUD.Frame:WaitForChild("CoinShopPrompt")

local Purchase = rs:WaitForChild("Purchase")
local ChangePity = rs:WaitForChild("ChangePity")

local PityText = Container.Outer.Inner.ScrollingFrame.SkinBanner:WaitForChild("PityText")

local camera = workspace.CurrentCamera

local OpenDebounce = false

local MarketPlaceService = game:GetService("MarketplaceService")

local GamepassShop = PlayerGui:WaitForChild("GamepassShop")

--local less = SoundService:WaitForChild("less")

ShopPrompt.Triggered:Connect(function()
	--if OpenDebounce == true then return end
	--DialogueGui.Enabled = true
	--Dialogue.Text = "Welcome to the shop!"
	--OpenDebounce = true
	
	--AnswerGui.Enabled = true
	
	--local Answer1 = Answer:Clone()
	--Answer1.Parent = AnswerGui.CanvasGroup
	--Answer1.Text = "[Let me see the goodies!]"
	
	--local Answer2 = Answer:Clone()
	--Answer2.Parent = AnswerGui.CanvasGroup
	--Answer2.Text = "[Nevermind.]"
	GamepassShop.Enabled = true
	if GamepassShop.Enabled == true then
		InvMain.Visible = false
		Container.Visible = false
	end
	
	--Answer1.Activated:Connect(function()
	--	Dialogue.Text = "As you wish!"
		
	--	task.wait(0.5)
	--	Container.Visible = true
	--end)
	
	--Answer2.Activated:Connect(function()
	--	AnswerGui.Enabled = false
	--	Answer1:Destroy()
	--	Answer2:Destroy()
		
	--	Dialogue.Text = "Have a wonderful day!"
		
	--	task.wait(1)
	--	DialogueGui.Enabled = false
	--end)
	
	--Answer1.MouseEnter:Connect(function()
	--	print("hover works")
	--end)

end)

ExitButton.Activated:Connect(function()
	Container.Visible = false
	workspace.CurrentCamera = camera
	--Dialogue.Text = "Have a good day!"
	OpenDebounce = false
	task.wait(1)
	if OpenDebounce == false then
	--	DialogueGui.Enabled = false
	end
end)

ShopButton.Activated:Connect(function()
	Container.Visible = not Container.Visible
	if Container.Visible == true then
		InvMain.Visible = false
		GamepassShop.Enabled = false
		Codes.Enabled = false
	end
end)

SkinBannerButton.Activated:Connect(function()
	SkinBannerButton.Active = false
	LimitedBannerButton.Active = false
	Purchase:FireServer("SkinBanner")
end)

ChangePity.OnClientEvent:Connect(function(pity)
--	print("Got Pity " .. pity)
	if pity then
		local ActualPity = 50 - pity
		PityText.Text = " Legendary Guranteed:  In " .. ActualPity .. " pulls!"
	end
end)

LimitedBannerButton.Activated:Connect(function()
	Purchase:FireServer("LimitedBanner")
	LimitedBannerButton.Active = false
	SkinBannerButton.Active = false
	--MarketPlaceService:PromptProductPurchase(player, 3500317483)
end)

GamepassButton.Activated:Connect(function()
	GamepassShop.Enabled = not GamepassShop.Enabled
	if GamepassShop.Enabled == true then
		InvMain.Visible = false
		Container.Visible = false
		Codes.Enabled = false
	end
end)

CoinShopPrompt.Activated:Connect(function()
	GamepassShop.Enabled = true
	if GamepassShop.Enabled == true then
		InvMain.Visible = false
		Container.Visible = false
		Codes.Enabled = false
	end
end)