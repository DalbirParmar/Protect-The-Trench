local CrouchingModule = {}

--- player variable setup
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid") :: Humanoid

----- services
local replicatedStorage = game:GetService("ReplicatedStorage")

-------------------------------modules-------------------------------
local SoundPlayingService = require(replicatedStorage.SoundPlayingService)
local SharedState = require(script.Parent.SharedState)

local defaultwalkspeed = 16
local percent = 0.9
local crouchdebuff = math.round(defaultwalkspeed * percent)


function CrouchingModule:CrouchingLogic(crouchingaction: InputAction) 
	
	
	
	local pressedevent = crouchingaction.Pressed:Connect(function()
		SharedState.positionstate = "Crouching"
		SharedState.characteranimations["Crouch"]:Play()
		humanoid.HipHeight = SharedState.crouchinghipheight
		humanoid.WalkSpeed -= crouchdebuff
	end)
	
	local releasedevent = crouchingaction.Released:Connect(function()
		SharedState.positionstate = "Standing"
		SharedState.characteranimations["Crouch"]:Stop()
		humanoid.HipHeight = SharedState.normalhipheight
		humanoid.WalkSpeed += crouchdebuff
	end)
	
	local contextparent: InputContext = crouchingaction.Parent

	if not contextparent:IsA("InputContext") then
		error("the crouching action is not a child of an inputcontext")
	end

	contextparent.Changed:Once(function()
		pressedevent:Disconnect()
		releasedevent:Disconnect()
	end)
end


return CrouchingModule
