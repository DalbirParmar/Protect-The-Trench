
------------------------ modules
local VerifySoundModule = require(game.ServerScriptService.ProtectedModuleScripts.VerificationModuleScripts.GiveSoundsForEveryone)

local replicatedStorage = game:GetService("ReplicatedStorage")
local events = replicatedStorage.MiscRemotes

-------- remotes
local SoundRemote = events.SoundRemoteEvent


local function PlaySoundStuff(Player: Player,params: {[string]: any})
	--print(params)
	VerifySoundModule:PlaySoundForEveryone(Player,params)
end

SoundRemote.OnServerEvent:Connect(PlaySoundStuff)
