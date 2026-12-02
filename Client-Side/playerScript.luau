local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid") :: Humanoid
local playerGui = game.Players.LocalPlayer:WaitForChild("PlayerGui")

local uis = game:GetService("UserInputService")
local replicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local camera = game.Workspace.CurrentCamera


local gunsystemmodules = replicatedStorage.PlayerSystemLocal
local crosshairui = playerGui:WaitForChild("PlayerSystemStuff"):WaitForChild("Crosshairui")

------------------------------------------ MODULES -------------------------------
local viewmodelmodule = require(gunsystemmodules.ViewmodelModule)
local shootingmodule = require(gunsystemmodules.ShootingModule)
local sprintingmodule = require(gunsystemmodules.SprintingModule)
local crouchingmodule = require(gunsystemmodules.CrouchingModule)
local bakingmodule = require(gunsystemmodules.BakingModule)
local settingsmodule = require(gunsystemmodules.SettingsModule)
local animationmodule = require(gunsystemmodules.AnimationModule)
local sharedstatemodule = require(gunsystemmodules.SharedState)

------remote events
local replicateShot = replicatedStorage.GunSystemStuff.RemoteStuff.ShotReplicate



-- Renders the viewmodel PLEASE DO NOT TOUCH THIS AND MAKE IT INTO SEVERAL FUNCTIONS THAT MAKES IT HARDER TO TRACK
local playerplayingcontext = replicatedStorage.Inputs.Playing
local lobbycontext = replicatedStorage.Inputs.Lobby

-- this is to say which weapon has what ability can be multiple
local weaponabilities = {
	["RossRifle"] = {"Shoot", "Reload"}, 
	["TrenchKnife"] = {"Stab"},
	["TrenchWhistle"] = {"Whistle"},
	["Grenade"] = {"Throw"},
	["LMG"] = {"Shoot", "Reload"}
}

-- since we are using the objects as a way to determine the context to disable certain controls we use this table to say which context we shut off when we unequip the tool
local weaponbindcontexts = {
	["RossRifle"] = replicatedStorage.Inputs.Playing.Equipped,
	["TrenchKnife"] = replicatedStorage.Inputs.Playing.Equipped,
	["TrenchWhistle"] = replicatedStorage.Inputs.Playing.Equipped,
	["Grenade"] = replicatedStorage.Inputs.Playing.Equipped,
	["LMG"] = replicatedStorage.Inputs.Playing.Equipped,
}

local ammolist = {
	["RossRifle"] = 10,
	["LMG"] = 20,
}

local exceptions = {
	["Attack"] = {playerplayingcontext.Equipped.Shoot, playerplayingcontext.Equipped.Stab, playerplayingcontext.Equipped.Throw}
}

RunService.RenderStepped:Connect(function()
	viewmodelmodule:RenderViewmodel()
end)

local equippedbefore = {}


local function GetRecentAmmo(tool: Tool, alreadyequipped: {string})
	local foundpriortoolammovalue = alreadyequipped[tool.Name]
	if foundpriortoolammovalue then
		return foundpriortoolammovalue
	else
		return nil
	end

end

local function GetMaxAmmo(tool: Tool): number
	if ammolist[tostring(tool)] then
		return ammolist[tostring(tool)]
	else
		return nil
	end
end

local function GetDevice(): string
	if uis.KeyboardEnabled then
		return "PC"
	elseif uis.TouchEnabled then
		return "Mobile"
	elseif uis.GamepadEnabled then
		return "Console"
	else
		return "PC"
	end
end


local function SetMobileGUIVisibilityToControl(maincontextobject: InputContext, playermobilescreengui: ScreenGui, exceptions: { 	[string]: {InputAction} })
	if maincontextobject.Enabled then
		
		-- since we have buttons like attack where shoot and stab both apply
		for name, eachtable in pairs(exceptions) do
			for _, inputaction: InputAction in pairs(eachtable) do
				if not inputaction:IsA("InputAction") then
					error("you put the wrong thing in a predetermined table im expecting only input action objects here")
				end
				
				local foundbutton = playermobilescreengui:FindFirstChild(tostring(inputaction))

				if not foundbutton then
					continue
				end
				
				local currentparent = inputaction
				
				-- basically the condition is for each input action if their closest input context is enabled it should show the mobile button as acontrol because the control is enabled for either of the overlapping control
				repeat 
					
					currentparent = currentparent.Parent
					
				until  currentparent == maincontextobject or currentparent:IsA("InputContext")
				
				if currentparent.Enabled then
					foundbutton.Visible = true
				end
			end
		end
		
		for _, inputaction in pairs(maincontextobject:GetChildren()) do
			if not inputaction:IsA("InputAction") then
				continue
			end
			
			if not inputaction.Enabled then
				continue
			end
			
			local foundbutton = playermobilescreengui:FindFirstChild(tostring(inputaction))
			
			if not foundbutton then
				continue
			end
			
			foundbutton.Visible = true			
			
		end
		
	end
