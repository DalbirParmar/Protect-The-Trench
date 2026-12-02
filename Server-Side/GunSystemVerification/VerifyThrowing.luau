local replicatedStorage = game:GetService("ReplicatedStorage")
local events = replicatedStorage.GunSystemStuff.RemoteStuff
local Players = game:GetService("Players")

local PhysicsService = game:GetService("PhysicsService")

-----------modules-----------------------
local VerifySoundModule = require(game.ServerScriptService.ProtectedModuleScripts.VerificationModuleScripts.GiveSoundsForEveryone)
local ServerVFX = require(game.ServerScriptService.ProtectedModuleScripts.ServerVFX)
local explosionservice = require(game.ServerScriptService.ModuleScripts.ExplosionService)
local soundplayingservice = require(game.ServerScriptService.ProtectedModuleScripts.VerificationModuleScripts.GiveSoundsForEveryone)

------events--------------------
local throwremote = events.ThrowRemote


---- remotes
local explosionremote = game.ReplicatedStorage.MiscRemotes.ExplosionRemote


local grenadethrowstats = {
	Grenade = {
	speed = 200,
	timetoblow = 3,
	radius = 25,
	damage = 100,
	terraindamageradius = 1,
	explosiontimer = 1,
	},
}

PhysicsService:RegisterCollisionGroup("SelfPlayer")
PhysicsService:RegisterCollisionGroup("Grenades")

PhysicsService:CollisionGroupSetCollidable(
	"SelfPlayer",
	"Grenades",
	false
)


local function createExplosionRadius(radius, position)
	position = position or Vector3.zero

	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.one * radius * 2
	part.Position = position
	part.Anchored = true
	part.Material = Enum.Material.Neon
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 0
	part.Color = Color3.new(1, 0, 0)

	part.Parent = workspace

	return part
end

local function SetBasePartCollisionGroup(model, collisiongroupname: string)
	for _, partofmodel in pairs(model:GetDescendants()) do
		if partofmodel:IsA("BasePart") or partofmodel:IsA("MeshPart") then
			partofmodel.CollisionGroup = collisiongroupname
		end
	end
end

local explodesound = game.ServerScriptService.ProtectedModuleScripts.Copies.SoundsInGame.grenadeexplode




