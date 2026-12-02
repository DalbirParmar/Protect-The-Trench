local GrenadeModule = {}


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

---- remotes
local throwremote = replicatedStorage.GunSystemStuff.RemoteStuff.ThrowRemote

--- player variable setup
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid") :: Humanoid


local grenadethrowclientstatscopy = {
	Grenade = {
		speed = 200,
		timetoblow = 2,
	},
}

local function GetTrajectory(startPosition, velocity, lifetime, step)
	local points = {}

	local gravity = Vector3.new(0, -workspace.Gravity, 0)

	for t = 0, lifetime, step do
		local position =
			startPosition
			+ velocity * t
			+ 0.5 * gravity * t^2

		table.insert(points, position)
	end

	return points
end

local function DrawTrajectory(points)
	local newpoints = {}
	
	for i = 1, #points - 1 do
		local a = points[i]
		local b = points[i + 1]

		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.Transparency = 0.5
		part.Material = Enum.Material.Neon
		part.Color = Color3.new(0.333333, 0.333333, 0.498039)
		part.Size = Vector3.new(
			0.1,
			0.1,
			(b-a).Magnitude
		)

		part.CFrame = CFrame.lookAt(
			(a+b)/2,
			b
		)

		part.Parent = workspace
		table.insert(newpoints, part)
	end
	
	return newpoints
end

local function destroypoints(givenpoints)
	for _, eachpart in pairs(givenpoints) do
		if eachpart:IsA("BasePart") then
			eachpart:Destroy()
		end
	end
end

local holding = false
local calculationpersecond = 0.1

function GrenadeModule:GrenadeLogic(toolofweapon: Tool?, grenadeaction: InputAction, explosionbeforetime: number)
	if not toolofweapon then return end
	
	local aimgrenadeto = nil

	
	local releasedevent = grenadeaction.Released:Connect(function()
		
		throwremote:FireServer(toolofweapon, camera.CFrame)
	
		SoundPlayingService:OneTimeSounManagerAnPlay(game.ReplicatedStorage.GunSystemStuff.Sounds.grenadeclick, 1, 0, true, character)
		holding = false
		aimgrenadeto = nil
	end)

	local pressedevent = nil
	 pressedevent = grenadeaction.Pressed:Connect(function()
		
		holding = true
		
		while  holding and pressedevent do
			local toolposition = toolofweapon:GetPivot().Position
			
			local head = character:FindFirstChild("Head")
			if not head then return end
			
			local camera = workspace.CurrentCamera

			local ray = camera:ViewportPointToRay(
				camera.ViewportSize.X / 2,
				camera.ViewportSize.Y / 2
			)

			local result = workspace:Raycast(ray.Origin, ray.Direction * 1000)

			if result then
				 aimgrenadeto = CFrame.new(result.Position)
			else
				aimgrenadeto = CFrame.new(toolposition + camera.CFrame.LookVector * 1000)
			end			
			
			--local predictedvelocity = grenadethrowclientstatscopy[toolofweapon.Name]["speed"] *  toolofweapon:GetPivot().LookVector
			local predictedvelocity = grenadethrowclientstatscopy[toolofweapon.Name]["speed"] *  camera.CFrame.LookVector 

			local points = GetTrajectory(toolposition, predictedvelocity, explosionbeforetime, 0.1)
			if not points then task.wait(calculationpersecond) return end
			local drawnparts = DrawTrajectory(points)
			task.wait(calculationpersecond)
			destroypoints(drawnparts)
		end
	end)
	
	local contextparent: InputContext = grenadeaction.Parent

	if not contextparent:IsA("InputContext") then
		error("the firing action is not a child of an inputcontext")
	end


	contextparent.Changed:Once(function()
		print("changed")
		pressedevent:Disconnect()
		releasedevent:Disconnect()
	end)

end


return GrenadeModule
