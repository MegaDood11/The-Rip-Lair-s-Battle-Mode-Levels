local npcManager = require("npcManager")
local npcutils = require("npcs/npcutils")
local battlePlayer = require("scripts/battlePlayer")
local onlinePlayNPC = require("scripts/onlinePlay_npc")

local goombud = {}
local npcID = NPC_ID

local goombudSettings = {
	id = npcID,
	gfxwidth = 240,
	gfxheight = 160,
	width = 96,
	height = 48,
	gfxoffsetx = 0,
	gfxoffsety = 32,
	frames = 37,
	framestyle = 1,
	framespeed = 8,
	noiceball = true,
	noyoshi= true, 
	speed = 1,
	luahandlesspeed = true, 
	nowaterphysics = true,
	flipid = npcID + 1
}

npcManager.setNpcSettings(goombudSettings)

local effectID = npcID+ 1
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
		HARM_TYPE_VANISH,
		HARM_TYPE_SWORD
	}, 
	{
		[HARM_TYPE_FROMBELOW]=effectID,
		[HARM_TYPE_NPC]=effectID,
		[HARM_TYPE_PROJECTILE_USED]=effectID,
		[HARM_TYPE_LAVA]={id=13, xoffset=0.5, xoffsetBack = 0, yoffset=1, yoffsetBack = 1.5},
		[HARM_TYPE_HELD]=effectID,
		[HARM_TYPE_TAIL]=effectID
	}
)

function goombud.onInitAPI()
	npcManager.registerEvent(npcID, goombud, "onTickEndNPC")
	registerEvent(goombud, "onNPCHarm")
end

local NORMAL = 0
local TURN = 1
local PREJUMP = 2
local JUMPSTART = 3
local FALLING = 4
local FALLTURN = 5
local LANDED = 6

onlinePlayNPC.onlineHandlingConfig[npcID] = {
	getExtraData = function(v)
		local data = v.data
		if not data.initialized then
			return nil
		end

		return {
			timer = data.timer,
			state = data.state,
			ogDir = data.ogDir,
			-- range = data.range
		}
	end,
	setExtraData = function(v, receivedData)
		local data = v.data
		if not data.initialized then
			return nil
		end

		data.timer = receivedData.timer
		data.state = receivedData.state
		data.ogDir = receivedData.ogDir
		-- data.range = receivedData.range
	end,
}

