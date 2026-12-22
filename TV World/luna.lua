--------------------------------------------------
-- Level code
-- Created 19:35 2025-12-7
--------------------------------------------------

-- core scripts
local battleGeneral = require("scripts/battleGeneral")
local onlinePlay = require("scripts/onlinePlay")
local battleMessages = require("scripts/battleMessages")
local configFileReader = require("configFileReader")

battleTimer = require("scripts/battleTimer")
battleOptions = require("scripts/battleOptions")

-- Preload Tenna's large animation atlas while the level itself is loading.
-- Keeping references here also prevents the loaded images from being collected.
local tennaPreloadedImages = {
    Graphics.loadImageResolved("tenna-cabbage-atlas.png"),
    Graphics.loadImageResolved("npc-982e.png"),
}
local tennaPreloadedConfig = NPC.config[982]

-- images
local introcurtain = Graphics.loadImage("introcurtain.png")
local tvtimeanim = Graphics.loadImage("tvtimeanim.png")

-- image modifiers
local curtainY = 0
local curtainvelocity = 0.25

local tvtimeanimframe = 158
local tvtimeanimopac = 1

-- sound effects
local itstvtime = "its_tv_time.wav"

-- TV World stage settings
local TVTIME_MUSIC = "TV World/tvtime.ogg"

local mikeLayerNames = {
    "motormouthmike",
    "cowboymike",
    "pluey",
}

local setPieceLayerNames = {
    "mainboardA",
    "mainboardB",
    "chef game",
    "suzilla",
    "ranchers",
    "lightners",
}

local tvTimeMusicActive = false

local function getRoundEndBackgroundSettings()
    local settings = {
        img = "broundclear.png",
        repeatX = true,
        repeatY = true,
        speedX = 1.5,
        speedY = -1.5,
        frames = 29,
        framespeed = 3,
        priority = 5.5,
        depth = "INFINITE",
    }

    local path = Misc.resolveFile("background2-12.txt")

    if path ~= nil then
        local parsed = configFileReader.parseWithHeaders(path,{},{},false,false)

        if parsed ~= nil then
            for _,part in ipairs(parsed) do
                if part._header == "back" then
                    settings.img = part.img or settings.img
                    settings.repeatX = (part.repeatX ~= nil) and part.repeatX or settings.repeatX
                    settings.repeatY = (part.repeatY ~= nil) and part.repeatY or settings.repeatY
                    settings.speedX = tonumber(part.speedX) or settings.speedX
                    settings.speedY = tonumber(part.speedY) or settings.speedY
                    settings.frames = tonumber(part.frames) or settings.frames
                    settings.framespeed = tonumber(part.framespeed) or settings.framespeed
                    settings.priority = tonumber(part.priority) or settings.priority
                    settings.depth = part.depth or settings.depth
                    break
                end
            end
        end
    end

    return settings
end

local roundEndBackgroundSettings = getRoundEndBackgroundSettings()
local roundEndStars = Graphics.loadImageResolved(roundEndBackgroundSettings.img)
local roundEndImpactSFX = Misc.resolveSoundFile("bgimpact") or "bgimpact.ogg"
local ROUND_END_STAR_FRAMES = roundEndBackgroundSettings.frames
local ROUND_END_STAR_FRAME_SPEED = roundEndBackgroundSettings.framespeed
local ROUND_END_STAR_TILE_WIDTH = roundEndStars.width
local ROUND_END_STAR_TILE_HEIGHT = roundEndStars.height / ROUND_END_STAR_FRAMES
local ROUND_END_STAR_PRIORITY = roundEndBackgroundSettings.priority
local ROUND_END_STAR_REPEAT_X = roundEndBackgroundSettings.repeatX
local ROUND_END_STAR_REPEAT_Y = roundEndBackgroundSettings.repeatY
local ROUND_END_STAR_SCROLL_SPEED_X = roundEndBackgroundSettings.speedX
local ROUND_END_STAR_SCROLL_SPEED_Y = roundEndBackgroundSettings.speedY
local ROUND_END_FALL_GRAVITY = 0.45
local ROUND_END_INITIAL_FALL_SPEED = 8
local ROUND_END_BOUNCE_SPEEDS = {12,8,5,3}

local roundEndOverlayActive = false
local roundEndOverlayOffsetY = 0
local roundEndOverlaySpeedY = 0
local roundEndOverlayBounceCount = 0
local roundEndOverlaySettled = false
local roundEndOverlayScrollX = 0
local roundEndOverlayScrollY = 0

