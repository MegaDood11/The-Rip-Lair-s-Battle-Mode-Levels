local pokeAllToads = {}

local onlinePlay = require("scripts/onlinePlay")
local onlinePlayNPC = require("scripts/onlinePlay_npc")
local onlinePlayPlayers = require("scripts/onlinePlay_players")
local battlePlayer = require("scripts/battlePlayer")
local battleMessages = require("scripts/battleMessages")
local battleStone = require("scripts/battleStone")

local npcManager = require("npcManager")
local npcutils = require("npcs/npcutils")

local booMushroom = require("scripts/booMushroom")
local easing = require("ext/easing")
local tongue = require("AP/draw_attack")

local debugimage = Graphics.loadImageResolved("hardcoded-42-1.png")
local debugimage2 = Graphics.loadImageResolved("hardcoded-42-2.png")

pokeAllToads.lockedTargetTexture = Graphics.loadImageResolved("assets/target_locked.png")
pokeAllToads.speechBubbleTexture = Graphics.loadImageResolved("assets/speech_bubble.png")
pokeAllToads.grumbleTexture = Graphics.loadImageResolved("assets/out_of_range.png")

pokeAllToads.idMap = pokeAllToads.idMap or {}
pokeAllToads.ids = pokeAllToads.ids or {}

local states = {
	["UNPROVOKED"] = 1, -- initial state
	["TARGET"] = 2, -- can see target
	["SATED"] = 3, -- given up because target died
	["ATTACK"] = 4, -- eyes closed, aiming towards a specific position
	["PAINED"] = 5, --  about to enter the Target state
	["TARGET_WARN"] = 6, -- Target state but it gives you a warning
	["RECOIL"] = 7, --  very brief state after the Attack state
}
pokeAllToads.onTickState = {} -- ontick functions for each state

local command_toad_alerted = onlinePlayNPC.createNPCCommand("toad_alerted", onlinePlay.IMPORTANCE_MAJOR)

function pokeAllToads.register(id)
    pokeAllToads.idMap[id] = true
	table.insert(pokeAllToads.ids,id)
	npcManager.registerEvent(id, pokeAllToads, "onTickNPC")
	npcManager.registerEvent(id, pokeAllToads, "onDrawNPC")
	registerEvent(pokeAllToads, "onNPCHarm")

	onlinePlayNPC.onlineHandlingConfig[id] = {
	getExtraData = function(v)
		local data = v.data
		if not data.initialized then
			return nil
		end

		local target_player_idx
		if v.data.target_player then
			target_player_idx = v.data.target_player.idx -- player to target
		end

		return {
			-- anger_level = data.anger_level, -- amount of times the toad was successfully damaged since the last time it damaged a player\
			target_position = data.target_position, -- position of the player it's trying to target
			state = data.state, -- state
			state_time = data.state_time, -- time spent during the attack

			target_player_idx = target_player_idx
		}
	end,
	setExtraData = function(v, receivedData)
		local data = v.data
		if not data.initialized then
			return nil
		end

		-- data.anger_level = receivedData.anger_level
		data.target_position = receivedData.target_position
		data.state = receivedData.state
		data.state_time = receivedData.state_time

		if receivedData.target_player_idx then
			v.data.target_player = Player(receivedData.target_player_idx)
		end
	end,
}
end

function pokeAllToads.playerIsTargetable(pd)
	return (pd ~= nil) and pd.isValid and battlePlayer.getPlayerIsActive(pd) and not (battlePlayer.getPlayerData(pd).isDead or booMushroom.isActive(pd) or pd.hasStarman)
end

function pokeAllToads.restartAttackCycle(v)
	if v.data.target_player then
		if pokeAllToads.playerIsTargetable(v.data.target_player) then
			return states["TARGET"]
		else
			return states["SATED"]
		end
	else
		return states["UNPROVOKED"] -- if target dies
	end
end

function pokeAllToads.setstate(v,state,starttime)
	v.data.state_time = starttime or 0
	v.data.forcedFrame = nil
	if type(state) == "string" then
		v.data.state = states[state]
	else
		v.data.state = state
	end
	
	if v.data.warning_sfx ~= nil and v.data.warning_sfx:isPlaying() then -- stops a looping sound
		v.data.warning_sfx:stop()
	end
	if v.data.idle_animation_routine and v.data.idle_animation_routine.waiting then -- ends current idle animation
		v.data.idle_animation_routine:abort()
		v.data.forcedFrame = nil
	end
end

