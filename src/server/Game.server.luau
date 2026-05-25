local players = game:GetService("Players")
local replicatedStorage = game:GetService("ReplicatedStorage")
local serverScriptService = game:GetService("ServerScriptService")

local bombModule = require(serverScriptService.Modules:WaitForChild("BombModule"))
local queueModule = require(serverScriptService.Modules:WaitForChild("QueueModule"))
local timeoutModule = require(serverScriptService.Modules:WaitForChild("TimeoutModule"))
local playerStatsModule = require(serverScriptService.Modules:WaitForChild("PlayerStatsModule"))

local startGame = replicatedStorage:WaitForChild("StartGame")
local bombExplode = replicatedStorage:WaitForChild("BombExplode")
local disableQueueView = replicatedStorage:WaitForChild("DisableQueueView")
local toggleInGameView = replicatedStorage:WaitForChild("ToggleInGameView")
local changeScore = replicatedStorage:WaitForChild("ChangeScore")
local inGame = replicatedStorage:WaitForChild("InGame")
local getMap = replicatedStorage:WaitForChild("GetMap")
local getTileBindable = replicatedStorage:WaitForChild("GetTileBindable")
local endGameEvent = replicatedStorage:WaitForChild("EndGame")
local Lava = workspace.Arenas.LavaArena:WaitForChild("Lava") 
local Lava1 = workspace.Arenas.LavaArena:WaitForChild("Lava1") 
local GetBombEvent = replicatedStorage:WaitForChild("GetBombEvent")
local TurnOffReset = replicatedStorage:WaitForChild("TurnOffReset")
local MapSwap = replicatedStorage:WaitForChild("MapSwap")
local UnusedMaps = replicatedStorage:WaitForChild("UnusedMaps")

local MapCoverer = replicatedStorage:WaitForChild('MapCoverer')
local TweenService = game:GetService("TweenService")

local ArenasFolder = workspace:WaitForChild("Arenas")
local endbombeffects = replicatedStorage:WaitForChild("endbombeffects")

local StartCountdown = replicatedStorage:WaitForChild("StartCountdown")

local GetTeam = replicatedStorage:WaitForChild("GetTeam")
local ShowTeammates = replicatedStorage:WaitForChild("ShowTeammates")
local GetAllPlayers = replicatedStorage:WaitForChild("GetAllPlayers")
local ShowResults = replicatedStorage:WaitForChild("ShowResults")

local WatchReset
local DieConn = {}
local lavaDebounce = {}

local maps = {Arena = ArenasFolder:WaitForChild("BeachArena"), RoadArena = ArenasFolder:WaitForChild("RoadArena"), FortArena = ArenasFolder:WaitForChild("FortArena"), LavaArena = ArenasFolder:WaitForChild("LavaArena"), CourseArena = ArenasFolder:WaitForChild("ValleyArena"), SpaceArena = ArenasFolder:WaitForChild("SpaceArena")}
local mapSide = {{Name = "BeachArena", Side = "Right"}, {Name = "RoadArena", Side = "Right"}, {Name = "FortArena", Side = "Right"}, {Name = "LavaArena", Side = "Left"}, {Name = "ValleyArena", Side = "Left"}, {Name = "SpaceArena", Side = "Left"}}
local points = {}
local gamePlayers = {}
local tileConns = {}
local ExplodedCD = {}
local gameRunning = {}
local AbsoluteGame = {}
local playerMapLookup = {}

local announce = replicatedStorage:WaitForChild("Announce")

local SSS = game:GetService("ServerScriptService")
local TutorialModule = require(SSS.Modules:WaitForChild("TutorialModule"))

local SFXEvent = replicatedStorage:WaitForChild("SFXEvent")

local function initMap(mapName)
	if not points[mapName] then
		points[mapName] = { Team1 = 0, Team2 = 0 }
	end
	if not gamePlayers[mapName] then
		gamePlayers[mapName] = { Team1 = {}, Team2 = {} }
	end
