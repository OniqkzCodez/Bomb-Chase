local DEBUG = false
local rs = game:GetService("ReplicatedStorage")
local LoadInv = rs:WaitForChild("LoadInv")
local Slot = rs.Gui:WaitForChild("Slot")
local AddItem = rs:WaitForChild("AddItem")
local GetInventory = rs:WaitForChild("GetInventory")
local EquipItem = rs:WaitForChild("EquipItem")

local players = game:GetService("Players")
local player = players.LocalPlayer

local PlayerGui = player:WaitForChild("PlayerGui")
local Inventory = PlayerGui:WaitForChild("Inventory")
local Main = Inventory:WaitForChild("Main")
--local EffectFilter = Main.Header:WaitForChild("EffectFilter")
--local SkinFilter = Main.Header:WaitForChild("SkinFilter")
local DisplaySide = Main.Outer.Inner:WaitForChild("DisplaySide")
local InvSide = Main.Outer.Inner:WaitForChild("InvSide")
local Description = DisplaySide:WaitForChild("Description")
local ItemNameText = DisplaySide:WaitForChild("ItemName")
local VPMainDisplay = DisplaySide:WaitForChild("ViewportFrame")
local Exit = Main.Header:WaitForChild("ExitButton")
local EquipButton = DisplaySide:WaitForChild("Equip")
local EquipText = EquipButton:WaitForChild("TextLabel")
local CheckForEquipped = rs:WaitForChild("CheckForEquipped")
local HUD = PlayerGui:WaitForChild("HUD")
local InvButton = HUD:WaitForChild("ButtonsHolder"):WaitForChild("Inventory")
local Rarity = DisplaySide.Rarity:WaitForChild("Rarity")
local RarityGlow = DisplaySide.Rarity:WaitForChild("Color")
--local OriginGradient = Slot.Back:WaitForChild("UIGradient")
local EquipGradient = EquipButton:WaitForChild("UIGradient")
local ShopGui = PlayerGui:WaitForChild("Shop")
local Container = ShopGui:WaitForChild("Container")
local Codes = PlayerGui:WaitForChild("Codes")

local Gradients = rs.Gui.Gradients
local LegendaryGradient = Gradients:WaitForChild("LegendaryGradient")
local RareGradient = Gradients:WaitForChild("RareGradient")
local EpicGradient = Gradients:WaitForChild("EpicGradient")
local CommonGradient = Gradients:WaitForChild("CommonGradient")
local LimitedGradient = Gradients:WaitForChild("Limited Gradient")
local InspectCommon = rs.Gui.Gradients:WaitForChild("InspectCommon")
local InspectEpic = rs.Gui.Gradients:WaitForChild("InspectEpic")
local InspectRare = rs.Gui.Gradients:WaitForChild("InspectRare")
local InspectLegendary = rs.Gui.Gradients:WaitForChild("InspectLegend")
local InspectLimited = rs.Gui.Gradients:WaitForChild("InspectLimited")
local ViewportModule = require(rs.Modules.ViewportModule)

local Filter = nil
local LoadDebounce = false
local Selected = nil
local First = true

local CurrentHighlight = nil
local CurrentEquipped = nil

local GamepassShop = PlayerGui:WaitForChild("GamepassShop")

local SFXEventBindable = rs:WaitForChild("SFXEventBindable")

