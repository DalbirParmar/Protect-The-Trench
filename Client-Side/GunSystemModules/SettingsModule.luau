--!strict

--------- player variable setup
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid") :: Humanoid

player.characterAdded:Connect(function(newcharacter: Model)
	character = newcharacter
	humanoid = newcharacter:WaitForChild("Humanoid") :: Humanoid
end)


---- services
local replicatedStorage = game:GetService("ReplicatedStorage")



local gunsystemmodules = replicatedStorage.PlayerSystemLocal

------------------------modules------------------------------------
local shootingmodule = require(gunsystemmodules.ShootingModule)
local reloadingmodule = require(gunsystemmodules.ReloadingModule)
local stabbingmodule = require(gunsystemmodules.StabbingModule)
local whistlemodule = require(gunsystemmodules.WhistleModule)
local grenademodule = require(gunsystemmodules.GrenadeModule)

local viewmodelpath = replicatedStorage.Viewmodels


local SettingsModule = {
	
	
	RossRifle = {
		["Shoot"] = function() shootingmodule:ShootingLogic(false, replicatedStorage.Inputs.Playing.Equipped.Shoot, 0.1, character:FindFirstChild("RossRifle")) end,
		["Reload"] = function() reloadingmodule:ReloadingLogic(character:FindFirstChild("RossRifle"), replicatedStorage.Inputs.Playing.Equipped.Reload) end,
	},
	
	TrenchKnife = {
		["Stab"] = function() stabbingmodule:StabbingLogic(character:FindFirstChild("TrenchKnife"), replicatedStorage.Inputs.Playing.Equipped.Stab) end,
	},
	
	TrenchWhistle = {
		["Whistle"] = function() whistlemodule:WhistleLogic(replicatedStorage.Inputs.Playing.Equipped.Whistle) end,
	},
	
	LMG = {
		["Shoot"] = function() shootingmodule:ShootingLogic(true, replicatedStorage.Inputs.Playing.Equipped.Shoot, 0.05, character:FindFirstChild("LMG")) end,
		["Reload"] = function() reloadingmodule:ReloadingLogic(character:FindFirstChild("LMG"), replicatedStorage.Inputs.Playing.Equipped.Reload) end,
	},
	
	Grenade = {
		["Throw"] = function() grenademodule:GrenadeLogic(character:FindFirstChild("Grenade"), replicatedStorage.Inputs.Playing.Equipped.Throw, 2) end,
	},
}


return SettingsModule
