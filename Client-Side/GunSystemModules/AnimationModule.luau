local AnimationModule = {}

function AnimationModule:LoadAnimations(ToLoad: Instance): {[string]: AnimationTrack}

	local animators: {[string]: AnimationTrack} = {}

	--for index, model: Model in pairs(FolderToLoadAnimationsFromModels:GetChildren()) do
	--local animationfolder = getters:GetInstance(ToLoad,"Animations",false,0)
	local animationfolder = ToLoad:FindFirstChild("Animations") 

	if animationfolder then
		for index, animation: Animation in pairs(animationfolder:GetChildren()) do

			animators[animation.Name] = ToLoad.Humanoid:WaitForChild("Animator",5):LoadAnimation(animation) 

		end


		return animators
	else
		warn("we are cooked, no animation folder under: " .. tostring(ToLoad)) 
		return animators
	end 
end

function AnimationModule:DeleteOldAnimations(animationtable: {[string]: AnimationTrack})
	for name, track: AnimationTrack in pairs(animationtable) do
		track:Stop()
		track:Destroy()
	end
end


return AnimationModule
