--------------------------------------------------
-- Level code
-- Created 0:36 2026-7-1
--------------------------------------------------

local battleGeneral = require("scripts/battleGeneral")
local onlinePlay = require("scripts/onlinePlay")

battleTimer = require("scripts/battleTimer")
battleOptions = require("scripts/battleOptions")

local sky = {}
local skyalt = {}

local songchoice = 0

-- Run code on level start
function onStart()
	sky = player.sectionObj.background:get("sky")
	skyalt = player.sectionObj.background:get("skyalt")
	sky.opacity = 1
	skyalt.opacity = 0
	
	songchoice = RNG.randomInt(0, 1)
	if songchoice == 1 then
		Audio.MusicChange(0, "Pool Party/It Runs Through Me (feat. De La Soul).ogg")
	end
end

-- Run code every frame (~1/65 second)
-- (code will be executed before game logic will be processed)
function onTick()
	if songchoice == 1 then
		sky.opacity = 0
		skyalt.opacity = 1
	end
end

-- Run code when internal event of the SMBX Engine has been triggered
-- eventName - name of triggered event
function onEvent(eventName)
    --Your code here
end