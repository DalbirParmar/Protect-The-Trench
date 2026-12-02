local WhistleModule = {}

--- player variable setup
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid") :: Humanoid

----- services
local uis = game:GetService("UserInputService")
local replicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local tweenService = game:GetService("TweenService")

local camera = game.Workspace.CurrentCamera

-------------------------------modules-------------------------------
local SoundPlayingService = require(replicatedStorage.SoundPlayingService)
local SharedState = require(script.Parent.SharedState)


----------remotes
local WhistleRemote = replicatedStorage.GunSystemStuff.RemoteStuff.WhistleRemote


local sounds = replicatedStorage.GunSystemStuff.Sounds


function WhistleModule:WhistleLogic(whistlingaction: InputAction) 
	local pressedevent = whistlingaction.Pressed:Connect(function()
		
		-- dont have a whistle animation yet 
		-- there is no actual functionality for this wepaon tbd
		WhistleRemote:FireServer(player)
		SoundPlayingService:OneTimeSounManagerAnPlay(sounds.WhistleSound,1,0,true,character)
	end)
	
	local releasedevent = whistlingaction.Released:Connect(function()
		
	end)
	
	
	local contextparent: InputContext = whistlingaction.Parent

	if not contextparent:IsA("InputContext") then
		error("the firing action is not a child of an inputcontext")
	end

	contextparent.Changed:Once(function()
		pressedevent:Disconnect()
		releasedevent:Disconnect()
	end)

end



return WhistleModule
