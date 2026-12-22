local npcManager = require("npcManager")

local flowerPlatform = {}
local npcID = NPC_ID

local amplitude = 4
local period = 128
local twoPi = math.pi*2

local flowerPlatformSettings = {
    id = npcID,

    gfxwidth = 240,
    gfxheight = 134,
    width = 240,
    height = 40,
    gfxoffsetx = 0,
    gfxoffsety = 90,

    frames = 1,
    framestyle = 0,
    framespeed = 128,

    foreground = false,

    speed = 0,
    luahandlesspeed = true,
    nowaterphysics = true,
    cliffturn = false,
    staticdirection = true,

    npcblock = false,
    npcblocktop = true,
    playerblock = false,
    playerblocktop = true,

    nohurt = true,
    nogravity = true,
    noblockcollision = true,
    notcointransformable = true,
    nofireball = true,
    noiceball = true,
    noyoshi = true,

    jumphurt = false,
    spinjumpsafe = false,
    harmlessgrab = true,
    harmlessthrown = true,
    nowalldeath = true,

    grabside = false,
    grabtop = false,
    ignorethrownnpcs = true,
}

npcManager.setNpcSettings(flowerPlatformSettings)
npcManager.registerHarmTypes(npcID,{}, {})

local function getData(v)
    local data = v.data._flowerPlatform

    if data == nil then
        data = {}
        v.data._flowerPlatform = data
    end

    return data
end

local function initialise(v,data)
    data.baseY = v.y
    data.timer = 0
    data.initialised = true
end

function flowerPlatform.onInitAPI()
    npcManager.registerEvent(npcID,flowerPlatform,"onTickNPC")
end

function flowerPlatform.onTickNPC(v)
    if Defines.levelFreeze then
        return
    end

    local data = getData(v)

    if v.despawnTimer <= 0 then
        data.initialised = false
        return
    end

    if v.forcedState ~= NPCFORCEDSTATE_NONE then
        data.initialised = false
        v.speedX = 0
        v.speedY = 0
        return
    end

    if not data.initialised then
        initialise(v,data)
    end

    data.timer = (data.timer + 1)%period

    local targetY = data.baseY + math.sin((data.timer/period)*twoPi)*amplitude

    v.speedX = 0
    v.speedY = targetY - v.y
    v.animationFrame = 0
end

local onlinePlayNPC
local onlineLoaded,onlineLibrary = pcall(require,"scripts/onlinePlay_npc")

if onlineLoaded then
    onlinePlayNPC = onlineLibrary

    onlinePlayNPC.onlineHandlingConfig[npcID] = {
        updateFrequency = 1/10,

        getExtraData = function(v)
            local data = getData(v)

            if not data.initialised then
                return nil
            end

            return {
                baseY = data.baseY,
                timer = data.timer,
            }
        end,

        setExtraData = function(v,receivedData)
            local data = getData(v)

            if receivedData.baseY ~= nil then
                data.baseY = receivedData.baseY
            end

            if receivedData.timer ~= nil then
                data.timer = receivedData.timer
            end

            if data.baseY ~= nil and data.timer ~= nil then
                data.initialised = true
            end
        end,
    }
end

return flowerPlatform