end

local function getRandomPlayer(group)
	return #group > 0 and group[math.random(#group)] or nil
end

local function getPlayers(mapName)
	initMap(mapName)
	return gamePlayers[mapName].Team1, gamePlayers[mapName].Team2
end

local function getTeam(player, mapName)
	local info = playerMapLookup[player]
	if info and info.map == mapName then return info.team end
	return nil
end

local function getPlayerMap(player)
	local info = playerMapLookup[player]
	return info and info.map or nil
end

local function teleportPlayer(player, cframe, speed)
	local character = player.Character
	if not character then return end
	local hrp = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChild("Humanoid")
	if hrp then 
		hrp.CFrame = CFrame.new(cframe.Position + Vector3.new(0, 3, 0))
	end
	
	if humanoid then 
		humanoid.WalkSpeed = speed
		humanoid.JumpPower = 50 
	end
end

local function updateMonitorText(mapName, score1, score2, timerText, timerColor)
	local monitor = maps[mapName]:FindFirstChild("Monitor")
	if not monitor then return end
	
	for _, side in ipairs({"Front"}) do
		local frame = monitor[side].MainFrame
		frame.score_t1.Text = score1
		frame.score_t2.Text = score2
		if timerText then
			frame.timer.Text = timerText
			frame.timer.TextColor3 = timerColor or Color3.new(1, 1, 1)
		end
	end
end

local function setupMonitor(mapName)
	local monitor = maps[mapName]:FindFirstChild("Monitor")
	if not monitor then return end
	
	for _, side in ipairs({"Front"}) do
		local frame = monitor[side].MainFrame
		frame.timer.Text = "IN PROGRESS"
		frame.timer.TextColor3 = Color3.fromRGB(1, 249, 0)
		frame.score_t1.Text = 0
		frame.score_t1.TextColor3 = Color3.fromRGB(0, 190, 249)
		frame.score_t2.Text = 0
		frame.score_t2.TextColor3 = Color3.fromRGB(245, 18, 0)
	end
end

local function disableMonitor(mapName)
	local monitor = maps[mapName]:FindFirstChild("Monitor")
	if not monitor then return end
	
	for _, side in ipairs({"Front"}) do
		local frame = monitor[side].MainFrame
		frame.timer.Text = "WAITING"
		frame.timer.TextColor3 = Color3.new(1, 1, 1)
		frame.score_t1.Text = 0
		frame.score_t1.TextColor3 = Color3.new(1, 1, 1)
		frame.score_t2.Text = 0
		frame.score_t2.TextColor3 = Color3.new(1, 1, 1)
	end
end

local function endGame(mapName)
	for _, teamName in ipairs({"Team1", "Team2"}) do
		if gamePlayers[mapName] then
			for _, p in ipairs(gamePlayers[mapName][teamName]) do
				playerMapLookup[p] = nil
			end
		end
	end
	gamePlayers[mapName] = { Team1 = {}, Team2 = {} }
	points[mapName] = { Team1 = 0, Team2 = 0 }
	disableMonitor(mapName)
	AbsoluteGame[mapName] = false
end

local function removePlayerFromGame(player, mapName)
	if not mapName then return end
	playerMapLookup[player] = nil
	for _, teamName in ipairs({"Team1", "Team2"}) do
		local idx = table.find(gamePlayers[mapName][teamName], player)
		if idx then table.remove(gamePlayers[mapName][teamName], idx) end
	end
end

