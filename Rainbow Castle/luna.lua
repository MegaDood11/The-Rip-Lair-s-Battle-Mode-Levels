local onlinePlay = require("scripts/onlinePlay")
local faller = require("faller")
local lineguide = require("lineguide")

lineguide.registerNpcs(585)

local blockRespawning = require("scripts/blockRespawning")

blockRespawning.defaultRespawnTime = 24*30