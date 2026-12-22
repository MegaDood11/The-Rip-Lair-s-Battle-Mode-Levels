local npcManager = require("npcManager")
local npcutils = require("npcs/npcutils")
local onlinePlayNPC = require("scripts/onlinePlay_npc")
local battleTimer = require("scripts/battleTimer")

local onlinePlay = require("scripts/onlinePlay")
local bobbinsDead = onlinePlay.createVariable("bobbinsDead","uint16",true,0)
local bobbinsDeadTrue = onlinePlay.createVariable("bobbinsDeadTrue","uint16",true,0)
local bobbinsSong = onlinePlay.createVariable("bobbinsSong","uint16",true,0)

local bobbins = {}
local npcIDs = {}

local spawnOffset = {
[-1] = 8,
[1] = 64
}

local STATE_JUMP = 0
local STATE_SHOOT = 1

function bobbins.register(id)
	npcManager.registerEvent(id, bobbins, "onTickEndNPC")
	npcIDs[id] = true
end

function bobbins.onInitAPI()
	registerEvent(bobbins, "onTick")
    registerEvent(bobbins, "onNPCHarm")
end

local bros = {765, 766}

local song = {
"Ploktastic/Plok - Beach.spc|0;g=3;e0",
"Ploktastic/Plok - Bonus Level.spc|0;g=3;e0"
}

function bobbins.onTick()
	if battleTimer.isActive and battleTimer.secondsLeft <= 60 then
		bobbinsSong.value = 1
	end
	
	if bobbinsDead.value <= 0 then return end
	bobbinsDeadTrue.value = bobbinsDeadTrue.value + 1
	if bobbinsDeadTrue.value == 2 then
		bobbinsDead.value = 2800 - 51
	end
	bobbinsDead.value = bobbinsDead.value + 1
	for _,n in ipairs(NPC.get(bros)) do
		if bobbinsDead.value <= 2800 - 51 then
			bobbinsDeadTrue.value = 0
		end
	end
	if bobbinsDead.value >= 2800 - 51 then
		Audio.MusicVolume(2800 - bobbinsDead.value)
		if bobbinsDead.value >= 2800 then
			bobbinsDead.value = 0
			bobbinsDeadTrue.value = 0
			Audio.MusicVolume(51)
			Audio.MusicChange(player.section, song[bobbinsSong.value + 1], 0)
		end
	end
end