end


------ loading animations for the players character
sharedstatemodule.characteranimations = animationmodule:LoadAnimations(character)


local mainevents = {}

-- To add viewmodel on tool equip
local function WeaponAdded()
	local addedevent = character.ChildAdded:Connect(function(child)
		if not child:IsA("Tool") then
			return
		end

		if not weaponabilities[tostring(child)] then
			--warn("there is no assosciated weapon ability with the supposed weapon equipped")
			return
		end

		

		uis.MouseIconEnabled = false

		-- we dont want the actual model to be visible, we want the viewmodel to replace that
		for i, v in pairs(child:GetChildren()) do
			if v:IsA("Part") or v:IsA("MeshPart") or v:IsA("UnionOperation") then
				v.Transparency = 1
			end
		end

		local presetviewmodel = replicatedStorage.Viewmodels:FindFirstChild(child.Name)
		local viewmodel = nil

		-- find viewmodel and put in camera
		if presetviewmodel then
			viewmodel = presetviewmodel:Clone()
			viewmodel.Parent = viewmodelmodule.viewmodelfolder
			viewmodel:SetPrimaryPartCFrame(camera.CFrame)			
		end
		
		local maxammofound = GetMaxAmmo(child)
		local foundammo = GetRecentAmmo(child, equippedbefore) or maxammofound
		
		if foundammo then
			sharedstatemodule.ammo = foundammo
			sharedstatemodule.maxammo = maxammofound
		end
		
		--if not equippedbefore[child.Name]  then
		--	equippedbefore[child.Name] = GetMaxAmmo(child)
		--end

		if viewmodel then
			sharedstatemodule.viewmodelanimations = animationmodule:LoadAnimations(viewmodel)
			
			-- our currnet setup has it so maybe a weapon has an idle anim
			if sharedstatemodule.viewmodelanimations["Idle"] then
				sharedstatemodule.viewmodelanimations["Idle"]:Play()
			else
				warn("there is no idle animation for this weapon equipped: ", child.Name)
			end
		end
		
		

		-- if gun have crosshair use
		local crosshair = nil
		if viewmodel then
			crosshair = viewmodel:FindFirstChild("CrossHair")
		else
			warn("no viewmodel")
		end
			
		if crosshair then
			crosshairui.Image = crosshair.Texture
			crosshairui.ImageTransparency = 0
		else
			crosshairui.ImageTransparency = 1
		end

		-- each weapon will have an ability so we can iterate to just give it what its assosciated in a table (hashmap)
		for index, abilitystring in pairs(weaponabilities[child.Name]) do

			-- in the settings module its a hashmap to the control function
			local keytofunction = settingsmodule[child.Name][abilitystring]
			local contextfound: InputContext? = weaponbindcontexts[child.Name]
			if keytofunction and contextfound then
				contextfound.Enabled = true
				keytofunction()
			else
				error("could not find ability for this weapon: " .. tostring(abilitystring))
			end
		end

		SetMobileGUIVisibilityToControl(game.ReplicatedStorage.Inputs.Playing, playerGui:FindFirstChild("Mobile"),exceptions)
	end)
	
	table.insert(mainevents,addedevent)

end

local function WeaponRemovedLogic(child: any?)
	if not child:IsA("Tool") then
		return
	end

	local toolname = child.Name

	local foundweapon = viewmodelmodule.viewmodelfolder:FindFirstChild(toolname)

	uis.MouseIconEnabled = true
	if foundweapon then
		foundweapon:Destroy()
	end

	local contextfound: InputContext? = weaponbindcontexts[toolname]

	if contextfound then
		contextfound.Enabled = false
	end

	if sharedstatemodule.viewmodelanimations then
		-- our currnet setup has it so maybe a weapon has an idle anim
		if sharedstatemodule.viewmodelanimations["Idle"] then
			sharedstatemodule.viewmodelanimations["Idle"]:Stop()
		end

		if sharedstatemodule:IsLoadedAnimations() then
			animationmodule:DeleteOldAnimations(sharedstatemodule.viewmodelanimations)
		end

	end



	SetMobileGUIVisibilityToControl(game.ReplicatedStorage.Inputs.Playing, playerGui:FindFirstChild("Mobile"),exceptions)

	--- saving ammo value in between equipping the same weapon
	if GetRecentAmmo(child, equippedbefore) then

		if equippedbefore[child.Name] > sharedstatemodule.ammo then
			equippedbefore[child.Name] = sharedstatemodule.ammo
		end

	end

	crosshairui.ImageTransparency = 1
