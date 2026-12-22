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
	gfxwidth = 24,
	gfxheight = 24,
	--Hitbox size. Bottom-center-bound to sprite size.
	width = 24,
	height = 24,
	--Frameloop-related
	frames = 4,
	framestyle = 0,
	framespeed = 4, -- number of ticks (in-game frames) between animation frame changes

	speed = 1,
	luahandlesspeed = true, -- If set to true, the speed config can be manually re-implemented
	nowaterphysics = true,
	
	nohurt=false, -- Disables the NPC dealing contact damage to the player
	nogravity = false,
	noblockcollision = true,
	notcointransformable = false, -- Prevents turning into coins when beating the level
	nofireball = true,
	noiceball = true,
	noyoshi= true, -- If true, Yoshi, Baby Yoshi and Chain Chomp can eat this NPC

	--Various interactions
	jumphurt = true, --If true, spiny-like (prevents regular jump bounces)
	spinjumpsafe = true, --If true, prevents player hurt when spinjumping and causes a bounce
	
	linkshieldable = true,
	noshieldfireeffect = true,
	ignorethrownnpcs = true,
}

--Applies NPC settings
npcManager.setNpcSettings(sampleNPCSettings)

--Register the vulnerable harm types for this NPC. The first table defines the harm types the NPC should be affected by, while the second maps an effect to each, if desired.
npcManager.registerHarmTypes(npcID,
	{
		HARM_TYPE_OFFSCREEN,
	}, 
	{
		[HARM_TYPE_OFFSCREEN]=npcID,
	}
);

--Register events
function sampleNPC.onInitAPI()
	npcManager.registerEvent(npcID, sampleNPC, "onTickNPC")
end

function sampleNPC.onTickNPC(v)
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
	end

	--Depending on the NPC, these checks must be handled differently
	if v.heldIndex ~= 0 --Negative when held by NPCs, positive when held by players
	or v.isProjectile   --Thrown
	or v.forcedState > 0--Various forced states
	then
		return
	end
	
	local tbl = Block.SOLID .. Block.PLAYER
	collidingBlocks = Colliders.getColliding {
		a = v,
		b = tbl,
		btype = Colliders.BLOCK
	}

	if #collidingBlocks > 0 then --Not colliding with something
		onlinePlayNPC.forceKillNPC(v,HARM_TYPE_OFFSCREEN)
	end
end

--Gotta return the library table!
return sampleNPC