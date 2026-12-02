local BakingModule = {}

--- player variable setup
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid") :: Humanoid

----- services
local uis = game:GetService("UserInputService")
local replicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local tweenService = game:GetService("TweenService")
local camera = workspace.CurrentCamera

-------------------------------modules-------------------------------
local SoundPlayingService = require(replicatedStorage.SoundPlayingService)
local SharedState = require(script.Parent.SharedState)

local cookingitems = workspace.CookingItems


--- remotes
local bakingremote = replicatedStorage.GunSystemStuff.RemoteStuff.BakingRemote


 function BakingModule:BakingLogic(bakingaction: InputAction)
	local pressed = bakingaction.Pressed:Connect(function()
		bakingremote:FireServer("Eat")
	end)
	
	
	local contextobject = bakingaction.Parent
	if not contextobject:IsA("InputContext") then
		error("the firing action is not a child of an inputcontext")
	end
	
	contextobject.Changed:Once(function()
		pressed:Disconnect()
	end)
end




return BakingModule
