local library = {}
local battleMessages = require("scripts/battleMessages")

registerEvent(library, "onEvent")
local alertSound = Misc.resolveSoundFile("assets/onoff_recover")

function library.onEvent(eventName)
    if eventName == "on_off_show" then
		battleMessages.spawnStatusMessage("The ON/OFF block is available again.",Color(1,0.3,0.2))
        SFX.play(alertSound)
    end
end

return library