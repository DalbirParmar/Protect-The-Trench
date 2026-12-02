local UseData = {}

local Terrain = workspace.Terrain

local storedata = require(script.Parent.StoreData)

local TrenchFolder = game.ServerStorage:FindFirstChild("TrenchFolder")
local GeneratedTrenchFolder = game.Workspace.TrenchPiecesGenerated
local segment = TrenchFolder:FindFirstChild("Straight")

function UseData:WriteMap(p)
	local mapdata = storedata:InitializeMapData(p)

	local worldxmap = mapdata.worldx
	local worldzmap = mapdata.worldz

	local depthpos = mapdata.depthpos
	local depthsize = mapdata.depthsize
	local mat = mapdata.mat
	local trenchdata = mapdata.trenchdata

	for i, position in pairs(trenchdata) do
		local clone = segment:Clone()

		clone:PivotTo(
			CFrame.new(trenchdata[i].X, trenchdata[i].Y, trenchdata[i].Z)
		)

		clone.Parent = GeneratedTrenchFolder
	end
	
	for index = 1, #worldxmap do
			
			Terrain:FillBlock(
				CFrame.new(worldxmap[index], depthpos[index], worldzmap[index]),
				Vector3.new(p.xsize, depthsize[index], p.zsize),
				mat[index]
			)
	end
	
	
end




return UseData