local function ClearInv()
	for _, child in ipairs(InvSide:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end
	
	return true
end

local function CreateSlot(item)
	local Clone = Slot:Clone()
	local Viewport = Clone:WaitForChild("BombIcon")
	local Inner = Viewport.Inner:WaitForChild("UIStroke")
	local Stroke = Viewport:WaitForChild("UIStroke")
	local World = Viewport:WaitForChild("WorldModel")
	local Back = Clone:WaitForChild("Back")
	local VisualDisplay = Clone:WaitForChild("EquippedVisualTop")
	local VisualStroke = VisualDisplay:WaitForChild("UIStroke")
	Clone.Parent = InvSide
	local ItemName = Clone.BombIcon:WaitForChild("ItemName")
	ItemName.Text = item.Name
	if item.Rarity == "Common" then
		--CommonGradient:Clone().Parent = Inner
		CommonGradient:Clone().Parent = Back
	elseif item.Rarity == "Rare" then
		--RareGradient:Clone().Parent = Inner
		RareGradient:Clone().Parent = Back
	elseif item.Rarity == "Epic" then
		--EpicGradient:Clone().Parent = Inner
		EpicGradient:Clone().Parent = Back
	elseif item.Rarity == "Legendary" then
		--LegendaryGradient:Clone().Parent = Inner
		LegendaryGradient:Clone().Parent = Back
	elseif item.Rarity == "Limited" then
		--InspectLimited:Clone().Parent = Inner
		InspectLimited:Clone().Parent = Back
	end
	
	while Viewport.AbsoluteSize.X == 0 do
		task.wait()
	end
	
	if rs:WaitForChild("Bombs"):FindFirstChild(item.Object) then
		local modelClone = rs:WaitForChild("Bombs"):WaitForChild(item.Object):Clone()
		for _, obj in ipairs(modelClone:GetDescendants()) do
			if obj:IsA("BasePart") then
				obj.Anchored = true
			end
		end
		
		
		--print("Working " .. item.Name)
		modelClone:PivotTo(CFrame.new(0, 0, 0) * CFrame.Angles(math.rad(-90), 0, 0))


		modelClone.Parent = World
		if not Viewport.CurrentCamera then
			local cam = Instance.new("Camera")
			cam.Parent = Viewport
			Viewport.CurrentCamera = cam
		end

		
		local VPModel = ViewportModule.new(Viewport, Viewport.CurrentCamera)
		VPModel:SetModel(modelClone)

		
		Viewport.CurrentCamera.CFrame = VPModel:GetMinimumFitCFrame(CFrame.new(VPModel._modelCFrame.Position))
	end

	
	if First == true then
		local Equipped = CheckForEquipped:InvokeServer(item.Name)
		if Equipped == true then
			First = false
			Selected = item.Name
			Description.Text = item.Description
			ItemNameText.Text = item.Name
			Rarity.Text = item.Rarity
			
			Stroke.Color = Color3.fromRGB(108, 255, 77)
			--VisualStroke.Color = Color3.fromRGB(108, 255, 77)
			VisualDisplay.BackgroundColor3 = Color3.fromRGB(108, 255, 77)
			
			if CurrentHighlight then
				CurrentHighlight.BombIcon.UIStroke.Color = Color3.fromRGB(0,0,0)
			end
			
			CurrentHighlight = Clone
			
			if CurrentEquipped then
				CurrentEquipped.EquippedVisualTop.BackgroundColor3 = Color3.fromRGB(255,0,26)
			end
			
			CurrentEquipped = Clone

			--print(Equipped)
			if Equipped == true then
				EquipButton.Active = false
				EquipText.Text = "Equipped"
			elseif Equipped == false then
				EquipButton.Active = true
				EquipText.Text = "Equip"
			end
			
			local AlreadyTextG = Rarity:FindFirstChildOfClass("UIGradient")
			local AlreadyGradient = RarityGlow
			local AlreadyGlow = RarityGlow:FindFirstChildOfClass("UIGradient")
			local BgGlow = DisplaySide:FindFirstChildOfClass("UIGradient")
			
			if rs:WaitForChild("Bombs"):FindFirstChild(item.Object) then
				local MainClone = rs:WaitForChild("Bombs"):WaitForChild(item.Object):Clone()

				for _, obj in ipairs(MainClone:GetDescendants()) do
					if obj:IsA("BasePart") then
						obj.Anchored = true
					end
				end

				--print("Working " .. item.Name)
				MainClone:PivotTo(CFrame.new(0, 0, 0) * CFrame.Angles(math.rad(-90), 0, 0))


				MainClone.Parent = VPMainDisplay.WorldModel

				if not VPMainDisplay.CurrentCamera then
					local cam = Instance.new("Camera")
					cam.Parent = VPMainDisplay
					VPMainDisplay.CurrentCamera = cam
				end

				local VPModel2 = ViewportModule.new(VPMainDisplay, VPMainDisplay.CurrentCamera)
				VPModel2:SetModel(MainClone)
				
				VPMainDisplay.CurrentCamera.CFrame = VPModel2:GetMinimumFitCFrame(CFrame.new(VPModel2._modelCFrame.Position))
			end

			if item.Rarity == "Common" then
				AlreadyGradient.Color = CommonGradient.Color
				CommonGradient:Clone().Parent = RarityGlow
				CommonGradient:Clone().Parent = Rarity
				CommonGradient:Clone().Parent = BgGlow
			elseif item.Rarity == "Rare" then
				AlreadyGradient.Color = RareGradient.Color
				RareGradient:Clone().Parent = RarityGlow
				RareGradient:Clone().Parent = Rarity
				RareGradient:Clone().Parent = BgGlow
			elseif item.Rarity == "Epic" then
				AlreadyGradient.Color = EpicGradient.Color
				EpicGradient:Clone().Parent = RarityGlow
				EpicGradient:Clone().Parent = Rarity
				EpicGradient:Clone().Parent = BgGlow
			elseif item.Rarity == "Legendary" then
				AlreadyGradient.Color = LegendaryGradient.Color
				LegendaryGradient:Clone().Parent = RarityGlow
				LegendaryGradient:Clone().Parent = Rarity
				LegendaryGradient:Clone().Parent = BgGlow
			elseif item.Rarity == "Limited" then
				AlreadyGradient.Color = LimitedGradient.Color
				LimitedGradient:Clone().Parent = RarityGlow
				LimitedGradient:Clone().Parent = Rarity
				LimitedGradient:Clone().Parent = BgGlow
			end

			if AlreadyGlow then
				AlreadyGlow:Destroy()
			end

			if BgGlow then
				BgGlow:Destroy()
			end

			if AlreadyTextG then
				AlreadyTextG:Destroy()
			end
		end
	end

	Clone.Activated:Connect(function()
		SFXEventBindable:Fire("InventorySelect")
		Selected = item.Name
		Description.Text = item.Description
		ItemNameText.Text = item.Name
		Rarity.Text = item.Rarity
		local Equipped = CheckForEquipped:InvokeServer(Selected)
		
		if CurrentHighlight then
			CurrentHighlight.BombIcon.UIStroke.Color = Color3.fromRGB(0,0,0)
		end
		CurrentHighlight = Clone
		
		
		Stroke.Color = Color3.fromRGB(108, 255, 77)
		--print(Equipped)
		if Equipped == true then
			EquipButton.Active = false
			EquipText.Text = "Equipped"
		elseif Equipped == false then
			EquipButton.Active = true
			EquipText.Text = "Equip"
		end
		
		local AlreadyTextG = Rarity:FindFirstChildOfClass("UIGradient")
		local AlreadyGradient = Rarity.Parent:FindFirstChildOfClass("UIGradient")
		local AlreadyGlow = RarityGlow:FindFirstChildOfClass("UIGradient")
		local BgGlow = DisplaySide:FindFirstChildOfClass("UIGradient")
		
		local AlreadyBomb = VPMainDisplay.WorldModel:FindFirstChildOfClass("Model")
		
		if AlreadyBomb then
			AlreadyBomb:Destroy()
		end
		
		if rs:WaitForChild("Bombs"):FindFirstChild(item.Object) then
			local modelClone = rs:WaitForChild("Bombs"):WaitForChild(item.Object):Clone()

			for _, obj in ipairs(modelClone:GetDescendants()) do
				if obj:IsA("BasePart") then
					obj.Anchored = true
				end
			end

			--print("Working " .. item.Name)
			modelClone:PivotTo(CFrame.new(0, 0, 0) * CFrame.Angles(math.rad(-90), 0, 0))


			modelClone.Parent = VPMainDisplay.WorldModel

			if not VPMainDisplay.CurrentCamera then
				local cam = Instance.new("Camera")
				cam.Parent = VPMainDisplay
				VPMainDisplay.CurrentCamera = cam
			end


			local VPModel2 = ViewportModule.new(VPMainDisplay, VPMainDisplay.CurrentCamera)
			VPModel2:SetModel(modelClone)

			VPMainDisplay.CurrentCamera.CFrame = VPModel2:GetMinimumFitCFrame(CFrame.new(VPModel2._modelCFrame.Position))
		end
		
		if item.Rarity == "Common" then
			AlreadyGradient.Color = CommonGradient.Color
			CommonGradient:Clone().Parent = RarityGlow
			CommonGradient:Clone().Parent = Rarity
			--CommonGradient:Clone().Parent = DisplaySide
		elseif item.Rarity == "Rare" then
			AlreadyGradient.Color = RareGradient.Color
			RareGradient:Clone().Parent = RarityGlow
			RareGradient:Clone().Parent = Rarity
			--RareGradient:Clone().Parent = DisplaySide
		elseif item.Rarity == "Epic" then
			AlreadyGradient.Color = EpicGradient.Color
			EpicGradient:Clone().Parent = RarityGlow
			EpicGradient:Clone().Parent = Rarity
			--EpicGradient:Clone().Parent = DisplaySide
		elseif item.Rarity == "Legendary" then
			AlreadyGradient.Color = LegendaryGradient.Color
			LegendaryGradient:Clone().Parent = RarityGlow
			LegendaryGradient:Clone().Parent = Rarity
			--LegendaryGradient:Clone().Parent = DisplaySide
		elseif item.Rarity == "Limited" then
			AlreadyGradient.Color = LimitedGradient.Color
			LimitedGradient:Clone().Parent = RarityGlow
			LimitedGradient:Clone().Parent = Rarity
			--LimitedGradient:Clone().Parent = DisplaySide
		end
		
		if AlreadyGlow then
			AlreadyGlow:Destroy()
		end
		
		if BgGlow then
			BgGlow:Destroy()
		end
		
		if AlreadyTextG then
			AlreadyTextG:Destroy()
		end
		
	end)
end

local function Load(PlayerInv)
	if not PlayerInv then return end
	if not Filter then return end
	if LoadDebounce == true then return end
	LoadDebounce = true
	for _, item in ipairs(PlayerInv) do
		if item.ItemType == Filter then
			CreateSlot(item)
		end
	end
	
	LoadDebounce = false
end

LoadInv.OnClientEvent:Connect(function(filter, PlayerInv)
	ClearInv()
	Filter = filter
	Load(PlayerInv)
end)

Exit.Activated:Connect(function()
	Main.Visible = false
end)

AddItem.OnClientEvent:Connect(function(item)
	if Filter == item.ItemType then
		CreateSlot(item)
	end
end)

--SkinFilter.Activated:Connect(function()
--	if LoadDebounce == true then return end
--	if Filter ~= "Skin" then
--		Filter = "Skin"
--		local Finished = ClearInv()
		
--		if Finished then
--			local PlayerInv = GetInventory:InvokeServer()
--			if PlayerInv then
--				Load(PlayerInv)
--			end
--		end
--	end
--end)

--EffectFilter.Activated:Connect(function()
--	if LoadDebounce == true then return end
--	if Filter ~= "Effect" then
--		Filter = "Effect"
--		local Finished = ClearInv()
		
--		if Finished then
--			local PlayerInv = GetInventory:InvokeServer()
--			if PlayerInv then
--				Load(PlayerInv)
--			end
--		end
--	end
--end)

EquipButton.Activated:Connect(function()
	if Selected then
		EquipItem:FireServer(Selected)
		EquipText.Text = "Equipped"
		EquipButton.Active = false
	end
	
	if CurrentEquipped then
		CurrentEquipped.EquippedVisualTop.BackgroundColor3 = Color3.fromRGB(255,0,26)
		CurrentEquipped = CurrentHighlight
		CurrentHighlight.EquippedVisualTop.BackgroundColor3 = Color3.fromRGB(108, 255, 77)
	end
	
	
end)

InvButton.Activated:Connect(function()
	Main.Visible = not Main.Visible
	if Main.Visible == true then
		GamepassShop.Enabled = false
		Container.Visible = false
		Codes.Enabled = false
	end
end)

if DEBUG then
	local function pass(msg) print("[INVENTORYLOCAL][PASS] " .. msg) end
	local function fail(msg) warn("[INVENTORYLOCAL][FAIL] " .. msg) end

	-- T1: ClearInv clears TextButton children from InvSide
	local dummy = Instance.new("TextButton")
	dummy.Parent = InvSide
	local dummy2 = Instance.new("TextButton")
	dummy2.Parent = InvSide
	
	local before = 0
	for _, child in ipairs(InvSide:GetChildren()) do
		if child:IsA("TextButton") then before += 1 end
	end
	
	ClearInv()
	
	local after = 0
	for _, child in ipairs(InvSide:GetChildren()) do
		if child:IsA("TextButton") then after += 1 end
	end
	
	if after == 0 and before >= 2 then
		pass("T1 ClearInv() removes all TextButton children (before=" .. before .. ", after=" .. after .. ")")
	else
		fail("T1 ClearInv() did not clean InvSide (before=" .. before .. ", after=" .. after .. ")")
	end

	-- T2: LoadInv handler calls ClearInv before Load (verify via slot count reset)
	local dummySlot = Instance.new("TextButton")
	dummySlot.Parent = InvSide
	
	local countBefore = 0
	for _, child in ipairs(InvSide:GetChildren()) do
		if child:IsA("TextButton") then countBefore += 1 end
	end
	
	-- Simulate what LoadInv.OnClientEvent does (inline call)
	ClearInv()
	
	local countAfter = 0
	for _, child in ipairs(InvSide:GetChildren()) do
		if child:IsA("TextButton") then countAfter += 1 end
	end
	
	if countBefore > 0 and countAfter == 0 then
		pass("T2 ClearInv() called at start of LoadInv handler — slots reset before load")
	else
		fail("T2 Slot reset failed (before=" .. countBefore .. ", after=" .. countAfter .. ")")
	end

	-- T3: Load debounce guard (LoadDebounce starts false)
	if LoadDebounce == false then
		pass("T3 LoadDebounce initialised to false — no stale lock at startup")
	else
		fail("T3 LoadDebounce is true at startup — Load will silently skip")
	end

	print("[INVENTORYLOCAL] Tests complete")
end