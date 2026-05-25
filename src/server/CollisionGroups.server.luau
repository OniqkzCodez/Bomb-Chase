local physicsService = game:GetService("PhysicsService")

game.StarterPlayer.CharacterUseJumpPower = true
game.StarterPlayer.AutoJumpEnabled = false
game.StarterGui.ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor

local groups = {
	default = "Default",
	player = "Player",
	clientObjects = "ClientObjects",
	otherPlayers = "OtherPlayers",
	collideWithPlayers = "OnlyCollideWithPlayers",
	noCollideWithPlayers = "DoNotCollideWithPlayers",
	noCollideWithSelf = "DoNotCollideWithSelf",
	collideWithPlayers2 = "OnlyCollideWithPlayers2",
	neverCollide = "NeverCollide",
	funItem = "FunItem",
	alwaysCollide = "AlwaysCollide",
}

local function registerGroups()
	for _, name in pairs(groups) do
		if name ~= groups.default then
			physicsService:RegisterCollisionGroup(name)
		end
	end
end

local function setupCollisions()
	local g = groups
	local set = physicsService.CollisionGroupSetCollidable
	
	set(physicsService, g.player, g.otherPlayers, false)
	set(physicsService, g.clientObjects, g.otherPlayers, false)
	set(physicsService, g.collideWithPlayers, g.otherPlayers, false)
	set(physicsService, g.noCollideWithPlayers, g.otherPlayers, false)
	set(physicsService, g.collideWithPlayers, g.default, false)
	set(physicsService, g.collideWithPlayers, g.noCollideWithPlayers, false)
	set(physicsService, g.collideWithPlayers, g.clientObjects, false)
	set(physicsService, g.player, g.noCollideWithPlayers, false)
	set(physicsService, g.noCollideWithSelf, g.noCollideWithSelf, false)
	
	set(physicsService, g.collideWithPlayers2, g.default, false)
	set(physicsService, g.collideWithPlayers2, g.noCollideWithPlayers, false)
	set(physicsService, g.collideWithPlayers2, g.clientObjects, false)
	set(physicsService, g.collideWithPlayers2, g.otherPlayers, false)
	set(physicsService, g.collideWithPlayers2, g.collideWithPlayers, false)
	
	set(physicsService, g.default, g.noCollideWithSelf, true)
	set(physicsService, g.clientObjects, g.noCollideWithSelf, true)
	set(physicsService, g.player, g.noCollideWithSelf, true)
	
	set(physicsService, g.default, g.neverCollide, false)
	set(physicsService, g.player, g.neverCollide, false)
	set(physicsService, g.clientObjects, g.neverCollide, false)
	set(physicsService, g.funItem, g.neverCollide, false)
	set(physicsService, g.otherPlayers, g.neverCollide, false)
	set(physicsService, g.noCollideWithPlayers, g.neverCollide, false)
	set(physicsService, g.collideWithPlayers, g.neverCollide, false)
	set(physicsService, g.collideWithPlayers2, g.neverCollide, false)
	set(physicsService, g.neverCollide, g.neverCollide, false)
	set(physicsService, g.noCollideWithSelf, g.neverCollide, false)
	
	set(physicsService, g.funItem, g.otherPlayers, false)
	set(physicsService, g.funItem, g.player, false)
	set(physicsService, g.funItem, g.clientObjects, false)
	set(physicsService, g.funItem, g.collideWithPlayers, false)
	set(physicsService, g.funItem, g.collideWithPlayers2, false)
	set(physicsService, g.funItem, g.noCollideWithPlayers, false)
	set(physicsService, g.funItem, g.noCollideWithSelf, false)
	
	set(physicsService, g.alwaysCollide, g.otherPlayers, false)
	set(physicsService, g.alwaysCollide, g.neverCollide, false)
end

registerGroups()
setupCollisions()