local battleGeneral = require("scripts/battleGeneral")
local battleTimer = require("scripts/battleTimer")

local flowerManMusic = {}


battleTimer.hurryTime = 75


flowerManMusic.normalMusicPath = "Flowerful Sunset/sunsets.ogg"
flowerManMusic.hurryMusicPath = "Flowerful Sunset/flowerman.ogg"


flowerManMusic.STATE = {
    NORMAL_MUSIC = 0,
    FADING = 1,
    HURRY_MUSIC = 2,
}


flowerManMusic.state = flowerManMusic.STATE.NORMAL_MUSIC
flowerManMusic.stateTimer = 0

flowerManMusic.fadingVolume = 1
flowerManMusic.extraVolume = 1


function flowerManMusic.shouldActivate()
    if battleGeneral.musicShouldSpeedUpFuncs[battleGeneral.mode] ~= nil and battleGeneral.musicShouldSpeedUpFuncs[battleGeneral.mode]() then
        return true
    end

    if battleTimer.isActive and battleTimer.secondsLeft <= (battleTimer.hurryTime + 1) then
        return true
    end

    return false
end


function flowerManMusic.onTick()
    if flowerManMusic.state == flowerManMusic.STATE.NORMAL_MUSIC then
        if flowerManMusic.shouldActivate() then
            flowerManMusic.state = flowerManMusic.STATE.FADING
            flowerManMusic.stateTimer = 0
        end
    elseif flowerManMusic.state == flowerManMusic.STATE.FADING then
        flowerManMusic.fadingVolume = math.max(0,flowerManMusic.fadingVolume - 1/64)
        flowerManMusic.stateTimer = flowerManMusic.stateTimer + 1

        if flowerManMusic.stateTimer >= 80 then
            flowerManMusic.state = flowerManMusic.STATE.HURRY_MUSIC
            flowerManMusic.stateTimer = 0

            Section(0).music = flowerManMusic.hurryMusicPath
            flowerManMusic.fadingVolume = 1
        end
    end

    Audio.MusicVolume(51*flowerManMusic.fadingVolume*flowerManMusic.extraVolume)
end


function flowerManMusic.onInitAPI()
    registerEvent(flowerManMusic,"onTick")
end


return flowerManMusic