local ADDON, ns = ...
local L = ns.L

local X = {}
ns.passages = X

X.OFFSETS = { 60, 150, 300 }
X.CONTINENT_TYPE = 2
X.SIZE_MIN = 16
X.SIZE_MAX = 40
X.SIZE_DEFAULT = 24
X.LEVEL = 1850
X.ZOOM_GROW = 0.2
X.HIGHLIGHT = 1.4
X.ALPHA_PATH = 0.75
X.COLOR = { 0.2, 0.9, 0.2 }
X.SHOW_TYPES = { [3] = true, [5] = true }
X.ZONE_TYPE = 3
X.DEPTH = 8
X.ARROW_FILE = "Interface\\AddOns\\" .. ADDON .. "\\Textures\\arrow"
X.ARROW_ATLASES = { "Navigation-Tracked-Arrow", "NPE_ArrowUp" }
X.TIP_GOLD = { 1, 0.82, 0 }
X.TIP_GRAY = { 0.6, 0.6, 0.6 }
X.TWO_PI = math.pi * 2
X.EMPTY = {}

X.pins = {}
X.used = 0
X.sides = {}
X.cache = {}
X.instanceCache = {}
X.continentCache = {}
X.continentByMap = {}
X.infoCache = {}
X.arrowSource = nil
X.hiddenVersion = 0
X.sig = {}
X.registered = false
X.lastError = nil
X.info = { drawn = 0, hidden = 0, total = 0 }

function X.isSecret(value)
    if type(ns.isSecret) == "function" then
        return ns.isSecret(value)
    end
    if issecretvalue and issecretvalue(value) then
        return true
    end
    return false
end

function X.isSecretTable(value)
    if type(ns.isSecretTable) == "function" then
        return ns.isSecretTable(value)
    end
    if issecrettable and issecrettable(value) then
        return true
    end
    return false
end

function X.numberOrNil(value)
    if X.isSecret(value) or type(value) ~= "number" then
        return nil
    end
    if value ~= value or value == math.huge or value == -math.huge then
        return nil
    end
    return value
end

function X.stringOrNil(value)
    if X.isSecret(value) or type(value) ~= "string" or value == "" then
        return nil
    end
    return value
end

