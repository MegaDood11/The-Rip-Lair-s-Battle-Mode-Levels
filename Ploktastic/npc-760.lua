local npcManager = require("npcManager")
local onlinePlayNPC = require("scripts/onlinePlay_npc")

local sampleNPC = {}

local npcID = NPC_ID

local sampleNPCSettings = {
	id = npcID,

	gfxwidth = 32,
	gfxheight = 32,

	width = 32,
	height = 32,
	
	frames = 5,

	npcblock = false,
	npcblocktop = true,
	playerblock = false,
	playerblocktop = true,

	nohurt=true,
	nogravity = true,
	noblockcollision = true,
	notcointransformable = true,
	nofireball = true,
	noiceball = true,
	noyoshi= true,
	
	jumphurt = true,
}

npcManager.setNpcSettings(sampleNPCSettings)

npcManager.registerDefines(npcID, {NPC.UNHITTABLE})

function sampleNPC.onInitAPI()
	npcManager.registerEvent(npcID, sampleNPC, "onTickEndNPC")
end

function triggerDecay(v)
	local data = v.data
	data.frameTimer = data.frameTimer + 1
	if data.frameTimer % 8 == 1 then
		data.frame = data.frame + 1
		if data.frame >= sampleNPCSettings.frames - 1 then
			v:kill(9)
		end
	end
end

function sampleNPC.onTickEndNPC(v)
	if Defines.levelFreeze then return end
	
	local data = v.data
	
	if v.despawnTimer <= 0 then
		data.initialized = false
		return
	end

	if not data.initialized then
		data.initialized = true
		data.frame = 0
		data.frameTimer = 0
	end

	v.animationFrame = data.frame

	if v.heldIndex ~= 0
	or v.isProjectile   
	or v.forcedState > 0
	then
		v.speedX = 0
		v.speedY = 0
		return
	end
	
	for _,n in NPC.iterateIntersecting(v.x, v.y - 1, v.x + v.width, v.y) do
		if not n:mem(0x64, FIELD_BOOL) and n:getWeight() >= 1 and n:mem(0x12A, FIELD_WORD) > 0 and n:mem(0x12C, FIELD_WORD) == 0 and n:mem(0x138, FIELD_WORD) == 0 and (((n.y + n.height <= v.y) and n.y + n.height >= v.y - 2) and
			(NPC.config[n.id].nogravity) or n.collidesBlockBottom) then
			triggerDecay(v)
		end
	end
	
	for _,p in ipairs(Player.get()) do
		if (p.standingNPC ~= nil and p.standingNPC.idx == v.idx) then
			triggerDecay(v)
		end
	end
end

onlinePlayNPC.onlineHandlingConfig[npcID] = {
	getExtraData = function(v)
		local data = v.data
		if not data.initialized then
			return nil
		end

		return {
			frame = data.frame,
			frameTimer = data.frameTimer,
		}
	end,
	setExtraData = function(v, receivedData)
		local data = v.data
		if not data.initialized then
			return nil
		end

		data.frame = receivedData.frame
		data.frameTimer = receivedData.frameTimer
	end,
}

return sampleNPC