--Blockmanager is required for setting basic Block properties
local blockManager = require("blockManager")
local noteBlock = require("smbWonderNoteBlocks")
local feet = require("blocks/ai/stoodon")

local blockID = BLOCK_ID
local sampleBlock = {}

--Defines Block config for our Block. You can remove superfluous definitions.
local sampleBlockSettings = {
	id = blockID,
	frames = 1,
	bumpable = true,
	isMarimbaBlock = true,
}

feet.register(blockID, function(v, p)
	if v.isHidden or v:mem(0x5A, FIELD_BOOL) then return end
	local data = v.data._basegame
	data.touched = true
	if v.data.timer == 0 then 
		local soundLibrary = {
		"A# Lower.ogg",
		"B Lower.ogg",
		"Middle C.ogg",
		"C#.ogg",
		"D.ogg",
		"D#.ogg",
		"E.ogg",
		"F.ogg",
		"F#.ogg",
		"G.ogg",
		"G#.ogg",
		"A.ogg",
		"A#.ogg",
		"B.ogg",
		"C.ogg",
		"C# Upper.ogg",
		"D Upper.ogg",
		}
		SFX.play(soundLibrary[v.data._settings.note + 1]) 
	end
	v.data.timer = v.data._settings.speed
end)

--Applies blockID settings
blockManager.setBlockSettings(sampleBlockSettings)
noteBlock.register(blockID)

--Gotta return the library table!
return sampleBlock