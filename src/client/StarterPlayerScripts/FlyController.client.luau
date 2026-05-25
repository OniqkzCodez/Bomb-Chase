--local Players = game:GetService("Players")
--local UserInputService = game:GetService("UserInputService")
--local RunService = game:GetService("RunService")
--local SoundService = game:GetService("SoundService")
--local ReplicatedStorage = game:GetService("ReplicatedStorage")
--local CollectionService = game:GetService("CollectionService")

--type ToolConfig = {
--	Speed: number
--}

--local MAX_SPEED = 100
--local FLASH_DURATION = 15
--local IDLE_FLY_SPEED = 30
--local FLASH_ACCEL_TIME = 0.1
--local BASE_FOV = 70
--local MAX_FOV = 120
--local CRATER_SPEED_THRESHOLD = 100
--local IDLE_TILT = math.rad(35)
--local FLASH_TILT = math.rad(-10)
--local MAX_ROLL_ANGLE = math.rad(45)
--local BOB_AMPLITUDE = 1
--local BOB_SPEED = 1
--local ARM_PITCH_INTENSITY = 0.5
--local ARM_ROLL_INTENSITY = 0.5
--local FLY_IDLE_ANIM_ID = "rbxassetid://131867585274850"
--local FLY_MOVE_ANIM_ID = "rbxassetid://81580904068133"
--local NPC_TAG = "NPC"

--local player = Players.LocalPlayer
--local camera = workspace.CurrentCamera
--local Remote = ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild("FlyRemote") :: RemoteEvent
--local EditRemote = ReplicatedStorage.RemoteEvents:WaitForChild("EditRemote") :: RemoteEvent
--local CraterModule = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("CraterModule"))
--local ImpactVFX = require(ReplicatedStorage.Modules:WaitForChild("ImpactVFX"))
--local PlayerModule = require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"))
--local Controls = PlayerModule:GetControls()

--local ToolConfigCache: { [Tool]: ToolConfig } = {}
--setmetatable(ToolConfigCache, { __mode = "k" })

--local isFlying = false
--local isFlashing = false
--local flashStartTime = 0
--local currentVelocity = vector.zero
--local currentRoll = 0
--local currentBaseTilt = IDLE_TILT
--local accelerationTime = 0
--local bobTimer = 0
--local lastCamLookX = 0
--local impactTime = 0
--local impactBobDirection = vector.create(0, 1, 0)
--local currentArmX, currentArmZ = 0, 0
--local lastCraterTime = 0

--local heartbeatConn: RBXScriptConnection?
--local inputConn: RBXScriptConnection?
--local renderConn: RBXScriptConnection?
--local linearVel: LinearVelocity?
--local alignOri: AlignOrientation?
--local forceField: ForceField?
--local flyIdleTrack: AnimationTrack?
--local flyMoveTrack: AnimationTrack?
--local flyScreenGui: ScreenGui?
--local leftShoulder: Motor6D?
--local rightShoulder: Motor6D?
--local leftShoulderC0: CFrame?
--local rightShoulderC0: CFrame?
--local flyTrails: { Trail } = {}

--local function getToolConfig(tool: Tool): ToolConfig?
--	if not (tool and tool:IsA("Tool") and tool.Name == "Fly") then return nil end
--	if ToolConfigCache[tool] then return ToolConfigCache[tool] end
	
--	local config: ToolConfig = { Speed = MAX_SPEED }
--	local folder = tool:FindFirstChild("Configuration")
--	if folder and folder:FindFirstChild("Speed") and folder.Speed:IsA("NumberValue") then
--		config.Speed = folder.Speed.Value
--	end
	
--	ToolConfigCache[tool] = config
--	tool.Destroying:Connect(function() ToolConfigCache[tool] = nil end)
--	return config
--end

--local function setCollision(char: Model, group: string)
--	for _, p in char:GetDescendants() do
--		if p:IsA("BasePart") then
--			p.CollisionGroup = group
--		end
--	end
--end

