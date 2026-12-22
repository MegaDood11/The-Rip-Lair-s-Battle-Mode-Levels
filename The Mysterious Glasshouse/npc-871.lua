--NPCManager is required for setting basic NPC properties
local npcManager = require("npcManager")
local npcutils = require("npcs/npcutils")

local battlePlayer = require("scripts/battlePlayer")
local onlinePlayNPC = require("scripts/onlinePlay_npc")

--Create the library table
local sampleNPC = {}
--NPC_ID is dynamic based on the name of the library file
local npcID = NPC_ID

--Defines NPC config for our NPC. You can remove superfluous definitions.
local sampleNPCSettings = {
	id = npcID,
	--Sprite size
	gfxheight = 222,
	gfxwidth = 276,
	--Hitbox size. Bottom-center-bound to sprite size.
	width = 112,
	height = 32,
	--Sprite offset from hitbox for adjusting hitbox anchor on sprite.
	gfxoffsetx = 0,
	gfxoffsety = 8,
	--Frameloop-related
	frames = 34,
	framestyle = 0,
	framespeed = 8, --# frames between frame change
	--Collision-related
	npcblock = false,
	npcblocktop = true, --Misnomer, affects whether thrown NPCs bounce off the NPC.
	playerblock = false,
	playerblocktop = true, --Also handles other NPCs walking atop this NPC.

	nohurt=true,
	nogravity = true,
	noblockcollision = true,
	nofireball = true,
	noiceball = true,
	noyoshi= true,
	nowaterphysics = true,
	--Various interactions
	jumphurt = true, --If true, spiny-like
	spinjumpsafe = false, --If true, prevents player hurt when spinjumping
	harmlessgrab = false, --Held NPC hurts other NPCs if false
	harmlessthrown = false, --Thrown NPC hurts other NPCs if false

	grabside=false,
	grabtop=false,
	notcointransformable = true,
}

--Applies NPC settings
npcManager.setNpcSettings(sampleNPCSettings)

npcManager.registerDefines(npcID, {NPC.UNHITTABLE})

--Register events
function sampleNPC.onInitAPI()
	npcManager.registerEvent(npcID, sampleNPC, "onTickEndNPC")
	npcManager.registerEvent(npcID, sampleNPC, "onDrawNPC")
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

function sampleNPC.onDrawNPC(v)
	if v.despawnTimer <= 0 or v.isHidden then return end

	npcutils.drawNPC(v,{priority = -75})
	npcutils.hideNPC(v)
end

onlinePlayNPC.onlineHandlingConfig[npcID] = {
	getExtraData = function(v)
		local data = v.data
		if not data.initialized then
			return nil
		end

		return {
			chewSFX = data.chewSFX,
			targetPlayer = data.targetPlayer
		}
	end,
	setExtraData = function(v, receivedData)
		local data = v.data
		if not data.initialized then
			return nil
		end

		data.chewSFX = receivedData.chewSFX
		data.targetPlayer = receivedData.targetPlayer
	end,
}

