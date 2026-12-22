local spawnzones = require("spawnzones")
local coyotetime = require("coyotetime")
local lineguide = require("lineguide")
local battleTimer = require("scripts/battleTimer")
local onlinePlay = require("scripts/onlinePlay")
local finalTime = onlinePlay.createVariable("finalTime","uint16",true,0)
local bros = {765, 766}

lineguide.registerNpcs(79)
lineguide.properties[79] = {lineSpeed = 8, jumpSpeed = 8, useHiddenLines = true, activeByDefault = false, activateOnStanding = true}

lineguide.registerNpcs(80)
lineguide.properties[80] = {lineSpeed = 4, jumpSpeed = 4, useHiddenLines = true, activeByDefault = false, activateOnStanding = true}

function onStart()
	finalTime = 0
end

function onTick()
	for _,v in ipairs(NPC.get()) do
		if v.collidesBlockBottom then
			if (v.id == 79 or v.id == 80 or v.id == 83) and (v.speedX ~= 0 or v.speedY ~= 0) then
				v:kill(9)
				SFX.play("plok_big_death.ogg")
				Effect.spawn(790, v.x, v.y - 16)
			end
		end
	end
	
	 if battleTimer.isActive and battleTimer.secondsLeft <= 60 and finalTime == 0 then
		finalTime = 1
		battleMessages.spawnStatusMessage("RACE AGAINST TIME!", Color.yellow)
		for _,n in ipairs(NPC.get(bros)) do
			return
		end
		Audio.MusicChange(player.section, "Ploktastic/Plok - Bonus Level.spc|0;g=3;e0", 0)
	 end
end