-- Field of Hopes and Dreams-style door mechanic.
-- Only one travel direction is active at a time. After a door is used,
-- both doors disappear and another direction appears after a random delay.
local doorMode = onlinePlay.createVariable("tvWorldDoorMode","uint16",true,0)
local doorDelay = onlinePlay.createVariable("tvWorldDoorDelay","uint16",true,0)
local doorScheduleActive = false
local doorSolidA = nil
local doorSolidB = nil

local function hideDoorWarps()
    if doorSolidA ~= nil then
        doorSolidA:hide(true)
    end

    if doorSolidB ~= nil then
        doorSolidB:hide(true)
    end
end

local function scheduleDoorActivation()
    if doorScheduleActive then
        return
    end

    doorScheduleActive = true

    Routine.run(function()
        doorMode.value = RNG.randomInt(0,1)
        doorDelay.value = RNG.randomInt(15,30)

        Routine.waitSeconds(doorDelay.value)

        -- Keep both hidden until the chosen direction is revealed.
        hideDoorWarps()

        if doorMode.value == 0 then
            if doorSolidA ~= nil then
                doorSolidA:show(true)
            end
        else
            if doorSolidB ~= nil then
                doorSolidB:show(true)
            end
        end

        doorScheduleActive = false
    end)
end

local function setNormalMusicPlayback()
    if Audio.MusicSetSpeed ~= nil then
        Audio.MusicSetSpeed(1)
    end

    if Audio.MusicSetTempo ~= nil then
        Audio.MusicSetTempo(1)
    end

    if Audio.MusicSetPitch ~= nil then
        Audio.MusicSetPitch(1)
    end

    battleGeneral.musicIsSpedUp = false
end

