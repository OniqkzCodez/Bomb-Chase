--// Services
local TweenService = game:GetService("TweenService")

local UI_TWEEN_INFO = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

--// UI Elements
local Holder = script.Parent

--// Functions
local function SetupButton(button: GuiButton)
	local uiScale = button:WaitForChild("ButtonScale")
	local titleText = button:WaitForChild("Title")
	local uiStroke = titleText:WaitForChild("UIStroke")

	local typingThread = nil 

	local function animateText(targetVisible: boolean)
		if typingThread then
			task.cancel(typingThread)
		end

		--// Title Text Animation
		typingThread = task.spawn(function()
			local length = #titleText.Text

			if targetVisible then
				for i = 0, length do
					titleText.MaxVisibleGraphemes = i
					task.wait(0.01)
				end
			else
				for i = titleText.MaxVisibleGraphemes, 0, -1 do
					titleText.MaxVisibleGraphemes = i
					task.wait(0.01)
				end
			end
		end)
	end

	--// Hover Entered
	button.MouseEnter:Connect(function()
		TweenService:Create(uiScale, UI_TWEEN_INFO, {Scale = 1.1}):Play()
		TweenService:Create(titleText, UI_TWEEN_INFO, {TextTransparency = 0}):Play()
		TweenService:Create(uiStroke, UI_TWEEN_INFO, {Transparency = 0}):Play()

		animateText(true)
	end)

	--// Hover Ended
	button.MouseLeave:Connect(function()
		TweenService:Create(uiScale, UI_TWEEN_INFO, {Scale = 1}):Play()
		TweenService:Create(titleText, UI_TWEEN_INFO, {TextTransparency = 1}):Play()
		TweenService:Create(uiStroke, UI_TWEEN_INFO, {Transparency = 1}):Play()

		animateText(false)
	end)

	--// Button Clicked
	button.Activated:Connect(function()
		--print(button.Name, "was clicked!")
	end)
end

--// Main
for _, child in Holder:GetChildren() do
	if child:IsA("GuiButton") then
		SetupButton(child)
	end
end