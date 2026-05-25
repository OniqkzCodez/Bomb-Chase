local DEBUG = false
local players = game:GetService("Players")
local player = players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local gamepassShop = playerGui:WaitForChild("GamepassShop")
local RunService = game:GetService("RunService")
local MarketPlaceService = game:GetService("MarketplaceService")

local ScrollingFrame = gamepassShop.Container.Outer.Inner:WaitForChild("ScrollingFrame")
--local TopLabel = gamepassShop.Frame:WaitForChild("TopLabel")
local ExitButton = gamepassShop.Container.Header:WaitForChild("ExitButton")
local TweenService = game:GetService("TweenService")
local rs = game:GetService("ReplicatedStorage")
local SFXEventBindable = rs:WaitForChild("SFXEventBindable")

local shrinkScale = 0.8
local tweenInfo = TweenInfo.new(
	0.05,
	Enum.EasingStyle.Quad,
	Enum.EasingDirection.Out
)

local CoinsTable = {"500 Coins", "1000 Coins", "2500 Coins", "5000 Coins"}

local allGradients = {}

for _, frame in ScrollingFrame:GetChildren() do
	if frame:IsA("Frame") then
		local ItemName = frame:FindFirstChild("ItemName")
		local ImageFrame = frame:FindFirstChild("ImageLabel")
		local Buy = frame:FindFirstChild("Buy")
		local ProductID = frame:FindFirstChild("ProductID")
		local originalSize = Buy.Size
		
		local Gradient = ImageFrame.UIStroke:WaitForChild("UIGradient")
		
		table.insert(allGradients, Gradient)
		
		Buy.Activated:Connect(function()
			for _, name in ipairs(CoinsTable) do
				if frame.Name == name then
					print(name)
					MarketPlaceService:PromptProductPurchase(player, ProductID.Value)
					return
				end
			end
			
			if ProductID.Value ~= 0 then
				MarketPlaceService:PromptGamePassPurchase(player, ProductID.Value)
			end
		end)
		
	end
end

local heartbeatConn

local function startGradients()
	if heartbeatConn then return end
	heartbeatConn = RunService.Heartbeat:Connect(function()
		for _, g in allGradients do
			g.Rotation += 1
		end
	end)
end

local function stopGradients()
	if heartbeatConn then
		heartbeatConn:Disconnect()
		heartbeatConn = nil
	end
end

gamepassShop:GetPropertyChangedSignal("Enabled"):Connect(function()
	if gamepassShop.Enabled then
		startGradients()
	else
		stopGradients()
	end
end)

ExitButton.Activated:Connect(function()
	gamepassShop.Enabled = false
end)

MarketPlaceService.PromptGamePassPurchaseFinished:Connect(function(player, gamepassId, wasPurchased)
	if wasPurchased then
		SFXEventBindable:Fire("BuyGamepass")
		for _, frame in ScrollingFrame:GetChildren() do
			if frame:IsA("Frame") then
				local ProductID = frame:FindFirstChild("ProductID")
				if ProductID and ProductID.Value == gamepassId then
					local Buy = frame:FindFirstChild("Buy")
					if Buy then
						Buy.TextLabel.Text = "SOLD"
						Buy.Active = false
						
					end
				end
			end
		end
	end
end)

for _, frame in ScrollingFrame:GetChildren() do
	if frame:IsA("Frame") then
		local ProductID = frame:FindFirstChild("ProductID")
		local Buy = frame:WaitForChild('Buy')
		if ProductID and ProductID.Value ~= 0 then
			local success, hasPass = pcall(function()
				return MarketPlaceService:UserOwnsGamePassAsync(player.UserId, ProductID.Value)
			end)
			if success and hasPass then
				Buy.TextLabel.Text = "SOLD"
				Buy.Active = false
			end
		end
	end
end

if DEBUG then
	local function pass(msg) print("[GAMEPASSSHOP][PASS] " .. msg) end
	local function fail(msg) warn("[GAMEPASSSHOP][FAIL] " .. msg) end

	-- T1: allGradients populated at init
	if #allGradients > 0 then
		pass("T1 allGradients populated: " .. #allGradients .. " entries")
	else
		fail("T1 allGradients is empty — gradient collection broke")
	end

	-- T2: heartbeatConn is nil at startup (shop starts disabled)
	if heartbeatConn == nil then
		pass("T2 heartbeatConn nil at startup — loop not running while closed")
	else
		fail("T2 heartbeatConn should be nil at startup")
	end

	-- T3: startGradients creates connection
	gamepassShop.Enabled = true
	task.wait(0.05)
	if heartbeatConn ~= nil then
		pass("T3 startGradients() created Heartbeat connection")
	else
		fail("T3 startGradients() did NOT create connection")
	end

	-- T4: stopGradients disconnects
	gamepassShop.Enabled = false
	task.wait(0.05)
	if heartbeatConn == nil then
		pass("T4 stopGradients() disconnected and nilled heartbeatConn")
	else
		fail("T4 stopGradients() did NOT disconnect connection")
	end

	-- T5: toggle cycle reliable (open → close → open → close)
	for i = 1, 3 do
		gamepassShop.Enabled = true
		task.wait(0.05)
		gamepassShop.Enabled = false
		task.wait(0.05)
	end
	if heartbeatConn == nil then
		pass("T5 repeated open/close cycle — connection correctly nil after final close")
	else
		fail("T5 heartbeatConn leaked after repeated toggle")
	end

	print("[GAMEPASSSHOP] Tests complete")
end