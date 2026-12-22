local npcManager = require("npcManager")
local npcutils = require("npcs/npcutils")

local tenna = {}
local npcID = NPC_ID

local FRAME_COUNT = 93
local FRAME_WIDTH = 176
local FRAME_HEIGHT = 292
local ATLAS_COLUMNS = 10
local ATLAS_PADDING = 4
local ATLAS_CELL_WIDTH = FRAME_WIDTH + ATLAS_PADDING*2
local ATLAS_CELL_HEIGHT = FRAME_HEIGHT + ATLAS_PADDING*2

local SOURCE_TIME_STEP = 30/65

local atlas = Graphics.loadImageResolved("tenna-cabbage-atlas.png")

local tennaSettings = {
    id = npcID,

    gfxwidth = FRAME_WIDTH,
    gfxheight = FRAME_HEIGHT,
    gfxoffsetx = 0,
    gfxoffsety = 0,

    width = 96,
    height = 256,

    frames = 1,
    framestyle = 0,
    framespeed = 8,

    speed = 0,
    luahandlesspeed = true,

    npcblock = false,
    npcblocktop = false,
    playerblock = false,
    playerblocktop = false,

    nohurt = true,
    nogravity = false,
    noblockcollision = false,
    nofireball = true,
    noiceball = true,
    noyoshi = true,
    nowaterphysics = true,

    jumphurt = false,
    spinjumpsafe = true,
    harmlessgrab = true,
    harmlessthrown = true,
    grabside = false,
    grabtop = false,

    priority = -45,
}

npcManager.setNpcSettings(tennaSettings)

npcManager.registerHarmTypes(npcID, {}, {})

local function getSetting(settings, name, default)
    local value = settings[name]

    if value == nil then
        return default
    end

    return value
end

local function initialise(v)
    local data = v.data
    local settings = data._settings or {}

    data.initialized = true
    data.sourceTime = 0
    data.startFrame = math.clamp(math.floor(getSetting(settings,"startFrame",0)),0,FRAME_COUNT - 1)

    v.friendly = true
    v.animationFrame = -1
end

function tenna.onInitAPI()
    npcManager.registerEvent(npcID, tenna, "onTickEndNPC")
    npcManager.registerEvent(npcID, tenna, "onDrawNPC")
end

function tenna.onTickEndNPC(v)
    local data = v.data

    if v.despawnTimer <= 0 then
        data.initialized = false
        return
    end

    if not data.initialized then
        initialise(v)
    end

    v.friendly = true
    v.animationFrame = -1

    if Defines.levelFreeze then
        return
    end

    data.sourceTime = data.sourceTime + SOURCE_TIME_STEP
end

function tenna.onDrawNPC(v)
    if v.isHidden or v.despawnTimer <= 0 then
        return
    end

    local data = v.data

    if not data.initialized then
        initialise(v)
    end

    local settings = data._settings or {}
    local animationSpeed = getSetting(settings,"animationSpeed",1)
    local frame = math.floor(data.startFrame + data.sourceTime*animationSpeed)%FRAME_COUNT

    local column = frame%ATLAS_COLUMNS
    local row = math.floor(frame/ATLAS_COLUMNS)

    local sourceX = column*ATLAS_CELL_WIDTH + ATLAS_PADDING
    local sourceY = row*ATLAS_CELL_HEIGHT + ATLAS_PADDING

    local u1 = sourceX/atlas.width
    local v1 = sourceY/atlas.height
    local u2 = (sourceX + FRAME_WIDTH)/atlas.width
    local v2 = (sourceY + FRAME_HEIGHT)/atlas.height

    local drawOffsetX = getSetting(settings,"drawOffsetX",0)
    local drawOffsetY = getSetting(settings,"drawOffsetY",16)

    local anchorX = v.x + v.width*0.5 + drawOffsetX
    local anchorY = v.y + v.height + drawOffsetY

    local x1 = anchorX - FRAME_WIDTH*0.5
    local y1 = anchorY - FRAME_HEIGHT
    local x2 = anchorX + FRAME_WIDTH*0.5
    local y2 = y1
    local x3 = x2
    local y3 = anchorY
    local x4 = x1
    local y4 = anchorY

    if getSetting(settings,"sourceWobble",false) then
        local wobbleTime = math.max(0.001,getSetting(settings,"wobbleTime",6))
        local wobbleAmount = getSetting(settings,"wobbleAmount",15.4)
        local amount = math.abs(math.sin(data.sourceTime/wobbleTime)*wobbleAmount)

        if getSetting(settings,"reverseWobble",false) then
            amount = -amount
        end

        x1 = x1 + amount
        y1 = y1 - math.abs(amount)
        x2 = x2 + amount
        y2 = y2 + math.abs(amount)
    end

    Graphics.glDraw{
        texture = atlas,
        vertexCoords = {
            x1,y1,
            x2,y2,
            x3,y3,
            x4,y4,
        },
        textureCoords = {
            u1,v1,
            u2,v1,
            u2,v2,
            u1,v2,
        },
        primitive = Graphics.GL_TRIANGLE_FAN,
        priority = NPC.config[npcID].priority,
        sceneCoords = true,
    }

    npcutils.hideNPC(v)
end

return tenna