function pokeAllToads.onTickNPC(v)
	local config = NPC.config[v.id]

	if not v.data.initialized then
		pokeAllToads.setstate(v,"UNPROVOKED")
		v.data.tongueOrigin = {v.centerX,v.centerY - 8}
		v.data.attack_position = {v.centerX,v.centerY - 8}
		v.data.attackcollider = Colliders.Circle(v.x, v.y, 16)
		v.data.anger_level = 0

		v.data.initialized = true
	end
	v.data.invincibility = (v.data.invincibility or 0) + 1
	v.data.state_time = (v.data.state_time or 0) + 1

	if v.data.target_player and config.give_up_if_target_died and battlePlayer.getPlayerData(v.data.target_player).isDead then
		v.data.target_player = nil
	end

	-- local current_state = v.data.state
	-- local repeats = 0
	pokeAllToads.onTickState[v.data.state](v,true)
	--[[
	while current_state ~= v.data.state do -- It runs the state code multiple times so that it'll instantly switch to the next state instead of waiting a few ticks
		repeats = repeats + 1
		current_state = v.data.state
		pokeAllToads.onTickState[v.data.state](v,false)
		if repeats > 5 then
			Misc.warn("Toad enemy changed state too many times in one tick!")
			break
		end
	end]]

	-- Check for overlapping Link beams
	local npcs = Colliders.getColliding{a = v,b = 266,btype = Colliders.NPC}
	for _,bullet in pairs(npcs) do
		pokeAllToads.onNPCHarm({}, v, HARM_TYPE_SWORD, bullet)
		break
	end	

	if pokeAllToads.playerIsTargetable(v.data.target_player) and pokeAllToads.check_if_in_range(v,v.data.target_player) and ((v.data.state == states.TARGET_WARN) or (v.data.state == states.TARGET)) then
		v.direction = math.sign(v.data.target_player.centerX - v.centerX)
	end

	if v.despawnTimer < 1 then
		v.despawnTimer = 1
	end
end

function pokeAllToads.doIdle(v,routine,highpriority)
		if v.data.idle_animation_routine and v.data.idle_animation_routine.waiting then
			if highpriority then
				v.data.idle_animation_routine:abort()
			else
				return
			end
		end
		v.data.forcedFrame = nil
		v.data.idle_animation_routine = Routine.run(routine, v)
end

pokeAllToads.onTickState[1] = function(v) -- unprovoked
	pokeAllToads.doIdle(v,pokeAllToads.unprovokedRoutine,false)
	if v.data.target_player and pokeAllToads.playerIsTargetable(v.data.target_player) and pokeAllToads.check_if_in_range(v,v.data.target_player) then
		pokeAllToads.setstate(v,states.TARGET)
	end
end

pokeAllToads.onTickState[2] = function(v) -- target
	local config = NPC.config[v.id]
	if v.data.target_player then
		if pokeAllToads.playerIsTargetable(v.data.target_player) then
			if (v.data.state_time > config.target_glare_time) and pokeAllToads.check_if_in_range(v,v.data.target_player) then
				pokeAllToads.setstate(v,states.TARGET_WARN)
				v.data.warning_sfx = SFX.play(config.sounds.target_loop or 74)
			end
		else
			pokeAllToads.setstate(v,states.SATED)
		end
	else
		pokeAllToads.setstate(v,states.UNPROVOKED) -- if target dies
	end
end

pokeAllToads.onTickState[3] = function(v) -- sated
	pokeAllToads.doIdle(v,pokeAllToads.satedRoutine,false)
	if v.data.target_player then
		if pokeAllToads.playerIsTargetable(v.data.target_player) and pokeAllToads.check_if_in_range(v,v.data.target_player) then
			pokeAllToads.setstate(v,states.TARGET)
		end
	else
		pokeAllToads.setstate(v,states.UNPROVOKED) -- if target dies
	end
end

