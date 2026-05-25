local player = game.Players.LocalPlayer
local rs = game:GetService("ReplicatedStorage")
local ApplyDirt = rs:WaitForChild("ApplyDirtEffect")

local function attach(leg)
	if leg then
		local att = Instance.new("Attachment")
		att.Parent = leg
		game:GetService("Debris"):AddItem(att, 2)

		local ef = game.ReplicatedStorage:WaitForChild("DirtEffect"):WaitForChild("1"):Clone()
		ef.Parent = att
		ef.Visible = true
		return ef
	end
end


ApplyDirt.OnClientEvent:Connect(function(char)
	if char then
		local legL = char:FindFirstChild("Left Leg") or char:FindFirstChild("LeftFoot")
		local legR = char:FindFirstChild("Right Leg") or char:FindFirstChild("RightFoot")
		if legL and legR then
			attach(legL)
			attach(legR)
		else 
			print("Leg or Legs are missing")
		end
	end
end)