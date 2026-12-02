local FindData = {}

local noise = require(script.Parent.NoiseMaker)


local baseweight = 0.7
local detailweight = 0.2
local roughweight = 0.1

 function FindData:GetLayer(x, z, scale, strength)
	return noise:Get2DValue(x * scale, z * scale) * strength
end

function FindData:GetHeight(worldX, worldZ, basescale, roughscale, detailscale)
	local n =
		FindData:GetLayer(worldX, worldZ, basescale, baseweight) +
		FindData:GetLayer(worldX, worldZ, detailscale, detailweight) +
		FindData:GetLayer(worldX, worldZ, roughscale, roughweight)

	return n
end




function FindData:GetFinalHeight(x, z, p)
	local baseN = FindData:GetHeight(x, z, p.basescale, p.roughscale, p.detailscale)

	--- it flattens the entire map to let the spawn area not be so jaggedy compared to the rest but it still fits with the rest of the map
	local spawnBlend = math.clamp(
		math.sqrt((x - (p.spawnposx or p.startposx))^2 +
			(z - (p.spawnposz or p.startposz))^2)
			/ (p.spawnradius or 100),
		0,
		1
	)

	local n = baseN * spawnBlend

	local h = (n + 1) * 0.5 * p.maxHeight

	if spawnBlend < 1 then
		h = p.spawnheight * (1 - spawnBlend) + h * spawnBlend
	end

	return h
end


function FindData:IsInsideTrenchModel(x: number, z: number, position: Vector3, size: Vector3)
	local halfX = size.X / 2
	local halfZ = size.Z / 2

	if x >= position.X - halfX
		and x <= position.X + halfX
		and z >= position.Z - halfZ
		and z <= position.Z + halfZ then

		return position
	end

	return nil
end


function FindData:PlaceTrenchData(p)
	local spacing = p.trenchspacing or 45

	local length = p.trenchlengthspan or 100
	
	local startX = p.trenchposx - (p.trenchwidth or 20) / 2
	local startZ = p.trenchposz - length / 2

	local count = math.floor(length / spacing)

	local trenchpos = {}

	for i = 0, count do
		local x = startX
		local z = startZ + i * spacing

		local terrainY = FindData:GetFinalHeight(x, z, p) - (p.trenchypadding or 8)
		
		trenchpos[i + 1] = Vector3.new(x, terrainY, z)
	end
	
	return trenchpos
end


function FindData:GetTerrainMaterial(heightPercent, slope, materialmap: {[string]: Enum.Material})
	-- Very steep terrain exposes bedrock regardless of elevation.
	if slope >= 80 then
		return materialmap["Bedrock"]
	elseif slope >= 55 then
		return materialmap["Steep"]
	end

	-- Lowlands
	if heightPercent < 8 then
		if slope < 15 then
			return materialmap["VeryLowLands"]
		else
			return materialmap["LowLands"]
		end
	end

	-- Gentle rolling land
	if heightPercent < 30 then
		return materialmap["RollingLand"]
	end

	-- Hills
	if heightPercent < 60 then
		if slope < 25 then
			return materialmap["Hills"]
		else
			return materialmap["SteepHills"]
		end
	end

	-- Higher hills
	if heightPercent < 85 then
		if slope < 35 then
			return materialmap["BiggerHills"]
		else
			return materialmap["SteepHills"]
		end
	end

	-- Mountain tops
	if slope < 30 then
		return materialmap["Mountain"]
	end

	return Enum.Material.Mud
end

 function FindData:GetSlope(worldX, worldZ, p)
	local stepX = p.xsize
	local stepZ = p.zsize

	local hL = FindData:GetFinalHeight(worldX - stepX, worldZ, p)
	local hR = FindData:GetFinalHeight(worldX + stepX, worldZ, p)
	local hU = FindData:GetFinalHeight(worldX, worldZ - stepZ, p)
	local hD = FindData:GetFinalHeight(worldX, worldZ + stepZ, p)

	local dx = math.abs(hR - hL) / (2 * stepX)
	local dz = math.abs(hD - hU) / (2 * stepZ)

	local slope = math.sqrt(dx * dx + dz * dz)

	return math.clamp(slope * 10, 0, 100)
end



return FindData