function X.pcallValue(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, value = pcall(fn, ...)
    if ok then
        return value
    end
    return nil
end

function X.call(object, method, ...)
    if type(object) ~= "table" or type(object[method]) ~= "function" then
        return nil
    end
    return X.pcallValue(object[method], object, ...)
end

function X.try(object, method, ...)
    if type(object) ~= "table" or type(object[method]) ~= "function" then
        return false
    end
    return pcall(object[method], object, ...)
end

function X.say(text)
    if type(ns.say) == "function" then
        ns.say(text)
    elseif type(print) == "function" then
        print(text)
    end
end

function X.remember(err)
    if X.isSecret(err) then
        X.lastError = "?"
        return
    end
    local ok, text = pcall(tostring, err)
    X.lastError = ok and text or "?"
    if type(ns.errorLog) == "table" and type(ns.errorLog.module) == "function" then
        pcall(ns.errorLog.module, "Passages", X.lastError)
    end
end

function X.safe(fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            X.remember(err)
        end
    end
end

function X.db()
    if type(ns.getDB) == "function" then
        local db = X.pcallValue(ns.getDB)
        if type(db) == "table" then
            return db
        end
    end
    return X.EMPTY
end

function X.frameShown(frame)
    if type(frame) ~= "table" or type(frame.IsShown) ~= "function" then
        return false
    end
    local shown = X.pcallValue(frame.IsShown, frame)
    return not X.isSecret(shown) and shown == true
end

function X.vectorXY(vector)
    if type(vector) ~= "table" or X.isSecretTable(vector) then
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
    x, y = X.numberOrNil(x), X.numberOrNil(y)
    if not x or not y then
        return nil
    end
    return x, y
end

function X.vector(x, y)
    if type(CreateVector2D) ~= "function" then
        return nil
    end
    return X.pcallValue(CreateVector2D, x, y)
end

function X.inside(x, y)
    return x ~= nil and y ~= nil and x >= 0 and x <= 1 and y >= 0 and y <= 1
end

function X.worldPos(mapID, x, y)
    if not mapID or type(C_Map) ~= "table" or type(C_Map.GetWorldPosFromMapPos) ~= "function" then
        return nil
    end
    local vector = X.vector(x, y)
    if not vector then
        return nil
    end
    local ok, instanceID, world = pcall(C_Map.GetWorldPosFromMapPos, mapID, vector)
    if not ok then
        return nil
    end
    instanceID = X.numberOrNil(instanceID)
    local wx, wy = X.vectorXY(world)
    if not instanceID or not wx then
        return nil
    end
    return instanceID, wx, wy
end

function X.mapPos(instanceID, x, y, mapID)
    if type(C_Map) ~= "table" or type(C_Map.GetMapPosFromWorldPos) ~= "function" then
        return nil
    end
    instanceID, x, y = X.numberOrNil(instanceID), X.numberOrNil(x), X.numberOrNil(y)
    if not instanceID or not x or not y then
        return nil
    end
    local vector = X.vector(x, y)
    if not vector then
        return nil
    end
    local ok, uiMapID, position
    if mapID then
        ok, uiMapID, position = pcall(C_Map.GetMapPosFromWorldPos, instanceID, vector, mapID)
    else
        ok, uiMapID, position = pcall(C_Map.GetMapPosFromWorldPos, instanceID, vector)
    end
    if not ok then
        return nil
    end
    local mx, my = X.vectorXY(position)
    return X.numberOrNil(uiMapID) or mapID, mx, my
end

function X.bestMap(instanceID, x, y)
    local uiMapID = X.mapPos(instanceID, x, y, nil)
    return uiMapID
end

function X.mapInstance(mapID)
    if not mapID then
        return nil
    end
    local cached = X.instanceCache[mapID]
    if cached == nil then
        cached = X.worldPos(mapID, 0.5, 0.5) or false
        X.instanceCache[mapID] = cached
    end
    return cached or nil
end

function X.mapInfo(mapID)
    if not mapID then
        return nil
    end
    local cached = X.infoCache[mapID]
    if cached == nil then
        cached = false
        if type(C_Map) == "table" and type(C_Map.GetMapInfo) == "function" then
            local info = X.pcallValue(C_Map.GetMapInfo, mapID)
            if type(info) == "table" and not X.isSecretTable(info) then
                cached = { name = X.stringOrNil(info.name), mapType = X.numberOrNil(info.mapType),
                    parent = X.numberOrNil(info.parentMapID) }
            end
        end
        X.infoCache[mapID] = cached
    end
    return cached or nil
end

function X.mapType(mapID)
    local info = X.mapInfo(mapID)
    return info and info.mapType or nil
end

function X.zoneOf(mapID)
    local current = mapID
    for _ = 1, X.DEPTH do
        local info = X.mapInfo(current)
        if not info or not info.mapType or info.mapType <= X.ZONE_TYPE or not info.parent
            or info.parent == 0 then
            return current
        end
        current = info.parent
    end
    return current
end

function X.within(mapID, outer)
    if not mapID or not outer then
        return false
    end
    local current = mapID
    for _ = 1, X.DEPTH do
        if current == outer then
            return true
        end
        local info = X.mapInfo(current)
        if not info or not info.mapType or info.mapType < X.ZONE_TYPE or not info.parent
            or info.parent == 0 then
            return false
        end
        current = info.parent
    end
    return false
end

function X.data()
    local data = ns.mapPassages
    if type(data) ~= "table" or X.isSecretTable(data) then
        return nil
    end
    return data
end

function X.count()
    local data = X.data()
    return data and #data or 0
end

function X.dataText()
    if not X.data() then
        return L.PASS_NO_DATA
    end
    local build = ns.mapPassagesBuild
    if X.isSecret(build) or build == nil then
        return "?"
    end
    return tostring(build)
end

function X.valid(entry)
    if type(entry) ~= "table" or X.isSecretTable(entry) then
        return false
    end
    return X.numberOrNil(entry.i) and X.numberOrNil(entry.x) and X.numberOrNil(entry.y)
        and X.numberOrNil(entry.dir) and true or false
end

function X.key(entry)
    local i = X.numberOrNil(entry.i) or 0
    local a = X.numberOrNil(entry.a) or 0
    local b = X.numberOrNil(entry.b) or 0
    local x = math.floor((X.numberOrNil(entry.x) or 0) + 0.5)
    local y = math.floor((X.numberOrNil(entry.y) or 0) + 0.5)
    return string.format("%d/%d/%d/%d/%d", i, a, b, x, y)
end

function X.offsets(entry, distance)
    return math.cos(entry.dir) * distance, math.sin(entry.dir) * distance
end

function X.sidesAt(entry, distance)
    local dNorth, dWest = X.offsets(entry, distance)
    local rawA = X.bestMap(entry.i, entry.x - dNorth, entry.y - dWest)
    local rawB = X.bestMap(entry.i, entry.x + dNorth, entry.y + dWest)
    return rawA, rawB
end

function X.continentOf(mapID)
    if not mapID then
        return nil
    end
    local instanceID = X.mapInstance(mapID)
    if instanceID and X.continentCache[instanceID] then
        return X.continentCache[instanceID]
    end
    local cached = X.continentByMap[mapID]
    if cached ~= nil then
        return cached or nil
    end
    local result
    local current = mapID
    for _ = 1, X.DEPTH do
        local info = X.mapInfo(current)
        if not info then
            break
        end
        result = current
        if (info.mapType and info.mapType <= X.CONTINENT_TYPE) or not info.parent or info.parent == 0 then
            break
        end
        current = info.parent
    end
    if result and instanceID and X.mapType(result) == X.CONTINENT_TYPE then
        X.continentCache[instanceID] = result
    end
    X.continentByMap[mapID] = result or false
    return result
end

function X.sideZone(raw, continent)
    if not raw or raw == continent then
        return nil
    end
    local zone = X.zoneOf(raw)
    if not zone or zone == continent then
        return nil
    end
    local mapType = X.mapType(zone)
    if mapType and mapType < X.ZONE_TYPE then
        return nil
    end
    return zone
end

function X.zoneAt(continent, instanceID, x, y)
    if not continent or type(C_Map) ~= "table" or type(C_Map.GetMapInfoAtPosition) ~= "function" then
        return nil
    end
    local _, cx, cy = X.mapPos(instanceID, x, y, continent)
    if not X.inside(cx, cy) then
        return nil
    end
    local info = X.pcallValue(C_Map.GetMapInfoAtPosition, continent, cx, cy)
    if type(info) ~= "table" or X.isSecretTable(info) then
        return nil
    end
    return X.sideZone(X.numberOrNil(info.mapID), continent)
end

function X.byContinent(entry, continent)
    if not continent then
        return nil
    end
    for index = 1, #X.OFFSETS do
        local dNorth, dWest = X.offsets(entry, X.OFFSETS[index])
        local zoneA = X.zoneAt(continent, entry.i, entry.x - dNorth, entry.y - dWest)
        local zoneB = X.zoneAt(continent, entry.i, entry.x + dNorth, entry.y + dWest)
        if zoneA and zoneB and zoneA ~= zoneB then
            return zoneA, zoneB
        end
    end
    return nil
end

function X.byBestMap(entry)
    local firstA, firstB
    for index = 1, #X.OFFSETS do
        local rawA, rawB = X.sidesAt(entry, X.OFFSETS[index])
        if index == 1 then
            firstA, firstB = rawA, rawB
        end
        local zoneA, zoneB = X.sideZone(rawA), X.sideZone(rawB)
        if zoneA and zoneB and zoneA ~= zoneB then
            return zoneA, zoneB, rawA, rawB
        end
    end
    return nil, nil, firstA, firstB
end

function X.staticAreaName(names, areaID)
    if type(names) == "table" and not X.isSecretTable(names) then
        return X.stringOrNil(names[areaID])
    end
    return nil
end

function X.apiAreaName(areaID)
    if type(areaID) ~= "number" then
        return nil
    end
    if type(C_Map) == "table" and type(C_Map.GetAreaInfo) == "function" then
        return X.stringOrNil(X.pcallValue(C_Map.GetAreaInfo, areaID))
    end
    return nil
end

function X.areaName(areaID)
    if type(areaID) ~= "number" then
        return nil
    end
    local entry = { name = X.staticAreaName(ns.mapAreaNames, areaID),
        en = X.staticAreaName(ns.mapAreaNamesEn, areaID) }
    if type(ns.dataName) ~= "function" then
        return X.apiAreaName(areaID) or entry.name
    end
    return X.stringOrNil(X.pcallValue(ns.dataName, entry, function() return X.apiAreaName(areaID) end))
end

function X.areaMatches(name, areaID)
    if not name or type(areaID) ~= "number" then
        return false
    end
    return name == X.apiAreaName(areaID) or name == X.staticAreaName(ns.mapAreaNames, areaID)
        or name == X.staticAreaName(ns.mapAreaNamesEn, areaID)
end

function X.clientMatches()
    if type(ns.clientLanguage) ~= "function" then
        return true
    end
    return X.pcallValue(ns.clientLanguage) == ns.activeLanguage
end

function X.sideName(zone, areaID)
    local info = X.mapInfo(zone)
    local apiName = info and info.name
    if X.clientMatches() then
        return apiName or X.areaName(areaID) or "?"
    end
    return X.areaName(areaID) or apiName or "?"
end

function X.resolve(entry, continent)
    local cached = X.sides[entry]
    if cached and (cached.method == "b" or cached.continent == continent) then
        return cached
    end
    local a, b = X.numberOrNil(entry.a), X.numberOrNil(entry.b)
    local method, rawA, rawB = "b", nil, nil
    local zoneA, zoneB = X.byContinent(entry, continent)
    if not zoneA then
        zoneA, zoneB, rawA, rawB = X.byBestMap(entry)
        method = zoneA and "c" or "d"
    end
    cached = { key = X.key(entry), method = method, continent = continent, zoneA = zoneA, zoneB = zoneB,
        rawA = rawA, rawB = rawB, oldDone = method ~= "b", a = a, b = b,
        nameA = X.sideName(zoneA, a), nameB = X.sideName(zoneB, b) }
    X.sides[entry] = cached
    return cached
end

function X.oldSides(sides, entry)
    if not sides.oldDone then
        sides.rawA, sides.rawB = X.sidesAt(entry, X.OFFSETS[1])
        sides.oldDone = true
    end
    return sides.rawA, sides.rawB
end

function X.nameSide(mapID, sides)
    local info = X.mapInfo(mapID)
    local name = info and info.name
    if name then
        if X.areaMatches(name, sides.a) then
            return "A"
        elseif X.areaMatches(name, sides.b) then
            return "B"
        end
    end
    return "A"
end

function X.sideOn(mapID, mapType, sides)
    if sides.method == "d" then
        if mapType == nil or mapType == X.ZONE_TYPE then
            return X.nameSide(mapID, sides)
        end
        return nil
    end
    local onA, onB = X.within(mapID, sides.zoneA), X.within(mapID, sides.zoneB)
    if onA and not onB then
        return "A"
    elseif onB and not onA then
        return "B"
    end
    return nil
end

function X.hiddenTable()
    local db = X.db()
    local hidden = db.passageHidden
    if type(hidden) ~= "table" then
        if db == X.EMPTY then
            return X.EMPTY
        end
        hidden = {}
        db.passageHidden = hidden
    end
    return hidden
end

function X.isHidden(key)
    return X.hiddenTable()[key] == true
end

function X.angle(value)
    local angle = value % X.TWO_PI
    if angle < 0 then
        angle = angle + X.TWO_PI
    end
    return angle
end

function X.mapEntries(mapID)
    local data = X.data()
    local cached = X.cache[mapID]
    if cached and cached.data == data then
        return cached
    end
    local result = { data = data, list = {}, skipped = {}, onInstance = 0, rejected = 0 }
    local mapType = X.mapType(mapID)
    result.mapType = mapType
    local instanceID = X.mapInstance(mapID)
    result.instanceID = instanceID
    result.showable = mapType == nil or X.SHOW_TYPES[mapType] == true
    if instanceID and result.showable then
        result.continent = X.continentOf(mapID)
    end
    if instanceID and data then
        for index = 1, #data do
            local entry = data[index]
            if X.valid(entry) and entry.i == instanceID then
                result.onInstance = result.onInstance + 1
                if result.showable then
                    local _, mx, my = X.mapPos(entry.i, entry.x, entry.y, mapID)
                    if X.inside(mx, my) then
                        local sides = X.resolve(entry, result.continent)
                        local side = X.sideOn(mapID, mapType, sides)
                        if side then
                            local item = { entry = entry, sides = sides, key = sides.key, x = mx, y = my,
                                road = entry.road == true }
                            if side == "A" then
                                item.rotation = X.angle(entry.dir)
                                item.target = sides.zoneB
                                item.name = sides.nameB
                            else
                                item.rotation = X.angle(entry.dir + math.pi)
                                item.target = sides.zoneA
                                item.name = sides.nameA
                            end
                            result.list[#result.list + 1] = item
                        else
                            result.rejected = result.rejected + 1
                            result.skipped[#result.skipped + 1] = { entry = entry, sides = sides, key = sides.key }
                        end
                    end
                end
            end
        end
    end
    X.cache[mapID] = result
    return result
end

function X.items(mapID)
    local result = X.mapEntries(mapID)
    local out = {}
    local hidden = 0
    for index = 1, #result.list do
        local item = result.list[index]
        if X.isHidden(item.key) then
            hidden = hidden + 1
        else
            out[#out + 1] = item
        end
    end
    return out, result, hidden
end

function X.size()
    local value = X.numberOrNil(X.db().passageSize)
    if not value or value < X.SIZE_MIN or value > X.SIZE_MAX then
        return X.SIZE_DEFAULT
    end
    return value
end

function X.enabled()
    return X.db().passages == true
end

function X.zoomFactor()
    if type(WorldMapFrame) ~= "table" or type(WorldMapFrame.GetCanvasZoomPercent) ~= "function" then
        return 1
    end
    local ok, value = pcall(WorldMapFrame.GetCanvasZoomPercent, WorldMapFrame)
    value = ok and X.numberOrNil(value) or nil
    if not value then
        return 1
    end
    return 1 + X.ZOOM_GROW * math.max(0, math.min(1, value))
end

function X.mapID()
    if type(WorldMapFrame) ~= "table" then
        return nil
    end
    return X.numberOrNil(X.call(WorldMapFrame, "GetMapID"))
end

function X.canvas()
    if type(WorldMapFrame) ~= "table" then
        return nil
    end
    local canvas = X.call(WorldMapFrame, "GetCanvas")
    if type(canvas) ~= "table" then
        local container = WorldMapFrame.ScrollContainer
        if type(container) == "table" then
            canvas = container.Child
        end
    end
    if type(canvas) ~= "table" or type(canvas.GetWidth) ~= "function" then
        return nil
    end
    return canvas
end

function X.viewport(canvas)
    if canvas and type(ns.mapViewport) == "function" then
        local ok, frame = pcall(ns.mapViewport, canvas)
        if ok and type(frame) == "table" then
            return frame
        end
    end
    return nil
end

function X.waypoint()
    local waypoints = ns.waypoints
    if type(waypoints) ~= "table" or type(waypoints.get) ~= "function" then
        return nil
    end
    local point = X.pcallValue(waypoints.get)
    if type(point) ~= "table" or X.isSecretTable(point) then
        return nil
    end
    local i, x, y = X.numberOrNil(point.i), X.numberOrNil(point.x), X.numberOrNil(point.y)
    if not i or not x or not y then
        return nil
    end
    return { i = i, x = x, y = y }
end

function X.waypointKey(point)
    if not point then
        return ""
    end
    return string.format("%.0f:%.1f:%.1f", point.i, point.x, point.y)
end

function X.waypointMap(point, mapID)
    if not point then
        return nil
    end
    local continent = X.continentCache[point.i]
    if not continent and mapID and X.mapInstance(mapID) == point.i then
        continent = X.continentOf(mapID)
    end
    return X.zoneAt(continent, point.i, point.x, point.y) or X.bestMap(point.i, point.x, point.y)
end

function X.isPath(item, wayMap)
    if not wayMap or not item.target then
        return false
    end
    return X.within(wayMap, item.target)
end

function X.atlasExists(name)
    if type(C_Texture) ~= "table" or type(C_Texture.GetAtlasInfo) ~= "function" then
        return false
    end
    return type(X.pcallValue(C_Texture.GetAtlasInfo, name)) == "table"
end

function X.loadFile(texture, path)
    local ok, result = pcall(texture.SetTexture, texture, path)
    if not ok or X.isSecret(result) or result == false then
        return false
    end
    local current = X.pcallValue(texture.GetTexture, texture)
    if X.isSecret(current) or current == nil or current == "" or current == 0 then
        return false
    end
    return true
end

function X.resolveArrow(texture)
    if X.arrowSource then
        return X.arrowSource
    end
    if X.loadFile(texture, X.ARROW_FILE) then
        X.arrowSource = { kind = "file", value = X.ARROW_FILE }
        return X.arrowSource
    end
    for index = 1, #X.ARROW_ATLASES do
        local atlas = X.ARROW_ATLASES[index]
        if X.atlasExists(atlas) then
            X.arrowSource = { kind = "atlas", value = atlas }
            return X.arrowSource
        end
    end
    X.arrowSource = { kind = "color" }
    return X.arrowSource
end

function X.applyArrow(texture)
    local source = X.resolveArrow(texture)
    local color = X.COLOR
    if source.kind == "file" then
        if X.loadFile(texture, source.value) then
            X.try(texture, "SetTexCoord", 0, 1, 0, 1)
            X.try(texture, "SetVertexColor", color[1], color[2], color[3])
            return
        end
    elseif source.kind == "atlas" then
        if X.try(texture, "SetAtlas", source.value) then
            X.try(texture, "SetVertexColor", color[1], color[2], color[3])
            return
        end
    end
    X.try(texture, "SetColorTexture", color[1], color[2], color[3], 1)
end

function X.probeSource()
    if X.arrowSource or type(CreateFrame) ~= "function" then
        return
    end
    if not X.probe then
        local ok, frame = pcall(CreateFrame, "Frame", nil, UIParent)
        if not ok or type(frame) ~= "table" then
            return
        end
        X.try(frame, "Hide")
        local texture = X.call(frame, "CreateTexture", nil, "ARTWORK")
        if type(texture) ~= "table" then
            return
        end
        frame.texture = texture
        X.probe = frame
    end
    pcall(X.resolveArrow, X.probe.texture)
end

function X.sourceText()
    local source = X.arrowSource
    if type(source) ~= "table" then
        return L.PASS_NONE
    end
    if source.kind == "file" then
        return string.format(L.PASS_DBG_FILE, source.value)
    elseif source.kind == "atlas" then
        return string.format(L.PASS_DBG_ATLAS, source.value)
    end
    return L.PASS_DBG_COLOR
end

function X.title(item)
    return string.format(L.PASS_TO, item.name or "?")
end

function X.hint(left, right)
    local tip = ns.tip()
    if type(tip) ~= "table" then
        return
    end
    local gold = X.TIP_GOLD
    if type(tip.AddDoubleLine) == "function"
        and pcall(tip.AddDoubleLine, tip, left, right, gold[1], gold[2], gold[3], 1, 1, 1) then
        return
    end
    tip:AddLine(left .. ": " .. right, gold[1], gold[2], gold[3])
end

function X.pinEnter(pin)
    local tip = ns.tip()
    local item = pin.item
    if type(tip) ~= "table" or not item then
        return
    end
    ns.mapTooltipOwner(pin)
    tip:AddLine(X.title(item), 1, 1, 1)
    local kind = L.PASS_KIND
    if item.road then
        kind = kind .. ", " .. L.PASS_ROAD
    end
    tip:AddLine(kind, X.TIP_GRAY[1], X.TIP_GRAY[2], X.TIP_GRAY[3])
    tip:AddLine(" ")
    X.hint(L.PASS_TIP_LEFT, L.PASS_TIP_SWITCH)
    if type(ns.waypoints) == "table" and type(ns.waypoints.set) == "function" then
        X.hint(L.PASS_TIP_SHIFT, L.PASS_TIP_SET)
    end
    if type(ns.waypoints) == "table" and type(ns.waypoints.ownPinMiddle) == "function" then
        X.hint(L.TIP_MIDDLE, L.TIP_MIDDLE_SET)
    end
    X.hint(L.PASS_TIP_RIGHT, L.PASS_TIP_HIDE)
    tip:Show()
end

function X.hideTooltip()
    local tip = ns.tip()
    if type(tip) == "table" then
        pcall(tip.Hide, tip)
    end
end

function X.hide(key)
    local hidden = X.hiddenTable()
    if hidden == X.EMPTY then
        return false
    end
    hidden[key] = true
    X.hiddenVersion = X.hiddenVersion + 1
    return true
end

function X.shiftDown()
    if type(IsShiftKeyDown) ~= "function" then
        return false
    end
    local ok, value = pcall(IsShiftKeyDown)
    return ok and value and true or false
end

function X.switchMap(item)
    local target = X.numberOrNil(item.target)
    if not target then
        X.say(L.PASS_NO_TARGET)
        return
    end
    if type(ns.gamepadSafe) == "function" and ns.gamepadSafe() then
        X.hideTooltip()
        X.say(L.GAMEPAD_SWITCH_HINT)
        return
    end
    if type(WorldMapFrame) ~= "table" or type(WorldMapFrame.SetMapID) ~= "function" then
        return
    end
    X.hideTooltip()
    pcall(WorldMapFrame.SetMapID, WorldMapFrame, target)
end

function X.ctrlDown()
    if type(IsControlKeyDown) ~= "function" then
        return false
    end
    local ok, value = pcall(IsControlKeyDown)
    return ok and value and true or false
end

function X.click(pin, button)
    local item = pin.item
    if not item then
        return
    end
    if button == "LeftButton" and X.ctrlDown() then
        local waypoints = ns.waypoints
        if type(waypoints) ~= "table" or type(waypoints.ownPinClick) ~= "function" then
            return
        end
        local entry = item.entry
        waypoints.ownPinClick({ i = entry.i, x = entry.x, y = entry.y, title = X.title(item), mapID = pin.mapID },
            "passage", "ctrl")
        X.rebuildSafe()
    elseif button == "LeftButton" and not X.shiftDown() then
        X.switchMap(item)
    elseif button == "LeftButton" then
        local waypoints = ns.waypoints
        if type(waypoints) ~= "table" or type(waypoints.set) ~= "function" then
            return
        end
        local entry = item.entry
        waypoints.set({ i = entry.i, x = entry.x, y = entry.y, title = X.title(item), mapID = pin.mapID })
        X.rebuildSafe()
    elseif button == "MiddleButton" then
        local waypoints = ns.waypoints
        if type(waypoints) ~= "table" or type(waypoints.ownPinMiddle) ~= "function" then
            return
        end
        local entry = item.entry
        waypoints.ownPinMiddle({ i = entry.i, x = entry.x, y = entry.y, title = X.title(item), mapID = pin.mapID },
            "passage")
        X.rebuildSafe()
    elseif button == "RightButton" then
        if not X.hide(item.key) then
            return
        end
        X.hideTooltip()
        pin.item = nil
        pin.mapActive = false
        X.try(pin, "Hide")
        X.say(L.PASS_HIDDEN)
        X.sig = {}
        X.rebuildSafe()
    end
end

function X.createPin(viewport)
    local pin = CreateFrame("Frame", nil, viewport)
    pin.texture = pin:CreateTexture(nil, "ARTWORK")
    pin.texture:SetAllPoints(pin)
    pin:EnableMouse(true)
    pin.ownClicks = true
    ns.hoverRegister(pin, X.safe(X.pinEnter), X.safe(X.hideTooltip))
    pin:SetScript("OnMouseUp", X.safe(X.click))
    pin:Hide()
    X.applyArrow(pin.texture)
    return pin
end

function X.acquire(index, viewport)
    local pin = X.pins[index]
    if not pin then
        local ok, created = pcall(X.createPin, viewport)
        if not ok or type(created) ~= "table" then
            if not ok then
                X.remember(created)
            end
            return nil
        end
        pin = created
        X.pins[index] = pin
    elseif X.call(pin, "GetParent") ~= viewport then
        X.try(pin, "SetParent", viewport)
    end
    return pin
end

function X.hideFrom(first)
    for index = first, #X.pins do
        local pin = X.pins[index]
        pin.mapActive = false
        pin.item = nil
        X.try(pin, "Hide")
    end
end

function X.hideAll()
    X.hideFrom(1)
    X.used = 0
    X.sig = {}
    X.info.drawn = 0
end

function X.placeFresh(pin)
    if type(ns.mapPlacePin) == "function" then
        ns.mapPlacePin(pin, true)
    else
        pin:Hide()
    end
end

function X.layoutPin(pin, factor)
    local size = X.size() * factor
    if pin.path then
        size = size * X.HIGHLIGHT
    end
    pin:SetSize(size, size)
    local item = pin.item
    local alpha = 1
    if item and not item.road and not pin.path then
        alpha = X.ALPHA_PATH
    end
    X.try(pin.texture, "SetAlpha", alpha)
    X.try(pin.texture, "SetRotation", item and item.rotation or 0)
    pin.layoutFactor = factor
end

function X.signature(mapID, viewport, wayKey)
    return { mapID, viewport, X.data(), X.enabled(), X.size(), X.hiddenVersion, wayKey }
end

function X.sameSig(a, b)
    for index = 1, 7 do
        if a[index] ~= b[index] then
            return false
        end
    end
    return true
end

function X.rebuild()
    if not X.enabled() or not X.data() or not X.frameShown(WorldMapFrame) then
        X.hideAll()
        return
    end
    local mapID = X.mapID()
    local viewport = X.viewport(X.canvas())
    if not mapID or not viewport then
        X.hideAll()
        return
    end
    local way = X.waypoint()
    local wayKey = X.waypointKey(way)
    local sig = X.signature(mapID, viewport, wayKey)
    if X.sameSig(sig, X.sig) then
        return
    end
    X.sig = sig
    local items, result, hidden = X.items(mapID)
    local wayMap = X.waypointMap(way, mapID)
    local factor = X.zoomFactor()
    local used = 0
    for index = 1, #items do
        local item = items[index]
        local pin = X.acquire(used + 1, viewport)
        if pin then
            used = used + 1
            pin.item = item
            pin.mapID = mapID
            pin.path = X.isPath(item, wayMap)
            pin.mapX, pin.mapY, pin.mapActive = item.x, item.y, true
            if type(ns.mapLayerPin) == "function" then
                pcall(ns.mapLayerPin, pin, viewport, X.LEVEL)
            end
            X.layoutPin(pin, factor)
            X.placeFresh(pin)
        end
    end
    X.hideFrom(used + 1)
    X.used = used
    X.info = { drawn = used, hidden = hidden, total = result.onInstance, mapID = mapID }
end

function X.rebuildSafe()
    if (type(ns.mapQuiet) == "function" and ns.mapQuiet("pins"))
        or (type(ns.overlaysSuppressed) == "function" and ns.overlaysSuppressed() == true) then
        pcall(X.hideAll)
        X.sig = {}
        return
    end
    local ok, err = pcall(X.rebuild)
    if not ok then
        X.remember(err)
        X.sig = {}
    end
end

function X.reposition()
    if type(ns.mapPlacePin) ~= "function" then
        return
    end
    local factor = X.zoomFactor()
    for index = 1, X.used do
        local pin = X.pins[index]
        if pin.mapActive then
            if pin.layoutFactor ~= factor then
                X.layoutPin(pin, factor)
            end
            ns.mapPlacePin(pin)
        end
    end
end

function X.relayer()
    if type(ns.mapLayerPin) ~= "function" then
        return
    end
    local viewport = X.viewport(X.canvas())
    if not viewport then
        return
    end
    for index = 1, X.used do
        local pin = X.pins[index]
        if pin.mapActive then
            pcall(ns.mapLayerPin, pin, viewport, X.LEVEL)
        end
    end
end

function X.invalidate()
    X.cache = {}
    X.sides = {}
    X.instanceCache = {}
    X.continentCache = {}
    X.continentByMap = {}
    X.infoCache = {}
    X.arrowSource = nil
    X.sig = {}
end

function X.settingsChanged()
    X.sig = {}
    X.rebuildSafe()
end

function X.register()
    if X.registered or type(ns.mapDriverRegister) ~= "function" then
        return
    end
    ns.mapDriverRegister({ name = "passages", rebuild = X.rebuildSafe, reposition = X.reposition,
        hide = X.hideAll, relayer = X.relayer })
    X.registered = true
end

function X.stateWord(value)
    return value and L.STATE_ON or L.STATE_OFF
end

function X.hiddenCount()
    local count = 0
    for _, value in pairs(X.hiddenTable()) do
        if value == true then
            count = count + 1
        end
    end
    return count
end

function X.stateText()
    return string.format(L.PASS_STATE, X.stateWord(X.enabled()), X.size(), X.hiddenCount(), X.dataText())
end

function X.notify(variable)
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, variable)
    end
end

function X.setEnabled(value)
    local db = X.db()
    if db == X.EMPTY then
        return
    end
    db.passages = value and true or false
    X.say(string.format(L.PASS_CMD_SET, X.stateWord(db.passages)))
    X.notify("BMAPS_PASSAGES")
    X.settingsChanged()
end

function X.reset(quiet)
    local db = X.db()
    if db == X.EMPTY then
        return 0
    end
    local count = X.hiddenCount()
    db.passageHidden = {}
    X.hiddenVersion = X.hiddenVersion + 1
    if not quiet then
        X.say(string.format(L.PASS_RESET, count))
    end
    X.settingsChanged()
    return count
end

function X.playerWorld()
    if type(C_Map) ~= "table" or type(C_Map.GetBestMapForUnit) ~= "function"
        or type(C_Map.GetPlayerMapPosition) ~= "function" then
        return nil
    end
    local mapID = X.numberOrNil(X.pcallValue(C_Map.GetBestMapForUnit, "player"))
    if not mapID then
        return nil
    end
    local px, py = X.vectorXY(X.pcallValue(C_Map.GetPlayerMapPosition, mapID, "player"))
    if not px then
        return nil
    end
    return X.worldPos(mapID, px, py)
end

function X.degrees(radians)
    return math.floor(math.deg(X.angle(radians)) + 0.5) % 360
end

function X.debugNearest()
    local instanceID, px, py = X.playerWorld()
    if not instanceID then
        X.say(L.PASS_DBG_NOPLAYER)
        return
    end
    local data = X.data() or X.EMPTY
    local best, bestDistance
    for index = 1, #data do
        local entry = data[index]
        if X.valid(entry) and entry.i == instanceID then
            local dx, dy = entry.x - px, entry.y - py
            local distance = math.sqrt(dx * dx + dy * dy)
            if not bestDistance or distance < bestDistance then
                best, bestDistance = entry, distance
            end
        end
    end
    if not best then
        X.say(L.PASS_DBG_NONEAR)
        return
    end
    local continent = X.continentCache[instanceID]
    local mapID = X.mapID()
    if not continent and mapID and X.mapInstance(mapID) == instanceID then
        continent = X.continentOf(mapID)
    end
    local sides = X.resolve(best, continent)
    X.say(string.format(L.PASS_DBG_NEAREST, sides.nameA, sides.nameB, bestDistance, X.degrees(best.dir),
        sides.key, X.isHidden(sides.key) and L.PASS_DBG_ISHIDDEN or ""))
end

function X.debug()
    X.say(string.format(L.PASS_DBG_DATA, X.dataText(), X.count(), X.stateWord(X.enabled())))
    local mapID = X.mapID()
    if not mapID and type(C_Map) == "table" and type(C_Map.GetBestMapForUnit) == "function" then
        mapID = X.numberOrNil(X.pcallValue(C_Map.GetBestMapForUnit, "player"))
    end
    if mapID then
        local items, result, hidden = X.items(mapID)
        X.say(string.format(L.PASS_DBG_MAP, tostring(mapID), tostring(result.mapType or "-"),
            tostring(result.instanceID or "-"), result.onInstance, #items, hidden,
            result.showable and "" or L.PASS_DBG_NOTZONE))
        X.say(string.format(L.PASS_DBG_CONTINENT, tostring(result.continent or "-")))
        local wayMap = X.waypointMap(X.waypoint(), mapID)
        for index = 1, #result.list do
            local item = result.list[index]
            local sides = item.sides
            local rawA, rawB = X.oldSides(sides, item.entry)
            local head = string.format(L.PASS_DBG_ARROW, item.name or "?", tostring(sides.zoneA or "-"),
                tostring(sides.zoneB or "-"), sides.method, tostring(rawA or "-"), tostring(rawB or "-"),
                X.degrees(item.rotation), item.key)
            if X.isHidden(item.key) then
                X.say(head .. string.format(L.PASS_DBG_NOTDRAWN, L.PASS_WHY_HIDDEN))
            else
                X.say(head .. L.PASS_DBG_DRAWN .. (X.isPath(item, wayMap) and L.PASS_DBG_PATH or ""))
            end
        end
        for index = 1, #result.skipped do
            local skip = result.skipped[index]
            local sides = skip.sides
            local rawA, rawB = X.oldSides(sides, skip.entry)
            X.say(string.format(L.PASS_DBG_SKIP, skip.key, tostring(sides.zoneA or "-"),
                tostring(sides.zoneB or "-"), sides.method, tostring(rawA or "-"), tostring(rawB or "-"))
                .. string.format(L.PASS_DBG_NOTDRAWN, L.PASS_WHY_NOSIDE))
        end
        X.say(string.format(L.PASS_DBG_REJECTED, result.rejected))
    else
        X.say(L.PASS_DBG_NOMAP)
    end
    X.debugNearest()
    X.probeSource()
    X.say(string.format(L.PASS_DBG_SOURCE, X.sourceText()))
    X.say(string.format(L.PASS_DBG_ERROR, X.lastError or L.PASS_NONE))
end

function X.command(args)
    if type(args) ~= "table" then
        args = {}
    end
    local first = type(args[1]) == "string" and string.lower(args[1]) or nil
    if not first then
        X.say(X.stateText())
        return
    end
    if first == "on" or first == "an" then
        X.setEnabled(true)
    elseif first == "off" or first == "aus" then
        X.setEnabled(false)
    elseif first == "reset" then
        X.reset()
    elseif first == "debug" then
        X.debug()
    else
        X.say(L.PASS_CMD_INVALID)
    end
end

function X.onEvent(event, ...)
    if X.isSecret(event) or type(event) ~= "string" then
        return
    end
    X.register()
end

pcall(X.register)

if type(ns.onLanguageChanged) == "function" then
    ns.onLanguageChanged(function()
        X.sides = {}
        X.cache = {}
    end)
end

pcall(function()
    local events = CreateFrame("Frame")
    events:SetScript("OnEvent", function(_, event, ...)
        local ok, err = pcall(X.onEvent, event, ...)
        if not ok then
            X.remember(err)
        end
    end)
    for _, name in ipairs({ "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD" }) do
        pcall(events.RegisterEvent, events, name)
    end
    X.eventFrame = events
end)
