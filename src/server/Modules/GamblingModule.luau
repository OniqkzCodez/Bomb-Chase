local GamblingModule = {}

local SSS = game:GetService("ServerScriptService")
local players = game:GetService("Players")
local rs = game:GetService("ReplicatedStorage")
local InventoryModule = require(SSS.Modules:WaitForChild("InventoryModule"))
local ChangePity = rs:WaitForChild("ChangePity")

local RollingLocal = rs:WaitForChild("RollingLocal")

local Skins = {}
local Pity = {}

Skins["Common"] = {
	{Name = "Monochrome", ItemType = "Skin", Description = "Clean and Simple. No distractions.", Equipped = false, Object = "Monochromatic", Rarity = "Common"},
	{Name = "Violet", ItemType = "Skin", Description = "Woah, its Violet!", Equipped = false, Object = "Violet", Rarity = "Common"},
	{Name = "Cyan", ItemType = "Skin", Description = "Woah, it's Cyan!", Equipped = false, Object = "Cyan", Rarity = "Common"},
	{Name = "Maroon", ItemType = "Skin", Description = "I got the moves like jagger.", Equipped = false, Object = "Maroon", Rarity = "Common"},
	{Name = "Concrete", ItemType = "Skin", Description = "Rough, tough, and built to last", Equipped = false, Object = "Concrete", Rarity = "Common"},
	{Name = "Red", ItemType = "Skin", Description = "Woah, it's Red!", Equipped = false, Object = "Red", Rarity = "Common"},
	{Name = "Blue", ItemType = "Skin", Description = "Woah, it's Blue!", Equipped = false, Object = "Blue", Rarity = "Common"},
	{Name = "Green", ItemType = "Skin", Description = "Woah, it's Green!", Equipped = false, Object = "Green", Rarity = "Common"},
	{Name = "Orange", ItemType = "Skin", Description = "Woah, it's Yellow!", Equipped = false, Object = "Orange", Rarity = "Common"},
	{Name = "White", ItemType = "Skin", Description = "Woah, it's White!", Equipped = false, Object = "White", Rarity = "Common"},
	{Name = "Mint", ItemType = "Skin", Description = "Woah, it's Mint!", Equipped = false, Object = "Mint", Rarity = "Common"},
	{Name = "Hot Pink", ItemType = "Skin", Description = "Woah, it's Hot Pink!", Equipped = false, Object = "Hot Pink", Rarity = "Common"},
	{Name = "Dark Green", ItemType = "Skin", Description = "Woah, it's Dark Green!", Equipped = false, Object = "Dark Green", Rarity = "Common"},
	{Name = "Random", ItemType = "Skin", Description = "A little random but its alright.", Equipped = false, Object = "Random", Rarity = "Common"},
}

