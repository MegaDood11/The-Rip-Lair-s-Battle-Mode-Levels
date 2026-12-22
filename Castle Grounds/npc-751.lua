--NPCManager is required for setting basic NPC properties
local npcManager = require("npcManager")
local npcutils = require("npcs/npcutils")
local easing = require("ext/easing")

local onlinePlayNPC = require("scripts/onlinePlay_npc")

--Create the library table
local sampleNPC = {}
--NPC_ID is dynamic based on the name of the library file
local npcID = NPC_ID

--Defines NPC config for our NPC. You can remove superfluous definitions.
local sampleNPCSettings = {
	id = npcID,
	gfxwidth = 32,
	gfxheight = 84,
	--Hitbox size. Bottom-center-bound to sprite size.
	width = 32,
	height = 84,
	--Frameloop-related
	frames = 1,
	framestyle = 0,
	framespeed = 8, -- number of ticks (in-game frames) between animation frame changes

	--Collision-related
	npcblock = true, -- The NPC has a solid block for collision handling with other NPCs.
	npcblocktop = true, -- The NPC has a semisolid block for collision handling. Overrides npcblock's side and bottom solidity if both are set.
	playerblock = true, -- The NPC prevents players from passing through.
	playerblocktop = true, -- The player can walk on the NPC.

	nohurt=true, -- Disables the NPC dealing contact damage to the player
	nogravity = true,
	noblockcollision = true,
	notcointransformable = false, -- Prevents turning into coins when beating the level
	nofireball = true,
	noiceball = true,
	noyoshi= true, -- If true, Yoshi, Baby Yoshi and Chain Chomp can eat this NPC

	--Various interactions
	jumphurt = true, --If true, spiny-like (prevents regular jump bounces)
}

--Applies NPC settings
npcManager.setNpcSettings(sampleNPCSettings)

local base = Graphics.loadImageResolved("cannon_base.png")
local head = Graphics.loadImageResolved("cannon_end.png")

