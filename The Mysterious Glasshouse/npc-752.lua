local npcManager = require("npcManager")
local battlePlayer = require("scripts/battlePlayer")
local onlinePlayNPC = require("scripts/onlinePlay_npc")

local sampleNPC = {}
local npcID = NPC_ID

local sampleNPCSettings = {
	id = npcID,

	gfxwidth = 112,
	gfxheight = 96,
	width = 64,
	height = 48,
	gfxoffsetx = 0,
	gfxoffsety = 16,

	frames = 12,
	framestyle = 0,
	framespeed = 8, 

	luahandlesspeed = true, 
	nowaterphysics = true,

	nohurt = true,
	nogravity = true,
	noblockcollision = true,
	notcointransformable = true, 

	nofireball = false,
	noiceball = false,
	noyoshi= true, 

	score = 2, 

	jumphurt = true, 
	spinjumpsafe = false, 

	isstationary = true,
}

npcManager.setNpcSettings(sampleNPCSettings)

local deathEffectID = (754)

npcManager.registerHarmTypes(npcID,
	{
		-- HARM_TYPE_JUMP,
		HARM_TYPE_FROMBELOW,
		HARM_TYPE_NPC,
		HARM_TYPE_PROJECTILE_USED,
		HARM_TYPE_LAVA,
		HARM_TYPE_HELD,
		HARM_TYPE_TAIL,
		-- HARM_TYPE_SPINJUMP,
		HARM_TYPE_OFFSCREEN,
		HARM_TYPE_SWORD
	},
	{
		[HARM_TYPE_JUMP]            = {id=deathEffectID, speedX=0, speedY=0},
		[HARM_TYPE_FROMBELOW]       = deathEffectID,
		[HARM_TYPE_NPC]             = deathEffectID,
		[HARM_TYPE_PROJECTILE_USED] = deathEffectID,
		[HARM_TYPE_HELD]            = deathEffectID,
		[HARM_TYPE_TAIL]            = deathEffectID,
		[HARM_TYPE_LAVA]            = {id=13, xoffset=0.5, xoffsetBack = 0, yoffset=1, yoffsetBack = 1.5},
		[HARM_TYPE_SPINJUMP]        = 10,
	}
);

function sampleNPC.onInitAPI()
	npcManager.registerEvent(npcID, sampleNPC, "onTickEndNPC")
end

local IDLE = 0
local BLINK = 1

onlinePlayNPC.onlineHandlingConfig[npcID] = {
	getExtraData = function(v)
		local data = v.data
		if not data.initialized then
			return nil
		end

		return {
			timer = data.timer,
			state = data.state,
		}
	end,
	setExtraData = function(v, receivedData)
		local data = v.data
		if not data.initialized then
			return nil
		end

		data.timer = receivedData.timer
		data.state = receivedData.state
	end,
}

function sampleNPC.onTickEndNPC(v)
	if Defines.levelFreeze then return end
	
	local data = v.data
	
	if v.despawnTimer <= 0 then
		data.initialized = false
		return
	end

	if not data.initialized then
		data.initialized = true
		data.timer = 0
		data.state = IDLE
	end

	if v.heldIndex ~= 0 
	or v.isProjectile   
	or v.forcedState > 0
	then
		return
	end
	
	-- Main AI

	data.timer = data.timer + 1

	if data.state == IDLE then
		v.animationFrame = math.floor(data.timer / 2) % 2
		if data.timer % RNG.randomInt(1, 200) == 0 then
			data.timer = 0
			data.state = BLINK
		end
	elseif data.state == BLINK then
		v.animationFrame = math.floor(data.timer / 2) % 10 + 2
		if data.timer >= 19 then
			data.timer = 0
			data.state = IDLE
		end
	end

	for k,p in ipairs(Player.getIntersecting(v.x, v.y, v.right, v.bottom)) do
		if p.forcedState == FORCEDSTATE_NONE and p.deathTimer == 0 and battlePlayer.getPlayerIsActive(p) and p.speedY >= 0 then
			onlinePlayNPC.forceKillNPC(v, 1)

			if p.jumpKeyPressing then
				p.speedY = -13.5
			else
				p.speedY = -8
			end
		end
	end
end

return sampleNPC