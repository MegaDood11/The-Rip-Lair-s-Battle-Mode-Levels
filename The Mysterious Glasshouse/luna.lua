local battleTimer = require("scripts/battleTimer")
local battleGeneral = require("scripts/battleGeneral")
local battleMessages = require("scripts/battleMessages")
local battlePlayer = require("scripts/battlePlayer")
local onlinePlay = require("scripts/onlinePlay")

local easing = require("ext/easing")
local effectconfig = require("game/effectconfig")
local tripple = require("a2xt_tripple") -- used for the ring-a-ding shader

-- IT'S HAPPY HOUR! the code

local happyHourTime
local pinchMusicTime = 50 -- time for when the pinch mode music should play during happy hour

local hh1 = Graphics.loadImageResolved("The Mysterious Glasshouse/hhText1.png")
local hh2 = Graphics.loadImageResolved("The Mysterious Glasshouse/hhText2.png")
local hh3 = Graphics.loadImageResolved("The Mysterious Glasshouse/hhText3.png")

-- Synced stuff

local shouldFade = onlinePlay.createVariable("shouldFade", "uint16", true, 0)
local itsHappyHour = onlinePlay.createVariable("itsHappyHour", "uint16", true, 0)
local happyAnimStarted = onlinePlay.createVariable("happyAnimStarted", "uint16", true, 0)
local happyHourAnim = onlinePlay.createVariable("happyHourAnim", "table", true, {})
local lerp = onlinePlay.createVariable("lerp", "sint16", true, 0)
local doAnnieVoice = onlinePlay.createVariable("doAnnieVoice", "uint16", true, RNG.randomInt(1, 3))
local hhlerp1, hhlerp2, hhlerp3 = onlinePlay.createVariable("hhlerp1", "sint16", true, 0), onlinePlay.createVariable("hhlerp2", "sint16", true, 0), onlinePlay.createVariable("hhlerp3", "sint16", true, 0)
local hhOff1, hhOff2, hhOff3 = onlinePlay.createVariable("hhOff1", "Vector2", true, vector(0, 0)), onlinePlay.createVariable("hhOff2", "Vector2", true, vector(0, 0)), onlinePlay.createVariable("hhOff3", "Vector2", true, vector(0, 0))
local hhSpeed1, hhSpeed2, hhSpeed3 = onlinePlay.createVariable("hhSpeed1", "Vector2", true, vector(0, 0)), onlinePlay.createVariable("hhSpeed2", "Vector2", true, vector(0, 0)), onlinePlay.createVariable("hhSpeed3", "Vector2", true, vector(0, 0))
local hhAng1, hhAng2, hhAng3 = onlinePlay.createVariable("hhAng1", "sint16", true, 0), onlinePlay.createVariable("hhAng2", "sint16", true, 0), onlinePlay.createVariable("hhAng3", "sint16", true, 0)
local hhRot1, hhRot2, hhRot3 = onlinePlay.createVariable("hhRot1", "sint16", true, 0), onlinePlay.createVariable("hhRot2", "sint16", true, 0), onlinePlay.createVariable("hhRot3", "sint16", true, 0)
local hhTimer = onlinePlay.createVariable("hhTimer", "sint16", true, 0)

function onStart() -- happy hour starts when the timer hits half of what it was set to
	happyHourTime = (battleTimer.secondsLeft * 0.5)
end

