local npcManager = require("npcManager")
local npcutils = require("npcs/npcutils")
local battlePlayer = require("scripts/battlePlayer")
local onlinePlayNPC = require("scripts/onlinePlay_npc")

local goombud = {}
local npcID = NPC_ID

local goombudSettings = {
	id = npcID,
	gfxwidth = 96,
	gfxheight = 96,
	width = 40,
	height = 32,
	gfxoffsetx = 0,
	gfxoffsety = 0,
	frames = 14,
	framestyle = 1,
	framespeed = 8,
	nohurt = true,
	speed = 1,
	luahandlesspeed = true, 
	nowaterphysics = true,
	flipid = npcID + 1
}

npcManager.setNpcSettings(goombudSettings)

local effectID = 755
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
		[HARM_TYPE_JUMP]=effectID,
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

onlinePlayNPC.onlineHandlingConfig[npcID] = {
	getExtraData = function(v)
		local data = v.data
		if not data.initialized then
			return nil
		end

		return {
			timer = data.timer,
			state = data.state,
			hasPlayed = data.hasPlayed,
			shouldStopSpeed = data.shouldStopSpeed,
			ogDir = data.ogDir,
		}
	end,
	setExtraData = function(v, receivedData)
		local data = v.data
		if not data.initialized then
			return nil
		end

		data.timer = receivedData.timer
		data.state = receivedData.state
		data.hasPlayed = receivedData.hasPlayed
		data.shouldStopSpeed = receivedData.shouldStopSpeed
		data.ogDir = receivedData.ogDir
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
		data.hasPlayed = false
		data.shouldStopSpeed = true
		data.ogDir = v.direction
	end

	if v.heldIndex ~= 0 
	or v.isProjectile   
	or v.forcedState > 0
	then
		return
	end
	
	-- Main AI

	for _,p in ipairs(Player.getIntersecting(v.x, v.y + 2, v.right, v.bottom)) do
		if p.forcedState == 0 and p.deathTimer == 0 and battlePlayer.getPlayerIsActive(p) then
			p.speedX = math.sign(p.centerX - v.centerX) * 4.5
			p.speedY = -3
			v.direction = -v.direction

	        	SFX.create{
		        	x = v.centerX,
		        	y = v.centerY,
		        	sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_pippoBump.wav"),
                        	play = true,
                        	loops = 1,
		        	parent = v,
		        	falloffRadius = 512,
				source = SFX.SOURCE_CIRCLE,
		        	sourceRadius = 128,
	        	}
		end
	end

	data.timer = data.timer + 1

	if not v.collidesBlockBottom then
		v.animationFrame = math.floor(data.timer / 6) % 3 + 11
		data.state = NORMAL

		if data.shouldStopSpeed then
			data.shouldStopSpeed = false
			v.speedX = 0
		end
	else
		v.speedX = 1 * v.direction
		data.shouldStopSpeed = true

		if v.direction ~= data.ogDir and data.state == NORMAL and v.speedX ~= 0 then
			data.state = TURN
			data.timer = 0
		end

		if data.state == NORMAL then
			v.animationFrame = math.floor(data.timer / 6) % 6

			if v.animationFrame == 1 or v.animationFrame == 4 then
				if not data.hasPlayed then
					data.hasPlayed = true

					if v.animationFrame == 1 then
	        	 			SFX.create{
		        				x = v.centerX,
		        				y = v.centerY,
		        				sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_pippoStep1.wav"),
                        				play = true,
                        				loops = 1,
		        				parent = v,
		        				falloffRadius = 512,
							source = SFX.SOURCE_CIRCLE,
		        				sourceRadius = 128,
	        				}
					elseif v.animationFrame == 4 then
	        	 			SFX.create{
		        				x = v.centerX,
		        				y = v.centerY,
		        				sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_pippoStep2.wav"),
                        				play = true,
                        				loops = 1,
		        				parent = v,
		        				falloffRadius = 512,
							source = SFX.SOURCE_CIRCLE,
		        				sourceRadius = 128,
	        				}	
					end
				end
			else
				data.hasPlayed = false
			end
		elseif data.state == TURN then
			v.animationFrame = math.floor(data.timer / 4) % 5 + 6

			if data.timer >= 19 then
				data.state = NORMAL
				data.timer = 0
			end
		end
	end

	data.ogDir = v.direction

	v.animationFrame = npcutils.getFrameByFramestyle(v, {
		frame = data.frame,
		frames = config.frames
	});
end

local transformingHarmTypes = {HARM_TYPE_JUMP, HARM_TYPE_FROMBELOW, HARM_TYPE_TAIL}

function goombud.onNPCHarm(eventToken, v, harmtype, culprit)
	if v.id ~= npcID then return end

	if table.icontains(transformingHarmTypes, harmtype) then
		v:transform(NPC.config[v.id].flipid)
		v.data.timer = 0
		if v.collidesBlockBottom then v.speedY = -3 end
		if culprit then 
			v.direction = -math.sign((culprit.x + (culprit.width / 2)) - (v.x + (v.width / 2)))
			v.speedX = 3.5 * v.direction

			if culprit.__type == "Player" then
                                culprit.speedX = math.sign((culprit.x + (culprit.width / 2)) - (v.x + (v.width / 2))) * 2.75
			end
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

return goombud