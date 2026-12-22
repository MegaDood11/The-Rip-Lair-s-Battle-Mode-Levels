--NPCManager is required for setting basic NPC properties
local npcManager = require("npcManager")
local onlinePlayNPC = require("scripts/onlinePlay_npc")

--[[
	
	Rolla Koopa (Super Mario Bros. Wonder)
	- Graphics by Squishy Rex + additional frames by FNC2002
	- Programmed by FNC2002 + MegaDood
	- Jump Zone BGO idea by deltom
	- Koopa Shell adapted from Snortoise by MegaDood

	*Free to use, as long as you give credit!

	Behavior:
	- Rolla Koopas are fast-moving Koopa Troopas that skate along surfaces,
	especially sloped surfaces. They will slow down when climbing up slopes
	and speed up a bit when skating downwards on a slope.
	- Rolla Koopas can jump off upwards slopes. They will also jump from
	Rolla Koopa Jump Zone BGOs (packaged in the same folder as this NPC)
	- When jumped on, they turn into a Rolla Koopa Shell, which acts no different
	from the standard Koopa Shell.

	/!\ Potentially janky when combining sizables with slopes! I made a lot of
	work to fix these issues, but some may still remain - it's recommended to use
	invisible semisolids alongside sizables!

]]


--Create the library table
local sampleNPC = {}
--NPC_ID is dynamic based on the name of the library file
local npcID = NPC_ID

--Defines NPC config for our NPC. You can remove superfluous definitions.
local sampleNPCSettings = {
	id = npcID,

	-- ANIMATION
	--Sprite size
	gfxwidth = 52,
	gfxheight = 66,
	--Hitbox size. Bottom-center-bound to sprite size.
	width = 38,
	height = 56,
	--Sprite offset from hitbox for adjusting hitbox anchor on sprite.
	gfxoffsetx = 0,
	gfxoffsety = 0,
	--Frameloop-related
	frames = 14,
	framestyle = 1,
	framespeed = 6, -- number of ticks (in-game frames) between animation frame changes

	foreground = false, -- Set to true to cause built-in rendering to render the NPC to Priority -15 rather than -45

	-- LOGIC
	--Movement speed. Only affects speedX by default.
	speed = 2,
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

	score = 2, -- Score granted when killed
	--  1 = 10,    2 = 100,    3 = 200,  4 = 400,  5 = 800,
	--  6 = 1000,  7 = 2000,   8 = 4000, 9 = 8000, 10 = 1up,
	-- 11 = 2up,  12 = 3up,  13+ = 5-up, 0 = 0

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
local config = npcManager.setNpcSettings(sampleNPCSettings)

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
		--[HARM_TYPE_JUMP]=npcID,
		--[HARM_TYPE_FROMBELOW]=npcID,
		[HARM_TYPE_NPC]=60,
		[HARM_TYPE_PROJECTILE_USED]=60,
		[HARM_TYPE_LAVA]={id=13, xoffset=0.5, xoffsetBack = 0, yoffset=1, yoffsetBack = 1.5},
		[HARM_TYPE_HELD]=60,
		--[HARM_TYPE_TAIL]=npcID,
		[HARM_TYPE_SPINJUMP]=10,
		[HARM_TYPE_OFFSCREEN]=10,
		[HARM_TYPE_SWORD]=10,
	}
);

--Custom local definitions below


