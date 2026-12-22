local onlinePlay = require("scripts/onlinePlay")
local battleTimer = require("scripts/battleTimer")
local battlePlayer = require("scripts/battlePlayer")
local battleCamera = require("scripts/battleCamera")

local flowerManMusic = require("flowerManMusic")
local flowerManLyrics = require("flowerManLyrics")

local backgroundSun = require("backgroundSun")
local sunShadowEffect = require("sunShadowEffect")

local flowerfulSunset = {}

local battleStars = require("scripts/battleStars")
battleStars.statusMessageColor = Color(1,1,0.25)

local characterLayerNames = {
    "sethaqua",
    "yellowblue",
    "greenorange",
    "pinkorange",
}

local showSethAqua = onlinePlay.createVariable("flowerfulSethAqua","uint8",true,0)
local showYellowBlue = onlinePlay.createVariable("flowerfulYellowBlue","uint8",true,0)
local showGreenOrange = onlinePlay.createVariable("flowerfulGreenOrange","uint8",true,0)
local showPinkOrange = onlinePlay.createVariable("flowerfulPinkOrange","uint8",true,0)
local pairLayerRollComplete = onlinePlay.createVariable("flowerfulPairLayerRollComplete","uint8",true,0)

local TROPICAL_STARWALKER_UNDECIDED = 0
local TROPICAL_STARWALKER_HIDDEN = 1
local TROPICAL_STARWALKER_VISIBLE = 2

local tropicalStarwalkerState = onlinePlay.createVariable("flowerfulTropicalStarwalkerState","uint8",true,TROPICAL_STARWALKER_UNDECIDED)

local DOOR_WAITING = 0
local DOOR_A = 1
local DOOR_B = 2
local DOOR_C = 3
local DOOR_D = 4
local DOOR_E = 5
local DOOR_F = 6
local DOOR_G = 7
local DOOR_H = 8
local DOOR_I = 9
local DOOR_J = 10
local DOOR_K = 11
local DOOR_L = 12

local doorStates = {
    DOOR_A,DOOR_B,DOOR_C,DOOR_D,
    DOOR_E,DOOR_F,DOOR_G,DOOR_H,
    DOOR_I,DOOR_J,DOOR_K,DOOR_L,
}

local doorLayerNames = {
    "doorsolidA","doorsolidB","doorsolidC","doorsolidD",
    "doorsolidE","doorsolidF","doorsolidG","doorsolidH",
    "doorsolidI","doorsolidJ","doorsolidK","doorsolidL",
}

local doorState = onlinePlay.createVariable("flowerfulDoorState","uint8",true,DOOR_WAITING)
local doorTimer = onlinePlay.createVariable("flowerfulDoorTimer","uint16",true,0)

local doorLayers = {}
local tropicalStarwalkerLayer
local appliedCharacterLayerMask = -1
local appliedTropicalStarwalkerState = -1
local appliedDoorState = -1
local flowerManMusicActive = false
local starwalkerRNGValue = 0

local function isAuthority()
    return onlinePlay.currentMode ~= onlinePlay.MODE_CLIENT
end

local function getCharacterLayerMask()
    local mask = 0

    if showSethAqua.value == 1 then
        mask = mask + 1
    end
    if showYellowBlue.value == 1 then
        mask = mask + 2
    end
    if showGreenOrange.value == 1 then
        mask = mask + 4
    end
    if showPinkOrange.value == 1 then
        mask = mask + 8
    end

    return mask
end

local function applyCharacterPairLayers(forceHidden)
    local mask = 0

    if not forceHidden and pairLayerRollComplete.value == 1 then
        mask = getCharacterLayerMask()
    end

    if mask == appliedCharacterLayerMask then
        return
    end

    appliedCharacterLayerMask = mask

    for i,name in ipairs(characterLayerNames) do
        local layer = Layer.get(name)

        if layer ~= nil then
            local bit = 2^(i - 1)

            if math.floor(mask/bit)%2 == 1 then
                layer:show(true)
            else
                layer:hide(true)
            end
        end
    end
end

