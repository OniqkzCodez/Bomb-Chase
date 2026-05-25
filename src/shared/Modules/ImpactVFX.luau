local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Pooling = require(ReplicatedStorage.Modules:WaitForChild("Pooling"))

local ImpactVFX = {}

local activeEffectParts = {}
local effectPartCount = 0

local effectPool = nil

-- Packing Logic
function ImpactVFX.PackColor(c: Color3): number
	local r = math.floor(c.R * 255)
	local g = math.floor(c.G * 255)
	local b = math.floor(c.B * 255)
	return bit32.bor(bit32.lshift(r, 16), bit32.lshift(g, 8), b)
end

function ImpactVFX.UnpackColor(packed: number): Color3
	local r = bit32.band(bit32.rshift(packed, 16), 0xFF)
	local g = bit32.band(bit32.rshift(packed, 8), 0xFF)
	local b = bit32.band(packed, 0xFF)
	return Color3.fromRGB(r, g, b)
end

-- internal list management
local function swapRemoveEffect(index)
	local lastIndex = effectPartCount
	if index ~= lastIndex then
		activeEffectParts[index] = activeEffectParts[lastIndex]
	end
	activeEffectParts[lastIndex] = nil
	effectPartCount -= 1
end

function ImpactVFX.Init()
	if effectPool then return end -- Already init
	
	local effectTemplate = Instance.new("Part")
	effectTemplate.Size = vector.create(2, 1, 1)
	effectTemplate.CanCollide = false
	effectTemplate.CanQuery = false
	effectTemplate.CanTouch = false
	effectTemplate.Anchored = true
	effectTemplate.CastShadow = false
	
	effectPool = Pooling:Create(100, effectTemplate)
	effectTemplate:Destroy()
	
	-- Start Render Loop
	RunService.PreRender:Connect(function()
		local now = os.clock()
		local i = 1
		while i <= effectPartCount do
			local data = activeEffectParts[i]
			local elapsed = now - data.startTime
			local alpha = math.min(elapsed * data.invDuration, 1)
			
			local currentLocalOffset = data.startLocalOffset:Lerp(data.endLocalOffset, alpha)
			local sinAlpha = math.sin(alpha * 3.14159)
			local normalOffset = data.startOffset + (sinAlpha * data.peakDist) + (alpha * 3)
			local worldPos = data.basePos + currentLocalOffset + data.normal * normalOffset
			
			local currentRot = data.initialRot:Lerp(data.targetRot, alpha)
			data.part.CFrame = CFrame.new(worldPos) * CFrame.Angles(0, -data.angle, 0) * currentRot
			data.part.Transparency = alpha
			
			if alpha >= 1 then
				Pooling:Destroy(effectPool, data.part)
				swapRemoveEffect(i)
			else
				i += 1
			end
		end
	end)
end

type VFXConfig = {
	DurationMin: number?,
	DurationMax: number?,
	PartCount: number?,
	SurfaceType: Enum.SurfaceType?
}

function ImpactVFX.Spawn(pos: Vector3, color: Color3, material: Enum.Material, radius: number, surfaceNormal: Vector3?, config: VFXConfig?)
	if not effectPool then ImpactVFX.Init() end

	local normal = surfaceNormal or vector.create(0, 1, 0)
	local numParts = config and config.PartCount or 14
	local angleInc = math.pi * 2 / numParts
	local rng = Random.new()
	local now = os.clock()
	
	local dMin = config and config.DurationMin or 1.2
	local dMax = config and config.DurationMax or 2.0
	local surface = config and config.SurfaceType or Enum.SurfaceType.Studs
	
	local baseCFrame = CFrame.lookAlong(pos, normal)
	local rightVec = baseCFrame.RightVector
	local upVec = baseCFrame.UpVector
	
	for i = 1, numParts do
		local angle = i * angleInc
		local cosAngle, sinAngle = math.cos(angle), math.sin(angle)
		local localOffset = (rightVec * cosAngle + upVec * sinAngle) * radius
		
		local p = Pooling:GetObject(effectPool)
		p.Color = color
		p.Material = material
		p.TopSurface = surface
		p.BottomSurface = surface
		p.LeftSurface = surface
		p.RightSurface = surface
		p.FrontSurface = surface
		p.BackSurface = surface
		
		local rx, ry, rz = rng:NextNumber(-3, 3), rng:NextNumber(-3, 3), rng:NextNumber(-3, 3)
		local initialRot = CFrame.Angles(rx, ry, rz)
		local startOffset = -3
		
		-- Initial placement
		local startPos = pos + localOffset + normal * startOffset
		p.CFrame = CFrame.new(startPos) * CFrame.Angles(0, -angle, 0) * initialRot
		p.Parent = workspace
		
		local endLocalOffset = localOffset * 2
		local peakDist = rng:NextNumber(3, 6)
		
		effectPartCount += 1
		activeEffectParts[effectPartCount] = {
			part = p,
			startTime = now,
			invDuration = 1 / rng:NextNumber(dMin, dMax),
			peakDist = peakDist,
			startOffset = startOffset,
			angle = angle,
			initialRot = initialRot,
			targetRot = CFrame.Angles(rng:NextNumber(-5, 5), rng:NextNumber(-5, 5), rng:NextNumber(-5, 5)),
			basePos = pos,
			normal = normal,
			startLocalOffset = localOffset,
			endLocalOffset = endLocalOffset,
		}
	end
end

return ImpactVFX
