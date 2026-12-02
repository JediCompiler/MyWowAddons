local ADDON, ns = ...
local L = ns.L

local S = {}
ns.mapSwitch = S

S.DELAY = 0.2
S.INTERVAL = 1
S.EMPTY = {}
S.EVENTS = {
    "ZONE_CHANGED", "ZONE_CHANGED_INDOORS", "ZONE_CHANGED_NEW_AREA", "MINIMAP_ZONE_CHANGED",
    "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED",
}
S.SETUP_EVENTS = { ADDON_LOADED = true, PLAYER_LOGIN = true }
S.OPEN_GRACE = 0.5
S.CITIES = { 1453, 1454, 1455, 1456, 1457, 1458 }
S.CITY_SET = { [1453] = true, [1454] = true, [1455] = true, [1456] = true, [1457] = true, [1458] = true }

S.lastBest = nil
S.manual = false
S.switching = false
S.hooked = false
S.hideHooked = false
S.showHooked = false
S.opening = false
S.openedAt = nil
S.openCheckTime = nil
S.openShownMap = nil
S.openResult = nil
S.fallbackMap = nil
S.fallbackRaw = nil
S.hookMap = nil
S.driver = nil
S.timer = nil
S.wait = 0
S.pending = false
S.elapsed = 0
S.lastSwitchMap = nil
S.lastSwitchTime = nil
S.switches = 0
S.keepSkips = 0
S.lastKeepSkipMap = nil
S.lastKeepSkipTime = nil
S.lastError = nil
S.LINK_GRID = 200
S.LINK_CACHE_MAX = 4000
S.CURSOR_MAX_AGE = 1
S.BOUNCE_GAP = 0.5
S.linkCache = {}
S.linkCacheSize = 0
S.linkShapeCache = {}
S.cursorMap = nil
S.cursorX = nil
S.cursorY = nil
S.cursorAt = nil
S.view = nil
S.bounces = 0
S.lastBounce = nil
S.lastBounceAt = nil
S.LOG_MAX = 10
S.CAUSE_WINDOW = 1
S.WHEEL_WINDOW = 1.5
S.changeLog = {}
S.changeHead = 0
S.changeCount = 0
S.RESTORE_CAUSE = { zone = "jump", closed = "closed", locate = "locate" }
S.CAUSE_KEYS = {
    follow = "SWITCH_CAUSE_FOLLOW", bounce = "SWITCH_CAUSE_BOUNCE", jump = "SWITCH_CAUSE_JUMP",
    closed = "SWITCH_CAUSE_CLOSED", locate = "SWITCH_CAUSE_LOCATE", world = "SWITCH_CAUSE_WORLD",
    click = "SWITCH_CAUSE_CLICK", open = "SWITCH_CAUSE_OPEN", foreign = "SWITCH_CAUSE_FOREIGN",
}

function S.isSecret(value)
    if type(ns.isSecret) == "function" then
        return ns.isSecret(value)
    end
    if issecretvalue and issecretvalue(value) then
        return true
    end
    return false
end

function S.numberOrNil(value)
    if S.isSecret(value) or type(value) ~= "number" then
        return nil
    end
    if value ~= value or value == math.huge or value == -math.huge then
        return nil
    end
    return value
end

