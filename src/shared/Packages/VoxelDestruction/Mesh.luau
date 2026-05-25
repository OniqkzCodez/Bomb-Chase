local Mesher = {}

local RS = game:GetService("ReplicatedStorage")
local Pooling = require(RS:WaitForChild("Modules"):WaitForChild("Pooling"))

local function canMerge(part1: BasePart, part2: BasePart, excludeAxis: string)
	-- Cache properties locally
	local p1cf, p1size = part1.CFrame, part1.Size
	local p2cf, p2size = part2.CFrame, part2.Size
	
	-- Check Rotation (Must be same)
	local r1 = p1cf - p1cf.Position
	local r2 = p2cf - p2cf.Position
	if (r1.LookVector - r2.LookVector).Magnitude > 0.01 or (r1.UpVector - r2.UpVector).Magnitude > 0.01 then
		return false
	end

	-- Check Adjacency
	local relPos = p1cf:PointToObjectSpace(p2cf.Position)
	local relSize = p1size/2 + p2size/2
	
	local equalPosAxises = 0
	local adjAxis = nil
	
	local xDiff = math.abs(relPos.X)
	local yDiff = math.abs(relPos.Y)
	local zDiff = math.abs(relPos.Z)
	local epsilon = 1e-4
	
	-- Check if they are touching on exactly one axis and aligned on others
	if math.abs(xDiff - relSize.X) < epsilon and yDiff < epsilon and zDiff < epsilon then
		adjAxis = "X"
	elseif math.abs(yDiff - relSize.Y) < epsilon and xDiff < epsilon and zDiff < epsilon then
		adjAxis = "Y"
	elseif math.abs(zDiff - relSize.Z) < epsilon and xDiff < epsilon and yDiff < epsilon then
		adjAxis = "Z"
	end
	
	if not adjAxis or adjAxis ~= excludeAxis then return false end

	-- Check Properties
	if part1.Color ~= part2.Color or part1.Material ~= part2.Material or 
	   part1.Transparency ~= part2.Transparency or (part1:IsA("Part") and part1.Shape ~= (part2 :: any).Shape) or
	   part1.TopSurface ~= part2.TopSurface or part1.BottomSurface ~= part2.BottomSurface or
	   part1.LeftSurface ~= part2.LeftSurface or part1.RightSurface ~= part2.RightSurface or
	   part1.FrontSurface ~= part2.FrontSurface or part1.BackSurface ~= part2.BackSurface then
		return false
	end

	-- Check Size equality on non-merge axes
	if adjAxis == "X" then
		return math.abs(p1size.Y - p2size.Y) < epsilon and math.abs(p1size.Z - p2size.Z) < epsilon
	elseif adjAxis == "Y" then
		return math.abs(p1size.X - p2size.X) < epsilon and math.abs(p1size.Z - p2size.Z) < epsilon
	else
		return math.abs(p1size.X - p2size.X) < epsilon and math.abs(p1size.Y - p2size.Y) < epsilon
	end
end

function Mesher:MergeNearby(part: BasePart, partsList: {BasePart}, processed: {[BasePart]: boolean}, cache)
	if processed[part] then return end
	
	local axes = {"X", "Y", "Z"}
	local foundMerge = true
	
	while foundMerge do
		foundMerge = false
		for _, axis in axes do
			for i = #partsList, 1, -1 do
				local other = partsList[i]
				if other == part or processed[other] then continue end
				
				if canMerge(part, other, axis) then
					processed[other] = true
					
					-- Mathematical merge
					local p1cf, p1size = part.CFrame, part.Size
					local p2cf, p2size = other.CFrame, other.Size
					
					local newCenter = p1cf:Lerp(p2cf, p2size[axis] / (p1size[axis] + p2size[axis]))
					local newSizeValues = {X = p1size.X, Y = p1size.Y, Z = p1size.Z}
					newSizeValues[axis] = p1size[axis] + p2size[axis]
					
					part.CFrame = newCenter
					part.Size = vector.create(newSizeValues.X, newSizeValues.Y, newSizeValues.Z)
					
					if cache then
						Pooling:Destroy(cache, other)
					else
						other:Destroy()
					end
					
					table.remove(partsList, i)
					foundMerge = true
					break
				end
			end
			if foundMerge then break end
		end
	end
end

function Mesher:MergeParts(parts: {BasePart}, mergeProperties: any, cache)
	local processed = {}
	local result = {}
	
	-- Sort parts by position to make merge neighbor finding more likely to succeed early
	table.sort(parts, function(a, b)
		return a.Position.Y < b.Position.Y
	end)

	local i = 1
	while i <= #parts do
		local part = parts[i]
		if not processed[part] then
			self:MergeNearby(part, parts, processed, cache)
			table.insert(result, part)
			i += 1
		else
			-- If already processed, it was removed or merged, skip it
			table.remove(parts, i)
		end
	end
	
	return result
end

return Mesher