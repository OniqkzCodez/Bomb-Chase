local rs = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local SFXEvent = rs:WaitForChild("SFXEvent")
local SFXEventBindable = rs:WaitForChild("SFXEventBindable")

local SFX = SoundService:WaitForChild("OverallSFX")
local Explosion = SFX:WaitForChild("Explosion")
local BombBeep = SFX:WaitForChild("BombBeep")
local ReadyUpServer = SFX:WaitForChild("ReadyUpServer")
local UnreadyServer = SFX:WaitForChild('UnreadyServer')
local ProfileOpen = SFX:WaitForChild("ProfileOpen")
local ProfileClose = SFX:WaitForChild("ProfileClose")

local function playSFX(object, soundWanted)
	if not object or not soundWanted then return end

	local sound = soundWanted:Clone()
	sound.RollOffMode = Enum.RollOffMode.Linear
	sound.RollOffMinDistance = 10
	sound.RollOffMaxDistance = 100
	sound.Parent = object
	sound:Play()
	sound.Ended:Once(function() sound:Destroy() end)
end

local function endSFX(object, soundWanted)
	if not object or not soundWanted then return end

	local soundName = soundWanted.Name
	local sound = object:FindFirstChild(soundName)
	if sound then
		sound:Stop()
		sound:Destroy()
	end
end

SFXEventBindable.Event:Connect(function(object, soundWanted)
	if not object then
		print("No object for " .. soundWanted)
		return
	end
	
	if soundWanted == "Explosion" then
		playSFX(object, Explosion)
		local player = game.Players:GetPlayerFromCharacter(object.Parent)
		if player then
			SFXEvent:FireClient(player, "NoBomb")
		end
	elseif soundWanted == "BombBeep" then
		playSFX(object, BombBeep)
	elseif soundWanted == "ReadyUpServer" then
		playSFX(object, ReadyUpServer)
	elseif soundWanted == "UnreadyServer" then
		playSFX(object, UnreadyServer)
	elseif soundWanted == "ProfileOpen" then
		playSFX(object, ProfileOpen)
	elseif soundWanted == "ProfileClose" then
		playSFX(object, ProfileClose)
	end
	
end)