--local function spawnImpactEffectParts(pos: Vector3, color: Color3, material: Enum.Material, radius: number, normal: Vector3?, noStuds: boolean, durationOverrides: {number}?, numPartsOverride: number?)
--	local surfaceType = if noStuds then Enum.SurfaceType.Smooth else Enum.SurfaceType.Studs
--	local dMin = if durationOverrides then durationOverrides[1] else 0.6
--	local dMax = if durationOverrides then durationOverrides[2] else 1.0
	
--	ImpactVFX.Spawn(pos, color, material, radius, normal, {
--		DurationMin = dMin,
--		DurationMax = dMax,
--		PartCount = numPartsOverride,
--		SurfaceType = surfaceType
--	})
--end

--local activeSounds: { [string]: Sound } = {}

--local function playSFX(name: string, loop: boolean?)
--	local char = player.Character
--	local root = char and char:FindFirstChild("HumanoidRootPart")
--	if not root then return end
	
--	local sfxFolder = SoundService:FindFirstChild("SFX")
--	local template = sfxFolder and sfxFolder:FindFirstChild(name)
--	if not (template and template:IsA("Sound")) then return end

--	if loop == false then
--		local active = activeSounds[name]
--		if active then
--			active:Stop()
--			active:Destroy()
--			activeSounds[name] = nil
--		end
--		return
--	end

--	local sound = template:Clone()
--	sound.Name = "SFX_" .. name
--	sound.RollOffMode = Enum.RollOffMode.Linear
--	sound.RollOffMinDistance = 10
--	sound.RollOffMaxDistance = 100
--	sound.Parent = root
	
--	if name == "land" then
--		sound.Volume = 0.5
--		sound:Play()
--		local TweenService = game:GetService("TweenService")
--		local fade = TweenService:Create(sound, TweenInfo.new(0.5), {Volume = 0})
--		fade:Play()
--		fade.Completed:Once(function() sound:Destroy() end)
--	elseif loop then
--		if activeSounds[name] then activeSounds[name]:Destroy() end
--		activeSounds[name] = sound
--		sound.Looped = true
--		sound:Play()
--	else
--		sound:Play()
--		sound.Ended:Once(function() sound:Destroy() end)
--	end
--end

--local function triggerImpact(pos: Vector3, part: BasePart?, normal: Vector3, speed: number)
--	impactTime = os.clock()
--	impactBobDirection = normal
--	playSFX("land")
--	spawnImpactEffectParts(pos, if part then part.Color else Color3.new(0.8, 0.8, 0.8), if part then part.Material else Enum.Material.Plastic, CraterModule.GetDynamicRadius(speed, 0.375), normal, false)
--end

--local function toggleFlash(char: Model)
--	isFlashing = not isFlashing
--	if isFlashing then
--		flashStartTime = os.clock()
--		accelerationTime = 0
--		setCollision(char, "NeverCollide")
--		playSFX("vineboom")
--		playSFX("wind", true)
--		local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
--		if root then spawnImpactEffectParts(root.Position - root.CFrame.LookVector * 1.5, Color3.new(1, 1, 1), Enum.Material.Plastic, 8, root.CFrame.LookVector, true) end
--	else
--		setCollision(char, "Default")
--		playSFX("wind", false)
--	end
--end

--local function createFlyUI(): ScreenGui
--	local sg = Instance.new("ScreenGui")
--	sg.Name = "FlyUI"
--	sg.ResetOnSpawn = false
	
--	if UserInputService.TouchEnabled then
--		-- Mobile UI: "Cool" button with corners and transparency
--		local btn = Instance.new("TextButton")
--		btn.Name = "FlashButton"
--		btn.Size = UDim2.fromOffset(80, 80)
--		btn.AnchorPoint = Vector2.new(1, 1)
--		btn.Position = UDim2.new(1, -20, 0.6, 0) -- Right side, above jump
--		btn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
--		btn.BackgroundTransparency = 0.4
--		btn.Text = "⚡"
--		btn.TextColor3 = Color3.new(1, 1, 0)
--		btn.TextSize = 40
--		btn.Font = Enum.Font.GothamBold
--		btn.Parent = sg
		
--		local corner = Instance.new("UICorner")
--		corner.CornerRadius = UDim.new(0.3, 0) -- Cool rounded corners
--		corner.Parent = btn
		
