local blockmanager = require("blockmanager")
local blockutils = require("blocks/blockutils")

local blockID = BLOCK_ID
local teevieTV = {}

local frameSize = 80
local sourceTicksPerSMBXTick = 30/65
local drawPriority = -65

local showsImage = Graphics.loadImageResolved("teevie-tv-shows.png")
local staticImage = Graphics.loadImageResolved("teevie-tv-static.png")
local baseImage = Graphics.loadImageResolved("teevie-tv-base-layers.png")

local tvBaseColor = Color.fromHexRGB(0x5B2745)

local channels = {
    {start = 0,  frames = 2,  interval = 8, duration = 120, color = Color.cyan},
    {start = 2,  frames = 4,  interval = 4, duration = 120, color = Color.fromHexRGB(0xFFD4B3)},
    {start = 6,  frames = 11, interval = 4, duration = 120, color = Color.cyan},
    {start = 17, frames = 4,  interval = 4, duration = 120, color = Color.fromHexRGB(0xFFD4B3)},
    {start = 21, frames = 8,  interval = 4, duration = 20,  color = Color.fromHexRGB(0xAFC170), hold = true},
    {start = 29, frames = 4,  interval = 4, duration = 120, color = Color.fromHexRGB(0xFF8A2D)},
    {start = 33, frames = 2,  interval = 6, duration = 120, color = Color.fromHexRGB(0x777A34)},
    {start = 35, frames = 2,  interval = 6, duration = 120, color = Color.black},
    {start = 37, frames = 2,  interval = 6, duration = 120, color = Color.fromHexRGB(0x6F95B7)},
}

blockmanager.setBlockSettings({
    id = blockID,
    width = frameSize,
    height = frameSize,
    frames = 1,
    passthrough = true,
    bumpable = false,
    smashable = 0,
    pswitchable = false,
})

local function mixColor(a,b,t)
    return Color(
        a[1] + (b[1]-a[1])*t,
        a[2] + (b[2]-a[2])*t,
        a[3] + (b[3]-a[3])*t,
        a[4] + (b[4]-a[4])*t
    )
end

local function chooseChannel(data)
    data.channel = channels[RNG.randomInt(1,#channels)]
    data.frameOffset = 0
    data.channelTimer = RNG.randomInt(-100,-1)
    data.isStatic = false
end

local function initialise(v)
    v.data._teevieTV = v.data._teevieTV or {}

    local data = v.data._teevieTV

    if data.initialised then
        return data
    end

    data.initialised = true
    data.sourceTickAccumulator = 0
    data.visualTimer = 0
    data.staticFrame = 0

    chooseChannel(data)

    return data
end

local function beginStatic(data)
    data.isStatic = true
    data.channelTimer = 0
    data.staticFrame = 0
end

local function updateSourceTick(data)
    data.visualTimer = data.visualTimer + 1
    data.channelTimer = data.channelTimer + 1

    if data.isStatic then
        if data.channelTimer%2 == 0 then
            data.staticFrame = 1-data.staticFrame
        end

        if data.channelTimer >= 15 then
            chooseChannel(data)
        end

        return
    end

    local channel = data.channel

    if math.abs(data.channelTimer)%channel.interval == 0 then
        if channel.hold then
            data.frameOffset = math.min(data.frameOffset+1,channel.frames-1)
        else
            data.frameOffset = (data.frameOffset+1)%channel.frames
        end
    end

    if data.channelTimer >= channel.duration then
        beginStatic(data)
    end
end

local function drawFrame(texture,v,frame,color,priority)
    Graphics.drawBox{
        texture = texture,
        x = v.x,
        y = v.y,
        width = v.width,
        height = v.height,
        sourceX = 0,
        sourceY = frame*frameSize,
        sourceWidth = frameSize,
        sourceHeight = frameSize,
        color = color or Color.white,
        priority = priority,
        sceneCoords = true,
    }
end

function teevieTV.onTickBlock(v)
    if v.isHidden or v:mem(0x5A,FIELD_BOOL) or Defines.levelFreeze then
        return
    end

    local data = initialise(v)

    data.sourceTickAccumulator = data.sourceTickAccumulator + sourceTicksPerSMBXTick

    while data.sourceTickAccumulator >= 1 do
        data.sourceTickAccumulator = data.sourceTickAccumulator-1
        updateSourceTick(data)
    end
end

function teevieTV.onCameraDrawBlock(v,camIdx)
    local cam = Camera(camIdx)

    if v.isHidden or v:mem(0x5A,FIELD_BOOL) or not blockutils.visible(cam,v.x,v.y,v.width,v.height) then
        return
    end

    local data = initialise(v)
    local channelColor = Color.white

    Graphics.drawBox{
        x = v.x,
        y = v.y,
        width = v.width,
        height = v.height,
        color = Color.black,
        priority = drawPriority-0.03,
        sceneCoords = true,
    }

    if data.isStatic then
        drawFrame(staticImage,v,data.staticFrame,Color.white,drawPriority-0.02)
    else
        channelColor = data.channel.color
        drawFrame(showsImage,v,data.channel.start+data.frameOffset,Color.white,drawPriority-0.02)
    end

    local phase = math.floor(v.x/frameSize)+math.floor(v.y/frameSize)
    local blendAmount = 0.6 + math.sin((data.visualTimer/4)+phase)*0.1
    local glowColor = mixColor(tvBaseColor,channelColor,blendAmount)
    local darkColor = mixColor(tvBaseColor,Color.black,0.5)

    drawFrame(baseImage,v,0,Color.white,drawPriority-0.015)
    drawFrame(baseImage,v,1,glowColor,drawPriority-0.01)
    drawFrame(baseImage,v,2,darkColor,drawPriority-0.005)
    drawFrame(baseImage,v,3,tvBaseColor,drawPriority)
    drawFrame(baseImage,v,4,Color.white,drawPriority+0.005)
end

function teevieTV.onDraw()
    blockutils.setBlockFrame(blockID,-1)
end

function teevieTV.onInitAPI()
    blockmanager.registerEvent(blockID,teevieTV,"onTickBlock")
    blockmanager.registerEvent(blockID,teevieTV,"onCameraDrawBlock")
    registerEvent(teevieTV,"onDraw")
end

return teevieTV