Skins["Rare"] = {
	--{Name = "Big", ItemType = "Skin", Description = "Everything's better when it's bigger", Equipped = false, Object = "Big", Rarity = "Rare"},
	{Name = "Light", ItemType = "Skin", Description = "Keeps the bedtime monsters away.", Equipped = false, Object = "Light", Rarity = "Rare"},
	{Name = "Neon White", ItemType = "Skin", Description = "Ooooo it glows!", Equipped = false, Object = "Neon White", Rarity = "Rare"},
	{Name = "Neon Blue", ItemType = "Skin", Description = "Electric vibes.", Equipped = false, Object = "Neon Blue", Rarity = "Rare"},
	{Name = "Neon Red", ItemType = "Skin", Description = "Hot glow, no chill.", Equipped = false, Object = "Neon Red", Rarity = "Rare"},
	{Name = "Neon Green", ItemType = "Skin", Description = "Looks kinda radioactive but its probably safe. Probably.", Equipped = false, Object = "Neon Green", Rarity = "Rare"},
	{Name = "Neon Yellow", ItemType = "Skin", Description = "Wow, that's bright!", Equipped = false, Object = "Neon Yellow", Rarity = "Rare"},
	{Name = "Neon Pink", ItemType = "Skin", Description = "Soft and Aesthetic!", Equipped = false, Object = "Neon Pink", Rarity = "Rare"},
	{Name = "Dotted", ItemType = "Skin", Description = "Effective and fashionable.", Equipped = false, Object = "Dotted", Rarity = "Rare"},
	--{Name = "White Ornament", ItemType = "Skin", Description = "Straight from the top of the tree.", Equipped = false, Object = "White Ornament", Rarity = "Rare"},
	--{Name = "Red Ornament", ItemType = "Skin", Description = "Holiday cheer in a signature red.", Equipped = false, Object = "Red Ornament", Rarity = "Rare"},
	--{Name = "Blue Ornament", ItemType = "Skin", Description = "Perfect for the tree!", Equipped = false, Object = "White Ornament", Rarity = "Rare"},
	{Name = "Gold", ItemType = "Skin", Description = "Shiny and hard to miss.", Equipped = false, Object = "Golden", Rarity = "Rare"},
	{Name = "Jade", ItemType = "Skin", Description = "Balance... and power.", Equipped = false, Object = "Jade", Rarity = "Rare"},
	{Name = "Silver", ItemType = "Skin", Description = "My collars blue but my neck is red.", Equipped = false, Object = "Silver", Rarity = "Rare"},
	{Name = "Pizza", ItemType = "Skin", Description = "Let's Party!", Equipped = false, Object = "Pizza", Rarity = "Rare"},
	{Name = "Block", ItemType = "Skin", Description = "Mining away...", Equipped = false, Object = "Block", Rarity = "Rare"},
	{Name = "Danger", ItemType = "Skin", Description = "DANGER UP AHEAD!", Equipped = false, Object = "Danger", Rarity = "Rare"},
	{Name = "Cactus", ItemType = "Skin", Description = "Come on, pet me!", Equipped = false, Object = "Cactus", Rarity = "Rare"},
	{Name = "Shiny Red", ItemType = "Skin", Description = "Reflect on your actions.", Equipped = false, Object = "Shiny Red", Rarity = "Rare"},
	{Name = "Shiny Pink", ItemType = "Skin", Description = "Reflect on your thoughts.", Equipped = false, Object = "Shiny Pink", Rarity = "Rare"},
	{Name = "Shiny", ItemType = "Skin", Description = "SHINY SHINY OMG ITS A SHINY!", Equipped = false, Object = "Shiny", Rarity = "Rare"},
	{Name = "Night", ItemType = "Skin", Description = "The light of day, always ends with the black of night.", Equipped = false, Object = "Night", Rarity = "Rare"},
	--{Name = "Candy", ItemType = "Skin", Description = "Sugar RUSSSHHHH!", Equipped = false, Object = "Candy", Rarity = "Rare"},
	--{Name = "Reverse Candy", ItemType = "Skin", Description = "!HHHHSSSUR raguS", Equipped = false, Object = "Reverse Candy", Rarity = "Rare"},

	
}

