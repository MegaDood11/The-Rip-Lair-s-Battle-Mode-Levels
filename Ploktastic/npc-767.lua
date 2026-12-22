local smwfuzzy = {}

local npcManager = require("npcManager")
local onlinePlayNPC = require("scripts/onlinePlay_npc")

local npcID = NPC_ID

npcManager.registerDefines(npcID, {NPC.HITTABLE})

-- settings
local config = {
	id = npcID, 
	width = 22, 
    height = 22,
    gfxwidth = 22,
    gfxheight = 22,
    frames = 4,
	framespeed = 4,
    nogravity = false,
    spinjumpsafe = true,
    noblockcollision = true,
	jumphurt = true,
    score = 0,
	effect = 765,
	linkshieldable = true,
	noshieldfireeffect = true,
	ignorethrownnpcs = true,
}
npcManager.setNpcSettings(config)

--Register events
function smwfuzzy.onInitAPI()
	npcManager.registerEvent(npcID, smwfuzzy, "onTickNPC")
end

function smwfuzzy.onTickNPC(v)
	--Don't act during time freeze
	if Defines.levelFreeze then return end

	v.speedY = v.speedY + 0.5

	local tbl = Block.SOLID .. Block.PLAYER
	collidingBlocks = Colliders.getColliding {
		a = v,
		b = tbl,
		btype = Colliders.BLOCK
	}

	if #collidingBlocks > 0 then --Not colliding with something
		onlinePlayNPC.forceKillNPC(v,HARM_TYPE_OFFSCREEN)
		Effect.spawn(NPC.config[v.id].effect,v.x - 5,v.y - 5)
	end
end

return smwfuzzy