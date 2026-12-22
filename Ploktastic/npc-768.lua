--NPCManager is required for setting basic NPC properties
local npcManager = require("npcManager")
local easing = require("ext/easing")
local npcutils = require("npcs/npcutils")
local onlinePlayNPC = require("scripts/onlinePlay_npc")
local battleMessages = require("scripts/battleMessages")
local bell = require("bobbinsBell")

local onlinePlay = require("scripts/onlinePlay")
local bobbinsSpawn = onlinePlay.createVariable("bobbinsSpawn","uint16",true,0)

--Create the library table
local sampleNPC = {}
--NPC_ID is dynamic based on the name of the library file
local npcID = NPC_ID

--Defines NPC config for our NPC. You can remove superfluous definitions.
local sampleNPCSettings = {
	id = npcID,
	gfxwidth = 80,
	gfxheight = 74,
	--Hitbox size. Bottom-center-bound to sprite size.
	width = 64,
	height = 64,
	--Sprite offset from hitbox for adjusting hitbox anchor on sprite.
	gfxoffsetx = 0,
	gfxoffsety = 5,
	--Frameloop-related
	frames = 1,
	framestyle = 0,
	framespeed = 8, -- number of ticks (in-game frames) between animation frame changes

	nohurt=true, -- Disables the NPC dealing contact damage to the player
	nogravity = true,
	noblockcollision = true,
	notcointransformable = true, -- Prevents turning into coins when beating the level
	nofireball = true,
	noiceball = true,
	noyoshi= true, -- If true, Yoshi, Baby Yoshi and Chain Chomp can eat this NPC
	ignorethrownnpcs = true,
	
	--Various interactions
	jumphurt = true, --If true, spiny-like (prevents regular jump bounces)
}

--Applies NPC settings
npcManager.setNpcSettings(sampleNPCSettings)

bell.collectableSpawnID = npcID

--Register events
function sampleNPC.onInitAPI()
	npcManager.registerEvent(npcID, sampleNPC, "onTickNPC")
	npcManager.registerEvent(npcID, sampleNPC, "onDrawNPC")
	registerEvent(sampleNPC, "onTick")
end

local spawnMessage = {
"Here comes trouble...",
"The Bobbins Bros are here!",
"Yikes! Watch out!"
}

function sampleNPC.onTick()
	if bobbinsSpawn.value <= 0 then return end
	bobbinsSpawn.value = bobbinsSpawn.value + 1
	if bobbinsSpawn.value >= 640 then
		Audio.MusicVolume(691 - bobbinsSpawn.value)
		if bobbinsSpawn.value == 691 then
			battleMessages.spawnStatusMessage(spawnMessage[RNG.randomInt(1,3)], Color.red)
			Audio.MusicVolume(51)
			Audio.MusicChange(player.section, "Ploktastic/Plok - Boss.spc|0;g=3;e0", 0)
			bobbinsSpawn.value = 0
			NPC.spawn(765, -197856, Section(player.section).boundary.top - 128,player.section, false)
			NPC.spawn(766, -197280, Section(player.section).boundary.top - 128,player.section, false)
		end
	end
end

function sampleNPC.onTickNPC(v)
	--Don't act during time freeze
	if Defines.levelFreeze then return end
	
	local data = v.data
	
	--If despawned
	if v.despawnTimer <= 0 then
		--Reset our properties, if necessary
		data.initialized = false
		return
	end

	--Initialize
	if not data.initialized then
		--Initialize necessary data.
		data.initialized = true
		data.spawnY = Section(player.section).boundary.top - v.height
		v.y = data.spawnY
		data.timer = 0
		data.timer2 = 0
		data.state = nil
		data.rotation = 0
		data.squish = 0
	end
	
	data.timer = data.timer + 1
	v.despawnTimer = 180

	if data.timer <= 64 then
		v.y = easing.outBounce(data.timer, data.spawnY, v.spawnY - data.spawnY, 64)
	end

	if data.state then
		data.timer2 = data.timer2 + 1
		data.rotation = math.sin(data.timer2 / 3) * 26
		data.squish = math.sin(data.timer2 / 1.5) * 6
		if data.timer2 >= 64 and data.timer2 < 88 then
			v.y = easing.outQuart(data.timer2 - 64, v.spawnY, (v.spawnY + 16) - v.spawnY, 24)
		elseif data.timer2 >= 88 then
			v.y = easing.inQuad(data.timer2 - 88, (v.spawnY + 16), data.spawnY - (v.spawnY + 16), 48)
			if data.timer2 >= 150 then
				onlinePlayNPC.forceKillNPC(v,HARM_TYPE_OFFSCREEN)
				bobbinsSpawn.value = 1
			end
		end
	else
		for _,p in ipairs(Player.get()) do
			if Colliders.collide(v, p) then
				data.state = true
				SFX.play("Bobbins Bell.ogg")
				battleMessages.spawnStatusMessage("Something is coming in 10 seconds!", Color.red)
			end
		end
	end
end

--[[************************
Rotation code by MrDoubleA
**************************]]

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

local chain = Graphics.loadImageResolved("bell_chain.png")

function sampleNPC.onDrawNPC(v)
	local config = NPC.config[v.id]
	local data = v.data

	local priority = -45
	if config.priority then
		priority = -15
	end
	
	data.timer = data.timer or 0
	
	if v.despawnTimer <= 0 or data.timer <= 1 then return end
	
	data.chain = data.chain or Sprite{texture = chain, frames = 1}

	data.chain.position = vector(v.x + v.width * 0.25, v.y - v.height * 1.5)
	data.chain:draw{sceneCoords = true, frame = 1, priority = -47}

	drawSprite{
		texture = Graphics.loadImageResolved("bell.png"),

		x = v.x+(v.width/2)+config.gfxoffsetx,y = v.y+v.height-(config.gfxheight/2)+config.gfxoffsety,
		width = config.gfxwidth + (data.squish or 0),height = config.gfxheight + (data.squish or 0),

		sourceX = 0,sourceY = v.animationFrame*config.gfxheight,
		sourceWidth = config.gfxwidth,sourceHeight = config.gfxheight,

		priority = priority,rotation = data.rotation,
		pivot = Sprite.align.CENTRE,sceneCoords = true,
	}

	npcutils.hideNPC(v)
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
			spawnY = data.spawnY,
			timer2 = data.timer2,
			squish = data.squish,
			rotation = data.rotation,
		}
	end,
	setExtraData = function(v, receivedData)
		local data = v.data
		if not data.initialized then
			return nil
		end

		data.timer = receivedData.timer
		data.state = receivedData.state
		data.spawnY = receivedData.spawnY
		data.timer2 = receivedData.timer2
		data.squish = receivedData.squish
		data.rotation = receivedData.rotation
	end,
}

--Gotta return the library table!
return sampleNPC