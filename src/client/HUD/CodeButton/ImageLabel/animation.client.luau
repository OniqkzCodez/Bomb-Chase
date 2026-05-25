local image = script.Parent
local tweenService = game:GetService("TweenService")

local tweenInfo = TweenInfo.new(
	1,
	Enum.EasingStyle.Cubic,
	Enum.EasingDirection.InOut
)

local rotation = -20

while true do
	local tween = tweenService:Create(image, tweenInfo, {Rotation = rotation})
	tween:Play()
	tween.Completed:Wait()
	if rotation == 20 then
		rotation = -20
	else
		rotation = 20
	end
end

