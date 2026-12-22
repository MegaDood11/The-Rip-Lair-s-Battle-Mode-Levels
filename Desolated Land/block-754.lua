--Blockmanager is required for setting basic Block properties
local blockManager = require("blockManager")

--Create the library table
local wideturnblock = {}
--BLOCK_ID is dynamic based on the name of the library file
local blockID = BLOCK_ID

--Defines Block config for our Block. You can remove superfluous definitions.
local wideturnblockSettings = {
	id = blockID,
	--Frameloop-related
	frames = 1,
	framespeed = 8, --# frames between frame change

	--Identity-related flags:
	--semisolid = false, --top-only collision
	--sizable = false, --sizable block
	--passthrough = true, --no collision
	bumpable = true, --can be hit from below
	--lava = false, --instakill
	--pswitchable = false, --turn into coins when pswitch is hit
	--smashable = 0, --interaction with smashing NPCs. 1 = destroyed but stops smasher, 2 = hit, not destroyed, 3 = destroyed like butter

	--floorslope = 0, -1 = left, 1 = right
	--ceilingslope = 0,

	--Emits light if the Darkness feature is active:
	--lightradius = 100,
	--lightbrightness = 1,
	--lightoffsetx = 0,
	--lightoffsety = 0,
	--lightcolor = Color.white,

	--Define custom properties below
}

--Applies blockID settings
blockManager.setBlockSettings(wideturnblockSettings)

--Register the vulnerable harm types for this Block. The first table defines the harm types the Block should be affected by, while the second maps an effect to each, if desired.

--Custom local definitions below


--Register events
function wideturnblock.onInitAPI()
	blockManager.registerEvent(blockID, wideturnblock, "onTickEndBlock")
	registerEvent(wideturnblock, "onBlockHit")
	registerEvent(wideturnblock, "onPostBlockHit")
end

function wideturnblock.onTickEndBlock(v)
    -- Don't run code for invisible entities
	if v.isHidden or v:mem(0x5A, FIELD_BOOL) then return end
	
	local data = v.data
	
end

function wideturnblock.onPostBlockHit(v,fromUpper,playerOrNil)
    if v.id == 754 then
		local turnBlockEffect = Effect.spawn(754, v.x + (v.width * 0.0), v.y + (v.height * 0.0))
		turnBlockEffect.npcID = v.idx
		v.isHidden = true
    end
end

--Gotta return the library table!
return wideturnblock