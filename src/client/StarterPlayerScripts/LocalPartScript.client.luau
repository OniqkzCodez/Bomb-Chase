local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer
local ObjectsFolder = ReplicatedStorage:WaitForChild("Conveyors")

local ClientParts = Instance.new("Folder",workspace:WaitForChild("Lobby"))
ClientParts.Name = "Converyor_"..LocalPlayer.Name

local ActiveScriptRunner = nil

local function SetPartCollision(part, groupName)
	if part:IsA("BasePart") then
		part.CollisionGroup = groupName
	end
end

local function ConfigureObject(object)
	if object.Name == "ClientObjectScript" then
		local moduleFunction = require(object)
		if ActiveScriptRunner then
			ActiveScriptRunner.ExecuteFunction:Fire(moduleFunction)
		else
			moduleFunction()
		end
		return
	end

	if not object:IsA("BasePart") then
		return
	end

	local customGroup = object:FindFirstChild("SetCollisionGroup")
	if customGroup then
		object.CollisionGroup = customGroup.Value
	else
		object.CollisionGroup = "ClientObjects"
	end

	if object:FindFirstChild("Invisible") then
		object.Transparency = 1
	end
end

local function WatchForChildren(source, target, skipClone)
	source.ChildAdded:Connect(function(child)
		local childCopy = skipClone and child or child:Clone()
		childCopy.Parent = target
		WatchForChildren(child, childCopy, skipClone)
		ConfigureObject(childCopy)
	end)
end

local function ProcessClientMarker(marker, skipClone)
	if marker.Name ~= "ClientObject" then
		return
	end

	if not marker.Parent then
		return
	end

	local objectCopy = skipClone and marker.Parent or marker.Parent:Clone()
	objectCopy.Parent = ClientParts

	WatchForChildren(marker, objectCopy, skipClone)
	ConfigureObject(objectCopy)

	for _, descendant in objectCopy:GetDescendants() do
		ConfigureObject(descendant)
	end
end

local function LoadClientObjects()
	ActiveScriptRunner = script.ScriptRunner:Clone()
	ActiveScriptRunner.Name = "TowerPlaceScriptLoader"
	ActiveScriptRunner.Parent = LocalPlayer.Character

	task.wait()

	for _, object in ObjectsFolder:GetDescendants() do
		ProcessClientMarker(object, false)
	end
end

local function ReloadClientObjects()
	ClientParts:ClearAllChildren()
	LoadClientObjects()
end

local function SetupCharacterCollision(character, groupName)
	if not character then
		return
	end

	for _, part in character:GetChildren() do
		SetPartCollision(part, groupName)
	end

	character.ChildAdded:Connect(function(part)
		SetPartCollision(part, groupName)
	end)
end

local function InitializeOtherPlayer(player)
	player.CharacterAdded:Connect(function(character)
		SetupCharacterCollision(character, "OtherPlayers")
	end)
	SetupCharacterCollision(player.Character, "OtherPlayers")
end

if LocalPlayer.Character then
	LoadClientObjects()
end

LocalPlayer.CharacterAdded:Connect(function(character)
	ReloadClientObjects()
	SetupCharacterCollision(character, "Player")
end)

SetupCharacterCollision(LocalPlayer.Character, "Player")

for _, player in Players:GetPlayers() do
	if player ~= LocalPlayer then
		InitializeOtherPlayer(player)
	end
end

Players.PlayerAdded:Connect(InitializeOtherPlayer)