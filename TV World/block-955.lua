local blockmanager = require("blockmanager")
local blockutils = require("blocks/blockutils")

local blockID = BLOCK_ID
local interstitialDoor = {}

blockmanager.setBlockSettings{
    id = blockID,
    sizable = false,
    passthrough = true,
    semisolid = false,
    lava = false,
    frames = 1,
    framespeed = 8,
}

local function loadImage(filename)
    local path = Misc.resolveFile(filename)

    if not path then
        error("Could not resolve interstitial door asset: "..filename)
    end

    return Graphics.loadImage(path)
end

local activeImage = loadImage("interstitial-door-active.png")
local inactiveImage = loadImage("interstitial-door-inactive.png")
local signImage = loadImage("interstitial-door-sign.png")
local signBackgroundImage = loadImage("interstitial-door-sign-bg.png")
local signOutlineImage = loadImage("interstitial-door-sign-outline.png")

local shaderPath = Misc.resolveFile("interstitial-rainbow.frag")

if not shaderPath then
    error("Could not resolve interstitial-rainbow.frag")
end

local rainbowShader = Shader()
rainbowShader:compileFromFile(nil,shaderPath)

local SOURCE_FPS = 30
local SMBX_FPS = 65
local SOURCE_TIME_SCALE = SOURCE_FPS/SMBX_FPS
local DRAW_OFFSET_Y = 2

local function getSetting(settings,name,default)
    local value = settings[name]

    if value == nil then
        return default
    end

    return value
end

local function drawNormal(texture,x,y,priority)
    Graphics.drawImageToSceneWP(texture,x,y,priority)
end

local function drawGradientMask(texture,x,y,priority,topBlue,bottomBlue)
    Graphics.glDraw{
        texture = texture,
        vertexCoords = {
            x,y,
            x + texture.width,y,
            x + texture.width,y + texture.height,
            x,y + texture.height,
        },
        textureCoords = {
            0,0,
            1,0,
            1,1,
            0,1,
        },
        vertexColors = {
            1,1,topBlue,1,
            1,1,topBlue,1,
            1,1,bottomBlue,1,
            1,1,bottomBlue,1,
        },
        primitive = Graphics.GL_TRIANGLE_FAN,
        sceneCoords = true,
        priority = priority,
    }
end

local function drawRainbowSign(texture,x,y,priority,time,speed)
    Graphics.glDraw{
        texture = texture,
        vertexCoords = {
            x,y,
            x + texture.width,y,
            x + texture.width,y + texture.height,
            x,y + texture.height,
        },
        textureCoords = {
            0,0,
            1,0,
            1,1,
            0,1,
        },
        primitive = Graphics.GL_TRIANGLE_FAN,
        sceneCoords = true,
        priority = priority,
        shader = rainbowShader,
        uniforms = {
            uTime = time,
            uSpeed = speed,
        },
    }
end

function interstitialDoor.onInitAPI()
    blockmanager.registerEvent(blockID,interstitialDoor,"onCameraDrawBlock")
end

function interstitialDoor.onCameraDrawBlock(v,cameraIndex)
    local cameraObject = Camera(cameraIndex)

    if not blockutils.visible(cameraObject,v.x,v.y,v.width,v.height) then
        return
    end

    if not blockutils.hiddenFilter(v) then
        return
    end

    local settings = v.data._settings or {}
    local isActive = getSetting(settings,"active",true)
    local rainbowSpeed = getSetting(settings,"rainbowSpeed",100)/100
    local priority = getSetting(settings,"priority",-65)
    local bumpOffset = v:mem(0x56,FIELD_WORD)

    local x = v.x
    local y = v.y + bumpOffset + DRAW_OFFSET_Y

    if not isActive then
        drawNormal(inactiveImage,x,y,priority)
        blockutils.setBlockFrame(blockID,-1000)
        return
    end

    drawNormal(activeImage,x,y,priority)

    local sourceTimer = lunatime.tick()*SOURCE_TIME_SCALE
    local topBlue = math.abs(math.sin((sourceTimer + 7.5)/15))
    local bottomBlue = 1 - math.abs(math.sin(sourceTimer/15))

    drawGradientMask(
        signBackgroundImage,
        x + 20,y + 28,
        priority + 0.001,
        topBlue,bottomBlue
    )

    drawNormal(
        signOutlineImage,
        x + 32,y + 22,
        priority + 0.002
    )

    drawRainbowSign(
        signImage,
        x + 34,y + 24,
        priority + 0.003,
        -(sourceTimer*0.025),
        0.75*rainbowSpeed
    )

    blockutils.setBlockFrame(blockID,-1000)
end

return interstitialDoor