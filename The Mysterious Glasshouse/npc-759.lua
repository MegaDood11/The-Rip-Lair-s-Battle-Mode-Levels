local npcManager = require("npcManager")
local npcutils = require("npcs/npcutils")
local effectconfig = require("game/effectconfig")

local battlePlayer = require("scripts/battlePlayer")
local onlinePlayNPC = require("scripts/onlinePlay_npc")

-- A large majority of code was taken from Boss Bass.
-- Some help from MegaDood

local cheepChomp = {}
local npcID = NPC_ID

local cheepChompSettings = {
	id = npcID,

	gfxwidth = 450,
	gfxheight = 240,
	width = 96,
	height = 96,
	gfxoffsetx = 0,
	gfxoffsety = 72,

	frames = 7,
	framestyle = 1,
	framespeed = 10, 

	speed = 1,
	luahandlesspeed = true, 
	nowaterphysics = true,

	nohurt = true,
	nogravity = true,
	noblockcollision = true,
	notcointransformable = false, 

	nofireball = false,
	noiceball = true,
	noyoshi = true, 

	score = 6, 

	jumphurt = true, 
	spinjumpsafe = false,
	
	staticdirection = true,

	weight = 3,

	-- Custom Properties
	
	health = 3,

        coins = 3,
	coinID = 10,

        hitboxRadius = 64,
        detectionRadius = 132,

	chaseSpeed = 2.5,
	preEatSpeed = -2,
	preEatAcceleration = 0.075,

	openSpeed = 8,
	openAcceleration = 0.35,
	openDuration = 55,
	closedSpeed = 0.5,
	closedDeceleration = 0.45,
	closedDuration = 23,

	wingFrames = 2,
	wingFramespeed = 6,

	rotateSprite = true,

	preEatSFX = 35,
	eatSFX = 2,
	snapShutSFX = 3,
}

npcManager.setNpcSettings(cheepChompSettings)
npcManager.registerDefines(npcID, {NPC.UNHITTABLE})

local CHASE = 0
local PREEAT = 1
local OPENMOUTH = 2
local CHOMP = 3
local CHEW = 4
local SWALLOW = 5

function cheepChomp.onInitAPI()
	npcManager.registerEvent(npcID, cheepChomp, "onTickEndNPC")
	npcManager.registerEvent(npcID, cheepChomp, "onDrawNPC")

	Cheats.register("jaws",{
		isCheat = true,
		activateSFX = 34,
		aliases = {"swimforyourlife","cheepchompchaos"},
		onActivate = (function() 
			for i,p in ipairs(Player.get()) do
				local c = Camera.get()[p.idx]
				if c == nil then
					c = camera
				end

	                        NPC.spawn(npcID, c.x, p.y)
				NPC.spawn(npcID, c.x + c.width, p.y)
	                        NPC.spawn(npcID, c.x, p.y - 128)
				NPC.spawn(npcID, c.x + c.width, p.y - 128)
	                        NPC.spawn(npcID, c.x, p.y + 128)
				NPC.spawn(npcID, c.x + c.width, p.y + 128)
                        end
			return true
		end)
	})
end

local function playSFX(v, sfx)
	if v.data.slackjawSFX and v.data.slackjawSFX.isValid then v.data.slackjawSFX:stop() end
	v.data.slackjawSFX = SFX.create{
		x = v.x + v.width*0.5,
		y = v.y + v.height*0.5,
		sound = sfx,
                play = true,
                loops = 1,
		parent = v,
		falloffRadius = 1200,
		source = SFX.SOURCE_CIRCLE,
		sourceRadius = 256,
	}
end

local function approach(start,goal,change)
    	if start > goal then
        	return math.max(goal,start - change)
    	elseif start < goal then
        	return math.min(goal,start + change)
    	else
        	return goal
    	end
end

onlinePlayNPC.onlineHandlingConfig[npcID] = {
	getExtraData = function(v)
		local data = v.data
		if not data.initialized then
			return nil
		end

		return {
                	timer = data.timer,
			frame = data.frame,
			turning = data.turning,
			turnTimer = data.turnTimer,
                	state = data.state,
			-- hitbox = data.hitbox,
			-- range = data.range,
			lastX = data.lastX,
			lastY = data.lastY,
			goalRotation = data.goalRotation,
			rotation = data.rotation,
			ogDir = data.ogDir,
			eatTimer = data.eatTimer,
			eatenPlayer = data.eatenPlayer, 
			-- slackjawSFX = data.slackjawSFX,
			shake = data.shake
		}
	end,
	setExtraData = function(v, receivedData)
		local data = v.data
		if not data.initialized then
			return nil
		end

                data.timer = receivedData.timer
		data.frame = receivedData.frame
		data.turning = receivedData.turning
		data.turnTimer = receivedData.turnTimer
                data.state = receivedData.state
		-- data.hitbox = receivedData.hitbox
		-- data.range = receivedData.range
		data.lastX = receivedData.lastX
		data.lastY = receivedData.lastY
		data.goalRotation = receivedData.goalRotation
		data.rotation = receivedData.rotation
		data.ogDir = receivedData.ogDir
		data.eatTimer = receivedData.eatTimer
		data.eatenPlayer = receivedData.eatenPlayer
		-- data.slackjawSFX = receivedData.slackjawSFX
		data.shake = receivedData.shake
	end,
}