--Register events
function sampleNPC.onInitAPI()
	npcManager.registerEvent(npcID, sampleNPC, "onTickNPC")
	npcManager.registerEvent(npcID, sampleNPC, "onDrawNPC")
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
		data.shootPos = 0
		data.timer = 0
		data.base = Sprite{texture = base, frames = 1}
		data.head = Sprite{texture = head, frames = 1}
	end

	--Depending on the NPC, these checks must be handled differently
	if v.heldIndex ~= 0 --Negative when held by NPCs, positive when held by players
	or v.isProjectile   --Thrown
	or v.forcedState > 0--Various forced states
	then
		-- Handling of those special states. Most NPCs want to not execute their main code when held/coming out of a block/etc.
		-- If that applies to your NPC, simply return here.
		-- return
	end
	
	if data.passenger then
		if data.npc then
			if data.passenger.isValid then
				data.passenger.animationFrame = -50
				data.passenger.forcedState = 8
				data.passenger.friendly = true
				data.passenger.x = v.x - ((data.passenger.width / 2) - v.width) - (v.width / 2)
				data.passenger.y = v.y - (data.passenger.height * 0.5) - 64
			else
				data.passenger = nil
				onlinePlayNPC.forceKillNPC(v,HARM_TYPE_OFFSCREEN)
			end
		else
			if data.timer < 64 then
				data.passenger:mem(0x140, FIELD_WORD, 24)
				data.passenger.forcedState = FORCEDSTATE_BOSSBASS
				if data.timer == 63 then
					data.passenger.x = v.x - ((data.passenger.width / 2) - v.width) - (v.width / 2)
					data.passenger.y = v.y - (data.passenger.height)
				else
					data.passenger.x = v.x - ((data.passenger.width / 2) - v.width) - (v.width / 2)
					data.passenger.y = v.y
				end
				if data.passenger.data.heldCannonNPCThing > 0 then
					data.passenger.data.heldCannonNPCThingNPC.speedX = 0
					data.passenger.data.heldCannonNPCThingNPC.isProjectile = false
					data.passenger.data.heldCannonNPCThingNPC.animationFrame = -50
					data.passenger.data.heldCannonNPCThingNPC.friendly = true
					data.passenger.data.heldCannonNPCThingNPC.x = data.passenger.x
					data.passenger.data.heldCannonNPCThingNPC.y = data.passenger.y
				end
			end
		end
	end
	
	v.despawnTimer = 180
	data.timer = data.timer + 1
	
	if data.timer <= 48 then
		if data.timer == 2 then SFX.play("sm64_cannon_ready.wav") end
		v.y = easing.outBack(data.timer, v.spawnY, (v.spawnY - (v.height - 12)) - v.spawnY, 48)
	end
	
	if data.timer >= 64 and data.timer <= 70 then
		if data.timer == 64 then
			SFX.play("sm64_bullet_bill_blaster.wav")
			Effect.spawn(249, v.x - 16, v.y - 16)
			
			if data.passenger then
				for _,plr in ipairs(Player.getIntersecting(v.x - 12, v.y - 4, v.x + v.width + 12, v.y + v.height)) do
					if plr.idx ~= data.passenger.idx then
						plr.speedX = 12 * (-math.sign(v.x - plr.x))
					end
				end
				
				for _,n in ipairs(NPC.getIntersecting(v.x - 12, v.y - 4, v.x + v.width + 12, v.y + 16)) do
					if n.id ~= v.id and n.idx ~= data.passenger.idx then
						n.speedX = 4 * (-math.sign(v.x - n.x))
						n.speedY = -7
						n.isProjectile = true
					end
				end
			end
			
			if data.npc then
				if data.passenger then
					data.passenger.speedY = -21.5
					data.passenger.isProjectile = false
					data.passenger.forcedState = 0
					data.passenger.friendly = false
					data.passenger.animationFrame = 0
					data.passenger = nil
				end
			else
				if data.passenger then
					data.passenger.forcedState = 0
					data.passenger:mem(0x154, FIELD_WORD, data.passenger.data.heldCannonNPCThing)
					if data.passenger.data.heldCannonNPCThingNPC then
						data.passenger.data.heldCannonNPCThingNPC.friendly = false
						data.passenger.data.heldCannonNPCThingNPC.animationFrame = 0
					end
				end
			end
			
		end
		data.shootPos = easing.outQuint(data.timer - 64, 0, 12, 6)
	elseif data.timer > 70 and data.timer <= 76 then
		data.shootPos = easing.outQuint(data.timer - 71, 12, -12, 6)
	elseif data.timer >= 88 and data.timer <= 135 then
		v.y = easing.inBack(data.timer - 88, v.spawnY - (v.height - 12), v.spawnY - (v.spawnY - (v.height + 12)), 48)
		if data.timer == 135 then
			onlinePlayNPC.forceKillNPC(v,HARM_TYPE_OFFSCREEN)
			data.passenger = nil
		end
	end
	
	if not data.npc and data.timer >= 64 and data.timer <= 96 then
		if data.passenger then
			data.passenger.speedY = -12
			data.passenger.speedX = 0
			data.passenger.y = data.passenger.y - 8
			if lunatime.tick() % 6 == 0 then
				local e = Effect.spawn(74, data.passenger.x + (data.passenger.width * 0.5), data.passenger.y + data.passenger.height)
				e.speedY = 2
			end
		end
	end
end

function sampleNPC.onDrawNPC(v)
	
	local data = v.data
		
	if not v.isHidden then
		npcutils.hideNPC(v)
	end
	
	if not data.base then return end

	data.base.position = vector.v2(v.x, v.y + 30)
	data.base:draw{sceneCoords = true, frame = 1, priority = -73}
	
	data.head.position = vector.v2(v.x, v.y + (data.shootPos or 0))
	data.head:draw{sceneCoords = true, frame = 1, priority = -74}
end

onlinePlayNPC.onlineHandlingConfig[npcID] = {
	getExtraData = function(v)
		local data = v.data
		if not data.initialized then
			return nil
		end

		return {
			shootPos = data.shootPos,
			npc = data.npc,
			timer = data.timer
		}
	end,
	setExtraData = function(v, receivedData)
		local data = v.data
		if not data.initialized then
			return nil
		end

		data.shootPos = receivedData.shootPos
		data.npc = receivedData.npc
		data.timer = receivedData.timer
	end,
}

--Gotta return the library table!
return sampleNPC