local npcManager = require("npcManager")
local npcutils = require("npcs/npcutils")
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
	frames = 41,
	framestyle = 1,
	framespeed = 8,
	nohurt = true,
	isstationary = true,
	staticdirection = true, 
	nowaterphysics = true,
	flipid = npcID - 1,
}

npcManager.setNpcSettings(goombudSettings)

local effectID = npcID
npcManager.registerHarmTypes(npcID,
	{
		HARM_TYPE_JUMP,
		HARM_TYPE_FROMBELOW,
		HARM_TYPE_NPC,
		HARM_TYPE_PROJECTILE_USED,
		HARM_TYPE_LAVA,
		HARM_TYPE_HELD,
		HARM_TYPE_TAIL,
		-- HARM_TYPE_SPINJUMP,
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
	end,
}

function goombud.onTickEndNPC(v)
	if Defines.levelFreeze then return end
	
	local data = v.data
	local cfg = NPC.config[v.id]
	
	if v.despawnTimer <= 0 then
		data.initialized = false
		return
	end

	if not data.initialized then
		data.initialized = true
		data.timer = 0
	end

	data.timer = data.timer + 1

	if data.timer >= 550 then
		data.timer = 0

		data.state = 0
		data.ogDir = v.direction

		v:transform(cfg.flipid)
	end

	if data.timer == 474 then
	        SFX.create{
		        x = v.centerX,
		        y = v.centerY,
		        sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_whipCrack.wav"),
                        play = true,
                        loops = 1,
		        parent = v,
		        falloffRadius = 512,
			source = SFX.SOURCE_CIRCLE,
		        sourceRadius = 128,
	        }
	end

	if data.timer >= (550 - ((27 * 4) - 1)) then
		v.animationFrame = math.floor((data.timer - 550) / 4) % 27 + 14
	elseif data.timer < (6*2) then
		v.animationFrame = math.floor(data.timer / 6) % 2
	else
		v.animationFrame = math.floor((data.timer + (6*2)) / 6) % 12 + 2
	end

	v.animationFrame = npcutils.getFrameByFramestyle(v, {
		frame = data.frame,
		frames = cfg.frames
	});
end

local transformingHarmTypes = {HARM_TYPE_JUMP, HARM_TYPE_FROMBELOW, HARM_TYPE_TAIL}

function goombud.onNPCHarm(eventToken, v, harmtype, culprit)
	if v.id ~= npcID then return end

	if table.icontains(transformingHarmTypes, harmtype) then
		v.data.timer = 0
		if v.collidesBlockBottom then v.speedY = -4 end
		if culprit then 
			v.direction = -math.sign((culprit.x + (culprit.width / 2)) - (v.x + (v.width / 2)))
			v.speedX = 4.5 * v.direction

			if culprit.__type == "Player" and harmtype == 1 then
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