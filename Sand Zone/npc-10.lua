local battleGeneral = require("scripts/battleGeneral")
local battlePlayer = require("scripts/battlePlayer")

local coin = {}
local npcManager = require("npcManager")

local npcID = NPC_ID

local function getRespawnTime()
	local config = NPC.config[npcID]

	local playerCount = battlePlayer.getActivePlayerCount()

	if playerCount > 2 then
		return ((64*15)*math.lerp(1,config.maxPlayersRespawnTimeMultiplier, math.invlerp(2,battleGeneral.maxOnlinePlayers,playerCount))) * 0.75
	else
		return (64*15) * 0.75
	end
end

function coin.onTickNPC(v)
	local data = v.data
	if v.despawnTimer <= 0 then
		if v.spawnId == 0 or v.isHidden then
			return
		end
		
		if v:mem(0x06,FIELD_WORD) > 0 then
			if not data.setRespawnTime then
				v:mem(0x06,FIELD_WORD,getRespawnTime())
				data.setRespawnTime = true
			end
		else
			if (not v:mem(0x126,FIELD_BOOL) or not v:mem(0x128,FIELD_BOOL)) then
				Effect.spawn(10,v.x + v.width*0.5 - 16,v.y + v.height*0.5 - 16)

				v.despawnTimer = Defines.npc_despawntimer
				v:mem(0x124,FIELD_BOOL,true)
				
				v:mem(0x126,FIELD_BOOL,true)
				v:mem(0x128,FIELD_BOOL,true)
			end

			data.setRespawnTime = false
		end
		
		return
	end

	data.setRespawnTime = false
end

function coin.onInitAPI()
	npcManager.registerEvent(npcID, coin, "onTickNPC")
end

return coin