function cheepChomp.onTickEndNPC(v)
	if Defines.levelFreeze then return end
	
	local data = v.data
        local cfg = NPC.config[v.id]
	
	if v.despawnTimer <= 0 or v.isHidden then
		data.initialized = false
		return
	end

	local newX = (v.x + v.width*0.5) - v.speedX
	local newY = (v.y + v.height*0.5) - v.speedY

	if not data.initialized then
		data.initialized = true
                data.timer = 0
		data.frame = vector(0, 0)
		data.turning = false
		data.turnTimer = 0
                data.state = CHASE
		data.hitbox = Colliders:Circle()
		data.range = Colliders:Circle()
		data.lastX = newX
		data.lastY = newY
		data.goalRotation = 0
		data.rotation = 0
		data.ogDir = v.direction
		data.eatTimer = 0
		data.eatenPlayer = 0
		data.slackjawSFX = nil
		data.shake = vector(0, 0)
	end

	if v.heldIndex ~= 0 
	or v.isProjectile   
	or v.forcedState > 0
	then
		return
	end
	
	-- Main AI

        data.timer = data.timer + 1
	data.turnTimer = data.turnTimer + 1
	data.shake.x, data.shake.y = 0, 0

	if data.state ~= CHASE then
		if data.turnTimer ~= 0 then data.turnTimer = 0 end
		if data.turning then data.turning = false end
	end

	data.hitbox.x = v.x+v.width*0.5
	data.hitbox.y = v.y+v.height*0.5
	data.hitbox.radius = cfg.hitboxRadius

	data.range.x = v.x+v.width*0.5
	data.range.y = v.y+v.height*0.5
	data.range.radius = cfg.detectionRadius
	v:mem(0x120, FIELD_BOOL, false)

	if data.lastX ~= newX or data.lastY ~= newY then
		data.goalRotation = math.deg(math.atan2(newY - data.lastY,(newX - data.lastX)*v.direction))*v.direction*0.975
	end

	data.lastX = newX
	data.lastY = newY

	if data.state == CHASE then
		data.rotation = math.anglelerp(data.rotation,data.goalRotation,0.225)
		npcutils.faceNearestPlayer(v)

		if v.underwater then
  			local cx = v.x + 0.5 * v.width
    			local cy = v.y + 0.5 * v.height
    			local p = Player.getNearest(cx, cy)
    			local d = -vector(cx - p.x + p.width, cy - p.y):normalize() * 0.5

    			v.speedX = v.speedX + d.x 
    			v.speedY = v.speedY + d.y 
    			v.speedX = math.clamp(v.speedX, -cfg.chaseSpeed, cfg.chaseSpeed)
    			v.speedY = math.clamp(v.speedY, -cfg.chaseSpeed, cfg.chaseSpeed)
		end

		data.frame.x=0
		data.frame.y = math.floor( data.timer/10 ) % 7
		
		if v.direction ~= data.ogDir then
			data.turning = true
			data.turnTimer = 0
		end

		if data.turning then
			data.frame.x=1
			data.frame.y = math.floor( data.turnTimer/6 ) % 5
			
			if data.turnTimer >= 29 then
				data.turning = false
			end
		end

		for k,p in ipairs(Player.get()) do
			if Colliders.collide(data.range,p) and Misc.canCollideWith(v, p) and battlePlayer.getPlayerIsActive(p) and data.timer >= 40 then
				data.state = PREEAT
				data.timer = 0
				playSFX(v, Misc.resolveSoundFile("The Mysterious Glasshouse/sn_slackjaw_growl.wav"))
			end
		end
	elseif data.state == PREEAT then
		data.frame.x=2
		data.frame.y = math.floor( data.timer/8 ) % 6

		if v.underwater then
                	if v.speedX > 0 then
                        	v.speedX = math.max(0, v.speedX - cfg.preEatAcceleration)
                	elseif v.speedX < 0 then
                        	v.speedX = math.min(0, v.speedX + cfg.preEatAcceleration)
                	else
                        	v.speedX = 0
                	end
                	if v.speedY > 0 then
                        	v.speedY = math.max(0, v.speedY - cfg.preEatAcceleration)
                	elseif v.speedY < 0 then
                        	v.speedY = math.min(0, v.speedY + cfg.preEatAcceleration)
                	else
                        	v.speedY = 0
                	end
		end

		local B, C = 0, 0

                B = 1 - (data.timer / 47)
                C = B * 0.5
                B = B * 15
                C = C * 15

                data.shake.x = RNG.random() * B - RNG.random() * C
                data.shake.y = RNG.random() * B - RNG.random() * C

		if data.timer >= 47 then
			data.state = OPENMOUTH
			data.timer = 0
			playSFX(v, Misc.resolveSoundFile("The Mysterious Glasshouse/sn_slackjaw_charge.wav"))

        		local speed = vector(cfg.openSpeed * v.direction, 0):rotate(data.rotation)
        		v.speedX = speed.x
        		v.speedY = speed.y
			Defines.earthquake = math.max(Defines.earthquake, 8)
		end
	elseif data.state == OPENMOUTH then
		data.frame.x=3
		data.frame.y = math.floor( data.timer/5 ) % 3
		data.rotation = math.anglelerp(data.rotation,data.goalRotation,0.75)
		if v.speedX > 0 then v.direction = 1 elseif v.speedX < 0 then v.direction = -1 end

		if data.eatenPlayer == 0 then
			if Level.winState() == 0 then
				for k,p in ipairs(Player.getIntersecting(v.x - 48, v.y - 48, v.x + v.width + 48, v.y + v.height + 48)) do
					if Colliders.collide(data.hitbox,p) and Misc.canCollideWith(v, p) then
						if p.forcedState == 0 and not p.inClearPipe and not p.inLaunchBarrel and not p:isInvincible() and p.hasStarman == false and p.isMega == false and p.deathTimer == 0 and battlePlayer.getPlayerIsActive(p) then
							SFX.create{
								x = v.x + v.width*0.5,
								y = v.y + v.height*0.5,
								sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_frog_land.wav"),
                						play = true,
                						loops = 1,
								parent = v,
								falloffRadius = 1200,
								source = SFX.SOURCE_CIRCLE,
								sourceRadius = 256,
							}

							data.eatenPlayer = p.idx
							SFX.play(55)
							if p.holdingNPC and p.holdingNPC.isValid then
								p.holdingNPC.heldIndex = 0
							end
						end
					end
				end
			end
		end

                if RNG.randomInt(1, 2) == 1 then
                        local e = Effect.spawn(80, v.x + RNG.randomInt(0, v.width), v.y + RNG.randomInt(0, v.height))
                        e.speedY = RNG.random(-0.25, -12)
                        e.x = e.x - e.width * 0.5
                        e.y = e.y - e.height * 0.5
                end

		if data.timer >= cfg.openDuration then
			data.state = CHOMP
			data.timer = 0
			playSFX(v, Misc.resolveSoundFile("The Mysterious Glasshouse/sn_frog_land.wav"))
		end
	elseif data.state == CHOMP then
		data.frame.x=4
		data.frame.y = math.floor( data.timer/6 ) % 4		

		if v.underwater then v.speedX, v.speedY = 0,0 end

		if data.timer >= cfg.closedDuration then
			data.state = CHASE
		end
	elseif data.state == SWALLOW then
		data.frame.x=7
		data.frame.y = math.floor( data.timer/6 ) % 4		

		if v.underwater then v.speedX, v.speedY = 0,0 end

		if data.timer >= 23 then
			data.state = CHASE
		end
	end

	data.ogDir = v.direction
        if not v.underwater then 
		v.speedY = v.speedY + Defines.npc_grav 
		data.rotation = data.rotation + (v.speedX * 2)
		data.rotation = data.rotation + (v.speedY * 2)
	end 

	-- Don't despawn

	if v.data._settings.doNotDespawn then
                v.despawnTimer = 180
        end

	-- Kill eaten players

	if data.eatenPlayer > 0 then
		data.state = CHEW
		data.timer = 0
		if v.underwater then v.speedX, v.speedY = 0,0 end
		local p = Player(data.eatenPlayer)
		p.forcedState = FORCEDSTATE_BOSSBASS
		p.frame = -50 * p.direction
		p:mem(0x140, FIELD_WORD, 2)
		p.x = approach(p.x, v.centerX - (p.width / 2), 2.5)
		p.y = approach(p.y, v.centerY - (p.height / 2), 2.5)

		data.eatTimer = data.eatTimer + 1

		data.frame.x=5
		data.frame.y = math.floor( data.eatTimer/6 ) % 4
		
		if data.eatTimer >= 23 then
			if data.eatTimer == 24 then playSFX(v, Misc.resolveSoundFile("The Mysterious Glasshouse/sn_bert_chew.wav")) end
			data.frame.x=6
			data.frame.y = math.floor((data.eatTimer+23)/6 ) % 15
		end		

		if data.eatTimer >= 113 then
			Player(data.eatenPlayer):kill()
			data.eatenPlayer = 0
			data.eatTimer = 0
			data.state = SWALLOW
			data.timer = 0
			playSFX(v, Misc.resolveSoundFile("The Mysterious Glasshouse/sn_slackjaw_swallow.wav"))
		end
	end

	-- Destroy everything

        for k,p in ipairs(Player.getIntersecting(v.x - 48, v.y - 48, v.x + v.width + 48, v.y + v.height + 48)) do
                if Colliders.collide(data.hitbox,p) and Misc.canCollideWith(v, p) then
			if p.forcedState == 0 and not p.inClearPipe and not p.inLaunchBarrel and not p:isInvincible() and p.hasStarman == false and p.isMega == false and p.deathTimer == 0 and battlePlayer.getPlayerIsActive(p) then
                        	p:harm()
			end
                end
        end

        for k,n in ipairs(NPC.getIntersecting(v.x - 48, v.y - 48, v.x + v.width + 48, v.y + v.height + 48)) do
                if Colliders.collide(data.hitbox,n) and Misc.canCollideWith(v, n) then
                        if n.idx ~= v.idx and n.id ~= v.id and v.id ~= 769 and (not n.isProjectile) and (not n.isHidden) and (not n.friendly) and NPC.HITTABLE_MAP[n.id] then
                                onlinePlayNPC.forceKillNPC(n, 3)
                        end
                end
        end

	for k,w in ipairs(Block.getIntersecting(v.x - 48, v.y - 48, v.x + v.width + 48, v.y + v.height + 48)) do
                if Colliders.collide(data.hitbox,w) and Misc.canCollideWith(v, w) then
                    	if not w.isHidden and not w.layerObj.isHidden and w.layerName ~= "Destroyed Blocks" and w:mem(0x5A, FIELD_WORD) ~= -1 then 
				if table.contains({998, 999, 1000}, w.id) then 
			        	w:remove()
                                	SFX.play(3)
				end
			end
                end
        end

	v.x = math.clamp(v.x, (v.sectionObj.boundary.left - v.width) + 8, v.sectionObj.boundary.right - 8)
	v.y = math.clamp(v.y, (v.sectionObj.boundary.top - v.height) + 2, v.sectionObj.boundary.bottom - 16)