function battleGeneral.musicShouldBeSpedUp()
	if not battleTimer.isActive then return end

	-- Music stuff

	if battleTimer.secondsLeft == (happyHourTime + 4) then
		Audio.MusicFadeOut(0, 4000)
	elseif battleTimer.secondsLeft == happyHourTime then
		Audio.MusicChange(0, "The Mysterious Glasshouse/mu_happyhour.ogg", 1)
		shouldFade.value = 1

		if happyAnimStarted.value ~= 1 then
			SFX.play(Misc.resolveSoundFile("The Mysterious Glasshouse/sn_spiritTimer.wav"), 0.75)
			happyAnimStarted.value = 1

			happyHourAnim = Routine.run(function()
				if doAnnieVoice.value == 1 then
					Routine.waitFrames(35)

					SFX.play(Misc.resolveSoundFile("The Mysterious Glasshouse/sn_annieVoice_happyHour.wav"), 0.65)
					hhlerp1.value = 1

					Routine.waitFrames(40)
					hhlerp2.value = 1

					Routine.waitFrames(30)
					hhlerp3.value = 1
				else
					Routine.waitFrames(35)

					SFX.play(Misc.resolveSoundFile("The Mysterious Glasshouse/sn_antonVoice_happyhour.wav"), 0.5)
					hhlerp1.value = 1

					Routine.waitFrames(20)
					hhlerp2.value = 1

					Routine.waitFrames(30)
					hhlerp3.value = 1
				end

				Routine.waitFrames(45)

				if itsHappyHour.value ~= 1 then
					hhSpeed1.value, hhSpeed2.value, hhSpeed3.value = vector(RNG.random(-1, 6), RNG.random(-1, 3)), vector(RNG.random(-5, 5), RNG.random(-1, 3)), vector(RNG.random(-6, 1), RNG.random(-1, 3))
					hhRot1.value, hhRot2.value, hhRot3.value = RNG.random(-10, 10), RNG.random(-10, 10), RNG.random(-10, 10)

					-- Let's flood the sh*t outta the stage
					SFX.play("The Mysterious Glasshouse/sn_sewerWaterFill.wav")
					Layer.get("Water"):show(true)
					Layer.get("Water"):setSpeedY(-3.2)

					-- clear out some of the mozzies for big ugly fish
        				for _,n in NPC.iterate({752}) do
						if n.layerName == "Mozzies" and n.isValid and n.despawnTimer > 0 and not n.isHidden then
							local e = Effect.spawn(754, n.x + n.width * 0.5, n.y + n.height * 0.5)
							e.speedX = 0
							e.speedY = 0
                					e.x = e.x - e.width * 0.5
							e.y = e.y - e.height * 0.5
						end
					end

					Layer.get("Mozzies"):hide(true)
					itsHappyHour.value = 1
				end

				Routine.wait(4.2)

				Layer.get("Water"):setSpeedY(0)
				SFX.play("The Mysterious Glasshouse/sn_waterwheel_mechanismStop.wav") 

				Routine.wait(1)

				Layer.get("Fish"):show(true)
			end)
		end
	elseif shouldFade.value == 1 then
		if battleTimer.secondsLeft == (pinchMusicTime + 2) then
			Audio.MusicFadeOut(0, 2500)
		elseif battleTimer.secondsLeft == pinchMusicTime then
			Audio.MusicChange(0, "The Mysterious Glasshouse/mu_happyhourEnds.ogg", 1)
		end
	end

	return false
end

function onDraw()
	if happyAnimStarted.value == 1 then
		-- Draw the text
		lerp.value = math.min(lerp.value + (1/30), 1)

		hhlerp1.value = math.max(0, hhlerp1.value - 1/40)
		hhlerp2.value = math.max(0, hhlerp2.value - 1/40)
		hhlerp3.value = math.max(0, hhlerp3.value - 1/40)

		local startRot = math.lerp(-360, 0, lerp.value)
		local scale1 = easing.outQuad(1 - hhlerp1.value, 1, (hhlerp1.value * 2)* 0.65, 1)
		local scale2 = easing.outQuad(1 - hhlerp2.value, 1, (hhlerp2.value * 2)* 0.65, 1)
		local scale3 = easing.outQuad(1 - hhlerp3.value, 1, (hhlerp3.value * 2)* 0.65, 1)

        	Graphics.drawBox{
	    		texture = hh1,
	    		x = 160 + hhOff1.value.x,
	    		y = 136 + hhOff1.value.y,
	    		width = (hh1.width * lerp.value) * scale1,
	    		height = (hh1.height * lerp.value) * scale1,
			rotation = startRot + hhAng1.value,
	    		centered = true,
	    		priority = 5,
        	}

        	Graphics.drawBox{
	    		texture = hh2,
	    		x = 298 + hhOff2.value.x,
	    		y = 136 + hhOff2.value.y,
	    		width = (hh2.width * lerp.value) * scale2,
	    		height = (hh2.height * lerp.value) * scale2,
			rotation = startRot + hhAng2.value,
	    		centered = true,
	    		priority = 5,
        	}

        	Graphics.drawBox{
	    		texture = hh3,
	    		x = 544 + hhOff3.value.x,
	    		y = 136 + hhOff3.value.y,
	    		width = (hh3.width * lerp.value) * scale3,
	    		height = (hh3.height * lerp.value) * scale3,
			rotation = startRot + hhAng3.value,
	    		centered = true,
	    		priority = 5,
        	}
	end

	if itsHappyHour.value == 1 then
	        if Misc.isPaused() then
			Audio.MusicPause()
			Audio.SeizeStream(-1)
	        else
			if not battleMessages.victoryActive then
				Audio.MusicResume()
				Audio.ReleaseStream(-1)
			end

			Defines.earthquake = math.max(Defines.earthquake, RNG.random(0, 2))
	        end
	end
