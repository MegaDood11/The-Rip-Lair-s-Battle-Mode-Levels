local blackList = {1,2,3,4,5,6,7,9,10,13,14,15,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,33,34,35,36,37,38,39,40,42,43,44,45,48,49,53,54,57,58,67,68,69,71,72,73,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89,92,94,101,102,103,105,107,108,109,110,111,112,113,114,115,116,117,118,119,120,121,122,123,124,125,126,127,128,129,130,131,132,133,134,135,136,137,138,139,140,141,142,143,144,145,146,142,142,142,142,152,153,154,155,156,157,158,161,162,163,164,165,166,167,168,169,170,171,172,173,174,175,176,177,178,179,182,183,184,185,189,198,200,201,203,204,205,206,207,208,209,210,213,214,215,216,217,218,219,220,221,222,223,224,229,230,231,232,233,234,235,236,239,242,243,244,247,250,251,252,253,255,258,259,261,262,264,265,266,267,268,271,272,275,276,277,278,279,280,281,282,283,285,286,287,291,292,293,952,957,964}
local onlinePlay = require("scripts/onlinePlay")
local randomSpawnTimer = onlinePlay.createVariable("randomSpawnTimer","uint16",true,0)
local randomSpawnVariable = onlinePlay.createVariable("randomSpawnVariable","uint16",true,RNG.randomInt(1,1000))

function onTick()
	randomSpawnTimer.value = randomSpawnTimer.value + 1
	if randomSpawnTimer.value >= 80 then
	
		randomSpawnVariable.value = blackList[RNG.randomInt(1, #blackList)]
		
		local n = NPC.spawn(randomSpawnVariable.value, RNG.randomInt(-200000, -193503), RNG.randomInt(-200608, -197152), player.section, true)
		n.y = (n.y - n.height) + 32
		randomSpawnTimer.value = 0
		
		if n.id == 284 then
			n.ai1 = 286
		end
		
		if n.id == 56 or n.id == 435 or n.id == 290 or n.id == 254 then
			n.friendly = true
		end
	end
end