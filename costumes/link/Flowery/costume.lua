
local goaltape = require("npcs/ai/goaltape")

local hasInitialized = false
local hasPlayedVictorySFX = false

local hurtSFX, deathSFX, blockSFX, powerupSFX, heartSFX, attackSFX, blockSFX, powerupSFX, fallingSFX, introSFX
local livesIMG

local costumeVictoryCommand

local battlePlayer
pcall(function() battlePlayer = require("scripts/battlePlayer") end)

local battleGeneral
pcall(function() battleGeneral = require("scripts/battleGeneral") end)

local battleMessages
pcall(function() battleMessages = require("scripts/battleMessages") end)	

local textFiles
pcall(function() textFiles = require("scripts/textFiles") end)	

local onlinePlay
pcall(function() 
	onlinePlay = require("scripts/onlinePlay") 
	costumeVictoryCommand = onlinePlay.createCommand("costumeVictory",onlinePlay.IMPORTANCE_MAJOR)

	function costumeVictoryCommand.onReceive(sourcePlayerIdx)
		SFX.play(RNG.irandomEntry{victory1SFX, victory2SFX})
		hasPlayedVictorySFX = true
	end
end)

local onlinePlayPlayers
pcall(function() onlinePlayPlayers = require("scripts/onlinePlay_players") end)	

local costume = {}

costume.playersList = {}

costume.laserID = 266
costume.laserConfig = {
	width = 16,
	height = 16,
	gfxwidth = 38,
	gfxheight = 42,
	gfxoffsetx = 0,
	gfxoffsety = 8,
	frames = 4,
	framespeed = 8,
	framestyle = 0,
}

costume.goaltapeColor = Color.fromHexRGBA(0x6AA84F)

goaltape.registerVictoryPose("Flowery",28,28) -- this allows the player to use a custom frame after getting a goal tape

local characterDeathEffects = {
	[CHARACTER_MARIO] = 3,
	[CHARACTER_LUIGI] = 5,
	[CHARACTER_PEACH] = 129,
	[CHARACTER_TOAD]  = 130,
	[CHARACTER_LINK]  = 134,
}

local laserPropertiesList = table.unmap(costume.laserConfig)
local oldLaserConfig = {}

local oldGoaltapeColor = goaltape.text.characterNames[CHARACTER_LINK].color

-- gets the filename within the costume's folder directory
local function getCostumeFilename(filename)
	return "costumes/link/Flowery/"..filename
end

function costume.onInit(p)
	-- If events have not been registered yet, do so
	Routine.run(function()
		-- using Routine.skip() to fix an error related to entering a level with the costume equipped beforehand not being able to find the SFX class
		while lunatime.tick() < 1 do
			Routine.skip()
		end
		
		table.insert(costume.playersList,p)
		
		if not hasInitialized then
			hurtSFX = SFX.open(getCostumeFilename("flowery-hit.ogg"))
			deathSFX = SFX.open(getCostumeFilename("flowery-death.ogg"))
			blockSFX = SFX.open(getCostumeFilename("flowery-shield.ogg"))
			powerupSFX = SFX.open(getCostumeFilename("flowery-powerup.ogg"))
			heartSFX = SFX.open(getCostumeFilename("flowery-heart.ogg"))
			attackSFX = SFX.open(getCostumeFilename("flowery-attack.ogg"))
			victory1SFX = SFX.open(getCostumeFilename("flowery-according-to-plant.ogg"))
			victory2SFX = SFX.open(getCostumeFilename("flowery-sorry-guys.wav"))
			fallingSFX = SFX.open(getCostumeFilename("flowery-falling.wav"))
			introSFX = SFX.open(getCostumeFilename("flowery-leaf-it-to-me.wav"))
			livesIMG = Graphics.loadImage(Misc.resolveFile(getCostumeFilename("hardcoded-33-3.png")))
			
			-- events to be registered if in battle arena
			if battlePlayer then
				function battlePlayer.onPlayerKillCustom(token,killedPlayer,culprit)
					if table.ifind(costume.playersList,killedPlayer) ~= nil and onlinePlayPlayers and onlinePlayPlayers.canMakeSound(p) then
						if p.y >= camera.y + camera.height then
							SFX.play(fallingSFX)
						else
							SFX.play(deathSFX)
						end
					end
				end
				
				function battlePlayer.onPlayerHarmCustom(token,hitPlayer,harmType,causeInfo)
					if table.ifind(costume.playersList,hitPlayer) ~= nil and onlinePlayPlayers and onlinePlayPlayers.canMakeSound(p) then
						SFX.play(hurtSFX)
					end
				
					if not causeInfo.playerIdx or causeInfo.playerIdx == hitPlayer.idx then return end
					if battlePlayer.playersAreOnSameTeam(hitPlayer.idx,causeInfo.playerIdx) then return end
					
					local culprit = Player(causeInfo.playerIdx)
					
					if causeInfo.cause == battlePlayer.HARM_CAUSE.PLAYER_SWORD and table.ifind(costume.playersList,culprit) ~= nil and onlinePlayPlayers.canMakeSound(culprit) then
						SFX.play(attackSFX)
					end
				end
				
				if table.ifind(costume.playersList,p) ~= nil and onlinePlayPlayers and onlinePlayPlayers.ownsPlayer(p) and Level.filename() ~= "Hub.lvlx" and lunatime.tick() == 1 then
					SFX.play(introSFX)
				end
				
				registerEvent(costume,"onTickEnd","onTickEndBattle")
				
			else 
				-- events to be registered if NOT in battle arena
				registerEvent(costume,"onTick")
				registerEvent(costume,"onDraw")
				registerEvent(costume,"onPlayerKill")
			end
			
			registerEvent(costume,"onPostNPCHarm")
			
			hasInitialized = true
		end
		
		if not battlePlayer then
			goaltape.text.characterNames.useCostumeName = true
			goaltape.text.characterNames[p.character].color = costume.goaltapeColor
			
			Audio.sounds[78].sfx = hurtSFX
			Audio.sounds[79].sfx = heartSFX
			Audio.sounds[83].sfx = powerupSFX
			Audio.sounds[85].sfx = blockSFX
			Audio.sounds[77].sfx = attackSFX
			
			Graphics.sprites.hardcoded["33-3"].img = livesIMG
		end
	end)
	
	-- Edit link's laser a little
	if costume.laserID ~= nil and (p.character == CHARACTER_LINK) then
		local config = NPC.config[costume.laserID]

		for _,name in ipairs(laserPropertiesList) do
			oldLaserConfig[name] = config[name]
			config[name] = costume.laserConfig[name]
		end
	end
	
