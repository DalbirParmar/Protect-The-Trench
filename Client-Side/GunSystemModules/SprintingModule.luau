local SprintingModule = {}

--- player variable setup
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid") :: Humanoid


local sprintBar = player.PlayerGui.Sprint.SprintBar


player.characterAdded:Connect(function(newcharacter: Model)
	character = newcharacter
	humanoid = newcharacter:WaitForChild("Humanoid") :: Humanoid
	sprintBar = player.PlayerGui.Sprint.SprintBar
end)


----- services
local uis = game:GetService("UserInputService")
local replicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local tweenService = game:GetService("TweenService")

local camera = game.Workspace.CurrentCamera


-------------------------------modules-------------------------------
local SoundPlayingService = require(replicatedStorage.SoundPlayingService)
local SharedState = require(script.Parent.SharedState)

---------------------------gun system setup
local sounds = replicatedStorage.GunSystemStuff.Sounds



local originscalex = game.StarterGui.Sprint.SprintBar.Size.X.Scale


local materialsoundsrunning = {
	[Enum.Material.Mud] = function() SoundPlayingService:OneTimeSounManagerAnPlay(sounds["dirt run"],0.5,4,true,character) end,
	[Enum.Material.Ground] = function() SoundPlayingService:OneTimeSounManagerAnPlay(sounds["grass run"],0.5,0,true,character) end,
	[Enum.Material.WoodPlanks] = function() SoundPlayingService:OneTimeSounManagerAnPlay(sounds["wood run"],0.5,4,true,character) end,
}

local materialsoundswalking = {
	[Enum.Material.Mud] = function() SoundPlayingService:OneTimeSounManagerAnPlay(sounds["dirt run"],0.1,4,true,character) end,
	[Enum.Material.Ground] = function() SoundPlayingService:OneTimeSounManagerAnPlay(sounds["grass walk"],0.5,0,true,character) end,
	[Enum.Material.WoodPlanks] = function() SoundPlayingService:OneTimeSounManagerAnPlay(sounds["wood run"],0.25,4,true,character) end,
}

local function TweenSprintingBarSize(condition: number, GUI: Frame)
	if not GUI or GUI.Parent == nil then
		return
	end
	
	-- idk if need to check anything
	GUI:TweenSize(UDim2.new(condition, 0, GUI.Size.Y.Scale, 0), Enum.EasingDirection.In, Enum.EasingStyle.Linear, 0)
end

local function DetermineAndApplyWalkSpeed()
	local sprinttowalkdelta = SharedState.sprintspeed - SharedState.walkspeed -- 30 - 16 = 14
	local currentwalkspeed = humanoid.WalkSpeed
	
	currentwalkspeed -= sprinttowalkdelta
	
	return currentwalkspeed
end

local function DetermineAndApplySprintSpeed()
	local sprinttowalkdelta = SharedState.sprintspeed - SharedState.walkspeed
	local givenwalkspeed = humanoid.WalkSpeed
	
	return givenwalkspeed + sprinttowalkdelta
end



local resting = true
local alreadystoppedsprintingcalculated = false


local function SprintingClock()
	while task.wait(SharedState.sprintingcalculationinterval) do		
		if resting then
			
			if SharedState.stamina < SharedState.maxsprintingtime then
				SharedState.stamina += 1
			end
			
			if humanoid.MoveDirection.Magnitude > 0 then
			
				if materialsoundswalking[humanoid.FloorMaterial] then
					materialsoundswalking[humanoid.FloorMaterial]()
				else
					if humanoid.FloorMaterial == Enum.Material.Air then
						TweenSprintingBarSize((SharedState.stamina / SharedState.maxsprintingtime) * originscalex, sprintBar)

						continue
					end
					print("alternative material")
					SoundPlayingService:OneTimeSounManagerAnPlay(sounds["dirt run"],0.25,0,true,character)
				end
				
			end
			
			
			TweenSprintingBarSize((SharedState.stamina / SharedState.maxsprintingtime) * originscalex, sprintBar)
		end
		
		if resting == false then
			if humanoid.MoveDirection.Magnitude > 0 then
				
				if SharedState.stamina > 0 then
					SharedState.stamina -= 1
				end
				
				if materialsoundsrunning[humanoid.FloorMaterial] then
					materialsoundsrunning[humanoid.FloorMaterial]()
				else
					if humanoid.FloorMaterial == Enum.Material.Air then
						TweenSprintingBarSize((SharedState.stamina / SharedState.maxsprintingtime) * originscalex, sprintBar)

						continue
					end
					SoundPlayingService:OneTimeSounManagerAnPlay(sounds["dirt run"],0.5,0,true,character)
				end
			end
			TweenSprintingBarSize((SharedState.stamina /SharedState.maxsprintingtime) * originscalex, sprintBar)
		end
	end
end


 function SprintingModule:SprintingLogic(sprintingaction: InputAction)
	local pressedevent
	
	task.spawn(function()
	 pressedevent = sprintingaction.Pressed:Connect(function()
		if not SharedState:CanSprint() then
			return
		end
		
		resting = false
		SharedState.movementstate = "Sprinting"
		--humanoid.WalkSpeed = SharedState.sprintspeed
		local givenresult = DetermineAndApplySprintSpeed()
		--print("given result: ", givenresult)
		humanoid.WalkSpeed = givenresult 
		alreadystoppedsprintingcalculated = false
		
		while task.wait(SharedState.sprintingcalculationinterval) do
			if not SharedState:CanSprint() then
				if alreadystoppedsprintingcalculated then
					return
				end
				
				alreadystoppedsprintingcalculated = true 
	
				local newresult = DetermineAndApplyWalkSpeed()
				--print("new result: ", givenresult)
				humanoid.WalkSpeed = newresult
				
				resting = true
				SharedState.movementstate = "Walking"

				break
			end
		end
	end)
	
	end)
	
	local releasedevent = sprintingaction.Released:Connect(function()
		if alreadystoppedsprintingcalculated then
			return
		end
		
		alreadystoppedsprintingcalculated = true
		
		resting = true
		SharedState.movementstate = "Walking"

		--humanoid.WalkSpeed = SharedState.walkspeed
		
		local calculatedresult = DetermineAndApplyWalkSpeed()
		--print("calculated result: ", calculatedresult)
		humanoid.WalkSpeed = calculatedresult
	end)
	
	local contextparent: InputContext = sprintingaction.Parent

	if not contextparent:IsA("InputContext") then
		error("the sprinting action is not a child of an inputcontext")
	end

	contextparent.Changed:Once(function()
		pressedevent:Disconnect()
		releasedevent:Disconnect()
	end)
end

task.spawn(function() SprintingClock() end)

return SprintingModule