pokeAllToads.onTickState[4] = function(v,first) -- attack
	local config = NPC.config[v.id]
	if first then
		if not v.data.target_position then
			Misc.warn("No target position for toad enemy!")
			return
		end
		if v.data.state_time > 0 then
			if v.data.state_time < config.attack_signal_time then
				v.data.attack_position = {v.centerX,v.centerY - 8} -- failsafe
			elseif v.data.state_time == config.attack_signal_time then
				SFX.play(config.sounds.attack or 50)
			elseif v.data.state_time < config.attack_extend_time + config.attack_retract_time + config.attack_signal_time then
				local distance = vector(v.data.tongueOrigin[1] - v.data.target_position[1], v.data.tongueOrigin[2] - v.data.target_position[2])
				if (v.data.state_time > config.attack_extend_time + config.attack_signal_time) then
					-- retracting
					local time_tongue_attack = v.data.state_time - (config.attack_extend_time + config.attack_signal_time)
					v.data.attack_position[1] = easing.inCubic(time_tongue_attack,v.data.target_position[1],distance[1],config.attack_retract_time)
					v.data.attack_position[2] = easing.inCubic(time_tongue_attack,v.data.target_position[2],distance[2],config.attack_retract_time)
				else
					-- extending
					local time_tongue_attack = v.data.state_time - config.attack_signal_time
					v.data.attack_position[1] = easing.outQuad(time_tongue_attack,v.data.tongueOrigin[1],-distance[1],config.attack_extend_time)
					v.data.attack_position[2] = easing.outQuad(time_tongue_attack,v.data.tongueOrigin[2],-distance[2],config.attack_extend_time)
				end

				if v.data.attack_position then -- harm players which are caught on the tongue
					v.data.attackcollider.x = v.data.attack_position[1]
					v.data.attackcollider.y = v.data.attack_position[2]
					for _, p in ipairs(Player.get()) do
						if Colliders.collide(p, v.data.attackcollider) then
							battlePlayer.harmPlayer(p,battlePlayer.HARM_TYPE.NORMAL)
						end
					end
				end
			else
				SFX.play(config.sounds.attack_end or 9)
				pokeAllToads.setstate(v,states.RECOIL)
			end
		end
	end
end

pokeAllToads.onTickState[5] = function(v) -- pained
	local config = NPC.config[v.id]
	if v.data.state_time > config.pained_time then
		if v.data.target_player then
			if pokeAllToads.playerIsTargetable(v.data.target_player) then
				pokeAllToads.setstate(v,states.TARGET)
			else
				pokeAllToads.setstate(v,states.SATED)
			end
		else
			pokeAllToads.setstate(v,states.UNPROVOKED) -- if target dies
		end
	end
end

pokeAllToads.onTickState[6] = function(v) -- target_warn
	local config = NPC.config[v.id]
	if v.data.target_player then
		if pokeAllToads.playerIsTargetable(v.data.target_player) then
			if pokeAllToads.check_if_in_range(v,v.data.target_player) then
				if v.data.state_time > config.target_aim_time then
					v.data.target_position = {v.data.target_player.centerX,v.data.target_player.centerY}
					SFX.play(config.sounds.target_locked or 74)
					pokeAllToads.setstate(v,states.ATTACK)
				end
			else
				pokeAllToads.setstate(v,states.TARGET)
			end
		else
			pokeAllToads.setstate(v,states.SATED)
		end
	else
		pokeAllToads.setstate(v,states.UNPROVOKED) -- if target dies
	end
end

pokeAllToads.onTickState[7] = function(v) -- recoil after attack
	local config = NPC.config[v.id]
	if v.data.state_time > config.end_attack_time then
		if v.data.target_player then
			if pokeAllToads.playerIsTargetable(v.data.target_player) then
				pokeAllToads.setstate(v,states.TARGET)
			else
				pokeAllToads.setstate(v,states.SATED)
			end
		else
			pokeAllToads.setstate(v,states.UNPROVOKED) -- if target dies
		end
	end
end

function pokeAllToads.renderLockedTarget(v)
	if v.data.target_position then
		Graphics.drawBox{
			texture = pokeAllToads.lockedTargetTexture,
			x = v.data.target_position[1],
			y = v.data.target_position[2],
			sourceWidth = pokeAllToads.lockedTargetTexture.width,
			sourceHeight = pokeAllToads.lockedTargetTexture.height,
			centered = true,
			sceneCoords = true,
			priority = -45
		}
	end
end


function pokeAllToads.renderThoughtBubble(v,p)
	if p and p.isValid then
		if (math.floor(lunatime.tick()/24) % 3 == 0) or (pokeAllToads.check_if_in_range(v,p) and pokeAllToads.playerIsTargetable(v.data.target_player)) then
			local face = battlePlayer.getPlayerHead(p)
			Graphics.drawBox{
				texture = face,
				x = v.x-16,
				y = v.y-16,
				centered = true,
				sceneCoords = true,
				priority = -50
			}
			Graphics.drawBox{
				texture = pokeAllToads.speechBubbleTexture,
				x = v.x-16,
				y = v.y-10,
				sourceY = 0,
				sourceHeight = 48,
				centered = true,
				sceneCoords = true,
				priority = -55
			}
		else
			Graphics.drawBox{
				texture = pokeAllToads.grumbleTexture,
				x = v.x-16,
				y = v.y-10,
				sourceY = 48*(math.floor(lunatime.tick()/3)%4),
				sourceHeight = 48,
				centered = true,
				sceneCoords = true,
				priority = -55
			}
		end
	end
