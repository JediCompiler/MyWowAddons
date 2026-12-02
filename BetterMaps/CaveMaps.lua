local ADDON, ns = ...
local L = ns.L

local C = {}
ns.caveMaps = C

C.MODES = { off = true, inside = true, always = true }
C.ALIASES = { aus = "off", innen = "inside", drinnen = "inside", immer = "always" }
C.ORDER = { "off", "inside", "always" }
C.DEFAULT = "inside"
C.MARGIN = 10
C.NAME_RANGE = 60
C.CHECK_INTERVAL = 2
C.ENTER_DELAY = 0.2
C.REBUILD_GAP = 0.05
C.PAUSE = 2
C.MAX_ENTRIES = 60
C.MAX_TILES = 600
C.FILL = 0.6
C.MIN_SPAN = 0.0001
C.PIN_OFFSET = 3
C.FALLBACK_LEVEL = 7
C.TERRAIN_OFFSET = 2
C.SUBLEVELS = 8
C.LAYER = "ARTWORK"
C.LABEL_LAYER = "OVERLAY"
C.FONT = "GameFontNormal"
C.LABEL_GAP = 2
C.DISTRICT_LAYER = "OVERLAY"
C.DISTRICT_FONT = "GameFontNormal"
C.DISTRICT_SIZE = 13
C.DISTRICT_MIN = 6
C.DISTRICT_MAX = 40
C.DISTRICT_FLAGS = "OUTLINE"
C.DISTRICT_COLOR = { 1, 0.82, 0 }
C.DISTRICT_LEVEL = 1
C.FILTER = "TRILINEAR"
C.EXPLORATION = "MapExplorationPinTemplate"
C.MAP_TYPES = { [3] = true, [5] = true }
C.SCALE_EPSILON = 0.0001
C.EMPTY = {}
C.SIG_SIZE = 12
C.CITY_INTERIOR = { [1458] = { 1497 }, [1455] = { 1537 } }
C.FLOORS = { all = true, top = true }
C.FLOOR_ALIASES = { alle = "all", oben = "top", oberes = "top" }
C.FLOOR_ORDER = { "all", "top" }
C.FLOOR_DEFAULT = "all"
C.FLOOR_DIM = 0.55
C.FLOOR_OVERLAP = 1
C.EVENTS = { "ZONE_CHANGED", "ZONE_CHANGED_INDOORS", "MINIMAP_ZONE_CHANGED", "PLAYER_ENTERING_WORLD" }
C.SETUP_EVENTS = { ADDON_LOADED = true, PLAYER_LOGIN = true }

C.frame = nil
C.canvasRef = nil
C.driver = nil
C.eventFrame = nil
C.showHooked = false
C.overlayHooked = false
C.hidden = false
C.lastError = nil
C.geoCache = {}
C.hulls = {}
C.floorCache = {}
C.byInstance = nil
C.indexEmbeds = nil
C.indexCount = 0
C.areaNames = {}
C.textures = {}
C.labels = {}
C.districts = {}
C.districtFrame = nil
C.districtScale = nil
C.districtSize = nil
C.current = nil
C.currentRule = nil
C.currentDistance = nil
C.zoomDone = nil
C.zoomPending = false
C.lastZoom = nil
C.checkElapsed = 0
C.sinceBuild = C.REBUILD_GAP
C.pause = 0
C.dirty = true
C.sig = {}
C.scratch = {}
C.levelMap = nil
C.levelSource = nil
C.filterFailed = false
C.info = { reason = "closed", entries = 0, tiles = 0, labels = 0, candidates = 0, cityEntries = 0, dimmed = 0, districts = 0 }

function C.isSecret(value)
    if type(ns.isSecret) == "function" then
        return ns.isSecret(value)
    end
    if issecretvalue and issecretvalue(value) then
        return true
    end
    return false
end

function C.isSecretTable(value)
    if type(ns.isSecretTable) == "function" then
        return ns.isSecretTable(value)
    end
    if issecrettable and issecrettable(value) then
        return true
    end
    return false
end

function C.numberOrNil(value)
    if C.isSecret(value) or type(value) ~= "number" then
        return nil
    end
    if value ~= value or value == math.huge or value == -math.huge then
        return nil
    end
    return value
end

function C.stringOrNil(value)
    if C.isSecret(value) or type(value) ~= "string" or value == "" then
        return nil
    end
    return value
end

