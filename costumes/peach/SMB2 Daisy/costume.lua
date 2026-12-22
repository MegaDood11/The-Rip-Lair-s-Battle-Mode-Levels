local goaltape = require("npcs/ai/goaltape")

local costume = {}

goaltape.registerVictoryPose("SMB2-Daisy",28,28)
goaltape.text.characterNames[CHARACTER_PEACH] = {name = "DAISY",color = Color.fromHexRGBA(0xff6a00FF)}

return costume