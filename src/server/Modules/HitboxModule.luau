local HitboxModule = {}

HitboxModule.Create = function(plr, size, attached, attachment, position)
	local char = plr.Character
	if not char then return nil end
	
	local hitbox = Instance.new("Part")
	hitbox.Size = size
	hitbox.Transparency = 1
	hitbox.CanCollide = false
	hitbox.Anchored = false
	hitbox.CanTouch = true
	hitbox.Massless = true
	hitbox.CFrame = position
	hitbox.Parent = char
	
	if attached and attachment then
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = hitbox
		weld.Part1 = attachment
		weld.Name = "HitboxWeld"
		weld.Parent = hitbox
	end
	
	return hitbox
end

return HitboxModule