local function rollCharacterPairLayers()
    showSethAqua.value = (RNG.randomInt(1,4) == 1) and 1 or 0
    showYellowBlue.value = (RNG.randomInt(1,4) == 1) and 1 or 0

    showGreenOrange.value = 0
    showPinkOrange.value = 0

    local orangePairRoll = RNG.randomInt(1,8)

    if orangePairRoll == 1 then
        showGreenOrange.value = 1
    elseif orangePairRoll == 2 then
        showPinkOrange.value = 1
    end

    if getCharacterLayerMask() == 0 then
        local guaranteedRoll = RNG.randomInt(1,6)

        if guaranteedRoll <= 2 then
            showSethAqua.value = 1
        elseif guaranteedRoll <= 4 then
            showYellowBlue.value = 1
        elseif guaranteedRoll == 5 then
            showGreenOrange.value = 1
        else
            showPinkOrange.value = 1
        end
    end

    pairLayerRollComplete.value = 1
end

local function applyTropicalStarwalkerState(state)
    if state == appliedTropicalStarwalkerState or tropicalStarwalkerLayer == nil then
        return
    end

    appliedTropicalStarwalkerState = state

    if state == TROPICAL_STARWALKER_VISIBLE then
        tropicalStarwalkerLayer:show(true)
    else
        tropicalStarwalkerLayer:hide(true)
    end
end

local function applyDoorState(state)
    if state == appliedDoorState then
        return
    end

    appliedDoorState = state

    for i = 1,#doorLayerNames do
        local layer = doorLayers[i]

        if layer ~= nil then
            if state == doorStates[i] then
                layer:show(true)
            else
                layer:hide(true)
            end
        end
    end
end

local function queueDoor()
    doorState.value = DOOR_WAITING
    doorTimer.value = RNG.randomInt(15,20)*64
end

function flowerfulSunset.onStart()
    for i = 1,#doorLayerNames do
        doorLayers[i] = Layer.get(doorLayerNames[i])
    end

    tropicalStarwalkerLayer = Layer.get("THE ORIGINAL TROPICAL STARWALKER")

    applyCharacterPairLayers(true)
    applyTropicalStarwalkerState(TROPICAL_STARWALKER_HIDDEN)
    applyDoorState(DOOR_WAITING)
end

-- Flowery's cool mixtape
local mixtapeSound = SFX.open(Misc.resolveSoundFile("flowerman_cut"))
local mixtapeSoundObj

local mixtapeConstantRadius = 192
local mixtapeFadeRadius = 800

local mixtapeMaxVolume = 0.5


-- Gets the distance between a box and a goal point.
-- If it would be faster to wrap around than it would be to move normally, it will move
-- in the opposite direction in the expectation that it will wrap.
local function getDistanceGivenSectionWrap(x,y,width,height, goalX,goalY, sectionObj)
    local bounds = sectionObj.boundary

    local dx = goalX - (x + width*0.5)
    local dy = goalY - (y + height*0.5)

    -- Horizontal wrap
    if sectionObj.wrapH then
        if dx > 0 then -- B is below A
            -- Would it be faster to go up and wrap around?
            local preWrapDistance = math.max(0,(x + width) - bounds.left)
            local postWrapDistance = math.max(0,(bounds.right + width*0.5) - goalX)
            local totalDistance = preWrapDistance + postWrapDistance

            if totalDistance < dx then
                dx = -totalDistance
            end
        elseif dx < 0 then -- B is above A
            -- Would it be faster to go down and wrap around?
            local preWrapDistance = math.max(0,bounds.right - x)
            local postWrapDistance = math.max(0,goalX - (bounds.left - width*0.5))
            local totalDistance = preWrapDistance + postWrapDistance

            if totalDistance < -dx then
                dx = totalDistance
            end
        end
    end

    -- Vertical wrap
    if sectionObj.wrapV then
        if dy > 0 then -- B is below A
            -- Would it be faster to go up and wrap around?
            local preWrapDistance = math.max(0,(y + height) - bounds.top)
            local postWrapDistance = math.max(0,(bounds.bottom + height*0.5) - goalY)
            local totalDistance = preWrapDistance + postWrapDistance

            if totalDistance < dy then
                dy = -totalDistance
            end
        elseif dy < 0 then -- B is above A
            -- Would it be faster to go down and wrap around?
            local preWrapDistance = math.max(0,bounds.bottom - y)
            local postWrapDistance = math.max(0,goalY - (bounds.top - height*0.5))
            local totalDistance = preWrapDistance + postWrapDistance

            if totalDistance < -dy then
                dy = totalDistance
            end
        end
    end

    return dx,dy
