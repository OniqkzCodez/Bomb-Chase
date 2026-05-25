local TS = game:GetService("TweenService")
local SoundS = game:GetService("SoundService")
local CP = game:GetService("ContentProvider")
local L = game:GetService("Lighting")

local UiEffect = {}

local CLICK_SOUND_ID = "rbxassetid://6586979979"
local HOVER_SOUND_ID = "rbxassetid://6895079853"

local TWEEN_HOVER = TweenInfo.new(0.3, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out)
local TWEEN_CLICK = TweenInfo.new(0.5, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out)
local TWEEN_POPUP = TweenInfo.new(0.5, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out)
local TWEEN_BLUR = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local soundCache = {}

local function getSound(id)
	if not soundCache[id] then
		local sound = Instance.new("Sound")
		sound.SoundId = id
		sound.Parent = SoundS
		soundCache[id] = sound
	end
	return soundCache[id]
end

task.spawn(function()
	local sounds = {getSound(CLICK_SOUND_ID), getSound(HOVER_SOUND_ID)}
	CP:PreloadAsync(sounds)
end)

local function playSound(id)
	local sound = getSound(id)
	sound:Play()
end

function UiEffect.Bind(button, callback, target)
	target = target or button
	if not target:IsA("GuiObject") then return end
	
	local originalSize = target.Size
	local isHovered = false
	local currentTween = nil
	local debounce = false

	local function playTween(tweenInfo, sizeScale)
		if currentTween then currentTween:Cancel() end
		
		local newSize = UDim2.new(
			originalSize.X.Scale * sizeScale, originalSize.X.Offset * sizeScale,
			originalSize.Y.Scale * sizeScale, originalSize.Y.Offset * sizeScale
		)
		
		currentTween = TS:Create(target, tweenInfo, {Size = newSize})
		currentTween:Play()
	end

	button.MouseEnter:Connect(function()
		if debounce then return end
		isHovered = true
		playSound(HOVER_SOUND_ID)
		playTween(TWEEN_HOVER, 1.05)
	end)

	button.MouseLeave:Connect(function()
		isHovered = false
		playTween(TWEEN_HOVER, 1)
	end)

	button.Activated:Connect(function()
		if debounce then return end
		debounce = true
		
		playSound(CLICK_SOUND_ID)
		
		playTween(TWEEN_CLICK, isHovered and 1.2 or 1.15)
		
		task.delay(0.1, function()
			if not target.Parent then return end
			playTween(TWEEN_CLICK, isHovered and 1.05 or 1)
			debounce = false
		end)
		
		if callback then callback() end
	end)
	
	button.Destroying:Connect(function()
		if currentTween then currentTween:Cancel() end
	end)
end


function UiEffect.AnimateContainer(container, isVisible, originalPos)
	if not container then return end
	
	local blur = L:FindFirstChild("UiBlur")
	if not blur then
		blur = Instance.new("BlurEffect")
		blur.Name = "UiBlur"
		blur.Size = 0
		blur.Parent = L
	end
	
	local xScale, xOffset = originalPos.X.Scale, originalPos.X.Offset
	
	if isVisible then
		container.Position = UDim2.new(xScale, xOffset, 2, 0)
		container.Visible = true
		
		local t1 = TS:Create(container, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(xScale, xOffset, 0.4, 0)})
		t1:Play()
		t1.Completed:Connect(function()
			TS:Create(container, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = originalPos}):Play()
		end)
		
		TS:Create(blur, TWEEN_BLUR, {Size = 16}):Play()
	else
		local t1 = TS:Create(container, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(xScale, xOffset, 0.4, 0)})
		t1:Play()
		
		t1.Completed:Connect(function()
			local t2 = TS:Create(container, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(xScale, xOffset, 2, 0)})
			t2:Play()
			t2.Completed:Connect(function()
				container.Visible = false
				container.Position = originalPos
			end)
		end)
		
		TS:Create(blur, TWEEN_BLUR, {Size = 0}):Play()
	end
end

return UiEffect
