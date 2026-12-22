local hasInitialized = false

local costume = {}

costume.playersList = {}

costume.laserID = 266
costume.laserConfig = {
    width = 32,
    height = 32,
    gfxwidth = 32,
    gfxheight = 32,
    gfxoffsetx = 0,
    gfxoffsety = 0,
    frames = 4,
    framespeed = 2,
    framestyle = 1,
}

local laserPropertiesList = table.unmap(costume.laserConfig)
local oldLaserConfig = {}

-- gets the filename within the costume's folder directory
local function getCostumeFilename(filename)
	return "costumes/link/Bowser/"..filename
end

function costume.onInit(p)
	-- Edit link's laser a little
	if costume.laserID ~= nil and (p.character == CHARACTER_LINK) then
		local config = NPC.config[costume.laserID]

		for _,name in ipairs(laserPropertiesList) do
			oldLaserConfig[name] = config[name]
			config[name] = costume.laserConfig[name]
		end
	end
	
end

function costume.onCleanup(p)
	local spot = table.ifind(costume.playersList,p)

	if spot ~= nil then
		table.remove(costume.playersList,spot)
	end
	
	-- Clean up the laser edit
	if costume.laserID ~= nil and (p.character == CHARACTER_LINK) then
		local config = NPC.config[costume.laserID]

		for _,name in ipairs(laserPropertiesList) do
			config[name] = oldLaserConfig[name] or config[name]
			oldLaserConfig[name] = nil
		end
	end
end

function costume.onDraw()

end

return costume