--		local uiStroke = Instance.new("UIStroke")
--		uiStroke.Color = Color3.new(1,1,1)
--		uiStroke.Thickness = 2
--		uiStroke.Transparency = 0.5
--		uiStroke.Parent = btn

--		btn.Activated:Connect(function()
--			if player.Character then toggleFlash(player.Character) end
--		end)
--	else
--		-- Desktop UI
--		local l = Instance.new("TextLabel")
--		l.Size = UDim2.new(0, 200, 0, 50)
--		l.Position = UDim2.new(0.5, -100, 0.85, 0)
--		l.BackgroundTransparency = 1
--		l.Text = "E to Flash."
--		l.TextColor3 = Color3.new(1, 1, 1)
--		l.TextSize = 24
--		l.Font = Enum.Font.GothamBold
--		l.TextStrokeTransparency = 0.5
--		l.Parent = sg
--	end
	
--	sg.Parent = player:WaitForChild("PlayerGui")
--	return sg
--end

--local function getMoveDir(): Vector3
--	local d = vector.zero
	
--	-- Unify PC (WASD) and Mobile (Thumbstick) inputs using Roblox's PlayerModule
--	-- Controls:GetMoveVector() returns local input: Z<0 is forward, X>0 is right
--	local inputVec = Controls:GetMoveVector()
	
--	-- Forward/Back -> Camera Look
--	if math.abs(inputVec.Z) > 0 then
--		d -= camera.CFrame.LookVector * inputVec.Z
--	end
	
--	-- Left/Right -> Camera Right
--	if math.abs(inputVec.X) > 0 then
--		d += camera.CFrame.RightVector * inputVec.X
--	end
	
--	-- Vertical Overrides (PC Only mostly, unless mobile has jump button wired)
--	-- To allow true mobile jump/descent, we might rely on camera pitch (Lookup/Lookdown is handled by above lines)
--	-- But keeping explicit keys for desktop/gamepad convenience
--	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
--		d += vector.create(0, 1, 0)
--	end
--	if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
--		d += vector.create(0, -1, 0)
--	end
	
--	-- Humanoid.Jump is often a good proxy for cross-platform 'Ascend' instruction
--	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
--	if hum and hum.Jump then
--		d += vector.create(0, 1, 0)
--	end
	
--	return if d.Magnitude > 0 then d.Unit else vector.zero
--end

--local function updateFlight(dt: number)
--	local char = player.Character
--	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
--	if not (isFlying and linearVel and alignOri and root) then return end
	
--	local moveDir = getMoveDir()
--	local now = os.clock()
	
--	if isFlashing then
--		if now - flashStartTime < 0.5 then
--			moveDir = camera.CFrame.LookVector
--		else
--			local backwardComponent = -camera.CFrame.LookVector
--			local dotBackward = moveDir:Dot(backwardComponent)
--			if dotBackward > 0.5 then
--				moveDir = camera.CFrame.LookVector
--			end
--		end
--	end
	
--	local hasInput = moveDir.Magnitude > 0
	
--	if flyIdleTrack and flyMoveTrack then
--		local flashMove = isFlashing and hasInput
--		if flashMove and not flyMoveTrack.IsPlaying then
--			flyIdleTrack:Stop(0.2)
--			flyMoveTrack:Play(0.2)
--		elseif not flashMove and not flyIdleTrack.IsPlaying then
--			flyMoveTrack:Stop(0.2)
--			flyIdleTrack:Play(0.2)
--		end
--	end
	
--	if isFlashing and (now - flashStartTime > FLASH_DURATION or (now - flashStartTime > 0.5 and not hasInput)) then
--		isFlashing = false
--		setCollision(char :: Model, "Default")
--		playSFX("wind", false)
--	end
	
--	accelerationTime = if hasInput then (if isFlashing then math.min(accelerationTime + dt, FLASH_ACCEL_TIME) else 1) else 0
--	local speedLimit = if isFlashing then MAX_SPEED * math.min(accelerationTime/FLASH_ACCEL_TIME, 1) else IDLE_FLY_SPEED
	
