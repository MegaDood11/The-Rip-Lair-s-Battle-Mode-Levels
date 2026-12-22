--NPCManager is required for setting basic NPC properties
local npcManager = require("npcManager")
local onlinePlayNPC = require("scripts/onlinePlay_npc")

--Create the library table
local sampleNPC = {}
--NPC_ID is dynamic based on the name of the library file
local npcID = NPC_ID

--Register events
function sampleNPC.onInitAPI()
	npcManager.registerEvent(npcID, sampleNPC, "onTickEndNPC")
end

function sampleNPC.onTickEndNPC(v)
	--Don't act during time freeze
	if Defines.levelFreeze then return end
	
	local data = v.data
	
	if lunatime.tick() <= 1 then return end
	
	data.npc = data.npc or NPC.spawn(339, v.x, v.y + 32, player.section, false)
	if not data.npc.isValid then data.npc = NPC.spawn(339, v.x, v.y + 32, player.section, false) end
	
	--If despawned
	if v.despawnTimer <= 0 then
		--Reset our properties, if necessary
		data.initialised = false
		return
	end
	
	if not data.initialised then
		data.initialised = true
		v.friendly = true
	end
	
	if data.npc then
		data.npc.despawnTimer = v.despawnTimer
		data.npc.x = v.x
		data.npc.y = v.y + 58
		data.npc.speedX = v.speedX
		data.npc.speedY = v.speedY
	end
	
end

onlinePlayNPC.onlineHandlingConfig[npcID] = {
	getExtraData = function(v)
		local data = v.data
		if not data.initialized then
			return nil
		end

		return {
			npc = data.npc,
		}
	end,
	setExtraData = function(v, receivedData)
		local data = v.data
		if not data.initialized then
			return nil
		end

		data.npc = receivedData.npc
		
		
	end,
}

--Gotta return the library table!
return sampleNPC