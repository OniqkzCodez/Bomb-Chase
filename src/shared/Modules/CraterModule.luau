local Debris = game:GetService("Debris")
local CollectionService = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")

local VoxelDestruct = require(RS.Packages:WaitForChild("VoxelDestruction"))

local CraterModule = {}

local CLEANUP_TIME = 5
local IMPULSE_DURATION = 0.1
local HOLE_RADIUS = 4
local BASE_VOXEL_SIZE = 1
local DEBRIS_COUNT = 15
local REGEN_TIME = 10
local CHUNK_COUNT_MIN = 6
local CHUNK_COUNT_MAX = 7
local SPAM_WINDOW = 1.0

local LastHitRegistry = {}
setmetatable(LastHitRegistry, {__mode = "k"})

function CraterModule.GetDynamicRadius(speed: number, sizeMultiplier: number?): number
	local multiplier = sizeMultiplier or 1
	local factor = math.clamp(speed / 67, 1, 4)
	return HOLE_RADIUS * factor * multiplier
end

function CraterModule.GetCollisionRay(origin: Vector3, direction: Vector3, speed: number): (Vector3, Vector3)
	local speedFactor = math.clamp(speed / 67, 0, 4)
	local rayDistance = 4 + (speedFactor * 3)
	local startPos = origin - (direction * 4)
	local rayDir = direction * (rayDistance + 4)
	return startPos, rayDir
end

function CraterModule.IsProtected(part: BasePart?, extraTag: string?): boolean
	if not part or not part.Parent then return true end
	if part:IsA("Terrain") then return true end
	if part.Name == "Baseplate" or part.Name == "SpawnLocation" then return true end
	
	if CollectionService:HasTag(part, "Crater_Blacklist") then
		return true
	end
	
	if extraTag and CollectionService:HasTag(part, extraTag) then
		return true
	end
	
	local model = part:FindFirstAncestorOfClass("Model")
	if model and model:FindFirstChildOfClass("Humanoid") then
		return true
	end
	
	return false
end

local function setStudsSurfaces(part)
	part.TopSurface = Enum.SurfaceType.Studs
	part.BottomSurface = Enum.SurfaceType.Studs
	part.LeftSurface = Enum.SurfaceType.Studs
	part.RightSurface = Enum.SurfaceType.Studs
	part.FrontSurface = Enum.SurfaceType.Studs
	part.BackSurface = Enum.SurfaceType.Studs
end

local function createChunkParts(position, normal, color, material, multiplier)
	local countMult = multiplier or 1
	local chunkCount = math.ceil(math.random(CHUNK_COUNT_MIN, CHUNK_COUNT_MAX) * countMult)
	local chunkFolder = Instance.new("Folder")
	chunkFolder.Name = "CraterChunks"
	chunkFolder.Parent = workspace
	
	for i = 1, chunkCount do
		local chunk = Instance.new("Part")
		
		local sizeX = math.random(4, 12) / 10
		local sizeY = math.random(3, 8) / 10
		local sizeZ = math.random(4, 12) / 10
		chunk.Size = vector.create(sizeX, sizeY, sizeZ)
		
		local angle = math.random() * math.pi * 2
		local dist = math.random(5, 20) / 10
		local offsetX = math.cos(angle) * dist
		local offsetZ = math.sin(angle) * dist
		local offsetY = math.random(-5, 10) / 10
		
		chunk.CFrame = CFrame.new(position + vector.create(offsetX, offsetY, offsetZ))
			* CFrame.Angles(math.random() * 6.28, math.random() * 6.28, math.random() * 6.28)
		chunk.CanCollide = true
		chunk.CanQuery = true
		chunk.Material = material
		chunk.Color = color
		setStudsSurfaces(chunk)
		chunk.Parent = chunkFolder
		
		local att = Instance.new("Attachment")
		att.Parent = chunk
		
		local lv = Instance.new("LinearVelocity")
		lv.Attachment0 = att
		lv.VectorVelocity = normal * math.random(25, 50)
			+ vector.create(
				math.random(-25, 25),
				math.random(15, 35),
				math.random(-25, 25)
			)
		lv.MaxForce = 1e6
		lv.Parent = att
		
		local av = Instance.new("AngularVelocity")
		av.Attachment0 = att
		av.AngularVelocity = vector.create(
			math.random(-15, 15),
			math.random(-15, 15),
			math.random(-15, 15)
		)
		av.MaxTorque = 1e4
		av.Parent = att
		
		Debris:AddItem(lv, IMPULSE_DURATION)
		Debris:AddItem(av, IMPULSE_DURATION)
	end
	
	Debris:AddItem(chunkFolder, REGEN_TIME)
