local replicatedStorage = game:GetService("ReplicatedStorage")
local events = replicatedStorage.GunSystemStuff.RemoteStuff
local Players = game:GetService("Players")

-----------modules-----------------------
local VerifySoundModule = require(game.ServerScriptService.ProtectedModuleScripts.VerificationModuleScripts.GiveSoundsForEveryone)
local ServerVFX = require(game.ServerScriptService.ProtectedModuleScripts.ServerVFX)

------events--------------------
local gunShoot = events.GunRemoteEvent
local DeathRemote = events.SomeoneDiedEvent
local shotReplicate = events.ShotReplicate

local sounds = game.ServerScriptService.ProtectedModuleScripts.Copies.SoundsInGame

local hitsound = sounds["blood-splatter"]
local damages = {RossRifle = 100,LMG = 50}

local maxwaitingperiod = 20
local clientvfx = replicatedStorage.ClientVFX.ClientEffects

function check(plr ,serverPart, serverPoint, weapon, ticks)
	if not serverPart then
		print("shooting returned")
		return
	end
	local originalserverpart = serverPart
	serverPart = serverPart:FindFirstAncestorOfClass("Model")
	if serverPart then
		print("Part Hit (from server): " .. tostring(serverPart))
		if serverPart.Name ~= "Gun" then
			local hitHuman = serverPart:FindFirstChildOfClass("Humanoid")

			if not hitHuman then
				return
			end
			if  Players:GetPlayerFromCharacter(hitHuman.Parent) then
				-- if its not nil it should be a player so we dont want to do anything
				return
			end

			if hitHuman ~= plr.Character.Humanoid then

				if damages[weapon] then
					hitHuman:TakeDamage(damages[weapon])
					ServerVFX:PlayVFXToClient(plr,originalserverpart.CFrame,clientvfx.Glitter.Attachment.ParticleEmitter,serverPart:FindFirstChild("HumanoidRootPart"),2)
					ServerVFX:PlayVFXToClient(plr,originalserverpart.CFrame,clientvfx["Realistic-Explosion-01"].Main.ParticleEmitter,serverPart:FindFirstChild("HumanoidRootPart"),2)
					ServerVFX:PlayVFXToClient(plr,originalserverpart.CFrame,clientvfx["Realistic-Explosion-02"].Main.ParticleEmitter,serverPart:FindFirstChild("HumanoidRootPart"),2)
					ServerVFX:PlayVFXToClient(plr,originalserverpart.CFrame,clientvfx["Smoke-01"].Main.Smoke1,serverPart:FindFirstChild("HumanoidRootPart"),2)
					DeathRemote:FireClient(plr,hitHuman)

				else
					warn("could not find the damage for ".. tostring(weapon) .. " on the server side")
				end

				local positioning
				if serverPart:IsA("Model") then
					positioning = serverPart:GetModelCFrame().Position
				end

				if serverPart:IsA("BasePart") then
					positioning = serverPart.Position
				end

				local count = 0

				task.spawn(function()
					VerifySoundModule:CreateSoundAndPlay(hitsound.SoundId,hitsound.Volume,0,serverPart)
				end)					
			end
		end
		serverPart = serverPart:FindFirstAncestorOfClass("Model")
		if serverPart then
			if serverPart.Name ~= "Gun" then
				local hitHuman = serverPart:FindFirstChildOfClass("Humanoid")
				if hitHuman and hitHuman ~= plr.Character.Humanoid then
					if damages[weapon] then
						hitHuman:TakeDamage(damages[weapon])
					else
						warn("could not find the damage for ".. tostring(weapon) .. " on the server side")
					end		

					local positioning

					if serverPart:IsA("Model") then
						positioning = serverPart:GetModelCFrame().Position
					end

					if serverPart:IsA("BasePart") then
						positioning = serverPart.Position
					end

					local soundpart = Instance.new("Part")
					soundpart.Position = positioning
					soundpart.Transparency = 1
					soundpart.CanTouch = false
					soundpart.CanCollide = false
					soundpart.Parent = workspace.soundparts

					local count = 0

					task.spawn(function()
						repeat task.wait(0.1)  count += 1  print("Waiting: " .. count) until soundpart or count == 3
						VerifySoundModule:CreateSoundAndPlay(hitsound.SoundId,hitsound.Volume,0,soundpart)

						task.wait(1)
						soundpart:Destroy()
					end)					print("success via gun")
				end
			end
		end

	end
end

local model

local function OnShoot (plr, position : Vector3, camera : CFrame, part, point : Vector3, gun:string, ticks)
	local ignore = {plr.Character, workspace.Bullets, workspace.NPC_Effects}
	for i, v in pairs(workspace:GetChildren()) do
		if v.Name == "PlayerCloud".. tostring(plr) then
			table.insert(ignore, v)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	local results = workspace:Spherecast(camera.Position, 1, camera.LookVector * 1000, params)
	local maxendPosition = camera.Position + camera.LookVector * 1000

	--if results then
	--	print("pass")
	--local hitPart = results.Instance
	--local hitPoint = results.Position
	if part ~= nil then
		check(plr, part, point, gun, ticks)
	else
		point = maxendPosition
	end
	--print(part, point)
	shotReplicate:FireAllClients(plr, point)
	--end
end


gunShoot.OnServerEvent:Connect(OnShoot)
