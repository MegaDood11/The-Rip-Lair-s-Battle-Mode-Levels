local flowerManMusic = require("flowerManMusic")

local textplus = require("textplus")

local flowerManLyrics = {}


flowerManLyrics.textFormat = {
    font = textplus.loadFont("flowerManLyricsFont.ini"),
}
flowerManLyrics.textScale = 2

flowerManLyrics.insideColorLeft = Color.fromHexRGB(0x008000)*0.5
flowerManLyrics.outlineColorLeft = Color.fromHexRGB(0xFFFFFF)*0.5
flowerManLyrics.insideColorRight = Color.fromHexRGB(0xE0FF00)*0.5
flowerManLyrics.outlineColorRight = Color.fromHexRGB(0x000000)*0.5

flowerManLyrics.glowInstanceCount = 8

flowerManLyrics.offsetY = 40


flowerManLyrics.lines = {
    {
        startTime = 0,    
        text = "",
    },
    {
        startTime = 24,   
        text = "Ten feet twen-ty the Flow-er Man",
        notes = {{24,24.09},{24.38,24.47},{24.75,25.03},{25.03,25.31},{25.31,25.5},{25.5,25.88},{25.88,25.97},{26.25,27}},
    },
    {
        startTime = 27.38,
        text = "Is wai-ting for the touch of his hand",
        notes = {{27.38,27.75},{27.75,28.12},{28.12,28.5},{28.5,28.69},{28.78,28.88},{29.06,29.44},{29.44,29.62},{29.62,30},{30,30.75}}
    },
    {
        startTime = 30.75,
        text = "Straight-en-ing pe-tals out with-out a plan",
        notes = {{30.75,31.03},{31.03,31.31},{31.31,31.5},{31.5,31.78},{31.78,31.88},{32.06,32.44},{32.44,32.62},{32.62,32.81},{32.81,33},{33,33.75}}
    },
    {
        startTime = 33.75,
        text = "Like the eve-ry dai-ly",
        notes = {{33.75,34.12},{34.12,34.5},{34.5,34.88},{34.88,35.25},{35.25,35.62},{35.62,36}},
    },
    {
        startTime = 36,   
        text = "Wish that both-ers the Flow-er Man",
        notes = {{36,36.09},{36.38,36.47},{36.75,37.03},{37.03,37.31},{37.31,37.5},{37.5,37.88},{37.88,37.97},{38.25,39}},
    },
    {
        startTime = 39.38,
        text = "Could I do some-thing to make him laugh",
        notes = {{39.38,39.75},{39.75,40.12},{40.12,40.5},{40.5,40.69},{40.78,40.88},{41.06,41.44},{41.44,41.62},{41.62,42},{42,42.75}},
    },
    {
        startTime = 42.75,
        text = "In-side my lit-tle cham-ber made of glass",
        notes = {{42.75,43.03},{43.03,43.31},{43.31,43.5},{43.5,43.78},{43.78,43.88},{44.06,44.44},{44.44,44.62},{44.62,44.81},{44.81,45},{45,45.75}},
    },
    {
        startTime = 45.75,
        text = "So he lived the",
        notes = {{45.75,46.12},{46.12,46.5},{46.5,46.88},{46.88,47.25}},
    },
    {
        startTime = 47.25,
        text = "Flow-er Man, Flow-er Man",
        notes = {{47.25,47.62},{47.62,48},{48,48.75},{48.75,49.12},{49.12,49.5},{49.5,50.25}},
        glow = true,
    },
    {
        startTime = 50.25,
        text = "With his heart in the sand",
        notes = {{50.25,50.44},{50.53,50.72},{50.81,51.38},{51.75,51.94},{52.03,52.22},{52.31,52.88}},
        glow = true,
    },
    {
        startTime = 53.06,
        text = "So he stands",
        notes = {{53.06,53.62},{53.62,54},{54,54.75}},
        glow = true,
    },
    {
        startTime = 55.12,
        text = "To watch the whole wide world",
        notes = {{55.12,55.5},{55.5,55.88},{55.88,56.25},{56.25,56.62},{56.62,56.91},{56.91,57.75}},
        glow = true,
    },
    {
        startTime = 57.94,
        text = "From a can",
        notes = {{57.94,58.12},{58.12,58.31},{58.31,59.25}},
        glow = true,
    },
    {
        startTime = 59.25,
        text = "Way up high in the sky",
        notes = {{59.25,59.62},{59.62,60},{60,60.75},{60.75,61.12},{61.12,61.5},{61.5,62.25}},
        glow = true,
    },
    {
        startTime = 62.25,
        text = "With the sun in his eyes",
        notes = {{62.25,62.44},{62.53,62.72},{62.81,63.38},{63.75,63.94},{64.03,64.22},{64.31,64.88}},
        glow = true,
    },
    {
        startTime = 65.06,
        text = "Ain't it nice",
        notes = {{65.06,65.62},{65.62,66},{66,66.75}},
        glow = true,
    },
    {
        startTime = 67.12,
        text = "The life for-ev-er for",
        notes = {{67.12,67.5},{67.5,67.88},{67.88,68.25},{68.25,68.62},{68.62,69},{69,70.5}},
        glow = true,
    },
    {
        startTime = 70.5, 
        text = "Flow-ers",
        notes = {{70.5,71.25},{71.25,72}},
        glow = true,
        glowFinishTime = 71,
    },
    {
        startTime = 72,
        text = "",
    },
    {
        startTime = 144,  
        text = "Ten feet twen-ty the Flow-er Man",
        notes = {{144,144.09},{144.38,144.47},{144.75,145.03},{145.03,145.31},{145.31,145.5},{145.5,145.88},{145.88,145.97},{146.25,147}},
    },
    {
        startTime = 147.38,
        text = "Is wait-ing for the touch of his hand",
        notes = {{147.38,147.75},{147.75,148.12},{148.12,148.5},{148.5,148.69},{148.78,148.88},{149.06,149.44},{149.44,149.62},{149.62,150},{150,150.75}},
    },
    {
        startTime = 150.75,
        text = "Fall-en to pie-ces still with-out a plan",
        notes = {{150.75,151.03},{151.03,151.31},{151.31,151.5},{151.5,151.78},{151.78,151.88},{152.06,152.44},{152.44,152.62},{152.62,152.81},{152.81,153},{153,153.75}},
    },
    {
        startTime = 153.75,
        text = "Yet the eve-ry dai-ly",
        notes = {{153.75,154.12},{154.12,154.5},{154.5,154.88},{154.88,155.25},{155.25,155.62},{155.62,156}},
    },
    {
        startTime = 156,  
        text = "Hope that pow-ered the Flow-er Man",
        notes = {{156,156.09},{156.38,156.47},{156.75,157.03},{157.03,157.31},{157.31,157.5},{157.5,157.88},{157.88,157.97},{158.25,159}}
    },
    {
        startTime = 159.38,
        text = "Would nev-er cow-er off of its path",
        notes = {{159.38,159.75},{159.75,160.12},{160.12,160.5},{160.5,160.69},{160.78,160.88},{161.06,161.44},{161.44,161.62},{161.62,162},{162,162.75}},
    },
    {
        startTime = 162.75,
        text = "Even if bro-ken I am more than glass",
        notes = {{162.75,163.03},{163.03,163.31},{163.31,163.5},{163.5,163.78},{163.78,163.88},{164.06,164.44},{164.44,164.62},{164.62,164.81},{164.81,165},{165,165.75}},
    },
    {
        startTime = 165.75,
        text = "So he lived the",
        notes = {{165.75,166.12},{166.12,166.5},{166.5,166.88},{166.88,167.25}},
    },
    {
        startTime = 167.25,
        text = "Flow-er Man, Flow-er Man",
        notes = {{167.25,167.62},{167.62,168},{168,168.75},{168.75,169.12},{169.12,169.5},{169.5,170.25}},
        glow = true,
    },
    {
        startTime = 170.25,
        text = "With his heart in the sand",
        notes = {{170.25,170.44},{170.53,170.72},{170.81,171.38},{171.75,171.94},{172.03,172.22},{172.31,172.88}},
        glow = true,
    },
    {
        startTime = 173.06,
        text = "So he stands",
        notes = {{173.06,173.62},{173.62,174},{174,174.75}},
        glow = true,
    },
    {
        startTime = 175.12,
        text = "To watch the whole wide world",
        notes = {{175.12,175.5},{175.5,175.88},{175.88,176.25},{176.25,176.62},{176.62,176.91},{176.91,177.75}},
        glow = true,
    },
    {
        startTime = 177.94,
        text = "From a can",
        notes = {{177.94,178.12},{178.12,178.31},{178.31,179.25}},
        glow = true,
    },
    {
        startTime = 179.25,
        text = "Way up high in the sky",
        notes = {{179.25,179.62},{179.62,180},{180,180.75},{180.75,181.12},{181.12,181.5},{181.5,182.25}},
        glow = true,
    },
    {
        startTime = 182.25,
        text = "With the sun in your eyes",
        notes = {{182.25,182.44},{182.53,182.72},{182.81,183.38},{183.75,183.94},{184.03,184.22},{184.31,184.88}},
        glow = true,
    },
    {
        startTime = 185.06,
        text = "Ain't it nice",
        notes = {{185.06,185.62},{185.62,186},{186,186.75}},
        glow = true,
    },
    {
        startTime = 187.12,
        text = "The life for-ev-er for",
        notes = {{187.12,187.5},{187.5,187.88},{187.88,188.25},{188.25,188.62},{188.62,189},{189,190.5},},
        glow = true,
    },
    {
        startTime = 190.5,
        text = "Flow-ers",
        notes = {{190.5,191.25},{191.25,192}},
        glow = true,
        glowFinishTime = 191,
    },
    {
        startTime = 192,  
        text = "",
    },
}

