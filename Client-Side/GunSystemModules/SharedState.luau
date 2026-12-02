
local SharedState = {
	weaponstate = "Idle",	
	movementstate = "Walking",
	positionstate = "Standing",
	ammo = 0,
	maxammo = 0,
	meleecooldown = 0,
	
	sprintspeed = 30,
	walkspeed = 16,
	maxsprintingtime = 10,
	stamina = 10,
	sprintingcalculationinterval = 0.25,
	
	crouchinghipheight = -1.9,
	normalhipheight = 0,
	
	viewmodelanimations = nil,
	characteranimations = nil,
}

function SharedState:CanBake()
	return SharedState.weaponstate == "Idle"
end

function SharedState:CanFire()
	return SharedState.weaponstate == "Idle" and SharedState.ammo > 0
end

function SharedState:CanReload()
	return SharedState.weaponstate == "Idle" and SharedState.ammo < SharedState.maxammo
end

function SharedState:CanStab()
	return SharedState.weaponstate == "Idle"  and SharedState.meleecooldown <= 0 
end

function SharedState:IsLoadedAnimations()
	return SharedState.viewmodelanimations ~= nil
end

function SharedState:CanSprint()
	return SharedState.stamina > 0
end

return SharedState
