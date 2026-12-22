--NPCManager is required for setting basic NPC properties
local npcManager = require("npcManager")

--Create the library table
local sampleNPC = {}
--NPC_ID is dynamic based on the name of the library file
local npcID = NPC_ID

--Register events
function sampleNPC.onInitAPI()
	npcManager.registerEvent(npcID, sampleNPC, "onDrawNPC")
end

npcManager.registerDefines(npcID, {NPC.UNHITTABLE})

local gfx = Graphics.loadImageResolved("platform_railing.png")

function sampleNPC.onDrawNPC(v)
	--Don't act during time freeze
	if Defines.levelFreeze then return end
	
	local data = v.data
	
	--If despawned
	if v.despawnTimer <= 0 then
		--Reset our properties, if necessary
		return
	end

	local data = v.data
	
	data.img = data.img or Sprite{texture = gfx, frames = 1}

	data.img.position = vector(v.x, v.y - 32)
	
	data.img:draw{sceneCoords = true, frame = 1, priority = -20}
end

--Gotta return the library table!
return sampleNPC