--Blockmanager is required for setting basic Block properties
local blockManager = require("blockManager")
local blockutils = require("blocks/blockutils")

--Create the library table
local sampleBlock = {}
--BLOCK_ID is dynamic based on the name of the library file
local blockID = BLOCK_ID

--Register events
function sampleBlock.onInitAPI()
	blockManager.registerEvent(blockID, sampleBlock, "onDrawBlock")
end

function sampleBlock.onDrawBlock(v)
    -- Don't run code for invisible entities
	if v.isHidden or v:mem(0x5A, FIELD_BOOL) then return end
	
	blockutils.setBlockFrame(v.id,-50)
	
	Graphics.drawBox{
		type= RTYPE_IMAGE,
		texture = Graphics.sprites.block[v.id].img,
		x = v.x + 20,
		y = v.y + 18,
		sceneCoords = true,
		sourceX = 0,
		sourceY = 0,
		sourceWidth = 40,
		sourceHeight = 40,
		priority = -64,
		centered = true,
		rotation = 0,
		width = 40,
		height = 40
	}
end

--Gotta return the library table!
return sampleBlock