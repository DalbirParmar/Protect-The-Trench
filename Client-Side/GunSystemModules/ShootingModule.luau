--!strict
local ShootingModule = {
	--canfire = true
}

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
local gunservice = require(replicatedStorage.ModuleScripts.GunService)
local SoundPlayingService = require(replicatedStorage.SoundPlayingService)
local SharedState = require(script.Parent.SharedState)

---- gunsystemsetup
local playerBullet = replicatedStorage.GunSystemStuff.PlayerBullet
local sounds = replicatedStorage.GunSystemStuff.Sounds




function ShootingModule:ShootingLogic(isautomatic: boolean, firingaction: InputAction, timeuntilshootagain: number, toolofweapon: Tool?)
	if not toolofweapon then
		error("tool of weapon is nil")
		return
	end
	
	if not toolofweapon:IsA("Tool") then
		error("tool of weapon is not a tool")
		return
	end
	
	-- there is only pressed and released so we must make our own hold
	local isholdingshootkeydown = false
	
	
	local pressedevent = firingaction.Pressed:Connect(function()
		if not SharedState:CanFire() then
			return
		end
		
		
		isholdingshootkeydown = true		
		SharedState.weaponstate = "Shooting"

		if isautomatic then
			while isholdingshootkeydown do
				-- we keep firing and we use the released event to stop
				SoundPlayingService:OneTimeSounManagerAnPlay(sounds["Rifle fire"],1,0,false,character)
				local hit, point = gunservice.Shoot("e", camera.CFrame.Position, camera, player, tostring(toolofweapon))
				SharedState.ammo -= 1

				task.wait(timeuntilshootagain)
			end
			
		else
			-- semi automatic fire		
			SoundPlayingService:OneTimeSounManagerAnPlay(sounds["Rifle fire"],1,0,false,character)
			local hit, point = gunservice.Shoot("e", camera.CFrame.Position, camera, player, tostring(toolofweapon))
			SharedState.ammo -= 1
			
			task.wait(timeuntilshootagain)
			SharedState.weaponstate = "Idle"
		end
	end)
	
	
	local releasedevent = firingaction.Released:Connect(function()
		if isautomatic then
			isholdingshootkeydown = false
			SharedState.weaponstate = "Idle"
		end
	end)
	
	local contextparent: InputContext = firingaction.Parent

	if not contextparent:IsA("InputContext") then
		error("the firing action is not a child of an inputcontext")
	end

	contextparent.Changed:Once(function()
		pressedevent:Disconnect()
		releasedevent:Disconnect()
	end)
	
	
	--ShootingModule.canfire = true
end


function  ShootingModule:replicateShotToClient(plr, point, currentoolgiven: Instance?, viewmodelfolder: Folder)
	---- SO WE DONT MAKE OUR PLAYER HAVE TO HEAR ITS OWN SOUND WE CAN STIL PLAY CLEINT SIDE SOUND OHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHH
	if plr ~= player then
		local tweenInfo 
		local bullet = playerBullet:Clone()
		local distance = (bullet.StarterAttach.Position - bullet.EndAttach.Position).Magnitude
		bullet.CFrame = plr.Character:FindFirstChildWhichIsA("Tool").ComingOutFrom.Main.WorldCFrame
		bullet.StarterAttach.Position = Vector3.zero
		bullet.EndAttach.WorldPosition = point
		bullet.CanCollide = false
		tweenInfo = TweenInfo.new((bullet.StarterAttach.WorldPosition - bullet.EndAttach.WorldPosition).Magnitude / 240, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
		bullet.Parent = workspace.Bullets

		local tween = tweenService:Create(bullet.StarterAttach, tweenInfo, { Position = bullet.EndAttach.Position })

		SoundPlayingService:OneTimeSounManagerAnPlay(sounds["Rifle fire"],1,0,true,character)		

		tween:Play()
		tween.Completed:Once(function()
			bullet:Destroy()
		end)
	else
		local tweenInfo 
		local bullet = playerBullet:Clone()
		local distance = (bullet.StarterAttach.Position - bullet.EndAttach.Position).Magnitude

		local toolfinding = viewmodelfolder:FindFirstChild(tostring(currentoolgiven))

		if  toolfinding then
			if not toolfinding:FindFirstChild("Barrel") then
				warn("MY GUN HAS NO BARREL!!!!!!! STOP BULLET TRACING!!!!!")
				return
			else
				bullet.CFrame = toolfinding.Barrel.Attachment.WorldCFrame
			end
		else
			warn("no toolfinding, replicating the bullet tracer is gonna look weird probably")
		end

		bullet.StarterAttach.Position = Vector3.zero
		bullet.EndAttach.WorldPosition = point
		bullet.CanCollide = false
		tweenInfo = TweenInfo.new((bullet.StarterAttach.WorldPosition - bullet.EndAttach.WorldPosition).Magnitude / 240, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
		bullet.Parent = workspace.Bullets

		local tween = tweenService:Create(bullet.StarterAttach, tweenInfo, { Position = bullet.EndAttach.Position })

		local shootAnim = plr.Character:FindFirstChildWhichIsA("Tool").Animations.Shoot
		shootAnim = plr.Character.Humanoid:LoadAnimation(shootAnim)
		shootAnim:Play()

		tween:Play()
		tween.Completed:Once(function()
			bullet:Destroy()
		end)
	end
end


return ShootingModule