end

local function createDebrisEffect(position, normal, color, material, count)
	local debrisFolder = Instance.new("Folder")
	debrisFolder.Name = "CraterDebris"
	debrisFolder.Parent = workspace
	
	for i = 1, count do
		local angle = (i / count) * math.pi * 2
		local radius = math.random(5, 15) / 10
		
		local brick = Instance.new("Part")
		brick.Size = vector.create(
			math.random(3, 8) / 10,
			math.random(2, 5) / 10,
			math.random(3, 8) / 10
		)
		
		local offsetX = math.cos(angle) * radius
		local offsetZ = math.sin(angle) * radius
		
		brick.CFrame = CFrame.new(position + vector.create(offsetX, 0, offsetZ))
			* CFrame.Angles(math.random() * 6.28, math.random() * 6.28, math.random() * 6.28)
		brick.CanCollide = false
		brick.CanQuery = false
		brick.Material = material
		brick.Color = color
		setStudsSurfaces(brick)
		brick.Parent = debrisFolder
		
		local att = Instance.new("Attachment")
		att.Parent = brick
		
		local lv = Instance.new("LinearVelocity")
		lv.Attachment0 = att
		lv.VectorVelocity = normal * math.random(20, 40) 
			+ vector.create(
				math.random(-20, 20),
				math.random(10, 25),
				math.random(-20, 20)
			)
		lv.MaxForce = 1e6
		lv.Parent = att
		
		local av = Instance.new("AngularVelocity")
		av.Attachment0 = att
		av.AngularVelocity = vector.create(
			math.random(-12, 12),
			math.random(-12, 12),
			math.random(-12, 12)
		)
		av.MaxTorque = 1e4
		av.Parent = att
		
		Debris:AddItem(lv, IMPULSE_DURATION)
		Debris:AddItem(av, IMPULSE_DURATION)
	end
	
	Debris:AddItem(debrisFolder, CLEANUP_TIME)
end

local function findNearbyBreakableParts(position, radius, extraTag)
	local parts = {}
	
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local blacklisted = CollectionService:GetTagged("Crater_Blacklist")
	if extraTag then
		for _, p in CollectionService:GetTagged(extraTag) do
			table.insert(blacklisted, p)
		end
	end
	params.FilterDescendantsInstances = blacklisted
	
	for _, part in workspace:GetPartBoundsInBox(CFrame.new(position), vector.create(radius * 2, radius * 2, radius * 2), params) do
		if part:IsA("BasePart") then
			if not CraterModule.IsProtected(part, extraTag) then
				table.insert(parts, part)
			end
		end
	end
	
	return parts
end