function C.pcallValue(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, value = pcall(fn, ...)
    if ok then
        return value
    end
    return nil
end

function C.call(object, method, ...)
    if type(object) ~= "table" or type(object[method]) ~= "function" then
        return nil
    end
    return C.pcallValue(object[method], object, ...)
end

function C.say(text)
    if type(ns.say) == "function" then
        ns.say(text)
    elseif type(print) == "function" then
        print(text)
    end
end

function C.errorText(err)
    if C.isSecret(err) then
        return "?"
    end
    local ok, text = pcall(tostring, err)
    if ok and type(text) == "string" then
        return text
    end
    return "?"
end

function C.remember(err)
    C.lastError = C.errorText(err)
    if type(ns.errorLog) == "table" and type(ns.errorLog.module) == "function" then
        pcall(ns.errorLog.module, "CaveMaps", C.lastError)
    end
end

function C.safe(fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            C.remember(err)
        end
    end
end

function C.db()
    if type(ns.getDB) == "function" then
        local db = C.pcallValue(ns.getDB)
        if type(db) == "table" then
            return db
        end
    end
    return C.EMPTY
end

function C.normalize(value)
    if C.isSecret(value) or type(value) ~= "string" then
        return nil
    end
    value = string.lower(value)
    value = C.ALIASES[value] or value
    if C.MODES[value] then
        return value
    end
    return nil
end

function C.mode()
    return C.normalize(C.db().caves) or C.DEFAULT
end

function C.zoomEnabled()
    return C.db().caveZoom ~= false
end

function C.flipped()
    return C.db().caveFlip == true
end

function C.normalizeFloors(value)
    if C.isSecret(value) or type(value) ~= "string" then
        return nil
    end
    value = string.lower(value)
    value = C.FLOOR_ALIASES[value] or value
    if C.FLOORS[value] then
        return value
    end
    return nil
end

function C.floorMode()
    return C.normalizeFloors(C.db().caveFloors) or C.FLOOR_DEFAULT
end

function C.floorText(mode)
    if mode == "top" then
        return L.CAVES_FLOORS_TOP
    end
    return L.CAVES_FLOORS_ALL
end

function C.floorOptions()
    local list = {}
    for index = 1, #C.FLOOR_ORDER do
        local mode = C.FLOOR_ORDER[index]
        list[#list + 1] = { value = mode, text = C.floorText(mode) }
    end
    return list
end

function C.setFloors(value)
    local mode = C.normalizeFloors(value)
    if not mode then
        return false
    end
    local db = C.db()
    if db == C.EMPTY then
        return false
    end
    db.caveFloors = mode
    C.dirty = true
    return true
end

function C.embedAreas()
    local areas = ns.mapEmbedAreas
    if type(areas) ~= "table" or C.isSecretTable(areas) then
        return nil
    end
    return areas
end

function C.embedded(area)
    local areas = C.embedAreas()
    area = C.numberOrNil(area)
    if not areas or not area then
        return false
    end
    local value = areas[area]
    return not C.isSecret(value) and value == true
end

function C.cityAreas(mapID)
    mapID = C.numberOrNil(mapID)
    if not mapID then
        return nil
    end
    local list = C.CITY_INTERIOR[mapID]
    if type(list) ~= "table" then
        return nil
    end
    local out
    for index = 1, #list do
        if not C.embedded(list[index]) then
            out = out or {}
            out[#out + 1] = list[index]
        end
    end
    return out
end

function C.hidesTerrain(mapID)
    return C.cityAreas(mapID) ~= nil
end

function C.inList(list, value)
    if type(list) ~= "table" or value == nil then
        return false
    end
    for index = 1, #list do
        if list[index] == value then
            return true
        end
    end
    return false
end

function C.isCity(entry)
    if type(entry) ~= "table" then
        return false
    end
    local area = C.numberOrNil(entry.area)
    if not area or C.embedded(area) then
        return false
    end
    for _, list in pairs(C.CITY_INTERIOR) do
        if C.inList(list, area) then
            return true
        end
    end
    return false
end

function C.modeText(mode)
    if mode == "off" then
        return L.CAVES_OFF
    elseif mode == "always" then
        return L.CAVES_ALWAYS
    end
    return L.CAVES_INSIDE
end

function C.options()
    local list = {}
    for index = 1, #C.ORDER do
        local mode = C.ORDER[index]
        list[#list + 1] = { value = mode, text = C.modeText(mode) }
    end
    return list
end

function C.setMode(value)
    local mode = C.normalize(value)
    if not mode then
        return false
    end
    local db = C.db()
    if db == C.EMPTY then
        return false
    end
    db.caves = mode
    C.dirty = true
    return true
end

function C.setZoom(value)
    local db = C.db()
    if db == C.EMPTY then
        return false
    end
    db.caveZoom = value and true or false
    return true
end

function C.labelsEnabled()
    return C.db().caveLabels ~= false
end

function C.setLabels(value)
    local db = C.db()
    if db == C.EMPTY then
        return false
    end
    db.caveLabels = value and true or false
    C.dirty = true
    return true
end

function C.setFlip(value)
    local db = C.db()
    if db == C.EMPTY then
        return false
    end
    db.caveFlip = value and true or false
    C.dirty = true
    return true
end

function C.data()
    local data = ns.mapCaves
    if type(data) ~= "table" then
        return nil
    end
    return data
end

function C.validEntry(entry)
    if type(entry) ~= "table" or type(entry.tiles) ~= "table" then
        return false
    end
    return C.numberOrNil(entry.i) and C.numberOrNil(entry.x) and C.numberOrNil(entry.y)
        and C.numberOrNil(entry.rot) and C.numberOrNil(entry.minx) and C.numberOrNil(entry.miny)
        and C.numberOrNil(entry.maxx) and C.numberOrNil(entry.maxy) and true or false
end

function C.index()
    local data = C.data()
    if not data then
        return nil
    end
    local embeds = C.embedAreas()
    if C.byInstance and C.indexSource == data and C.indexEmbeds == embeds then
        return C.byInstance
    end
    local index = {}
    local count = 0
    for position = 1, #data do
        local entry = data[position]
        if C.validEntry(entry) and not C.embedded(entry.area) then
            count = count + 1
            local list = index[entry.i]
            if not list then
                list = {}
                index[entry.i] = list
            end
            list[#list + 1] = entry
        end
    end
    C.byInstance = index
    C.indexSource = data
    C.indexEmbeds = embeds
    C.indexCount = count
    C.hulls = {}
    C.floorCache = {}
    return index
end

function C.entryCount()
    if not C.index() then
        return 0
    end
    return C.indexCount or 0
end

function C.instanceEntries(instanceID)
    local index = C.index()
    if not index or not instanceID then
        return C.EMPTY
    end
    return index[instanceID] or C.EMPTY
end

function C.toWorld(entry, lx, ly)
    local c, s = math.cos(entry.rot), math.sin(entry.rot)
    return entry.x + c * lx - s * ly, entry.y + s * lx + c * ly
end

function C.toLocal(entry, wx, wy)
    local c, s = math.cos(entry.rot), math.sin(entry.rot)
    local dx, dy = wx - entry.x, wy - entry.y
    return c * dx + s * dy, -s * dx + c * dy
end

function C.hull(entry)
    local hull = C.hulls[entry]
    if hull then
        return hull
    end
    local corners = {}
    local points = { { entry.minx, entry.miny }, { entry.maxx, entry.miny },
        { entry.maxx, entry.maxy }, { entry.minx, entry.maxy } }
    for index = 1, #points do
        local wx, wy = C.toWorld(entry, points[index][1], points[index][2])
        corners[index] = { wx, wy }
    end
    local cx, cy = C.toWorld(entry, (entry.minx + entry.maxx) / 2, (entry.miny + entry.maxy) / 2)
    hull = {
        corners = corners,
        area = math.abs((entry.maxx - entry.minx) * (entry.maxy - entry.miny)),
        north = cx,
        west = cy,
    }
    C.hulls[entry] = hull
    return hull
end

function C.outside(entry, lx, ly)
    local dx = math.max(entry.minx - lx, 0, lx - entry.maxx)
    local dy = math.max(entry.miny - ly, 0, ly - entry.maxy)
    return math.sqrt(dx * dx + dy * dy)
end

function C.container()
    if type(WorldMapFrame) ~= "table" then
        return nil
    end
    local container = WorldMapFrame.ScrollContainer
    if type(container) ~= "table" then
        return nil
    end
    return container
end

function C.canvas()
    if type(WorldMapFrame) ~= "table" then
        return nil
    end
    local canvas = C.call(WorldMapFrame, "GetCanvas")
    if type(canvas) ~= "table" then
        local container = C.container()
        if container then
            canvas = container.Child
        end
    end
    if type(canvas) ~= "table" or type(canvas.GetWidth) ~= "function" then
        return nil
    end
    return canvas
end

function C.mapID()
    if type(WorldMapFrame) ~= "table" then
        return nil
    end
    return C.numberOrNil(C.call(WorldMapFrame, "GetMapID"))
end

function C.mapShown()
    if type(WorldMapFrame) ~= "table" then
        return false
    end
    local shown = C.call(WorldMapFrame, "IsShown")
    return not C.isSecret(shown) and shown == true
end

function C.mapType(mapID)
    if not mapID or type(C_Map) ~= "table" or type(C_Map.GetMapInfo) ~= "function" then
        return nil
    end
    local info = C.pcallValue(C_Map.GetMapInfo, mapID)
    if type(info) ~= "table" or C.isSecretTable(info) then
        return nil
    end
    return C.numberOrNil(info.mapType)
end

function C.vectorXY(vector)
    if type(vector) ~= "table" or C.isSecretTable(vector) then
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
    x, y = C.numberOrNil(x), C.numberOrNil(y)
    if not x or not y then
        return nil
    end
    return x, y
end

function C.worldPos(mapID, x, y)
    if type(C_Map) ~= "table" or type(C_Map.GetWorldPosFromMapPos) ~= "function"
        or type(CreateVector2D) ~= "function" then
        return nil
    end
    local ok, instanceID, world = pcall(C_Map.GetWorldPosFromMapPos, mapID, CreateVector2D(x, y))
    if not ok then
        return nil
    end
    instanceID = C.numberOrNil(instanceID)
    local wx, wy = C.vectorXY(world)
    if not instanceID or not wx then
        return nil
    end
    return instanceID, wx, wy
end

function C.buildGeometry(mapID)
    local instanceID, ax, ay = C.worldPos(mapID, 0, 0)
    local otherID, bx, by = C.worldPos(mapID, 1, 1)
    if not instanceID or not otherID or instanceID ~= otherID then
        return { ok = false, instanceID = instanceID }
    end
    local geo = { ok = false, instanceID = instanceID, swap = false,
        north0 = ax, northSpan = bx - ax, west0 = ay, westSpan = by - ay }
    if geo.northSpan < -1 and geo.westSpan < -1 then
        geo.ok = true
    end
    return geo
end

function C.geometry(mapID)
    local terrain = ns.mapTerrain
    if type(terrain) == "table" and type(terrain.geometry) == "function" then
        local geo = C.pcallValue(terrain.geometry, mapID)
        if type(geo) == "table" then
            if geo.composite then
                return { ok = false }
            end
            return geo
        end
    end
    local geo = C.geoCache[mapID]
    if geo == nil then
        local ok, result = pcall(C.buildGeometry, mapID)
        if not ok then
            C.remember(result)
            result = nil
        end
        geo = type(result) == "table" and result or { ok = false }
        C.geoCache[mapID] = geo
    end
    return geo
end

function C.toMap(geo, north, west)
    return (west - geo.west0) / geo.westSpan, (north - geo.north0) / geo.northSpan
end

function C.playerWorld()
    if type(C_Map) ~= "table" or type(C_Map.GetBestMapForUnit) ~= "function"
        or type(C_Map.GetPlayerMapPosition) ~= "function" then
        return nil
    end
    local mapID = C.numberOrNil(C.pcallValue(C_Map.GetBestMapForUnit, "player"))
    if not mapID then
        return nil
    end
    local px, py = C.vectorXY(C.pcallValue(C_Map.GetPlayerMapPosition, mapID, "player"))
    if not px then
        return nil
    end
    local instanceID, a, b = C.worldPos(mapID, px, py)
    if not instanceID then
        return nil
    end
    local geo = C.geometry(mapID)
    if geo.ok and geo.swap then
        a, b = b, a
    end
    return instanceID, a, b
end

function C.zoneText()
    if type(GetMinimapZoneText) ~= "function" then
        return nil
    end
    return C.stringOrNil(C.pcallValue(GetMinimapZoneText))
end

function C.mainZoneText()
    if type(GetZoneText) ~= "function" then
        return nil
    end
    return C.stringOrNil(C.pcallValue(GetZoneText))
end

function C.indoors()
    if type(IsIndoors) ~= "function" then
        return false
    end
    local value = C.pcallValue(IsIndoors)
    return not C.isSecret(value) and value == true
end

function C.inCombat()
    if type(InCombatLockdown) ~= "function" then
        return false
    end
    local value = C.pcallValue(InCombatLockdown)
    return not C.isSecret(value) and value == true
end

function C.apiAreaName(entry)
    local area = C.numberOrNil(entry.area)
    if area and type(C_Map) == "table" and type(C_Map.GetAreaInfo) == "function" then
        return C.stringOrNil(C.pcallValue(C_Map.GetAreaInfo, area))
    end
    return nil
end

function C.areaName(entry)
    local area = C.numberOrNil(entry.area)
    if area then
        local cached = C.areaNames[area]
        if cached then
            return cached
        end
    end
    local name
    if type(ns.dataName) == "function" then
        name = C.stringOrNil(C.pcallValue(ns.dataName, entry, function() return C.apiAreaName(entry) end))
    else
        name = C.apiAreaName(entry) or C.stringOrNil(entry.name)
    end
    if area and name then
        C.areaNames[area] = name
    end
    return name
end

function C.nameMatches(entry, zone)
    if not zone then
        return false
    end
    return zone == C.apiAreaName(entry) or zone == C.stringOrNil(entry.name) or zone == C.stringOrNil(entry.en)
end

function C.cityRule(entry, distance, zone, mainZone, indoors)
    if C.nameMatches(entry, zone) or C.nameMatches(entry, mainZone) then
        return "name"
    end
    if indoors and distance <= C.MARGIN then
        return "position"
    end
    return nil
end

function C.findHit(instanceID, north, west, zone, indoors, mainZone)
    local best, bestArea, bestRule, bestDistance
    local city, cityArea, cityRule, cityDistance
    local list = C.instanceEntries(instanceID)
    for index = 1, #list do
        local entry = list[index]
        local lx, ly = C.toLocal(entry, north, west)
        local distance = C.outside(entry, lx, ly)
        if C.isCity(entry) then
            local rule = C.cityRule(entry, distance, zone, mainZone, indoors)
            if rule then
                local area = C.hull(entry).area
                if not city or distance < cityDistance or (distance == cityDistance and area < cityArea) then
                    city, cityArea, cityRule, cityDistance = entry, area, rule, distance
                end
            end
        else
            local rule
            if zone and distance <= C.NAME_RANGE and C.nameMatches(entry, zone) then
                rule = "name"
            elseif indoors and distance <= C.MARGIN then
                rule = "position"
            end
            if rule then
                local area = C.hull(entry).area
                if not best or area < bestArea then
                    best, bestArea, bestRule, bestDistance = entry, area, rule, distance
                end
            end
        end
    end
    if best then
        return best, bestRule, bestDistance
    end
    return city, cityRule, cityDistance
end

function C.setCurrent(entry, rule, distance)
    local previous = C.current
    C.current, C.currentRule, C.currentDistance = entry, rule, distance
    if entry == previous then
        return
    end
    C.dirty = true
    if not entry then
        C.zoomDone = nil
        C.zoomPending = false
        return
    end
    if C.zoomDone ~= entry then
        C.zoomDone = nil
    end
    if previous == nil and C.mapShown() then
        C.zoomPending = true
    end
end

function C.detect()
    local entry, rule, distance
    if C.data() then
        local instanceID, north, west = C.playerWorld()
        if instanceID then
            entry, rule, distance = C.findHit(instanceID, north, west, C.zoneText(), C.indoors(),
                C.mainZoneText())
        end
    end
    C.setCurrent(entry, rule, distance)
    return entry
end

function C.mapBox(geo, entry)
    local hull = C.hull(entry)
    local nx0, nx1, ny0, ny1
    for index = 1, #hull.corners do
        local nx, ny = C.toMap(geo, hull.corners[index][1], hull.corners[index][2])
        nx0 = nx0 and math.min(nx0, nx) or nx
        nx1 = nx1 and math.max(nx1, nx) or nx
        ny0 = ny0 and math.min(ny0, ny) or ny
        ny1 = ny1 and math.max(ny1, ny) or ny
    end
    return nx0, nx1, ny0, ny1
end

function C.onMap(geo, entry)
    if entry.i ~= geo.instanceID then
        return false
    end
    local nx0, nx1, ny0, ny1 = C.mapBox(geo, entry)
    return nx1 >= 0 and nx0 <= 1 and ny1 >= 0 and ny0 <= 1
end

function C.threshold()
    local zoom = ns.mapZoom
    if type(zoom) == "table" then
        local value = C.numberOrNil(zoom.blizzardMax)
        if value and value > 0 then
            return value
        end
    end
    local value = C.numberOrNil(C.call(C.container(), "GetScaleForMaxZoom"))
    if value and value > 0 then
        return value
    end
    return nil
end

function C.scale()
    return C.numberOrNil(C.call(C.container(), "GetCanvasScale"))
end

function C.labelsVisible()
    local scale, threshold = C.scale(), C.threshold()
    return scale ~= nil and threshold ~= nil and scale >= threshold - C.SCALE_EPSILON
end

function C.pinLevel(pin)
    if type(pin) ~= "table" or C.isSecretTable(pin) then
        return nil
    end
    return C.numberOrNil(C.call(pin, "GetFrameLevel"))
end

function C.explorationPin()
    if type(WorldMapFrame) ~= "table" or type(WorldMapFrame.EnumeratePinsByTemplate) ~= "function" then
        return nil
    end
    local ok, iter, state, init = pcall(WorldMapFrame.EnumeratePinsByTemplate, WorldMapFrame, C.EXPLORATION)
    if not ok or type(iter) ~= "function" then
        return nil
    end
    local okNext, first, second = pcall(iter, state, init)
    if not okNext then
        return nil
    end
    if type(first) == "table" then
        return first
    end
    if type(second) == "table" then
        return second
    end
    return nil
end

function C.terrainLevel()
    local terrain = ns.mapTerrain
    if type(terrain) ~= "table" or type(terrain.frame) ~= "table" then
        return nil
    end
    return C.numberOrNil(C.call(terrain.frame, "GetFrameLevel"))
end

function C.aboveTerrain(level)
    local terrainLevel = C.terrainLevel()
    if terrainLevel and level <= terrainLevel then
        return terrainLevel + C.TERRAIN_OFFSET
    end
    return level
end

function C.setLevel(frame, level)
    level = C.aboveTerrain(level)
    if C.numberOrNil(C.call(frame, "GetFrameLevel")) ~= level then
        pcall(frame.SetFrameLevel, frame, level)
    end
end

function C.applyLevel(frame, canvas)
    local level = C.pinLevel(C.explorationPin())
    if level then
        C.setLevel(frame, level + C.PIN_OFFSET)
        C.levelSource = "pin"
        return
    end
    local base = C.numberOrNil(C.call(canvas, "GetFrameLevel")) or 0
    C.setLevel(frame, base + C.FALLBACK_LEVEL)
    C.levelSource = "canvas"
end

function C.syncLevel()
    local frame = C.frame
    if not frame then
        return
    end
    local canvas = C.canvas()
    if canvas then
        C.applyLevel(frame, canvas)
    end
end

function C.ensureFrame(canvas)
    local frame = C.frame
    if not frame then
        frame = CreateFrame("Frame", "BetterMapsCaves", canvas)
        frame:SetAllPoints(canvas)
        pcall(frame.EnableMouse, frame, false)
        frame:Hide()
        C.frame = frame
        C.canvasRef = canvas
        return frame
    end
    if C.canvasRef ~= canvas then
        frame:SetParent(canvas)
        frame:ClearAllPoints()
        frame:SetAllPoints(canvas)
        C.canvasRef = canvas
        C.levelMap = nil
    end
    return frame
end

function C.setTexture(texture, fileID)
    if not C.filterFailed then
        local ok = pcall(texture.SetTexture, texture, fileID, nil, nil, C.FILTER)
        if ok then
            return true
        end
        C.filterFailed = true
    end
    return pcall(texture.SetTexture, texture, fileID)
end

function C.texture(frame, slot, fileID)
    local texture = C.textures[slot]
    if not texture then
        texture = frame:CreateTexture(nil, C.LAYER)
        pcall(texture.SetSnapToPixelGrid, texture, false)
        pcall(texture.SetTexelSnappingBias, texture, 0)
        C.textures[slot] = texture
    end
    if texture.tileID ~= fileID then
        texture.tileID = fileID
        C.setTexture(texture, fileID)
    end
    return texture
end

function C.label(frame, slot)
    local label = C.labels[slot]
    if not label then
        label = frame:CreateFontString(nil, C.LABEL_LAYER, C.FONT)
        pcall(label.SetFontObject, label, C.FONT)
        C.labels[slot] = label
    end
    return label
end

function C.ensureDistrictFrame(frame)
    local layer = C.districtFrame
    if not layer then
        layer = CreateFrame("Frame", nil, frame)
        layer:SetAllPoints(frame)
        pcall(layer.EnableMouse, layer, false)
        C.districtFrame = layer
    elseif C.call(layer, "GetParent") ~= frame then
        layer:SetParent(frame)
        layer:ClearAllPoints()
        layer:SetAllPoints(frame)
    end
    local base = C.numberOrNil(C.call(frame, "GetFrameLevel")) or 0
    pcall(layer.SetFrameLevel, layer, base + C.DISTRICT_LEVEL)
    layer:Show()
    return layer
end

function C.districtFontSize(scale)
    local size = C.DISTRICT_SIZE
    if scale and scale > 0 then
        size = C.DISTRICT_SIZE / scale
    end
    return math.max(C.DISTRICT_MIN, math.min(C.DISTRICT_MAX, size))
end

function C.applyDistrictFont(label, size)
    if type(label.GetFont) ~= "function" or type(label.SetFont) ~= "function" then
        return false
    end
    local ok, file = pcall(label.GetFont, label)
    if not ok or C.isSecret(file) or type(file) ~= "string" or file == "" then
        return false
    end
    local set, result = pcall(label.SetFont, label, file, size, C.DISTRICT_FLAGS)
    return set and result ~= false
end

function C.district(layer, slot)
    local label = C.districts[slot]
    if not label then
        label = layer:CreateFontString(nil, C.DISTRICT_LAYER, C.DISTRICT_FONT)
        pcall(label.SetFontObject, label, C.DISTRICT_FONT)
        pcall(label.SetJustifyH, label, "CENTER")
        pcall(label.SetTextColor, label, C.DISTRICT_COLOR[1], C.DISTRICT_COLOR[2], C.DISTRICT_COLOR[3], 1)
        C.districts[slot] = label
    end
    return label
end

function C.scaleDistricts(force)
    local scale = C.scale()
    local size = C.districtFontSize(scale)
    if not force and size == C.districtSize then
        return
    end
    C.districtScale, C.districtSize = scale, size
    for slot = 1, #C.districts do
        C.applyDistrictFont(C.districts[slot], size)
    end
end

function C.placeDistricts(entry, geo, layer, canvas, width, height, slot)
    local list = type(entry) == "table" and rawget(entry, "labels")
    if type(list) ~= "table" then
        return slot
    end
    for index = 1, #list do
        local item = list[index]
        local lx = type(item) == "table" and C.numberOrNil(item.lx)
        local ly = type(item) == "table" and C.numberOrNil(item.ly)
        local text = lx and ly and type(ns.dataName) == "function" and C.stringOrNil(ns.dataName(item))
        if text then
            local north, west = C.toWorld(entry, lx, ly)
            local nx, ny = C.toMap(geo, north, west)
            slot = slot + 1
            local label = C.district(layer, slot)
            label:SetText(text)
            label:ClearAllPoints()
            label:SetPoint("CENTER", canvas, "TOPLEFT", nx * width, -ny * height)
            label:Show()
        end
    end
    return slot
end

function C.hideFrom(list, first)
    for slot = first, #list do
        local region = list[slot]
        region:Hide()
        region:ClearAllPoints()
    end
end

function C.hideAll(reason)
    C.hideFrom(C.textures, 1)
    C.hideFrom(C.labels, 1)
    C.hideFrom(C.districts, 1)
    if C.frame then
        C.frame:Hide()
    end
    C.info.reason = reason
    C.info.entries, C.info.tiles, C.info.labels, C.info.districts = 0, 0, 0, 0
end

function C.sublevel(position, count)
    local level = math.floor((position - 1) * C.SUBLEVELS / math.max(count, 1))
    if level < 0 then
        return 0
    end
    if level > C.SUBLEVELS - 1 then
        return C.SUBLEVELS - 1
    end
    return level
end

function C.atan2(y, x)
    if math.atan2 then
        return math.atan2(y, x)
    end
    return math.atan(y, x)
end

function C.axes(entry, geo, width, height)
    local sx = width / -geo.westSpan
    local sy = height / -geo.northSpan
    local c, s = math.cos(entry.rot), math.sin(entry.rot)
    local rightX, rightY = -s * sx, c * sy
    local upX, upY = -c * sx, -s * sy
    local angle = C.atan2(rightY, rightX)
    if C.flipped() then
        angle = -angle
    end
    return angle, math.sqrt(rightX * rightX + rightY * rightY), math.sqrt(upX * upX + upY * upY)
end

function C.tileGroup(tile)
    if type(tile) ~= "table" then
        return nil
    end
    return C.numberOrNil(tile.g)
end

function C.tileBox(tile)
    if type(tile) ~= "table" then
        return nil
    end
    local lx, ly = C.numberOrNil(tile.lx), C.numberOrNil(tile.ly)
    local w, h = C.numberOrNil(tile.w), C.numberOrNil(tile.h)
    if not (lx and ly and w and h) then
        return nil
    end
    return lx, ly, lx + w, ly + h
end

function C.overlaps(a, b)
    local ax0, ay0, ax1, ay1 = C.tileBox(a)
    local bx0, by0, bx1, by1 = C.tileBox(b)
    if not ax0 or not bx0 then
        return false
    end
    return math.min(ax1, bx1) - math.max(ax0, bx0) > C.FLOOR_OVERLAP
        and math.min(ay1, by1) - math.max(ay0, by0) > C.FLOOR_OVERLAP
end

function C.floorPlan(entry)
    local cached = C.floorCache[entry]
    if cached ~= nil then
        return cached or nil
    end
    local tiles = entry.tiles
    local dimmed, found = {}, false
    for index = 1, #tiles do
        local group = C.tileGroup(tiles[index])
        if group then
            for other = 1, #tiles do
                local higher = C.tileGroup(tiles[other])
                if higher and higher > group and C.overlaps(tiles[index], tiles[other]) then
                    dimmed[index] = true
                    found = true
                    break
                end
            end
        end
    end
    C.floorCache[entry] = found and dimmed or false
    return found and dimmed or nil
end

function C.drawTile(entry, tile, geo, frame, canvas, layout, slot, sublevel, alpha)
    local fileID = type(tile) == "table" and C.numberOrNil(tile.id)
    local lx, ly = fileID and C.numberOrNil(tile.lx), fileID and C.numberOrNil(tile.ly)
    local w, h = fileID and C.numberOrNil(tile.w), fileID and C.numberOrNil(tile.h)
    if not (fileID and lx and ly and w and h and w > 0 and h > 0) then
        return slot, false
    end
    local north, west = C.toWorld(entry, lx + w / 2, ly + h / 2)
    local nx, ny = C.toMap(geo, north, west)
    slot = slot + 1
    local texture = C.texture(frame, slot, fileID)
    pcall(texture.SetDrawLayer, texture, C.LAYER, sublevel)
    pcall(texture.SetAlpha, texture, alpha)
    texture:ClearAllPoints()
    texture:SetPoint("CENTER", canvas, "TOPLEFT", nx * layout.width, -ny * layout.height)
    texture:SetSize(w * layout.rightLen, h * layout.upLen)
    texture:SetRotation(layout.angle)
    texture:Show()
    return slot, true
end

function C.drawEntry(entry, geo, frame, canvas, width, height, slot, floors)
    local angle, rightLen, upLen = C.axes(entry, geo, width, height)
    local layout = { angle = angle, rightLen = rightLen, upLen = upLen, width = width, height = height }
    local tiles = entry.tiles
    local count = #tiles
    local plan = floors == "top" and C.floorPlan(entry) or nil
    if not plan then
        for position = 1, count do
            slot = C.drawTile(entry, tiles[position], geo, frame, canvas, layout, slot,
                C.sublevel(position, count), 1)
        end
        return slot, 0
    end
    local dimmed = 0
    for position = 1, count do
        if plan[position] then
            local level = math.min(C.sublevel(position, count), C.SUBLEVELS - 2)
            local placed
            slot, placed = C.drawTile(entry, tiles[position], geo, frame, canvas, layout, slot, level, C.FLOOR_DIM)
            if placed then
                dimmed = dimmed + 1
            end
        end
    end
    for position = 1, count do
        if not plan[position] then
            slot = C.drawTile(entry, tiles[position], geo, frame, canvas, layout, slot, C.SUBLEVELS - 1, 1)
        end
    end
    return slot, dimmed
end

function C.placeLabel(entry, geo, frame, canvas, width, height, slot)
    local text = C.areaName(entry)
    if not text then
        return slot
    end
    local portal = C.numberOrNil(entry.portal)
    local target = portal and type(ns.mapInstances) == "table" and ns.mapInstances[portal]
    local targetName = type(target) == "table" and type(ns.dataName) == "function"
        and C.stringOrNil(C.pcallValue(ns.dataName, target))
    if targetName and targetName ~= text and L.CAVES_ENTRANCE then
        text = text .. "\n" .. string.format(L.CAVES_ENTRANCE, targetName)
    end
    local nx0, nx1, ny0 = C.mapBox(geo, entry)
    slot = slot + 1
    local label = C.label(frame, slot)
    label:SetText(text)
    label:ClearAllPoints()
    label:SetPoint("BOTTOM", canvas, "TOPLEFT", (nx0 + nx1) / 2 * width, -ny0 * height + C.LABEL_GAP)
    label:Show()
    return slot
end

function C.tileCount(entry)
    return #entry.tiles
end

function C.limit(selected)
    local tiles = 0
    for index = 1, #selected do
        tiles = tiles + C.tileCount(selected[index])
    end
    if #selected <= C.MAX_ENTRIES and tiles <= C.MAX_TILES then
        return selected, false
    end
    local instanceID, north, west = C.playerWorld()
    if instanceID then
        local distance = {}
        for index = 1, #selected do
            local hull = C.hull(selected[index])
            local dn, dw = hull.north - north, hull.west - west
            distance[selected[index]] = dn * dn + dw * dw
        end
        table.sort(selected, function(a, b)
            if a == C.current then
                return b ~= C.current
            elseif b == C.current then
                return false
            end
            return distance[a] < distance[b]
        end)
    end
    local out = {}
    local used = 0
    for index = 1, #selected do
        local entry = selected[index]
        local count = C.tileCount(entry)
        if #out < C.MAX_ENTRIES and used + count <= C.MAX_TILES then
            out[#out + 1] = entry
            used = used + count
        end
    end
    return out, true
end

function C.cityCandidates(areas, geo)
    local selected = {}
    if not areas then
        return selected
    end
    local list = C.instanceEntries(geo.instanceID)
    for index = 1, #list do
        local entry = list[index]
        if C.inList(areas, C.numberOrNil(entry.area)) and C.onMap(geo, entry) then
            selected[#selected + 1] = entry
        end
    end
    return selected
end

function C.candidates(mode, geo, forced)
    local selected = {}
    local skip = {}
    forced = forced or C.EMPTY
    for index = 1, #forced do
        skip[forced[index]] = true
    end
    local list = C.instanceEntries(geo.instanceID)
    if mode == "inside" then
        local entry = C.current
        if not entry then
            return selected
        end
        if C.isCity(entry) then
            for index = 1, #list do
                local other = list[index]
                if not skip[other] and other.area == entry.area and C.onMap(geo, other) then
                    selected[#selected + 1] = other
                end
            end
        elseif not skip[entry] and C.onMap(geo, entry) then
            selected[1] = entry
        end
        return selected
    end
    for index = 1, #list do
        if not skip[list[index]] and C.onMap(geo, list[index]) then
            selected[#selected + 1] = list[index]
        end
    end
    return selected
end

function C.labelSet(selected)
    local set, biggest, size = {}, {}, {}
    for index = 1, #selected do
        local entry = selected[index]
        if C.isCity(entry) then
            local area = entry.area
            local value = C.hull(entry).area
            if not biggest[area] or value > size[area] then
                biggest[area], size[area] = entry, value
            end
        else
            set[entry] = true
        end
    end
    for _, entry in pairs(biggest) do
        set[entry] = true
    end
    return set
end

function C.suppressed()
    return type(ns.overlaysSuppressed) == "function" and ns.overlaysSuppressed() == true
end

function C.overlaysChanged(suppressed)
    if suppressed then
        C.hideAll("instance")
        return
    end
    C.dirty = true
    C.sinceBuild = C.REBUILD_GAP
end

function C.rebuild()
    local info = C.info
    info.entries, info.tiles, info.labels, info.candidates = 0, 0, 0, 0
    info.instanceID, info.capped = nil, false
    info.cityEntries, info.dimmed = 0, 0
    local mode = C.mode()
    info.mode = mode
    local mapID = C.mapID()
    info.mapID = mapID
    local areas = C.cityAreas(mapID)
    info.city = areas
    if mode == "off" then
        return C.hideAll("off")
    end
    if C.suppressed() then
        return C.hideAll("instance")
    end
    if not mapID then
        return C.hideAll("nomap")
    end
    if not C.data() then
        return C.hideAll("nodata")
    end
    if not C.MAP_TYPES[C.mapType(mapID) or 0] then
        return C.hideAll("maptype")
    end
    local geo = C.geometry(mapID)
    info.instanceID = geo.instanceID
    if not geo.instanceID then
        return C.hideAll("unmappable")
    end
    if #C.instanceEntries(geo.instanceID) == 0 then
        return C.hideAll("noinstance")
    end
    if not geo.ok then
        return C.hideAll("unmappable")
    end
    if not areas and mode == "inside" and (not C.current or C.current.i ~= geo.instanceID) then
        return C.hideAll("outside")
    end
    local forced = C.cityCandidates(areas, geo)
    local others = C.candidates(mode, geo, forced)
    info.candidates = #forced + #others
    if info.candidates == 0 then
        if areas then
            return C.hideAll("nocity")
        end
        return C.hideAll(mode == "inside" and "elsewhere" or "none")
    end
    if mode == "always" and #others > 0 then
        others, info.capped = C.limit(others)
    end
    local selected = {}
    for index = 1, #forced do
        selected[#selected + 1] = forced[index]
    end
    for index = 1, #others do
        selected[#selected + 1] = others[index]
    end
    local canvas = C.canvas()
    local width = canvas and C.numberOrNil(C.call(canvas, "GetWidth"))
    local height = canvas and C.numberOrNil(C.call(canvas, "GetHeight"))
    if not width or not height or width <= 0 or height <= 0 then
        return C.hideAll("geometry")
    end
    local frame = C.ensureFrame(canvas)
    C.applyLevel(frame, canvas)
    C.levelMap = mapID
    local slot, labelSlot, dimmed = 0, 0, 0
    local labels = C.labelsVisible() and C.labelSet(selected)
    local floors = C.floorMode()
    local districtSlot = 0
    local layer = #forced > 0 and C.labelsEnabled() and C.ensureDistrictFrame(frame)
    for index = 1, #selected do
        local entry = selected[index]
        local faded
        slot, faded = C.drawEntry(entry, geo, frame, canvas, width, height, slot, floors)
        dimmed = dimmed + faded
        if labels and labels[entry] then
            labelSlot = C.placeLabel(entry, geo, frame, canvas, width, height, labelSlot)
        end
        if layer and index <= #forced then
            districtSlot = C.placeDistricts(entry, geo, layer, canvas, width, height, districtSlot)
        end
    end
    C.hideFrom(C.textures, slot + 1)
    C.hideFrom(C.labels, labelSlot + 1)
    C.hideFrom(C.districts, districtSlot + 1)
    if districtSlot > 0 then
        C.scaleDistricts(true)
    end
    info.entries, info.tiles, info.labels = #selected, slot, labelSlot
    info.districts = districtSlot
    info.cityEntries, info.dimmed = #forced, dimmed
    info.reason = info.capped and "capped" or "ok"
    frame:Show()
end

function C.zoomTarget(entry)
    local mapID = C.mapID()
    if not mapID or not C.MAP_TYPES[C.mapType(mapID) or 0] then
        return nil
    end
    local geo = C.geometry(mapID)
    if not geo.ok or not C.onMap(geo, entry) then
        return nil
    end
    local container, canvas = C.container(), C.canvas()
    if not container or not canvas then
        return nil
    end
    local cw = C.numberOrNil(C.call(canvas, "GetWidth"))
    local ch = C.numberOrNil(C.call(canvas, "GetHeight"))
    local vw = C.numberOrNil(C.call(container, "GetWidth"))
    local vh = C.numberOrNil(C.call(container, "GetHeight"))
    if not (cw and ch and vw and vh) or cw <= 0 or ch <= 0 or vw <= 0 or vh <= 0 then
        return nil
    end
    local nx0, nx1, ny0, ny1 = C.mapBox(geo, entry)
    local bw = math.max(nx1 - nx0, C.MIN_SPAN)
    local bh = math.max(ny1 - ny0, C.MIN_SPAN)
    local scale = math.min(C.FILL * vw / (cw * bw), C.FILL * vh / (ch * bh))
    local maxScale = C.numberOrNil(C.call(container, "GetScaleForMaxZoom"))
    if maxScale and maxScale > 0 and scale > maxScale then
        scale = maxScale
    end
    local minScale = C.numberOrNil(C.call(container, "GetScaleForMinZoom"))
    if minScale and minScale > 0 and scale < minScale then
        scale = minScale
    end
    local hull = C.hull(entry)
    local cx, cy = C.toMap(geo, hull.north, hull.west)
    return scale, cx, cy
end

function C.applyZoom(scale, x, y)
    local container = C.container()
    if type(container) ~= "table" then
        return nil
    end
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

function C.now()
    if type(time) == "function" then
        return C.numberOrNil(C.pcallValue(time))
    end
    return nil
end

function C.tryZoom()
    local entry = C.current
    if not C.zoomPending then
        return false
    end
    if not entry or C.zoomDone == entry or not C.zoomEnabled() or C.mode() == "off" then
        C.zoomPending = false
        return false
    end
    if not C.mapShown() then
        return false
    end
    C.zoomPending = false
    if C.isCity(entry) or C.hidesTerrain(C.mapID()) then
        C.lastZoom = { entry = entry, skipped = "city", time = C.now() }
        return false
    end
    if type(ns.gamepadSafe) == "function" and ns.gamepadSafe() then
        C.lastZoom = { entry = entry, skipped = "gamepad", time = C.now() }
        return false
    end
    if C.inCombat() then
        C.lastZoom = { entry = entry, skipped = "combat", time = C.now() }
        return false
    end
    local scale, x, y = C.zoomTarget(entry)
    if not scale then
        C.lastZoom = { entry = entry, skipped = "map", time = C.now() }
        return false
    end
    local method = C.applyZoom(scale, x, y)
    if not method then
        C.lastZoom = { entry = entry, skipped = "failed", time = C.now() }
        return false
    end
    C.zoomDone = entry
    C.dirty = true
    C.lastZoom = { entry = entry, scale = scale, x = x, y = y, method = method, time = C.now() }
    return true
end

function C.readSignature(list)
    local canvas = C.canvas()
    list[1] = C.mapID()
    list[2] = C.mode()
    list[3] = C.current
    list[4] = C.flipped()
    list[5] = C.data()
    list[6] = C.labelsVisible()
    list[7] = canvas and C.numberOrNil(C.call(canvas, "GetWidth")) or nil
    list[8] = canvas and C.numberOrNil(C.call(canvas, "GetHeight")) or nil
    list[9] = canvas
    list[10] = C.levelSource
    list[11] = C.floorMode()
    list[12] = C.labelsEnabled()
end

function C.changed()
    local current = C.scratch
    C.readSignature(current)
    local previous = C.sig
    local changed = false
    for index = 1, C.SIG_SIZE do
        if current[index] ~= previous[index] then
            changed = true
        end
        previous[index] = current[index]
    end
    return changed
end

function C.step(elapsed)
    C.checkElapsed = C.checkElapsed + elapsed
    if C.checkElapsed >= C.CHECK_INTERVAL then
        C.checkElapsed = 0
        C.detect()
    end
    if C.zoomPending then
        C.tryZoom()
    end
    C.sinceBuild = C.sinceBuild + elapsed
    if C.changed() then
        C.dirty = true
    end
    if C.dirty and C.sinceBuild >= C.REBUILD_GAP then
        C.sinceBuild = 0
        C.dirty = false
        C.rebuild()
    elseif (C.info.districts or 0) > 0 then
        C.scaleDistricts(false)
    end
end

if type(ns.perfWrap) == "function" then
    C.step = ns.perfWrap("caves", C.step)
end

function C.onUpdate(_, elapsed)
    elapsed = C.numberOrNil(elapsed) or 0
    if type(ns.mapQuiet) == "function" and ns.mapQuiet("info") then
        if not C.quiet then
            C.quiet = true
            pcall(C.hideAll, "gamepad")
        end
        return
    end
    if C.quiet then
        C.quiet = false
        C.dirty = true
    end
    if C.suppressed() then
        if not C.hidden then
            C.hidden = true
            pcall(C.hideAll, "instance")
        end
        return
    end
    if C.hidden then
        C.hidden = false
        C.dirty = true
    end
    if C.pause > 0 then
        C.pause = C.pause - elapsed
        return
    end
    local ok, err = pcall(C.step, elapsed)
    if not ok then
        C.remember(err)
        C.pause = C.PAUSE
        C.dirty = true
    end
end

function C.onShow()
    C.detect()
    if C.current and C.zoomDone ~= C.current then
        C.zoomPending = true
    end
    C.checkElapsed = 0
    C.dirty = true
end

function C.setup()
    if type(WorldMapFrame) ~= "table" or type(CreateFrame) ~= "function" then
        return
    end
    if not C.driver then
        local driver = CreateFrame("Frame", nil, WorldMapFrame)
        driver:SetScript("OnUpdate", C.onUpdate)
        C.driver = driver
    end
    if not C.showHooked and type(ns.onMapShow) == "function" then
        ns.onMapShow(C.safe(C.onShow))
        C.showHooked = true
    end
    if not C.overlayHooked and type(ns.onOverlaysChanged) == "function" then
        ns.onOverlaysChanged(C.safe(C.overlaysChanged))
        C.overlayHooked = true
    end
end

function C.trySetup()
    local ok, err = pcall(C.setup)
    if not ok then
        C.remember(err)
    end
end

function C.scheduleDetect()
    if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
        local ok = pcall(C_Timer.After, C.ENTER_DELAY, C.safe(C.detect))
        if ok then
            return
        end
    end
    C.detect()
end

function C.onEvent(event, ...)
    if C.isSecret(event) or type(event) ~= "string" then
        return
    end
    if C.SETUP_EVENTS[event] then
        if event == "ADDON_LOADED" then
            local name = ...
            if C.isSecret(name) or (name ~= "Blizzard_WorldMap" and name ~= ADDON) then
                return
            end
        end
        C.trySetup()
        return
    end
    if event == "PLAYER_ENTERING_WORLD" then
        C.trySetup()
        C.scheduleDetect()
        return
    end
    C.detect()
end

function C.valueText(value)
    if value == nil then
        return "-"
    end
    if C.isSecret(value) then
        return L.STATE_SECRET
    end
    return tostring(value)
end

function C.dataText()
    local data = C.data()
    if not data then
        return L.CAVES_NO_DATA
    end
    return string.format(L.CAVES_DATA_TEXT, C.valueText(ns.mapCavesBuild), C.entryCount())
end

function C.reasonText(reason)
    local key = "CAVES_R_" .. string.upper(tostring(reason or "closed"))
    local text = L[key]
    if type(text) ~= "string" or text == key then
        return tostring(reason)
    end
    return text
end

function C.entryText(entry)
    if not entry then
        return L.CAVES_NONE
    end
    return string.format("%s (%s)", C.areaName(entry) or "?", tostring(entry.area))
end

function C.ruleText(rule)
    if rule == "name" then
        return L.CAVES_RULE_NAME
    end
    return L.CAVES_RULE_POSITION
end

function C.zoomText()
    local zoom = C.lastZoom
    if not zoom then
        return L.CAVES_NONE
    end
    local name = C.areaName(zoom.entry) or "?"
    if zoom.skipped then
        return string.format(L.CAVES_ZOOM_SKIPPED, name, C.reasonText("z_" .. zoom.skipped))
    end
    return string.format(L.CAVES_ZOOM_DONE, name, string.format("%.2f", zoom.scale),
        string.format("%.3f", zoom.x), string.format("%.3f", zoom.y), zoom.method)
end

function C.flipText()
    if C.flipped() then
        return L.CAVES_FLIP_ON
    end
    return L.CAVES_FLIP_OFF
end

function C.onOff(value)
    if value then
        return L.STATE_ON
    end
    return L.STATE_OFF
end

function C.yesNo(value)
    if value then
        return L.STATE_YES
    end
    return L.STATE_NO
end

function C.cityText(mapID)
    local areas = C.cityAreas(mapID)
    if not areas then
        return L.STATE_NO
    end
    local parts = {}
    for index = 1, #areas do
        parts[#parts + 1] = tostring(areas[index])
    end
    return string.format(L.CAVES_CITY_YES, tostring(mapID), table.concat(parts, ", "))
end

function C.debug()
    local okDetect, errDetect = pcall(C.detect)
    if not okDetect then
        C.remember(errDetect)
    end
    local ok, err = pcall(C.rebuild)
    if not ok then
        C.remember(err)
    end
    local info = C.info
    local data = C.data()
    local instanceID = info.instanceID
    if not instanceID then
        local okPos, playerInstance = pcall(C.playerWorld)
        if okPos then
            instanceID = playerInstance
        end
    end
    C.say(string.format(L.CAVES_DBG_DATA, C.modeText(C.mode()), C.dataText(), tostring(data and C.entryCount() or 0),
        C.valueText(instanceID), tostring(#C.instanceEntries(instanceID))))
    if C.current then
        C.say(string.format(L.CAVES_DBG_HIT, C.entryText(C.current), C.ruleText(C.currentRule),
            string.format("%.1f", C.currentDistance or 0)))
    else
        C.say(string.format(L.CAVES_DBG_NOHIT, C.zoneText() or "-", C.onOff(C.indoors())))
    end
    C.say(string.format(L.CAVES_DBG_DRAWN, tostring(info.entries or 0), tostring(info.tiles or 0),
        tostring(info.labels or 0), C.reasonText(info.reason)))
    local frameLevel = C.frame and C.numberOrNil(C.call(C.frame, "GetFrameLevel"))
    local pinLevel = C.pinLevel(C.explorationPin())
    local terrain = ns.mapTerrain
    local terrainLevel = type(terrain) == "table" and terrain.frame
        and C.numberOrNil(C.call(terrain.frame, "GetFrameLevel"))
    C.say(string.format(L.CAVES_DBG_LEVEL, frameLevel and tostring(frameLevel) or L.CAVES_NONE,
        pinLevel and tostring(pinLevel) or L.CAVES_NONE, terrainLevel and tostring(terrainLevel) or L.CAVES_NONE,
        C.flipText()))
    local mapID = info.mapID or C.mapID()
    C.say(string.format(L.CAVES_DBG_CITY, C.cityText(mapID), C.yesNo(C.hidesTerrain(mapID)),
        C.floorText(C.floorMode()), tostring(info.cityEntries or 0), tostring(info.dimmed or 0)))
    C.say(string.format(L.CAVES_DBG_ZOOM, C.onOff(C.zoomEnabled()), C.zoomText()))
    C.say(string.format(L.CAVES_DBG_ERROR, C.lastError or L.CAVES_NONE))
end

function C.summary()
    C.say(string.format(L.MAPDBG_CAVES, C.modeText(C.mode()), tostring(C.info.entries or 0),
        tostring(C.info.tiles or 0), C.reasonText(C.info.reason)))
end

function C.reasonLine()
    local hidden = type(ns.overlaysSuppressed) == "function" and ns.overlaysSuppressed() == true
    return string.format(L.CAVES_CMD_REASON, C.reasonText(C.info.reason),
        hidden and L.CAVES_OVERLAYS_HIDDEN or L.CAVES_OVERLAYS_SHOWN)
end

function C.stateText()
    return string.format(L.CAVES_CMD_STATE, C.modeText(C.mode()), C.onOff(C.zoomEnabled()), C.dataText())
end

function C.notify(variable)
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, variable)
    end
end

function C.command(args)
    if type(args) ~= "table" then
        args = {}
    end
    local value = args[1]
    if value == nil then
        C.say(C.stateText())
        C.say(C.reasonLine())
        return
    end
    if value == "debug" then
        C.debug()
        return
    end
    if value == "flip" then
        C.setFlip(not C.flipped())
        C.say(string.format(L.CAVES_CMD_FLIP, C.flipText()))
        return
    end
    if value == "zoom" then
        local switch = args[2]
        if switch == "on" or switch == "an" then
            C.setZoom(true)
        elseif switch == "off" or switch == "aus" then
            C.setZoom(false)
        elseif switch == nil then
            C.setZoom(not C.zoomEnabled())
        else
            C.say(L.CAVES_CMD_INVALID)
            return
        end
        C.say(string.format(L.CAVES_CMD_ZOOM, C.onOff(C.zoomEnabled())))
        C.notify("BMAPS_CAVEZOOM")
        return
    end
    if value == "labels" or value == "namen" then
        local switch = args[2]
        if switch == "on" or switch == "an" then
            C.setLabels(true)
        elseif switch == "off" or switch == "aus" then
            C.setLabels(false)
        elseif switch == nil then
            C.setLabels(not C.labelsEnabled())
        else
            C.say(L.CAVES_CMD_INVALID)
            return
        end
        C.say(string.format(L.CAVES_CMD_LABELS, C.onOff(C.labelsEnabled())))
        C.notify("BMAPS_CAVELABELS")
        return
    end
    if value == "floors" or value == "stockwerke" then
        local choice = args[2]
        if choice == nil then
            choice = C.floorMode() == "top" and "all" or "top"
        end
        if not C.setFloors(choice) then
            C.say(L.CAVES_CMD_INVALID)
            return
        end
        C.say(string.format(L.CAVES_CMD_FLOORS, C.floorText(C.floorMode())))
        C.notify("BMAPS_CAVEFLOORS")
        return
    end
    if not C.setMode(value) then
        C.say(L.CAVES_CMD_INVALID)
        return
    end
    C.say(string.format(L.CAVES_CMD_SET, C.modeText(C.mode())))
    C.notify("BMAPS_CAVES")
end

C.trySetup()

if type(ns.onLanguageChanged) == "function" then
    ns.onLanguageChanged(function()
        C.areaNames = {}
        C.dirty = true
    end)
end

pcall(function()
    local events = CreateFrame("Frame")
    events:SetScript("OnEvent", function(_, event, ...)
        local ok, err = pcall(C.onEvent, event, ...)
        if not ok then
            C.remember(err)
        end
    end)
    for name in pairs(C.SETUP_EVENTS) do
        pcall(events.RegisterEvent, events, name)
    end
    for _, name in ipairs(C.EVENTS) do
        pcall(events.RegisterEvent, events, name)
    end
    C.eventFrame = events
end)