end

-- Make some blocks have a chance to drop a chip when broken

local blocksThatDropChips = {998, 999, 1000}
local friendlyChips = {}

function onPostBlockRemove(v)
	if not v.isValid or v.isHidden or v:mem(0x5A, FIELD_BOOL) then return end
	if not table.contains(blocksThatDropChips, v.id) then return end

	if RNG.randomInt(1, 3) ~= 1 then return end

	for i = 1, 4 do
		local e = Effect.spawn(74, v.x + v.width * 0.5, v.y + v.height * 0.5)
		e.speedX = ({-2, -2, 2, 2})[i]
		e.speedY = ({-3, 3, -3, 3})[i]
                e.x = e.x - e.width * 0.5
		e.y = e.y - e.height * 0.5
	end

	local n = NPC.spawn(10, v.x+(v.width*0.5), v.y+(v.height*0.5))
        n.layerName = "Spawned NPCs"
	n.speedX = RNG.random(-4, 4)
	n.speedY = RNG.random(-6, -15)
	n.ai1 = 1
	n.friendly = true
	table.insert(friendlyChips, n)
end

local runningSFXs = {}
local stalkSFX = nil
local boxSFX = nil

function onTickEnd()
	-- some chips only become tangible after they've first hit the ground
	for i=#friendlyChips, 1, -1 do
		local v = friendlyChips[i]
		if v.isValid and v.friendly then
			if v.collidesBlockBottom then
				v.friendly = false
				table.remove(friendlyChips, i)
			end
		else
			table.remove(friendlyChips, i)
		end
	end

	if itsHappyHour.value == 1 then
		hhOff1.value, hhOff2.value, hhOff3.value = hhOff1.value + hhSpeed1.value, hhOff2.value + hhSpeed2.value, hhOff3.value + hhSpeed3.value
		hhAng1.value, hhAng2.value, hhAng3.value = hhAng1.value + hhRot1.value, hhAng2.value + hhRot2.value, hhAng3.value + hhRot3.value
		hhSpeed1.value.y, hhSpeed2.value.y, hhSpeed3.value.y = hhSpeed1.value.y + 0.25, hhSpeed2.value.y + 0.25, hhSpeed3.value.y + 0.25

		if RNG.randomInt(1, 40) == 1 then
			hhSpeed1.value = vector(RNG.random(-5, 5), RNG.random(-8, 3))
			hhRot1.value = RNG.random(-10, 10)
		end

		if RNG.randomInt(1, 40) == 1 then
			hhSpeed2.value = vector(RNG.random(-5, 5), RNG.random(-8, 3))
			hhRot2.value = RNG.random(-10, 10)
		end

		if RNG.randomInt(1, 40) == 1 then
			hhSpeed3.value = vector(RNG.random(-5, 5), RNG.random(-8, 3))
			hhRot3.value = RNG.random(-10, 10)
		end

		-- clear out some of the trees at the bottom of the stage to make room for water, with satisfying effects
		hhTimer.value = hhTimer.value + 1
		if hhTimer.value % 12 == 0 and (RNG.randomInt(1, 2) == 1 or hhTimer.value >= lunatime.toTicks(3.75)) then
			for _,bgo in ipairs(BGO.get({798, 799, 800, 801, 802, 803, 804, 805, 806, 807, 808, 809, 810, 811, 812, 813, 814, 815, 816, 817, 818, 819, 820, 821, 822, 823, 824, 825})) do
				if bgo.layerName == "Bottom stalks" and not bgo.isHidden and (RNG.randomInt(1, 5) == 1 or hhTimer.value >= lunatime.toTicks(4)) then
					local e = Effect.spawn(75, bgo.x + (bgo.width / 2), bgo.y + (bgo.height / 2))
               	 			e.x, e.y = e.x - e.width * 0.5, e.y - e.height * 0.5

        				Effect.spawn(759, bgo.x + (bgo.width / 2), bgo.y + (bgo.height / 2))
        				bgo.isHidden = true

					if stalkSFX and stalkSFX.isValid then stalkSFX:stop() end
	        			stalkSFX = SFX.create{
		        			x = bgo.x + (bgo.width / 2),
		        			y = bgo.y + (bgo.height / 2),
		        			sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_supportBreak.wav"),
                        			play = true,
                        			loops = 1,
		        			falloffRadius = 1200,
						source = SFX.SOURCE_CIRCLE,
		        			sourceRadius = 256,
	        			}
				end
			end

			for _,v in ipairs(Block.get({8, 572, 751, 752, 753, 754, 755, 756, 757, 758, 759, 760, 761, 762, 763})) do
				if v.layerName == "Bottom stalks" and not v.isHidden then
					Effect.spawn(753, v.x+RNG.random(0,v.width), v.y+RNG.random(0,v.height),  RNG.randomInt(1,4))

					if boxSFX and boxSFX.isValid then boxSFX:stop() end
	        			boxSFX = SFX.create{
		        			x = v.x + v.width*0.5,
		        			y = v.y + v.height*0.5,
		        			sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_smack.wav"),
                        			play = true,
                        			loops = 1,
		        			parent = v,
		        			falloffRadius = 1200,
						source = SFX.SOURCE_CIRCLE,
		        			sourceRadius = 256,
	        			}

					if RNG.randomInt(1, 8) == 1 or hhTimer.value >= lunatime.toTicks(4) then
						Effect.spawn(759, v.x + (v.width / 2), v.y + (v.height / 2))
						v.isHidden = true
					end
				end
			end
		end

		-- Change the spawn points of players 1-3 so fish can't spawn kill

		local startingCoords1 = battlePlayer.getStartPoint(1)
		local startingCoords2 = battlePlayer.getStartPoint(2)
		local startingCoords3 = battlePlayer.getStartPoint(3)

		startingCoords1.x = -199440 + 16
		startingCoords1.y = -200992 + 64
		startingCoords2.x = -199632 + 16
		startingCoords2.y = -201312 + 64
		startingCoords3.x = -199664 + 16
		startingCoords3.y = -202016 + 64
	end

	-- always have the big two loaded

        for _,n in ipairs(NPC.get({759, 769})) do
		if n:mem(0x124,FIELD_BOOL) then
			n:mem(0x12A, FIELD_WORD, 180)
		elseif n:mem(0x12A, FIELD_WORD) == -1 then
			n:mem(0x124,FIELD_BOOL, true)
			n:mem(0x12A, FIELD_WORD, 180)
		end
        end

	-- this handles the running SFX loop for ballbusters

        for _,n in ipairs(NPC.get()) do
		if n.isValid and n.despawnTimer > 0 and not n.isHidden and (n.data.state and n.data.state == 2) and n.id == 757 then
			if not runningSFXs[n] then
	        		runningSFXs[n] = SFX.create{
		        		x = n.centerX,
		        		y = n.centerY,
		        		sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_ballbuster_run.wav"),
                        		play = true,
                        		loops = 0,
		        		parent = n,
		        		falloffRadius = 782,
					source = SFX.SOURCE_CIRCLE,
		        		sourceRadius = 156,
	        		}
			end
		else
			if runningSFXs[n] and runningSFXs[n].isValid then 
				runningSFXs[n]:destroy()
				runningSFXs[n] = nil
			end
		end
	end