function bobbins.onTickEndNPC(v)
	--Don't act during time freeze
	if Defines.levelFreeze then return end
	
	local data = v.data
	
	--If despawned
	if v.despawnTimer <= 0 then
		--Reset our properties, if necessary
		data.initialized = false
		data.timer = 0
		data.hurtTimer = 0
		return
	end

	--Initialize
	if not data.initialized then
		--Initialize necessary data.
		data.initialized = true
		data.timer = data.timer or 0
		data.killTimer = 0
		data.hurtTimer = data.hurtTimer or 0
		data.iFrames = false
		data.health = NPC.config[v.id].hp
		data.randomBobbins = RNG.randomInt(8,96)
		data.state = 0
		bobbinsDead.value = 1
	end

	v.despawnTimer = 180

	--Depending on the NPC, these checks must be handled differently
	if v:mem(0x12C, FIELD_WORD) > 0    --Grabbed
	or v:mem(0x136, FIELD_BOOL)        --Thrown
	or v:mem(0x138, FIELD_WORD) > 0    --Contained within
	then
		v.animationFrame = 2
		data.timer = 0
	end
	
	data.timer = data.timer + 1
	data.killTimer = data.killTimer + 1
	npcutils.faceNearestPlayer(v)
	
	if data.state == STATE_JUMP then
		if data.timer < data.randomBobbins then
			--Before jumping, stand in place
			v.animationFrame = 0
			if v.collidesBlockBottom then
				v.speedX = 0
			end
		else
			if v.collidesBlockBottom then
				--When reaching our desired limit, perform a jump
				if data.timer == data.randomBobbins then
					SFX.play("bobbins bros leap.wav")
					v.speedY = -9
					v.speedX = RNG.randomInt(2,5) * v.direction
				else
					--When landing, do some effects and either do the same thing again or begin shooting
					SFX.play("bobbins bros land.wav")
					Defines.earthquake = 4
					data.timer = 0
					data.randomBobbins = RNG.randomInt(8,128)
					data.state = RNG.randomInt(0,1)
					v.speedX = 0
				end
			end
			v.animationFrame = 1
		end
	else
		v.animationFrame = 2
		
		--When on the ground, don't move
		if v.collidesBlockBottom then
			v.speedX = 0
		end
		
		if data.timer <= 128 then
			--Every 8 ticks, spawn a projectile out of its mouth
			if lunatime.tick() % 8 == 0 and v.collidesBlockBottom then
				SFX.play("bobbins bros spit.wav")
				local n = NPC.spawn(NPC.config[v.id].projectileID, v.x + spawnOffset[v.direction], v.y - 16, player.section, false)
				n.direction = v.direction
				n.speedY = -14
				n.speedX = 4.5 * n.direction
			end
		else
			--After 128 ticks, start jumping immediately
			data.timer = data.randomBobbins - 1
			data.state = STATE_JUMP
		end
	end
	
	--Make it invincible for a little bit
	if data.iFrames then
		v.friendly = true
		data.hurtTimer = data.hurtTimer + 1
		
		if v.collidesBlockBottom then
			if data.hurtTimer == 1 then
				v.speedY = -7
				v.speedX = RNG.irandomEntry{2,4} * -v.direction
			end
		end
		
		if data.hurtTimer % 8 <= 4 and data.hurtTimer > 8 then
			v.animationFrame = -50
		else
			v.animationFrame = 2
		end
		if data.hurtTimer >= 128 then
			v.friendly = false
			data.iFrames = false
			data.hurtTimer = 0
		end
	end
	
	--Prevent them from not turning around from other NPCs
	if v:mem(0x120, FIELD_BOOL) and not (v.collidesBlockLeft or v.collidesBlockRight) then
		v:mem(0x120, FIELD_BOOL, false)
	end
	
	if v.animationFrame >= 0 then
		-- animation controlling
		v.animationFrame = npcutils.getFrameByFramestyle(v, {
			frame = data.frame,
			frames = NPC.config[v.id].frames
		});
	end
	
	if data.killTimer >= 2800 then
		onlinePlayNPC.forceKillNPC(v,HARM_TYPE_OFFSCREEN)
		SFX.play("bobbins bros dead.wav")
		for i = 0,1 do
			local e = Effect.spawn(NPC.config[v.id].effectID,v.x,v.y)
			e.speedY = -8
			e.direction = i * 2 - 1
			e.speedX = 2 * e.direction
		end
		for i = 0,1 do
			local e = Effect.spawn(NPC.config[v.id].effectID,v.x,v.y)
			e.speedY = -18
			e.direction = i * 2 - 1
			e.speedX = 3 * e.direction
		end
	end
end

bobbinsNPCs = {765, 766}