end

function pokeAllToads.check_if_in_range(v,p)
	assert(p ~= nil, "Nil was passed to check_if_in_range()")
	assert(p.isValid, "Something invalid was passed to check_if_in_range()")
	local config = NPC.config[v.id]
	local playerdistance = vector(p.centerX - v.centerX, p.centerY - v.centerY).length
	if (config.awarenessradius) and (playerdistance > config.awarenessradius*32) then
		return false
	end
	return true
end

function pokeAllToads.rotateToFace(v,p)
	assert(p ~= nil, "Nil was passed to rotateToFace()")
	assert(p.isValid, "Something invalid was passed to rotateToFace()")
	if (p.centerX-v.centerX) == 0 then
		return
	end
	local slope = (p.centerY-v.centerY)/(p.centerX-v.centerX)
	local direction = (p.centerX-v.centerX)
	if direction < 0 then
		slope = -slope
	end
	-- v.animationFrame = v.animationFrame
	local slopes_compared = {1,0.25,-0.25,-1}
	local slopes_compared_rev = {-1,-0.25,0.25,1}
	local g = 4
	for i,value in ipairs(slopes_compared) do
		if slope > value then
			g = i-1
			break
		end
	end
	v.animationFrame = v.animationFrame + g
end

function pokeAllToads.onDrawNPC(v)
	local config = NPC.config[v.id]
	if v.data.forcedFrame then
		v.animationFrame = v.data.forcedFrame
	elseif v.data.state == states["UNPROVOKED"] then
		v.animationFrame = 0
	elseif v.data.state == states["TARGET"] then
		v.animationFrame = 8
		pokeAllToads.rotateToFace(v,v.data.target_player)
	elseif v.data.state == states["SATED"] then
		if v.data.state_time < 0 then
			v.animationFrame = 7
		else
			v.animationFrame = 25
		end
	elseif v.data.state == states["ATTACK"] then
		if v.data.state_time < config.attack_signal_time then
			v.animationFrame = 18 + (math.floor(lunatime.tick()/4) % 2)
			tongue.drawWarning(vector(v.data.tongueOrigin[1],v.data.tongueOrigin[2]), vector(v.data.target_position[1],v.data.target_position[2]), true)
			pokeAllToads.renderLockedTarget(v)
		else
			v.animationFrame = 21
			tongue.drawTongue(vector(v.data.tongueOrigin[1],v.data.tongueOrigin[2]), vector(v.data.attack_position[1],v.data.attack_position[2]))
			pokeAllToads.renderLockedTarget(v)
		end
	elseif v.data.state == states["PAINED"] then
		v.animationFrame = 7
	elseif v.data.state == states["TARGET_WARN"] then
		v.animationFrame = 13
		tongue.drawWarning(vector(v.data.tongueOrigin[1],v.data.tongueOrigin[2]), vector(v.data.target_player.centerX,v.data.target_player.centerY))
		pokeAllToads.rotateToFace(v,v.data.target_player)
	elseif v.data.state == states["RECOIL"] then
		if v.data.state_time < config.end_attack_time/2 then
			v.animationFrame = 18
		else
			v.animationFrame = 19
		end
	else
		Misc.warn("Unknown state for toad enemy!")
	end
	if v.direction > 0 then
		v.animationFrame = v.animationFrame + config.frames
	end
	if v.data.target_player and v.data.target_player.isValid then
		pokeAllToads.renderThoughtBubble(v,v.data.target_player)
	end
end

function command_toad_alerted.onReceive(v,sourcePlayerIdx,culprit_idx,anger_level_b)
	pokeAllToads.setstate(v,states.PAINED)
	v.data.target_player = Player(culprit_idx)
	v.data.anger_level = anger_level_b
end

