local battleGeneral = require("scripts/battleGeneral")

local flowerManMusic = require("flowerManMusic")

local backgroundSun = {}


backgroundSun.baseY = 160

backgroundSun.lightColor = Color.fromHexRGB(0xFFFF67)
backgroundSun.darkColor = Color.fromHexRGB(0xFFDA59)

backgroundSun.minimumRaiseAmount = 0.45

backgroundSun.startRaiseAmount = 0

backgroundSun.raiseSpeed = 1/640

backgroundSun.musicRaiseTimes = {
    {13,46},
    {77,96},
}


backgroundSun.raiseAmount = backgroundSun.startRaiseAmount


local screenBuffer = Graphics.CaptureBuffer()

local image = Graphics.loadImageResolved("flowery-sun-animated.png")
local frames = 63
local frameDelay = 2

local paletteImage = Graphics.loadImageResolved("flowery-palette.png")
local paletteShader = Shader.fromFile(nil,"flowery-palette.glsl",{PALETTE_COLORS = paletteImage.width})

function backgroundSun.shouldRise()
    if flowerManMusic.state ~= flowerManMusic.STATE.NORMAL_MUSIC then
        return true
    end

    local musicPosition = Audio.MusicGetPos()

    for _,period in ipairs(backgroundSun.musicRaiseTimes) do
        if musicPosition >= period[1] and musicPosition <= period[2] then
            return true
        end
    end

    return false
end

function backgroundSun.onStart()
    if battleGeneral.fancyEffectsDisabled() then
        backgroundSun.raiseAmount = 1
    else
        backgroundSun.raiseAmount = background.startRaiseAmount
    end
end

function backgroundSun.onTick()
    if battleGeneral.fancyEffectsDisabled() then
        return
    end

    if backgroundSun.shouldRise() then
        backgroundSun.raiseAmount = math.min(1,backgroundSun.raiseAmount + backgroundSun.raiseSpeed)
    elseif backgroundSun.raiseAmount > backgroundSun.minimumRaiseAmount then
        backgroundSun.raiseAmount = math.max(backgroundSun.minimumRaiseAmount,backgroundSun.raiseAmount - backgroundSun.raiseSpeed)
    end
end

function backgroundSun.onCameraDraw(camIdx)
    if battleGeneral.fancyEffectsDisabled() then
        return
    end

    local cam = Camera(camIdx)
    local background = Section(0).background

    -- Set up animated sun
    local sunLayer = background:get("Sun Animated")

    if sunLayer ~= nil then
        -- Set shader uniforms
        sunLayer.uniforms.mainTexture = image

        sunLayer.uniforms.frameCount = frames
        sunLayer.uniforms.frame = math.floor(lunatime.tick()/frameDelay)%frames

        sunLayer.uniforms.lightColor = backgroundSun.lightColor
        sunLayer.uniforms.darkColor = backgroundSun.darkColor

        sunLayer.y = backgroundSun.baseY + (1 - backgroundSun.raiseAmount)*sunLayer.image.height

        sunLayer.hidden = false
    end

    -- Hide the still sun
    local stillSunLayer = background:get("Sun")

    if stillSunLayer ~= nil then
        stillSunLayer.hidden = true
    end

    -- Apply the palette shader to the background
    if backgroundSun.raiseAmount < 1 then
        screenBuffer:captureAt(-99.1)

        Graphics.drawBox{
            texture = screenBuffer,
            priority = -99.1,
            
            x = 0,
            y = 0,
            sourceWidth = cam.width,
            sourceHeight = cam.height,

            shader = paletteShader,uniforms = {
                paletteImage = paletteImage,
                paletteY = 1,
                paletteFade = 1 - backgroundSun.raiseAmount,
            },
        }
    end
end


function backgroundSun.onFramebufferResize(width,height)
    screenBuffer = Graphics.CaptureBuffer()
end


function backgroundSun.onInitAPI()
    registerEvent(backgroundSun, "onTick")
    registerEvent(backgroundSun, "onCameraDraw")
    registerEvent(backgroundSun, "onFramebufferResize")
end


return backgroundSun