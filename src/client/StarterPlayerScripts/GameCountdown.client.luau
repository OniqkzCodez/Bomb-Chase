local rs = game:GetService("ReplicatedStorage")
local StartCountdown = rs:WaitForChild("StartCountdown")
local players = game:GetService("Players")
local player = players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local TweenService = game:GetService("TweenService")

local GameCountdown = playerGui:WaitForChild("GameCountdown")
local Ready = GameCountdown:WaitForChild("Ready")
local ReadyTop = Ready:WaitForChild("Top")
local ReadyStroke = Ready:WaitForChild("UIStroke")
local ReadyTopStroke = ReadyTop:WaitForChild("UIStroke")

local Bar = GameCountdown:WaitForChild("Bar")
local BarStroke = Bar:WaitForChild("UIStroke")
local Fill = Bar:WaitForChild("Fill")
local FillStroke = Fill:WaitForChild("UIStroke")

local Darken = GameCountdown:WaitForChild("Darken")

local sequence = {"READY?", "SET..."}

local SFXEventBindable = rs:WaitForChild("SFXEventBindable")

local FadeIn = TweenInfo.new(
	0.5,
	Enum.EasingStyle.Quad,
	Enum.EasingDirection.Out
)

local QuickIn = TweenInfo.new(
	0.1,
	Enum.EasingStyle.Quad,
	Enum.EasingDirection.Out
)


StartCountdown.OnClientEvent:Connect(function(endTime, startTime)
	local duration = endTime - startTime
	
	local interval = duration / 2
	

	local BarFill = TweenInfo.new(
		duration,
		Enum.EasingStyle.Linear,
		Enum.EasingDirection.Out
	)
	
	local DarkenTween = TweenService:Create(
		Darken,
		FadeIn,
		{ Transparency = 0.25 }
	)
	
	local ReadyTween = TweenService:Create(
		Ready,
		FadeIn,
		{ TextTransparency = 0 } 
	)
	
	local ReadyStrokeTween = TweenService:Create(
		ReadyStroke,
		FadeIn,
		{ Transparency = 0 } 
	)
	
	local ReadyTopTween = TweenService:Create(
		ReadyTop,
		FadeIn,
		{ TextTransparency = 0 } 
	)
	
	local ReadyTopStrokeTween = TweenService:Create(
		ReadyTopStroke,
		FadeIn,
		{ Transparency = 0 } 
	)
	
	local BarTween = TweenService:Create(
		Bar,
		FadeIn,
		{ Transparency = 0 } 
	)
	
	Fill.Size = UDim2.new(0, 0, 1, 0)
	Fill.Transparency = 0
	
	local FillTween = TweenService:Create(
		Fill,
		BarFill,
		{ Size = UDim2.new(1, 0, 1, 0) } 
	)
	
	local BarStrokeTween = TweenService:Create(
		BarStroke,
		FadeIn,
		{ Transparency = 0 }
	)

	local FillStrokeTween = TweenService:Create(
		FillStroke,
		FadeIn,
		{ Transparency = 0 }
	)
	
	local DarkenFadeTween = TweenService:Create(
		Darken,
		QuickIn,
		{ Transparency = 1 } 
	)

	local ReadyFadeTween = TweenService:Create(
		Ready,
		QuickIn,
		{ TextTransparency = 1 } 
	)

	local ReadyStrokeFadeTween = TweenService:Create(
		ReadyStroke,
		QuickIn,
		{ Transparency = 1 }
	)

	local ReadyTopFadeTween = TweenService:Create(
		ReadyTop,
		QuickIn,
		{ TextTransparency = 1 } 
	)

	local ReadyTopStrokeFadeTween = TweenService:Create(
		ReadyTopStroke,
		QuickIn,
		{ Transparency = 1 }
	)

	local BarFadeTween = TweenService:Create(
		Bar,
		QuickIn,
		{ BackgroundTransparency = 1 }
	)
	
	local BarStrokeFadeTween = TweenService:Create(
		BarStroke,
		QuickIn,
		{ Transparency = 1 }
	)
	
	local FillStrokeFadeTween = TweenService:Create(
		FillStroke,
		QuickIn,
		{ Transparency = 1 }
	)

	local FillFadeTween = TweenService:Create(
		Fill,
		QuickIn,
		{ Transparency = 1}
	)
	
	task.spawn(function()
		for i, word in ipairs(sequence) do
			SFXEventBindable:Fire("CountdownTick")
			Ready.Text = word
			ReadyTop.Text = word
			task.wait(interval)
		end
		
		FillFadeTween:Play()
		BarFadeTween:Play()
		BarStrokeFadeTween:Play()
		FillStrokeFadeTween:Play()
		DarkenFadeTween:Play()
		
		SFXEventBindable:Fire("CountdownFinish")
		Ready.Text = "GO!"
		ReadyTop.Text = "GO!"
		
		task.wait(0.5)

		ReadyFadeTween:Play()
		ReadyStrokeFadeTween:Play()
		ReadyTopFadeTween:Play()
		ReadyTopStrokeFadeTween:Play()
	end)
	
	--task.delay(duration, function()
	--	ReadyFadeTween:Play()
	--	ReadyStrokeFadeTween:Play()
	--	ReadyTopFadeTween:Play()
	--	ReadyTopStrokeFadeTween:Play()

	--	FillFadeTween:Play()
	--	BarFadeTween:Play()
	--	BarStrokeFadeTween:Play()
	--	FillStrokeFadeTween:Play()
	--	DarkenFadeTween:Play()
	--end)
	
	
	DarkenTween:Play()
	ReadyTween:Play()
	ReadyStrokeTween:Play()
	ReadyTopTween:Play()
	ReadyTopStrokeTween:Play()
	BarTween:Play()
	FillTween:Play()
	BarStrokeTween:Play()
	FillStrokeTween:Play()
end)