Skins["Epic"] = {
	--{Name = "Christmas Tree", ItemType = "Skin", Description = "Decorated and ready for the holidays.", Equipped = false, Object = "Christmas Tree", Rarity = "Epic"},
	--{Name = "Shiny Christmas Tree", ItemType = "Skin", Description = "Extra Sparkle for Extra Cheer", Equipped = false, Object = "Shiny Christmas Tree", Rarity = "Epic"},
	{Name = "Neon Dotted", ItemType = "Skin", Description = "Buy me prada na na na...", Equipped = false, Object = "Neon Dotted", Rarity = "Epic"},
	{Name = "The Void", ItemType = "Skin", Description = "Deep in its shadow, a resonance is calling to you. When will you answer its call?", Equipped = false, Object = "Void", Rarity = "Epic"},
	{Name = "Dark Void", ItemType = "Skin", Description = "Endlessly. Greedily. It shall expand until every last thing is consumed.", Equipped = false, Object = "Black Void", Rarity = "Epic"},
	{Name = "Crimson Void", ItemType = "Skin", Description = "Stained with the blood of its creator. The Crimson Void pursues the violent end of all.", Equipped = false, Object = "Crimson Void", Rarity = "Epic"},
	{Name = "Vermillion Void", ItemType = "Skin", Description = "Everything the light touches will be yours. And everything the light doesn't... will be destroyed.", Equipped = false, Object = "Orange Void", Rarity = "Epic"},
	{Name = "Cracked Lava", ItemType = "Skin", Description = "Burn and crumble. Forever.", Equipped = false, Object = "Cracked Lava", Rarity = "Epic"},
	{Name = "Cracked Soul", ItemType = "Skin", Description = "Hidden within the cracks, something is trying to break free.", Equipped = false, Object = "Cracked Soul", Rarity = "Epic"},
	{Name = "Cracked Energy", ItemType = "Skin", Description = "But... it refused. ", Equipped = false, Object = "Cracked Energy", Rarity = "Epic"},
	{Name = "Banana", ItemType = "Skin", Description = "*Monkey Noises*", Equipped = false, Object = "Banana", Rarity = "Epic"},
	--{Name = "Thanksgiving", ItemType = "Skin", Description = "LET ME COOK!", Equipped = false, Object = "Thanksgiving", Rarity = "Epic"},
	{Name = "Whiteout", ItemType = "Skin", Description = "When I look back, all that proceeds me... is light.", Equipped = false, Object = "Whiteout", Rarity = "Epic"},
	{Name = "Blackout", ItemType = "Skin", Description = " Sigh* I should have charged my phone...", Equipped = false, Object = "Blackout", Rarity = "Epic"},
	{Name = "Tripmine", ItemType = "Skin", Description = "Careful where you step.", Equipped = false, Object = "Tripmine", Rarity = "Epic"},
	{Name = "Transparent", ItemType = "Skin", Description = "Now you see me... now you don't.", Equipped = false, Object = "Transparent", Rarity = "Rare"},
}

Skins["Legendary"] = {
	{Name = "Angel", ItemType = "Skin", Description = "Light and Darkness. Witness the glorious radiance of the former.", Equipped = false, Object = "Golden and Majestic", Rarity = "Legendary"},
	{Name = "Fallen Angel", ItemType = "Skin", Description = "Having lost its radiance in an attempt to return to the glorious skies, it roams the mortal realm in seek of revenge.", Equipped = false, Object = "Violet and Majestic", Rarity = "Legendary"},
	{Name = "Snow Angel", ItemType = "Skin", Description = "Sealed  under layers of snow, it eagerly awaits for the day of its rebirth.", Equipped = false, Object = "Silver and Majestic", Rarity = "Legendary"},
	{Name = "Fusion", ItemType = "Skin", Description = "When two molecules combine, they release a massive amount of energy in a process known as...", Equipped = false, Object = "Nuclear", Rarity = "Legendary"},
	{Name = "Corrupted", ItemType = "Skin", Description = "Once pure, now twisted beyond compare.", Equipped = false, Object = "Corrupted Pink", Rarity = "Legendary"},
	{Name = "Radioactive", ItemType = "Skin", Description = "Power hums beneath the surface, awaiting its release.", Equipped = false, Object = "Radioactive Green", Rarity = "Legendary"},
	{Name = "Cursed", ItemType = "Skin", Description = "Domain Expansion...", Equipped = false, Object = "Radiant Violet", Rarity = "Legendary"},
	{Name = "Pumpkin", ItemType = "Skin", Description = "On a night of a full moon, the pumpkin is said to come to life.", Equipped = false, Object = "Pumpkin Lantern", Rarity = "Legendary"},
	{Name = "Black Pumpkin", ItemType = "Skin", Description = "Legend says this was once the replacement for the The Headless Horseman's Head.", Equipped = false, Object = "Black Lantern", Rarity = "Legendary"},
}

Skins["Limited"] = {
	
}

local DeathEffects = {}

local RarityChances = {
	Common = 70,
	Rare = 22,
	Epic = 7,
	Legendary = 1
}

