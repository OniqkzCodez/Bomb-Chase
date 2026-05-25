local effect = script.Parent
local TweenService = game:GetService("TweenService")

local RunService = game:GetService("RunService")


RunService.Heartbeat:Connect(function()
	effect.Rotation += 1
end)