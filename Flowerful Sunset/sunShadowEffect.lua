local battleGeneral = require("scripts/battleGeneral")

local backgroundSun = require("backgroundSun")

local sunShadowEffect = {}


sunShadowEffect.shadowColor = Color.fromHexRGB(0x381A31):lerp(Color.white,0.3)
sunShadowEffect.highlightColor = Color.fromHexRGB(0xFFD45C)


local foregroundBuffer = Graphics.CaptureBuffer()
local blocksBuffer = Graphics.CaptureBuffer()
local bgoBuffer = Graphics.CaptureBuffer()
local screenBuffer = Graphics.CaptureBuffer()

local foregroundShader = Shader.fromFile(nil,"sunShadowEffect_foreground.frag")
local blocksShader = Shader.fromFile(nil,"sunShadowEffect_blocks.frag")


function sunShadowEffect.getStrength()
    return backgroundSun.raiseAmount
end


function sunShadowEffect.onCameraDraw(camIdx)
    if battleGeneral.fancyEffectsDisabled() then
        return
    end

    local strength = sunShadowEffect.getStrength()

    local cam = Camera(camIdx)

    Graphics.redirectCameraFB(foregroundBuffer,-59.9,-6)
    Graphics.redirectCameraFB(foregroundBuffer,-75.01,-75) -- specifically to catch NPCs coming out of blocks
    Graphics.redirectCameraFB(blocksBuffer,-66,-60.1)
    Graphics.redirectCameraFB(bgoBuffer,-99,-75)

    if not battleCamera.wrapSeamIsVisible or camIdx == 1 then
        foregroundBuffer:clear(-101)
        blocksBuffer:clear(-101)
        bgoBuffer:clear(-101)
    end

    if camIdx == 1 and battleCamera.wrapSeamIsVisible then
        return
    end

    Graphics.drawBox{
        texture = blocksBuffer,
        target = bgoBuffer,
        priority = -60.1,
        x = 0,y = 0,
        sourceWidth = cam.width,sourceHeight = cam.height,
    }

    Graphics.drawBox{
        texture = blocksBuffer,
        priority = -60.1,
        x = 0,y = 0,
        sourceWidth = cam.width,sourceHeight = cam.height,
    }

    Graphics.drawBox{
        texture = bgoBuffer,
        priority = -75,
        x = 0,y = 0,
        sourceWidth = cam.width,sourceHeight = cam.height,
    }

    Graphics.drawBox{
        texture = foregroundBuffer,
        priority = -6,
        x = 0,y = 0,
        sourceWidth = cam.width,sourceHeight = cam.height,

        shader = foregroundShader,uniforms = {
            resolution = vector(foregroundBuffer.width,foregroundBuffer.height),

            bgoBuffer = bgoBuffer,

            shadowColor = sunShadowEffect.shadowColor,
            highlightColor = sunShadowEffect.highlightColor,

            strength = strength,
        },
    }

    screenBuffer:captureAt(-6)
    Graphics.drawBox{
        texture = screenBuffer,
        priority = -6,
        x = 0,y = 0,
        sourceWidth = cam.width,sourceHeight = cam.height,

        shader = blocksShader,uniforms = {
            resolution = vector(foregroundBuffer.width,foregroundBuffer.height),

            shadowColor = sunShadowEffect.shadowColor,

            foregroundBuffer = foregroundBuffer,
            blocksBuffer = blocksBuffer,
            bgoBuffer = bgoBuffer,

            strength = strength,
        },
    }
end


function sunShadowEffect.onFramebufferResize(width,height)
    foregroundBuffer = Graphics.CaptureBuffer()
    blocksBuffer = Graphics.CaptureBuffer()
    bgoBuffer = Graphics.CaptureBuffer()
    screenBuffer = Graphics.CaptureBuffer()
end


function sunShadowEffect.onInitAPI()
    registerEvent(sunShadowEffect,"onCameraDraw")
    registerEvent(sunShadowEffect,"onFramebufferResize")
end


return sunShadowEffect