--	local lerpSpeed = if hasInput then (if isFlashing then 50 else 100) else 10
--	currentVelocity = currentVelocity:Lerp(moveDir * speedLimit, math.min(lerpSpeed * dt, 1))
--	linearVel.VectorVelocity = currentVelocity
	
--	local curSpeed = currentVelocity.Magnitude
--	if curSpeed < 0.5 and not hasInput then
--		bobTimer += dt * BOB_SPEED
--		linearVel.VectorVelocity = vector.create(0, math.sin(bobTimer) * BOB_AMPLITUDE, 0)
--	else
--		bobTimer = 0
--	end
	
--	local targetFOV = if isFlashing then BASE_FOV + (MAX_FOV - BASE_FOV) * (curSpeed / MAX_SPEED) else BASE_FOV
--	camera.FieldOfView += (targetFOV - camera.FieldOfView) * math.min(dt * 5, 1)
	
--	local look = camera.CFrame.LookVector
--	local lookXZ = vector.create(look.X, 0, look.Z)
--	local currentAngle = math.atan2(look.X, look.Z)
--	local angleDiff = currentAngle - lastCamLookX
	
--	if angleDiff > math.pi then angleDiff -= math.pi * 2
--	elseif angleDiff < -math.pi then angleDiff += math.pi * 2 end
	
--	local turnRate = if lookXZ.Magnitude > 0.1 then angleDiff / dt else 0
--	lastCamLookX = if lookXZ.Magnitude > 0.1 then currentAngle else lastCamLookX
	
--	local localMove = if curSpeed > 1 then camera.CFrame:VectorToObjectSpace(moveDir) else vector.zero
--	local pitchMagnitude = if isFlashing then FLASH_TILT else IDLE_TILT
--	local rollMagnitude = pitchMagnitude * 0.5
--	local flashPitchBoost = if isFlashing then -look.Y * math.rad(45) else 0
--	local targetTiltX = -localMove.Z * pitchMagnitude + flashPitchBoost
--	local targetTiltZ = -localMove.X * rollMagnitude
--	local tiltLerpSpeed = if isFlashing then 35 else 20
--	currentBaseTilt += (targetTiltX - currentBaseTilt) * math.min(dt * tiltLerpSpeed, 1)
--	currentRoll += (targetTiltZ - currentRoll) * math.min(dt * tiltLerpSpeed, 1)
	
--	local maxBankAngle = if isFlashing then math.rad(90) else MAX_ROLL_ANGLE
--	local bankingSensitivity = if isFlashing then 0.25 else 0.1
--	local turnBanking = math.clamp(turnRate * bankingSensitivity, -1, 1) * math.clamp(curSpeed / 10, 0, 1) * maxBankAngle
	
--	alignOri.Responsiveness = if isFlashing then 50 else 20
--	local flatLook = vector.create(look.X, 0, look.Z)
--	local yawCFrame = if flatLook.Magnitude > 0.01 then CFrame.lookAt(vector.zero, flatLook.Unit) else CFrame.new()
--	alignOri.CFrame = yawCFrame * CFrame.Angles(-currentBaseTilt, 0, currentRoll + turnBanking)
	
--	for _, trail in flyTrails do
--		trail.Enabled = if isFlashing then true else (curSpeed * 2 > 10)
--		trail.Lifetime = if isFlashing then 0.08 else 0.25
--	end
	
--	if isFlashing and curSpeed * 2 > CRATER_SPEED_THRESHOLD and now - lastCraterTime > 0.1 then
--		local origin, dirFull = CraterModule.GetCollisionRay(root.Position, currentVelocity.Unit, curSpeed * 2)
--		local rayParams = RaycastParams.new()
--		rayParams.FilterDescendantsInstances = { char }
--		rayParams.FilterType = Enum.RaycastFilterType.Exclude
--		local result = workspace:Raycast(origin, dirFull, rayParams)
--		if result then
--			lastCraterTime = now
--			triggerImpact(result.Position, result.Instance :: BasePart?, result.Normal, curSpeed * 2)
--			Remote:FireServer(result.Position, result.Normal, result.Instance, curSpeed * 2)
--		end
--	end
--end

--local function stopFlying(char: Model)
--	if not isFlying then return end
--	isFlying = false
--	isFlashing = false
	