local RarityOrder = { "Common", "Rare", "Epic", "Legendary"}

local function GetRarity(lowest)
	local Roll = math.random(lowest, 100)
	local totalChance = 0
	for _, rarity in ipairs(RarityOrder) do
		totalChance += RarityChances[rarity]
		if Roll <= totalChance then
			return rarity
		end
	end
end

local function GetRandomItem(rarity)
	local list = Skins[rarity]
	if not list or #list == 0 then return nil end

	return list[math.random(1, #list)]
end


GamblingModule.Roll = function(Banner)
	if Banner == "SkinBanner" then
		local Rarity = GetRarity(1)
		--print("Skin")
		return GetRandomItem(Rarity)
	elseif Banner == "LimitedBanner" then
		local Rarity = GetRarity(75)
		--print("Limited")
		return GetRandomItem(Rarity)
	end
end

GamblingModule.RollPity = function(Banner)
	if Banner == "SkinBanner" then
		local Rarity = "Legendary"
		GetRandomItem(Rarity)
		return GetRandomItem(Rarity)
	end
end

GamblingModule.Grant = function(player, item)
	
	for _, rarity in ipairs(Skins) do
		for _, skin in ipairs(rarity) do
			if skin.Name == item then
				local Inventory = InventoryModule.Get(player)
				local Already = false
				for _, invItem in ipairs(Inventory) do
					if invItem.Name == item then
						Already = true
					end
				end
				
				if not Already then
					InventoryModule.Add(player, skin)
				end
			end
		end
	end
	
end

GamblingModule.GetItem = function(item)
	for _, rarity in ipairs(Skins) do
		for _, skin in ipairs(rarity) do
			if skin.Name == item then
				return skin
			end
		end
	end
end

GamblingModule.SetPity = function(player, pity)
	if pity == nil then
		Pity[player] = 0
	else
		Pity[player] = pity
	end
	ChangePity:FireClient(player, Pity[player])
end

GamblingModule.GetPity = function(player)
--	print(Pity[player])
	return Pity[player] or 0
end

GamblingModule.IncreasePity = function(player, value)
	Pity[player] = (Pity[player] or 0) + value
	ChangePity:FireClient(player, Pity[player])
end

GamblingModule.CheckForAll = function(player, banner)
	
	local Inventory = InventoryModule.Get(player)
	
	if banner == "SkinBanner" or banner == "LimitedBanner" then
		for _, rarity in pairs(Skins) do
			if rarity ~= "Limited" then
				--print(rarity)
				for _, skin in ipairs(rarity) do
					local GotSkin = false
					for _, item in ipairs(Inventory) do
						if item.Name == skin.Name then
							GotSkin = true
						--	print("GotSkin")
						end
					end
					
					if GotSkin == false then
						--print(skin.Name)
						
						return false
					end
				end
			end
		end
		
		--print("Returning True")
		return true
	end
	
	return false
end

GamblingModule.CheckMissing = function(player, banner)

	local Inventory = InventoryModule.Get(player)
	local Value = 0

	if banner == "SkinBanner" or banner == "LimitedBanner" then
		for _, rarity in pairs(Skins) do
			if rarity ~= "Limited" then
				for _, skin in ipairs(rarity) do
					local GotSkin = false
					for _, item in ipairs(Inventory) do
						if item.Name == skin.Name then
							GotSkin = true
						end
					end

					if GotSkin == false then
						--print(skin.Name)

						Value += 1
					end
				end
			end
		end

		return Value
	end
end

GamblingModule.RollAnimation = function(player, item, banner)
	print("Roll Animation")
	local FakeTable = {}
	local fakes = 200
	for i = 1, fakes do
		local FakeItem = GamblingModule.Roll(banner)
		--print(FakeItem.Name)
		table.insert(FakeTable, FakeItem)
	end
	
	RollingLocal:FireClient(player, item, FakeTable, banner)
	task.wait(5)
	return true
end

players.PlayerRemoving:Connect(function(player)
	Pity[player] = nil
end)

return GamblingModule
