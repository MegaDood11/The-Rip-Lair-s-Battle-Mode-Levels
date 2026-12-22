local sampleBlock = {}
local sampleBlockIDs = {}
local blockIDs = {}

local blockManager = require("blockManager")
local blockutils = require("blocks/blockutils")

function sampleBlock.register(id)
    table.insert(sampleBlockIDs, id)
    blockManager.registerEvent(id, sampleBlock, "onTickBlock")
	blockManager.registerEvent(id,sampleBlock,"onCollideBlock")
	registerEvent(sampleBlock,"onPostBlockHit")
    blockManager.registerEvent(id, sampleBlock, "onCameraDrawBlock")
	blockIDs[id] = true
end

--Sound effects that play when activated
local soundLibrary = {
"A# Lower.ogg",
"B Lower.ogg",
"Middle C.ogg",
"C#.ogg",
"D.ogg",
"D#.ogg",
"E.ogg",
"F.ogg",
"F#.ogg",
"G.ogg",
"G#.ogg",
"A.ogg",
"A#.ogg",
"B.ogg",
"C.ogg",
"C# Upper.ogg",
"D Upper.ogg",
}

function sampleBlock.onInitAPI()
    registerEvent(sampleBlock, "onTick")
end


function sampleBlock.onPostBlockHit(v, upper, pl)
	if not blockIDs[v.id] then return end
	local data = v.data
	data.visible = 12
	SFX.play(soundLibrary[v.data._settings.note + 1])
end

function sampleBlock.onTickBlock(v)
    v.data._basegame.touched = false
	local data = v.data
	if data.timer == nil then data.timer = 0 end
	if data.npcSteppedOn == nil then data.npcSteppedOn = 0 end
	
	local t = Player.get()
	data.c = data.c or nil
	
	for i=1,#t do
		local p = t[i]
		if data.timer > 0 then
			data.timer = data.timer - 1
			if p:isGroundTouching() then
				for k,m in Block.iterateIntersecting(p.x, p.y + p.height, p.x + p.width, p.y + p.height + 1) do
					if m.y >= p.y + p.height and Block.config[m.id].isMarimbaBlock and m.idx == v.idx then
						if not data.blockActive and p.keys.jump then 
							data.blockActive = true
							SFX.play(24)
							data.c = p
						end
					end
				end
			end
			if data.blockActive then
				data.c.speedY = -6
				if lunatime.tick() % 8 == 0 then
					Effect.spawn(78,data.c.x,data.c.y)
				end
			end
		else
			data.blockActive = false
			data.c = nil
		end
	end

	data.visible = (data.visible or 0) - 1
end

function sampleBlock.onCameraDrawBlock(v, cam)
	if v.data.visible <= 0 then
		local cam = Camera(cam)
		if not blockutils.visible(cam, v.x, v.y, v.width, v.height) then return end
		if v.isHidden or v:mem(0x5A, FIELD_BOOL) then return end
		local frame = 0
		if v.data._basegame.touched == false then
			frame = 1
			v.data.npcSteppedOn = 0
		end
		Graphics.drawImageToSceneWP(
			Graphics.sprites.block[v.id].img,
			v.x,
			v.y,
			0,
			v.height * frame,
			v.width,
			v.height,
			-65
		)
	end
end

function sampleBlock.onCollideBlock(v,n)
	local data = v.data
    if type(n) == "NPC" then
		local config = NPC.config[n.id]
		if n.y < v.y - 16 then
			v.data._basegame.touched = true
			if data.npcSteppedOn == 0 then 
				SFX.play(soundLibrary[v.data._settings.note + 1])
				data.npcSteppedOn = data.npcSteppedOn + 1
			end
		end
		
        if n:mem(0x138,FIELD_WORD) > 0 then
            return
        end
		
        if config == nil or not config.isheavy or config.noblockcollision or v.noblockcollision then
            return
        end
	end
end

return sampleBlock