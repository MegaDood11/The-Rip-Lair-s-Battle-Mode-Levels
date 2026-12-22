local blockmanager = require("blockmanager")
local greenRoomFX = require("greenRoomFX")

local block = {}
local blockID = BLOCK_ID

blockmanager.setBlockSettings{
    id = blockID,
    frames = 1,
    sizable = true,
    passthrough = true,
}

function block.onInitAPI()
    greenRoomFX.register(blockID,"floor")
end

return block
