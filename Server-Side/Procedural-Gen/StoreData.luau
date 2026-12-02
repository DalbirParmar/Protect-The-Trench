local StoreData = {}


local Finddata = require(script.Parent.FindData)

function StoreData:InitializeMapData(p, givenstartx, givenendx)
	local mapdata = {
		worldx = {},
		worldz = {},

		depthpos = {},
		depthsize = {},
		mat = {},
		trenchdata = {},
	}
	
	givenstartx = givenstartx or 0
	givenendx = givenendx or (p.width)

	local index = 1
	
	
	local totalWidth = p.width * p.xsize
	local totalDepth = p.depth * p.zsize

	local originX = p.startposx - totalWidth / 2
	local originZ = p.startposz - totalDepth / 2

	local spawnX = p.spawnposx or p.startposx
	local spawnZ = p.spawnposz or p.startposz
	local spawnRadius = p.spawnradius or 25
	local spawnHeight = p.spawnheight or 10
	
	 mapdata.trenchdata = Finddata:PlaceTrenchData(p)
	
	local trenchdata = mapdata.trenchdata
	
	local worldx = mapdata.worldx
	local worldz = mapdata.worldz
	local depthsize = mapdata.depthsize
	local depthpos = mapdata.depthpos
	local mat = mapdata.mat
	
	
	for x = givenstartx, givenendx do
		for z = 0, p.depth - 1 do
			local worldX = originX + x * p.xsize + p.xsize / 2
			local worldZ = originZ + z * p.zsize + p.zsize / 2
			
			worldx[index] = worldX
			worldz[index] = worldZ
			
			local h = Finddata:GetFinalHeight(worldX, worldZ, p)
			local newmat = Finddata:GetTerrainMaterial(h/p.maxHeight * 100, Finddata:GetSlope(worldX, worldZ, p), p.materialmap) or p.m
			
			mat[index] = newmat

			local shouldSkip = nil
			
			if trenchdata then				
				for _, trenchpos in ipairs(trenchdata) do
					if Finddata:IsInsideTrenchModel(worldX, worldZ, trenchpos, p.trenchsize, h) then
						shouldSkip = trenchpos
						break
					end
				end
			end

			local currenth = h
			local centeredyblock = h / 2
			
			--- since this must assume there is a trench system, i dont think i should check if its just at errain system because thats what this system is currently meant for
			if shouldSkip then
				local trenchFloor = shouldSkip.Y - shouldSkip.Y / 4

				depthsize[index] = trenchFloor
				depthpos[index] = trenchFloor / 2
			else
				depthsize[index] = h
				depthpos[index] = h / 2
			end
			
			index += 1
		end
	end
	
	
	return mapdata
end


return StoreData