function sampleNPC.onTickEndNPC(v)
	if Defines.levelFreeze then return end
	
	local data = v.data
	
	v.speedX = 0
	v.speedY = 0
	if not data.targetPlayer then data.targetPlayer = 0 end
	
	--Detect if a player's on top
	for _,p in ipairs(Player.get()) do
		if (p.standingNPC ~= nil and p.standingNPC.idx == v.idx and p.deathTimer == 0 and battlePlayer.getPlayerIsActive(p)) then
			if v.ai1 == 0 then
				v.ai1 = v.ai1 + 1
			end

			break
		end
	end

	for k, n in ipairs(NPC.getIntersecting(v.x, v.y - 1, v.x + v.width, v.y)) do
		if n.collidesBlockBottom and v.y >= n.y + n.height and n.id ~= v.id and n.idx ~= v.idx and n.isValid and n.despawnTimer > 0 and not n.isHidden and n.heldIndex == 0 and n.forcedState == 0 then
			if v.ai1 == 0 then
				v.ai1 = v.ai1 + 1
			end

			break
		end
	end
	
	if v.ai1 ~= 0 then
		v.ai1 = v.ai1 + 1
		v.ai2 = v.ai2 + 1
	else
		v.ai2 = 0
	end
	
	v.animationFrame = 0
	
	--Begin the closing animation
	if v.ai1 > 0 and v.ai1 <= 32 then
		v.animationFrame = math.floor(v.ai2 / 8) % 4 + 1
	elseif v.ai1 > 32 and v.ai1 <= 65 then
		if v.ai1 == (32 + 1) then v.ai2 = 0 end
		v.animationFrame = math.floor((v.ai2 / 4)) % 2 + 5
	elseif v.ai1 > 65 and v.ai1 <= 95 then
		if v.ai1 == (65 + 1) then v.ai2 = 0 end
		v.animationFrame = math.floor((v.ai2 / 6)) % 5 + 7
	elseif v.ai1 > 95 then
		v.animationFrame = 12
	end
	
	if v.ai1 == 77 then
	        SFX.create{
		        x = v.centerX,
		        y = v.centerY,
		       	sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_bert_biteMiss.wav"),
                        play = true,
                        loops = 1,
		        parent = v,
		        falloffRadius = 512,
			source = SFX.SOURCE_CIRCLE,
		        sourceRadius = 128,
	        }

		for k, n in ipairs(NPC.getIntersecting(v.x + 12, v.y - 56, v.right - 12, v.y)) do
			if n.id ~= v.id and n.idx ~= v.idx and n.isValid and n.despawnTimer > 0 and not n.isHidden and n.heldIndex == 0 and n.forcedState == 0 and n.id ~= 769 and n.id ~= 759 then
				onlinePlayNPC.forceKillNPC(n, 9)
				v.ai3 = 1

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
			end
		end
	end

	if v.ai3 == 1 and (v.ai1 > 178 and v.ai1 <= 280) then
		if v.ai1 == (178 + 1) then 
	        	data.chewSFX = SFX.create{
		        	x = v.centerX,
		        	y = v.centerY,
		       		sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_bert_chew.wav"),
                        	play = true,
                        	loops = 1,
		        	parent = v,
		        	falloffRadius = 512,
				source = SFX.SOURCE_CIRCLE,
		        	sourceRadius = 128,
	        	}

			v.ai2 = 0 
		end
		v.animationFrame = math.floor((v.ai2 / 6)) % 17 + 14
	end

	if v.ai1 > 280 then 
		if v.ai1 == (280 + 1) then 
			v.ai2 = 0 

			if v.ai3 == 1 then
				if data.chewSFX and data.chewSFX.isValid then 
					data.chewSFX:stop()
				end

	        		SFX.create{
		        		x = v.centerX,
		        		y = v.centerY,
		       			sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_bert_swallow.wav"),
                        		play = true,
                        		loops = 1,
		        		parent = v,
		        		falloffRadius = 512,
					source = SFX.SOURCE_CIRCLE,
		        		sourceRadius = 128,
	        		}
			end
		end
		v.animationFrame = math.floor((v.ai2 / 8)) % 4 + 30

		if v.ai1 > 302 then 
			v.ai1 = 0
			v.ai3 = 0
		end
	end

	if v.ai1 >= 77 then
		if data.targetPlayer > 0 then
			local p = Player(data.targetPlayer)
			p.x = approach(p.x, v.centerX - (p.width / 2), 2.5)
			p.y = approach(p.y, v.y - (v.height * 2), 2.5)

			if v.ai1 < 280 then
				p.forcedState = FORCEDSTATE_BOSSBASS
				p.frame = -50 * p.direction

				if p.holdingNPC and p.holdingNPC.isValid then
					onlinePlayNPC.forceKillNPC(p.holdingNPC, 9)
				end
			else
				p.forcedState = 0
				p.speedX, p.speedY = 0, 0
			end
				
			if v.ai1 >= 280 then
				Player(data.targetPlayer):harm()
				data.targetPlayer = 0
			end
		end
	end
	

	if v.ai1 >= 77 and v.ai1 <= 280 then
		for k, plr in ipairs(Player.getIntersecting(v.x + 12, v.y - 56, v.right - 12, v.y)) do
			if plr.forcedState == 0 and plr.deathTimer == 0 and battlePlayer.getPlayerIsActive(plr) then
				if v.ai1 == 77 and data.targetPlayer == 0 and not plr.inClearPipe and not plr.inLaunchBarrel and plr.hasStarman == false and plr.isMega == false then
					data.targetPlayer = plr.idx
					if plr.holdingNPC and plr.holdingNPC.isValid then
						onlinePlayNPC.forceKillNPC(plr.holdingNPC, 9)
					end
					v.ai3 = 1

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
				end

				--Try to repel players who touch it
				if plr.centerX < v.centerX then
					plr.speedX = -2
				else
					plr.speedX = 2
				end

				if plr.speedY > 1 then
					plr.speedY = -5.5
				end
			end
		end
	end
end

--Gotta return the library table!
return sampleNPC