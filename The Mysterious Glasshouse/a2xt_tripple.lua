local tripple = {
	scrollSpeed = vector.zero2,
	texture = Graphics.loadImageResolved("ringAdingFoil.png"),
	noise = nil,
	distortion = 0,
	priority = -95,
	useFBRedirect = false,
	FBpriorities = nil
}

function tripple.onInitAPI()
	registerEvent(tripple, "onDraw", "onDraw", false);
end


local shader = Shader()
shader:compileFromFile(nil, "shaders/tripple.frag")

local capture = Graphics.CaptureBuffer(800, 600)
local resolution = vector(800,600)

local offset = vector(0,0)

local cam = Camera.get()[1]
function tripple.onDraw()
	offset = offset + tripple.scrollSpeed

	if tripple.useFBRedirect then
		for _,v in ipairs(tripple.FBpriorities) do
					
			capture:clear(v-0.001)
			
			Graphics.redirectCameraFB(capture, v-0.001, v+0.001)
			Graphics.drawScreen{texture=capture, priority = v+0.001}
			Graphics.drawScreen{
			texture = tripple.texture,
			shader = shader,
			priority = v+0.001,
			uniforms = {
				iResolution = vector(800,600),
				iOffset = -offset,
				iCam = vector(cam.x-player.sectionObj.boundary.left,cam.y-player.sectionObj.boundary.top),
				iNoise = tripple.noise or Graphics.sprites.hardcoded["53-1"].img,
				iMask = capture,
				iDistortion = tripple.distortion*0.025
			}
		}
		end
	else
		capture:captureAt(tripple.priority)
		Graphics.drawScreen{
			texture = tripple.texture,
			shader = shader,
			priority = tripple.priority,
			uniforms = {
				iResolution = vector(800,600),
				iOffset = -offset,
				-- iCam = vector(cam.x-player.sectionObj.boundary.left,cam.y-player.sectionObj.boundary.top),
				iCam = vector(player.sectionObj.boundary.left,player.sectionObj.boundary.top),
				iNoise = tripple.noise or Graphics.sprites.hardcoded["53-1"].img,
				iMask = capture,
				iDistortion = tripple.distortion*0.025
			}
		}
	end
end


return tripple;