end

-- All of the effect handling (a lot)

effectconfig.defaults.ANTONBLAST_ENEMY = {
	onTick = "ANTONBLAST_ENEMY_GIBS",
	onDeath = "ANTONBLAST_ENEMY_DEATH",
	lifetime = 500,
	speedX = {-1, 1},
	speedY = -6,
	gravity = 0.26,
	maxSpeedY = 12,
	priority = -45,
}

function effectconfig.onTick.ANTONBLAST_A(v)
   	if v.speedY > 0 then
		v.xScale = math.min(v.xScale + 0.075, 1)
		v.yScale = math.min(v.yScale + 0.075, 1)
	elseif v.speedY < 0 then
		v.xScale = math.max(v.xScale - 0.075, 0)
		v.yScale = math.max(v.yScale - 0.075, 0)

		if v.xScale <= 0 or v.yScale <= 0 then
			v:kill()
		end
	end
end

local maximumScale = {}
local scalingSpeed = {}

function effectconfig.onTick.ANTONBLAST_SHARD(v)
	if not maximumScale[v] then maximumScale[v] = RNG.random(1, 1.75) end
	if not scalingSpeed[v] then scalingSpeed[v] = RNG.random(0.001, 0.05) end

	if maximumScale[v] and scalingSpeed[v] then
		v.xScale = math.min(v.xScale + scalingSpeed[v], maximumScale[v])
		v.yScale = math.min(v.yScale + scalingSpeed[v], maximumScale[v])
	end