local function OnThrow(player: Player, grenadeweapon: Tool?, directiontothrow: CFrame)
	if not grenadeweapon then return end
	if not grenadeweapon:IsA("Tool") then return end
	
	local character = player.Character
	if not character then return end

	local rightarm = character:FindFirstChild("Right Arm")
	if not rightarm then return end
	
	local head: BasePart = character:FindFirstChild("Head") 
	if not head then return end
	
	local handle = grenadeweapon:FindFirstChild("Handle")
	if not handle then return end
	
	local foundreplica = game.ReplicatedStorage.GunSystemStuff.Replica:FindFirstChild(grenadeweapon.Name)
	if not foundreplica then return end
	
	local grenadethrown = foundreplica:Clone()
	grenadethrown.Name = grenadeweapon.Name .. "Thrown"
	
	local handle = grenadethrown:FindFirstChild("Handle")
	if not handle then return end
	
	SetBasePartCollisionGroup(character, "SelfPlayer")
	SetBasePartCollisionGroup(grenadethrown, "Grenades")

	
	handle.CanCollide = true
	handle.Anchored = false
	grenadethrown:PivotTo(rightarm.CFrame)
	handle.Transparency = 0
		
	
	grenadethrown.Parent = workspace
	local properties = {}
	--soundplayingservice:CreateSoundAndPlay(game.ServerScriptService.ProtectedModuleScripts.Copies.SoundsInGame.grenadethrow.SoundId, 1, 0, grenadethrown,properties)
	local newsound1 = game.ServerScriptService.ProtectedModuleScripts.Copies.SoundsInGame.grenadethrow:Clone()
	newsound1.Parent = handle
	newsound1:Play()
	
	
	
	handle:SetNetworkOwner(nil)
	
	
	
	--for _, obj in ipairs(grenadethrown:GetDescendants()) do
	--	if obj:IsA("Weld")
	--		or obj:IsA("WeldConstraint")
	--		or obj:IsA("Motor6D") then
	--		obj:Destroy()
	--	end
	--end
	
	if not grenadethrowstats[grenadeweapon.Name] then warn("there is no grenade type for this grenade: ", grenadeweapon.Name) return end

	local direction =  nil


	if directiontothrow then
		direction = directiontothrow.LookVector
	else
		direction = rightarm.CFrame.LookVector
	end
	

	local speed = nil

	local foundspeed = grenadethrowstats[grenadeweapon.Name]["speed"]

	if not foundspeed then
		speed = 80
	else
		speed = foundspeed
	end


	handle.AssemblyLinearVelocity = direction * speed


	local timetoblow = nil

	local foundtimetoblow = grenadethrowstats[grenadeweapon.Name]["timetoblow"]

	if not foundtimetoblow then
		timetoblow = 3
	else
		timetoblow = foundtimetoblow
	end

	local radius = nil
	local foundradius = grenadethrowstats[grenadeweapon.Name]["radius"]

	if not foundradius then
		radius = 10
	else
		radius = foundradius
	end

	local maxdamage = nil
	local foundmaxdamage = grenadethrowstats[grenadeweapon.Name]["damage"]

	if not foundmaxdamage then
		maxdamage = 100
	else
		maxdamage = foundmaxdamage
	end

	local terraindamageradius = nil
	local foundterraindamageradius = grenadethrowstats[grenadeweapon.Name]["terraindamageradius"]
	if not foundterraindamageradius then
		terraindamageradius = 10 
	else
		terraindamageradius = foundterraindamageradius
	end

	local explosiontimer = nil
	local foundexplosiontimer = grenadethrowstats[grenadeweapon.Name]["explosiontimer"]
	if not foundexplosiontimer then
		explosiontimer = 0.5
	else
		explosiontimer = foundexplosiontimer
	end

	
	task.wait(timetoblow)
	
	--local test = createExplosionRadius(radius, grenadethrown.Position)

	local soundplayingpart = Instance.new("Part")
	soundplayingpart.CanCollide = false
	soundplayingpart.Position = handle.Position

	soundplayingpart.Anchored = true
	soundplayingpart.Transparency = 1
	
	soundplayingpart.Parent = workspace
	
	
	local newsound2 = explodesound:Clone()
	newsound2.Parent = soundplayingpart
	
	
	newsound2:Play()
	
	task.spawn(function()
		task.wait(newsound2.TimeLength)
		soundplayingpart:Destroy()
	end)
	
	--soundplayingservice:CreateSoundAndPlay(game.ServerScriptService.ProtectedModuleScripts.Copies.SoundsInGame.grenadeexplode.SoundId, 1, 0, grenadethrown.Parent,properties)
	
	if grenadethrown then
		for _, thing in pairs(grenadethrown:GetChildren()) do
			if thing:IsA("BasePart") or thing:IsA("MeshPart") then
				thing.Transparency = 1
			end
		end
	end
	
	-- exclude self player? idk
	explosionservice:CalculateExplosion(handle.CFrame, radius, maxdamage, {explosivedeviceitself = grenadethrown})
	
	explosionremote:FireAllClients(
		handle.CFrame.Position,
		radius,
		explosiontimer
	)
	
	--- break terrain 
	workspace.Terrain:FillBall(
		handle.CFrame.Position,
		terraindamageradius,
		Enum.Material.Air
	)
	
		
	SetBasePartCollisionGroup(grenadethrown, "Default")
	SetBasePartCollisionGroup(character, "Default")

	task.wait(game.ServerScriptService.ProtectedModuleScripts.Copies.SoundsInGame.grenadeexplode.TimeLength)
	if grenadethrown then
		grenadethrown:Destroy()
		--test:Destroy()
	end
end

throwremote.OnServerEvent:Connect(OnThrow)
