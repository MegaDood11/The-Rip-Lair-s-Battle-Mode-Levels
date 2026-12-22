local coin = {}
local npcManager = require("npcManager")
local onlineNPC = require("scripts/onlinePlay_npc")
local battleGeneral = require("scripts/battleGeneral")
local battlePlayer = require("scripts/battlePlayer")

local npcID = NPC_ID

local function getRespawnTime()
	local playerCount = battlePlayer.getActivePlayerCount()

	if playerCount <= 2 then
		return ((64*15)*math.lerp(1,battlePlayer.getActivePlayerCount(), math.invlerp(2,battleGeneral.maxOnlinePlayers,playerCount))) * 0.75
	else
		return (64*15) * 0.75
	end
end

function coin.onNPCKill(e, v, r)
	if Defines.levelFreeze then return end
	if v.id ~= npcID then return end
	if v.ai1 > 0 then return end
	local n = NPC.spawn(npcID, v.spawnX, v.spawnY)
	n.friendly = true
	n.data.respawn = getRespawnTime()
	onlineNPC.forceKillNPC(v)
end

function coin.onTickEndNPC(v)
	if Defines.levelFreeze then return end
	if v.ai1 > 0 then return end
	local data = v.data
	if not data.respawn then return end
	data.respawn = data.respawn - 1
	v.x = v.spawnX
	v.y = v.spawnY
	v.speedX = 0
	v.ai1 = 0
	v.ai2 = 1
	v.animationFrame = -1
	v.friendly = true
	for _,p in ipairs(Player.get()) do
		if Colliders.collide(v,p) then return end
		if data.respawn <= 0 then
			Effect.spawn(10, v.x, v.y)
			data.respawn = nil
			v.friendly = false
			break
		end
	end
end

function coin.onInitAPI()
	npcManager.registerEvent(npcID, coin, "onTickEndNPC")
	registerEvent(coin, "onNPCKill")
end

return coin