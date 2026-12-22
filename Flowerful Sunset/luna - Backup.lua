local onlinePlay = require("scripts/onlinePlay")
local battleTimer = require("scripts/battleTimer")
local battlePlayer = require("scripts/battlePlayer")

local battleStars = require("scripts/battleStars")
battleStars.statusMessageColor = Color(1,1,0.25)

local characterLayerNames = {
    "sethaqua", --1/5 - 20%
    "yellowblue", --1/5 - 20%
    "greenorange", --1/5 - 20%
    "pinkorange", --1/5 - 20%
}

local characterLayerIndex = onlinePlay.createVariable("flowerfulCharacterLayer","uint8",true,0)

local showSethAqua = onlinePlay.createVariable("flowerfulSethAqua","uint8",true,0)
local showYellowBlue = onlinePlay.createVariable("flowerfulYellowBlue","uint8",true,0)
local showGreenOrange = onlinePlay.createVariable("flowerfulGreenOrange","uint8",true,0)
local showPinkOrange = onlinePlay.createVariable("flowerfulPinkOrange","uint8",true,0)

local TROPICAL_STARWALKER_UNDECIDED = 0
local TROPICAL_STARWALKER_HIDDEN = 1
local TROPICAL_STARWALKER_VISIBLE = 2

local tropicalStarwalkerState = onlinePlay.createVariable("flowerfulTropicalStarwalkerState","uint8",true,TROPICAL_STARWALKER_UNDECIDED)

local DOOR_WAITING = 0
local DOOR_A = 1
local DOOR_B = 2

local doorState = onlinePlay.createVariable("flowerfulDoorState","uint8",true,DOOR_WAITING)
local doorTimer = onlinePlay.createVariable("flowerfulDoorTimer","uint16",true,0)

local doorLayerA
local doorLayerB
local tropicalStarwalkerLayer
local appliedCharacterLayerIndex = -1
local appliedTropicalStarwalkerState = -1
local appliedDoorState = -1
local flowerManMusicActive = false
local starwalkerRNGValue = 0

local normalMusicPath = "Flowerful Sunset/sunsets.ogg"
local flowerManMusicPath = "Flowerful Sunset/flower_man.ogg"

local function isAuthority()
    return onlinePlay.currentMode ~= onlinePlay.MODE_CLIENT
end

local function showCharacterPairLayer()
    if showSethAqua.value and showSethAqua.value == 1 then
        local layer = Layer.get("sethaqua")

        if layer ~= nil then
            if i == index then
                layer:show(true)
            else
                layer:hide(true)
            end
        end
    end

    if showYellowBlue.value and showYellowBlue.value == 1 then
        local layer = Layer.get("yellowblue")

        if layer ~= nil then
            if i == index then
                layer:show(true)
            else
                layer:hide(true)
            end
        end
    end

    if showGreenOrange.value and showGreenOrange.value == 1 then
        local layer = Layer.get("greenorange")

        if layer ~= nil then
            if i == index then
                layer:show(true)
            else
                layer:hide(true)
            end
        end
    end

    if showPinkOrange.value and showPinkOrange.value == 1 then
        local layer = Layer.get("pinkorange")

        if layer ~= nil then
            if i == index then
                layer:show(true)
            else
                layer:hide(true)
            end
        end
    end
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
    if state == appliedDoorState or doorLayerA == nil or doorLayerB == nil then
        return
    end

    appliedDoorState = state

    if state == DOOR_A then
        doorLayerA:show(true)
        doorLayerB:hide(true)
    elseif state == DOOR_B then
        doorLayerA:hide(true)
        doorLayerB:show(true)
    else
        doorLayerA:hide(true)
        doorLayerB:hide(true)
    end
end

local function queueDoor()
    doorState.value = DOOR_WAITING
    doorTimer.value = RNG.randomInt(15,20)*64
end

