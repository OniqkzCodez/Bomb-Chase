local rs = game:GetService("ReplicatedStorage")
local ShowResults = rs:WaitForChild("ShowResults")
local TweenService = game:GetService("TweenService")
local player = game.Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local HUD = playerGui:WaitForChild("HUD")
local Results = playerGui:WaitForChild("Results")
local RFrame = Results:WaitForChild("Frame")
local Score = Results:WaitForChild("Score")
local MatchWon = RFrame:WaitForChild("MatchWon")
local MatchLost = RFrame:WaitForChild("MatchLost")
local LeftScore = Score:WaitForChild("LeftScore")
local RightScore = Score:WaitForChild("RightScore")
local Dash = Score:WaitForChild("Dash")
local LostBar1 = MatchLost:WaitForChild("Bar1")
local LostBar2 = MatchLost:WaitForChild("Bar2")
local WonBar1 = MatchWon:WaitForChild("Bar1")
local WonBar2 = MatchWon:WaitForChild("Bar2")

local AvatarEditorService = game:GetService("AvatarEditorService")

local Favorited = nil

local FavoriteEvent = rs:WaitForChild("FavoriteEvent")

local SlideInInfo = TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local SlideOutInfo = TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

local FadeTweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local SFXEventBindable = rs:WaitForChild("SFXEventBindable")

ShowResults.OnClientEvent:Connect(function(Result, Score1, Score2)
	--print("recieved")
	LeftScore.Text = Score1
	RightScore.Text = Score2
	RFrame.Transparency = 1
	MatchWon.Position = UDim2.new(-1, 0, 0.096, 0)
	MatchLost.Position = UDim2.new(-1, 0, 0.096, 0)
	LeftScore.Position = UDim2.new(-1, 0, 0.511, 0)
	RightScore.Position = UDim2.new(-1, 0, 0.511, 0)
	Dash.Position = UDim2.new(-1, 0, 0.5, 0)
	Results.Enabled = true
	WonBar1.Transparency = 0
	WonBar2.Transparency = 0
	LostBar1.Transparency = 0
	LostBar2.Transparency = 0
	local FirstFadeTween = TweenService:Create(RFrame, FadeTweenInfo, {Transparency = 0.2})
	local LeftInTween = TweenService:Create(LeftScore, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(0.327, 0, 0.511, 0)})
	local RightInTween = TweenService:Create(RightScore, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(0.521, 0, 0.511, 0)})
	local DashInTween = TweenService:Create(Dash, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(0.423, 0, 0.5, 0)})
	local LeftOutTween = TweenService:Create(LeftScore, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(1, 0, 0.511, 0)})
	local RightOutTween = TweenService:Create(RightScore, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(1, 0, 0.511, 0)})
	local DashOutTween = TweenService:Create(Dash, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(1, 0, 0.5, 0)})
	FirstFadeTween:Play()
	RightInTween:Play()
	DashInTween:Play()
	LeftInTween:Play()
	if Result == "Win" then
		SFXEventBindable:Fire("ResultsIn")
		MatchWon.Visible = true
		MatchLost.Visible = false
		local SlideIn = TweenService:Create(MatchWon, SlideInInfo, {Position = UDim2.new(0, 0, 0.096, 0)})
		SlideIn:Play()
		SlideIn.Completed:Wait()
		task.wait(3)
		local SlideOut = TweenService:Create(MatchWon, SlideOutInfo, {Position = UDim2.new(1, 0, 0.096, 0)})
		SlideOut:Play()
		RightOutTween:Play()
		DashOutTween:Play()
		LeftOutTween:Play()
		LeftOutTween.Completed:Wait()
		local SecondFadeTween = TweenService:Create(RFrame, FadeTweenInfo, {Transparency = 1})
		SecondFadeTween:Play()
		SecondFadeTween.Completed:Wait()
		Results.Enabled = false
		MatchWon.Visible = false
		MatchLost.Visible = false
		
		if Favorited == false then
			print("Prompted")
			AvatarEditorService:PromptSetFavorite(75476224240423, Enum.AvatarItemType.Asset, true)
			Favorited = true
			FavoriteEvent:FireServer(true)
		end
			
	elseif Result == "Lose" then
		SFXEventBindable:Fire("ResultsIn")
		MatchLost.Visible = true
		MatchWon.Visible = false
		local SlideIn = TweenService:Create(MatchLost, SlideInInfo, {Position = UDim2.new(0, 0, 0.096, 0)})
		SlideIn:Play()
		SlideIn.Completed:Wait()
		task.wait(3)
		local SlideOut = TweenService:Create(MatchLost, SlideOutInfo, {Position = UDim2.new(1, 0, 0.096, 0)})
		SlideOut:Play()
		RightOutTween:Play()
		DashOutTween:Play()
		LeftOutTween:Play()
		LeftOutTween.Completed:Wait()
		local SecondFadeTween = TweenService:Create(RFrame, FadeTweenInfo, {Transparency = 1})
		SecondFadeTween:Play()
		SecondFadeTween.Completed:Wait()
		Results.Enabled = false
		MatchLost.Visible = false
		MatchWon.Visible = false
	end
		
	
end)

FavoriteEvent.OnClientEvent:Connect(function(value)
	if value then
		Favorited = value
	end
end)
