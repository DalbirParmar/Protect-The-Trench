

-- remotes
local whistleremote = game.ReplicatedStorage.GunSystemStuff.RemoteStuff.WhistleRemote

const defaultwalkspeed = 16
local maxspeed = defaultwalkspeed * 4
local timebeforewhistlewearsoff = 10

local maxwhistleaffectrangeinstuds = 50

local function onwhistle(player: Player) 
	warn("not verifying whistling rn")
	
	 local playercharacter = player.Character
	if not playercharacter then return end
	
	local playerhumanoid = playercharacter:FindFirstChildOfClass("Humanoid")
	if not playerhumanoid then return end
	
	local playerhumanoidrootpart: BasePart = playercharacter:FindFirstChild("HumanoidRootPart")
	if not playerhumanoidrootpart then return end
	
	local playerspeed = playerhumanoid.WalkSpeed
	local newplayerspeed = playerspeed * 2
	
	
	for _, eachplayer in pairs(game.Players:GetPlayers()) do
		if eachplayer == player then continue end 

		local playerscurrentcharacter = eachplayer.Character
		if not playerscurrentcharacter then continue end 
		
		local playerscurrenthumanoid = eachplayer:FindFirstChildOfClass("Humanoid")
		if not playerscurrenthumanoid then continue end
		
		local currenthumanoidrootpart: BasePart = playerscurrentcharacter:FindFirstChild("HumanoidRootPart")
		if not currenthumanoidrootpart then continue end
		
		local isinrange = math.abs( (playerhumanoidrootpart.Position - currenthumanoidrootpart.Position).Magnitude ) < (maxwhistleaffectrangeinstuds)
		
		if isinrange then
			local currentplayerspeed = playerscurrenthumanoid.WalkSpeed
			local currentnewplayerspeed = currentplayerspeed * 2
			
			playerscurrenthumanoid.WalkSpeed = currentnewplayerspeed
			
			if not (currentplayerspeed > maxspeed or currentnewplayerspeed > maxspeed) then continue end
			
			task.spawn(function()
			currentplayerhumanoid.WalkSpeed = currentnewplayerspeed
			task.wait(timebeforewhistlewearsoff)
			currentplayerhumanoid.WalkSpeed -= currentplayerspeed
			end)
		else
			continue
		end
	end
	
	
	if playerspeed > maxspeed or newplayerspeed > maxspeed  then
		return
	else
		playerhumanoid.WalkSpeed = newplayerspeed
		task.wait(timebeforewhistlewearsoff)
		playerhumanoid.WalkSpeed -= playerspeed
	end
end


whistleremote.OnServerEvent:Connect(onwhistle)