local function showOneRandomLayer(layerNames)
    -- Hide every candidate first so level restarts cannot retain an old choice.
    for _,layerName in ipairs(layerNames) do
        local layer = Layer.get(layerName)

        if layer ~= nil then
            layer:hide(true)
        end
    end

    -- One candidate is always selected and shown.
    local selectedName = layerNames[RNG.randomInt(1,#layerNames)]
    local selectedLayer = Layer.get(selectedName)

    if selectedLayer ~= nil then
        selectedLayer:show(true)
    end

    return selectedName
end

local function keepTennaActiveOffscreen()
    for _,v in ipairs(NPC.get(982)) do
        -- Force SMBX2 to initialize and update Tenna even when he is outside
        -- every active camera. Refreshing both values prevents despawning.
        v:mem(0x124,FIELD_BOOL,true)
        v:mem(0x12A,FIELD_WORD,180)
        v.despawnTimer = math.max(v.despawnTimer,180)
    end
end

local function finalStretchIsActive()
    return battleTimer.isActive
       and (battleTimer.inOvertime or battleTimer.secondsLeft <= battleTimer.hurryTime)
end

local function startTVTimeMusic()
    if tvTimeMusicActive then
        return
    end

    tvTimeMusicActive = true

    -- Disable Battle Arena's final-stretch music manipulation for this stage.
    battleGeneral.musicCanSpeedUp = false
    setNormalMusicPlayback()

    -- Store the new section music as well as changing the currently playing track.
    -- Section music automatically loops, so tvtime.ogg will continue until the match ends.
    Section(0).music = TVTIME_MUSIC

    if not battleGeneral.musicMuted() then
        Audio.MusicChange(0,TVTIME_MUSIC)
        setNormalMusicPlayback()
    end
end

-- intro stuff

--[[
Routine.run(function ()
    Routine.wait(1.5)
    SFX.play(itstvtime)
    tvtimeanimframe = 0
    Routine.wait(0.03)
    for i = 0,156,1 do
        tvtimeanimframe = tvtimeanimframe + 1
        Routine.wait(0.03)
    end
    for i = 0,20,1 do
        tvtimeanimopac = tvtimeanimopac - 0.05
        Routine.wait(0.05)
    end
end)
]]

-- Run code on level start
function onStart()
    roundEndOverlayActive = false
    roundEndOverlayOffsetY = 0
    roundEndOverlaySpeedY = 0
    roundEndOverlayBounceCount = 0
    roundEndOverlaySettled = false
    roundEndOverlayScrollX = 0
    roundEndOverlayScrollY = 0

    doorSolidA = Layer.get("doorsolidA")
    doorSolidB = Layer.get("doorsolidB")
    hideDoorWarps()
    doorScheduleActive = false
    scheduleDoorActivation()
    -- Reference the preload objects from an event closure so they remain alive
    -- for the whole match instead of only during the initial script load.
    local _ = tennaPreloadedImages[1]
    _ = tennaPreloadedImages[2]
    _ = tennaPreloadedConfig

    tvTimeMusicActive = false

    -- This is also set in battleConfig.ini, but assigning it here keeps the
    -- stage safe if Battle Arena reloads or replaces its level configuration.
    battleGeneral.musicCanSpeedUp = false
    setNormalMusicPlayback()

    showOneRandomLayer(mikeLayerNames)
    showOneRandomLayer(setPieceLayerNames)

    keepTennaActiveOffscreen()
end

local function updateRoundEndOverlay()
    if battleMessages.victoryActive and not roundEndOverlayActive then
        roundEndOverlayActive = true
        roundEndOverlayOffsetY = -camera.height - ROUND_END_STAR_TILE_HEIGHT - 80
        roundEndOverlaySpeedY = ROUND_END_INITIAL_FALL_SPEED
        roundEndOverlayBounceCount = 0
        roundEndOverlaySettled = false
        roundEndOverlayScrollX = 0
        roundEndOverlayScrollY = 0
    end

    if not roundEndOverlayActive then
        return
    end

    roundEndOverlayScrollX = roundEndOverlayScrollX + ROUND_END_STAR_SCROLL_SPEED_X
    roundEndOverlayScrollY = roundEndOverlayScrollY + ROUND_END_STAR_SCROLL_SPEED_Y

    if not roundEndOverlaySettled then
        roundEndOverlaySpeedY = roundEndOverlaySpeedY + ROUND_END_FALL_GRAVITY
        roundEndOverlayOffsetY = roundEndOverlayOffsetY + roundEndOverlaySpeedY

        if roundEndOverlayOffsetY >= -80 then
            roundEndOverlayOffsetY = -80
            SFX.play(roundEndImpactSFX)

            if roundEndOverlayBounceCount < #ROUND_END_BOUNCE_SPEEDS then
                roundEndOverlaySpeedY = -ROUND_END_BOUNCE_SPEEDS[roundEndOverlayBounceCount + 1]
                roundEndOverlayBounceCount = roundEndOverlayBounceCount + 1
            else
                roundEndOverlaySpeedY = 0
                roundEndOverlaySettled = true
            end
        end
    end
end

-- Run code every frame (~1/65 second)
-- (code will be executed before game logic will be processed)
function onTick()
    keepTennaActiveOffscreen()
    updateRoundEndOverlay()

    curtainY = curtainY - curtainvelocity
    curtainvelocity = curtainvelocity + 0.25

    if finalStretchIsActive() then
        startTVTimeMusic()
    end
end

-- Run code when internal event of the SMBX Engine has been triggered
-- eventName - name of triggered event
function onEvent(eventName)
    --Your code here
end


function onWarp(w,p)
    -- Match Field of Hopes and Dreams: the pair vanishes immediately after use,
    -- then reappears later with a newly randomized active direction.
    hideDoorWarps()
    SFX.play("gaster-vanish.mp3")
    doorScheduleActive = false
    scheduleDoorActivation()
end

function onCameraDraw(camIdx)
    if not roundEndOverlayActive then
        return
    end

    local cam = Camera(camIdx)
    local frame = math.floor(lunatime.tick() / ROUND_END_STAR_FRAME_SPEED) % ROUND_END_STAR_FRAMES
    local sourceY = frame * ROUND_END_STAR_TILE_HEIGHT
    local panelTop = cam.y + roundEndOverlayOffsetY
    local scrollX = roundEndOverlayScrollX % ROUND_END_STAR_TILE_WIDTH
    local scrollY = roundEndOverlayScrollY % ROUND_END_STAR_TILE_HEIGHT

    local startX = cam.x - scrollX
    local startY = panelTop - scrollY
    local columnCount = 1
    local rowCount = 1

    if ROUND_END_STAR_REPEAT_X then
        startX = startX - ROUND_END_STAR_TILE_WIDTH
        columnCount = math.ceil(cam.width / ROUND_END_STAR_TILE_WIDTH) + 2
    end

    if ROUND_END_STAR_REPEAT_Y then
        startY = startY - ROUND_END_STAR_TILE_HEIGHT
        rowCount = math.ceil(cam.height / ROUND_END_STAR_TILE_HEIGHT) + 3
    end

    for row = 0,rowCount - 1 do
        local y = startY + row * ROUND_END_STAR_TILE_HEIGHT

        for column = 0,columnCount - 1 do
            local x = startX + column * ROUND_END_STAR_TILE_WIDTH

            Graphics.drawImageToSceneWP(
                roundEndStars,
                x,y,
                0,sourceY,
                ROUND_END_STAR_TILE_WIDTH,ROUND_END_STAR_TILE_HEIGHT,
                ROUND_END_STAR_PRIORITY
            )
        end
    end
end

function onDraw()
    Graphics.drawImageWP(introcurtain, 0, curtainY, 1, 0)
    --Graphics.drawImageWP(tvtimeanim, 240, 180, 0, tvtimeanimframe * 240, 320, 240, tvtimeanimopac, 1)
end
