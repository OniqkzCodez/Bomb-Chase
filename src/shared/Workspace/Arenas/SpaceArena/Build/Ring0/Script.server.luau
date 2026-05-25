-- simple script for part rotation
-- made by @rogeryplayer23, make sure to follow me :D

local part = script.Parent
while true do
	task.wait(0.005)
	part.Orientation = part.Orientation + Vector3.new(0, 1 * 1.5,0) -- change to your liking. 3 is the speed by the way
	end