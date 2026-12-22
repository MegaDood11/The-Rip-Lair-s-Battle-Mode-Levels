-- THANK YOU MarioMan2007! I really appreciate that I didn't have to write this library on my own

local library = {}
library.headTexture = Graphics.loadImageResolved("assets/tongue.png")
local tFrames = 1
local tFramespeed = 8

-- library.bodyTexture = Graphics.loadImageResolved("piranha-body.png")
-- local bodyFrames = 1
-- local bodyFramespeed = 8

library.warningTexture = Graphics.loadImageResolved("assets/aim_warning.png")
local warningFrames = 1
local warningFramespeed = 8

library.targetTexture = Graphics.loadImageResolved("assets/target.png")
local targetFrames = 4
local targetFramespeed = 8

local loopShader = Shader.fromFile(nil, Misc.resolveFile("shader_loop.frag"))

-- point A is the origin of the stem
-- point B is the center of the head
-- both point A and B are vectors

function library.drawTongue(pointA, pointB)
    local diff = pointB - pointA
    local mid = (pointB + pointA)/2
    local angle = math.deg(math.atan2(diff.y, diff.x)) + 90

    -- end the stem 16 pixels before it reaches the center of the head
    local stemEnd = pointA + diff:normalize() * (diff.length - 16)
    local stemDiff = stemEnd - pointA
    local stemMid = (stemEnd + pointA)/2

    local bodyF = math.floor(lunatime.tick()/tFramespeed) % tFrames
    -- local headF = math.floor(lunatime.tick()/headFramespeed) % headFrames

    Graphics.drawBox{
        texture = library.headTexture,
        x = stemMid.x,
        y = stemMid.y,
        sourceX = bodyF * library.headTexture.width/tFrames,
        sourceY = 32,
        sourceWidth = library.headTexture.width/tFrames, --/bodyFrames,
        sourceHeight = stemDiff.length,
        -- shader = loopShader,
        centered = true,
        sceneCoords = true,
        rotation = angle,
        priority = -45,
    }

    Graphics.drawBox{
        texture = library.headTexture,
        x = pointB.x,
        y = pointB.y,
        sourceX = 0,
        sourceY = 0, --/headFrames, headF * 
        sourceWidth = library.headTexture.width/tFrames,
        sourceHeight = library.headTexture.height/2, -- /headFrames,
        -- shader = loopShader,
        centered = true,
        sceneCoords = true,
        rotation = angle,
        priority = -45,
    }
end

function library.drawWarning(pointA, pointB, lockedTarget)
    local diff = pointB - pointA
    local mid = (pointB + pointA)/2
    local angle = math.deg(math.atan2(diff.y, diff.x)) + 90

    -- end the stem 16 pixels before it reaches the center of the head
    local stemEnd = pointA + diff:normalize() * (diff.length - ((diff.length-lunatime.tick()) % 48))
    local stemDiff = stemEnd - pointA
    local stemMid = (stemEnd + pointA)/2

    local bodyF = math.floor(lunatime.tick()/warningFramespeed) % warningFrames
    local headF = math.floor(lunatime.tick()/targetFramespeed) % targetFrames

    Graphics.drawBox{
        texture = library.warningTexture,
        x = stemMid.x,
        y = stemMid.y,
        sourceX = bodyF * library.warningTexture.width/warningFrames,
        sourceY = 0,
        sourceWidth = library.warningTexture.width/warningFrames,
        sourceHeight = stemDiff.length,
        shader = loopShader,
        centered = true,
        sceneCoords = true,
        rotation = angle,
        priority = -45,
    }

    if not lockedTarget then
        Graphics.drawBox{
            texture = library.targetTexture,
            x = pointB.x,
            y = pointB.y,
            sourceX = 0,
            sourceY = headF * library.targetTexture.height/targetFrames,
            sourceWidth = library.targetTexture.width,
            sourceHeight = library.targetTexture.height/targetFrames,
            -- shader = loopShader,
            centered = true,
            sceneCoords = true,
            priority = -45
        }
    end
end

return library