function CraterModule.CreateCrater(position: Vector3, normal: Vector3, hitPart: BasePart?, impactSpeed: number?, sizeMultiplier: number?, contextTag: string?)
	local speed = impactSpeed or 50
	local holeRadius = CraterModule.GetDynamicRadius(speed, sizeMultiplier)
	
	local material = Enum.Material.Concrete
	local color = Color3.fromRGB(100, 100, 100)
	
	if hitPart and hitPart:IsA("BasePart") then
		if CraterModule.IsProtected(hitPart, contextTag) then
			createDebrisEffect(position, normal, color, material, DEBRIS_COUNT)
			createChunkParts(position, normal, color, material, nil)
			return
		end
		
		material = hitPart.Material
		color = hitPart.Color
		
		local scanParams = RaycastParams.new()
		scanParams.FilterType = Enum.RaycastFilterType.Include
		scanParams.FilterDescendantsInstances = {hitPart}
		local thicknessRay = workspace:Raycast(position - normal * 0.05, -normal * 20, scanParams)
		
		local wallThickness = if thicknessRay then (thicknessRay.Position - position).Magnitude else 20
		local isFatWall = wallThickness > (holeRadius * 0.75)
		
		local depthOffset = if isFatWall 
			then math.clamp(wallThickness * 0.35, 1, holeRadius * 0.8)
			else wallThickness * 0.5
			
		local finalRadius = if isFatWall then holeRadius * 1.15 else holeRadius
		local finalDebrisCount = if isFatWall then math.ceil(DEBRIS_COUNT * 1.5) else DEBRIS_COUNT
		local chunkMult = if isFatWall then 1.5 else 1
		
		local craterCenter = position - normal * depthOffset
		local nearbyParts = findNearbyBreakableParts(craterCenter, finalRadius, contextTag)
		local partsToRepair = {hitPart}
		
		for _, part in nearbyParts do
			if not part:HasTag("Breakable") then
				CollectionService:AddTag(part, "Breakable")
			end
			table.insert(partsToRepair, part)
		end
		
		if not hitPart:HasTag("Breakable") then
			CollectionService:AddTag(hitPart, "Breakable")
		end
		
		local focusPart = Instance.new("Part")
		focusPart.Shape = Enum.PartType.Ball
		
		local rng = Random.new()
		local noiseX = rng:NextNumber(0.9, 1.2)
		local noiseY = rng:NextNumber(0.8, 1.1)
		local noiseZ = rng:NextNumber(0.9, 1.2)
		
		focusPart.Size = vector.create(finalRadius * 2 * noiseX, finalRadius * 2 * noiseY, finalRadius * 2 * noiseZ)
		focusPart.CFrame = CFrame.new(craterCenter) * CFrame.Angles(rng:NextNumber(0, 6), rng:NextNumber(0, 6), rng:NextNumber(0, 6))
		focusPart.Anchored = true
		focusPart.CanCollide = false
		focusPart.CanQuery = true
		focusPart.Transparency = 1
		focusPart.Parent = workspace
		
		local currentVoxelSize = math.clamp(finalRadius / 4, 0.3, BASE_VOXEL_SIZE)
		
		local params = OverlapParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = CollectionService:GetTagged("Breakable")
		params.RespectCanCollide = false
		
		local now = os.clock()
		local partRegen = hitPart:GetAttribute("RegenTime") or REGEN_TIME

		local lastHit = LastHitRegistry[hitPart] or 0
		if (now - lastHit) < 0.15 then
			focusPart:Destroy()
			return
		end
		LastHitRegistry[hitPart] = now

		task.spawn(function()
			local success, result = pcall(function()
				return VoxelDestruct.Destroy(focusPart, params, currentVoxelSize, finalDebrisCount, partRegen)
			end)
			
			if not success then
				warn("VoxelDestruct failed:", result)
			end
			focusPart:Destroy()
		end)
		
		createDebrisEffect(position, normal, color, material, finalDebrisCount)
		createChunkParts(position, normal, color, material, chunkMult)

	else
		createDebrisEffect(position, normal, color, material, DEBRIS_COUNT)
		createChunkParts(position, normal, color, material, nil)
	end
end

function CraterModule.RepairPart(part: BasePart | Model)
	if not part then return end
	
	if part:IsA("BasePart") and part:GetAttribute("Repairable") == false then
		return
	end
	
	local success, err = pcall(function()
		VoxelDestruct.Repair(part)
	end)
	
	if not success then
		warn("VoxelDestruct Repair failed:", err)
	end
end

function CraterModule.RepairAll()
	for _, part in CollectionService:GetTagged("Breakable") do
		task.spawn(function()
			CraterModule.RepairPart(part)
		end)
	end
end

function CraterModule.SetRegenTime(seconds: number)
	REGEN_TIME = math.max(0, seconds)
end

function CraterModule.GetRegenTime(): number
	return REGEN_TIME
end

return CraterModule
