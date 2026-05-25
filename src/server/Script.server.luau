debounce = false -- The debounce making it so the player cant overlap the fading effect
cooldown = 0.05 -- The cooldown
function OnTouch()
	if debounce == false then
		debounce = true
		for i = 0,1,0.05 do -- The for loop to fade the part
			script.Parent.Transparency = i -- Fading the transparency
			wait(0.05)
		end
		script.Parent.CanCollide = false -- Making it so the player cant collide with the part
		wait(20)
		script.Parent.Transparency = 0 -- Making the part visible again
		script.Parent.CanCollide = true
		wait(cooldown)
		debounce = false
	end
end

script.Parent.Touched:connect(OnTouch)