local npcManager = require("npcManager")
local npcutils = require("npcs/npcutils")
local battlePlayer = require("scripts/battlePlayer")
local onlinePlayNPC = require("scripts/onlinePlay_npc")

local goombud = {}
local npcID = NPC_ID

local goombudSettings = {
	id = npcID,
	gfxwidth = 136,
	gfxheight = 114,
	width = 48,
	height = 48,
	gfxoffsetx = 0,
	gfxoffsety = 10,
	frames = 54,
	framestyle = 1,
	framespeed = 8,
	noiceball = false,
	noyoshi= true, 
	speed = 1,
	luahandlesspeed = true, 
	nowaterphysics = true,
	flipid = npcID + 1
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

local WALK = 0
local CHARGE = 1
local RUN = 2
local SQUISHED = 3

local NORMAL = 0
local TURN = 1

local function knockOut(v, dir)
	v:transform(NPC.config[v.id].flipid)
	v.data.timer = 0
	v.speedY = -3.5
	v.direction = dir
	v.speedX = 3 * v.direction
end

-- cliff turning code by MDA
local function solidFilter(v,solid)
    local solidType = type(solid)

    if solidType == "Block" then
        local solidConfig = Block.config[solid.id]

        if solid.isHidden or solid:mem(0x5A,FIELD_BOOL) then
            return false
        end

        if solidConfig.passthrough then
            return false
        end

        -- NPC filter
        if solidConfig.npcfilter < 0 or solidConfig.npcfilter == v.id then
            return false
        end

        return true
    elseif solidType == "NPC" then
        local solidConfig = NPC.config[solid.id]

        if solid.despawnTimer <= 0 or solid.isGenerator or solid.friendly or solid:mem(0x12C,FIELD_WORD) > 0 then
            return
        end

        if solidConfig.npcblock or solidConfig.playerblocktop then -- why do NPC's also use playerblocktop
            return true
        end

        return false
    end
end

local function shouldCliffturn(v,data,config)
    -- Making good cliffturning is surprisingly difficult
    if not v.collidesBlockBottom then
        return false
    end

    local width = v.width * 0.8
    local height = 24

    local x
    local y = v.y + v.height + 2

    if v.direction == DIR_LEFT then
        x = v.x + v.width*0.75 - width
    else
        x = v.x + v.width*0.25
    end


    --Colliders.Box(x,y,width,height):Draw(Color.purple.. 0.5)


    for _,block in Block.iterateIntersecting(x,y,x + width,y + height + 128) do
        if solidFilter(v,block) then
            local extraHeight = 0
            if Block.SLOPE_LR_FLOOR_MAP[block.id] or Block.SLOPE_RL_FLOOR_MAP[block.id] then
                extraHeight = (block.height / block.width) * 16
            end

            if (y + height + extraHeight) > block.y then
                --Colliders.getHitbox(block):Draw()
                return false
            end
        end
    end

    for _,npc in NPC.iterateIntersecting(x,y,x + width,y + height) do
        if solidFilter(v,npc) then
            return false
        end
    end

    return true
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
			substate = data.substate,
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
		data.substate = receivedData.substate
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

		data.state = WALK
		data.substate = NORMAL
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

	data.timer = data.timer + 1

	if data.state == WALK then
		if not v.collidesBlockBottom then
			v.animationFrame = math.floor(data.timer / 5) % 3 + 14
			data.substate = NORMAL

			if data.shouldStopSpeed then
				data.shouldStopSpeed = false
				v.speedX = 0
			end
		else
			v.speedX = 1 * v.direction
			if shouldCliffturn(v,data,config) then 
				v.direction = -v.direction
				data.substate = TURN
				data.timer = 0
			end
			data.shouldStopSpeed = true

			if v.direction ~= data.ogDir and data.substate == NORMAL and v.speedX ~= 0 then
				data.substate = TURN
				data.timer = 0
			end

			if data.substate == NORMAL then
				v.animationFrame = math.floor(data.timer / 6) % 10

				if v.animationFrame == 4 or v.animationFrame == 9 then
					if not data.hasPlayed then
						data.hasPlayed = true

						if v.animationFrame == 4 then
	        					SFX.create{
		        					x = v.centerX,
		        					y = v.centerY,
		        					sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_ballbuster_step1.wav"),
                        					play = true,
                        					loops = 1,
		        					parent = v,
		        					falloffRadius = 782,
								source = SFX.SOURCE_CIRCLE,
		        					sourceRadius = 156,
	        					}
						elseif v.animationFrame == 9 then
	        					SFX.create{
		        					x = v.centerX,
		        					y = v.centerY,
		        					sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_ballbuster_step2.wav"),
                        					play = true,
                        					loops = 1,
		        					parent = v,
		        					falloffRadius = 782,
								source = SFX.SOURCE_CIRCLE,
		        					sourceRadius = 156,
	        					}
						end
					end
				else
					data.hasPlayed = false
				end

				local hitboxPunch = {
      					[-1] = {v.centreX - 160, v.centreX},
                			[1] = {v.centreX, v.centreX + 160},
        			}


        			for k,p in ipairs(Player.getIntersecting((hitboxPunch[v.direction][1]), v.y, (hitboxPunch[v.direction][2]), v.bottom)) do
					if p.forcedState == FORCEDSTATE_NONE and p.deathTimer == 0 and battlePlayer.getPlayerIsActive(p) then
						data.timer = 0
						data.state = CHARGE

	        				SFX.create{
		        				x = v.centerX,
		        				y = v.centerY,
		        				sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_ballbuster_getReady.wav"),
                        				play = true,
                        				loops = 1,
		        				parent = v,
		        				falloffRadius = 782,
							source = SFX.SOURCE_CIRCLE,
		        				sourceRadius = 156,
	        				}
					end
				end
			elseif data.substate == TURN then
				v.animationFrame = math.floor(data.timer / 6) % 4 + 10

				if data.timer >= 23 then
					data.substate = NORMAL
					data.timer = 0
				end
			end
		end
	elseif data.state == CHARGE then
		v.animationFrame = math.floor(data.timer / 4) % 14 + 17
		v.speedX = 0

		if data.timer >= 55 then
			data.timer = 0
			data.state = RUN

	        	SFX.create{
		        	x = v.centerX,
		        	y = v.centerY,
		        	sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_ballbuster_takeOff.wav"),
                        	play = true,
                        	loops = 1,
		        	parent = v,
		        	falloffRadius = 782,
				source = SFX.SOURCE_CIRCLE,
		        	sourceRadius = 156,
	        	}
		end
	elseif data.state == RUN then
		v.speedX = 5.5 * v.direction

		if data.timer < (5*2) then
			v.animationFrame = math.floor(data.timer / 5) % 2 + 31
		else
			v.animationFrame = math.floor((data.timer + (5*2)) / 5) % 3 + 33
		end

		if v.collidesBlockLeft or v.collidesBlockRight or v.direction ~= data.ogDir then
			knockOut(v, v.direction)

	        	SFX.create{
		        	x = v.centerX,
		        	y = v.centerY,
		        	sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_ballbuster_hitWall.wav"),
                        	play = true,
                        	loops = 1,
		        	parent = v,
		        	falloffRadius = 782,
				source = SFX.SOURCE_CIRCLE,
		        	sourceRadius = 156,
	        	}
		end
	elseif data.state == SQUISHED then
		v.animationFrame = math.floor(data.timer / 6) % 18 + 36
		v.speedX = 0

		if data.timer >= 107 then
			data.state = WALK
			data.timer = 0
		end
	end	

	data.ogDir = v.direction
	if data.state ~= WALK and data.substate ~= NORMAL then data.substate = NORMAL end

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

		if v.data.state and table.contains({0, 1}, v.data.state) and harmtype == 1 then
			eventToken.cancelled = true
			if culprit and culprit.__type == "Player" then
                        	culprit:harm()
			end
			v.data.timer = 0
			v.data.state = SQUISHED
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
			if culprit then
				knockOut(v, -math.sign((culprit.x + (culprit.width / 2)) - (v.x + (v.width / 2))))
			else
				knockOut(v, -v.direction)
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