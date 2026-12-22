--NPCManager is required for setting basic NPC properties
local npcManager = require("npcManager")
local onlinePlayNPC = require("scripts/onlinePlay_npc")
local feet = require("blocks/ai/stoodon")

--Create the library table
local sampleNPC = {}
--NPC_ID is dynamic based on the name of the library file
local npcID = NPC_ID

--Defines NPC config for our NPC. You can remove superfluous definitions.
local sampleNPCSettings = {
	id = npcID,
	gfxwidth = 64,
	gfxheight = 56,
	--Hitbox size. Bottom-center-bound to sprite size.
	width = 64,
	height = 56,
	--Sprite offset from hitbox for adjusting hitbox anchor on sprite.
	gfxoffsetx = 0,
	gfxoffsety = 0,
	--Frameloop-related
	frames = 4,
	framestyle = 0,
	framespeed = 8, -- number of ticks (in-game frames) between animation frame changes

	speed = 3,
	luahandlesspeed = true, -- If set to true, the speed config can be manually re-implemented
	nowaterphysics = true,
	
	nohurt=false, -- Disables the NPC dealing contact damage to the player
	nogravity = false,
	noblockcollision = false,
	notcointransformable = false, -- Prevents turning into coins when beating the level
	nofireball = false,
	noiceball = true,
	noyoshi= true, -- If true, Yoshi, Baby Yoshi and Chain Chomp can eat this NPC

	--Various interactions
	jumphurt = true, --If true, spiny-like (prevents regular jump bounces)
	spinjumpsafe = true, --If true, prevents player hurt when spinjumping and causes a bounce
	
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
		--HARM_TYPE_JUMP,
		HARM_TYPE_FROMBELOW,
		HARM_TYPE_NPC,
		HARM_TYPE_PROJECTILE_USED,
		HARM_TYPE_LAVA,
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
		[HARM_TYPE_LAVA]={id=13, xoffset=0.5, xoffsetBack = 0, yoffset=1, yoffsetBack = 1.5},
		--[HARM_TYPE_HELD]=10,
		--[HARM_TYPE_TAIL]=10,
		--[HARM_TYPE_SPINJUMP]=10,
		--[HARM_TYPE_OFFSCREEN]=10,
		--[HARM_TYPE_SWORD]=10,
	}
);

--Code runs when you stand on the block. Move the block and player standing on it in accordance to the extra settings, and set data.stoodOn to true
feet.register(1007, function(v, p)
	if v.isHidden or v:mem(0x5A, FIELD_BOOL) then return end
	if not v.data.parentOrson then return end
	v.data.parentOrson.data.stoodOn = true
	if not v.data.parentOrson.data.stoodOnPlayer then
		v.data.parentOrson.data.stoodOnPlayer = p
	end
end)

--Register events
function sampleNPC.onInitAPI()
	npcManager.registerEvent(npcID, sampleNPC, "onTickEndNPC")
	registerEvent(sampleNPC, "onNPCHarm")
end

local STATE_ATTACK = 0
local STATE_FLY = 1