function S.pcallValue(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, value = pcall(fn, ...)
    if ok then
        return value
    end
    return nil
end

function S.call(object, method, ...)
    if type(object) ~= "table" or type(object[method]) ~= "function" then
        return nil
    end
    return S.pcallValue(object[method], object, ...)
end

function S.say(text)
    if type(ns.say) == "function" then
        ns.say(text)
    elseif type(print) == "function" then
        print(text)
    end
end

function S.remember(err)
    S.lastError = tostring(err)
    if type(ns.errorLog) == "table" and type(ns.errorLog.module) == "function" then
        pcall(ns.errorLog.module, "MapSwitch", err)
    end
end

function S.safe(fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            S.remember(err)
        end
    end
end

function S.db()
    if type(ns.getDB) == "function" then
        local db = S.pcallValue(ns.getDB)
        if type(db) == "table" then
            return db
        end
    end
    return S.EMPTY
end

function S.enabled()
    return S.db().autoSwitch ~= false
end

function S.mapFrame()
    if type(WorldMapFrame) ~= "table" then
        return nil
    end
    return WorldMapFrame
end

function S.mapShown()
    local frame = S.mapFrame()
    if not frame then
        return false
    end
    local shown = S.call(frame, "IsShown")
    return not S.isSecret(shown) and shown == true
end

function S.shownMap()
    local frame = S.mapFrame()
    if not frame then
        return nil
    end
    return S.numberOrNil(S.call(frame, "GetMapID"))
end

function S.rawBest()
    if type(C_Map) ~= "table" or type(C_Map.GetBestMapForUnit) ~= "function" then
        return nil
    end
    return S.numberOrNil(S.pcallValue(C_Map.GetBestMapForUnit, "player"))
end

function S.zoneTexts()
    local texts = {}
    local sources = { _G.GetZoneText, _G.GetMinimapZoneText }
    for index = 1, 2 do
        local text = S.pcallValue(sources[index])
        if not S.isSecret(text) and type(text) == "string" and text ~= "" then
            texts[#texts + 1] = text
        end
    end
    return texts
end

function S.cityFallback()
    local texts = S.zoneTexts()
    if #texts == 0 then
        return nil
    end
    for _, id in ipairs(S.CITIES) do
        local name = S.mapName(id)
        if name then
            for _, text in ipairs(texts) do
                if text == name then
                    return id
                end
            end
        end
    end
    return nil
end

function S.best()
    local raw = S.rawBest()
    if not raw then
        S.fallbackMap = nil
        S.fallbackRaw = nil
        return nil
    end
    if not S.CITY_SET[raw] then
        local city = S.cityFallback()
        if city then
            S.fallbackMap = city
            S.fallbackRaw = raw
            return city
        end
    end
    S.fallbackMap = nil
    S.fallbackRaw = nil
    return raw
end

function S.inCombat()
    if type(InCombatLockdown) ~= "function" then
        return false
    end
    local value = S.pcallValue(InCombatLockdown)
    return not S.isSecret(value) and value == true
end

function S.now()
    if type(time) == "function" then
        return S.numberOrNil(S.pcallValue(time))
    end
    return nil
end

function S.clock()
    if type(GetTime) == "function" then
        return S.numberOrNil(S.pcallValue(GetTime))
    end
    return nil
end

function S.inOpenWindow()
    if S.opening then
        return true
    end
    if not S.openedAt then
        return false
    end
    local now = S.clock()
    return now ~= nil and now - S.openedAt < S.OPEN_GRACE
end

function S.mapName(mapID)
    if not mapID or type(C_Map) ~= "table" or type(C_Map.GetMapInfo) ~= "function" then
        return nil, nil
    end
    local info = S.pcallValue(C_Map.GetMapInfo, mapID)
    if type(info) ~= "table" or S.isSecret(info) then
        return nil, nil
    end
    local name = info.name
    if S.isSecret(name) or type(name) ~= "string" or name == "" then
        name = nil
    end
    return name, S.numberOrNil(info.mapType)
end

function S.mapText(mapID)
    if not mapID then
        return L.STATE_UNKNOWN
    end
    local name, kind = S.mapName(mapID)
    if name and kind then
        return string.format(L.SWITCH_MAP_TYPE, tostring(mapID), name, tostring(kind))
    elseif name then
        return string.format(L.SWITCH_MAP_NAME, tostring(mapID), name)
    end
    return tostring(mapID)
end

function S.gamepad()
    return type(ns.gamepadSafe) == "function" and ns.gamepadSafe() == true
end

function S.switchTo(mapID)
    if S.gamepad() then
        S.gamepadSkips = (S.gamepadSkips or 0) + 1
        return false
    end
    local frame = S.mapFrame()
    if not frame or type(frame.SetMapID) ~= "function" then
        return false
    end
    local previous = S.seenMap
    local cause = S.recentTarget(S.zoomField("locateTarget"), S.numberOrNil(S.zoomField("clock"))) and "locate"
        or "follow"
    S.switching = true
    local ok, err = pcall(frame.SetMapID, frame, mapID)
    S.switching = false
    S.seenMap = S.numberOrNil(S.currentMap())
    if not ok then
        S.remember(err)
        return false
    end
    if S.seenMap ~= previous then
        S.logChange(previous, S.seenMap, cause)
    end
    S.switches = S.switches + 1
    S.lastSwitchMap = mapID
    S.lastSwitchTime = S.now()
    return true
end

function S.zoomCall(name, ...)
    local zoom = ns.mapZoom
    if type(zoom) ~= "table" or type(zoom[name]) ~= "function" then
        return nil
    end
    local ok, value = pcall(zoom[name], ...)
    if not ok then
        S.remember(value)
        return nil
    end
    if S.isSecret(value) or type(value) ~= "boolean" then
        return nil
    end
    return value
end

function S.followTo(mapID)
    if S.gamepad() then
        S.gamepadSkips = (S.gamepadSkips or 0) + 1
        return false
    end
    if S.zoomCall("allowAutoSwitch", mapID) == false then
        S.keepSkips = S.keepSkips + 1
        S.lastKeepSkipMap = mapID
        S.lastKeepSkipTime = S.now()
        S.manual = true
        return false
    end
    return S.switchTo(mapID)
end

function S.check()
    local best = S.best()
    if not best then
        return false
    end
    if S.lastBest == nil then
        S.lastBest = best
        return false
    end
    local changed = best ~= S.lastBest
    if S.enabled() and S.mapShown() then
        if S.inCombat() then
            return false
        end
        local shown = S.shownMap()
        S.lastBest = best
        if changed then
            S.manual = false
            if shown ~= best then
                return S.followTo(best)
            end
            return false
        end
        if not S.manual and not S.opening and S.hooked and shown ~= nil and shown == S.hookMap
            and shown ~= best then
            return S.followTo(best)
        end
        return false
    end
    if changed then
        S.manual = false
    end
    S.lastBest = best
    return false
end

function S.openCheck()
    S.opening = false
    S.openCheckTime = S.now()
    S.openShownMap = S.shownMap()
    if not S.enabled() then
        S.openResult = "off"
        return false
    end
    if S.manual then
        S.openResult = "manual"
        return false
    end
    if S.inCombat() then
        S.openResult = "combat"
        return false
    end
    if S.zoomCall("holdsOpen") == true then
        S.openResult = "keep"
        S.manual = true
        return false
    end
    local best = S.best()
    if not best then
        S.openResult = "unknown"
        return false
    end
    if S.openShownMap == best then
        S.openResult = "fits"
        return false
    end
    if S.switchTo(best) then
        S.openResult = "switched"
        return true
    end
    S.openResult = "failed"
    return false
end

function S.currentMap()
    local frame = S.mapFrame()
    if not frame or type(frame.GetMapID) ~= "function" then
        return nil
    end
    local ok, value = pcall(frame.GetMapID, frame)
    if not ok or S.isSecret(value) then
        return nil
    end
    return value
end

function S.linkShapes(childMap)
    local cached = S.linkShapeCache[childMap]
    if cached ~= nil then
        return cached
    end
    local areas = {}
    local labels = ns.mapZoneLabels
    if type(labels) == "table" then
        for _, list in pairs(labels) do
            if type(list) == "table" then
                for _, entry in ipairs(list) do
                    if type(entry) == "table" and entry.map == childMap and entry.kind ~= "zone"
                        and type(entry.id) == "number" then
                        areas[entry.id] = true
                    end
                end
            end
        end
    end
    local shapes = {}
    local caves = ns.mapCaves
    if next(areas) ~= nil and type(caves) == "table" then
        for _, entry in ipairs(caves) do
            if type(entry) == "table" and areas[entry.area] and type(entry.i) == "number"
                and type(entry.x) == "number" and type(entry.y) == "number" and type(entry.rot) == "number"
                and type(entry.minx) == "number" and type(entry.maxx) == "number"
                and type(entry.miny) == "number" and type(entry.maxy) == "number" then
                shapes[#shapes + 1] = { i = entry.i, x = entry.x, y = entry.y, cos = math.cos(entry.rot),
                    sin = math.sin(entry.rot), minx = entry.minx, maxx = entry.maxx, miny = entry.miny,
                    maxy = entry.maxy }
            end
        end
    end
    if #shapes == 0 then
        shapes = false
    end
    S.linkShapeCache[childMap] = shapes
    return shapes
end

function S.vectorXY(vector)
    if type(vector) ~= "table" or (type(ns.isSecretTable) == "function" and ns.isSecretTable(vector)) then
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
    return S.numberOrNil(x), S.numberOrNil(y)
end

function S.worldPos(mapID, x, y)
    if type(C_Map) ~= "table" or type(C_Map.GetWorldPosFromMapPos) ~= "function"
        or type(CreateVector2D) ~= "function" then
        return nil
    end
    local ok, instanceID, world = pcall(C_Map.GetWorldPosFromMapPos, mapID, CreateVector2D(x, y))
    if not ok then
        return nil
    end
    instanceID = S.numberOrNil(instanceID)
    local wx, wy = S.vectorXY(world)
    if not instanceID or not wx or not wy then
        return nil
    end
    return instanceID, wx, wy
end

function S.insideShape(shape, wx, wy)
    local dx, dy = wx - shape.x, wy - shape.y
    local lx = shape.cos * dx + shape.sin * dy
    local ly = -shape.sin * dx + shape.cos * dy
    return lx >= shape.minx and lx <= shape.maxx and ly >= shape.miny and ly <= shape.maxy
end

function S.linkFits(parentMap, childMap, x, y)
    parentMap, childMap = S.numberOrNil(parentMap), S.numberOrNil(childMap)
    x, y = S.numberOrNil(x), S.numberOrNil(y)
    if not parentMap or not childMap or not x or not y or parentMap == childMap then
        return true
    end
    if x < 0 or x > 1 or y < 0 or y > 1 then
        return true
    end
    local shapes = S.linkShapes(childMap)
    if not shapes then
        return true
    end
    local gx = math.min(S.LINK_GRID - 1, math.floor(x * S.LINK_GRID))
    local gy = math.min(S.LINK_GRID - 1, math.floor(y * S.LINK_GRID))
    local key = parentMap .. ":" .. childMap .. ":" .. gx .. ":" .. gy
    local cached = S.linkCache[key]
    if cached ~= nil then
        return cached
    end
    local instanceID, wx, wy = S.worldPos(parentMap, (gx + 0.5) / S.LINK_GRID, (gy + 0.5) / S.LINK_GRID)
    if not instanceID then
        return true
    end
    local known, fits = false, false
    for _, shape in ipairs(shapes) do
        if shape.i == instanceID then
            known = true
            if S.insideShape(shape, wx, wy) then
                fits = true
                break
            end
        end
    end
    if not known then
        fits = true
    end
    if S.linkCacheSize >= S.LINK_CACHE_MAX then
        S.linkCache = {}
        S.linkCacheSize = 0
    end
    S.linkCache[key] = fits
    S.linkCacheSize = S.linkCacheSize + 1
    return fits
end

function S.canvasFocus(frame)
    if type(frame.IsCanvasMouseFocus) ~= "function" then
        return true
    end
    local ok, focus = pcall(frame.IsCanvasMouseFocus, frame)
    return not (ok and not S.isSecret(focus) and focus == false)
end

function S.forgetCursor()
    S.cursorMap, S.cursorX, S.cursorY, S.cursorAt = nil, nil, nil, nil
end

function S.noteCursor(mapID)
    local frame = S.mapFrame()
    if not mapID or not frame or not S.mapShown() or not S.canvasFocus(frame) then
        S.forgetCursor()
        return
    end
    local container = frame.ScrollContainer
    if type(container) ~= "table" or type(container.GetNormalizedCursorPosition) ~= "function" then
        S.forgetCursor()
        return
    end
    local ok, nx, ny = pcall(container.GetNormalizedCursorPosition, container)
    nx, ny = ok and S.numberOrNil(nx), ok and S.numberOrNil(ny)
    if not nx or not ny or nx < 0 or nx > 1 or ny < 0 or ny > 1 then
        S.forgetCursor()
        return
    end
    S.cursorMap, S.cursorX, S.cursorY, S.cursorAt = mapID, nx, ny, S.clock()
end

function S.noteView(mapID)
    local zoom = ns.mapZoom
    local good = type(zoom) == "table" and zoom.lastGood or nil
    if type(good) ~= "table" or not mapID or good.mapID ~= mapID then
        return
    end
    local scale, x, y = S.numberOrNil(good.s), S.numberOrNil(good.x), S.numberOrNil(good.y)
    if not scale or not x or not y then
        return
    end
    local view = S.view
    if not view then
        view = {}
        S.view = view
    end
    view.mapID, view.s, view.x, view.y = mapID, scale, x, y
end

function S.blizzardTarget(parentMap, x, y)
    if type(C_Map) ~= "table" or type(C_Map.GetMapInfoAtPosition) ~= "function" then
        return nil
    end
    local info = S.pcallValue(C_Map.GetMapInfoAtPosition, parentMap, x, y)
    if type(info) ~= "table" or (type(ns.isSecretTable) == "function" and ns.isSecretTable(info)) then
        return nil
    end
    return S.numberOrNil(info.mapID)
end

function S.shouldBounce(fromMap, toMap)
    if not fromMap or not toMap or fromMap == toMap or S.cursorMap ~= fromMap then
        return false
    end
    if S.gamepad() or (type(ns.mapQuiet) == "function" and ns.mapQuiet()) or S.inCombat() then
        return false
    end
    local now = S.clock()
    if not now or not S.cursorAt or now - S.cursorAt > S.CURSOR_MAX_AGE then
        return false
    end
    if S.lastBounceAt and now - S.lastBounceAt < S.BOUNCE_GAP then
        return false
    end
    if S.linkFits(fromMap, toMap, S.cursorX, S.cursorY) then
        return false
    end
    return S.blizzardTarget(fromMap, S.cursorX, S.cursorY) == toMap
end

function S.restoreView(mapID)
    local view = S.view
    local zoom = ns.mapZoom
    if not view or view.mapID ~= mapID or type(zoom) ~= "table" or type(zoom.showView) ~= "function" then
        return false
    end
    local ok, done = pcall(zoom.showView, mapID, view.s, view.x, view.y)
    if not ok then
        S.remember(done)
        return false
    end
    return done == true
end

function S.bounce(fromMap, toMap)
    local frame = S.mapFrame()
    if not frame or type(frame.SetMapID) ~= "function" then
        return false
    end
    S.switching = true
    local ok, err = pcall(frame.SetMapID, frame, fromMap)
    S.switching = false
    S.seenMap = S.numberOrNil(S.currentMap())
    S.lastBounceAt = S.clock()
    if not ok then
        S.remember(err)
        return false
    end
    if S.seenMap ~= fromMap then
        return false
    end
    S.logChange(toMap, fromMap, "bounce")
    S.bounces = S.bounces + 1
    S.lastBounce = { from = toMap, to = fromMap, time = S.now(), view = S.restoreView(fromMap) }
    S.forgetCursor()
    return true
end

function S.zoomField(name)
    local zoom = ns.mapZoom
    if type(zoom) ~= "table" then
        return nil
    end
    return rawget(zoom, name)
end

function S.recentTarget(target, clock)
    if type(target) ~= "table" then
        return false
    end
    local stamp = S.numberOrNil(rawget(target, "clock")) or S.numberOrNil(rawget(target, "t"))
    if not stamp or not clock then
        return true
    end
    local age = clock - stamp
    return age >= 0 and age <= S.CAUSE_WINDOW
end

function S.recentRestore()
    local last = S.zoomField("lastRestore")
    if type(last) ~= "table" then
        return nil
    end
    local stamp = S.numberOrNil(rawget(last, "time"))
    local now = S.now()
    local kind = rawget(last, "kind")
    if not stamp or not now or type(kind) ~= "string" or S.isSecret(kind) then
        return nil
    end
    local age = now - stamp
    if age < 0 or age > S.CAUSE_WINDOW then
        return nil
    end
    return kind
end

function S.zoomCause()
    local clock = S.numberOrNil(S.zoomField("clock"))
    local restore = S.recentRestore()
    if S.recentTarget(S.zoomField("jumpTarget"), clock) then
        return "jump", restore
    end
    if S.recentTarget(S.zoomField("closedTarget"), clock) then
        return "closed", restore
    end
    if S.recentTarget(S.zoomField("locateTarget"), clock) then
        return "locate", restore
    end
    return S.RESTORE_CAUSE[restore], restore
end

function S.wheelAgo()
    local clock = S.numberOrNil(S.zoomField("clock"))
    local wheelAt = S.numberOrNil(S.zoomField("wheelAt"))
    if not clock or not wheelAt then
        return nil
    end
    local age = clock - wheelAt
    if age < 0 or age > S.WHEEL_WINDOW then
        return nil
    end
    return age
end

function S.worldSwitched()
    local view = ns.dungeonView
    if type(view) ~= "table" then
        return false
    end
    local stamp = S.numberOrNil(rawget(view, "lastWorldSwitch"))
    local now = S.clock()
    if not stamp or not now then
        return false
    end
    local age = now - stamp
    return age >= 0 and age <= S.CAUSE_WINDOW
end

function S.logChange(fromMap, toMap, cause, restore, clickMap)
    if fromMap == nil and toMap == nil then
        return
    end
    local index = S.changeHead % S.LOG_MAX + 1
    S.changeHead = index
    local entry = S.changeLog[index]
    if not entry then
        entry = {}
        S.changeLog[index] = entry
    end
    local now = S.now()
    entry.stamp = now and type(date) == "function" and S.pcallValue(date, "%H:%M:%S", now) or nil
    entry.from = fromMap
    entry.to = toMap
    entry.cause = cause
    entry.restore = restore
    entry.click = clickMap
    entry.wheel = S.wheelAgo()
    if S.changeCount < S.LOG_MAX then
        S.changeCount = S.changeCount + 1
    end
end

function S.noteChange(fromMap, toMap)
    local cause, restore
    local clickMap = nil
    if S.worldSwitched() then
        cause = "world"
    else
        cause, restore = S.zoomCause()
    end
    if not cause then
        local now = S.clock()
        if fromMap and S.cursorMap == fromMap and S.cursorAt and now and now - S.cursorAt <= S.CAUSE_WINDOW then
            cause = "click"
            clickMap = S.blizzardTarget(fromMap, S.cursorX, S.cursorY) or false
        elseif S.inOpenWindow() then
            cause = "open"
        else
            cause = "foreign"
        end
    end
    S.logChange(fromMap, toMap, cause, restore, clickMap)
end

function S.decimal(value)
    local text = string.format("%.1f", value)
    local mark = L.SWITCH_DECIMAL_MARK
    if type(mark) == "string" and mark ~= "." then
        text = string.gsub(text, "%.", mark)
    end
    return text
end

function S.extraText(entry)
    local parts = ""
    if type(entry.restore) == "string" then
        parts = parts .. string.format(L.SWITCH_CAUSE_RESTORE, entry.restore)
    end
    if entry.click ~= nil then
        local target = entry.click and S.mapText(entry.click) or L.STATE_UNKNOWN
        parts = parts .. string.format(L.SWITCH_CAUSE_CLICK_AT, target)
    end
    if entry.wheel then
        parts = parts .. string.format(L.SWITCH_WHEEL_AGO, S.decimal(entry.wheel))
    end
    return parts
end

function S.causeText(cause)
    local key = S.CAUSE_KEYS[cause]
    local text = key and L[key]
    if type(text) == "string" then
        return text
    end
    return tostring(cause)
end

function S.logLines()
    local lines = {}
    for step = 0, S.changeCount - 1 do
        local index = (S.changeHead - 1 - step) % S.LOG_MAX + 1
        local entry = S.changeLog[index]
        if entry then
            lines[#lines + 1] = string.format(L.SWITCH_DBG_LOG_LINE, tostring(entry.stamp or L.STATE_UNKNOWN),
                S.mapText(entry.from), S.mapText(entry.to), S.causeText(entry.cause), S.extraText(entry))
        end
    end
    return lines
end

function S.logDebug()
    if S.changeCount == 0 then
        S.say(L.SWITCH_DBG_LOG_NONE)
        return
    end
    S.say(L.SWITCH_DBG_LOG_HEAD)
    local lines = S.logLines()
    for index = 1, #lines do
        S.say(lines[index])
    end
end

function S.watchMap()
    local mapID = S.numberOrNil(S.currentMap())
    if mapID == S.seenMap then
        S.noteCursor(mapID)
        S.noteView(mapID)
        return
    end
    local previous = S.seenMap
    S.seenMap = mapID
    if not S.switching then
        S.noteChange(previous, mapID)
    end
    if not S.switching and S.mapShown() and S.shouldBounce(previous, mapID) and S.bounce(previous, mapID) then
        return
    end
    S.forgetCursor()
    S.onSetMapID(nil, mapID)
end

function S.onSetMapID(_, mapID)
    S.hookMap = S.numberOrNil(mapID)
    if S.switching or S.inOpenWindow() or not S.mapShown() then
        return
    end
    local id = S.numberOrNil(mapID)
    local home = S.best() or S.lastBest
    S.manual = id ~= nil and id ~= home
end

function S.onShow()
    S.manual = false
    S.opening = true
    S.openedAt = S.clock()
    if not S.driver then
        S.openCheck()
    end
end

function S.onHide()
    S.manual = false
    S.opening = false
    S.openedAt = nil
end

function S.schedule()
    local timer = S.timer
    if not timer then
        S.check()
        return
    end
    S.wait = S.DELAY
    S.pending = true
    timer:Show()
end

function S.timerUpdate(frame, elapsed)
    if type(ns.mapQuiet) == "function" and ns.mapQuiet() then
        S.pending = false
    end
    if not S.pending then
        frame:Hide()
        return
    end
    S.wait = S.wait - (S.numberOrNil(elapsed) or 0)
    if S.wait > 0 then
        return
    end
    S.pending = false
    frame:Hide()
    S.check()
end

function S.driverUpdate(_, elapsed)
    if not S.opening then
        S.elapsed = S.elapsed + (S.numberOrNil(elapsed) or 0)
        if S.elapsed < S.INTERVAL then
            return
        end
    end
    if type(ns.mapQuiet) == "function" and ns.mapQuiet() then
        return
    end
    if S.opening then
        S.openCheck()
        return
    end
    S.elapsed = 0
    S.check()
end

if type(ns.perfWrap) == "function" then
    S.driverUpdate = ns.perfWrap("switch", S.driverUpdate)
end

function S.setup()
    local frame = S.mapFrame()
    if not frame then
        return false
    end
    if not S.hooked and type(ns.onWatchTick) == "function" then
        S.seenMap = S.numberOrNil(S.currentMap())
        ns.onWatchTick(S.safe(S.watchMap))
        S.hooked = true
    end
    if not S.hideHooked and type(ns.onMapHide) == "function" then
        ns.onMapHide(S.safe(S.onHide))
        S.hideHooked = true
    end
    if not S.showHooked and type(ns.onMapShow) == "function" then
        ns.onMapShow(S.safe(S.onShow))
        S.showHooked = true
    end
    if not S.driver and type(CreateFrame) == "function" then
        local ok, driver = pcall(CreateFrame, "Frame", nil, frame)
        if ok and type(driver) == "table" then
            driver:SetScript("OnUpdate", S.safe(S.driverUpdate))
            S.driver = driver
        elseif not ok then
            S.remember(driver)
        end
    end
    return S.hooked
end

function S.onEvent(event, ...)
    if S.isSecret(event) or type(event) ~= "string" then
        return
    end
    if S.SETUP_EVENTS[event] then
        if event == "ADDON_LOADED" then
            local name = ...
            if S.isSecret(name) or name ~= "Blizzard_WorldMap" then
                return
            end
        end
        S.setup()
        return
    end
    if event == "PLAYER_ENTERING_WORLD" then
        S.setup()
    end
    S.schedule()
end

function S.setEnabled(value)
    local db = S.db()
    if db == S.EMPTY then
        return false
    end
    db.autoSwitch = value and true or false
    S.manual = false
    return true
end

function S.openText()
    if not S.openCheckTime then
        return L.SWITCH_DBG_OPEN_NO
    end
    local stamp = L.STATE_UNKNOWN
    if type(date) == "function" then
        stamp = S.pcallValue(date, "%H:%M:%S", S.openCheckTime) or stamp
    end
    local result = L["SWITCH_OPEN_" .. string.upper(tostring(S.openResult or "unknown"))] or L.STATE_UNKNOWN
    return string.format(L.SWITCH_DBG_OPEN, tostring(stamp), S.mapText(S.openShownMap), result)
end

function S.summary()
    local best = S.best()
    S.say(string.format(L.SWITCH_SUMMARY, S.enabled() and L.STATE_ON or L.STATE_OFF, S.mapText(best)))
end

function S.bounceText()
    local last = S.lastBounce
    if not last then
        return L.STATE_NO
    end
    local stamp = L.STATE_UNKNOWN
    if last.time and type(date) == "function" then
        stamp = S.pcallValue(date, "%H:%M:%S", last.time) or stamp
    end
    return tostring(stamp) .. " " .. S.mapText(last.from) .. " -> " .. S.mapText(last.to)
end

function S.debug()
    local shown = S.mapShown()
    S.say(string.format(L.SWITCH_DBG_STATE, S.enabled() and L.STATE_ON or L.STATE_OFF,
        S.hooked and L.STATE_YES or L.STATE_NO))
    S.say(string.format(L.SWITCH_DBG_BEST, S.mapText(S.best())))
    if S.fallbackMap then
        S.say(string.format(L.SWITCH_DBG_FALLBACK, string.format(L.SWITCH_FALLBACK_USED,
            S.mapText(S.fallbackMap), S.mapText(S.fallbackRaw))))
    else
        S.say(string.format(L.SWITCH_DBG_FALLBACK, L.STATE_NO))
    end
    if shown then
        S.say(string.format(L.SWITCH_DBG_SHOWN, S.mapText(S.shownMap())))
    else
        S.say(L.SWITCH_DBG_CLOSED)
    end
    S.say(string.format(L.SWITCH_DBG_LAST, S.lastBest and S.mapText(S.lastBest) or L.STATE_UNKNOWN))
    S.say(string.format(L.SWITCH_DBG_MANUAL, S.manual and L.STATE_YES or L.STATE_NO))
    S.say(S.openText())
    if S.lastSwitchMap then
        local stamp = L.STATE_UNKNOWN
        if S.lastSwitchTime and type(date) == "function" then
            stamp = S.pcallValue(date, "%H:%M:%S", S.lastSwitchTime) or stamp
        end
        S.say(string.format(L.SWITCH_DBG_SWITCH, tostring(stamp), S.mapText(S.lastSwitchMap),
            tostring(S.switches)))
    else
        S.say(L.SWITCH_DBG_NOSWITCH)
    end
    S.say(string.format(L.SWITCH_DBG_COUNT, tostring(S.switches)))
    S.say(string.format(L.SWITCH_DEBUG_BOUNCE, tostring(S.bounces), S.bounceText()))
    if S.keepSkips > 0 then
        S.say(string.format(L.SWITCH_KEEP_SKIPS, tostring(S.keepSkips), S.mapText(S.lastKeepSkipMap)))
    end
    if S.gamepad() then
        S.say(string.format(L.SWITCH_GAMEPAD_PAUSED, tostring(S.gamepadSkips or 0)))
    end
    S.logDebug()
    if S.lastError then
        S.say(string.format(L.SWITCH_DBG_ERROR, S.lastError))
    end
end

function S.command(args)
    if type(args) ~= "table" then
        args = {}
    end
    local value = args[1]
    if value == "on" or value == "an" then
        S.setEnabled(true)
    elseif value == "off" or value == "aus" then
        S.setEnabled(false)
    elseif value == "debug" then
        S.debug()
        return
    elseif value ~= nil then
        S.say(L.SWITCH_CMD_INVALID)
        return
    end
    S.say(string.format(L.SWITCH_CMD_STATE, S.enabled() and L.STATE_ON or L.STATE_OFF))
    if S.gamepad() then
        S.say(string.format(L.SWITCH_GAMEPAD_PAUSED, tostring(S.gamepadSkips or 0)))
    end
    if value ~= nil and type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, "BMAPS_AUTOSWITCH")
    end
end

pcall(S.setup)

pcall(function()
    local timer = CreateFrame("Frame")
    timer:SetScript("OnUpdate", S.safe(S.timerUpdate))
    timer:SetScript("OnEvent", function(_, event, ...)
        local ok, err = pcall(S.onEvent, event, ...)
        if not ok then
            S.remember(err)
        end
    end)
    timer:Hide()
    for _, name in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN" }) do
        pcall(timer.RegisterEvent, timer, name)
    end
    for _, name in ipairs(S.EVENTS) do
        pcall(timer.RegisterEvent, timer, name)
    end
    S.timer = timer
end)
