local effect = Particles.Emitter(-198464,-200288, Misc.resolveFile("p_waterfall.ini"))
local canSpawnCannon = true

function onCameraDraw()
	effect:Draw()
end

function onTick()
	local t = Player.get()
	
	canSpawnCannon = true
	
	for _,v in ipairs(NPC.get(751)) do
		canSpawnCannon = false
	end
	
	for _,v in ipairs(NPC.get()) do
	
		if v.forcedState == 0 then
			if v.y > -199760 - 32 and (v.x >= -199712 and v.x <= -199552) then
				if v.heldIndex == 0 then local n = Effect.spawn(249, v.x + v.width * 0.5, v.y + v.height * 0.5)
				n.x = v.x - ((n.width / 2) - v.width) - (v.width / 2)
				SFX.play("sm64_drop_into_course.wav") end
				v.x = -198656 + 160
				v.y = -200288 + 32
				if v.heldIndex == 0 then local n = Effect.spawn(249, v.x + v.width * 0.5, v.y + v.height * 0.5)
				n.x = v.x - ((n.width / 2) - v.width) - (v.width / 2) end
				v.direction = DIR_LEFT
				v.speedX = 10 * v.direction
				Routine.run(function() Routine.waitFrames(1) v.speedY = -11 end)
			end
			
			if canSpawnCannon and v.heldIndex == 0 and v.forcedState == 0 and not NPC.config[v.id].nogravity then
				if (v.x >= -200416 and v.x <= -200320) and ((v.y + v.height) >= -200000 + 16) and v.y <= -199936 then
					local n = NPC.spawn(751, -200368, -199968, player.section, false)
					n.data.npc = true
					n.data.passenger = v
					v.isProjectile = false
					v.speedX = 0
				end
			end
		end
	end
	
	for i=1,#t do
		local plr = t[i]
		
		if plr.deathTimer > 0 then
			plr.data.SecretVanishCourseLevelThingForBattleArena = nil
			plr.data.heldCannonNPCThing = nil
			plr.data.heldCannonNPCThingNPC = nil
		end
		
		if canSpawnCannon then
			if (plr.x >= -200416 and plr.x <= -200320) and (plr.y + plr.height) >= -200000 + 16 then
				local n = NPC.spawn(751, -200368, -199968, player.section, false)
				n.data.npc = false
				n.data.passenger = plr
				for _,v in NPC.iterate() do
					if v.heldIndex == plr.idx then
						plr.data.heldCannonNPCThingNPC = v
					end
				end
				plr.data.heldCannonNPCThing = plr:mem(0x154, FIELD_WORD)
			end
		end
		
		if plr.x >= -198560 and plr.y >= -200320 then
			plr.data.SecretVanishCourseLevelThingForBattleArena = 0
			plr.speedX = -14
		end
		
		if plr.y > -199760 - 32 then
			Effect.spawn(249, plr.x + plr.width * 0.5, plr.y + plr.height * 0.5)
			plr.x = -198656 + 160
			plr.y = -200288
			plr.speedX = -14
			Effect.spawn(249, plr.x + plr.width * 0.5, plr.y + plr.height * 0.5)
			SFX.play("sm64_drop_into_course.wav")
			plr.data.SecretVanishCourseLevelThingForBattleArena = 0
		end
		
		if plr.data.SecretVanishCourseLevelThingForBattleArena then
			plr.x = plr.x - 7
			plr.speedX = -7
			if plr.data.SecretVanishCourseLevelThingForBattleArena <= 8 then
				plr.speedY = -10
			end
			plr.data.SecretVanishCourseLevelThingForBattleArena = plr.data.SecretVanishCourseLevelThingForBattleArena + 1
			if plr.data.SecretVanishCourseLevelThingForBattleArena >= 48 then
				plr.data.SecretVanishCourseLevelThingForBattleArena = nil
				plr.speedX = -12
			end
		end
	end
end