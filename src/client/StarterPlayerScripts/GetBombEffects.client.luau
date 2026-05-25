local replicatedStorage = game:GetService("ReplicatedStorage")
local players = game:GetService("Players")
local tweenService = game:GetService("TweenService")

local getBombEvent = replicatedStorage:WaitForChild("GetBombEvent")
local localPlayer = players.LocalPlayer
local currentCamera = workspace.CurrentCamera
local playerGui = localPlayer:WaitForChild("PlayerGui")
local getBombGui = playerGui:WaitForChild("GetBombGui")
local loseBombFlash = getBombGui:WaitForChild("LoseBombFlash")
local getBombFlash = getBombGui:WaitForChild("GetBombFlash")

local flashTweenInfo = TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local fovTweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local RadialVignette = getBombGui:WaitForChild("RadialVignette")

local SFXEventBindable = replicatedStorage:WaitForChild("SFXEventBindable")

local endbombeffects = replicatedStorage:WaitForChild("endbombeffects")

local pulseTween
local pulseActive = false

local function startPulse()
	if pulseActive then return end
	pulseActive = true
	
	local fadeIn = tweenService:Create(RadialVignette, flashTweenInfo, {ImageTransparency = 0})
	local fadeOut = tweenService:Create(RadialVignette, flashTweenInfo, {ImageTransparency = 0.25})

	coroutine.wrap(function()
		while pulseActive do
			fadeIn:Play()
			fadeIn.Completed:Wait()
			fadeOut:Play()
			fadeOut.Completed:Wait()
		end
	end)()
end

local function stopPulse()
	pulseActive = false
	RadialVignette.ImageTransparency = 0.5
end

local players = game:GetService("Players")
local runService = game:GetService("RunService")

local player = players.LocalPlayer
local camera = workspace.CurrentCamera

local intensity = 0.5
local shakeDuration = 2
local shakeSpeed = 30

local function shakeCamera(duration, maxIntensity)
	local startTime = tick()
	local originalCFrame = camera.CFrame

	local connection
	connection = runService.RenderStepped:Connect(function()
		local elapsed = tick() - startTime
		if elapsed > duration then
			camera.CFrame = originalCFrame
			connection:Disconnect()
			return
		end

		-- random offset
		local offset = Vector3.new(
			math.random() * 2 - 1,
			math.random() * 2 - 1,
			math.random() * 2 - 1
		) * maxIntensity

		camera.CFrame = originalCFrame * CFrame.new(offset)
	end)
end

getBombEvent.OnClientEvent:Connect(function(haveBomb)
	print("recieved")
	if haveBomb == true then
		print("check1")
		SFXEventBindable:Fire("Impact")
		SFXEventBindable:Fire("Heartbeat")
		getBombFlash.BackgroundTransparency = 0
		local flashTween = tweenService:Create(getBombFlash, flashTweenInfo, {BackgroundTransparency = 1})
		flashTween:Play()
		RadialVignette.Visible = true
		local fovTween = tweenService:Create(currentCamera, fovTweenInfo, {FieldOfView = 90})
		fovTween:Play()
		
		startPulse()
	elseif haveBomb == false then
		print("check1")
		SFXEventBindable:Fire("OtherImpact")
		SFXEventBindable:Fire("EndHeartbeat")
		loseBombFlash.BackgroundTransparency = 0
		local flashTween = tweenService:Create(loseBombFlash, flashTweenInfo, {BackgroundTransparency = 1})
		flashTween:Play()
		RadialVignette.Visible = false
		local fovTween = tweenService:Create(currentCamera, fovTweenInfo, {FieldOfView = 70})
		fovTween:Play()
		
		stopPulse()
	end
end)

endbombeffects.OnClientEvent:Connect(function()
	stopPulse()
	RadialVignette.Visible = false
	RadialVignette.ImageTransparency = 0.5
	SFXEventBindable:Fire("EndHeartbeat")
	
end)

