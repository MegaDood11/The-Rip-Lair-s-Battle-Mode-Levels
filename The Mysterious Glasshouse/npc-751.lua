local npcManager = require("npcManager")
local npcutils = require("npcs/npcutils")
local battlePlayer = require("scripts/battlePlayer")
local onlinePlayNPC = require("scripts/onlinePlay_npc")

local sampleNPC = {}
local npcID = NPC_ID

local sampleNPCSettings = {
	id = npcID,

	gfxwidth = 172,
	gfxheight = 112,
	width = 48,
	height = 48,
	gfxoffsetx = 0,
	gfxoffsety = 32,

	frames = 15,
	framestyle = 0,
	framespeed = 8, 

	luahandlesspeed = true, 
	nowaterphysics = true,

	nohurt = false,
	nogravity = true,
	noblockcollision = true,
	notcointransformable = true, 

	nofireball = false,
	noiceball = true,
	noyoshi= true, 

	jumphurt = true, 
	spinjumpsafe = true, 
	ignorethrownnpcs = true, 

	linkshieldable = false,
	noshieldfireeffect = false,

	isstationary = true,
}

npcManager.setNpcSettings(sampleNPCSettings)
npcManager.registerDefines(npcID, {NPC.UNHITTABLE})

function sampleNPC.onInitAPI()
	npcManager.registerEvent(npcID, sampleNPC, "onTickEndNPC")
end

local HIDE = 0
local EMERGE = 1
local OUT = 2
local RETRACT = 3

local function shouldEmerge(v, data)
	local p = npcutils.getNearestPlayer(v)
		
	if p.forcedState == 0 and p.deathTimer == 0 and battlePlayer.getPlayerIsActive(p) then
                if Colliders.speedCollide(data.range, p) and Misc.canCollideWith(v, p) then
			return true
		end
	end

	return false
end

onlinePlayNPC.onlineHandlingConfig[npcID] = {
	getExtraData = function(v)
		local data = v.data
		if not data.initialized then
			return nil
		end

		return {
			state = data.state,
			timer = data.timer,
			ogFriendly = data.ogFriendly,
			-- range = data.range
		}
	end,
	setExtraData = function(v, receivedData)
		local data = v.data
		if not data.initialized then
			return nil
		end


		data.state = receivedData.state
		data.timer = receivedData.timer
		data.ogFriendly = receivedData.ogFriendly
		-- data.range = receivedData.range
	end,
}

function sampleNPC.onTickEndNPC(v)
	if Defines.levelFreeze then return end
	
	local data = v.data
        local config = NPC.config[v.id]
	
	if v.despawnTimer <= 0 then
		data.initialized = false
		return
	end

	if not data.initialized then
		data.initialized = true
		data.range = Colliders:Circle()
		data.range.radius = 156

		data.state = HIDE
		data.timer = 0
		data.ogFriendly = v.friendly
	end

	data.range.x = v.centerX
	data.range.y = v.centerY

	if v.heldIndex ~= 0 
	or v.isProjectile   
	or v.forcedState > 0
	then
		return
	end
	
	-- Main AI

	if data.state == OUT then
		v.friendly = data.ogFriendly
	else
		if data.ogFriendly then v.friendly = true end

		for _,p in ipairs(Player.getIntersecting(v.x, v.y, v.right, v.bottom)) do
			if p.forcedState == 0 and p.deathTimer == 0 and battlePlayer.getPlayerIsActive(p) then
				local distance = vector(p.centerX - v.centerX, p.centerY - v.centerY)

				p.speedX = math.sign(distance.x) * 5
				p.speedY = math.sign(distance.y) * 5
			end	
		end
	end

	data.timer = data.timer + 1

	if data.state == HIDE then
		v.animationFrame = math.max(math.floor(data.timer / 8) % (5 + 6) - 6, 0)

		if shouldEmerge(v, data) then
			data.state = EMERGE
			data.timer = 0
				
	        	 SFX.create{
		        	x = v.centerX,
		        	y = v.centerY,
		        	sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_slitOut.wav"),
                        	play = true,
                        	loops = 1,
		        	parent = v,
		        	falloffRadius = 1500,
				source = SFX.SOURCE_CIRCLE,
		        	sourceRadius = 256,
	        	}
		end
	elseif data.state == EMERGE then
		v.animationFrame = math.floor(data.timer / 6) % 4 + 5

		if data.timer >= 23 then
			data.state = OUT
			data.timer = 0
		end
	elseif data.state == OUT then
		v.animationFrame = math.floor(data.timer / 4) % 2 + 9

		if not shouldEmerge(v, data) then
			data.state = RETRACT
			data.timer = 0
				
	        	 SFX.create{
		        	x = v.centerX,
		        	y = v.centerY,
		        	sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_slitIn.wav"),
                        	play = true,
                        	loops = 1,
		        	parent = v,
		        	falloffRadius = 1500,
				source = SFX.SOURCE_CIRCLE,
		        	sourceRadius = 256,
	        	}
		end
	elseif data.state == RETRACT then
		v.animationFrame = math.floor(data.timer / 6) % 4 + 11

		if data.timer >= 23 then
			data.state = HIDE
			data.timer = 0
		end
	end
end

return sampleNPC