end


local activePhantoStateMap = table.map{3,4,6,7,8}

local function isActiveFlowery(floweryNPC)
    local data = floweryNPC.data._basegame

    return (data.initialized and activePhantoStateMap[data.state])
end


local function getMixtapeVolumeForFlowery(floweryNPC)
    local maxVolume = 0

    for _,p in ipairs(Player.get()) do
        if (onlinePlay.currentMode == onlinePlay.MODE_OFFLINE or p.idx == battleCamera.onlineFollowedPlayerIdx) and battlePlayer.getPlayerIsActive(p) then
            local distanceX,distanceY = getDistanceGivenSectionWrap(floweryNPC.x,floweryNPC.y,floweryNPC.width,floweryNPC.height, p.x + p.width*0.5,p.y + p.height*0.5, floweryNPC.sectionObj)
            local distance = math.sqrt(distanceX*distanceX + distanceY*distanceY)

            local volume = math.clamp(1 - (distance - mixtapeConstantRadius)/mixtapeFadeRadius,0,1)

            maxVolume = math.max(maxVolume,volume)
        end
    end

    return maxVolume
end


local function getMixtapeVolume()
    if flowerManMusic.state == flowerManMusic.STATE.HURRY_MUSIC then
        return false,0
    end

    local floweryExists = false
    local maxVolume = 0

    for _,floweryNPC in NPC.iterate(958) do
        if isActiveFlowery(floweryNPC) then
            maxVolume = math.max(maxVolume,getMixtapeVolumeForFlowery(floweryNPC))
            floweryExists = true
        end
    end

    return floweryExists,maxVolume
end


-- takes start and makes it get closer to goal, at speed change
local function approach(start,goal,change)
    if start > goal then
        return math.max(goal,start - change)
    elseif start < goal then
        return math.min(goal,start + change)
    else
        return goal
    end
end

function flowerfulSunset.onTick()
    if isAuthority() then
        if pairLayerRollComplete.value == 0 then
            rollCharacterPairLayers()
        end

        if tropicalStarwalkerState.value == TROPICAL_STARWALKER_UNDECIDED then
            starwalkerRNGValue = RNG.randomInt(1,10)
            if starwalkerRNGValue == 1 then --10%
                tropicalStarwalkerState.value = TROPICAL_STARWALKER_VISIBLE
            else
                tropicalStarwalkerState.value = TROPICAL_STARWALKER_HIDDEN
            end
        end

        if doorState.value == DOOR_WAITING then
            if doorTimer.value <= 0 then
                queueDoor()
            else
                doorTimer.value = doorTimer.value - 1

                if doorTimer.value <= 0 then
                    doorState.value = RNG.irandomEntry(doorStates)
                end
            end
        end
    end

    applyCharacterPairLayers(false)
    applyTropicalStarwalkerState(tropicalStarwalkerState.value)
    applyDoorState(doorState.value)

    local floweryExists,mixtapeVolume = getMixtapeVolume()

    if floweryExists then
        if mixtapeSoundObj == nil or not mixtapeSoundObj:isPlaying() then
            mixtapeSoundObj = SFX.play{sound = mixtapeSound,volume = mixtapeVolume*mixtapeMaxVolume,loops = 0}
        else
            mixtapeSoundObj.volume = mixtapeVolume*mixtapeMaxVolume*flowerManMusic.fadingVolume
        end
    else
        if mixtapeSoundObj ~= nil and mixtapeSoundObj:isPlaying() then
            mixtapeSoundObj:stop()
        end
    end

    flowerManMusic.extraVolume = (1 - mixtapeVolume)
end

function flowerfulSunset.onWarp(w,p)
    doorState.value = DOOR_WAITING
    applyDoorState(DOOR_WAITING)
    SFX.play("gaster-vanish.mp3")

    if isAuthority() then
        queueDoor()
    end
end

registerEvent(flowerfulSunset,"onStart")
registerEvent(flowerfulSunset,"onTick")
registerEvent(flowerfulSunset,"onWarp")
