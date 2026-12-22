--NPCManager is required for setting basic NPC properties
local npcManager = require("npcManager")
local onlinePlayNPC = require("scripts/onlinePlay_npc")

--Create the library table
local sampleNPC = {}
--NPC_ID is dynamic based on the name of the library file
local npcID = NPC_ID

--Defines NPC config for our NPC. You can remove superfluous definitions.
local sampleNPCSettings = {
	id = npcID,
	gfxwidth = 64,
	gfxheight = 78,
	--Hitbox size. Bottom-center-bound to sprite size.
	width = 64,
	height = 64,
	--Frameloop-related
	frames = 10,
	framestyle = 1,
	framespeed = 8, -- number of ticks (in-game frames) between animation frame changes

	nohurt=true, -- Disables the NPC dealing contact damage to the player
	nogravity = false,
	noblockcollision = false,
	notcointransformable = false, -- Prevents turning into coins when beating the level
	nofireball = false,
	noiceball = true,
	noyoshi= true, -- If true, Yoshi, Baby Yoshi and Chain Chomp can eat this NPC

	--Various interactions
	jumphurt = false, --If true, spiny-like (prevents regular jump bounces)
	spinjumpsafe = false, --If true, prevents player hurt when spinjumping and causes a bounce
	harmlessgrab = false, --Held NPC hurts other NPCs if false
	harmlessthrown = false, --Thrown NPC hurts other NPCs if false
	nowalldeath = false, -- If true, the NPC will not die when released in a wall

	linkshieldable = false,
	noshieldfireeffect = false,

	grabside=false,
	grabtop=false,
}

--Applies NPC settings
npcManager.setNpcSettings(sampleNPCSettings)

--Register the vulnerable harm types for this NPC. The first table defines the harm types the NPC should be affected by, while the second maps an effect to each, if desired.
npcManager.registerHarmTypes(npcID,
	{
		HARM_TYPE_JUMP,
		--HARM_TYPE_FROMBELOW,
		HARM_TYPE_NPC,
		--HARM_TYPE_PROJECTILE_USED,
		--HARM_TYPE_LAVA,
		--HARM_TYPE_HELD,
		HARM_TYPE_TAIL,
		HARM_TYPE_SPINJUMP,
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

--Register events
function sampleNPC.onInitAPI()
	npcManager.registerEvent(npcID, sampleNPC, "onTickEndNPC")
	registerEvent(sampleNPC, "onNPCHarm")
end

local STATE_IDLE = 0
local STATE_HURT = 1
local STATE_DEAD = 2

function sampleNPC.onNPCHarm(eventObj, v, reason, culprit)
	if v.id ~= npcID then return end
	local data = v.data
	eventObj.cancelled = true
	
	if data.state == STATE_IDLE then
		v.friendly = true
		data.timer = 0
		data.hp = data.hp - 1
		if data.hp > 1 then
			SFX.play("Damage.mp3")
			v.speedY = -10
			data.state = STATE_HURT
		else
			SFX.play("Death.mp3")
			data.state = STATE_DEAD
			v.dontMove = false
		end
	end
end

function sampleNPC.onTickEndNPC(v)
	--Don't act during time freeze
	if Defines.levelFreeze then return end
	
	local data = v.data
	
	--If despawned
	if v.despawnTimer <= 0 then
		--Reset our properties, if necessary
		data.initialized = false
		return
	end

	--Initialize
	if not data.initialized then
		--Initialize necessary data.
		data.initialized = true
		data.state = STATE_IDLE
		data.timer = 0
		data.hp = 5
		v.dontMove = true
		v.friendly = false
	end
	
	data.timer = data.timer + 1
	v.speedY = v.speedY + 0.25
	
	if data.state == STATE_IDLE then
		if data.timer <= 68 then
			v.animationFrame = 0 + ((v.direction + 1) * (sampleNPCSettings.frames * 0.5))
		elseif data.timer > 68 and data.timer <= 70 then
			v.animationFrame = 1 + ((v.direction + 1) * (sampleNPCSettings.frames * 0.5))
		elseif data.timer > 70 and data.timer <= 74 then
			v.animationFrame = 2 + ((v.direction + 1) * (sampleNPCSettings.frames * 0.5))
		elseif data.timer > 74 and data.timer <= 116 then
			v.animationFrame = 3 + ((v.direction + 1) * (sampleNPCSettings.frames * 0.5))
		elseif data.timer > 116 and data.timer <= 122 then
			v.animationFrame = 4 + ((v.direction + 1) * (sampleNPCSettings.frames * 0.5))
		else
			v.animationFrame = 5 + ((v.direction + 1) * (sampleNPCSettings.frames * 0.5))
			if data.timer >= 124 then
				data.timer = 0
			end
		end
	elseif data.state == STATE_HURT then
		if not v.collidesBlockBottom then
			v.animationFrame = math.floor(data.timer / 2) % 2 + 6 + ((v.direction + 1) * (sampleNPCSettings.frames * 0.5))
		else
			v.animationFrame = math.floor(data.timer / 2) % 2 + 8 + ((v.direction + 1) * (sampleNPCSettings.frames * 0.5))
		end
		if data.timer >= 48 then
			data.timer = 0
			data.state = STATE_IDLE
			v.friendly = false
		end
	else
		v.animationFrame = math.floor(data.timer / 2) % 2 + 6 + ((v.direction + 1) * (sampleNPCSettings.frames * 0.5))
		v.speedY = -Defines.npc_grav
		if data.timer >= 96 then
			v:kill(9)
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
			timer = data.timer,
			state = data.state,
			hp = data.hp,
		}
	end,
	setExtraData = function(v, receivedData)
		local data = v.data
		if not data.initialized then
			return nil
		end

		data.timer = receivedData.timer
		data.state = receivedData.state
		data.hp = receivedData.hp
	end,
}

--Gotta return the library table!
return sampleNPC