local function updateFlowerManMusic()
    local shouldUseFlowerMan = battleTimer.inOvertime
        or (battleTimer.isActive and battleTimer.secondsLeft <= battleTimer.hurryTime)

    if shouldUseFlowerMan and not flowerManMusicActive then
        Section(0).music = flowerManMusicPath
        flowerManMusicActive = true
    elseif not shouldUseFlowerMan and flowerManMusicActive then
        Section(0).music = normalMusicPath
        flowerManMusicActive = false
    end
end

function onStart()
    doorLayerA = Layer.get("doorsolidA")
    doorLayerB = Layer.get("doorsolidB")
    tropicalStarwalkerLayer = Layer.get("THE ORIGINAL TROPICAL STARWALKER")

    applyTropicalStarwalkerState(TROPICAL_STARWALKER_HIDDEN)
    applyDoorState(DOOR_WAITING)
end

-- Queen's cool mixtape
local mixtapeSound = SFX.open(Misc.resolveSoundFile("flower_man"))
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

local function isActiveQueen(queenNPC)
    local data = queenNPC.data._basegame

    return (data.initialized and activePhantoStateMap[data.state])
end


local function getMixtapeVolumeForQueen(queenNPC)
    local maxVolume = 0

    for _,p in ipairs(Player.get()) do
        if (onlinePlay.currentMode == onlinePlay.MODE_OFFLINE or p.idx == battleCamera.onlineFollowedPlayerIdx) and battlePlayer.getPlayerIsActive(p) then
            local distanceX,distanceY = getDistanceGivenSectionWrap(queenNPC.x,queenNPC.y,queenNPC.width,queenNPC.height, p.x + p.width*0.5,p.y + p.height*0.5, queenNPC.sectionObj)
            local distance = math.sqrt(distanceX*distanceX + distanceY*distanceY)

            local volume = math.clamp(1 - (distance - mixtapeConstantRadius)/mixtapeFadeRadius,0,1)

            maxVolume = math.max(maxVolume,volume)
        end
    end

    return maxVolume
end


local function getMixtapeVolume()
    local queenExists = false
    local maxVolume = 0

    for _,queenNPC in NPC.iterate(958) do
        if isActiveQueen(queenNPC) then
            maxVolume = math.max(maxVolume,getMixtapeVolumeForQueen(queenNPC))
            queenExists = true
        end
    end

    return queenExists,maxVolume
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

function onTick()
    if isAuthority() then
        if characterLayerIndex.value == 0 then
            characterLayerIndex.value = RNG.randomInt(1,#characterLayerNames)
            local showPairList = {
                [0] = RNG.randomInt(1,5),
                [1] = RNG.randomInt(1,5),
                [2] = RNG.randomInt(1,5),
                [3] = RNG.randomInt(1,5),
            }
            if showPairList[0] == 1 then showSethAqua.value = 1 end
            if showPairList[1] == 1 then showYellowBlue.value = 1 end
            if showPairList[2] == 1 then showGreenOrange.value = 1 end
            if showPairList[3] == 1 then showPinkOrange.value = 1 end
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
                    doorState.value = RNG.randomInt(DOOR_A,DOOR_B)
                end
            end
        end
    end

    showCharacterPairLayer()
    applyTropicalStarwalkerState(tropicalStarwalkerState.value)
    applyDoorState(doorState.value)
    updateFlowerManMusic()

    local queenExists,mixtapeVolume = getMixtapeVolume()

    if queenExists then
        if mixtapeSoundObj == nil or not mixtapeSoundObj:isPlaying() then
            mixtapeSoundObj = SFX.play{sound = mixtapeSound,volume = mixtapeVolume*mixtapeMaxVolume,loops = 0}
        else
            mixtapeSoundObj.volume = mixtapeVolume*mixtapeMaxVolume
        end
    else
        if mixtapeSoundObj ~= nil and mixtapeSoundObj:isPlaying() then
            mixtapeSoundObj:stop()
        end
    end

    Audio.MusicVolume(approach(Audio.MusicVolume(),(1 - mixtapeVolume)*51,1))
end

function onWarp(w,p)
    doorState.value = DOOR_WAITING
    applyDoorState(DOOR_WAITING)
    SFX.play("gaster-vanish.mp3")

    if isAuthority() then
        queueDoor()
    end
end