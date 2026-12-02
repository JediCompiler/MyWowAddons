local ADDON, ns = ...
local L = ns.L

local Z = {}
ns.mapZoom = Z

Z.VALID = { [1] = true, [2] = true, [3] = true, [4] = true }
Z.DEFAULT = 3
Z.STEPS = 3
Z.TILE_SECONDS = 10
Z.TILE_SIZE = 256
Z.EMPTY = {}

Z.hooked = false
Z.hookKind = nil
Z.lastError = nil
Z.applied = nil
Z.tileFrame = nil
Z.tileToken = 0
Z.blizzardMax = nil
Z.blizzardMaxMap = nil

Z.KEEP_LIMIT = 150
Z.EPS = 1e-4
Z.ENTRY_LINES = 8
Z.HISTORY_MAX = 12
Z.HISTORY_LINES = 6
Z.AUTO_WINDOW = 2
Z.LOCATE_WINDOW = 2
Z.CLOSED_MAX_AGE = 7 * 24 * 3600
Z.SWITCH_TOLERANCE = 0.02
Z.WHEEL_FACTORS = { [1] = 1.15, [2] = 1.3, [3] = 1.5 }
Z.WHEEL_STEP_DEFAULT = 2
Z.WHEEL_STEP_KEYS = { [1] = "WHEELSTEP_FINE", [2] = "WHEELSTEP_NORMAL", [3] = "WHEELSTEP_FAST" }
Z.WHEEL_LEVEL = 10000
Z.ANIM_TAU = 0.12
Z.ANIM_SNAP = 1e-3
Z.RECORD_DELAY = 0.3
Z.WHEEL_HOLD = 0.5
Z.RESET_REPEAT = 1
Z.RESET_FROM = 1.2
Z.RESET_SCALE = 1e-3
Z.RESET_CENTER = 0.01
Z.FALLBACK_JUMPS = 2
Z.LEVEL_EPS = 1e-4

Z.clock = 0
Z.view = { mapID = nil, s = nil, x = nil, y = nil }
Z.lastGood = Z.view
Z.anim = nil
Z.wheelAt = nil
Z.recordAt = nil
Z.resetAt = nil
Z.resets = 0
Z.lastReset = nil
Z.adopted = 0
Z.lastAdopt = nil
Z.wheelEvents = 0
Z.lastWheel = nil
Z.catcher = nil
Z.catcherShown = nil
Z.catchMode = 1
Z.catchFailed = false
Z.foreignSteps = 0
Z.caveMark = nil
Z.caveSeen = nil
Z.viewSource = nil
Z.viewScale = nil
Z.lastRestore = nil
Z.lastRecord = nil
Z.keepHooked = false
Z.keepDriver = nil
Z.autoSwitch = nil
Z.closedPending = nil
Z.closedTarget = nil
Z.jumpPending = nil
Z.jumpTarget = nil
Z.lastJump = nil
Z.zoneEventAt = nil
Z.openHold = nil
Z.lastAutoCheck = nil
Z.locateTarget = nil
Z.yardsCache = {}
Z.history = {}

function Z.isSecret(value)
    if type(ns.isSecret) == "function" then
        return ns.isSecret(value)
    end
    if issecretvalue and issecretvalue(value) then
        return true
    end
    return false
end

function Z.isSecretTable(value)
    if type(ns.isSecretTable) == "function" then
        return ns.isSecretTable(value)
    end
    if issecrettable and issecrettable(value) then
        return true
    end
    return false
end

function Z.numberOrNil(value)
    if Z.isSecret(value) or type(value) ~= "number" then
        return nil
    end
    if value ~= value or value == math.huge or value == -math.huge then
        return nil
    end
    return value
end