flowerManLyrics.beatTimings = {
    48.19, 48.56, 48.94, 49.31, 49.67, 50.04, 50.42, 50.79, 51.17, 51.54, 51.92,
    52.29, 52.67, 53.04, 53.42, 53.79, 54.17, 54.54, 54.92, 55.29, 55.67, 56.04,
    56.42, 56.79, 57.17, 57.54, 57.92, 58.29, 58.5, 58.78, 59.25, 59.53, 60.17,
    60.54, 60.92, 61.29, 61.67, 62.04, 62.42, 62.79, 63.17, 63.54, 63.92, 64.29,
    64.67, 65.04, 65.42, 65.79, 66.17, 66.54, 66.92, 67.29, 67.67, 68.04, 68.42,
    68.79, 69, 69.09, 69.19, 69.28, 69.38, 69.47, 69.56, 69.66, 69.75, 69.84,
    69.94, 70.03, 70.12, 70.22, 70.31, 70.41, 70.5, 71.25,
    168.19, 168.56, 168.94, 169.31, 169.67, 170.04, 170.42, 170.79, 171.17, 171.54,
    171.92, 172.29, 172.67, 173.04, 173.42, 173.79, 174.17, 174.54, 174.92, 175.29,
    175.67, 176.04, 176.42, 176.79, 177.17, 177.54, 177.92, 178.29, 178.5,
    178.78, 179.25, 179.53, 180.17, 180.54, 180.92, 181.29, 181.67, 182.04,
    182.42, 182.79, 183.17, 183.54, 183.92, 184.29, 184.67, 185.04, 185.42,
    185.79, 186.17, 186.54, 186.92, 187.29, 187.67, 188.04, 188.42, 188.79, 189,
    189.09, 189.19, 189.28, 189.38, 189.47, 189.56, 189.66, 189.75, 189.84,
    189.94, 190.03, 190.12, 190.22, 190.31, 190.41, 190.5,
}