end

function costume.onPostNPCHarm(v, harm, culprit)
	for _,p in ipairs(Player.get()) do
		if (Colliders.slash(p, v) or Colliders.downSlash(p, v)) and table.ifind(costume.playersList,p) ~= nil 
		and (not battlePlayer or battlePlayer.getPlayerIsActive(p))
		and (not onlinePlayPlayers or onlinePlayPlayers.canMakeSound(p)) then
			SFX.play(attackSFX)
		end
	end
end

function costume.onCleanup(p)
	local spot = table.ifind(costume.playersList,p)

	if spot ~= nil then
		table.remove(costume.playersList,spot)
	end
	
	-- Clean up the laser edit
	if costume.laserID ~= nil and (p.character == CHARACTER_LINK) then
		local config = NPC.config[costume.laserID]

		for _,name in ipairs(laserPropertiesList) do
			config[name] = oldLaserConfig[name] or config[name]
			oldLaserConfig[name] = nil
		end
	end
	
	if not battlePlayer then
		goaltape.text.characterNames.useCostumeName = false
		goaltape.text.characterNames[p.character].color = oldGoaltapeColor
		Audio.sounds[78].sfx = nil
		Audio.sounds[79].sfx = nil
		Audio.sounds[83].sfx = nil
		Audio.sounds[85].sfx = nil
		Audio.sounds[77].sfx = nil
		Graphics.sprites.hardcoded["33-3"].img = nil
	end
end

function costume.onTickEndBattle()
	if not battleMessages.victoryActive then return end
	if battleMessages.victoriousPlayerIdx <= 0 then return end
	
	if hasPlayedVictorySFX then return end
	
	local p = Player(battleMessages.victoriousPlayerIdx)
	
	if not onlinePlayPlayers.ownsPlayer(p) then return end
	
	if table.ifind(costume.playersList,p) == nil then return end
	
	if onlinePlay.currentMode ~= onlinePlay.MODE_OFFLINE and costumeVictoryCommand then
		costumeVictoryCommand:send(0)
	end
	SFX.play(RNG.irandomEntry{victory1SFX, victory2SFX})
	hasPlayedVictorySFX = true
end

function costume.onTick()
	if battlePlayer then return end
	if lunatime.tick() > 2 then return end
	for _,p in ipairs(Player.get()) do
		if p.character == CHARACTER_LINK and p:getCostume("Flowery") and lunatime.tick() == 2 then 
			SFX.play(introSFX) 
		end
	end
end

function costume.onDraw()
	-- Change death effects
	if costume.playersList[1] ~= nil then
		local deathEffectID = characterDeathEffects[costume.playersList[1].character]

		for _,e in ipairs(Effect.get(deathEffectID)) do
			e.animationFrame = -999

			local image = Graphics.sprites.effect[e.id].img

			local width = image.width
			local height = image.height/2

			local frame = math.max(math.sign(e.speedX), 0)

			Graphics.drawImageToSceneWP(image, e.x + e.width*0.5 - width*0.5,e.y + e.height*0.5 - height*0.5, 0,frame*height, width,height, -5)
		end
	end
end

function costume.onPlayerKill(token,p)
	if table.ifind(costume.playersList,p) ~= nil then
		if p.y >= camera.y + camera.height then
			SFX.play(fallingSFX)
		else
			SFX.play(deathSFX)
		end
	end
end


return costume
