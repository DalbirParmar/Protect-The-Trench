----- services
local replicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

--------------------------modules-----------------
local VerifySoundModule = require(game.ServerScriptService.ProtectedModuleScripts.VerificationModuleScripts.GiveSoundsForEveryone)


---- remotes
local events = replicatedStorage.GunSystemStuff.RemoteStuff
local MeleeRemote = events.MeleeRemote

----- sound stuff
local splatsound = game.ServerScriptService.ProtectedModuleScripts.Copies.SoundsInGame["Stab Splat Shorter"]


local function  MeleeEvent(plr, given, MeleeTool: Tool)
	--local hit = {}
	local MeleeDamage = 0



	MeleeDamage = MeleeTool:GetAttribute("Damage")

	--warn("need to add collision check on server")

	local params = OverlapParams.new()	

	local hitbox = workspace:GetPartBoundsInBox(MeleeTool.Blade.CFrame,MeleeTool.Blade.Size * 50,params)

	--for i, item in pairs(hitbox) do
	--	if item:IsA("Part") or item:IsA("MeshPart") then
	--		if item.Parent:FindFirstChild("Humanoid") ~= nil and item.Parent.Parent ~= workspace.NPC_Player and item.Parent ~= plr.Character then
	--			if table.find(hit, item.Parent:FindFirstChild("Humanoid")) == nil then

	--				VerifySoundModule:CreateSoundAndPlay(splatsound.SoundId,splatsound.Volume,0,plr,{})
	--				item.Parent:FindFirstChild("Humanoid"):TakeDamage(MeleeDamage)
	--				table.insert(hit, item.Parent:FindFirstChild("Humanoid"))


	--			end
	--		end
	--	end
	--end
	
	local alreadyhit = {}
	
	for i, item in pairs(hitbox) do
		local newitem = item.Parent
		
		if not (newitem:IsA("Part") or newitem:IsA("MeshPart")) then
			continue
		end
		
		if newitem:FindFirstChild("Humanoid") ~= nil and newitem.Parent ~= workspace.NPC_Player and newitem ~= plr.Character then
			
			if table.find(alreadyhit, item:FindFirstChild("Humanoid")) == nil then
				print("FIRED")
				VerifySoundModule:CreateSoundAndPlay(splatsound.SoundId,splatsound.Volume,0,plr,{})
				item:FindFirstChild("Humanoid"):TakeDamage(MeleeDamage)
				table.insert(alreadyhit, item:FindFirstChild("Humanoid"))
			end
			
		end
	end
	
end


MeleeRemote.OnServerEvent:Connect(MeleeEvent)
