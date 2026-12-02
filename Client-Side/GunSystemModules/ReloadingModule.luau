local ReloadingModule = {}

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

---- gunsystemsetup
local sounds = replicatedStorage.GunSystemStuff.Sounds


function ReloadingModule:ReloadingLogic(toolofweapon: Tool?, reloadingaction: InputAction)
	local pressedevent = reloadingaction.Pressed:Connect(function()
		if SharedState:CanReload() then
			SharedState.weaponstate = "Reloading"
			-- we do the reloading logic here
			local weaponmodel = camera:FindFirstChild("Viewmodel"):FindFirstChild(tostring(toolofweapon))
			
			local reloadanim = SharedState.viewmodelanimations["Reload"]
			reloadanim:Play()



			local reloadOutSound = weaponmodel.Sounds.MagOut

			SoundPlayingService:OneTimeSounManagerAnPlay(sounds.MagIn,1,0,true,character)	
			local reloadInSound = weaponmodel.Sounds.MagIn


			reloadanim.Ended:Once(function()
				SharedState.ammo = SharedState.maxammo
				-- there is something weird about how im handling this state thats its letting me spam reload?
				SharedState.weaponstate = "Idle"
			end)

			reloadanim.Destroying:Once(function()
				SharedState.ammo = SharedState.maxammo
				SharedState.weaponstate = "Idle"
			end)


			--task.defer(function()
			if reloadanim.Length > 0 then
				task.wait(reloadanim.Length)

			else
				warn("the track for reloading animation is less than or equal to 0, using default length of 2 seconds")
				task.wait(2)	
				SharedState.ammo = SharedState.maxammo
			end
			SoundPlayingService:OneTimeSounManagerAnPlay(sounds.MagOut,1,0,true,character)
		end
	end)
	
	local contextparent: InputContext = reloadingaction.Parent

	if not contextparent:IsA("InputContext") then
		error("the reloading action is not a child of an inputcontext")
	end

	contextparent.Changed:Once(function()
		pressedevent:Disconnect()
	end)
end

return ReloadingModule
