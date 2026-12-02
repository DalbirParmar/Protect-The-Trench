local StabbingModule = {}

--- player variable setup
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()

player.characterAdded:Connect(function(newcharacter: Model)
	character = newcharacter
end)

----- services
local uis = game:GetService("UserInputService")
local replicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local tweenService = game:GetService("TweenService")

local camera = game.Workspace.CurrentCamera

-----------------modules----------------------
local SoundPlayingService = require(replicatedStorage.SoundPlayingService)
local SharedState = require(script.Parent.SharedState)

-----remotes
local meleeremote = replicatedStorage.GunSystemStuff.RemoteStuff.MeleeRemote

---- gunsystemsetup
local sounds = replicatedStorage.GunSystemStuff.Sounds


local meleecooldowns = {
	["TrenchKnife"] = 0.5,
	
}

local function CountStabbingCooldown()
	while SharedState.meleecooldown > 0 do
		task.wait(0.1)
		SharedState.meleecooldown -= 0.1
	end
end

function StabbingModule:StabbingLogic(toolofweapon: Tool?,stabbingaction: InputAction)
	local pressedevent = stabbingaction.Pressed:Connect(function()
		if not SharedState:CanStab() then
			return
		end
		
		local params = OverlapParams.new()	

		local toolfound = camera:FindFirstChild("Viewmodel"):FindFirstChild(tostring(toolofweapon))
		local hitbox = workspace:GetPartBoundsInBox(toolfound.Blade.CFrame,toolfound.Blade.Size * 50,params)
		
		local firetocheck = false
		for i, item in pairs(hitbox) do
			if item:IsA("Part") or item:IsA("MeshPart") then
				if item.Parent:FindFirstChild("Humanoid") ~= nil and item.Parent.Parent ~= workspace.NPC_Player then
					--if table.find(hit, item.Parent:FindFirstChild("Humanoid")) == nil then

					firetocheck = true
					--end
				end
			end
		end
		
		if firetocheck then
			meleeremote:FireServer(hitbox,toolofweapon)
		end
		
		local foundcooldown = meleecooldowns[toolofweapon.Name]
		if foundcooldown then
			SharedState.meleecooldown = foundcooldown
		else
			warn("couldnt find a cooldown for: " .. tostring(toolofweapon))
			SharedState.meleecooldown = 1
		end
		

		task.spawn(function()
			CountStabbingCooldown()
		end)
		
		SharedState.viewmodelanimations["Stab"]:Play()

		SoundPlayingService:OneTimeSounManagerAnPlay(sounds["Stab Twice 6 (SFX)"],2,0,true,character)
		
		
		--task.delay(SharedState.meleecooldown,function()
		--	SharedState.meleecooldown = 0
		--end)
	end)
	

	local contextparent: InputContext = stabbingaction.Parent

	if not contextparent:IsA("InputContext") then
		error("the stabbing action is not a child of an inputcontext")
	end

	contextparent.Changed:Once(function()
		pressedevent:Disconnect()
		--releasedevent:Disconnect()
	end)


end




return StabbingModule
