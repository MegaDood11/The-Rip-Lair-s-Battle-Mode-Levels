local blockmanager = require("blockmanager")
local blockutils = require("blocks/blockutils")

local greenRoomFX = {}
local registered = {}

local blankImage
local whiteImage
local wallRowImage
local starShader
local checkerShader
local reflectionShader

local STAR_PRIORITY = -97
local FLOOR_PRIORITY = -96
local CHECKER_PRIORITY = -95.9
local DELTARUNE_TO_SMBX_SPEED = 30/65

local boundsCache = {}
local boundsCacheTick = -1

local function resolveFile(...)
    return Misc.multiResolveFile(...)
end

local function loadImages()
    if blankImage ~= nil then
        return
    end

    blankImage = Graphics.loadImage(resolveFile("green-room-blank.png"))
    whiteImage = Graphics.loadImage(resolveFile("green-room-white.png"))
    wallRowImage = Graphics.loadImage(resolveFile("green-room-wallrow.png"))
end

local function compileShader(filename)
    local shader = Shader()
    shader:compileFromFile(nil,resolveFile(filename,"shaders/"..filename))
    return shader
end

local function getStarShader()
    if starShader == nil then
        starShader = compileShader("green-room-stars.frag")
    end

    return starShader
end

local function getCheckerShader()
    if checkerShader == nil then
        checkerShader = compileShader("green-room-checker.frag")
    end

    return checkerShader
end

local function getReflectionShader()
    if reflectionShader == nil then
        reflectionShader = compileShader("green-room-reflection.frag")
    end

    return reflectionShader
end

local function getSectionIndex(v)
    return Section.getIdxFromCoords(v.x,v.y,v.width,v.height)
end

local function updateBoundsCache()
    local tick = lunatime.drawtick()

    if boundsCacheTick == tick then
        return
    end

    boundsCacheTick = tick
    boundsCache = {}
end

local function getGroupBounds(v)
    updateBoundsCache()

    local sectionIndex = getSectionIndex(v)
    local layerName = v.layerName or "Default"
    local key = table.concat({v.id,sectionIndex,layerName},"|")
    local bounds = boundsCache[key]

    if bounds ~= nil then
        return bounds
    end

    local minX = math.huge
    local minY = math.huge
    local maxX = -math.huge
    local maxY = -math.huge

    for _,b in ipairs(Block.get(v.id)) do
        if not b.isHidden
        and not b:mem(0x5A,FIELD_BOOL)
        and getSectionIndex(b) == sectionIndex
        and (b.layerName or "Default") == layerName
        then
            minX = math.min(minX,b.x)
            minY = math.min(minY,b.y)
            maxX = math.max(maxX,b.x + b.width)
            maxY = math.max(maxY,b.y + b.height)
        end
    end

    if minX == math.huge then
        minX = v.x
        minY = v.y
        maxX = v.x + v.width
        maxY = v.y + v.height
    end

    bounds = {
        x = minX,
        y = minY,
        width = math.max(1,maxX - minX),
        height = math.max(1,maxY - minY),
    }

    boundsCache[key] = bounds
    return bounds
end

local function drawQuad(v,priority,shader,uniforms)
    Graphics.glDraw{
        texture = whiteImage,
        vertexCoords = {
            v.x,           v.y,
            v.x + v.width, v.y,
            v.x,           v.y + v.height,
            v.x + v.width, v.y,
            v.x,           v.y + v.height,
            v.x + v.width, v.y + v.height,
        },
        textureCoords = {
            0,0,
            1,0,
            0,1,
            1,0,
            0,1,
            1,1,
        },
        primitive = Graphics.GL_TRIANGLES,
        sceneCoords = true,
        priority = priority,
        shader = shader,
        uniforms = uniforms,
    }
end

function greenRoomFX.onDrawBlock(v)
    if v.isHidden or v:mem(0x5A,FIELD_BOOL) or not blockutils.isOnScreen(v) then
        return
    end

    loadImages()

    local mode = registered[v.id]
    local bounds = getGroupBounds(v)
    local commonUniforms = {
        size = vector(v.width,v.height),
        worldPosition = vector(v.x,v.y),
        groupOrigin = vector(bounds.x,bounds.y),
        groupSize = vector(bounds.width,bounds.height),
    }

    if mode == "stars" then
        commonUniforms.time = lunatime.tick()
        commonUniforms.speed = DELTARUNE_TO_SMBX_SPEED
        commonUniforms.starTexture = wallRowImage

        drawQuad(v,STAR_PRIORITY,getStarShader(),commonUniforms)
    elseif mode == "floor" then
        local cameraObject = Camera.get()[1] or camera
        commonUniforms.cameraPosition = vector(cameraObject.x,cameraObject.y)
        drawQuad(v,FLOOR_PRIORITY,getReflectionShader(),commonUniforms)

        commonUniforms.cameraPosition = nil
        drawQuad(v,CHECKER_PRIORITY,getCheckerShader(),commonUniforms)
    end
end

function greenRoomFX.register(blockID,mode)
    loadImages()
    registered[blockID] = mode
    Graphics.sprites.block[blockID].img = blankImage
    blockmanager.registerEvent(blockID,greenRoomFX,"onDrawBlock")
end

return greenRoomFX