function bobbins.onNPCHarm(eventObj, v, reason, culprit)
	local data = v.data
	if not npcIDs[v.id] then return end
	if reason ~= HARM_TYPE_LAVA then
		if reason == HARM_TYPE_JUMP or killReason == HARM_TYPE_SPINJUMP or killReason == HARM_TYPE_FROMBELOW then
			SFX.play(2)
			data.iFrames = true
			data.health = data.health - 1
		elseif reason == HARM_TYPE_SWORD then
			if v:mem(0x156, FIELD_WORD) <= 0 then
				data.health = data.health - 1
				data.iFrames = true
				SFX.play(89)
				v:mem(0x156, FIELD_WORD,20)
			end
			if Colliders.downSlash(player,v) then
				player.speedY = -6
			end
		elseif reason == HARM_TYPE_NPC then
			data.health = data.health - 1
			data.iFrames = true
			SFX.play(9)
			if culprit.id == v.id then eventObj.cancelled = true return end
		elseif reason == HARM_TYPE_LAVA and v ~= nil then
			v:kill(HARM_TYPE_OFFSCREEN)
		elseif v:mem(0x12, FIELD_WORD) == 2 then
			v:kill(HARM_TYPE_OFFSCREEN)
		else
			data.iFrames = true
			data.health = data.health - 1
		end
		if culprit then
			if type(culprit) == "NPC" and (culprit.id ~= 195 and culprit.id ~= 50) and NPC.HITTABLE_MAP[culprit.id] then
				culprit:kill(HARM_TYPE_NPC)
			elseif culprit.__type == "Player" then
				--Bit of code taken from the basegame chucks
				if (culprit.x + 0.5 * culprit.width) < (v.x + v.width*0.5) then
					culprit.speedX = -12
				else
					culprit.speedX = 12
				end
			elseif type(culprit) == "NPC" and (NPC.HITTABLE_MAP[culprit.id] or culprit.id == 45) and culprit.id ~= 50 and v:mem(0x138, FIELD_WORD) == 0 then
				culprit:kill(HARM_TYPE_NPC)
			end
		end
		if data.health > 0 then
			v:mem(0x156,FIELD_WORD,60)
			eventObj.cancelled = true
		else
			
			for _,bros in ipairs(bobbinsNPCs) do
				for _,b in ipairs(NPC.get()) do
					if not b and b.id ~= v.id and b.id == bros then
						Audio.MusicChange(player.section, "Ploktastic/Plok - Boss.spc|0;g=3;e0", 0)
					end
				end
			end
			SFX.play("bobbins bros dead.wav")
			onlinePlayNPC.forceKillNPC(v,HARM_TYPE_NPC)
			for i = 0,1 do
				local e = Effect.spawn(NPC.config[v.id].effectID,v.x,v.y)
				e.speedY = -8
				e.direction = i * 2 - 1
				e.speedX = 2 * e.direction
			end
			for i = 0,1 do
				local e = Effect.spawn(NPC.config[v.id].effectID,v.x,v.y)
				e.speedY = -18
				e.direction = i * 2 - 1
				e.speedX = 3 * e.direction
			end
		end
	else
		SFX.play("bobbins bros dead.wav")
		onlinePlayNPC.forceKillNPC(v,HARM_TYPE_LAVA)
		for i = 0,1 do
			local e = Effect.spawn(NPC.config[v.id].effectID,v.x,v.y)
			e.speedY = -8
			e.direction = i * 2 - 1
			e.speedX = 2 * e.direction
		end
		for i = 0,1 do
			local e = Effect.spawn(NPC.config[v.id].effectID,v.x,v.y)
			e.speedY = -18
			e.direction = i * 2 - 1
			e.speedX = 3 * e.direction
		end
	end
end

--[[onlinePlayNPC.onlineHandlingConfig[npcID] = {
	getExtraData = function(v)
		local data = v.data
		if not data.initialized then
			return nil
		end

		return {
			timer = data.timer,
			hurtTimer = data.hurtTimer,
			iFrames = data.iFrames,
			health = data.health,
			randomBobbins = data.randomBobbins,
			state = data.state,
		}
	end,
	setExtraData = function(v, receivedData)
		local data = v.data
		if not data.initialized then
			return nil
		end

		data.timer = receivedData.timer
		data.hurtTimer = receivedData.hurtTimer
		data.iFrames = receivedData.iFrames
		data.health = receivedData.health
		data.randomBobbins = receivedData.randomBobbins
		data.state = receivedData.state
	end,
}]]

--Gotta return the library table!
return bobbins