flowerManLyrics.bpm = 160


function flowerManLyrics.isActive()
    return (flowerManMusic.state == flowerManMusic.STATE.HURRY_MUSIC and Audio.MusicIsPlaying())
end


local textBuffer = Graphics.CaptureBuffer(512,64,true)

local lyricsShader = Shader.fromFile(nil,"flowerManLyricsShader.frag")

local outlineOffsets = {
    vector(0,-1),vector(0,1),vector(-1,0),vector(1,0),
}

local lastMusicPosition = 0

local beatIndex = 1
local beatTimer = 0

local lineIndex = 1

local lyricLayouts = {}
local totalLyricWidth = 0
local totalLyricHeight = 0
local lastLyric = ""

local glowStrength = 0
local glowFinishStrength = 0

local function canProgressToNextLine(pos)
    return (lineIndex < #flowerManLyrics.lines and pos >= flowerManLyrics.lines[lineIndex + 1].startTime)
end

local function splitLyric(text)
    if text == "" then
        return {""}
    end

    local parts = {}
    local pos = 1

    while (text[pos] ~= nil) do
        local hyphen = text:find("-",pos,true)
        local space = text:find(" ",pos,true)

        if hyphen ~= nil and (space == nil or hyphen <= space) then
            table.insert(parts,text:sub(pos,hyphen - 1))
            pos = hyphen + 1
        elseif space ~= nil then
            table.insert(parts,text:sub(pos,space))
            pos = space + 1
        else
            table.insert(parts,text:sub(pos))
            break
        end
    end

    return parts
end

local function updateLyricLayouts()
    local lyric = flowerManLyrics.lines[lineIndex].text
    local splitText = splitLyric(lyric)

    lyricLayouts = {}
    totalLyricWidth = 0
    totalLyricHeight = 0

    for _,text in ipairs(splitText) do
        local layout = textplus.layout(text,nil,flowerManLyrics.textFormat)

        totalLyricWidth = totalLyricWidth + layout.width
        totalLyricHeight = math.max(totalLyricHeight,layout.height)

        table.insert(lyricLayouts,layout)
    end
end

local function renderTextToBuffer()
    local x = 1

    textBuffer:clear(-101)

    for _,layout in ipairs(lyricLayouts) do
        -- Main text
        textplus.render{
            layout = layout,
            target = textBuffer,
            priority = -99,

            x = x,
            y = (totalLyricHeight - layout.height)*0.5 + 1,
        }

        -- Outline
        for _,offset in ipairs(outlineOffsets) do
            textplus.render{
                layout = layout,
                target = textBuffer,
                priority = -100,
                color = Color.black,

                x = x + offset.x,
                y = (totalLyricHeight - layout.height)*0.5 + offset.y + 1,
            }
        end

        x = x + layout.width
    end
end

function flowerManLyrics.onDraw()
    if not flowerManLyrics.isActive() then
        return
    end

    local pos = Audio.MusicGetPos()
    local delta = Audio.MusicGetSpeed()*Routine.pauseDeltaTime

    -- Beat tracking (used for the glow effect on the chorus)
    if beatIndex > 1 and pos < flowerManLyrics.beatTimings[beatIndex - 1] then
        -- Looping back to the start
        beatIndex = 1
        beatTimer = 0
    elseif beatIndex < #flowerManLyrics.beatTimings and pos > flowerManLyrics.beatTimings[beatIndex] then
        -- Moving onto the next beat
        beatIndex = beatIndex + 1
        beatTimer = 1
    else
        -- Beat timer decaying
        beatTimer = math.max(0,beatTimer - delta/(60/flowerManLyrics.bpm))
    end

    -- Progressing lyrics
    if pos < flowerManLyrics.lines[lineIndex].startTime then
        lineIndex = 1
    end

    if canProgressToNextLine(pos) then
        lineIndex = lineIndex + 1

        while (canProgressToNextLine(pos)) do
            lineIndex = lineIndex + 1
        end
    end

    local lyricData = flowerManLyrics.lines[lineIndex]
    local lyric = lyricData.text

    if lyric ~= "" then
        if lastLyric ~= lyric then
            updateLyricLayouts()
            renderTextToBuffer()
            
            lastLyric = lyric
        end
    end

    if lyricData.glow then
        if lyricData.glowFinishTime ~= nil then
            glowFinishStrength = math.clamp(pos - lyricData.glowFinishTime)
        end

        glowStrength = math.min(1,glowStrength + 0.225*delta)
    else
        glowStrength = math.max(0,glowStrength - 1.5*delta)
        glowFinishStrength = math.max(0,glowFinishStrength - 0.6*delta)
    end
end

function flowerManLyrics.onCameraDraw(camIdx)
    if not flowerManLyrics.isActive() then
        return
    end

    local cam = Camera(camIdx)
    
    local lyricData = flowerManLyrics.lines[lineIndex]
    local lyric = lyricData.text

    local screenWidth,screenHeight = Graphics.getMainFramebufferSize()

    local sourceWidth = totalLyricWidth + 2
    local sourceHeight = totalLyricHeight + 2

    local x = screenWidth*0.5 - (sourceWidth % 2) - cam.renderX
    local y = screenHeight - (sourceHeight % 2) - flowerManLyrics.offsetY - cam.renderY

    local width = sourceWidth*flowerManLyrics.textScale
    local height = sourceHeight*flowerManLyrics.textScale

    local progress = 1

    if lyric ~= "" then
        local musicPosition = Audio.MusicGetPos()

        local filledWidth = 0

        for partIndex,layout in ipairs(lyricLayouts) do
            local note = lyricData.notes[partIndex]

            if musicPosition >= note[1] then
                local progress = math.clamp(math.invlerp(note[1],note[2],musicPosition))

                filledWidth = filledWidth + layout.width*progress

                if partIndex == #lyricLayouts then
                    filledWidth = filledWidth + progress
                end
            else
                break
            end
        end

        progress = filledWidth/(totalLyricWidth + 2)

        Graphics.drawBox{
            texture = textBuffer,
            priority = 5,
            centred = true,

            x = x,
            y = y,

            sourceWidth = sourceWidth,
            sourceHeight = sourceHeight,

            width = width,
            height = height,

            shader = lyricsShader,uniforms = {
                thresholdX = x + width*(progress - 0.5),

                insideColorLeft = math.lerp(flowerManLyrics.insideColorLeft,Color.white,glowFinishStrength),
                outlineColorLeft = flowerManLyrics.outlineColorLeft,
                insideColorRight = flowerManLyrics.insideColorRight,
                outlineColorRight = flowerManLyrics.outlineColorRight,

                additive = 0,
            },
        }

        --Text.print(string.format("%.3f",progress),32,96)
    end

    if glowStrength > 0 then
        local uniforms = {
            insideColorLeft = flowerManLyrics.insideColorLeft,
            outlineColorLeft = flowerManLyrics.outlineColorLeft,
            insideColorRight = flowerManLyrics.insideColorRight,
            outlineColorRight = flowerManLyrics.outlineColorRight,

            additive = 1,
        }

        for i = 1,flowerManLyrics.glowInstanceCount do
            -- Based very directly on the original game's code
            local pow = i/flowerManLyrics.glowInstanceCount
            local scale = 1 + (1*pow)*0.5 + beatTimer*0.1

            local opacity = glowStrength*(1 - pow)

            if lyric ~= "" then
                opacity = 0.2*opacity + glowFinishStrength*0.2
            else
                opacity = 0.4*opacity
            end

            uniforms.thresholdX = x + width*scale*(progress - 0.5)
            uniforms.additive = 1

            Graphics.drawBox{
                texture = textBuffer,
                priority = 5,
                centred = true,

                color = Color.white.. opacity,

                x = x,
                y = y,

                sourceWidth = sourceWidth,
                sourceHeight = sourceHeight,

                width = width*scale,
                height = height*scale,

                shader = lyricsShader,uniforms = uniforms,
            }
        end
    end

    --[[Text.print(lineIndex,32,32)
    Text.print(lyric,32,64)]]
end


function flowerManLyrics.onInitAPI()
    registerEvent(flowerManLyrics,"onDraw")
    registerEvent(flowerManLyrics,"onCameraDraw")
end


return flowerManLyrics