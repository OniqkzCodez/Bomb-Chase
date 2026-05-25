-- ModuleScript named "TutorialModule" inside ServerScriptService

local TutorialModule = {}

local DataStoreService = game:GetService("DataStoreService")
local playerDataStore = DataStoreService:GetDataStore("TutorialData")
local rs = game:GetService("ReplicatedStorage")
local TutorialEvent = rs:WaitForChild("TutorialEvent")

-- Steps table — edit your messages and UI positions here
local STEPS = {
	[1] = {
		message = "Welcome to Bomb Chase! Lets start a match by pressing the green button at the bottom of your screen.",
		position = UDim2.new(0.577, 0, 0.635, 0),
	},
	[2] = {
		message = "Great! Now lets wait for another player to join the queue. This may take a moment.",
		position = nil,
	},
	[3] = {
		message = "Pass the bomb by tagging other players! Don't have the bomb when the countdown ends. First to five points wins!",
		position = nil,
	},
	["Victory"] = {
		message = "Congrats on your first victory, you're already a natural! You can buy bomb skins from the shop, level up, explore the map, and do so much more. Take care and have fun!",
	},
	["Defeat"] = {
		message = "You played really well for your first match! Better luck next time. You can buy bomb skins from the shop, level up, explore the map, and do so much more. Take care and have fun!",
	},
}

-- Tracks each player's current step and outcome
local playerSteps = {}

-- Private: fire a message to the client
local function fireStep(player, active, message, position)
	TutorialEvent:FireClient(player, active, message or "", position or nil)
end

-- Private: check datastore
local function hasCompletedTutorial(player)
	local success, data = pcall(function()
		return playerDataStore:GetAsync("tutorialComplete_" .. player.UserId)
	end)
	if success then
		return data == true
	else
		warn("DataStore error for " .. player.Name)
		return false
	end
end

-- Private: save completion to datastore
local function markTutorialComplete(player)
	local success, err = pcall(function()
		playerDataStore:SetAsync("tutorialComplete_" .. player.UserId, true)
	end)
	if not success then
		warn("Failed to save tutorial status for " .. player.Name .. ": " .. err)
	end
end

-- Public: call this from other scripts when a step is completed
-- e.g. TutorialModule.CompletedStep(player, 1)
-- e.g. TutorialModule.CompletedStep(player, 3, "Victory")
function TutorialModule.CompletedStep(player, step, variable)
	local currentStep = playerSteps[player]

	-- Guard: ignore if player isn't in tutorial or step is out of order
	if not currentStep then
		warn(player.Name .. " is not in the tutorial.")
		return
	end
	if step ~= currentStep then
		warn(player.Name .. " completed step " .. step .. " but expected step " .. currentStep)
		return
	end

	if step == 1 then
		playerSteps[player] = 2
		local s = STEPS[2]
		fireStep(player, true, s.message, s.position)

	elseif step == 2 then
		playerSteps[player] = 3
		local s = STEPS[3]
		fireStep(player, true, s.message, s.position)

	elseif step == 3 then
		local outcome = STEPS[variable]
		if outcome then
			playerSteps[player] = nil
			fireStep(player, true, outcome.message, nil)
			markTutorialComplete(player)
			task.delay(15, function()
				fireStep(player, false, "", nil)
			end)
		else
			warn("Unknown tutorial outcome: " .. tostring(variable))
		end
	end
end

-- Public: start the tutorial for a player
function TutorialModule.start(player)
	playerSteps[player] = 1
	local s = STEPS[1]
	fireStep(player, true, s.message, s.position)
end

-- Public: manually complete the tutorial (e.g. skip button)
function TutorialModule.complete(player)
	playerSteps[player] = nil
	markTutorialComplete(player)
	fireStep(player, false, "", nil)
end

-- Public: check if completed
function TutorialModule.hasCompleted(player)
	return hasCompletedTutorial(player)
end

-- Cleanup when player leaves
game.Players.PlayerRemoving:Connect(function(player)
	playerSteps[player] = nil
end)

return TutorialModule