--!strict
local ViewmodelModule = {
 	viewmodelfolder = Instance.new("Folder")
}

local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid") :: Humanoid

player.characterAdded:Connect(function(newcharacter: Model)
	character = newcharacter
	humanoid = newcharacter:WaitForChild("Humanoid") :: Humanoid
end)


local uis = game:GetService("UserInputService")
local replicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local camera = game.Workspace.CurrentCamera

-- modules
local sharedstate = require(script.Parent.SharedState)


-- Renders the viewmodel PLEASE DO NOT TOUCH THIS AND MAKE IT INTO SEVERAL FUNCTIONS THAT MAKES IT HARDER TO TRACK


local mousedelta=0
local swayx=0
local swayy=0
local zoom = 0

local isSprinting = false
local isAiming = false

local sprintcf = CFrame.new()
local bobble = CFrame.new()
local wobble = CFrame.new()

local swaycf = CFrame.new()
local aimcf = CFrame.new()

---- im using this folder to know there is a viewmodel
ViewmodelModule.viewmodelfolder.Name = "Viewmodel"
ViewmodelModule.viewmodelfolder.Parent = camera




-- this is for a single frame, so need renderstepped for this
function ViewmodelModule:RenderViewmodel()
	--for i, v in pairs(ViewmodelModule.viewmodelfolder:GetChildren()) do
	--	if v:IsA("Model") then
	
			local v = ViewmodelModule.viewmodelfolder:FindFirstChildOfClass("Model")
			
			if not v then
				return
			end
			
	
			if (uis:IsKeyDown(Enum.KeyCode.LeftShift) or sharedstate.movementstate == "Sprinting") and not uis:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) and v:FindFirstChild("SprintPart") ~= nil then
				local offset = v.SprintPart.CFrame:ToObjectSpace(v.HumanoidRootPart.CFrame)
				sprintcf = sprintcf:Lerp(offset, 0.15)
			else
				local offset = CFrame.new()
				sprintcf = sprintcf:Lerp(offset, 0.15)
			end
			
		
			
			if humanoid.MoveDirection.Magnitude > 0 then
				if (uis:IsKeyDown(Enum.KeyCode.LeftShift) or sharedstate.movementstate == "Sprinting") and not uis:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
					local bobbleX = math.cos(tick() * 2.5) * 0.1
					local bobbleY = math.abs(math.sin(tick() * 2.5)) * 0.1
					local bobbleZ = math.abs(math.sin(tick() * 3)) * 0.5
					bobble = CFrame.new(bobbleX, bobbleY, bobbleZ)
				else
					local bobbleX = math.cos(tick() * 5) * 0.05
					local bobbleY = math.abs(math.sin(tick() * 5)) * 0.05
					bobble = CFrame.new(bobbleX, bobbleY, 0)
				end
				
				if wobble == nil then
					wobble = CFrame.new(0,0,0)
				end
				
				wobble = wobble:Lerp(CFrame.new(0,0,0), 0.25)
			else
				if bobble == nil then
					bobble = CFrame.new(0,0,0)
				end
				
				bobble = bobble:Lerp(CFrame.new(0,0,0), 0.25)
				
				local wobbleX = math.cos(tick() * 2.5) * 0.1
				local wobbleY = math.abs(math.sin(tick() * 0.75)) * 0.1
				local wobbleZ = math.abs(math.sin(tick() * 0.5)) * 0.5
				wobble = CFrame.new(wobbleX, wobbleY, wobbleZ)
			end
			
			

			if uis:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) or isAiming == true then
				v:PivotTo(camera.CFrame * swaycf * aimcf * bobble)
				if zoom > 0 then
					zoom -= 1
				end
			else
				v:PivotTo(camera.CFrame * swaycf * aimcf * sprintcf * bobble * wobble) 
				if zoom < 20 then
					zoom += 1
				end
			end

			if (uis:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) or isAiming) and v:FindFirstChild("AimPart") ~= nil then
				local offset = v.AimPart.CFrame:ToObjectSpace(v.CamPart.CFrame)
				aimcf = aimcf:Lerp(offset, 0.15)
			else
				local offset = CFrame.new()
				aimcf = aimcf:Lerp(offset, 0.15)
			end

		--end
	--end
	mousedelta = uis:GetMouseDelta()/50

	swayx = math.clamp(mousedelta.X, -0.2, 0.2)
	swayy = math.clamp(mousedelta.Y, -0.2, 0.2)

	swaycf = swaycf:Lerp(CFrame.new(swayx, swayy, 0), 0.3)
end

return ViewmodelModule
