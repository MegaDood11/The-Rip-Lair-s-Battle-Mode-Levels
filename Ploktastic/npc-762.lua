--NPCManager is required for setting basic NPC properties
local npcManager = require("npcManager")
local onlinePlayNPC = require("scripts/onlinePlay_npc")
local npcutils = require("npcs/npcutils")

--Create the library table
local sampleNPC = {}
--NPC_ID is dynamic based on the name of the library file
local npcID = NPC_ID

--Defines NPC config for our NPC. You can remove superfluous definitions.
local sampleNPCSettings = {
	id = npcID,
	gfxwidth = 64,
	gfxheight = 96,
	--Hitbox size. Bottom-center-bound to sprite size.
	width = 56,
	height = 64,
	--Sprite offset from hitbox for adjusting hitbox anchor on sprite.
	gfxoffsetx = 0,
	gfxoffsety = 0,
	--Frameloop-related
	frames = 5,
	framestyle = 1,
	framespeed = 8, -- number of ticks (in-game frames) between animation frame changes

	speed = 1.5,
	luahandlesspeed = true, -- If set to true, the speed config can be manually re-implemented
	nowaterphysics = false,
	cliffturn = false, -- Makes the NPC turn on ledges
	staticdirection = false, -- If set to true, built-in logic no longer changes the NPC's direction, and the direction has to be changed manually

	--Collision-related
	npcblock = false, -- The NPC has a solid block for collision handling with other NPCs.
	npcblocktop = false, -- The NPC has a semisolid block for collision handling. Overrides npcblock's side and bottom solidity if both are set.
	playerblock = false, -- The NPC prevents players from passing through.
	playerblocktop = false, -- The player can walk on the NPC.

	nohurt=false, -- Disables the NPC dealing contact damage to the player
	nogravity = false,
	noblockcollision = false,
	notcointransformable = false, -- Prevents turning into coins when beating the level
	nofireball = false,
	noiceball = false,
	noyoshi= false, -- If true, Yoshi, Baby Yoshi and Chain Chomp can eat this NPC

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
		HARM_TYPE_FROMBELOW,
		HARM_TYPE_NPC,
		HARM_TYPE_PROJECTILE_USED,
		HARM_TYPE_LAVA,
		HARM_TYPE_HELD,
		HARM_TYPE_TAIL,
		HARM_TYPE_SPINJUMP,
		HARM_TYPE_OFFSCREEN,
		HARM_TYPE_SWORD
	}, 
	{
		[HARM_TYPE_JUMP]=10,
		[HARM_TYPE_FROMBELOW]=10,
		[HARM_TYPE_NPC]=10,
		[HARM_TYPE_PROJECTILE_USED]=10,
		[HARM_TYPE_LAVA]={id=13, xoffset=0.5, xoffsetBack = 0, yoffset=1, yoffsetBack = 1.5},
		[HARM_TYPE_HELD]=10,
		[HARM_TYPE_TAIL]=10,
		[HARM_TYPE_SPINJUMP]=10,
		[HARM_TYPE_OFFSCREEN]=10,
		[HARM_TYPE_SWORD]=10,
	}
);

--Register events
function sampleNPC.onInitAPI()
	npcManager.registerEvent(npcID, sampleNPC, "onTickEndNPC")
	registerEvent(sampleNPC, "onPostNPCKill")
end

function sampleNPC.onPostNPCKill(v, reason)
	if v.id ~= npcID then return end
	if killReason == HARM_TYPE_OFFSCREEN then return end
	SFX.play("Gershwin Die.ogg")
	--[[if v.data._basegame.sound then
		v.data._basegame.sound:destroy()
	end]]
end

local values = {7, 11, 17, 21, 25}
local typemap = {}

local randomTrack = {"Gershwin Hop 1.ogg", "Gershwin Hop 2.ogg"}

local function init(v, typ)
	local data = v.data._basegame
	
	local siz = {}
	
	data.sound = SFX.create
	{
		x = v.x + v.width*0.5,
		y = v.y + v.height*0.5,
		sound = Misc.resolveFile(randomTrack[RNG.randomInt(1,2)]),
		parent = v,
		type = typ,
		loops = 1,
		volume = NPC.config[v.id].volume,
		falloffRadius = 384,
		falloffType = SFX.FALLOFF_LINEAR,
		sourceRadius = 32,
		sourceWidth = v.width,
		sourceHeight = v.height,
		sourceVector = vector.v2(64, 0)
	}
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
		data.timer = 0
																					npcutils.faceNearestPlayer(v)
		if not v.data._basegame.sound then
			init(v, typemap[v.id])
		else
			v.data._basegame.sound:play()
		end
	end

	data.timer = data.timer + 1

	--Depending on the NPC, these checks must be handled differently
	if v.heldIndex ~= 0 --Negative when held by NPCs, positive when held by players
	or v.isProjectile   --Thrown
	or v.forcedState > 0--Various forced states
	then
		data.timer = 16
	end
	
	v.speedX = sampleNPCSettings.speed * v.direction
	
	if v.collidesBlockBottom then
		data.timer = 0
		data.currentFrame = 0
		v.speedY = -3
		
		init(v, typemap[v.id])
	else
		
		for _,value in ipairs(values) do
			if data.timer == value then
				data.currentFrame = data.currentFrame + 1
			end
		end
	
		v.animationFrame = math.clamp(data.currentFrame, 0, 4) + ((v.direction + 1) * (sampleNPCSettings.frames * 0.5))
	end
	
	if data.sound ~= nil then
		local cx = v.x + v.width*0.5
		local cy = v.y + v.height*0.5
		local r = data.sound.falloffRadius
		for _,c in ipairs(Camera.get()) do
			if cx + r > c.x and cx - r < c.x + c.width and 
			   cy + r > c.y and cy - r < c.y + c.height then
				if not v:mem(0x124, FIELD_BOOL) then
					v:mem(0x124, FIELD_BOOL, true)
				end
				v:mem(0x12A, FIELD_WORD, 180)
			end
		end
		
		if v.isHidden and data.sound.playing then
			data.sound:stop()
		elseif not v.isHidden and not data.sound.playing  then
			data.sound:play()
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
			currentFrame = data.currentFrame,
		}
	end,
	setExtraData = function(v, receivedData)
		local data = v.data
		if not data.initialized then
			return nil
		end

		data.timer = receivedData.timer
		data.currentFrame = receivedData.currentFrame
	end,
}

--Gotta return the library table!
return sampleNPC