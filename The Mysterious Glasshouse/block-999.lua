--Blockmanager is required for setting basic Block properties
local blockManager = require("blockManager")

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
	bumpable = true,
}

--Applies blockID settings
local config = blockManager.setBlockSettings(sampleBlockSettings)

--Register the vulnerable harm types for this Block. The first table defines the harm types the Block should be affected by, while the second maps an effect to each, if desired.

--Custom local definitions below


--Register events
function sampleBlock.onInitAPI()
	registerEvent(sampleBlock, "onBlockRemove")
	registerEvent(sampleBlock, "onBlockHit")
	registerEvent(sampleBlock, "onDraw")
end

function sampleBlock.onBlockRemove(e, v)
	if v.id == BLOCK_ID then
		Effect.spawn(761, v.x+v.width*0.5, v.y+v.height*0.5)
		Effect.spawn(761, v.x+v.width*0.5, v.y+v.height*0.5)

		SFX.create{
			x = v.x+v.width*0.5,
			y = v.y+v.height*0.5,
			falloffRadius = 2048,
			sound = Misc.resolveSoundFile("The Mysterious Glasshouse/sn_glassBreak.wav"),
			source = SFX.SOURCE_CIRCLE,
			sourceRadius = 96,
			play = true,
			loops = 1,
		}
	end
end

function sampleBlock.onBlockHit(event, v, fromUpper, p)
	if v.id == BLOCK_ID then
		v.data.thePreviousNoteOrMusicOrJumpBlockID = v.id+1
	end
end

-- Really hacky method but it works. Thanks "Master" of Disaster!
function sampleBlock.onDraw()
	for k, v in Block.iterate(2) do
		if v.data.thePreviousNoteOrMusicOrJumpBlockID then
			v:transform(v.data.thePreviousNoteOrMusicOrJumpBlockID, false)
			Effect.spawn(761, v.x+v.width*0.5, v.y+v.height*0.5)
			Effect.spawn(762, v.x+v.width*0.5, v.y+v.height*0.5)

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
end

--Gotta return the library table!
return sampleBlock