end

local antonEnemyExplosion = Explosion.register(64, nil, nil, false, true)

local explodeSFX = {
	Misc.resolveSoundFile("The Mysterious Glasshouse/sn_explosion3.wav"),
	Misc.resolveSoundFile("The Mysterious Glasshouse/sn_explosion4.wav"),
	Misc.resolveSoundFile("The Mysterious Glasshouse/sn_explosion5.wav"),
	Misc.resolveSoundFile("The Mysterious Glasshouse/sn_explosion6.wav"),
	Misc.resolveSoundFile("The Mysterious Glasshouse/sn_hateCrate.wav"),
	Misc.resolveSoundFile("The Mysterious Glasshouse/sn_hateCrate2.wav"),
}

function onPostExplosion(e, plyr)
	if e.id == antonEnemyExplosion then
		local thud = SFX.create{
			x = e.x,
			y = e.y,
			falloffRadius = 2048,
			sound = RNG.irandomEntry(explodeSFX),
			source = SFX.SOURCE_CIRCLE,
			sourceRadius = 96,
			play = true,
			loops = 1,
		}

		Effect.spawn(752, e.x, e.y)
		Defines.earthquake = math.max(Defines.earthquake, 5)
	end
end

function effectconfig.onTick.DANTON_DIED(v)
    	if v.timer == v.lifetime-1 then
		Effect.spawn(753, v.x+RNG.random(0,v.width), v.y+RNG.random(0,v.height),  RNG.randomInt(1,4))
	        local smack = SFX.create{
		        x = v.x + v.width*0.5,
		        y = v.y + v.height*0.5,
		        sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_smack.wav"),
                        play = true,
                        loops = 1,
		        parent = v,
		        falloffRadius = 1200,
			source = SFX.SOURCE_CIRCLE,
		        sourceRadius = 256,
	        }

		for i = 1, RNG.randomInt(1, 10) do
	        	local n = NPC.spawn(10, v.x+(v.width*0.5), v.y+(v.height*0.5))
                	n.layerName = "Spawned NPCs"
	        	n.speedX = RNG.random(-6, 6)
	        	n.speedY = RNG.random(-8, -20)
			n.ai1 = 1
			n.noblockcollision = true
		end

		if RNG.randomInt(1, 100) == 1 then -- :)
	        	local AAA = SFX.create{
		        	x = v.x + v.width*0.5,
		        	y = v.y + v.height*0.5,
		        	sound = Misc.resolveSoundFile("The Mysterious Glasshouse/wegaAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA.ogg"),
                        	play = true,
                        	loops = 1,
		        	parent = v,
		        	falloffRadius = 1200,
				source = SFX.SOURCE_CIRCLE,
		        	sourceRadius = 256,
	        	}
		else
	        	local AAA = SFX.create{
		        	x = v.x + v.width*0.5,
		        	y = v.y + v.height*0.5,
		        	sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_dantonVoice_scream.wav"),
                        	play = true,
                        	loops = 1,
		        	parent = v,
		        	falloffRadius = 1200,
				source = SFX.SOURCE_CIRCLE,
		        	sourceRadius = 256,
	        	}
		end
    	end

	if RNG.randomInt(1, 16) == 1 then
		Effect.spawn(753, v.x+RNG.random(0,v.width), v.y+RNG.random(0,v.height),  RNG.randomInt(1,4))
	        local smack = SFX.create{
		        x = v.x + v.width*0.5,
		        y = v.y + v.height*0.5,
		        sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_smack.wav"),
                        play = true,
                        loops = 1,
		        parent = v,
		        falloffRadius = 1200,
			volume = 0.675,
			source = SFX.SOURCE_CIRCLE,
		        sourceRadius = 256,
	        }
	end
