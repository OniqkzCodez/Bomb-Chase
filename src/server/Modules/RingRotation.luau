local runService = game:GetService("RunService")

local ringRotation = {}

function ringRotation.init()
	local ring1 = workspace:FindFirstChild("Ring1")
	local ring0 = workspace:FindFirstChild("Ring0")
	local ball0 = workspace:FindFirstChild("Ball0")

	local time1 = 0
	local time0 = 0
	local timeBall0 = 0
	
	runService.Heartbeat:Connect(function(deltaTime)
		time1 += deltaTime
		time0 += deltaTime
		timeBall0 += deltaTime
		
		local t = os.clock()
		local oscX = math.sin(t) * 5
		local oscZ = math.cos(t) * 5

		if ring1 and time1 >= 0.033 then
			time1 = 0
			ring1.Orientation = vector.create(oscX, ring1.Orientation.Y + 0.75, oscZ)
		end

		if ring0 and time0 >= 0.033 then
			time0 = 0
			ring0.Orientation = vector.create(oscX, ring0.Orientation.Y + 1, oscZ)
		end
		
		if ball0 and timeBall0 >= 0.033 then
			timeBall0 = 0
			ball0.Orientation = vector.create(oscX, ball0.Orientation.Y + 0.75, oscZ)
		end
	end)
end

return ringRotation


