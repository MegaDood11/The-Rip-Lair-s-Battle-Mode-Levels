local blockManager = require("blockManager")
local blockutils = require("blocks/blockutils")

local teevieScreen = {}
local blockID = BLOCK_ID

local animationTime = 48

local activationWidth = 256
local activationHeight = 512
local activationOffsetX = 0
local activationOffsetY = 128

local drawPriority = -65

local screenImage = Graphics.loadImageResolved("teevie-screen-gold.png")
local faceImage = Graphics.loadImageResolved("teevie-screen-face.png")
local activationSound = Misc.resolveSoundFile("teevie-screen-on")

blockManager.setBlockSettings({
    id = blockID,
    frames = 1,
    framespeed = 8,
    sizable = false,
    semisolid = true,
})

local function easeOutElastic(t)
    if t <= 0 then
        return 0
    elseif t >= 1 then
        return 1
    end

    local period = 0.3
    local shift = period*0.25

    return (2^(-10*t))*math.sin(((t - shift)*2*math.pi)/period) + 1
end

local function easeOutQuadratic(t)
    return 1 - (1 - t)*(1 - t)
end

local function getData(v)
    local data = v.data._teevieGoldScreen

    if data == nil then
        data = {
            faceScale = 0,
            targetActive = false,
            transitionStart = 0,
            transitionTimer = animationTime,
        }

        v.data._teevieGoldScreen = data
    end

    return data
end

local function getDrawPosition(v)
    return v.x + (v.width - screenImage.width)*0.5,
           v.y + (v.height - screenImage.height)*0.5 + v:mem(0x56,FIELD_WORD)
end

local function getActivationBounds(v)
    local drawX,drawY = getDrawPosition(v)

    local centerX = drawX + screenImage.width*0.5 + activationOffsetX
    local centerY = drawY + screenImage.height*0.5 + activationOffsetY

    return centerX - activationWidth*0.5,
           centerY - activationHeight*0.5,
           centerX + activationWidth*0.5,
           centerY + activationHeight*0.5
end

local function rangeTouchesPlayerSection(left,top,right,bottom,p)
    local section = Section(p.section)

    if section == nil then
        return false
    end

    local boundary = section.boundary

    return right > boundary.left
       and left < boundary.right
       and bottom > boundary.top
       and top < boundary.bottom
end

local function playerIsInRange(v,p)
    if p.deathTimer > 0 then
        return false
    end

    local left,top,right,bottom = getActivationBounds(v)

    if not rangeTouchesPlayerSection(left,top,right,bottom,p) then
        return false
    end

    return p.x + p.width > left
       and p.x < right
       and p.y + p.height > top
       and p.y < bottom
end

local function hasPlayerInRange(v)
    for _,p in ipairs(Player.get()) do
        if playerIsInRange(v,p) then
            return true
        end
    end

    return false
end

local function setActive(v,data,active)
    if active == data.targetActive then
        return
    end

    data.targetActive = active
    data.transitionStart = data.faceScale
    data.transitionTimer = 0

    if active and activationSound ~= nil and blockutils.isOnScreen(v) then
        SFX.play{
            sound = activationSound,
            volume = 1,
        }
    end
end

function teevieScreen.onTickEndBlock(v)
    if v.isHidden or v:mem(0x5A,FIELD_BOOL) then
        return
    end

    local data = getData(v)

    if Defines.levelFreeze then
        return
    end

    setActive(v,data,hasPlayerInRange(v))

    if data.transitionTimer < animationTime then
        data.transitionTimer = data.transitionTimer + 1

        local t = math.min(data.transitionTimer/animationTime,1)
        local eased

        if data.targetActive then
            eased = easeOutElastic(t)
        else
            eased = easeOutQuadratic(t)
        end

        local targetScale = data.targetActive and 1 or 0

        data.faceScale = data.transitionStart + (targetScale - data.transitionStart)*eased

        if not data.targetActive then
            data.faceScale = math.max(0,data.faceScale)
        end
    else
        data.faceScale = data.targetActive and 1 or 0
    end
end

function teevieScreen.onDrawBlock(v)
    if v.isHidden or v:mem(0x5A,FIELD_BOOL) or not blockutils.isOnScreen(v) then
        return
    end

    local data = getData(v)
    local drawX,drawY = getDrawPosition(v)

    Graphics.drawImageToSceneWP(
        screenImage,
        drawX,
        drawY,
        drawPriority
    )

    if data.faceScale > 0 then
        Graphics.drawBox{
            texture = faceImage,
            x = drawX + 40,
            y = drawY + 32,
            width = faceImage.width,
            height = faceImage.height*data.faceScale,
            centered = true,
            sceneCoords = true,
            priority = drawPriority + 0.01,
        }
    end
end

function teevieScreen.onInitAPI()
    blockManager.registerEvent(blockID,teevieScreen,"onTickEndBlock")
    blockManager.registerEvent(blockID,teevieScreen,"onDrawBlock")
end

return teevieScreen