end

local expBlacklist = {}
local sfxFX = {}

local sfxRegistery = { -- list of SFX to play for dying enemies
	[754] = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_falling.wav"),
	[755] = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_pippoDeath.wav"),
	[756] = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_frog_die.wav"),
	[757] = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_ballbusterScream.wav")
}

local function silenceSounds(v)
	if sfxFX[v] and sfxFX[v].isValid then 
		sfxFX[v]:stop()
	end
end

local function baseLogic(v)
    	if v.timer == v.lifetime-1 then
		if v.speedX ~= 0 then
        		v.speedX = -9 * v.direction
		end

		Effect.spawn(753, v.x+RNG.random(0,v.width), v.y+RNG.random(0,v.height),  RNG.randomInt(1,4))
	        local smack = SFX.create{
		        x = v.x + v.width*0.5,
		        y = v.y + v.height*0.5,
		        sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_smack.wav"),
                        play = true,
                        loops = 1,
		        parent = v,
		        falloffRadius = 420,
			source = SFX.SOURCE_CIRCLE,
		        sourceRadius = 96,
	        }

		silenceSounds(v)
		if sfxRegistery[v.id] then
			sfxFX[v] = SFX.create{
				x = v.x,
				y = v.y,
				falloffRadius = 512,
				sound = sfxRegistery[v.id],
				source = SFX.SOURCE_CIRCLE,
				sourceRadius = 96,
				play = true,
				loops = 1,
			}
		end
    	end

	if not expBlacklist[v] then
		expBlacklist[v] = Player.getNearest(v.x+(v.width*0.5), v.y+(v.height*0.5)).idx 
		-- get the nearest player and they'll be immune to the explosions the effect makes
		-- very scuffed solution but it's the best I can think of
	end

	if v.timer % 6 == 0 then
		Effect.spawn(751, v.x+(v.width*0.5), v.y+(v.height*0.5))
	end

        local hit = false

	local function solidNPCFilter(v) -- Filter for Colliders.getColliding to only return NPCs that are solid to NPCs
    		return (not v.isGenerator and not v.isHidden and not v.friendly and ((NPC.config[v.id] and NPC.config[v.id].npcblock) or (NPC.HITTABLE_MAP[v.id] and not NPC.POWERUP_MAP[v.id] and not NPC.COLLECTIBLE_MAP[v.id])))
	end

        -- Account for blocks
        for _,w in ipairs(Colliders.getColliding{a = Colliders.Box(v.x+(v.width*0.125), v.y+(v.height*0.125), v.width*0.75, v.height*0.75), btype = Colliders.BLOCK}) do
		if not w.isHidden and not w:mem(0x5A, FIELD_BOOL) then
            		hit = true
		end
        end
        
        -- Account for NPCs
        hit = hit or (#Colliders.getColliding{a = Colliders.Box(v.x+(v.width*0.125), v.y+(v.height*0.125), v.width*0.75, v.height*0.75), btype = Colliders.NPC, filter = solidNPCFilter} > 0)

        if hit then -- when colliding
		if expBlacklist[v] then
			Explosion.create(v.x+(v.width*0.5), v.y+(v.height*0.5), antonEnemyExplosion, expBlacklist[v])
		end

		-- spawn a chip but only sometimes
		if RNG.randomInt (1, 3) == 1 then
	        	local n = NPC.spawn(10, v.x+(v.width*0.5), v.y+(v.height*0.5))
                	n.layerName = "Spawned NPCs"
	        	n.speedX = RNG.random(-4, 4)
	        	n.speedY = RNG.random(-6, -15)
			n.ai1 = 1
		end

		v:kill()
	end
end

function effectconfig.onDeath.ANTONBLAST_ENEMY_DEATH(v)
	silenceSounds(v)
end

function effectconfig.onTick.ANTONBLAST_ENEMY_GIBS(v)
	v.animationFrame = math.min(v.frames - 1, math.floor((v.lifetime - v.timer) / v.framespeed))
	baseLogic(v)
end

function effectconfig.onTick.ANTON_MOZZIE(v)
	if v.animationFrame >= 8 then
		v.animationFrame = 5
	end

	baseLogic(v)
end

-- that's a lot of code