function pokeAllToads.onNPCHarm(e, v, harmtype, func_culprit)
	if (v.id == 265) then
		local npcs = Colliders.getColliding{a = v,b = pokeAllToads.ids,btype = Colliders.NPC}
		for _,toad in pairs(npcs) do
			pokeAllToads.onNPCHarm({}, toad, HARM_TYPE_SWORD, v)
			break
		end	
		return
	end
	if pokeAllToads.idMap[v.id] then
		local config = NPC.config[v.id]
		e.cancelled = true
		if v.data.anim_state == states["ATTACK"] then return end
		if (v.data.invincibility < 0) then return end
		local culprit = func_culprit
		if (not culprit) and (harmtype == HARM_TYPE_SWORD) then
			for _,p in ipairs(Player.get()) do
                if Colliders.slash(p, v) then
					culprit = p
				end
			end
		end
		if type(culprit) == "NPC" then
			local thrower = culprit:mem(0x132,FIELD_WORD)
			if thrower == 0 then
				thrower = culprit:mem(0x130,FIELD_WORD)
			end
			-- Misc.dialog("0x132 is " .. culprit:mem(0x132,FIELD_WORD) .. " and 0x130 is " .. culprit:mem(0x130,FIELD_WORD))
			if (thrower) and (thrower ~= 0) then
				culprit:harm(HARM_TYPE_PROJECTILE_USED)
				culprit = Player(thrower)
			end
		end
		if type(culprit) == "Player" then
			local repeat_offender = false
			if v.data.target_player and (v.data.target_player.idx == culprit.idx) then
				v.data.anger_level = v.data.anger_level + 1
				repeat_offender = true
			end
			if pokeAllToads.playerIsTargetable(culprit) and not repeat_offender then
				if onlinePlayPlayers.canMakeSound(culprit) then
					SFX.play(config.sounds.hurt or 68,0.75)
				end
				v.data.invincibility = -config.invincibletime
				if ((not v.data.target_player or (v.data.target_player.idx ~= culprit.idx)) and onlinePlayPlayers.ownsPlayer(culprit)) then
					battleMessages.spawnStatusMessage("An enemy is targeting you!",Color(0.5,0.75,0))
				end
				v.data.target_player = culprit
				if (v.data.state == states["SATED"]) or (v.data.state == states["UNPROVOKED"]) or (v.data.state == states["TARGET"]) or (v.data.state == states["TARGET_WARN"]) then
					pokeAllToads.setstate(v,states.PAINED)

					if onlinePlay.currentMode ~= onlinePlay.MODE_OFFLINE then
						command_toad_alerted:send(v,0,culprit.idx,v.data.anger_level)
					end
				end
			end
		end
	end
end

function pokeAllToads.neutralDamageRoutine(v)
	v.data.forcedFrame = 5
	Routine.waitFrames(8)
	v.data.forcedFrame = 6
	Routine.waitFrames(80)
	v.data.forcedFrame = 3
	Routine.waitFrames(8)
	v.data.forcedFrame = 4
	Routine.waitFrames(120)
	v.data.forcedFrame = 3
	Routine.waitFrames(8)
	v.data.forcedFrame = nil
end

function pokeAllToads.unprovokedRoutine(v)
	Routine.waitSeconds(math.random(5,30)/10)
	local random = math.random(1,4)
	if random == 1 then
		v.data.forcedFrame = 3
		Routine.waitFrames(8)
		v.data.forcedFrame = 4
		Routine.waitFrames(math.random(60,180))
		v.data.forcedFrame = 3
		Routine.waitFrames(8)
	elseif random == 2 then
		v.data.forcedFrame = 1
		Routine.waitFrames(8)
		v.data.forcedFrame = 2
		Routine.waitFrames(math.random(60,180))
		v.data.forcedFrame = 1
		Routine.waitFrames(8)
	else
		v.data.forcedFrame = 3
		Routine.waitFrames(8)
	end
	v.data.forcedFrame = nil
end

function pokeAllToads.satedRoutine(v)
	Routine.waitSeconds(math.random(5,30)/10)
	local random = math.random(1,3)
	if random == 1 then
		local also_random = math.random(1,20)
		v.data.forcedFrame = 24
		Routine.waitFrames(8)
		v.data.forcedFrame = 25
		if also_random > 5 then
			for n=1,also_random do
				Routine.waitFrames(5)
				v.data.forcedFrame = 26
				Routine.waitFrames(5)
				v.data.forcedFrame = 25
			end
		else
			Routine.waitFrames(math.random(60,180))
		end
		v.data.forcedFrame = 24
		Routine.waitFrames(8)
	else
		v.data.forcedFrame = 24
		Routine.waitFrames(8)
	end
	v.data.forcedFrame = nil
end

return pokeAllToads