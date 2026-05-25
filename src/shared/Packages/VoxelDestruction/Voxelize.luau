local voxelizeModule = {}

local RS = game:GetService("ReplicatedStorage")
local Pooling = require(RS:WaitForChild("Modules"):WaitForChild("Pooling"))
local Settings = require(script.Parent:WaitForChild("Settings"))

function voxelizeModule.voxelize(volume: Part, unit: number, cache, quantity, already, area: Part?)
	local voxels, debris = {}, {}
	
	local left_lower_front_corner = -volume.Size / 2
	local first_block_pos = left_lower_front_corner + vector.create(unit / 2, unit / 2, unit / 2)

	local function roundUp(x, n)
		return n * math.ceil(x / n)
	end

	local volumeSize = volume.Size
	local volumeCF = volume.CFrame

	local size = vector.create(
		math.max(1, math.floor(volumeSize.X / unit)),
		math.max(1, math.floor(volumeSize.Y / unit)),
		math.max(1, math.floor(volumeSize.Z / unit))
	)
	
	-- Calculate actual step to perfectly fill the volume (prevents slivers)
	local stepX = volumeSize.X / size.X
	local stepY = volumeSize.Y / size.Y
	local stepZ = volumeSize.Z / size.Z
	local vStep = vector.create(stepX, stepY, stepZ)
	local vHalfStep = vStep / 2
	
	-- Starting point is exactly at the corner
	local startPos = left_lower_front_corner + vHalfStep
	
	-- Pre-calculate transformation from Volume space to Area space
	local volumeToArea = if area then area.CFrame:Inverse() * volumeCF else nil
	local areaHalfSize = if area then area.Size / 2 else vector.zero
	local isBall = if area and area:IsA("Part") then area.Shape == Enum.PartType.Ball else false
	
	local vUnit = vector.create(unit, unit, unit)
	local vHalfUnit = vUnit / 2
	
	for ix = 0, size.X - 1 do
		local x = ix * stepX
		for iy = 0, size.Y - 1 do
			local y = iy * stepY
			
			local base_pos_os = startPos + vector.create(x, y, 0)
			
			for iz = 0, size.Z - 1 do
				local z = iz * stepZ
				local voxel_pos_os = base_pos_os + vector.create(0, 0, z)
				
				local collides = false
				if volumeToArea then
					local p = volumeToArea * voxel_pos_os
					
					if isBall then
						local dx, dy, dz = p.X / areaHalfSize.X, p.Y / areaHalfSize.Y, p.Z / areaHalfSize.Z
						collides = (dx*dx + dy*dy + dz*dz) <= 1.01 -- Tight margin
					else
						collides = math.abs(p.X) <= areaHalfSize.X and 
						           math.abs(p.Y) <= areaHalfSize.Y and 
						           math.abs(p.Z) <= areaHalfSize.Z
					end
				end
				
				local block = nil
				if collides == false then
					if cache then
						block = Pooling:GetObject(cache)
						if block == volume.Parent then
							block = Pooling:GetObject(cache)
						end
						block.Color = volume.Color
						block.Material = volume.Material
						block.Transparency = volume.Transparency
						block.TopSurface = volume.TopSurface
						block.BottomSurface = volume.BottomSurface
						block.LeftSurface = volume.LeftSurface
						block.RightSurface = volume.RightSurface
						block.FrontSurface = volume.FrontSurface
						block.BackSurface = volume.BackSurface
						block.CanCollide = volume.CanCollide
					else
						block = volume:Clone()
					end
					block.Size = vStep
					block.CFrame = volumeCF * CFrame.new(voxel_pos_os)
					block:AddTag(Settings.Tag.."Piece") -- TAG THE VOXEL
					if block ~= volume.Parent then
						block.Parent = volume.Parent
					end
					table.insert(voxels, block)
				elseif quantity == nil or #debris + already < quantity then
					if cache then
						block = Pooling:GetObject(cache)
						if block == volume.Parent then
							block = Pooling:GetObject(cache)
						end
						block.Color = volume.Color
						block.Material = volume.Material
						block.Transparency = volume.Transparency
						block.TopSurface = volume.TopSurface
						block.BottomSurface = volume.BottomSurface
						block.LeftSurface = volume.LeftSurface
						block.RightSurface = volume.RightSurface
						block.FrontSurface = volume.FrontSurface
						block.BackSurface = volume.BackSurface
						block.CanCollide = volume.CanCollide
					else
						block = volume:Clone()
					end
					block.Size = vStep
					block.CFrame = volumeCF * CFrame.new(voxel_pos_os)
					block:AddTag(Settings.Tag.."Piece") -- TAG THE DEBRIS TOO
					if block ~= volume.Parent then
						block.Parent = volume.Parent
					end
					table.insert(debris, block)
				end
			end    
		end
	end
	
	if cache then
		Pooling:Destroy(cache, volume)
	else
		volume:Destroy()
	end
	
	return voxels, debris
end

return voxelizeModule