end

-- Remove viewmodel on tool unequip
local function WeaponRemoved()
	local removedevent = character.ChildRemoved:Connect(function(child)
		if not child:IsA("Tool") then
			return
		end

		local toolname = child.Name

		local foundweapon = viewmodelmodule.viewmodelfolder:FindFirstChild(toolname)

		uis.MouseIconEnabled = true
		if foundweapon then
			foundweapon:Destroy()
		end

		local contextfound: InputContext? = weaponbindcontexts[toolname]

		if contextfound then
			contextfound.Enabled = false
		end
		
		if sharedstatemodule.viewmodelanimations then
			-- our currnet setup has it so maybe a weapon has an idle anim
			if sharedstatemodule.viewmodelanimations["Idle"] then
				sharedstatemodule.viewmodelanimations["Idle"]:Stop()
			end
		
			if sharedstatemodule:IsLoadedAnimations() then
				animationmodule:DeleteOldAnimations(sharedstatemodule.viewmodelanimations)
			end
			
		end

		

		SetMobileGUIVisibilityToControl(game.ReplicatedStorage.Inputs.Playing, playerGui:FindFirstChild("Mobile"),exceptions)
		
		--- saving ammo value in between equipping the same weapon
		if GetRecentAmmo(child, equippedbefore) then
		
			if equippedbefore[child.Name] > sharedstatemodule.ammo then
				equippedbefore[child.Name] = sharedstatemodule.ammo
			end
		
		end
		
		crosshairui.ImageTransparency = 1
		
	end)
	table.insert(mainevents, removedevent)
end




WeaponAdded()
WeaponRemoved()



if not RunService:IsStudio() then
	player.CameraMode = Enum.CameraMode.LockFirstPerson
end

humanoid.Died:Connect(function()
	local foundtoolequipped = character:FindFirstChildOfClass("Tool")
	if foundtoolequipped then
		WeaponRemovedLogic(foundtoolequipped)
	end
end)

player.CharacterAdded:Connect(function(newcharacter: Model)
	viewmodelmodule.viewmodelfolder:ClearAllChildren()

	for _, weaponevent in pairs(mainevents) do
		if weaponevent then
			weaponevent:Disconnect()
		end
	end
	
	character = player.Character or player.CharacterAdded:Wait()
	humanoid = character:WaitForChild("Humanoid") :: Humanoid
	playerGui = game.Players.LocalPlayer:WaitForChild("PlayerGui")
	crosshairui = playerGui:WaitForChild("PlayerSystemStuff"):WaitForChild("Crosshairui")
	
	WeaponAdded()
	WeaponRemoved()
	
end)

---- this is not dependent on having a weapon equipped
sprintingmodule:SprintingLogic(replicatedStorage.Inputs.Playing.Sprint)
crouchingmodule:CrouchingLogic(replicatedStorage.Inputs.Playing.Crouch)
bakingmodule:BakingLogic(replicatedStorage.Inputs.Lobby.Baking)

---- to show bullet tracer thing given to client
replicateShot.OnClientEvent:Connect(function(plr, point)
	shootingmodule:replicateShotToClient(plr, point,viewmodelmodule.viewmodelfolder:FindFirstChildOfClass("Model"), viewmodelmodule.viewmodelfolder)
end)

---- this is seperate from the rest of the script, but needed to track context for other scripts
player:GetPropertyChangedSignal("Team"):Connect(function()
	if player.Team == game.Teams.Alive then
		lobbycontext.Enabled = false
	else
		lobbycontext.Enabled = true
	end
end)




--- for my baking script thats independent of this because its just reliant on interactio
local doughproximityprompt = workspace.CookingItems:WaitForChild("dough").ProximityPrompt
local cookingovenproximityprompt = workspace.CookingItems.cookingoven.ProximityPrompt
local bakingremote = game.ReplicatedStorage.GunSystemStuff.RemoteStuff.BakingRemote

doughproximityprompt.Triggered:Connect(function()
	if not lobbycontext.Enabled then return end
	bakingremote:FireServer("GiveDough")
end)

cookingovenproximityprompt.Triggered:Connect(function()
	if not lobbycontext.Enabled then return end
	local foundtool = player.Character:FindFirstChildOfClass("Tool")
	if foundtool then
		if  foundtool.Name ~= "dough" then
			return
		end
	else
		return
	end

	bakingremote:FireServer("GiveDoughBread")
end)

