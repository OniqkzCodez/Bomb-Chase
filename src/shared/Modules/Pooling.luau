local Pooling = {}

-- Optimized Constants
local HIDDEN_CFRAME = CFrame.new(0, 10000, 0)

type Pool = {
	Available: {BasePart},
	All: {BasePart},
	Template: BasePart,
	Index: number,
	DefaultTransparency: number,
	HiddenFolder: Folder
}

local HiddenPools = workspace:FindFirstChild("__HiddenPools")
if not HiddenPools then
	HiddenPools = Instance.new("Folder")
	HiddenPools.Name = "__HiddenPools"
	-- Move it somewhere safe and hidden
	HiddenPools.Parent = workspace
end

--[[
	[HIGH OPTIMIZATION] Creates a pool of objects.
	Uses table.create for pre-allocation.
]]
function Pooling:Create(size: number, template: BasePart): Pool
	local available = table.create(size)
	local all = table.create(size)
	
	local defaultTransparency = template.Transparency
	
	local pool: Pool = {
		Available = available,
		All = all,
		Template = template,
		Index = size,
		DefaultTransparency = defaultTransparency,
		HiddenFolder = HiddenPools
	}
	
	for i = 1, size do
		local p = template:Clone()
		p.Name = "PooledPart"
		p.CFrame = HIDDEN_CFRAME
		p.Transparency = 1
		p.Parent = HiddenPools
		
		available[i] = p
		all[i] = p
	end
	
	return pool
end

--[[
	[MAX PERFORMANCE] Retrieves an object using index-based stack.
	Avoids table.remove O(n) or even O(1) overhead.
]]
function Pooling:GetObject(pool: Pool): BasePart
	local index = pool.Index
	local p
	
	if index > 0 then
		p = pool.Available[index]
		pool.Available[index] = nil
		pool.Index = index - 1
	else
		-- Dynamic Expansion (Slow path, only happens if pool is too small)
		p = pool.Template:Clone()
		p.Parent = workspace
		table.insert(pool.All, p)
	end
	
	p.Transparency = pool.DefaultTransparency
	return p
end

--[[
	[MAX PERFORMANCE] Returns an object to the pool.
	Uses index-based stack and caches CFrames.
]]
function Pooling:Destroy(pool: Pool, part: BasePart)
	if part.Parent == pool.HiddenFolder then return end -- Already pooled
	
	-- Strict Reset
	for _, tag in ipairs(part:GetTags()) do
		part:RemoveTag(tag)
	end
	for attr in pairs(part:GetAttributes()) do
		part:SetAttribute(attr, nil)
	end
	
	-- Clear all children (Prevents parenting leaks)
	for _, child in ipairs(part:GetChildren()) do
		child:Destroy()
	end
	
	part.Name = "PooledPart"
	part.Transparency = 1
	part.CFrame = HIDDEN_CFRAME
	part.Parent = pool.HiddenFolder
	
	local newIndex = pool.Index + 1
	pool.Index = newIndex
	pool.Available[newIndex] = part
end

--[[
	Cleans up everything.
]]
function Pooling:Clear(pool: Pool)
	for i = 1, #pool.All do
		local p = pool.All[i]
		if p then p:Destroy() end
	end
	table.clear(pool.Available)
	table.clear(pool.All)
	pool.Index = 0
end

return Pooling