function goombud.onTickEndNPC(v)
	if Defines.levelFreeze then return end
	
	local data = v.data
        local config = NPC.config[v.id]
	
	if v.despawnTimer <= 0 then
		data.initialized = false
		return
	end

	if not data.initialized then
		data.initialized = true

		data.state = NORMAL
		data.timer = 0
		data.ogDir = v.direction

		data.range = Colliders:Circle()
		data.range.radius = 256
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

	data.timer = data.timer + 1

	if v.collidesBlockBottom then
                if v.speedX > 0 then
                        v.speedX = math.max(0, v.speedX - 0.075)
                elseif v.speedX < 0 then
                        v.speedX = math.min(0, v.speedX + 0.075)
                else
                        v.speedX = 0
                end
	end

	if data.ogDir ~= v.direction then
		if data.state == NORMAL then
			data.timer = 0
			data.state = TURN
		elseif data.state == JUMPSTART or data.state == FALLING then
			data.timer = 0
			data.state = FALLTURN
		end
	end

	data.ogDir = v.direction

	if data.state == NORMAL then
		v.animationFrame = math.max(math.floor(data.timer / 6) % (4 + 8) - 8, 0)

		if data.timer % 40 == 0 then
			local p = npcutils.getNearestPlayer(v)
		
			if p.forcedState == 0 and p.deathTimer == 0 and battlePlayer.getPlayerIsActive(p) then
                		if Colliders.speedCollide(data.range, p) and Misc.canCollideWith(v, p) then
					data.timer = 0
					data.state = PREJUMP
				end
			end
		end
	elseif data.state == TURN then
		v.animationFrame = math.floor(data.timer / 5) % 7 + 4
		if data.timer >= 34 then
			data.timer = 0
			data.state = NORMAL
		end
	elseif data.state == PREJUMP then
		v.animationFrame = math.floor(data.timer / 7) % 4 + 11

		if data.timer >= 27 then
			data.state = JUMPSTART
			data.timer = 0

			v.speedX = 3*v.direction
			v.speedY = -6.7

	        	SFX.create{
		        	x = v.centerX,
		        	y = v.centerY,
		       		sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_frog_bounce.wav"),
                        	play = true,
                        	loops = 1,
		        	parent = v,
		        	falloffRadius = 512,
				source = SFX.SOURCE_CIRCLE,
		        	sourceRadius = 128,
	        	}
		end
	elseif data.state == JUMPSTART then
		v.animationFrame = math.floor(data.timer / 4) % 6 + 15

		if data.timer >= 23 then
			data.state = FALLING
			data.timer = 0
		end
	elseif data.state == FALLING then
		v.animationFrame = math.floor(data.timer / 6) % 3 + 21
	elseif data.state == FALLTURN then
		v.animationFrame = math.floor(data.timer / 4) % 3 + 24
		if data.timer >= 11 then
			data.timer = 0
			data.state = FALLING
		end
	elseif data.state == LANDED then
		v.animationFrame = math.floor(data.timer / 5) % 10 + 27

		if data.timer >= 49 then
			data.state = NORMAL
			data.timer = 0

			npcutils.faceNearestPlayer(v)
		end
	end

	if data.state == FALLING or data.state == FALLTURN then
		if v.speedY >= 0 and v.collidesBlockBottom then
			data.state = LANDED
			data.timer = 0
			v.speedX = 0

	        	SFX.create{
		        	x = v.centerX,
		        	y = v.centerY,
		       		sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_frog_chomp.wav"),
                        	play = true,
                        	loops = 1,
		        	parent = v,
		        	falloffRadius = 512,
				source = SFX.SOURCE_CIRCLE,
		        	sourceRadius = 128,
	        	}
	        	SFX.create{
		        	x = v.centerX,
		        	y = v.centerY,
		       		sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_frog_land.wav"),
                        	play = true,
                        	loops = 1,
		        	parent = v,
		        	falloffRadius = 512,
				source = SFX.SOURCE_CIRCLE,
		        	sourceRadius = 128,
	        	}
		end
	end

	v.animationFrame = npcutils.getFrameByFramestyle(v, {
		frame = data.frame,
		frames = config.frames,
		direction = data.ogDir
	});
end

local transformingHarmTypes = {HARM_TYPE_JUMP, HARM_TYPE_FROMBELOW, HARM_TYPE_SPINJUMP, HARM_TYPE_TAIL}

function goombud.onNPCHarm(eventToken, v, harmtype, culprit)
	if v.id ~= npcID then return end

	if table.icontains(transformingHarmTypes, harmtype) then
		if culprit and culprit.__type == "Player" then
                        culprit.speedX = math.sign((culprit.x + (culprit.width / 2)) - (v.x + (v.width / 2))) * 2.75
		end

		if v.data.state and table.contains({3, 4, 5}, v.data.state) and harmtype == 1 then
			eventToken.cancelled = true
			if culprit and culprit.__type == "Player" then
                        	culprit:harm()
			end
	        	SFX.create{
		       		x = v.centerX,
		        	y = v.centerY,
		        	sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_smack.wav"),
                        	play = true,
                        	loops = 1,
		        	parent = v,
		        	falloffRadius = 512,
				source = SFX.SOURCE_CIRCLE,
		        	sourceRadius = 128,
	        	}
		else
			v:transform(NPC.config[v.id].flipid)
			v.data.timer = 0
			if v.collidesBlockBottom then v.speedY = -4 end
			if culprit then 
				v.direction = -math.sign((culprit.x + (culprit.width / 2)) - (v.x + (v.width / 2)))
				v.speedX = 4.5 * v.direction
			end

			eventToken.cancelled = true
	        	SFX.create{
		       		x = v.centerX,
		        	y = v.centerY,
		        	sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_bounce.wav"),
                        	play = true,
                        	loops = 1,
		        	parent = v,
		        	falloffRadius = 512,
				source = SFX.SOURCE_CIRCLE,
		        	sourceRadius = 128,
	        	}
		end
	end
end

return goombud