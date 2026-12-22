local onlinePlay = require("scripts/onlinePlay")
local battleGeneral = require("scripts/battleGeneral")
local battleTimer = require("scripts/battleTimer")
local battleMessages = require("scripts/battleMessages")

local timer = 0
local thunderstorm = false
local thunderEffect = 2

local errorLayer = nil
local errorSpeed = vector(0,0)
local doErrors = false
local errorWait = 0
local errorTime = battleTimer.hurryTime

local errorLayer2 = nil
local errorSpeed2 = vector(0,0)
local doErrors2 = false
local errorWait2 = 0
local errorTime2 = battleTimer.hurryTime

local shocked = false

local tired = false

local errorNames = {}

local pool = {"scroll1","scroll2a","scroll2b","scroll3","scroll4a","scroll4b","scroll5","scroll6","scroll7"}

function onPostEventDirect(event)
    if event == "lightning" then
        timer = 64
        local mess = ""
        if battleGeneral.mode ~= battleGeneral.gameMode.BOMBS and battleGeneral.mode ~= battleGeneral.gameMode.PHANTO then
            mess = "The scrolls are on the frits!"
            for _,l in ipairs(Layer.get()) do
                l.speedX = l.speedX*thunderEffect
                l.speedY = l.speedY*thunderEffect
            end
            for _,b in Block.iterate(861) do
                if b.isValid then
                    local data = b.data
                    local settings = data._settings

                    settings.speedX = settings.speedX*thunderEffect
                    settings.speedY = settings.speedY*thunderEffect
                end
            end
            local appeal = table.map(pool)
            for _,b in Block.iterate{65,59,1076,1077,1078,1081} do
                if b.isValid and appeal[b.layerName] then
                    Effect.spawn(80,b)
                    Effect.spawn(76,b)
                end
            end
        end

        if battleGeneral.mode ~= battleGeneral.gameMode.BOMBS then
            doErrors = true
            doErrors2 = true
        end

        if battleGeneral.mode == battleGeneral.gameMode.PHANTO then
            doErrors = false
        else
            mess = "A storm's brewing!"
            shocked = true
            Layer.get("thunderstorm"):show(false)
            Layer.get("thunderscroll6"):show(false)
            Layer.get("clearsky"):hide(false)
        end

        if doErrors2 then
            errorTime2 = battleTimer.secondsLeft
            if mess == "" then
                mess = "Let's keep this interesting"
            end
        end
        if doErrors then
            errorTime = battleTimer.secondsLeft
            if mess == "" then
                mess = "Something's gone wrong!"
            else
                mess = "message.event.storm"
            end
        end
        if doErrors or doErrors2 then
            Layer.get("errorfuck"):show(false)
            Layer.get("noerror"):hide(false)
        end

        battleMessages.spawnText{
            message = mess,
            x = 300,
            y = 100,
            scale = 2,
            stayTime = 128,
        }
    elseif event == "tsunami" then
        battleGeneral.musicSpedUpPitch = 1.2
        battleGeneral.musicSpedUpTempo = 1.2
        if not tired then
            timer = 64
            tired = true
            battleMessages.spawnText{
                message = "Lets wrap this up, k?",
                color = Color.red,
                x = 300,
                y = 100,
                scale = 2,
                stayTime = 128,
            }
        end
        if not shocked then
            shocked = true
            Layer.get("thunderstorm"):show(false)
            Layer.get("thunderscroll6"):show(false)
            Layer.get("clearsky"):hide(false)
        end
    end
end

local doneError = false

local speedError = false

local insanity = false

local timecheck = 12

local inSession = true

local eliminated = {}

local terror2 = math.floor(timecheck/2)

local shockTimer = 0