--	if heartbeatConn then heartbeatConn:Disconnect() heartbeatConn = nil end
--	if inputConn then inputConn:Disconnect() inputConn = nil end
--	if renderConn then renderConn:Disconnect() renderConn = nil end
	
--	playSFX("wind", false)
--	setCollision(char, "Default")
--	if flyScreenGui then flyScreenGui:Destroy() flyScreenGui = nil end
	
--	local hum = char:FindFirstChildOfClass("Humanoid")
--	if hum then hum.PlatformStand = false end
	
--	if linearVel then linearVel:Destroy() linearVel = nil end
--	if alignOri then alignOri:Destroy() alignOri = nil end
--	if forceField then forceField:Destroy() forceField = nil end

--	for _, trail in flyTrails do if trail then trail:Destroy() end end
--	table.clear(flyTrails)
	
--	if flyIdleTrack then flyIdleTrack:Stop(0.2) flyIdleTrack = nil end
--	if flyMoveTrack then flyMoveTrack:Stop(0.2) flyMoveTrack = nil end
	
--	if leftShoulder and leftShoulderC0 then leftShoulder.C0 = leftShoulderC0 end
--	if rightShoulder and rightShoulderC0 then rightShoulder.C0 = rightShoulderC0 end
--	leftShoulder, rightShoulder = nil, nil
--	leftShoulderC0, rightShoulderC0 = nil, nil
	
--	currentRoll, lastCamLookX, accelerationTime = 0, 0, 0
--	camera.FieldOfView = BASE_FOV
--end

--local function startFlying(char: Model, config: ToolConfig)
--	if isFlying then return end
--	local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
--	local hum = char:FindFirstChildOfClass("Humanoid")
--	if not (root and hum) then return end
	
--	isFlying = true
--	isFlashing = false
--	currentVelocity = vector.zero
--	accelerationTime = 0
--	bobTimer = 0
--	currentBaseTilt = IDLE_TILT
--	flyScreenGui = createFlyUI()
	
--	local att = root:FindFirstChild("RootAttachment") or Instance.new("Attachment", root)
--	att.Name = "RootAttachment"
--	forceField = Instance.new("ForceField", char)
--	forceField.Visible = false
--	hum.PlatformStand = true
	
--	linearVel = Instance.new("LinearVelocity", root)
--	linearVel.Attachment0 = att :: Attachment
--	linearVel.MaxForce = math.huge
	
--	alignOri = Instance.new("AlignOrientation", root)
--	alignOri.Attachment0 = att :: Attachment
--	alignOri.Mode = Enum.OrientationAlignmentMode.OneAttachment
--	alignOri.MaxTorque = math.huge
--	alignOri.Responsiveness = 10
	
--	local animator = hum:FindFirstChildOfClass("Animator")
--	if animator then
--		local idleAnim = Instance.new("Animation")
--		idleAnim.AnimationId = FLY_IDLE_ANIM_ID
--		local moveAnim = Instance.new("Animation")
--		moveAnim.AnimationId = FLY_MOVE_ANIM_ID
--		flyIdleTrack = animator:LoadAnimation(idleAnim)
--		flyMoveTrack = animator:LoadAnimation(moveAnim)
--		if flyIdleTrack then
--			flyIdleTrack.Priority = Enum.AnimationPriority.Action
--			flyIdleTrack.Looped = true
--			flyIdleTrack:Play(0.2)
--		end
--		if flyMoveTrack then flyMoveTrack.Priority = Enum.AnimationPriority.Action flyMoveTrack.Looped = true end
--	end
	
--	local torso = char:FindFirstChild("Torso")
--	if torso then
--		leftShoulder = torso:FindFirstChild("Left Shoulder") :: Motor6D?
--		rightShoulder = torso:FindFirstChild("Right Shoulder") :: Motor6D?
--		if leftShoulder then leftShoulderC0 = leftShoulder.C0 end
--		if rightShoulder then rightShoulderC0 = rightShoulder.C0 end
--	end
	
