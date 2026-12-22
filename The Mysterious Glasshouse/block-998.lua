--Blockmanager is required for setting basic Block properties
local blockManager = require("blockManager")
local blockutils = require("blocks/blockutils")

--Create the library table
local sampleBlock = {}
--BLOCK_ID is dynamic based on the name of the library file
local blockID = BLOCK_ID

--Defines Block config for our Block. You can remove superfluous definitions.
local sampleBlockSettings = {
	id = blockID,
	--Frameloop-related
	frames = 1,
	framespeed = 8, --# frames between frame change
	smashable = 2,
	bumpable = true,

	width = 32,
	height = 32,
}

--Applies blockID settings
local config = blockManager.setBlockSettings(sampleBlockSettings)

--Register the vulnerable harm types for this Block. The first table defines the harm types the Block should be affected by, while the second maps an effect to each, if desired.

--Custom local definitions below


--Register events
function sampleBlock.onInitAPI()
	registerEvent(sampleBlock, "onBlockHit")
	registerEvent(sampleBlock, "onBlockRemove")
	blockManager.registerEvent(blockID, sampleBlock, "onCameraDrawBlock")
end

function sampleBlock.onBlockHit(e, v, fromUpper, p)
	if v.id == BLOCK_ID then
		v:remove(false)
	end
end

function sampleBlock.onBlockRemove(e, v)
	if v.id == BLOCK_ID then
		Effect.spawn(760, v.x+v.width*0.5, v.y+v.height*0.5)
		SFX.create{
			x = v.x+v.width*0.5,
			y = v.y+v.height*0.5,
			falloffRadius = 2048,
			sound = RNG.irandomEntry({Misc.resolveSoundFile("The Mysterious Glasshouse/sn_brickBreak.wav"), Misc.resolveSoundFile("The Mysterious Glasshouse/sn_brickBreak2.wav"), Misc.resolveSoundFile("The Mysterious Glasshouse/sn_brickBreak3.wav")}),
			source = SFX.SOURCE_CIRCLE,
			sourceRadius = 96,
			play = true,
			loops = 1,
		}
	end
end

function sampleBlock.onCameraDrawBlock(v, camIdx)
    	if not blockutils.visible(Camera(camIdx), v.x, v.y, v.width, v.height) or not blockutils.hiddenFilter(v) then return end

	v.data.blockVariant = v.data.blockVariant or RNG.randomInt(0, 23)

    	local config = Block.config[v.id]
    	local frame = math.floor((lunatime.drawtick() / config.framespeed) % config.frames)
    	local priority = -64

	Graphics.drawBox{
		texture = Graphics.sprites.block[v.id].img,
		x = v.x + v.width * 0.5,
		y = v.y + v.height * 0.5,
		width = v.width,
		height = v.height,
		sourceX = (v.data.blockVariant or 0) * v.width,
		sourceWidth = v.width,
		sourceY = frame * v.height,
		sourceHeight = v.height,
		sceneCoords = true,
		centered = true,
		priority = priority,
	}

	blockutils.setBlockFrame(v.id, -1000)
end

--Gotta return the library table!
return sampleBlock