local function restartRound(mapName)
	if not mapName then return end
	
	if gameRunning[mapName] == true then 
		return 
	else
		gameRunning[mapName] = true
	end
	
	local team1, team2 = getPlayers(mapName)
	local spawn1 = maps[mapName]:WaitForChild("t1")
	local spawn2 = maps[mapName]:WaitForChild("t2")
	local allPlayers = {}
	
	for _, player in ipairs(team1) do
		local char = player.Character
		if not char then continue end
		table.insert(allPlayers, player)

	
		teleportPlayer(player, spawn1.CFrame, 0)
		SFXEvent:FireClient(player, "NoBomb")
		SFXEvent:FireClient(player, "EndRoundMusic")
		endbombeffects:FireClient(player)

		local hrp = char:FindFirstChild("HumanoidRootPart")
		if hrp then hrp.Anchored = true end

		hrp = char:WaitForChild("HumanoidRootPart")
		local playerDisplay = hrp:WaitForChild("Player Display")
		if playerDisplay then
			playerDisplay.Enabled = false
		end

		local humanoid = char:WaitForChild("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = 0

			print("Fired team1")
		end
		
		ShowTeammates:FireClient(player, team1, true)
	end
	
	for _, player in ipairs(team2) do
		local char = player.Character
		if not char then continue end
		table.insert(allPlayers, player)

		teleportPlayer(player, spawn2.CFrame, 0)
		SFXEvent:FireClient(player, "NoBomb")
		SFXEvent:FireClient(player, "EndRoundMusic")
		endbombeffects:FireClient(player)

		local hrp = char:FindFirstChild("HumanoidRootPart")
		if hrp then hrp.Anchored = true end
		
		hrp = char:WaitForChild("HumanoidRootPart")
		local playerDisplay = hrp:WaitForChild("Player Display")
		if playerDisplay then
			playerDisplay.Enabled = false
		end

		local humanoid = char:WaitForChild("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = 0

			print("Fired team2")
		end
		
		ShowTeammates:FireClient(player, team2, true)
 	end
	
	local startTime = os.clock()
	local endTime = startTime + 2

	for _, player in ipairs(allPlayers) do
		StartCountdown:FireClient(player, endTime, startTime)
	end
	
	local randomPlayer = getRandomPlayer(allPlayers)
	
	task.delay(endTime - startTime, function()
		
		if not AbsoluteGame[mapName] then return end
		
		
		WatchReset(allPlayers)

		local GaveBomb = false

		if randomPlayer then

			for _, player in ipairs(allPlayers) do
				local char = player.Character
				if char then
					local hrp = char:FindFirstChild("HumanoidRootPart")
					if hrp then hrp.Anchored = false end

					local humanoid = char:FindFirstChild("Humanoid")
					if humanoid then
						if randomPlayer ~= player then
							humanoid.WalkSpeed = 20
						else
							humanoid.WalkSpeed = 26
						end
					end
				end
			end
			
			for _,player in ipairs(allPlayers) do
				if randomPlayer ~= player then
					GetBombEvent:FireClient(player, false)
				end
			end
			
			bombModule.GiveBomb(randomPlayer, mapName)
			bombModule.StartTimer(mapName)
		end
	end)
end

local function awardWinners(playerList)
	for _, player in ipairs(playerList) do
		playerStatsModule.Add(player, "Wins", 1)
		playerStatsModule.Add(player, "Streak", 1)
		playerStatsModule.Add(player, "XP", 150)
		playerStatsModule.Add(player, "Money",  100)
	end
end

local function notifyLosers(playerList)
	for _, player in ipairs(playerList) do
		playerStatsModule.Set(player, "Streak", 0)
	end
end

local function teleportPlayersOut(playerList, mapName)
	print(mapName)
	local leaveQueueBrick = maps[mapName]:WaitForChild("LeaveQueuePosition")
	bombModule.Deactive(mapName)
	for _, player in ipairs(playerList) do
		teleportPlayer(player, leaveQueueBrick.CFrame, 28)
		toggleInGameView:FireClient(player, false, nil, nil)
		SFXEvent:FireClient(player, "BackgroundMusic")
		SFXEvent:FireClient(player, "EndHeartbeat")
		endbombeffects:FireClient(player)
		SFXEvent:FireClient(player, "NoBomb")
		local char = player.Character
		if char then
			local hrp = player.Character:FindFirstChild("HumanoidRootPart")
			local PlayerDisplay = hrp and hrp:FindFirstChild("Player Display")
			if PlayerDisplay then
				PlayerDisplay.Enabled = true
			end
		end
	end
end

local function handleWin(mapName, winTeam, points1, points2)
	bombModule.Deactive(mapName)
	local team1, team2 = getPlayers(mapName)
	
	if winTeam == "Team1" then
		print("Team1")
		awardWinners(team1)
		notifyLosers(team2)
		for _, player in team1 do 
			ShowResults:FireClient(player, "Win", points1, points2)
			TutorialModule.CompletedStep(player, 3, "Victory")
			--changeScore:FireClient(player, "VICTORY!!!!", "Womp Womp")
			TurnOffReset:FireClient(player, true)
		end
		
		for _, player in team2 do
			ShowResults:FireClient(player, "Lose", points1, points2)
			TutorialModule.CompletedStep(player, 3, "Defeat")
			--changeScore:FireClient(player, "VICTORY!!!!", "Womp Womp")
			TurnOffReset:FireClient(player, true)
		end
		
		updateMonitorText(mapName, "L", "W")
	elseif winTeam == "Team2" then	
		print("Team2")
		awardWinners(team2)
		notifyLosers(team1)
		for _, player in team2 do 
			ShowResults:FireClient(player, "Win", points1, points2)
			--changeScore:FireClient(player, "Womp Womp", "VICTORY!!!!")
			TurnOffReset:FireClient(player, true)

			endbombeffects:FireClient(player)
		end
		
		for _, player in team1 do 
			ShowResults:FireClient(player, "Lose", points1, points2)
			--changeScore:FireClient(player, "Womp Womp", "VICTORY!!!!")
			TurnOffReset:FireClient(player, true)
			endbombeffects:FireClient(player)
		end
		
		updateMonitorText(mapName, "L", "W")
	end
	
	
	task.wait(5)
	
	teleportPlayersOut(team1, mapName)
	teleportPlayersOut(team2, mapName)
	
	endGame(mapName)
	endGameEvent:Fire(mapName)
	
end

local function SetTileColor(tile, color)
	if tile then
		local PadBase = tile:WaitForChild("PadBase")
		local lights = tile:WaitForChild("Lights")
		for _, light in ipairs(lights:GetChildren()) do
			light.Color = color
		end
		PadBase.Color = color
	end
end

local function SetupScreenColor(tile, color)
	if tile and color then
		local Screen = tile:FindFirstChild("Screen")
		local background = Screen.Front.Frame.Frame:FindFirstChild("Background")
		if not background then return end
		local Avatar = Screen.Front.Frame.Frame.Avatar
		local BackgroundGradient = Screen.Front.Frame.Frame.Background.BackgroundGradient
		local LightGradient = Screen.Front.Frame.CanvasGroup.LightGradient
		if color == "blue" then
			LightGradient.Color = replicatedStorage.Gui.Gradients.FlowyBlueGradient.Color
			BackgroundGradient.Color = replicatedStorage.Gui.Gradients.BlueBackgroundGradient.Color
		elseif color == "green" then
			LightGradient.Color = replicatedStorage.Gui.Gradients.FlowyGreenGradient.Color
			BackgroundGradient.Color = replicatedStorage.Gui.Gradients.GreenBackgroundGradient.Color
		elseif color == "red" then
			LightGradient.Color = replicatedStorage.Gui.Gradients.FlowyRedGradient.Color
			BackgroundGradient.Color = replicatedStorage.Gui.Gradients.RedBackgroundGradient.Color
		end
	end
end

WatchReset = function(AllPlayers)
	for _, player in pairs(AllPlayers) do
		--print(player.Name)
		local character = player.Character
		if not character then 
			--print("No Character found")
			for i = 1, 10 do
				task.wait(0.2)
				character = player.Character
				if character then 
					break
				end
			end
			continue
		end
		local humanoid = character:WaitForChild("Humanoid")
		
		if DieConn[player] then
			DieConn[player]:Disconnect()
			DieConn[player] = nil
		end
		
		DieConn[player] = humanoid.Died:Connect(function()
			local Holder = bombModule.GetCurrent()
			local mapName = getPlayerMap(player)
			if not mapName then return end
			print(ExplodedCD[mapName])
			if gameRunning[mapName] == false then return end
			if ExplodedCD[mapName] == false or ExplodedCD[mapName] == nil then
				print(player.Name .. "Reset or Died")
				if DieConn[player] then
					DieConn[player]:Disconnect()
					DieConn[player] = nil
				end
				bombModule.Deactive(mapName)
				gameRunning[mapName] = false
				local team = getTeam(player, mapName)
				local team1, team2 = getPlayers(mapName)
				if team == "Team1" then
					points[mapName].Team2 += 1
					ShowTeammates:FireClient(player, team1, false)
					for _, p in ipairs(gamePlayers[mapName].Team2) do
						playerStatsModule.Add(p, "Money", 15)
					end
				elseif team == "Team2" then
					points[mapName].Team1 += 1
					ShowTeammates:FireClient(player, team2, false)
					for _, p in ipairs(gamePlayers[mapName].Team1) do
						playerStatsModule.Add(p, "Money", 15)
					end
				end

				local p1, p2 = points[mapName].Team1, points[mapName].Team2
				local team1, team2 = getPlayers(mapName)

				if p1 >= 5 then
					handleWin(mapName, "Team1", p1, p2)
				elseif p2 >= 5 then
					handleWin(mapName, "Team2", p1, p2)
				else
					updateMonitorText(mapName, p1, p2)

					for _, p in ipairs(team1) do changeScore:FireClient(p, p1, p2) end
					for _, p in ipairs(team2) do 
						changeScore:FireClient(p, p1, p2) 
					end

					task.wait(4)
					restartRound(mapName)
				end
			end
		end)
	end
end

startGame.Event:Connect(function(mapName)
	initMap(mapName)
	if AbsoluteGame[mapName] then return end
	AbsoluteGame[mapName] = true
	gameRunning[mapName] = true
	local team1, team2 = queueModule.GetQueue(mapName)
	local spawn1 = maps[mapName]:WaitForChild("t1")
	local spawn2 = maps[mapName]:WaitForChild("t2")
	local allPlayers = {}
	
	
	for _, player in ipairs(team1) do
		local char = player.Character
		if not char then continue end
		table.insert(gamePlayers[mapName].Team1, player)
		playerMapLookup[player] = {map = mapName, team = "Team1"}
		table.insert(allPlayers, player)
		changeScore:FireClient(player, 0, 0)
		TurnOffReset:FireClient(player, false)
		TutorialModule.CompletedStep(player, 2)
		
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if hrp then hrp.Anchored = true end

		hrp = char:WaitForChild("HumanoidRootPart")
		local playerDisplay = hrp:WaitForChild("Player Display")
		playerDisplay.Enabled = false
		--print("Sent")
		disableQueueView:FireClient(player)
		toggleInGameView:FireClient(player, true, team1, team2)
		local CurrentHolder = bombModule.GetCurrent(mapName)
		teleportPlayer(player, spawn1.CFrame, 0)
		
		
		local humanoid = char:WaitForChild("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = 0
			--print("Fired team1")
		end
		
		ShowTeammates:FireClient(player, team1, true)
	end
	
	for _, player in ipairs(team2) do
		local char = player.Character
		if not char then continue end
		table.insert(gamePlayers[mapName].Team2, player)
		playerMapLookup[player] = {map = mapName, team = "Team2"}
		table.insert(allPlayers, player)
		changeScore:FireClient(player, 0, 0)
		TurnOffReset:FireClient(player, false)
		TutorialModule.CompletedStep(player, 2)

		local hrp = char:FindFirstChild("HumanoidRootPart")
		if hrp then hrp.Anchored = true end

		hrp = char:WaitForChild("HumanoidRootPart")
		local playerDisplay = hrp:WaitForChild("Player Display")
		playerDisplay.Enabled = false
		--print("Sent")
		disableQueueView:FireClient(player)
		toggleInGameView:FireClient(player, true, team1, team2)
		local CurrentHolder = bombModule.GetCurrent(mapName)
		teleportPlayer(player, spawn2.CFrame, 0)
	
		local humanoid = char:WaitForChild("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = 0

			--print("Fired team2")
		end
		
		ShowTeammates:FireClient(player, team2, true)
	end
	
	setupMonitor(mapName)
	
	local startTime = os.clock()
	local endTime = startTime + 2
	
	for _, player in ipairs(allPlayers) do
		StartCountdown:FireClient(player, endTime, startTime)
	end
	
	local randomPlayer = getRandomPlayer(allPlayers)
	
	task.delay(endTime - startTime, function()
		
		if not AbsoluteGame[mapName] then return end
		
		WatchReset(allPlayers)

		local GaveBomb = false

		if randomPlayer then

			for _, player in ipairs(allPlayers) do
				local char = player.Character
				if char then
					local hrp = char:FindFirstChild("HumanoidRootPart")
					if hrp then hrp.Anchored = false end

					local humanoid = char:FindFirstChild("Humanoid")
					if humanoid then
						if randomPlayer ~= player then
							humanoid.WalkSpeed = 20
						else
							humanoid.WalkSpeed = 26
						end
					end
				end
			end

			for _,player in ipairs(allPlayers) do
				if randomPlayer ~= player then
					GetBombEvent:FireClient(player, false)
				end
			end

			bombModule.GiveBomb(randomPlayer, mapName)
			bombModule.StartTimer(mapName)
		end
	end)
	
	
end)

bombExplode.Event:Connect(function(player)
	local mapName = getPlayerMap(player)
	if not mapName then return end
	
	gameRunning[mapName] = false
	
	ExplodedCD[mapName] = true 
	bombModule.Deactive(mapName)
	local team = getTeam(player, mapName)
	if team == "Team1" then
		points[mapName].Team2 += 1
		for _, p in ipairs(gamePlayers[mapName].Team2) do
			playerStatsModule.Add(p, "Money", 15)
		end
	elseif team == "Team2" then
		points[mapName].Team1 += 1
		for _, p in ipairs(gamePlayers[mapName].Team1) do
			playerStatsModule.Add(p, "Money", 15)
		end
	end
	
	local p1, p2 = points[mapName].Team1, points[mapName].Team2
	local team1, team2 = getPlayers(mapName)
	
	for _, t in ipairs({team1, team2}) do
		for _, p in ipairs(t) do
			SFXEvent:FireClient(p, "EndHeartbeat")
			endbombeffects:FireClient(p)
		end
	end
	
	if p1 >= 5 then
		handleWin(mapName, "Team1", p1, p2)
		
		for _, p in ipairs(team1) do ShowTeammates:FireClient(p, team1, false) end
		for _, p in ipairs(team2) do ShowTeammates:FireClient(p, team2, false) end
	elseif p2 >= 5 then
		handleWin(mapName, "Team2", p1, p2)
		
		for _, p in ipairs(team1) do ShowTeammates:FireClient(p, team1, false) end
		for _, p in ipairs(team2) do ShowTeammates:FireClient(p, team2, false) end
	else
		updateMonitorText(mapName, p1, p2)
		
		for _, p in ipairs(team1) do changeScore:FireClient(p, p1, p2) end
		for _, p in ipairs(team2) do changeScore:FireClient(p, p1, p2) end
		
		task.wait(3)
		ExplodedCD[mapName] = false
		restartRound(mapName)
	end
	
end)

players.PlayerRemoving:Connect(function(player)
	if tileConns[player] then
		tileConns[player]:Disconnect()
		tileConns[player] = nil
	end
	if DieConn[player] then
		DieConn[player]:Disconnect()
		DieConn[player] = nil
	end
	lavaDebounce[player] = nil

	local mapName = getPlayerMap(player)
	if not mapName then return end
	
	local team = getTeam(player, mapName)
	local currentHolder = bombModule.GetCurrent(mapName)
	
	removePlayerFromGame(player, mapName)
	
	local tileData = getTileBindable:Invoke(player)
	if tileData then
		SetTileColor(tileData.object, Color3.fromRGB(255, 0, 0))
		SetupScreenColor(tileData.object, "red")
	end
	
	
	local team1, team2 = getPlayers(mapName)
	
	if #team1 == 0 or #team2 == 0 then
		gameRunning[mapName] = false
		bombModule.Deactive(mapName)
		updateMonitorText(mapName, team == "Team1" and "L" or "W", team == "Team2" and "L" or "W")
		
		local winners = #team1 > 0 and team1 or team2
		local losers = #team1 == 0 and team1 or team2
		
		awardWinners(winners)
		
		if #team1 == 0 then
			handleWin(mapName, "Team2", points[mapName].Team1, points[mapName].Team2)
		elseif #team2 == 0 then
			handleWin(mapName, "Team1", points[mapName].Team1, points[mapName].Team2)
		end
		
		for _, p in ipairs(losers) do
			playerStatsModule.Set(p, "Streak", 0)
			ShowTeammates:FireClient(p, losers, false)
			endbombeffects:FireClient(p)
		end
		
		for _, p in ipairs(winners) do
			ShowTeammates:FireClient(p, winners, false)
			endbombeffects:FireClient(p)
		end
		
		teleportPlayersOut(winners, mapName)
		teleportPlayersOut(losers, mapName)
		
		endGame(mapName)
		endGameEvent:Fire(mapName)
		
	else
		if currentHolder == player then
			if team == "Team1" then
				points[mapName].Team2 += 1
				for _, p in ipairs(gamePlayers[mapName].Team2) do
					playerStatsModule.Add(p, "Money", 15)
				end
			elseif team == "Team2" then
				points[mapName].Team1 += 1
				for _, p in ipairs(gamePlayers[mapName].Team1) do
					playerStatsModule.Add(p, "Money", 15)
				end
			end
			restartRound(mapName)
		end

		queueModule.RemoveFromQueue(player)
		timeoutModule.Timeout(player, 10)
	end
end)

players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		local tile = getTileBindable:Invoke(player)
		local humanoid = character:WaitForChild("Humanoid")
		
		local mapName = getPlayerMap(player)
		local team = getTeam(player, mapName)
		if mapName and team then
			local spawnPart = maps[mapName]:FindFirstChild(team == "Team1" and "t1" or "t2")
			if spawnPart then
				teleportPlayer(player, spawnPart.CFrame, 0)
				humanoid.JumpPower = 0
			end
		end

		if tile then
			SetTileColor(tile.object, Color3.fromRGB(4, 255, 0))
			SetupScreenColor(tile.object, "green")
		end
		
		if tileConns[player] then
			tileConns[player]:Disconnect()
			tileConns[player] = nil
		end
		
		tileConns[player] = humanoid.HealthChanged:Connect(function()
			local tileData = getTileBindable:Invoke(player)
			if tileData and humanoid.Health <= 0 then
				SetTileColor(tileData.object, Color3.fromRGB(255, 0, 0))
				SetupScreenColor(tileData.object, "red")
				tileConns[player]:Disconnect()
				tileConns[player] = nil
			end
		end)
	end)
end)

inGame.OnInvoke = function(player)
	local mapName = getPlayerMap(player)
	return mapName and getTeam(player, mapName) ~= nil
end

getMap.OnInvoke = getPlayerMap

function lavaTouch(hit)
	if hit.Name == "TileHitbox" then
		local character = hit.Parent
		if character then
			local player = players:GetPlayerFromCharacter(character)
			if player and not lavaDebounce[player] then
				lavaDebounce[player] = true

				local humanoid = character:FindFirstChild("Humanoid")
				if humanoid and humanoid.Health > 0 then
					humanoid.Health = 0
				end

				task.delay(1, function() lavaDebounce[player] = nil end)
			end
		end
	end
end

Lava.Touched:Connect(function(hit)
	lavaTouch(hit)
end)
Lava1.Touched:Connect(function(hit)
	lavaTouch(hit)
end)

GetTeam.OnInvoke = function(player, mapName)
	return getTeam(player, mapName)
end

GetAllPlayers.OnInvoke = function(player)
	local mapName = getPlayerMap(player)
	return getPlayers(mapName)
end

local MapSwapTime = {}
local MapSwapCounter = {}

local function HideMonitor(currentmap)
	local monitor = currentmap:FindFirstChild("Monitor")
	if monitor then
		monitor.Front.Enabled = false
	end
end

local function ShowMonitor(currentmap)
	local monitor = currentmap:FindFirstChild("Monitor")
	if monitor then
		monitor.Front.Enabled = true
	end
end

local function SwapMap(currentmap, newMap, newSide)
	local Clone = MapCoverer:Clone()
	Clone.Parent = workspace
	Clone:SetPrimaryPartCFrame(currentmap.PrimaryPart.CFrame * CFrame.new(0, 50, 0))
	for _, part in ipairs(Clone:GetChildren()) do
		local coverTween = TweenService:Create(part, TweenInfo.new(2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {Transparency = 0})
		coverTween:Play()
	end
	task.wait(1)
	currentmap.Parent = UnusedMaps
	newMap:SetPrimaryPartCFrame(currentmap.PrimaryPart.CFrame)
	newMap.Parent = ArenasFolder
	task.wait(1)
	for _, part in ipairs(Clone:GetChildren()) do
		local uncoverTween = TweenService:Create(part, TweenInfo.new(2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {Transparency = 1})
		uncoverTween:Play()
	end

	ShowMonitor(currentmap)
	currentmap.Swappable.Value = true
	Clone:Destroy()
end

local function createMapSwapCounter(currentmap)
	MapSwapTime[currentmap] = math.random(210, 240)
	local running = true
	MapSwapCounter[currentmap] = task.spawn(function()
		while running == true do
			task.wait(1)
			MapSwapTime[currentmap] -= 1
			if MapSwapTime[currentmap] <= 0 then
				if gameRunning[currentmap.Name] == false or gameRunning[currentmap.Name] == nil then
					print("Swapping")

					local unusedChildren = UnusedMaps:GetChildren()
					if #unusedChildren == 0 then running = false return end
					local newMap
					repeat
						newMap = unusedChildren[math.random(#unusedChildren)]
						task.wait(1)
					until newMap.Swappable.Value == true
					newMap.Swappable.Value = false
					maps[currentmap.Name] = nil
					maps[newMap.Name] = newMap

					local index2 = nil
					for i, entry in ipairs(mapSide) do
						if entry.Name == currentmap.Name then
							index2 = i
							break
						end
					end
					local newSide
					if index2 then
						local oldSide = mapSide[index2].Side
						newSide = oldSide
						table.remove(mapSide, index2)
						table.insert(mapSide, {Name = newMap.Name, Side = oldSide})
					end

					MapSwap:Fire(currentmap.Name, newMap.Name)
					SwapMap(currentmap, newMap, newSide)

					createMapSwapCounter(newMap)

					running = false
					MapSwapCounter[currentmap] = nil
					MapSwapTime[currentmap] = nil
				end
			end
		end
	end)
end

for _, currentmap in pairs(maps) do
	--print(currentmap)
	createMapSwapCounter(currentmap)
end