function onTick()
    if battleTimer.secondsLeft <= battleTimer.hurryTime/3 and not speedError then
        speedError = true
        timecheck = math.ceil(timecheck*0.666)
        terror2 = math.floor(terror2*0.666)
        SFX.play(42)
    elseif battleTimer.secondsLeft <= battleTimer.hurryTime/6 and not insanity then
        insanity = true
        timecheck = 6
        terror2 = math.floor(timecheck/2)
        SFX.play(42)
    end
    if battleTimer.secondsLeft <= battleTimer.hurryTime and not thunderstorm then
        thunderstorm = true
        triggerEvent("lightning")
    end
    --if player.keys.up == KEYS_PRESSED and not thunderstorm then
    --    battleTimer.set(65)
    --end
    if thunderEffect and (doErrors or doErrors2) and not battleTimer.inOvertime then
        if battleTimer.secondsLeft > 0 and not battleMessages.victoryActive then
            if doErrors and battleTimer.secondsLeft % timecheck == 0 and errorWait <= 0 and battleTimer.secondsLeft < errorTime then
                local unlucky = RNG.randomEntry(pool)
                while (errorNames[1] and errorNames[1] == unlucky) or (errorNames[2] and errorNames[2] == unlucky) do
                    unlucky = RNG.randomEntry(pool)
                end

                local pent = Layer.get(unlucky)
                if pent then
                    errorNames[1] = unlucky
                    errorWait = battleTimer.secondLength*1.5
                    local bgoList = {
                        [118] = 34,
                        [121] = 33,
                        [34] = 118,
                        [33] = 121,
                    }
                    local blockList = {
                        [65] = 59,
                        [59] = 65,
                        [1076] = 1078,
                        [1077] = 1081,
                        [1078] = 1076,
                        [1081] = 1077,
                    }
                    if errorLayer then
                        errorLayer:setSpeedX(errorSpeed.x)
                        errorLayer:setSpeedY(errorSpeed.y)
                        SFX.play(26)
                        for _,b in BGO.iterate() do
                            if b.isValid and bgoList[b.id] and b.layerName == errorLayer.name  then
                                b:transform(bgoList[b.id],true)
                            end
                        end
                        for _,b in Block.iterate() do
                            if b.isValid and blockList[b.id] and b.layerName == errorLayer.name then
                                Effect.spawn(80,b)
                                b:transform(blockList[b.id],true)
                                Effect.spawn(76,b)
                            end
                        end
                    end
                    SFX.play(16)
                    SFX.play(91)
                    errorLayer = pent
                    errorSpeed = vector(pent.speedX,pent.speedY)
                    pent:setSpeedX(0)
                    pent:setSpeedY(0)
                    for _,b in BGO.iterate() do
                        if b.isValid and bgoList[b.id] and b.layerName == unlucky  then
                            b:transform(bgoList[b.id],true)
                        end
                    end
                    for _,b in Block.iterate() do
                        if b.isValid and blockList[b.id] and b.layerName == unlucky then
                            Effect.spawn(132,b)
                            Effect.spawn(10,b)
                            b:transform(blockList[b.id],true)
                            Effect.spawn(76,b)
                            Effect.spawn(133,b)
                        end
                    end
                end
            end
            if doErrors2 and battleTimer.secondsLeft % timecheck == terror2 and errorWait2 <= 0 and battleTimer.secondsLeft < errorTime2 then
                local unlucky = RNG.randomEntry(pool)
                while (errorNames[1] and errorNames[1] == unlucky) or (errorNames[2] and errorNames[2] == unlucky) do
                    unlucky = RNG.randomEntry(pool)
                end

                local pent = Layer.get(unlucky)
                if pent then
                    errorNames[2] = unlucky
                    errorWait2 = battleTimer.secondLength*1.5
                    local bgoList = {
                        [118] = 34,
                        [121] = 33,
                        [34] = 118,
                        [33] = 121,
                    }
                    local blockList = {
                        [65] = 59,
                        [59] = 65,
                        [1076] = 1078,
                        [1077] = 1081,
                        [1078] = 1076,
                        [1081] = 1077,
                    }
                    if errorLayer2 then
                        errorLayer2:setSpeedX(errorSpeed2.x)
                        errorLayer2:setSpeedY(errorSpeed2.y)
                        SFX.play(26)
                        for _,b in BGO.iterate() do
                            if b.isValid and bgoList[b.id] and b.layerName == errorLayer2.name  then
                                b:transform(bgoList[b.id],true)
                            end
                        end
                        for _,b in Block.iterate() do
                            if b.isValid and blockList[b.id] and b.layerName == errorLayer2.name then
                                Effect.spawn(80,b)
                                b:transform(blockList[b.id],true)
                                Effect.spawn(76,b)
                            end
                        end
                    end
                    SFX.play(16)
                    SFX.play(91)
                    errorLayer2 = pent
                    errorSpeed2 = vector(pent.speedX,pent.speedY)
                    pent:setSpeedX(0)
                    pent:setSpeedY(0)
                    for _,b in BGO.iterate() do
                        if b.isValid and bgoList[b.id] and b.layerName == unlucky  then
                            b:transform(bgoList[b.id],true)
                        end
                    end
                    for _,b in Block.iterate() do
                        if b.isValid and blockList[b.id] and b.layerName == unlucky then
                            Effect.spawn(132,b)
                            Effect.spawn(10,b)
                            b:transform(blockList[b.id],true)
                            Effect.spawn(76,b)
                            Effect.spawn(133,b)
                        end
                    end
                end
            end
        elseif not doneError then
            SFX.play(16)
            SFX.play(91)
            doneError = true
            local bgoList = {
                [118] = 34,
                [121] = 33,
                [34] = 34,
                [33] = 33,
            }
            local blockList = {
                [65] = 65,
                [59] = 65,
                [1076] = 1076,
                [1077] = 1077,
                [1078] = 1076,
                [1081] = 1077,
            }
            local appeal = table.map(pool)
            for __,ll in ipairs(pool) do
                local l = Layer.get(ll)
                if l then
                    l:setSpeedX(0)
                    l:setSpeedY(0)
                end
            end
            
            for _,b in BGO.iterate() do
                if b.isValid and bgoList[b.id] and appeal[b.layerName]  then
                    b:transform(bgoList[b.id],true)
                end
            end
            for _,b in Block.iterate() do
                if b.isValid and blockList[b.id] and appeal[b.layerName] then
                    Effect.spawn(132,b)
                    Effect.spawn(10,b)
                    b:transform(blockList[b.id],true)
                    Effect.spawn(76,b)
                    Effect.spawn(133,b)
                end
            end
        end
    end
    if battleTimer.inOvertime then
        if inSession then
            Layer.get("errorfuck"):hide(true)
            Layer.get("noerror"):show(true)
            if not (doErrors and doErrors2) then
                local appeal = table.map(pool)
                for _,b in Block.iterate{65,59,1076,1077,1078,1081} do
                    if b.isValid and appeal[b.layerName] then
                        Effect.spawn(80,b)
                        Effect.spawn(76,b)
                    end
                end
            end
            doErrors = true
            doErrors2 = true
            local bgoList = {
                [118] = 118,
                [121] = 121,
                [34] = 118,
                [33] = 121,
            }
            local blockList = {
                [65] = 59,
                [59] = 59,
                [1076] = 1078,
                [1077] = 1081,
                [1078] = 1078,
                [1081] = 1081,
            }
            if errorLayer then
                errorLayer:setSpeedX(errorSpeed.x)
                errorLayer:setSpeedY(errorSpeed.y)
                SFX.play(26)
                for _,b in BGO.iterate() do
                    if b.isValid and bgoList[b.id] and b.layerName == errorLayer.name  then
                        b:transform(bgoList[b.id],true)
                    end
                end
                for _,b in Block.iterate() do
                    if b.isValid and blockList[b.id] and b.layerName == errorLayer.name then
                        Effect.spawn(80,b)
                        b:transform(blockList[b.id],true)
                        Effect.spawn(76,b)
                    end
                end
            end
            if errorLayer2 then
                errorLayer2:setSpeedX(errorSpeed2.x)
                errorLayer2:setSpeedY(errorSpeed2.y)
                SFX.play(26)
                for _,b in BGO.iterate() do
                    if b.isValid and bgoList[b.id] and b.layerName == errorLayer2.name  then
                        b:transform(bgoList[b.id],true)
                    end
                end
                for _,b in Block.iterate() do
                    if b.isValid and blockList[b.id] and b.layerName == errorLayer2.name then
                        Effect.spawn(80,b)
                        b:transform(blockList[b.id],true)
                        Effect.spawn(76,b)
                    end
                end
            end
        end
        -- CLASS DISMISSED! School is no longer in session! You better find a way to win, or else I'm gonna find you :D
        inSession = false
        if lunatime.tick() % 256 == 0 then
            for _,l in ipairs(Layer.get()) do
                l.speedX = l.speedX*1.25
                l.speedY = l.speedY*1.25
                if (math.abs(l.speedX) > 5 or math.abs(l.speedY) > 5) and not eliminated[l.name] then
                    eliminated[l.name] = true
                    SFX.play(67)
                    SFX.play(43)
                    local bgoList = {
                        [118] = 34,
                        [121] = 33,
                        [34] = 34,
                        [33] = 33,
                    }
                    for _,b in BGO.iterate() do
                        if b.isValid and bgoList[b.id] and b.layerName == l.name  then
                            b:transform(bgoList[b.id],true)
                        end
                    end
                    for _,b in Block.iterate() do
                        if b.isValid and b.layerName == l.name  then
                            b:remove(true)
                        end
                    end
                end
            end
            for _,b in Block.iterate(861) do
                if b.isValid then
                    local data = b.data
                    local settings = data._settings

                    settings.speedX = settings.speedX*1.1
                    settings.speedY = settings.speedY*1.1
                end
            end
            local appeal = table.map(pool)
            for _,b in Block.iterate{65,59,1076,1077,1078,1081} do
                if b.isValid and appeal[b.layerName] then
                    Effect.spawn(80,b)
                    Effect.spawn(76,b)
                end
            end
        end
        if not tired then
            shockTimer = shockTimer + 1
            if shockTimer >= 1282 then
                triggerEvent("tsunami")
            end
        end
        
    end
    Layer.get("thunderscroll6"):setSpeedX(Layer.get("scroll6").speedX)
    Layer.get("thunderscroll6"):setSpeedY(Layer.get("scroll6").speedY)
end

function onTickEnd()
    timer = math.max(timer-1,0)
    errorWait = math.max(errorWait-1,0)
    errorWait2 = math.max(errorWait2-1,0)
    Layer.get("thunderscroll6"):setSpeedX(Layer.get("scroll6").speedX)
    Layer.get("thunderscroll6"):setSpeedY(Layer.get("scroll6").speedY)
end

function onDraw()
    if thunderstorm then
        Graphics.drawScreen{
            color = Color(0,0,0,0.2),
            priority = 0
        }
    end
    if timer > 0 then
        Graphics.drawScreen{
            color = Color(1,1,1,math.clamp(timer/64)),
            priority = 0
        }
    end
end