--Register events
function sampleNPC.onInitAPI()
	npcManager.registerEvent(npcID, sampleNPC, "onTickEndNPC")
	--npcManager.registerEvent(npcID, sampleNPC, "onTickEndNPC")
	--npcManager.registerEvent(npcID, sampleNPC, "onDrawNPC")
	registerEvent(sampleNPC, "onNPCKill")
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
		data.readyjump = false
		data.currentSpeed = config.speed
		data.collider = Colliders.Box((v.x + (v.width * 0.5)) - 10, v.y + 52, v.width - 24, v.height - 42)
		data.isOnSlope = false
		data.isJump = false
		data.animTimer = 0
		data.animState = 0
		data.landtimer = 1
	end

	data.collider.x = (v.x + (v.width * 0.5)) - 10
	data.collider.y = v.y + 58

	local detectedBlock = Colliders.getColliding{a = data.collider, btype = Colliders.BLOCK, filter = function(other)
		if data.isJump == false then
			if Block.config[other.id].sizable then
				return false
			end
		end
		return true
	end}
	--Depending on the NPC, these checks must be handled differently
	if v.heldIndex ~= 0 --Negative when held by NPCs, positive when held by players
	or v.isProjectile   --Thrown
	or v.forcedState > 0--Various forced states
	then
		-- Handling of those special states. Most NPCs want to not execute their main code when held/coming out of a block/etc.
		-- If that applies to your NPC, simply return here.
		-- return
	end
	
	data.isOnSlope = false
	-- Put main AI below here
	-- Code that makes the NPC friendly and makes it talk. This is a test for verifying that your code runs.
	-- NOTE: If you have no code to put here, comment out the registerEvent line for onTickNPC.
	for _,bl in ipairs(detectedBlock) do
		if ((Block.config[bl.id].floorslope == -1 and v.direction == -1) or (Block.config[bl.id].floorslope == 1 and v.direction == 1)) then
			data.readyjump = false
			data.currentSpeed = math.clamp(data.currentSpeed + 0.05, config.speed, config.speed + 0.7)
			data.isOnSlope = true
			data.animState = 2
			data.animTimer = 0
			data.isJump = false
		elseif ((Block.config[bl.id].floorslope == -1 and v.direction == 1) or (Block.config[bl.id].floorslope == 1 and v.direction == -1)) then
			data.readyjump = true
			data.currentSpeed = math.clamp(data.currentSpeed - 0.05, config.speed - 0.3, config.speed)
			data.isOnSlope = true
			data.animState = 0
			data.isJump = false
		elseif Block.config[bl.id].floorslope == 0 and not data.isOnSlope and not Block.config[bl.id].sizable then
			data.currentSpeed = config.speed
			data.readyjump = false
			data.animState = 0
			data.isJump = false
		end
	end

	-- Jump!
	if (data.readyjump and #detectedBlock == 0) or (data.readyjump and data.isJump) then
		SFX.play(1)
		data.readyjump = false
		data.isJump = true
		v.speedY = -6
		data.currentSpeed = config.speed + 1
		data.animState = 1
		data.animTimer = 0
	end

	-- Pretty janky fix to allow Rolla Koopas to jump then land on sizables and reset their speed properly.
	if (data.animState == 1 and data.landtimer > 0 and v.speedY == 0) or (data.animState == 2 and data.landtimer > 0 and not data.isOnSlope) then
		data.landtimer = data.landtimer - 1
	elseif (data.animState == 1 or data.animState == 2) and data.landtimer == 0 then
		data.landtimer = 1
		data.currentSpeed = config.speed
		data.readyjump = false
		data.animState = 0
		data.isJump = false
	end

	-- Jump if encountering a Jump Zone BGO
	for _,b in BGO.iterateIntersecting(v.x + 32, v.y, v.x + (v.width - 32), v.y + v.height) do
		if (b.id == npcID and v.direction == DIR_RIGHT) or (b.id == npcID + 1 and v.direction == DIR_LEFT) then
			SFX.play(1)
			data.readyjump = false
			data.isJump = true
			v.speedY = -6
			data.currentSpeed = config.speed + 1
			data.animState = 1
			data.animTimer = 0
		end
	end 

	-- Handle regular animations.
	if data.animState == 0 then
		data.animTimer = data.animTimer + 0.15
	elseif data.animState == 1 then -- Jump
		if v.direction == DIR_LEFT then
			v.animationFrame = 14
		else
			v.animationFrame = 30
		end
	elseif data.animState == 2 then -- Slide
		if v.direction == DIR_LEFT then
			v.animationFrame = 15
		else
			v.animationFrame = 31
		end	
	end

	if v.direction == DIR_LEFT and data.animState == 0 then -- Walk Left
		v.animationFrame = (data.animTimer % 14)
	elseif v.direction == DIR_RIGHT and data.animState == 0 then -- Walk Right
		v.animationFrame = (data.animTimer % 14) + 16
	end

	-- Manage speed
	v.speedX = data.currentSpeed * v.direction

	--If grabbed by yoshi then turn it into a shell
	if v:mem(0x138, FIELD_WORD) == 5 then
		v:transform(113)
	end
end

function sampleNPC.onNPCKill(eventObj, v, reason)
	if v.id == npcID and (reason == 1 or reason == 2 or reason == 7) then
		eventObj.cancelled = true
		v:transform(113)
		if reason == 7 then -- Play a different sound when swiping with a tail, for parity to SMBX Koopas
			SFX.play(9)
		else
			SFX.play(2)	
		end
		v.ai4 = 1
		v.dontMove = false
		if reason == 2 or reason == 7 then
			v.speedY = -5
		end
		v.speedX = 0
	end
end

onlinePlayNPC.onlineHandlingConfig[npcID] = {
	getExtraData = function(v)
		local data = v.data
		if not data.initialized then
			return nil
		end

		return {
			readyjump = data.readyjump,
			currentSpeed = data.currentSpeed,
			isOnSlope = data.isOnSlope,
			isJump = data.isJump,
			animTimer = data.animTimer,
			animState = data.animState,
			landtimer = data.landtimer,
		}
	end,
	setExtraData = function(v, receivedData)
		local data = v.data
		if not data.initialized then
			return nil
		end

		data.readyjump = receivedData.readyjump
		data.currentSpeed = receivedData.currentSpeed
		data.isOnSlope = receivedData.isOnSlope
		data.isJump = receivedData.isJump
		data.animTimer = receivedData.animTimer
		data.animState = receivedData.animState
		data.landtimer = receivedData.landtimer
	end,
}

--Gotta return the library table!
return sampleNPC