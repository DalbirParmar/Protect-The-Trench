export type TerrainParams = {
	width: number,
	depth: number,
	maxHeight: number,
	xsize: number,
	zsize: number,

	startposx: number,
	startposz: number,
	material: Enum.Material,
	materialmap: {[string]: Enum.Material},
	roughscale: number,
	basescale: number,
	detailscale: number,

	spawnposx: number?,
	spawnposz: number?,
	spawnradius: number?,
	spawnheight: number?,

	trenchposx: number?,
	trenchposz: number?,
	trenchwidth: number?,
	trenchlengthspan: number?,
	trenchspacing:number?,
	trenchypadding: number?,
	trenchenabled: boolean?
	
}

local TerrainMaker = {}

local Terrain = workspace.Terrain
local noise = require(script.Parent.NoiseMaker)

local TrenchFolder = game.ServerStorage:FindFirstChild("TrenchFolder")
local GeneratedTrenchFolder = game.Workspace.TrenchPiecesGenerated

local baseweight = 0.7
local detailweight = 0.2
local roughweight = 0.1


local function GetLayer(x, z, scale, strength)
	return noise:Get2DValue(x * scale, z * scale) * strength
end

local function GetHeight(worldX, worldZ, basescale, roughscale, detailscale)
	local n =
		GetLayer(worldX, worldZ, basescale, baseweight) +
		GetLayer(worldX, worldZ, detailscale, detailweight) +
		GetLayer(worldX, worldZ, roughscale, roughweight)

	return n
end




local function GetFinalHeight(x, z, p)
	local baseN = GetHeight(x, z, p.basescale, p.roughscale, p.detailscale)

	--- it flattens the entire map to let the spawn area not be so jaggedy compared to the rest but it still fits with the rest of the map
	local spawnBlend = math.clamp(
		math.sqrt((x - (p.spawnposx or p.startposx))^2 +
			(z - (p.spawnposz or p.startposz))^2)
			/ (p.spawnradius or 25),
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

local function IsInsideTrenchModel(x, z, model, h): Model?
	local cf, size = model:GetBoundingBox()

	local minX = cf.Position.X - size.X / 2
	local maxX = cf.Position.X + size.X / 2

	local minZ = cf.Position.Z - size.Z / 2
	local maxZ = cf.Position.Z + size.Z / 2
	
	local minY = cf.Position.Y - size.Y / 2
	local maxY = cf.Position.Y + size.Y / 2
	
	if (x >= minX and x <= maxX) and (z >= minZ and z <= maxZ) and (h >= minY and h <= maxY) then
		return model
			else
		return nil
	end
end

local function ShouldSkipTerrain(x, z, h): Model?
	if not TrenchFolder then return false end

	for _, model in ipairs(GeneratedTrenchFolder:GetChildren()) do
		if model:IsA("Model") then
			if IsInsideTrenchModel(x, z, model, h) then
				return model
			end
		end
	end

	return false
end

local function PlaceTrenchSegments(p, originX, originZ, stepSize)
	if not TrenchFolder then return end

	local segment = TrenchFolder:FindFirstChild("Straight")
	if not segment then return end

	local spacing = p.trenchspacing or 45

	local length = p.trenchlengthspan or 100


	print("LENGTH: " .. tostring(length))
	print("SPACING: " .. tostring(spacing))
	
	local startX = p.trenchposx - (p.trenchwidth or 20) / 2
	local startZ = p.trenchposz - length / 2

	local count = math.floor(length / spacing)

	for i = 0, count do
		local x = startX
		local z = startZ + i * spacing

		local terrainY = GetFinalHeight(x, z, p) - (p.trenchypadding or 8)
				
		local clone = segment:Clone()

		clone:PivotTo(
			CFrame.new(x, terrainY + 2, z)
		)

		clone.Parent = GeneratedTrenchFolder
	end
end

local function DistributeSomeDecoration()
	
end

local function GetTerrainMaterial(heightPercent, slope, materialmap: {[string]: Enum.Material})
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

local function GetSlope(worldX, worldZ, p)
	local stepX = p.xsize
	local stepZ = p.zsize

	local hL = GetFinalHeight(worldX - stepX, worldZ, p)
	local hR = GetFinalHeight(worldX + stepX, worldZ, p)
	local hU = GetFinalHeight(worldX, worldZ - stepZ, p)
	local hD = GetFinalHeight(worldX, worldZ + stepZ, p)

	local dx = math.abs(hR - hL) / (2 * stepX)
	local dz = math.abs(hD - hU) / (2 * stepZ)

	local slope = math.sqrt(dx * dx + dz * dz)

	return math.clamp(slope * 10, 0, 100)
end

function TerrainMaker:MakeTerrain(p)

	local totalWidth = p.width * p.xsize
	local totalDepth = p.depth * p.zsize

	local originX = p.startposx - totalWidth / 2
	local originZ = p.startposz - totalDepth / 2

	local spawnX = p.spawnposx or p.startposx
	local spawnZ = p.spawnposz or p.startposz
	local spawnRadius = p.spawnradius or 25
	local spawnHeight = p.spawnheight or 10

	if p.trenchenabled then
		PlaceTrenchSegments(p, originX, originZ, p.xsize)
	end
	
	for x = 0, p.width - 1 do
		for z = 0, p.depth - 1 do

			
			local worldX = originX + x * p.xsize + p.xsize / 2
			local worldZ = originZ + z * p.zsize + p.zsize / 2
			local h = GetFinalHeight(worldX, worldZ, p)
			
			local shouldSkip = ShouldSkipTerrain(worldX, worldZ, h) :: Model?

			local mat = GetTerrainMaterial(h/p.maxHeight * 100, GetSlope(worldX, worldZ, p), p.materialmap) or p.m

			
			local currenth = h
			
			
			local centeredyblock = h / 2
			if shouldSkip and p.trenchenabled then
				---- h/2 is to center the block (y dimension)
				local adjustedyblocksize  = (h - shouldSkip:getExtentsSize().Y - (currenth - shouldSkip.WorldPivot.Position.Y - (shouldSkip:GetExtentsSize().Y / 2) )) 
				local adjustedyblockpos = (shouldSkip.WorldPivot.Position.Y - shouldSkip:getExtentsSize().Y / 2) / 2
				
				
				Terrain:FillBlock(
					CFrame.new(worldX, adjustedyblockpos, worldZ),
					Vector3.new(p.xsize, adjustedyblocksize, p.zsize),
					mat
				)
				continue
			end


			Terrain:FillBlock(
				CFrame.new(worldX, centeredyblock, worldZ),
				Vector3.new(p.xsize, h, p.zsize),
				mat
			)
		end
	end

end

function TerrainMaker:DeleteTerrain(p)
	local totalWidth = p.width * p.xsize
	local totalDepth = p.depth * p.zsize

	Terrain:FillBlock(
		CFrame.new(p.startposx, p.maxHeight / 2, p.startposz),
		Vector3.new(totalWidth, p.maxHeight, totalDepth),
		Enum.Material.Air
	)
end
return TerrainMaker