end

--[[************************
Rotation code by MrDoubleA
**************************]]

local sprite

local function drawSprite(args) -- handy function to draw sprites
	args = args or {}

	args.sourceWidth  = args.sourceWidth  or args.width
	args.sourceHeight = args.sourceHeight or args.height

	if sprite == nil then
		sprite = Sprite.box{texture = args.texture}
	else
		sprite.texture = args.texture
	end

	sprite.x,sprite.y = args.x,args.y
	sprite.width,sprite.height = args.width,args.height

	sprite.pivot = args.pivot or Sprite.align.TOPLEFT
	sprite.rotation = args.rotation or 0

	if args.texture ~= nil then
		sprite.texpivot = args.texpivot or sprite.pivot or Sprite.align.TOPLEFT
		sprite.texscale = args.texscale or vector(args.texture.width*(args.width/args.sourceWidth),args.texture.height*(args.height/args.sourceHeight))
		sprite.texposition = args.texposition or vector(-args.sourceX*(args.width/args.sourceWidth)+((sprite.texpivot[1]*sprite.width)*((sprite.texture.width/args.sourceWidth)-1)),-args.sourceY*(args.height/args.sourceHeight)+((sprite.texpivot[2]*sprite.height)*((sprite.texture.height/args.sourceHeight)-1)))
	end

	sprite:draw{priority = args.priority,color = args.color,sceneCoords = args.sceneCoords or args.scene}
end

local img = Graphics.loadImageResolved("npc-"..npcID.."-sheet.png")

function cheepChomp.onDrawNPC(v)
	local config = NPC.config[v.id]
	local data = v.data

	if v:mem(0x12A,FIELD_WORD) <= 0 or v.isHidden or not data.rotation or data.rotation == 0 then return end
	if not config.rotateSprite then return end

	local priority = -45
	if config.priority then
		priority = -15
	end

	drawSprite{
		texture = img,

		x = (v.x+(v.width/2)+config.gfxoffsetx) + (data.shake.x or 0),y = (v.y+v.height-(config.gfxheight/2)+config.gfxoffsety) + (data.shake.y or 0),
		width = config.gfxwidth*(data.ogDir or v.direction),height = config.gfxheight,

		sourceX = (data.frame.x or 0)*config.gfxwidth,sourceY = ((data.frame.y) or v.animationFrame)*config.gfxheight,
		sourceWidth = config.gfxwidth,sourceHeight = config.gfxheight,

		priority = priority,rotation = data.rotation,
		pivot = Sprite.align.CENTRE,sceneCoords = true,
	}

	npcutils.hideNPC(v)
end

return cheepChomp