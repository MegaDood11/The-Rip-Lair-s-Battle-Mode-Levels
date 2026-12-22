local npcManager = require("npcManager")
local npcutils = require("npcs/npcutils")
local AI = require("AI/sentry")

local sampleNPC = {}
local npcID = NPC_ID

local sampleNPCSettings = {
	id = npcID, 

	gfxwidth = 382, 
	gfxheight = 338,

	width = 382, 
	height = 338,

	frames = 30,
	framespeed = 4,
	framestyle = 0,

	score = 0,

	nogravity = true,
	noblockcollision = true;
	jumphurt = true,
	spinjumpsafe = false,
	nofireball = true,
	noiceball = true,
	noyoshi = true,
	nohurt = true,
	npcblock = false,
	npcblocktop = false,
	playerblock = false,
	playerblocktop = false,

	notcointransformable = true,
	nowaterphysics = true,
	ignorethrownnpcs = true,
	-- isflying = true,

	priority = -95,
	delay = 72,
	crossHairImg = Graphics.loadImageResolved("npc-"..npcID.."-crossHair.png"),
	warningImg = Graphics.loadImageResolved("npc-"..npcID.."-warning.png"),
	shineImg = Graphics.loadImageResolved("npc-"..npcID.."-shine.png"),
	overlayImg = Graphics.loadImageResolved("npc-"..npcID.."-overlay.png"),
	targetLockedSFX = {id = Misc.resolveSoundFile("sn_ringADing_bellLaserCharge.wav"), volume = 0.75},

	-- these settings are for the cross hair
	radius = 48,
	lerpTime = 64,
	crossHairFramespeed = 8,
	crossPriority = 0,
	idleFrames = 1,
	lockingFrames = 3,
	lockedFrames = 1,
	followSpeed = 7,
	warnTime = 40,
	shineTime = 32,
	waitTime = 16,
	rotationTime = 24,

	explosionRadius = 48,
	explosionEffect = npcID,
	explosionSFX = {id = Misc.resolveSoundFile("sn_dragon_bodyExplode.wav"), volume = 1},

	chaseSpeed = 0.5,
	maxSpeed = 12,

	trailImg = Graphics.loadImageResolved("npc-"..npcID.."-trail.png"),
}

npcManager.setNpcSettings(sampleNPCSettings)
npcManager.registerHarmTypes(npcID,	{}, {});

AI.register(npcID)

return sampleNPC