function Z.pcallValue(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, value = pcall(fn, ...)
    if ok then
        return value
    end
    return nil
end

function Z.call(object, method, ...)
    if type(object) ~= "table" or type(object[method]) ~= "function" then
        return nil
    end
    return Z.pcallValue(object[method], object, ...)
end

function Z.say(text)
    if type(ns.say) == "function" then
        ns.say(text)
    elseif type(print) == "function" then
        print(text)
    end
end

function Z.db()
    if type(ns.getDB) == "function" then
        local db = Z.pcallValue(ns.getDB)
        if type(db) == "table" then
            return db
        end
    end
    return Z.EMPTY
end

function Z.normalize(value)
    if Z.isSecret(value) then
        return nil
    end
    local number = tonumber(value)
    if number and Z.VALID[number] then
        return number
    end
    return nil
end

function Z.factor()
    return Z.normalize(Z.db().mapZoom) or Z.DEFAULT
end

function Z.factorText(factor)
    if factor == 1 then
        return L.MAPZOOM_OFF
    end
    return string.format(L.MAPZOOM_FACTOR, factor)
end

function Z.options()
    local list = {}
    for factor = 1, 4 do
        list[#list + 1] = { value = factor, text = Z.factorText(factor) }
    end
    return list
end

function Z.remember(err)
    if Z.lastError == nil then
        Z.lastError = tostring(err)
    end
    if type(ns.errorLog) == "table" then
        ns.errorLog.module("MapZoom", err)
    end
end

function Z.container()
    if type(WorldMapFrame) ~= "table" then
        return nil
    end
    local container = WorldMapFrame.ScrollContainer
    if type(container) ~= "table" then
        return nil
    end
    return container
end

function Z.visible()
    if type(WorldMapFrame) ~= "table" then
        return false
    end
    local shown = Z.call(WorldMapFrame, "IsShown")
    return not Z.isSecret(shown) and shown == true
end

function Z.gamepad()
    return type(ns.gamepadSafe) == "function" and ns.gamepadSafe() == true
end

function Z.extend(container)
    if type(container) ~= "table" then
        return
    end
    local levels = container.zoomLevels
    if type(levels) ~= "table" or Z.isSecretTable(levels) or Z.applied == levels then
        return
    end
    local count = #levels
    if count < 1 then
        return
    end
    local last = levels[count]
    if type(last) ~= "table" or Z.isSecretTable(last) then
        return
    end
    local scale = Z.numberOrNil(last.scale)
    if not scale or scale <= 0 then
        return
    end
    Z.blizzardMax = scale
    if type(WorldMapFrame) == "table" then
        Z.blizzardMaxMap = Z.numberOrNil(Z.call(WorldMapFrame, "GetMapID"))
    end
    local factor = Z.factor()
    if factor <= 1 or (type(ns.mapQuiet) == "function" and ns.mapQuiet("zoom")) then
        return
    end
    local steps = (factor - 1) * Z.STEPS
    for index = 1, steps do
        levels[count + index] = { scale = scale * factor ^ (index / steps), layerIndex = last.layerIndex }
    end
    Z.applied = levels
end

function Z.hookedExtend(container)
    local ok, err = pcall(Z.extend, container)
    if not ok then
        Z.remember(err)
    end
end

function Z.setup()
    Z.trySetupKeep()
    if Z.hooked then
        return true
    end
    if type(ns.onWatchTick) ~= "function" then
        return false
    end
    local container = Z.container()
    if not container then
        return false
    end
    Z.seenLevels = rawget(container, "zoomLevels")
    ns.onWatchTick(Z.watchLevels, "zoom")
    Z.hooked = true
    Z.hookKind = "poll"
    return true
end

function Z.watchLevels()
    local container = Z.container()
    if type(container) ~= "table" then
        return
    end
    local levels = rawget(container, "zoomLevels")
    if levels == Z.seenLevels then
        return
    end
    Z.seenLevels = levels
    Z.hookedExtend(container)
end

function Z.trySetup()
    local ok, err = pcall(Z.setup)
    if not ok then
        Z.remember(err)
    end
end

function Z.rebuild()
    local container = Z.container()
    if not container or not Z.visible() or Z.gamepad() or type(container.OnCanvasSizeChanged) ~= "function" then
        return false
    end
    local ok, err = pcall(container.OnCanvasSizeChanged, container)
    if not ok then
        Z.remember(err)
        return false
    end
    return true
end

function Z.setFactor(value)
    local factor = Z.normalize(value)
    if not factor then
        return false
    end
    local db = Z.db()
    if db == Z.EMPTY then
        return false
    end
    db.mapZoom = factor
    Z.trySetup()
    Z.rebuild()
    return true
end

function Z.readLayers(mapID)
    local list = {}
    if not mapID or type(C_Map) ~= "table" or type(C_Map.GetMapArtLayers) ~= "function" then
        return list
    end
    local layers = Z.pcallValue(C_Map.GetMapArtLayers, mapID)
    if type(layers) ~= "table" or Z.isSecretTable(layers) then
        return list
    end
    for index = 1, #layers do
        local layer = layers[index]
        if type(layer) == "table" and not Z.isSecretTable(layer) then
            list[#list + 1] = {
                layerWidth = Z.numberOrNil(layer.layerWidth),
                layerHeight = Z.numberOrNil(layer.layerHeight),
                tileWidth = Z.numberOrNil(layer.tileWidth),
                tileHeight = Z.numberOrNil(layer.tileHeight),
                minScale = Z.numberOrNil(layer.minScale),
                maxScale = Z.numberOrNil(layer.maxScale),
                additionalZoomSteps = Z.numberOrNil(layer.additionalZoomSteps),
            }
        end
    end
    return list
end

function Z.debugInfo()
    local info = {
        factor = Z.factor(), hooked = Z.hooked, hookKind = Z.hookKind, lastError = Z.lastError,
        levels = 0, layers = {},
    }
    local container = Z.container()
    if container then
        local levels = container.zoomLevels
        if type(levels) == "table" and not Z.isSecretTable(levels) then
            info.levels = #levels
            for index = 1, #levels do
                local level = levels[index]
                local scale = type(level) == "table" and Z.numberOrNil(level.scale)
                if scale then
                    if not info.minScale or scale < info.minScale then
                        info.minScale = scale
                    end
                    if not info.maxScale or scale > info.maxScale then
                        info.maxScale = scale
                    end
                end
            end
        end
        info.scale = Z.numberOrNil(Z.call(container, "GetCanvasScale"))
    end
    if type(WorldMapFrame) == "table" then
        info.mapID = Z.numberOrNil(Z.call(WorldMapFrame, "GetMapID"))
    end
    info.layers = Z.readLayers(info.mapID)
    return info
end

function Z.buildTileFrame()
    if Z.tileFrame then
        return Z.tileFrame
    end
    local frame = CreateFrame("Frame", nil, UIParent)
    frame:SetFrameStrata("DIALOG")
    frame:SetSize(Z.TILE_SIZE, Z.TILE_SIZE + 24)
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    local back = frame:CreateTexture(nil, "BACKGROUND")
    back:SetAllPoints(frame)
    back:SetColorTexture(0, 0, 0, 1)
    frame.texture = frame:CreateTexture(nil, "ARTWORK")
    frame.texture:SetSize(Z.TILE_SIZE, Z.TILE_SIZE)
    frame.texture:SetPoint("TOP", frame, "TOP", 0, 0)
    frame.label = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.label:SetPoint("BOTTOM", frame, "BOTTOM", 0, 5)
    frame:Hide()
    Z.tileFrame = frame
    return frame
end

function Z.tileTest(fileID)
    local frame = Z.buildTileFrame()
    local texture = frame.texture
    local ok, result = pcall(texture.SetTexture, texture, fileID)
    local current = Z.call(texture, "GetTexture")
    frame.label:SetText(string.format(L.MAPTILE_LABEL, tostring(fileID)))
    frame:Show()
    Z.tileToken = Z.tileToken + 1
    local token = Z.tileToken
    if C_Timer and type(C_Timer.After) == "function" then
        pcall(C_Timer.After, Z.TILE_SECONDS, function()
            if Z.tileToken == token and Z.tileFrame then
                Z.tileFrame:Hide()
            end
        end)
    end
    local atlas
    if C_Texture and type(C_Texture.GetAtlasInfo) == "function" then
        atlas = Z.pcallValue(C_Texture.GetAtlasInfo, tostring(fileID))
    end
    local resultText = L.MAPTILE_ERROR
    if ok then
        resultText = Z.isSecret(result) and L.STATE_SECRET or tostring(result)
    end
    local currentText = Z.isSecret(current) and L.STATE_SECRET or tostring(current)
    Z.say(string.format(L.MAPTILE_RESULT, tostring(fileID), resultText, currentText))
    Z.say(atlas == nil and L.MAPTILE_ATLAS_NONE or L.MAPTILE_ATLAS_SOME)
    return ok
end

function Z.keep()
    local value = Z.db().zoomKeep
    return not Z.isSecret(value) and value == true
end

function Z.zoneJump()
    local value = Z.db().zoneJump
    return Z.isSecret(value) or value ~= false
end

function Z.rawPlayerMap()
    if type(C_Map) ~= "table" or type(C_Map.GetBestMapForUnit) ~= "function" then
        return nil
    end
    return Z.numberOrNil(Z.pcallValue(C_Map.GetBestMapForUnit, "player"))
end

function Z.playerMap()
    local switch = ns.mapSwitch
    if type(switch) == "table" and type(switch.best) == "function" then
        local ok, value = pcall(switch.best)
        value = ok and Z.numberOrNil(value) or nil
        if value then
            return value
        end
    end
    return Z.rawPlayerMap()
end

function Z.playerSpot(mapID)
    if not mapID or type(C_Map) ~= "table" or type(C_Map.GetPlayerMapPosition) ~= "function" then
        return nil
    end
    local x, y = Z.vectorXY(Z.pcallValue(C_Map.GetPlayerMapPosition, mapID, "player"))
    x, y = Z.position(x), Z.position(y)
    if not x or not y then
        return nil
    end
    return x, y
end

function Z.memory(create)
    local db = Z.db()
    if db == Z.EMPTY then
        return nil
    end
    local memory = db.zoomMemory
    if type(memory) ~= "table" or Z.isSecretTable(memory) then
        if not create then
            return nil
        end
        memory = {}
        db.zoomMemory = memory
    end
    return memory
end

function Z.memoryCount()
    local memory = Z.memory(false)
    local count = 0
    if memory then
        for _ in pairs(memory) do
            count = count + 1
        end
    end
    return count
end

function Z.entry(mapID)
    local memory = Z.memory(false)
    if not memory or not mapID then
        return nil
    end
    local entry = memory[mapID]
    if type(entry) ~= "table" or Z.isSecretTable(entry) then
        return nil
    end
    local scale, x, y = Z.numberOrNil(entry.s), Z.numberOrNil(entry.x), Z.numberOrNil(entry.y)
    if not scale or not x or not y or scale <= 0 then
        return nil
    end
    return scale, x, y
end

function Z.now()
    if type(time) == "function" then
        return Z.numberOrNil(Z.pcallValue(time)) or 0
    end
    return 0
end

function Z.prune(memory)
    local count = 0
    for _ in pairs(memory) do
        count = count + 1
    end
    while count > Z.KEEP_LIMIT do
        local oldestKey, oldestTime
        for key, entry in pairs(memory) do
            local stamp = type(entry) == "table" and not Z.isSecretTable(entry) and Z.numberOrNil(entry.t) or -1
            if oldestTime == nil or stamp < oldestTime then
                oldestKey, oldestTime = key, stamp
            end
        end
        if oldestKey == nil then
            return
        end
        memory[oldestKey] = nil
        count = count - 1
    end
end

function Z.mapID()
    if type(WorldMapFrame) ~= "table" then
        return nil
    end
    return Z.numberOrNil(Z.call(WorldMapFrame, "GetMapID"))
end

function Z.inCombat()
    if type(InCombatLockdown) ~= "function" then
        return false
    end
    local value = Z.pcallValue(InCombatLockdown)
    return not Z.isSecret(value) and value == true
end

function Z.field(object, key)
    local ok, value = pcall(function()
        return object[key]
    end)
    if ok then
        return Z.numberOrNil(value)
    end
    return nil
end

function Z.position(value)
    if not value or value < -0.01 or value > 1.01 then
        return nil
    end
    return math.max(0, math.min(1, value))
end

function Z.readCenter(container, scale)
    local x = Z.position(Z.numberOrNil(Z.call(container, "GetNormalizedHorizontalScroll")))
    local y = Z.position(Z.numberOrNil(Z.call(container, "GetNormalizedVerticalScroll")))
    if x and y then
        return x, y, "normalized"
    end
    x = Z.position(Z.field(container, "currentScrollX"))
    y = Z.position(Z.field(container, "currentScrollY"))
    if x and y then
        return x, y, "currentScroll"
    end
    local rect = Z.call(container, "GetViewRect")
    if type(rect) ~= "table" or Z.isSecretTable(rect) then
        rect = Z.call(container, "CalculateViewRect", scale)
    end
    if type(rect) == "table" and not Z.isSecretTable(rect) then
        local left, right = Z.field(rect, "left"), Z.field(rect, "right")
        local top, bottom = Z.field(rect, "top"), Z.field(rect, "bottom")
        if left and right and top and bottom then
            x = Z.position((left + right) / 2)
            y = Z.position((top + bottom) / 2)
            if x and y then
                return x, y, "viewRect"
            end
        end
    end
    return nil
end

function Z.readView()
    local container = Z.container()
    if not container then
        return nil
    end
    local scale = Z.numberOrNil(Z.call(container, "GetCanvasScale"))
    if not scale or scale <= 0 then
        return nil
    end
    local x, y, source = Z.readCenter(container, scale)
    if not x then
        return nil
    end
    Z.viewSource = source
    return scale, x, y
end

function Z.near(a, b)
    return type(a) == "number" and type(b) == "number" and math.abs(a - b) <= Z.EPS
end

function Z.sameView(view, scale, x, y)
    return type(view) == "table" and Z.near(view.s, scale) and Z.near(view.x, x) and Z.near(view.y, y)
end

function Z.scaleBounds(container)
    local minScale = Z.numberOrNil(Z.call(container, "GetScaleForMinZoom"))
    local maxScale = Z.numberOrNil(Z.call(container, "GetScaleForMaxZoom"))
    local levels = container.zoomLevels
    if (not minScale or not maxScale) and type(levels) == "table" and not Z.isSecretTable(levels) then
        local low, high
        for index = 1, #levels do
            local level = levels[index]
            local scale = type(level) == "table" and not Z.isSecretTable(level) and Z.numberOrNil(level.scale)
            if scale then
                if not low or scale < low then
                    low = scale
                end
                if not high or scale > high then
                    high = scale
                end
            end
        end
        minScale = minScale or low
        maxScale = maxScale or high
    end
    return minScale, maxScale
end

function Z.clampScale(container, scale)
    local minScale, maxScale = Z.scaleBounds(container)
    if maxScale and scale > maxScale then
        scale = maxScale
    end
    if minScale and scale < minScale then
        scale = minScale
    end
    return scale
end

function Z.vectorXY(vector)
    if type(vector) ~= "table" or Z.isSecretTable(vector) then
        return nil
    end
    local x, y
    if type(vector.GetXY) == "function" then
        local ok, a, b = pcall(vector.GetXY, vector)
        if ok then
            x, y = a, b
        end
    end
    if x == nil then
        x, y = vector.x, vector.y
    end
    x, y = Z.numberOrNil(x), Z.numberOrNil(y)
    if not x or not y then
        return nil
    end
    return x, y
end

function Z.worldXY(mapID, x, y)
    if type(C_Map) ~= "table" or type(C_Map.GetWorldPosFromMapPos) ~= "function"
        or type(CreateVector2D) ~= "function" then
        return nil
    end
    local ok, instanceID, world = pcall(C_Map.GetWorldPosFromMapPos, mapID, CreateVector2D(x, y))
    if not ok or Z.numberOrNil(instanceID) == nil then
        return nil
    end
    return Z.vectorXY(world)
end

function Z.span(mapID, ax, ay, bx, by)
    local x1, y1 = Z.worldXY(mapID, ax, ay)
    if not x1 then
        return nil
    end
    local x2, y2 = Z.worldXY(mapID, bx, by)
    if not x2 then
        return nil
    end
    local width = Z.numberOrNil(math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2))
    if not width or width <= 0 then
        return nil
    end
    return width
end

function Z.yards(mapID)
    mapID = Z.numberOrNil(mapID)
    if not mapID then
        return nil
    end
    local known = Z.yardsCache[mapID]
    if known ~= nil then
        return known or nil
    end
    local width = Z.span(mapID, 0, 0, 1, 0) or Z.span(mapID, 0, 0, 0, 1)
    Z.yardsCache[mapID] = width or false
    return width
end

function Z.convert(fromMap, x, y, toMap)
    if type(C_Map) ~= "table" or type(C_Map.GetWorldPosFromMapPos) ~= "function"
        or type(C_Map.GetMapPosFromWorldPos) ~= "function" or type(CreateVector2D) ~= "function" then
        return nil
    end
    local ok, instanceID, world = pcall(C_Map.GetWorldPosFromMapPos, fromMap, CreateVector2D(x, y))
    instanceID = ok and Z.numberOrNil(instanceID) or nil
    if not instanceID then
        return nil
    end
    local wx, wy = Z.vectorXY(world)
    if not wx then
        return nil
    end
    local done, _, position = pcall(C_Map.GetMapPosFromWorldPos, instanceID, CreateVector2D(wx, wy), toMap)
    if not done then
        return nil
    end
    return Z.vectorXY(position)
end

function Z.density()
    local last = Z.db().zoomLast
    if type(last) ~= "table" or Z.isSecretTable(last) then
        return nil
    end
    local scale = Z.numberOrNil(last.s)
    if not scale or scale <= 0 then
        return nil
    end
    local yardsPerScale = Z.numberOrNil(last.d)
    if yardsPerScale and yardsPerScale <= 0 then
        yardsPerScale = nil
    end
    return scale, yardsPerScale, Z.numberOrNil(last.t), Z.numberOrNil(last.m)
end

function Z.densityScale(mapID)
    local scale, yardsPerScale = Z.density()
    if not scale then
        return nil
    end
    local yards = yardsPerScale and Z.yards(mapID)
    if yards then
        return yards / yardsPerScale
    end
    return scale
end

function Z.noteDensity(mapID, scale, before)
    if before and Z.near(before, scale) then
        return false
    end
    local db = Z.db()
    if db == Z.EMPTY then
        return false
    end
    local lastScale, _, _, lastMap = Z.density()
    if lastScale and lastMap == mapID and Z.near(lastScale, scale) then
        return false
    end
    local yards = Z.yards(mapID)
    db.zoomLast = { s = scale, d = yards and yards / scale or nil, t = Z.now(), m = mapID }
    return true
end

function Z.setView(mapID, scale, x, y)
    local view = Z.view
    view.mapID, view.s, view.x, view.y = mapID, scale, x, y
end

function Z.syncView(scale, x, y)
    local readScale, readX, readY = Z.readView()
    if readScale then
        scale, x, y = readScale, readX, readY
    end
    Z.setView(Z.mapID(), scale, x, y)
end

function Z.finalView()
    local view = Z.view
    local anim = Z.anim
    if not view.s then
        return nil
    end
    if type(anim) ~= "table" or view.s <= 0 then
        return view.s, view.x, view.y
    end
    local ratio = view.s / anim.target
    local x = math.max(0, math.min(1, anim.x + (view.x - anim.x) * ratio))
    local y = math.max(0, math.min(1, anim.y + (view.y - anim.y) * ratio))
    return anim.target, x, y
end

function Z.currentView(mapID)
    local view = Z.view
    if view.mapID ~= nil and view.mapID == mapID and view.s then
        return Z.finalView()
    end
    return Z.readView()
end

function Z.inside(value)
    local tolerance = Z.SWITCH_TOLERANCE
    if not value or value < -tolerance or value > 1 + tolerance then
        return nil
    end
    return math.max(0, math.min(1, value))
end

function Z.allowAutoSwitch(mapID)
    Z.autoSwitch = nil
    if not Z.keep() then
        return true
    end
    mapID = Z.numberOrNil(mapID)
    local fromMap = Z.mapID()
    Z.lastAutoCheck = { mapID = mapID, from = fromMap, allowed = false, time = Z.now() }
    if not mapID or not fromMap or not Z.visible() then
        return false
    end
    local jump = Z.zoneJump() and not Z.quiet() and not Z.inInstance()
    local scale, x, y = Z.currentView(fromMap)
    local nx, ny
    if scale then
        nx, ny = Z.convert(fromMap, x, y, mapID)
        nx, ny = Z.inside(nx), Z.inside(ny)
    end
    if not nx or not ny then
        if not jump then
            return false
        end
        nx, ny, scale = nil, nil, nil
    end
    local yards = scale and Z.yards(fromMap)
    Z.autoSwitch = { map = mapID, x = nx, y = ny, s = scale, d = yards and yards / scale or nil, clock = Z.clock,
        jump = jump or nil }
    Z.lastAutoCheck.allowed = true
    Z.lastAutoCheck.jump = jump
    return true
end

function Z.takeAutoSwitch(mapID)
    local auto = Z.autoSwitch
    Z.autoSwitch = nil
    if type(auto) == "table" and mapID ~= nil and auto.map == mapID and Z.clock - auto.clock <= Z.AUTO_WINDOW then
        return auto
    end
    return nil
end

function Z.autoScale(mapID, auto)
    local scale = Z.densityScale(mapID)
    if scale then
        return scale
    end
    local yards = auto.d and Z.yards(mapID)
    if yards then
        return yards / auto.d
    end
    return auto.s
end

function Z.jumpScale(mapID, auto)
    local scale = Z.entry(mapID)
    if scale then
        return scale
    end
    scale = Z.densityScale(mapID)
    if scale then
        return scale
    end
    if auto and auto.s then
        return Z.autoScale(mapID, auto)
    end
    return nil
end

function Z.jumpView(mapID, auto)
    local x, y = Z.playerSpot(mapID)
    if not x then
        return nil
    end
    local scale = Z.jumpScale(mapID, auto)
    if not scale then
        return nil
    end
    return scale, x, y
end

function Z.restoreTarget(mapID, auto, closed, locate, jump)
    if locate then
        return locate.s, locate.x, locate.y, "locate"
    end
    if closed then
        return closed.s, closed.x, closed.y, "closed"
    end
    if jump or (auto and auto.jump) then
        local scale, x, y = Z.jumpView(mapID, auto)
        if scale then
            return scale, x, y, "zone"
        end
    end
    if auto and auto.s and auto.x and auto.y then
        local scale = Z.autoScale(mapID, auto)
        if scale then
            return scale, auto.x, auto.y, "auto"
        end
    end
    local scale, x, y = Z.entry(mapID)
    if scale then
        return scale, x, y, "entry"
    end
    scale = Z.densityScale(mapID)
    if not scale then
        return nil
    end
    local _, cx, cy = Z.readView()
    return scale, cx or 0.5, cy or 0.5, "global"
end

function Z.charKey()
    if type(UnitName) ~= "function" or type(GetRealmName) ~= "function" then
        return nil
    end
    local name, realm = Z.pcallValue(UnitName, "player"), Z.pcallValue(GetRealmName)
    if Z.isSecret(name) or Z.isSecret(realm) or type(name) ~= "string" or type(realm) ~= "string"
        or name == "" or realm == "" then
        return nil
    end
    return name .. "-" .. realm
end

function Z.closedChars(create)
    local db = Z.db()
    if db == Z.EMPTY then
        return nil
    end
    if db.zoomClosed ~= nil then
        db.zoomClosed = nil
    end
    local chars = db.zoomClosedChars
    if type(chars) ~= "table" or Z.isSecretTable(chars) then
        if not create then
            return nil
        end
        chars = {}
        db.zoomClosedChars = chars
    end
    return chars
end

function Z.closedEntry(closed)
    if type(closed) ~= "table" or Z.isSecretTable(closed) then
        return nil
    end
    local mapID, scale, stamp = Z.numberOrNil(closed.map), Z.numberOrNil(closed.s), Z.numberOrNil(closed.t)
    local x, y = Z.position(Z.numberOrNil(closed.x)), Z.position(Z.numberOrNil(closed.y))
    if not mapID or not scale or scale <= 0 or not x or not y or not stamp then
        return nil
    end
    return { map = mapID, s = scale, x = x, y = y, t = stamp, pm = Z.numberOrNil(closed.pm) }
end

function Z.ownClosed()
    local key = Z.charKey()
    if not key then
        return nil, nil
    end
    local chars = Z.closedChars(false)
    if not chars then
        return nil, key
    end
    return chars[key], key
end

function Z.closedView()
    local view = Z.closedEntry(Z.ownClosed())
    if not view or Z.now() - view.t > Z.CLOSED_MAX_AGE then
        return nil
    end
    return view
end

function Z.closedCount()
    local chars = Z.closedChars(false)
    local count = 0
    if chars then
        for _ in pairs(chars) do
            count = count + 1
        end
    end
    return count
end

function Z.inInstance()
    if type(ns.overlaysSuppressedBy) == "function" then
        local ok, held = pcall(ns.overlaysSuppressedBy, "dungeon")
        if ok and not Z.isSecret(held) and held == true then
            return true
        end
    end
    if type(IsInInstance) ~= "function" then
        return false
    end
    local ok, inside = pcall(IsInInstance)
    return ok and not Z.isSecret(inside) and inside == true
end

function Z.quiet()
    return Z.gamepad() or (type(ns.mapQuiet) == "function" and ns.mapQuiet() == true)
end

function Z.closedReady()
    if not Z.keep() or Z.quiet() or Z.inCombat() or Z.inInstance() then
        return nil
    end
    return Z.closedView()
end

function Z.sameZone(view)
    local now = Z.rawPlayerMap()
    return type(view) == "table" and view.pm ~= nil and now ~= nil and now == view.pm
end

function Z.closedUsable()
    local view = Z.closedReady()
    if view and Z.zoneJump() and not Z.sameZone(view) then
        return nil
    end
    return view
end

function Z.openJump()
    local view = Z.closedReady()
    if not view or not Z.zoneJump() or Z.sameZone(view) then
        return nil
    end
    return Z.playerMap()
end

function Z.applyJump()
    local mapID = Z.jumpPending
    Z.jumpPending = nil
    if not mapID or Z.quiet() or Z.inCombat() or Z.inInstance() then
        return false
    end
    if Z.mapID() ~= mapID then
        if type(WorldMapFrame) ~= "table" or type(WorldMapFrame.SetMapID) ~= "function" then
            return false
        end
        local ok = pcall(WorldMapFrame.SetMapID, WorldMapFrame, mapID)
        if not ok or Z.mapID() ~= mapID then
            return false
        end
    end
    Z.jumpTarget = { map = mapID, clock = Z.clock }
    Z.view.mapID = nil
    return true
end

function Z.takeJump(mapID)
    local jump = Z.jumpTarget
    Z.jumpTarget = nil
    if type(jump) == "table" and mapID ~= nil and jump.map == mapID and Z.clock - jump.clock <= Z.AUTO_WINDOW then
        return jump
    end
    return nil
end

function Z.holdsOpen()
    if Z.openHold ~= nil then
        return Z.openHold == true
    end
    return Z.closedUsable() ~= nil
end

function Z.applyClosed()
    local view = Z.closedPending
    Z.closedPending = nil
    if type(view) ~= "table" or Z.quiet() or Z.inCombat() or Z.inInstance() then
        Z.openHold = false
        return false
    end
    if Z.mapID() ~= view.map then
        if type(WorldMapFrame) ~= "table" or type(WorldMapFrame.SetMapID) ~= "function" then
            Z.openHold = false
            return false
        end
        local ok = pcall(WorldMapFrame.SetMapID, WorldMapFrame, view.map)
        if not ok or Z.mapID() ~= view.map then
            Z.openHold = false
            return false
        end
    end
    Z.closedTarget = view
    Z.view.mapID = nil
    return true
end

function Z.takeClosed(mapID)
    local closed = Z.closedTarget
    Z.closedTarget = nil
    if type(closed) == "table" and mapID ~= nil and closed.map == mapID then
        return closed
    end
    return nil
end

function Z.saveClosed(scale, x, y)
    if not Z.keep() or Z.quiet() or Z.inCombat() or Z.closedPending ~= nil then
        return false
    end
    local mapID = Z.view.mapID
    if not mapID or mapID ~= Z.mapID() then
        return false
    end
    if not scale then
        scale, x, y = Z.finalView()
    end
    if not scale then
        return false
    end
    local key = Z.charKey()
    local chars = key and Z.closedChars(true)
    if not chars then
        return false
    end
    local now = Z.now()
    for other, entry in pairs(chars) do
        if other ~= key then
            local view = Z.closedEntry(entry)
            if not view or now - view.t > Z.CLOSED_MAX_AGE then
                chars[other] = nil
            end
        end
    end
    chars[key] = { map = mapID, s = scale, x = x, y = y, t = now, pm = Z.rawPlayerMap() }
    return true
end

function Z.caveLast()
    local caves = ns.caveMaps
    if type(caves) ~= "table" then
        return nil
    end
    return caves.lastZoom
end

function Z.caveBusy()
    local caves = ns.caveMaps
    if type(caves) ~= "table" then
        return false
    end
    if caves.zoomPending == true then
        return true
    end
    local last = caves.lastZoom
    return last ~= Z.caveMark and type(last) == "table" and last.method ~= nil
end

function Z.addHistory(kind, scale, x, y)
    table.insert(Z.history, 1, { kind = kind, mapID = Z.mapID(), s = scale, x = x, y = y, time = Z.now() })
    for index = #Z.history, Z.HISTORY_MAX + 1, -1 do
        Z.history[index] = nil
    end
end

function Z.applyRaw(container, scale, x, y)
    if type(container.InstantPanAndZoom) == "function" then
        if pcall(container.InstantPanAndZoom, container, scale, x, y, true) then
            return "InstantPanAndZoom"
        end
    end
    local zoomed = type(container.SetZoomTarget) == "function"
        and pcall(container.SetZoomTarget, container, scale)
    local panned = type(container.SetPanTarget) == "function"
        and pcall(container.SetPanTarget, container, x, y)
    if zoomed or panned then
        return "SetZoomTarget"
    end
    return nil
end

function Z.applyView(container, scale, x, y, kind)
    local method = Z.applyRaw(container, scale, x, y)
    if not method then
        return nil
    end
    if method == "InstantPanAndZoom" then
        Z.syncView(scale, x, y)
    else
        Z.setView(Z.mapID(), scale, x, y)
    end
    Z.anim = nil
    Z.recordAt = nil
    Z.addHistory(kind, Z.view.s, Z.view.x, Z.view.y)
    return method
end

function Z.applyTarget(container, scale, x, y, kind)
    pcall(Z.watchLevels)
    scale = Z.clampScale(container, scale)
    local ok, method = pcall(Z.applyView, container, scale, x, y, kind)
    if not ok then
        Z.remember(method)
        return nil, scale
    end
    return method, scale
end

function Z.mapChanged(container, mapID, scale, x, y)
    local auto = Z.takeAutoSwitch(mapID)
    local closed = Z.takeClosed(mapID)
    local locate = Z.takeLocate(mapID)
    local jump = Z.takeJump(mapID)
    local caveBusy = Z.caveBusy()
    Z.caveMark = Z.caveLast()
    Z.setView(mapID, scale, x, y)
    Z.recordAt = nil
    Z.resetAt = nil
    if not locate and not Z.keep() then
        return false
    end
    local target, tx, ty, kind = Z.restoreTarget(mapID, auto, closed, locate, jump)
    if not locate and (jump or (auto and auto.jump)) then
        Z.lastJump = { mapID = mapID, open = jump ~= nil, done = false, time = Z.now() }
    end
    if not target then
        return false
    end
    if caveBusy then
        Z.lastRestore = { mapID = mapID, kind = kind, skipped = "cave", time = Z.now() }
        return false
    end
    if Z.inCombat() then
        Z.lastRestore = { mapID = mapID, kind = kind, skipped = "combat", time = Z.now() }
        return false
    end
    local method, applied = Z.applyTarget(container, target, tx, ty, kind)
    if not method then
        Z.lastRestore = { mapID = mapID, kind = kind, skipped = "failed", time = Z.now() }
        return false
    end
    Z.lastRestore = { mapID = mapID, scale = applied, x = tx, y = ty, method = method, kind = kind, time = Z.now() }
    Z.viewScale = { mapID = mapID, s = applied }
    if kind == "zone" and type(Z.lastJump) == "table" and Z.lastJump.mapID == mapID then
        Z.lastJump.done = true
    end
    return true
end

function Z.setLocate(mapID, scale, x, y)
    Z.closedPending = nil
    Z.closedTarget = nil
    Z.jumpPending = nil
    Z.jumpTarget = nil
    Z.autoSwitch = nil
    Z.locateTarget = { mapID = mapID, s = scale, x = x, y = y, t = Z.clock }
end

function Z.takeLocate(mapID)
    local target = Z.locateTarget
    Z.locateTarget = nil
    if type(target) == "table" and mapID ~= nil and target.mapID == mapID
        and Z.clock - target.t <= Z.LOCATE_WINDOW then
        return target
    end
    return nil
end

function Z.locateHere(mapID, scale, x, y)
    local container = Z.container()
    if not container or not mapID or mapID ~= Z.mapID() then
        return nil
    end
    if Z.openHold == nil then
        Z.beginOpen()
    end
    Z.openHold = false
    Z.locateTarget = nil
    Z.closedPending = nil
    Z.closedTarget = nil
    Z.jumpPending = nil
    Z.jumpTarget = nil
    Z.autoSwitch = nil
    local method, applied = Z.applyTarget(container, scale, x, y, "locate")
    if not method then
        Z.lastRestore = { mapID = mapID, kind = "locate", skipped = "failed", time = Z.now() }
        return nil
    end
    Z.resetAt = nil
    Z.lastRestore = { mapID = mapID, scale = applied, x = x, y = y, method = method, kind = "locate", time = Z.now() }
    Z.viewScale = { mapID = mapID, s = applied }
    return method, applied
end

function Z.showView(mapID, scale, x, y)
    local container = Z.container()
    scale, x, y = Z.numberOrNil(scale), Z.position(Z.numberOrNil(x)), Z.position(Z.numberOrNil(y))
    if not container or not mapID or mapID ~= Z.mapID() or not scale or scale <= 0 or not x or not y then
        return false
    end
    if Z.quiet() or Z.inCombat() then
        return false
    end
    local method = Z.applyTarget(container, scale, x, y, "switch")
    if not method then
        return false
    end
    Z.resetAt = nil
    return true
end

function Z.flagField(object, key)
    local ok, value = pcall(function()
        return object[key]
    end)
    return ok and not Z.isSecret(value) and value == true
end

function Z.mouseDown(container)
    if type(container) == "table" and Z.flagField(container, "isLeftButtonDown") then
        return true
    end
    if type(IsMouseButtonDown) ~= "function" then
        return false
    end
    local down = Z.pcallValue(IsMouseButtonDown, "LeftButton")
    return not Z.isSecret(down) and down == true
end

function Z.isResetShape(container, before, scale, x, y)
    local minScale = Z.scaleBounds(container)
    if not minScale or minScale <= 0 or type(before) ~= "number" then
        return false
    end
    if before <= minScale * Z.RESET_FROM or math.abs(scale - minScale) > minScale * Z.RESET_SCALE then
        return false
    end
    return math.abs(x - 0.5) <= Z.RESET_CENTER and math.abs(y - 0.5) <= Z.RESET_CENTER
end

function Z.levelIndex(levels, scale)
    for index = 1, #levels do
        local level = levels[index]
        local value = type(level) == "table" and not Z.isSecretTable(level) and Z.numberOrNil(level.scale)
        if value and math.abs(value - scale) <= Z.LEVEL_EPS * math.max(1, value) then
            return index
        end
    end
    return nil
end

function Z.isLevelStep(container, before, scale)
    if type(before) ~= "number" or type(scale) ~= "number" then
        return false
    end
    local levels = rawget(container, "zoomLevels")
    if type(levels) ~= "table" or Z.isSecretTable(levels) then
        return false
    end
    local from, to = Z.levelIndex(levels, before), Z.levelIndex(levels, scale)
    return from ~= nil and to ~= nil and math.abs(from - to) == 1
end

function Z.noteForeignStep(container, before, scale)
    if Z.catchMode ~= 1 or not Z.catcherShown or Z.wheelEvents > 0 then
        return
    end
    if not Z.isLevelStep(container, before, scale) then
        return
    end
    Z.foreignSteps = Z.foreignSteps + 1
    if Z.foreignSteps >= Z.FALLBACK_JUMPS then
        Z.setCatchMode(2)
    end
end

function Z.reapply(container)
    if Z.inCombat() then
        return false
    end
    local view = Z.view
    local mapID, scale, x, y = view.mapID, view.s, view.x, view.y
    if not Z.applyTarget(container, scale, x, y, "reset") then
        return false
    end
    Z.resets = Z.resets + 1
    Z.resetAt = Z.clock
    Z.lastReset = { mapID = mapID, scale = scale, x = x, y = y, time = Z.now() }
    return true
end

function Z.adopt(container, mapID, scale, x, y, kind)
    local before = Z.view.s
    Z.setView(mapID, scale, x, y)
    Z.adopted = Z.adopted + 1
    Z.lastAdopt = { kind = kind, mapID = mapID, s = scale, x = x, y = y, time = Z.now() }
    if kind == "game" then
        Z.noteForeignStep(container, before, scale)
    end
    if kind ~= "reset" and Z.keep() then
        Z.recordAt = Z.clock + Z.RECORD_DELAY
    end
end

function Z.observe(container)
    local mapID = Z.mapID()
    if not mapID then
        return
    end
    local scale, x, y = Z.readView()
    local view = Z.view
    if mapID ~= view.mapID then
        Z.anim = nil
        Z.mapChanged(container, mapID, scale, x, y)
        return
    end
    if not scale or Z.anim or Z.sameView(view, scale, x, y) then
        return
    end
    local mouse = Z.mouseDown(container)
    local recent = Z.wheelAt ~= nil and Z.clock - Z.wheelAt <= Z.WHEEL_HOLD
    if not mouse and not recent and Z.isResetShape(container, view.s, scale, x, y) then
        if Z.resetAt ~= nil and Z.clock - Z.resetAt <= Z.RESET_REPEAT then
            Z.resetAt = nil
            Z.adopt(container, mapID, scale, x, y, "reset")
            return
        end
        if Z.reapply(container) then
            return
        end
    end
    Z.adopt(container, mapID, scale, x, y, mouse and "drag" or "game")
end

function Z.wheelOn()
    return Z.db().wheelZoom ~= false
end

function Z.wheelStep()
    local value = Z.db().wheelStep
    if Z.isSecret(value) then
        return Z.WHEEL_STEP_DEFAULT
    end
    value = tonumber(value)
    if value and Z.WHEEL_FACTORS[value] then
        return value
    end
    return Z.WHEEL_STEP_DEFAULT
end

function Z.wheelFactor()
    return Z.WHEEL_FACTORS[Z.wheelStep()]
end

function Z.smooth()
    return Z.db().wheelSmooth ~= false
end

function Z.cursor(container)
    if type(container.GetNormalizedCursorPosition) == "function" then
        local ok, x, y = pcall(container.GetNormalizedCursorPosition, container)
        if ok then
            x, y = Z.position(Z.numberOrNil(x)), Z.position(Z.numberOrNil(y))
            if x and y then
                return x, y
            end
        end
    end
    return 0.5, 0.5
end

function Z.followAnchor()
    local locate = ns.mapLocate
    if type(locate) ~= "table" or type(locate.followAnchor) ~= "function" then
        return nil
    end
    local ok, x, y = pcall(locate.followAnchor)
    if not ok then
        return nil
    end
    x, y = Z.position(Z.numberOrNil(x)), Z.position(Z.numberOrNil(y))
    if x and y then
        return x, y
    end
    return nil
end

function Z.zoomAt(container, scale, ax, ay, fromScale, fromX, fromY)
    local ratio = fromScale / scale
    local x = ax + (fromX - ax) * ratio
    local y = ay + (fromY - ay) * ratio
    local method = Z.applyRaw(container, scale, x, y)
    if not method then
        return false
    end
    if method == "InstantPanAndZoom" then
        Z.syncView(scale, x, y)
    else
        Z.setView(Z.mapID(), scale, x, y)
    end
    return true
end

function Z.finishZoom()
    Z.anim = nil
    Z.wheelAt = Z.clock
    if Z.keep() then
        Z.recordAt = Z.clock + Z.RECORD_DELAY
    end
end

function Z.wheel(delta)
    Z.wheelEvents = Z.wheelEvents + 1
    delta = Z.numberOrNil(delta)
    local container = Z.container()
    if not delta or delta == 0 or not container or Z.quiet() or not Z.visible() then
        return false
    end
    if Z.view.mapID == nil or Z.view.mapID ~= Z.mapID() then
        Z.observe(container)
    end
    pcall(Z.watchLevels)
    local scale, x, y = Z.readView()
    if not scale then
        return false
    end
    local minScale, maxScale = Z.scaleBounds(container)
    local anim = Z.anim
    local base = anim and anim.target or scale
    local target = base * Z.wheelFactor() ^ delta
    if maxScale and target > maxScale then
        target = maxScale
    end
    if minScale and target < minScale then
        target = minScale
    end
    local ax, ay = Z.cursor(container)
    local fx, fy = Z.followAnchor()
    if fx and fy then
        ax, ay = fx, fy
    end
    Z.wheelAt = Z.clock
    Z.lastWheel = { delta = delta, x = ax, y = ay, target = target, time = Z.now() }
    if not anim and math.abs(target - scale) <= scale * Z.ANIM_SNAP then
        Z.lastWheel.clamped = true
        return false
    end
    Z.recordAt = nil
    if Z.smooth() then
        Z.anim = { target = target, x = ax, y = ay }
        return true
    end
    Z.anim = nil
    if Z.zoomAt(container, target, ax, ay, scale, x, y) then
        Z.finishZoom()
    end
    return true
end

function Z.animate(container, elapsed)
    local anim = Z.anim
    local scale, x, y = Z.readView()
    local view = Z.view
    if not scale or Z.mapID() ~= view.mapID or not view.s
        or math.abs(scale - view.s) > Z.EPS * math.max(1, scale) then
        Z.anim = nil
        return
    end
    local share = 1 - math.exp(-math.max(0, elapsed) / Z.ANIM_TAU)
    local nextScale = scale * (anim.target / scale) ^ share
    local done = math.abs(anim.target - nextScale) <= anim.target * Z.ANIM_SNAP
    if done then
        nextScale = anim.target
    end
    if not Z.zoomAt(container, nextScale, anim.x, anim.y, scale, x, y) then
        Z.anim = nil
        return
    end
    if done then
        Z.finishZoom()
    end
end

function Z.onMouseWheel(_, delta)
    local ok, err = pcall(Z.wheel, delta)
    if not ok then
        Z.remember(err)
    end
end

function Z.buildCatcher()
    if Z.catcher then
        return Z.catcher
    end
    local container = Z.container()
    if not container or type(CreateFrame) ~= "function" then
        return nil
    end
    local ok, frame = pcall(CreateFrame, "Frame", "BetterMapsZoomCatcher", container)
    if not ok or type(frame) ~= "table" then
        return nil
    end
    pcall(frame.SetAllPoints, frame, container)
    local strata = Z.call(container, "GetFrameStrata")
    if not Z.isSecret(strata) and type(strata) == "string" then
        pcall(frame.SetFrameStrata, frame, strata)
    end
    pcall(frame.SetFrameLevel, frame, Z.WHEEL_LEVEL)
    pcall(frame.EnableMouse, frame, false)
    pcall(frame.EnableMouseWheel, frame, true)
    frame:SetScript("OnMouseWheel", Z.onMouseWheel)
    pcall(frame.Hide, frame)
    Z.catcher = frame
    Z.catcherShown = false
    return frame
end

function Z.syncCatcher()
    local want = Z.wheelOn() and not Z.quiet()
    local frame = Z.catcher
    if not frame then
        if not want then
            return
        end
        frame = Z.buildCatcher()
        if not frame then
            return
        end
    end
    if want ~= Z.catcherShown then
        Z.catcherShown = want
        if want then
            pcall(frame.Show, frame)
        else
            pcall(frame.Hide, frame)
        end
    end
end

function Z.setCatchMode(mode)
    local frame = Z.catcher
    if not frame then
        return false
    end
    if mode == 2 then
        if Z.inCombat() then
            return false
        end
        if type(frame.SetPropagateMouseClicks) ~= "function" or type(frame.SetPropagateMouseMotion) ~= "function" then
            Z.catchFailed = true
            return false
        end
        local clicks = pcall(frame.SetPropagateMouseClicks, frame, true)
        local motion = pcall(frame.SetPropagateMouseMotion, frame, true)
        if not clicks or not motion then
            Z.catchFailed = true
            return false
        end
        pcall(frame.EnableMouse, frame, true)
        pcall(frame.EnableMouseWheel, frame, true)
        Z.catchMode = 2
        return true
    end
    if Z.catchMode == 2 and Z.inCombat() then
        return false
    end
    pcall(frame.EnableMouse, frame, false)
    pcall(frame.EnableMouseWheel, frame, true)
    Z.catchMode = 1
    Z.catchFailed = false
    Z.foreignSteps = 0
    return true
end

function Z.caveZoomView(last)
    if type(last) ~= "table" or Z.isSecretTable(last) or last.skipped ~= nil or last.method == nil then
        return nil
    end
    local scale = Z.numberOrNil(last.scale)
    local x = Z.position(Z.numberOrNil(last.x))
    local y = Z.position(Z.numberOrNil(last.y))
    if not scale or scale <= 0 or not x or not y then
        return nil
    end
    return scale, x, y
end

function Z.takeCaveZoom()
    local last = Z.caveLast()
    if last == Z.caveSeen then
        return false
    end
    Z.caveSeen = last
    local scale, x, y = Z.caveZoomView(last)
    local mapID = Z.mapID()
    if not scale or not mapID then
        return false
    end
    local memory = Z.memory(true)
    if not memory then
        return false
    end
    memory[mapID] = { s = scale, x = x, y = y, t = Z.now() }
    Z.prune(memory)
    if Z.view.mapID == mapID then
        Z.syncView(scale, x, y)
    end
    Z.recordAt = nil
    Z.lastRecord = { mapID = mapID, scale = scale, x = x, y = y, source = "cave", time = Z.now() }
    return true
end

function Z.record(scale, x, y)
    Z.recordAt = nil
    if not Z.keep() or Z.quiet() then
        return false
    end
    local mapID = Z.view.mapID
    if not mapID or mapID ~= Z.mapID() then
        return false
    end
    if not scale then
        scale, x, y = Z.finalView()
    end
    if not scale then
        return false
    end
    local memory = Z.memory(true)
    if not memory then
        return false
    end
    local old = memory[mapID]
    local before
    if type(old) == "table" and not Z.isSecretTable(old) then
        if Z.sameView(old, scale, x, y) then
            return false
        end
        before = Z.numberOrNil(old.s)
    end
    local known = Z.viewScale
    if type(known) == "table" and known.mapID == mapID then
        before = known.s
    end
    memory[mapID] = { s = scale, x = x, y = y, t = Z.now() }
    Z.prune(memory)
    Z.lastRecord = { mapID = mapID, scale = scale, x = x, y = y, source = Z.viewSource, time = Z.now() }
    Z.noteDensity(mapID, scale, before)
    Z.viewScale = { mapID = mapID, s = scale }
    return true
end

function Z.step(elapsed)
    Z.clock = Z.clock + elapsed
    Z.syncCatcher()
    if Z.quiet() then
        Z.anim = nil
        Z.recordAt = nil
        Z.view.mapID = nil
        return
    end
    if not Z.visible() then
        return
    end
    if Z.openHold == nil then
        Z.beginOpen()
    end
    if Z.closedPending ~= nil then
        Z.applyClosed()
    end
    if Z.jumpPending ~= nil then
        Z.applyJump()
    end
    local container = Z.container()
    if not container then
        return
    end
    if Z.anim then
        Z.animate(container, elapsed)
    end
    Z.observe(container)
    if Z.keep() then
        Z.takeCaveZoom()
    else
        Z.caveSeen = Z.caveLast()
    end
    if Z.recordAt ~= nil and Z.clock >= Z.recordAt and not Z.anim and not Z.mouseDown(container) then
        Z.record()
    end
end

if type(ns.perfWrap) == "function" then
    Z.step = ns.perfWrap("zoom", Z.step)
end

function Z.onUpdate(_, elapsed)
    local ok, err = pcall(Z.step, Z.numberOrNil(elapsed) or 0)
    if not ok then
        Z.remember(err)
    end
end

function Z.safe(fn)
    return function()
        local ok, err = pcall(fn)
        if not ok then
            Z.remember(err)
        end
    end
end

function Z.forget()
    Z.setView(nil, nil, nil, nil)
    Z.anim = nil
    Z.recordAt = nil
    Z.resetAt = nil
    Z.wheelAt = nil
    Z.viewScale = nil
end

function Z.beginOpen()
    Z.forget()
    Z.caveMark = Z.caveLast()
    Z.caveSeen = Z.caveMark
    Z.closedTarget = nil
    Z.jumpTarget = nil
    Z.closedPending = Z.closedUsable()
    Z.jumpPending = nil
    if Z.closedPending == nil then
        Z.jumpPending = Z.openJump()
    end
    Z.openHold = Z.closedPending ~= nil
end

function Z.onShow()
    if Z.openHold ~= nil then
        return
    end
    Z.beginOpen()
end

function Z.onHide()
    local scale, x, y = Z.finalView()
    if Z.view.mapID ~= nil and Z.keep() and not Z.takeCaveZoom() and (Z.recordAt ~= nil or Z.anim ~= nil) then
        Z.record(scale, x, y)
    end
    Z.saveClosed(scale, x, y)
    Z.autoSwitch = nil
    Z.closedPending = nil
    Z.closedTarget = nil
    Z.jumpPending = nil
    Z.jumpTarget = nil
    Z.locateTarget = nil
    Z.openHold = nil
    Z.forget()
end

function Z.setupKeep()
    if Z.keepHooked or type(WorldMapFrame) ~= "table" or type(CreateFrame) ~= "function" then
        return
    end
    Z.keepHooked = true
    local driver = CreateFrame("Frame", nil, WorldMapFrame)
    driver:SetScript("OnUpdate", Z.onUpdate)
    Z.keepDriver = driver
    if type(ns.onMapShow) == "function" then
        ns.onMapShow(Z.safe(Z.onShow))
        ns.onMapHide(Z.safe(Z.onHide))
    end
end

function Z.trySetupKeep()
    local ok, err = pcall(Z.setupKeep)
    if not ok then
        Z.remember(err)
    end
end

function Z.setKeep(value)
    local db = Z.db()
    if db == Z.EMPTY then
        return false
    end
    db.zoomKeep = value and true or false
    Z.trySetupKeep()
    Z.caveSeen = Z.caveLast()
    Z.recordAt = nil
    if db.zoomKeep and Z.visible() then
        Z.openHold = false
        Z.closedPending = nil
        if Z.view.mapID == nil then
            local scale, x, y = Z.readView()
            if scale then
                Z.setView(Z.mapID(), scale, x, y)
            end
        end
    end
    return true
end

function Z.setZoneJump(value)
    local db = Z.db()
    if db == Z.EMPTY then
        return false
    end
    db.zoneJump = value and true or false
    if not db.zoneJump then
        Z.jumpPending = nil
        Z.jumpTarget = nil
    end
    return true
end

function Z.setWheel(value)
    local db = Z.db()
    if db == Z.EMPTY then
        return false
    end
    db.wheelZoom = value and true or false
    if db.wheelZoom then
        Z.wheelEvents = 0
        Z.setCatchMode(1)
    else
        Z.anim = nil
    end
    Z.trySetupKeep()
    if Z.visible() then
        local ok, err = pcall(Z.syncCatcher)
        if not ok then
            Z.remember(err)
        end
    end
    return true
end

function Z.setWheelStep(value)
    local step = tonumber(value)
    if Z.isSecret(value) or not step or not Z.WHEEL_FACTORS[step] then
        return false
    end
    local db = Z.db()
    if db == Z.EMPTY then
        return false
    end
    db.wheelStep = step
    return true
end

function Z.setWheelSmooth(value)
    local db = Z.db()
    if db == Z.EMPTY then
        return false
    end
    db.wheelSmooth = value and true or false
    return true
end

function Z.stepOptions()
    local list = {}
    for step = 1, 3 do
        list[#list + 1] = { value = step, text = L[Z.WHEEL_STEP_KEYS[step]] }
    end
    return list
end

function Z.clearMemory()
    local count = Z.memoryCount()
    local db = Z.db()
    if db ~= Z.EMPTY then
        db.zoomMemory = {}
        db.zoomLast = nil
        db.zoomClosed = nil
        db.zoomClosedChars = nil
    end
    Z.viewScale = nil
    Z.recordAt = nil
    return count
end

function Z.onOff(value)
    if value then
        return L.STATE_ON
    end
    return L.STATE_OFF
end

function Z.keepText()
    local text = string.format(L.ZOOMKEEP_STATE, Z.onOff(Z.keep()), Z.memoryCount())
    if Z.gamepad() then
        text = text .. L.GAMEPAD_PAUSED_SUFFIX
    end
    return text
end

function Z.zoneText()
    local text = string.format(L.ZONEJUMP_STATE, Z.onOff(Z.zoneJump()))
    if Z.zoneJump() and not Z.keep() then
        text = text .. L.ZONEJUMP_NEEDS_KEEP
    end
    if Z.gamepad() then
        text = text .. L.GAMEPAD_PAUSED_SUFFIX
    end
    return text
end

function Z.number(value)
    if type(value) ~= "number" then
        return "-"
    end
    return string.format("%.3f", value)
end

Z.SKIP_KEYS = { cave = "ZOOMKEEP_SKIP_CAVE", combat = "ZOOMKEEP_SKIP_COMBAT", failed = "ZOOMKEEP_SKIP_FAILED",
    gamepad = "ZOOMKEEP_SKIP_GAMEPAD" }

Z.KIND_KEYS = { entry = "ZOOMKEEP_KIND_ENTRY", global = "ZOOMKEEP_KIND_GLOBAL", closed = "ZOOMKEEP_KIND_CLOSED",
    auto = "ZOOMKEEP_KIND_AUTO", locate = "ZOOMKEEP_KIND_LOCATE", zone = "ZOOMKEEP_KIND_ZONE" }

function Z.wheelText()
    local text = string.format(L.ZOOMWHEEL_STATE, Z.onOff(Z.wheelOn()), L[Z.WHEEL_STEP_KEYS[Z.wheelStep()]],
        Z.onOff(Z.smooth()))
    if Z.gamepad() then
        text = text .. L.GAMEPAD_PAUSED_SUFFIX
    end
    return text
end

function Z.debugEntries()
    local memory = Z.memory(false)
    local list = {}
    if memory then
        for key in pairs(memory) do
            local scale, x, y = Z.entry(key)
            if scale then
                local entry = memory[key]
                list[#list + 1] = { mapID = key, s = scale, x = x, y = y, t = Z.numberOrNil(entry.t) or 0 }
            end
        end
    end
    table.sort(list, function(a, b)
        if a.t ~= b.t then
            return a.t > b.t
        end
        return tostring(a.mapID) < tostring(b.mapID)
    end)
    for index = 1, math.min(#list, Z.ENTRY_LINES) do
        local item = list[index]
        Z.say(string.format(L.ZOOMKEEP_DBG_ENTRY, tostring(item.mapID), Z.number(item.s), Z.number(item.x),
            Z.number(item.y)))
    end
    if #list > Z.ENTRY_LINES then
        Z.say(string.format(L.ZOOMKEEP_DBG_MORE, #list - Z.ENTRY_LINES))
    end
end

function Z.debugHistory()
    local history = Z.history
    if #history == 0 then
        Z.say(L.ZOOMKEEP_DBG_NOHISTORY)
        return
    end
    for index = 1, math.min(#history, Z.HISTORY_LINES) do
        local item = history[index]
        Z.say(string.format(L.ZOOMKEEP_DBG_HISTORY, tostring(item.kind), tostring(item.mapID), Z.number(item.s),
            Z.number(item.x), Z.number(item.y), Z.age(item.time)))
    end
end

function Z.catcherState()
    if not Z.catcher then
        return L.ZOOMWHEEL_CATCHER_NONE
    end
    if Z.quiet() then
        return L.ZOOMWHEEL_CATCHER_PAUSED
    end
    if Z.catcherShown and Z.wheelOn() then
        return L.ZOOMWHEEL_CATCHER_ACTIVE
    end
    return L.ZOOMWHEEL_CATCHER_OFF
end

function Z.debugResets()
    local reset = Z.lastReset
    if type(reset) ~= "table" then
        Z.say(L.ZOOMKEEP_DBG_NORESETS)
    else
        Z.say(string.format(L.ZOOMKEEP_DBG_RESETS, Z.resets, tostring(reset.mapID), Z.age(reset.time)))
    end
end

Z.ADOPT_KEYS = { drag = "ZOOMWHEEL_ADOPT_DRAG", game = "ZOOMWHEEL_ADOPT_GAME", reset = "ZOOMWHEEL_ADOPT_RESET" }

function Z.debugWheel()
    local text = string.format(L.ZOOMWHEEL_DBG_CATCHER, Z.catcherState(), Z.catchMode, Z.wheelEvents, Z.foreignSteps)
    if Z.catchFailed then
        text = text .. L.ZOOMWHEEL_DBG_NOMODE2
    end
    Z.say(text)
    local last = Z.lastWheel
    if type(last) ~= "table" then
        Z.say(L.ZOOMWHEEL_DBG_NOWHEEL)
    else
        local direction = last.delta > 0 and L.ZOOMWHEEL_IN or L.ZOOMWHEEL_OUT
        Z.say(string.format(L.ZOOMWHEEL_DBG_WHEEL, direction, Z.number(last.x), Z.number(last.y),
            Z.number(last.target), Z.age(last.time)))
    end
    local container = Z.container()
    local scale = container and Z.numberOrNil(Z.call(container, "GetCanvasScale")) or nil
    local minScale, maxScale
    if container then
        minScale, maxScale = Z.scaleBounds(container)
    end
    local anim = Z.anim
    local target = anim and anim.target or scale
    Z.say(string.format(L.ZOOMWHEEL_DBG_SCALE, Z.number(scale), Z.number(target), Z.number(minScale),
        Z.number(maxScale), anim and L.STATE_YES or L.STATE_NO))
    local view = Z.view
    Z.say(string.format(L.ZOOMWHEEL_DBG_VIEW, tostring(view.mapID), Z.number(view.s), Z.number(view.x),
        Z.number(view.y)))
    Z.debugResets()
    local adopt = Z.lastAdopt
    if type(adopt) ~= "table" then
        Z.say(L.ZOOMWHEEL_DBG_NOADOPT)
    else
        Z.say(string.format(L.ZOOMWHEEL_DBG_ADOPT, Z.adopted, L[Z.ADOPT_KEYS[adopt.kind] or "ZOOMWHEEL_ADOPT_GAME"],
            tostring(adopt.mapID), Z.age(adopt.time)))
    end
end

function Z.age(stamp)
    if type(stamp) ~= "number" then
        return "-"
    end
    return tostring(math.max(0, math.floor(Z.now() - stamp)))
end

function Z.debugClosed()
    local closed, key = Z.ownClosed()
    local chars = string.format(L.ZOOM_DEBUG_CLOSED_CHARS, key or "-", Z.closedCount())
    if type(closed) ~= "table" or Z.isSecretTable(closed) or Z.numberOrNil(closed.map) == nil then
        Z.say(L.ZOOMKEEP_DBG_NOCLOSED .. chars)
        return
    end
    local text = string.format(L.ZOOMKEEP_DBG_CLOSED, tostring(Z.numberOrNil(closed.map)),
        Z.number(Z.numberOrNil(closed.s)), Z.number(Z.numberOrNil(closed.x)), Z.number(Z.numberOrNil(closed.y)),
        Z.age(Z.numberOrNil(closed.t)))
    if Z.closedView() == nil then
        text = text .. L.ZOOMKEEP_DBG_CLOSED_OLD
    end
    Z.say(text .. chars)
end

function Z.debugZone()
    Z.say(Z.zoneText())
    local closed = Z.closedEntry((Z.ownClosed()))
    local before = closed and closed.pm and tostring(closed.pm) or "-"
    local now = Z.rawPlayerMap()
    local same
    if not closed then
        same = L.ZONEJUMP_DBG_NOCLOSED
    elseif Z.sameZone(closed) then
        same = L.ZONEJUMP_DBG_SAME
    else
        same = L.ZONEJUMP_DBG_OTHER
    end
    Z.say(string.format(L.ZONEJUMP_DBG_MAPS, now and tostring(now) or "-", before, same))
    Z.say(string.format(L.ZONEJUMP_DBG_EVENT, Z.age(Z.zoneEventAt)))
    local last = Z.lastJump
    if type(last) ~= "table" then
        Z.say(L.ZONEJUMP_DBG_NOJUMP)
        return
    end
    local how = last.open and L.ZONEJUMP_DBG_OPEN or L.ZONEJUMP_DBG_FOLLOW
    local result = last.done and L.ZONEJUMP_DBG_DONE or L.ZONEJUMP_DBG_NOSPOT
    Z.say(string.format(L.ZONEJUMP_DBG_LAST, tostring(last.mapID), how, result, Z.age(last.time)))
end

function Z.debugDensity()
    local scale, yardsPerScale, stamp = Z.density()
    if not scale then
        Z.say(L.ZOOMKEEP_DBG_NODENSITY)
    else
        Z.say(string.format(L.ZOOMKEEP_DBG_DENSITY, Z.number(yardsPerScale), Z.number(scale), Z.age(stamp)))
    end
    local last = Z.lastRestore
    local key = type(last) == "table" and Z.KIND_KEYS[last.kind] or "ZOOMKEEP_KIND_NONE"
    Z.say(string.format(L.ZOOMKEEP_DBG_KIND, L[key]))
end

function Z.debugKeep()
    Z.say(Z.keepText())
    Z.say(Z.wheelText())
    Z.debugWheel()
    Z.debugEntries()
    local last = Z.lastRestore
    if type(last) ~= "table" then
        Z.say(L.ZOOMKEEP_DBG_NORESTORE)
    elseif last.skipped then
        local key = Z.SKIP_KEYS[last.skipped] or "ZOOMKEEP_SKIP_FAILED"
        Z.say(string.format(L.ZOOMKEEP_DBG_SKIPPED, tostring(last.mapID), L[key]))
    else
        Z.say(string.format(L.ZOOMKEEP_DBG_RESTORE, tostring(last.mapID), Z.number(last.scale), Z.number(last.x),
            Z.number(last.y), tostring(last.method)))
    end
    Z.debugClosed()
    Z.debugZone()
    Z.debugDensity()
    local record = Z.lastRecord
    if type(record) ~= "table" then
        Z.say(L.ZOOMKEEP_DBG_NORECORD)
    else
        Z.say(string.format(L.ZOOMKEEP_DBG_RECORD, tostring(record.mapID), Z.number(record.scale),
            Z.number(record.x), Z.number(record.y), tostring(record.source)))
    end
    Z.debugHistory()
    local scale, x, y = Z.readView()
    local source = scale and tostring(Z.viewSource) or L.STATE_NO
    Z.say(string.format(L.ZOOMKEEP_DBG_VIEW, tostring(Z.mapID()), Z.number(scale), Z.number(x), Z.number(y),
        source))
end

function Z.keepCommand(value)
    if value == nil then
        Z.say(Z.keepText())
        return
    end
    if value == "on" or value == "an" then
        Z.setKeep(true)
    elseif value == "off" or value == "aus" then
        Z.setKeep(false)
    elseif value == "clear" or value == "leeren" then
        Z.say(string.format(L.ZOOMKEEP_CMD_CLEARED, Z.clearMemory()))
        return
    else
        Z.say(L.ZOOMKEEP_CMD_INVALID)
        return
    end
    Z.say(string.format(L.ZOOMKEEP_CMD_SET, Z.onOff(Z.keep())))
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, "BMAPS_ZOOMKEEP")
    end
end

function Z.zoneCommand(value)
    if value == nil then
        Z.say(Z.zoneText())
        return
    end
    local state = Z.switchWord(value)
    if state == nil then
        Z.say(L.ZONEJUMP_CMD_INVALID)
        return
    end
    Z.setZoneJump(state)
    Z.say(Z.zoneText())
    Z.notify("BMAPS_ZONEJUMP")
end

Z.ON_WORDS = { on = true, an = true, ["1"] = true }
Z.OFF_WORDS = { off = true, aus = true, ["0"] = true }

function Z.switchWord(value)
    if Z.ON_WORDS[value] then
        return true
    end
    if Z.OFF_WORDS[value] then
        return false
    end
    return nil
end

function Z.notify(variable)
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, variable)
    end
end

function Z.wheelCommand(kind, value)
    if value == nil then
        Z.say(Z.wheelText())
        return
    end
    if kind == "step" then
        if not Z.setWheelStep(value) then
            Z.say(L.ZOOMWHEEL_CMD_INVALID)
            return
        end
        Z.notify("BMAPS_WHEELSTEP")
    else
        local state = Z.switchWord(value)
        if state == nil then
            Z.say(L.ZOOMWHEEL_CMD_INVALID)
            return
        end
        if kind == "wheel" then
            Z.setWheel(state)
            Z.notify("BMAPS_WHEELZOOM")
        else
            Z.setWheelSmooth(state)
            Z.notify("BMAPS_WHEELSMOOTH")
        end
    end
    Z.say(Z.wheelText())
end

Z.WHEEL_COMMANDS = { rad = "wheel", wheel = "wheel", tempo = "step", speed = "step", animation = "smooth",
    anim = "smooth", smooth = "smooth" }

function Z.stateText()
    local hook = Z.hooked and tostring(Z.hookKind) or L.STATE_NO
    local text = string.format(L.MAPZOOM_CMD_STATE, Z.factorText(Z.factor()), hook)
    if Z.gamepad() then
        text = text .. L.GAMEPAD_PAUSED_SUFFIX
    end
    return text
end

function Z.command(args)
    if type(args) ~= "table" then
        args = {}
    end
    local value = args[1]
    if value == nil then
        Z.say(Z.stateText())
        Z.say(Z.wheelText())
        Z.say(Z.keepText())
        Z.say(Z.zoneText())
        return
    end
    if value == "keep" or value == "merken" then
        Z.keepCommand(args[2])
        return
    end
    if value == "zone" or value == "gebiet" then
        Z.zoneCommand(args[2])
        return
    end
    if value == "debug" then
        Z.debugKeep()
        return
    end
    local kind = Z.WHEEL_COMMANDS[value]
    if kind then
        Z.wheelCommand(kind, args[2])
        return
    end
    if value == "off" or value == "aus" then
        value = 1
    end
    local factor = Z.normalize(value)
    if not factor then
        Z.say(L.MAPZOOM_CMD_INVALID)
        return
    end
    Z.setFactor(factor)
    Z.say(string.format(L.MAPZOOM_CMD_SET, Z.factorText(Z.factor())))
    Z.notify("BMAPS_MAPZOOM")
end

function Z.onEvent(event, ...)
    if Z.isSecret(event) or type(event) ~= "string" then
        return
    end
    if event == "ZONE_CHANGED_NEW_AREA" then
        Z.zoneEventAt = Z.now()
        return
    end
    if event == "ADDON_LOADED" then
        local name = ...
        if Z.isSecret(name) or name ~= "Blizzard_WorldMap" then
            return
        end
    end
    Z.trySetup()
end

Z.trySetup()

pcall(function()
    local events = CreateFrame("Frame")
    events:SetScript("OnEvent", function(_, event, ...)
        local ok, err = pcall(Z.onEvent, event, ...)
        if not ok then
            Z.remember(err)
        end
    end)
    for _, name in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA" }) do
        pcall(events.RegisterEvent, events, name)
    end
    Z.eventFrame = events
end)
