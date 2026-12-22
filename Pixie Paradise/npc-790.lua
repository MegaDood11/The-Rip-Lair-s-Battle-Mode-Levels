local npcManager = require("npcManager")
local AI = require("AP/toad_enemy")

local sampleNPC = {}
local npcID = NPC_ID
local deathEffectID = 10

local sampleNPCSettings = {
	id = npcID,

	-- ANIMATION
	--Sprite size
	gfxwidth = 144,
	gfxheight = 96,
	--Hitbox size. Bottom-center-bound to sprite size.
	width = 96,
	height = 64,
	--Sprite offset from hitbox for adjusting hitbox anchor on sprite.
	--gfxoffsetx = 2,
	--gfxoffsety = 0,
	--Frameloop-related
	frames = 27,
	framestyle = 1,
	framespeed = 8, -- number of ticks (in-game frames) between animation frame changes

	foreground = false, -- Set to true to cause built-in rendering to render the NPC to Priority -15 rather than -45

	-- LOGIC
	--Movement speed. Only affects speedX by default.
	speed = 0,
	luahandlesspeed = true, -- If set to true, the speed config can be manually re-implemented
	nowaterphysics = false,
	cliffturn = false, -- Makes the NPC turn on ledges
	staticdirection = true, -- If set to true, built-in logic no longer changes the NPC's direction, and the direction has to be changed manually

	--Collision-related
	npcblock = false, -- The NPC has a solid block for collision handling with other NPCs.
	npcblocktop = false, -- The NPC has a semisolid block for collision handling. Overrides npcblock's side and bottom solidity if both are set.
	playerblock = false, -- The NPC prevents players from passing through.
	playerblocktop = false, -- The player can walk on the NPC.

	nohurt= true, -- Disables the NPC dealing contact damage to the player
	nogravity = true,
	noblockcollision = true,
	notcointransformable = false, -- Prevents turning into coins when beating the level
	nofireball = false,
	noiceball = true,
	noyoshi= true, -- If true, Yoshi, Baby Yoshi and Chain Chomp can eat this NPC

	-- well it's unkillable so ig it doesn't matter
	score = 0, -- Score granted when killed
	--  1 = 10,    2 = 100,    3 = 200,  4 = 400,  5 = 800,
	--  6 = 1000,  7 = 2000,   8 = 4000, 9 = 8000, 10 = 1up,
	-- 11 = 2up,  12 = 3up,  13+ = 5-up, 0 = 0

	--Various interactions
	jumphurt = false, --If true, spiny-like (prevents regular jump bounces)
	spinjumpsafe = false, --If true, prevents player hurt when spinjumping and causes a bounce
	harmlessgrab = false, --Held NPC hurts other NPCs if false
	harmlessthrown = false, --Thrown NPC hurts other NPCs if false
	nowalldeath = true, -- If true, the NPC will not die when released in a wall

	linkshieldable = false,
	noshieldfireeffect = false,

	grabside=false,
	grabtop=false,

	--Identity-related flags. Apply various vanilla AI based on the flag:
	-- iswalker = false,
	--isbot = false,
	--isvegetable = false,
	--isshoe = false,
	--isyoshi = false,
	--isinteractable = false,
	--iscoin = false,
	--isvine = false,
	--iscollectablegoal = false,
	--isflying = false,
	--iswaternpc = false,
	--isshell = false,
	
	-- Various interactions
	-- ishot = true,
	-- iscold = true,
	-- durability = -1, -- Durability for elemental interactions like ishot and iscold. -1 = infinite durability
	-- weight = 2,
	-- isstationary = true, -- gradually slows down the NPC
	-- nogliding = true, -- The NPC ignores gliding blocks (1f0)

	--Emits light if the Darkness feature is active:
	--lightradius = 100,
	--lightbrightness = 1,
	--lightoffsetx = 0,
	--lightoffsety = 0,
	--lightcolor = Color.white,

	--Define custom properties below
	sounds = {
        hurt = Misc.resolveSoundFile("assets/toad_hurt"),
        target_loop = Misc.resolveSoundFile("assets/tongue_aiming"),
        target_locked = Misc.resolveSoundFile("assets/tongue_aiming_done"),
        attack = Misc.resolveSoundFile("assets/shoot_tongue"),
        attack_end = Misc.resolveSoundFile("assets/tongue_return")
    },

	keep_attacking = true, -- If it continues attacking the player even after its first attempt
	give_up_if_target_died = true,

	invincibletime = 20, -- time spent invincible after taking damage
	awarenessradius = 15, -- circular radius, in blocks, where it can detect the player

	-- Time values for each state...
	target_glare_time = 20, -- Time spent recovering after the pain state
	target_aim_time = 50, -- Time spent showing its path when it's about to attack

	pained_time = 10, -- Time spent in the "pained" state after being damaged
	end_attack_time = 15, -- Time spent recoiling after an attack

	attack_signal_time = 60, -- Time spent in the attack state before the tongue comes out
	attack_extend_time = 60,
	attack_retract_time = 30,
}

--[[
function sampleNPC.onTickNPC(v)
	if Defines.levelFreeze then return end
	if (v.isHidden) or v.data.hidden then return end
	if (v.despawnTimer <= 0) then return end
	local config = NPC.config[v.id]
	v.speedY = v.speedY - (config.gravitymult * Defines.npc_grav)
	if v.collidesBlockUp then
    	v.speedY = config.jumpheight
    end
end

function sampleNPC.onInitAPI()
	NPC.registerEvent(sampleNPC, "onTickNPC")
end]]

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
		-- HARM_TYPE_OFFSCREEN,
		HARM_TYPE_SWORD
	}
);

AI.register(npcID)

return sampleNPC