--	local limbNames = {"Left Arm", "Right Arm", "Left Leg", "Right Leg"}
--	for _, name in limbNames do
--		local limb = char:FindFirstChild(name) :: BasePart?
--		if not limb then continue end
--		local a0, a1 = Instance.new("Attachment", limb), Instance.new("Attachment", limb)
--		a0.Position, a1.Position = vector.create(0, -0.8, 0.1), vector.create(0, -0.8, -0.1)
--		local trail = Instance.new("Trail", limb)
--		trail.Attachment0, trail.Attachment1 = a0, a1
--		trail.Color = ColorSequence.new(Color3.new(1, 1, 1))
--		trail.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
--		trail.LightInfluence, trail.LightEmission, trail.Lifetime = 0, 1, 0.3
--		trail.WidthScale = NumberSequence.new(0.2)
--		trail.Enabled = false
--		table.insert(flyTrails, trail)
--	end

--	heartbeatConn = RunService.Heartbeat:Connect(updateFlight)
--	inputConn = UserInputService.InputBegan:Connect(function(input, processed)
--		if processed or input.KeyCode ~= Enum.KeyCode.E then return end
--		toggleFlash(char)
--	end)
	
--	renderConn = RunService.PreRender:Connect(function()
--		if not (isFlying and leftShoulder and rightShoulder and leftShoulderC0 and rightShoulderC0) then return end
--		local targetArmX = if isFlashing then 0 else currentRoll * ARM_ROLL_INTENSITY
--		local targetArmZ = if isFlashing then 0 else currentBaseTilt * ARM_PITCH_INTENSITY
--		currentArmX += (targetArmX - currentArmX) * 0.15
--		currentArmZ += (targetArmZ - currentArmZ) * 0.15
--		leftShoulder.C0 = leftShoulderC0 * CFrame.Angles(currentArmX, 0, currentArmZ)
--		rightShoulder.C0 = rightShoulderC0 * CFrame.Angles(-currentArmX, 0, -currentArmZ)
--	end)
--end

--local function onCharacterAdded(char: Model)
--	char.ChildAdded:Connect(function(child)
--		if child:IsA("Tool") then
--			local config = getToolConfig(child)
--			if config then startFlying(char, config) end
--		end
--	end)
--	char.ChildRemoved:Connect(function(child)
--		if child:IsA("Tool") and child.Name == "Fly" then stopFlying(char) end
--	end)
--	local t = char:FindFirstChild("Fly")
--	if t then local config = getToolConfig(t) if config then startFlying(char, config) end end
--end

--if player.Character then onCharacterAdded(player.Character) end
--player.CharacterAdded:Connect(onCharacterAdded)

--RunService.PreRender:Connect(function()
--	local now = os.clock()
--	local el = now - impactTime
--	if el < 1 then
--		local bob = math.sin(el * 20) * 3 * math.exp(-el * 5)
--		local cf = camera.CFrame
--		camera.CFrame = cf * CFrame.new(-impactBobDirection:Dot(cf.RightVector) * bob, -impactBobDirection:Dot(cf.UpVector) * bob, 0)
--	end
--end)

--EditRemote.OnClientEvent:Connect(function(action, ...)
--	if action ~= "Prepare" then return end
--	local args = {...}
--	local slapper, victim = args[1], args[2]
--	if not slapper or not victim then return end
--	local isNPC = CollectionService:HasTag(slapper, NPC_TAG)
--	local hasBigSlap = slapper:FindFirstChild("BigSlap")
--	if not isNPC and not hasBigSlap then return end
--	local slapperRoot, victimRoot = slapper:FindFirstChild("HumanoidRootPart"), victim:FindFirstChild("HumanoidRootPart")
--	if not (slapperRoot and victimRoot) then return end
--	local dir = (victimRoot.Position - slapperRoot.Position).Unit
--	if dir.Magnitude < 0.1 then dir = slapperRoot.CFrame.LookVector end
--	local impactPos = slapperRoot.Position + dir * 3
--	spawnImpactEffectParts(impactPos, Color3.new(1, 1, 1), Enum.Material.Neon, 10, dir, true, {0.3, 0.5}, 20)
--	local dist = (camera.Focus.Position - impactPos).Magnitude
--	if dist < 50 then impactTime = os.clock() impactBobDirection = dir end
--end)
