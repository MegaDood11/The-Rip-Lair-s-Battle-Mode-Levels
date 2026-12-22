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

	gfxoffsetx = 0,
	gfxoffsety = 0,

	frames = 3,
	framestyle = 0,
	framespeed = 8,

	foreground = false,

	speed = 1,
	luahandlesspeed = false,
	nowaterphysics = false,
	cliffturn = false,
	staticdirection = false,

	npcblock = true,
	npcblocktop = false,
	playerblock = true,
	playerblocktop = true,

	nohurt=true,
	nogravity = true,
	noblockcollision = true,
	notcointransformable = true,
	nofireball = false,
	noiceball = true,
	noyoshi= true,

	score = 1,

	jumphurt = true,
	spinjumpsafe = false,
	harmlessgrab = false,
	harmlessthrown = false,
	nowalldeath = false,

	linkshieldable = false,
	noshieldfireeffect = false,

	grabside=false,
	grabtop=false,
}

npcManager.setNpcSettings(sampleNPCSettings)

npcManager.registerHarmTypes(npcID,
	{
		--HARM_TYPE_JUMP,
		--HARM_TYPE_FROMBELOW,
		HARM_TYPE_NPC,
		--HARM_TYPE_PROJECTILE_USED,
		--HARM_TYPE_LAVA,
		HARM_TYPE_HELD,
		HARM_TYPE_TAIL,
		--HARM_TYPE_SPINJUMP,
		--HARM_TYPE_OFFSCREEN,
		HARM_TYPE_SWORD
	}, 
	{
		--[HARM_TYPE_JUMP]=10,
		--[HARM_TYPE_FROMBELOW]=10,
		--[HARM_TYPE_NPC]=10,
		--[HARM_TYPE_PROJECTILE_USED]=10,
		--[HARM_TYPE_LAVA]={id=13, xoffset=0.5, xoffsetBack = 0, yoffset=1, yoffsetBack = 1.5},
		--[HARM_TYPE_HELD]=10,
		--[HARM_TYPE_TAIL]=10,
		--[HARM_TYPE_SPINJUMP]=10,
		--[HARM_TYPE_OFFSCREEN]=10,
		--[HARM_TYPE_SWORD]=10,
	}
);



function sampleNPC.onInitAPI()
	npcManager.registerEvent(npcID, sampleNPC, "onTickEndNPC")
	registerEvent(sampleNPC, "onNPCHarm")
end

function sampleNPC.onNPCHarm(eventObj, v, reason, culprit)
	if v.id ~= npcID then return end
	if reason == HARM_TYPE_LAVA or reason == HARM_TYPE_OFFSCREEN then return end
	eventObj.cancelled = true
	local data = v.data
	if data.cooldown <= 0 then
		data.cooldown = 32
		data.currentFrame = data.currentFrame + 1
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
		data.currentFrame = 0
		data.cooldown = 0
		data.hitBox = Colliders.Box(v.x, v.y, v.width + 8, v.height + 8)
	end

	data.hitBox.x = v.x - 4
	data.hitBox.y = v.y - 4

	if v.heldIndex ~= 0
	or v.isProjectile   
	or v.forcedState > 0
	then
		v.speedX = 0
		v.speedY = 0
		return
	end
	
	for _,n in ipairs(NPC.get()) do
		if Colliders.collide(data.hitBox, n) and data.cooldown <= 0 and not v.friendly and v.forcedState == 0 and not v.isHidden and ((NPC.config[n.id].isshell and v.speedX ~= 0) or n.isProjectile) and not NPC.config[n.id].harmlessthrown and not n.isHidden and n.forcedState == 0 and not n.friendly then
			data.cooldown = 32
			data.currentFrame = data.currentFrame + 1
		end
	end
	
	for _,p in ipairs(Player.getIntersecting(v.x + 2, v.y - 32, v.x + v.width - 2, v.y + v.height + 1)) do
		if data.cooldown <= 0 and Colliders.collide(data.hitBox, p) and ((p.y < v.y and p:mem(0x5C, FIELD_BOOL) or (p.y > v.y and not p:isOnGround()))) then
			data.cooldown = 32
			data.currentFrame = data.currentFrame + 1
		end
	end

	v.animationFrame = data.currentFrame
	data.cooldown = data.cooldown - 1
	if data.currentFrame > 2 then
		v:kill(9)
	end
end

onlinePlayNPC.onlineHandlingConfig[npcID] = {
	getExtraData = function(v)
		local data = v.data
		if not data.initialized then
			return nil
		end

		return {
			currentFrame = data.currentFrame,
			cooldown = data.cooldown,
		}
	end,
	setExtraData = function(v, receivedData)
		local data = v.data
		if not data.initialized then
			return nil
		end

		data.currentFrame = receivedData.currentFrame
		data.cooldown = receivedData.cooldown
	end,
}

return sampleNPC