function sampleNPC.onTickEndNPC(v)
	--Don't act during time freeze
	if Defines.levelFreeze then return end
	
	local data = v.data
	
	--If despawned
	if v.despawnTimer <= 0 then
		--Reset our properties, if necessary
		data.initialized = false
		if data.block and data.block.isValid then data.block:delete() end
		return
	end

	--Initialize
	if not data.initialized then
		--Initialize necessary data.
		data.initialized = true
		data.timer = 0
		data.state = STATE_ATTACK
		data.spawnDir = v.direction
		data.ySpeed = v.data._settings.minheight
		data.fly = false
		data.stoodOn = false
		data.stoodOnPlayer = nil
		data.hitBox = Colliders.Box(v.x, v.y, v.width, 8)
	end

	data.hitBox.x = v.x

	if data.respawn then
		v.forcedState = 8
		v.x = v.spawnX
		v.y = v.spawnY - 2
		v.animationFrame = -1
		v.noblockcollision = false
		for _,p in ipairs(Player.get()) do
			if math.abs(p.x - v.spawnX) <= 800 and math.abs(p.y - v.spawnY) <= 600 then
			return end
		end
		v.despawnTimer = 0
		data.initialized = false
		data.respawn = nil
		v.friendly = false
		v.noblockcollision = false
		return
	end

	--Depending on the NPC, these checks must be handled differently
	if v.heldIndex ~= 0 --Negative when held by NPCs, positive when held by players
	or v.isProjectile   --Thrown
	or v.forcedState > 0--Various forced states
	then
		data.state = STATE_FLY
		if v.isProjectile then
			data.fly = true
			v.isProjectile = false
			v.speedX = 0
			v.friendly = true
			data.noRespawn = true
		end
	end
	
	if data.state == STATE_ATTACK then
		v.animationFrame = math.floor(lunatime.tick() / 8) % 2
		data.timer = data.timer + 1
		v.noblockcollision = false
		if data.timer % 8 == 0 or data.timer % 8 == 4 then
			local n = NPC.spawn(npcID + 1, v.x + v.width * 0.35, v.y - 32, player.section, false)
			n.speedX = 1.5 * data.spawnDir
			n.speedY = -data.ySpeed
			data.spawnDir = -data.spawnDir
		end
		
		if data.timer <= 320 then
			data.ySpeed = math.clamp(data.ySpeed + ((v.data._settings.maxheight - v.data._settings.minheight) / 320), v.data._settings.minheight, v.data._settings.maxheight)
		elseif data.timer >= 544 then
			data.ySpeed = math.clamp(data.ySpeed - ((v.data._settings.maxheight - v.data._settings.minheight) / 32), v.data._settings.minheight, v.data._settings.maxheight)
			if data.timer >= 576 then
				data.timer = 0
			end
		end
			
	else
		v.animationFrame = 2
		if data.block and data.block.isValid then
			local speedX = v.speedX
			local speedY = v.speedY
			
			data.block:translate((v.x + speedX) - data.block.x,(v.y + speedY) - data.block.y)
			data.block.speedX = speedX
			data.block.speedY = speedY
			data.block.isHidden = false
		else
			data.block = Block.spawn(1007,v.x,v.y)
			data.block.width = v.width
			data.block.height = v.height
			data.block.data.parentOrson = v
		end
		
		for _,p in ipairs(Player.get()) do
			if data.stoodOn then
				if not data.fly then
					data.fly = true
				else
					--Player control code
					if data.stoodOnPlayer then
						data.stoodOnPlayer.x = v.x + v.width * 0.25
						if data.stoodOnPlayer.keys.left then
							v.speedX = -sampleNPCSettings.speed
						elseif data.stoodOnPlayer.keys.right then
							v.speedX = sampleNPCSettings.speed
						elseif not data.stoodOnPlayer.keys.left and not data.stoodOnPlayer.keys.right then
							v.speedX = 0
						end
						
						data.hitBox.height = data.stoodOnPlayer.height + 8
						data.hitBox.y = v.y - data.stoodOnPlayer.height
						
						local tbl = Block.SOLID .. Block.PLAYER
						local list = Colliders.getColliding{
						a = data.hitBox,
						b = tbl,
						btype = Colliders.BLOCK,
						filter = function(other)
							if other.isHidden or other:mem(0x5A, FIELD_BOOL) then
								return false
							end
							return true
						end
						}
						for _,b in ipairs(list) do
							data.stoodOnPlayer.y = data.stoodOnPlayer.y + 16
						end
					end
				end
			else
				data.stoodOnPlayer = nil
				v.speedX = 0
			end
		end
		
		if data.stoodOnPlayer then
			if data.stoodOnPlayer.x <= Section(data.stoodOnPlayer.section).boundary.left or data.stoodOnPlayer.x >= Section(data.stoodOnPlayer.section).boundary.right then
			else
				data.stoodOn = false
			end
		else
			data.stoodOn = false
		end
		
		if data.fly then
			data.timer = data.timer + 1
			v.noblockcollision = true
			
			--Fly up
			if data.timer % 4 == 0 then
				Effect.spawn(npcID, v.x + v.width * 0.25, v.y + v.height - 16)
			end
			v.speedY = -2
			if data.timer >= v.data._settings.lifetime - 128 then
				v.animationFrame = math.floor(lunatime.tick() / 2) % 2 + 2
			end
			if data.timer >= v.data._settings.lifetime then
				if data.noRespawn then
					v:kill(9)
				else
					if data.block and data.block.isValid then
						data.block:delete()
						data.block = nil
					end
					data.respawn = true
					v.friendly = false
					v.noblockcollision = false
				end
			end
			
		end
	end
end

function sampleNPCSettings.onPostNPCKill(v, reason)
	if v.id ~= npcID then return end
	if not data.block then return end
	data.block:delete()
end

function sampleNPC.onNPCHarm(eventObj, v, reason, culprit)
	if v.id ~= npcID then return end
	if reason == HARM_TYPE_LAVA or reason == HARM_TYPE_OFFSCREEN then return end
	local data = v.data
	if data.state == STATE_ATTACK and not v.friendly then
		data.state = STATE_FLY
		v.speedY = -8.5
		v.friendly = true
		data.timer = 0
	end
	eventObj.cancelled = true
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
			spawnDir = data.spawnDir,
			ySpeed = data.ySpeed,
			fly = data.fly,
			stoodOn = data.stoodOn,
			noRespawn = data.noRespawn,
			respawn = data.respawn,
		}
	end,
	setExtraData = function(v, receivedData)
		local data = v.data
		if not data.initialized then
			return nil
		end

		data.timer = receivedData.timer
		data.state = receivedData.state
		data.spawnDir = receivedData.spawnDir
		data.ySpeed = receivedData.ySpeed
		data.fly = receivedData.fly
		data.stoodOn = receivedData.stoodOn
		data.noRespawn = receivedData.noRespawn
		data.respawn = receivedData.respawn
	end,
}

--Gotta return the library table!
return sampleNPC