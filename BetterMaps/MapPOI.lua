local ADDON, ns = ...
local L = ns.L

local I = {}
ns.mapPOI = I

I.KINDS = { "transports", "dungeons", "graveyards" }
I.SWITCH = { transports = "poiTransports", dungeons = "poiDungeons", graveyards = "poiGraveyards" }
I.VARS = { transports = "BMAPS_POITRANSPORTS", dungeons = "BMAPS_POIDUNGEONS", graveyards = "BMAPS_POIGRAVEYARDS" }
I.OPT_KEYS = { transports = "POI_OPT_TRANSPORTS", dungeons = "POI_OPT_DUNGEONS", graveyards = "POI_OPT_GRAVEYARDS" }
I.WORDS = {
    transports = "transports", transport = "transports", ships = "transports", schiffe = "transports",
    dungeons = "dungeons", dungeon = "dungeons", instances = "dungeons", instanzen = "dungeons",
    graveyards = "graveyards", graveyard = "graveyards", friedhoefe = "graveyards",
    ["friedhöfe"] = "graveyards", geistheiler = "graveyards",
}
I.LIMIT = 300
I.SIZE_MIN = 12
I.SIZE_MAX = 32
I.SIZE_DEFAULT = 20
I.LEVEL = 1900
I.GRAVE_TTL = 60
I.GRAVE_MERGE = 30
I.INSTANCE_SIZE = 32
I.ZOOM_GROW = 0.2
I.NEAR = 5
I.RING_MIN = 30
I.GRAVE_DEFAULT = 11
I.GRAVE_MIN = 6
I.GRAVE_MAX = 32
I.HIT_MIN = 16
I.WHITE = { 1, 1, 1 }
I.RING_INNER = 0.72
I.RING_ATLASES = { "UI-QuestPoi-QuestNumber-SuperTracked", "UI-QuestPoi-QuestNumber-Pressed" }
I.FACTIONS = { Alliance = true, Horde = true, Neutral = true }
I.FACTION_FALLBACK = { ship = "Alliance", zeppelin = "Horde", tram = "Neutral" }
I.ICON_ORDER = { "transportAlliance", "transportHorde", "transportNeutral", "dungeon", "raid", "graveyard" }
I.ICONS = {
    transportAlliance = { { atlas = "TaxiNode_Continent_Alliance" }, { atlas = "TaxiNode_Continent_Neutral" },
        { atlas = "TaxiNode_Neutral" }, { atlas = "Vehicle-Boat" }, color = { 0.35, 0.65, 1 } },
    transportHorde = { { atlas = "TaxiNode_Continent_Horde" }, { atlas = "TaxiNode_Continent_Neutral" },
        { atlas = "TaxiNode_Neutral" }, { atlas = "Vehicle-Boat" }, color = { 1, 0.35, 0.25 } },
    transportNeutral = { { atlas = "TaxiNode_Continent_Neutral" }, { atlas = "TaxiNode_Neutral" },
        { atlas = "Vehicle-Boat" }, color = { 0.85, 0.85, 0.3 } },
    dungeon = { { atlas = "Dungeon" }, { atlas = "DungeonSkull" }, { atlas = "Dungeon-Normal" },
        color = { 0.85, 0.3, 0.9 } },
    raid = { { atlas = "Raid" }, { atlas = "DungeonSkull" }, { atlas = "Dungeon-Normal" },
        color = { 1, 0.4, 0.2 } },
    graveyard = { { atlas = "Vehicle-TempleofKotmogu-GreenBall" }, { file = "Interface\\COMMON\\Indicator-Green" },
        { file = "Interface\\Buttons\\WHITE8x8", tint = { 0.25, 1, 0.25 } }, color = { 0.25, 1, 0.25 } },
}
I.KIND_LABELS = { ship = "POI_KIND_SHIP", zeppelin = "POI_KIND_ZEPPELIN", tram = "POI_KIND_TRAM",
    dungeon = "POI_KIND_DUNGEON", raid = "POI_KIND_RAID", graveyard = "POI_KIND_GRAVEYARD" }
I.TYPE_LABELS = { ship = "POI_TYPE_SHIP", zeppelin = "POI_TYPE_ZEPPELIN", tram = "POI_TYPE_TRAM",
    dungeon = "POI_TYPE_DUNGEON", raid = "POI_TYPE_RAID", graveyard = "POI_TYPE_GRAVEYARD" }
I.ICON_LABELS = { transportAlliance = "POI_ICON_ALLIANCE", transportHorde = "POI_ICON_HORDE",
    transportNeutral = "POI_ICON_NEUTRAL", dungeon = "POI_KIND_DUNGEON", raid = "POI_KIND_RAID",
    graveyard = "POI_KIND_GRAVEYARD" }
I.TIP_GOLD = { 1, 0.82, 0 }
I.TIP_GRAY = { 0.6, 0.6, 0.6 }
I.EMPTY = {}

I.pins = {}
I.used = 0
I.cache = {}
I.graveCache = {}
I.iconCache = {}
I.ringSource = nil
I.instanceCache = {}
I.sig = {}
I.registered = false
I.lastError = nil
I.info = { drawn = 0 }
I.providers = {}
I.extraPins = {}
I.extraUsed = 0
I.providerGen = 0
I.providerErrors = 0

function I.isSecret(value)
    if type(ns.isSecret) == "function" then
        return ns.isSecret(value)
    end
    if issecretvalue and issecretvalue(value) then
        return true
    end
    return false
end

function I.isSecretTable(value)
    if type(ns.isSecretTable) == "function" then
        return ns.isSecretTable(value)
    end
    if issecrettable and issecrettable(value) then
        return true
    end
    return false
end

function I.numberOrNil(value)
    if I.isSecret(value) or type(value) ~= "number" then
        return nil
    end
    if value ~= value or value == math.huge or value == -math.huge then
        return nil
    end
    return value
end

function I.stringOrNil(value)
    if I.isSecret(value) or type(value) ~= "string" or value == "" then
        return nil
    end
    return value
end

function I.pcallValue(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, value = pcall(fn, ...)
    if ok then
        return value
    end
    return nil
end

function I.call(object, method, ...)
    if type(object) ~= "table" or type(object[method]) ~= "function" then
        return nil
    end
    return I.pcallValue(object[method], object, ...)
end

function I.try(object, method, ...)
    if type(object) ~= "table" or type(object[method]) ~= "function" then
        return false
    end
    return pcall(object[method], object, ...)
end

function I.say(text)
    if type(ns.say) == "function" then
        ns.say(text)
    elseif type(print) == "function" then
        print(text)
    end
end

function I.remember(err)
    if I.isSecret(err) then
        I.lastError = "?"
        return
    end
    local ok, text = pcall(tostring, err)
    I.lastError = ok and text or "?"
    if type(ns.errorLog) == "table" then
        ns.errorLog.module("MapPOI", I.lastError)
    end
end

function I.safe(fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            I.remember(err)
        end
    end
end

function I.db()
    if type(ns.getDB) == "function" then
        local db = I.pcallValue(ns.getDB)
        if type(db) == "table" then
            return db
        end
    end
    return I.EMPTY
end

function I.now()
    return I.numberOrNil(I.pcallValue(GetTime)) or 0
end

function I.frameShown(frame)
    if type(frame) ~= "table" or type(frame.IsShown) ~= "function" then
        return false
    end
    local shown = I.pcallValue(frame.IsShown, frame)
    return not I.isSecret(shown) and shown == true
end

function I.vectorXY(vector)
    if type(vector) ~= "table" or I.isSecretTable(vector) then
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
    x, y = I.numberOrNil(x), I.numberOrNil(y)
    if not x or not y then
        return nil
    end
    return x, y
end

function I.vector(x, y)
    if type(CreateVector2D) ~= "function" then
        return nil
    end
    return I.pcallValue(CreateVector2D, x, y)
end

function I.inside(x, y)
    return x ~= nil and y ~= nil and x >= 0 and x <= 1 and y >= 0 and y <= 1
end

function I.worldPos(mapID, x, y)
    if not mapID or type(C_Map) ~= "table" or type(C_Map.GetWorldPosFromMapPos) ~= "function" then
        return nil
    end
    local vector = I.vector(x, y)
    if not vector then
        return nil
    end
    local ok, instanceID, world = pcall(C_Map.GetWorldPosFromMapPos, mapID, vector)
    if not ok then
        return nil
    end
    instanceID = I.numberOrNil(instanceID)
    local wx, wy = I.vectorXY(world)
    if not instanceID or not wx then
        return nil
    end
    return instanceID, wx, wy
end

function I.mapPos(instanceID, x, y, mapID)
    if type(C_Map) ~= "table" or type(C_Map.GetMapPosFromWorldPos) ~= "function" then
        return nil
    end
    instanceID, x, y = I.numberOrNil(instanceID), I.numberOrNil(x), I.numberOrNil(y)
    if not instanceID or not x or not y then
        return nil
    end
    local vector = I.vector(x, y)
    if not vector then
        return nil
    end
    local ok, uiMapID, position = pcall(C_Map.GetMapPosFromWorldPos, instanceID, vector, mapID)
    if not ok then
        return nil
    end
    local mx, my = I.vectorXY(position)
    if not mx then
        return nil
    end
    return I.numberOrNil(uiMapID) or mapID, mx, my
end

function I.mapInstance(mapID)
    if not mapID then
        return nil
    end
    local cached = I.instanceCache[mapID]
    if cached == nil then
        cached = I.worldPos(mapID, 0.5, 0.5) or false
        I.instanceCache[mapID] = cached
    end
    return cached or nil
end

function I.infoName(info)
    if type(info) ~= "table" or I.isSecretTable(info) then
        return nil
    end
    return I.stringOrNil(info.name)
end

function I.mapName(mapID)
    if not mapID or type(C_Map) ~= "table" or type(C_Map.GetMapInfo) ~= "function" then
        return nil
    end
    return I.infoName(I.pcallValue(C_Map.GetMapInfo, mapID))
end

function I.zoneAt(mapID, x, y)
    if not mapID or type(C_Map) ~= "table" then
        return nil
    end
    local name
    if x and y and type(C_Map.GetMapInfoAtPosition) == "function" then
        name = I.infoName(I.pcallValue(C_Map.GetMapInfoAtPosition, mapID, x, y))
    end
    return name or I.mapName(mapID)
end

function I.zoneOfWorld(target)
    if type(target) ~= "table" or I.isSecretTable(target) then
        return nil
    end
    local uiMapID, mx, my = I.mapPos(target.i, target.x, target.y, nil)
    if not uiMapID then
        return nil
    end
    return I.zoneAt(uiMapID, mx, my)
end

function I.data()
    local data = ns.mapPoints
    if type(data) ~= "table" then
        return nil
    end
    return data
end

function I.list(kind)
    local data = I.data()
    local list = data and data[kind]
    if type(list) ~= "table" then
        return I.EMPTY
    end
    return list
end

function I.dataText()
    if not I.data() then
        return L.POI_NO_DATA
    end
    local build = ns.mapPointsBuild
    if I.isSecret(build) or build == nil then
        return "?"
    end
    return tostring(build)
end

function I.iconKind(kind, point)
    if kind == "transports" then
        local value = point.kind
        if value == "zeppelin" or value == "tram" then
            return value
        end
        return "ship"
    elseif kind == "dungeons" then
        return point.kind == "raid" and "raid" or "dungeon"
    end
    return "graveyard"
end

function I.faction(point, iconKind)
    local value = point.faction
    if not I.isSecret(value) and type(value) == "string" and I.FACTIONS[value] then
        return value
    end
    return I.FACTION_FALLBACK[iconKind] or "Neutral"
end

function I.iconKey(kind, point, iconKind)
    if kind == "transports" then
        return "transport" .. I.faction(point, iconKind)
    end
    return iconKind
end

function I.atlasExists(name)
    if type(C_Texture) ~= "table" or type(C_Texture.GetAtlasInfo) ~= "function" then
        return false
    end
    return type(I.pcallValue(C_Texture.GetAtlasInfo, name)) == "table"
end

function I.fileExists(path)
    if type(GetFileIDFromPath) ~= "function" then
        return false
    end
    local fileID = I.numberOrNil(I.pcallValue(GetFileIDFromPath, path))
    return fileID ~= nil and fileID ~= 0
end

function I.iconSpec(iconKey)
    return I.ICONS[iconKey] or I.ICONS.transportNeutral
end

function I.resolveIcon(iconKey)
    local cached = I.iconCache[iconKey]
    if cached then
        return cached
    end
    local result
    local spec = I.iconSpec(iconKey)
    for index = 1, #spec do
        local candidate = spec[index]
        if candidate.atlas and I.atlasExists(candidate.atlas) then
            result = { kind = "atlas", value = candidate.atlas, tint = candidate.tint }
            break
        end
        if candidate.file and I.fileExists(candidate.file) then
            result = { kind = "file", value = candidate.file, tint = candidate.tint }
            break
        end
    end
    if not result then
        result = { kind = "color", value = spec.color }
    end
    I.iconCache[iconKey] = result
    return result
end

function I.resolveRing()
    if I.ringSource == nil then
        I.ringSource = false
        for index = 1, #I.RING_ATLASES do
            if I.atlasExists(I.RING_ATLASES[index]) then
                I.ringSource = I.RING_ATLASES[index]
                break
            end
        end
    end
    return I.ringSource or nil
end

function I.applyIcon(texture, iconKey)
    local source = I.resolveIcon(iconKey)
    local tint = source.tint or I.WHITE
    if source.kind == "atlas" then
        if I.try(texture, "SetAtlas", source.value) then
            I.try(texture, "SetVertexColor", tint[1], tint[2], tint[3])
            return
        end
    elseif source.kind == "file" then
        if I.try(texture, "SetTexture", source.value) then
            I.try(texture, "SetTexCoord", 0, 1, 0, 1)
            I.try(texture, "SetVertexColor", tint[1], tint[2], tint[3])
            return
        end
    end
    local color = I.iconSpec(iconKey).color
    I.try(texture, "SetColorTexture", color[1], color[2], color[3], 1)
end

function I.kindLabel(iconKind)
    return L[I.KIND_LABELS[iconKind] or "POI_KIND_SHIP"]
end

function I.typeLabel(iconKind)
    return L[I.TYPE_LABELS[iconKind] or "POI_TYPE_SHIP"]
end

function I.iconLabel(iconKey)
    return L[I.ICON_LABELS[iconKey] or "POI_ICON_NEUTRAL"]
end

function I.sourceText(iconKey)
    local source = I.resolveIcon(iconKey)
    if source.kind == "atlas" then
        return string.format(L.POI_DBG_ATLAS, source.value)
    elseif source.kind == "file" then
        return string.format(L.POI_DBG_FILE, source.value)
    end
    return L.POI_DBG_COLOR
end

function I.mapEntries(mapID)
    local data = I.data()
    local cached = I.cache[mapID]
    if cached and cached.data == data then
        return cached
    end
    local entry = { data = data, list = {}, counts = { transports = 0, dungeons = 0, graveyards = 0 }, total = 0 }
    local instanceID = I.mapInstance(mapID)
    entry.instanceID = instanceID
    if instanceID and data then
        for _, kind in ipairs(I.KINDS) do
            local list = I.list(kind)
            for index = 1, #list do
                local point = list[index]
                if type(point) == "table" and point.i == instanceID then
                    local _, mx, my = I.mapPos(point.i, point.x, point.y, mapID)
                    if I.inside(mx, my) then
                        local iconKind = I.iconKind(kind, point)
                        entry.list[#entry.list + 1] = { kind = kind, point = point, x = mx, y = my,
                            iconKind = iconKind, iconKey = I.iconKey(kind, point, iconKind) }
                        entry.counts[kind] = entry.counts[kind] + 1
                        entry.total = entry.total + 1
                    end
                end
            end
        end
    end
    entry.continent = entry.total > I.LIMIT
    I.cache[mapID] = entry
    return entry
end

function I.readGraveyards(mapID)
    if type(C_DeathInfo) ~= "table" or type(C_DeathInfo.GetGraveyardsForMap) ~= "function" then
        return nil, "missing"
    end
    local ok, result = pcall(C_DeathInfo.GetGraveyardsForMap, mapID)
    if not ok then
        I.remember(result)
        return nil, "error"
    end
    if type(result) ~= "table" or I.isSecretTable(result) then
        return nil, "empty"
    end
    local list = {}
    for index = 1, #result do
        local info = result[index]
        if type(info) == "table" and not I.isSecretTable(info) then
            local x, y = I.vectorXY(info.position)
            if I.inside(x, y) then
                list[#list + 1] = { kind = "graveyards", api = true, mapID = mapID, x = x, y = y,
                    iconKind = "graveyard", iconKey = "graveyard", point = { graveyardID = I.numberOrNil(info.graveyardID) } }
            end
        end
    end
    if #list == 0 then
        return nil, "empty"
    end
    return list, "api"
end

function I.graveyards(mapID)
    local now = I.now()
    local cached = I.graveCache[mapID]
    if cached and now - cached.time < I.GRAVE_TTL and now >= cached.time then
        return cached
    end
    local list, status = I.readGraveyards(mapID)
    cached = { time = now, list = list, status = status }
    I.graveCache[mapID] = cached
    local learner = ns.graveyards
    if list and type(learner) == "table" and type(learner.fromApi) == "function" then
        local ok, err = pcall(learner.fromApi, mapID, list)
        if not ok then
            I.remember(err)
        end
    end
    return cached
end

function I.graveWorld(item, mapID)
    local i, x, y = I.itemWorld(item, mapID)
    if not i then
        return nil
    end
    return { i = i, x = x, y = y }
end

function I.graveNear(list, world)
    if not world then
        return false
    end
    local merge = I.GRAVE_MERGE * I.GRAVE_MERGE
    for index = 1, #list do
        local other = list[index]
        if other.i == world.i then
            local dx, dy = other.x - world.x, other.y - world.y
            if dx * dx + dy * dy <= merge then
                return true
            end
        end
    end
    return false
end

function I.learnedGraves(mapID, instanceID)
    local learner = ns.graveyards
    if not instanceID or type(learner) ~= "table" or type(learner.items) ~= "function" then
        return I.EMPTY
    end
    local ok, list = pcall(learner.items, mapID, instanceID)
    if not ok then
        I.remember(list)
        return I.EMPTY
    end
    if type(list) ~= "table" then
        return I.EMPTY
    end
    return list
end

function I.items(mapID)
    local db = I.db()
    local entry = I.mapEntries(mapID)
    local graves = I.graveyards(mapID)
    local out = {}
    local shown = {}
    for index = 1, #entry.list do
        local item = entry.list[index]
        if db[I.SWITCH[item.kind]] then
            if item.kind ~= "graveyards" then
                out[#out + 1] = item
            elseif not graves.list and not entry.continent then
                local world = I.graveWorld(item, mapID)
                if not I.graveNear(shown, world) then
                    out[#out + 1] = item
                    shown[#shown + 1] = world
                end
            end
        end
    end
    if graves.list and db.poiGraveyards then
        for index = 1, #graves.list do
            out[#out + 1] = graves.list[index]
        end
    elseif db.poiGraveyards and not entry.continent then
        local learned = I.learnedGraves(mapID, entry.instanceID)
        local added = 0
        for index = 1, #learned do
            local item = learned[index]
            local world = I.graveWorld(item, mapID)
            if added < I.LIMIT and world and not I.graveNear(shown, world) then
                out[#out + 1] = item
                shown[#shown + 1] = world
                added = added + 1
            end
        end
    end
    return out, entry, graves
end

function I.size()
    local value = I.numberOrNil(I.db().poiSize)
    if not value or value < I.SIZE_MIN or value > I.SIZE_MAX then
        return I.SIZE_DEFAULT
    end
    return value
end

function I.graveSize()
    local value = I.numberOrNil(I.db().graveyardSize)
    if not value or value < I.GRAVE_MIN or value > I.GRAVE_MAX then
        return I.GRAVE_DEFAULT
    end
    return value
end

function I.zoomFactor()
    if type(WorldMapFrame) ~= "table" or type(WorldMapFrame.GetCanvasZoomPercent) ~= "function" then
        return 1
    end
    local ok, value = pcall(WorldMapFrame.GetCanvasZoomPercent, WorldMapFrame)
    value = ok and I.numberOrNil(value) or nil
    if not value then
        return 1
    end
    return 1 + I.ZOOM_GROW * math.max(0, math.min(1, value))
end

function I.isDot(item)
    return type(item) == "table" and item.kind == "graveyards"
end

function I.baseSize(item)
    if item and item.kind == "dungeons" then
        return I.INSTANCE_SIZE
    end
    if I.isDot(item) then
        return I.graveSize()
    end
    return I.size()
end

function I.mapID()
    if type(WorldMapFrame) ~= "table" then
        return nil
    end
    return I.numberOrNil(I.call(WorldMapFrame, "GetMapID"))
end

function I.canvas()
    if type(WorldMapFrame) ~= "table" then
        return nil
    end
    local canvas = I.call(WorldMapFrame, "GetCanvas")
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

function I.viewport(canvas)
    if canvas and type(ns.mapViewport) == "function" then
        local ok, frame = pcall(ns.mapViewport, canvas)
        if ok and type(frame) == "table" then
            return frame
        end
    end
    return nil
end

function I.dungeonApiName(point)
    local name = I.mapName(I.numberOrNil(point.map))
    local journal = I.numberOrNil(point.journal)
    if not name and journal and type(EJ_GetInstanceInfo) == "function" then
        local ok, value = pcall(EJ_GetInstanceInfo, journal)
        if ok then
            name = I.stringOrNil(value)
        end
    end
    local instance = I.numberOrNil(point.instance)
    if not name and instance and type(GetRealZoneText) == "function" then
        name = I.stringOrNil(I.pcallValue(GetRealZoneText, instance))
    end
    return name
end

function I.dataName(entry, apiName)
    if type(ns.dataName) ~= "function" then
        local name = apiName
        if type(apiName) == "function" then
            name = I.pcallValue(apiName)
        end
        return I.stringOrNil(name) or (type(entry) == "table" and I.stringOrNil(entry.name)) or nil
    end
    return I.stringOrNil(I.pcallValue(ns.dataName, entry, apiName))
end

function I.ownName(entry)
    if type(entry) ~= "table" or I.isSecretTable(entry) then
        return nil
    end
    if ns.activeLanguage == "de" then
        return I.stringOrNil(entry.name)
    end
    return I.stringOrNil(entry.en)
end

function I.dungeonName(point)
    return I.dataName(point, function() return I.dungeonApiName(point) end) or L.POI_KIND_DUNGEON
end

function I.targets(point)
    local to = point.to
    if type(to) ~= "table" or I.isSecretTable(to) then
        return I.EMPTY
    end
    if type(to[1]) == "table" then
        return to
    end
    return { to }
end

function I.targetZones(point)
    local zones = {}
    local seen = {}
    local targets = I.targets(point)
    for index = 1, #targets do
        local target = targets[index]
        local entry
        if type(target) == "table" and not I.isSecretTable(target) then
            entry = { name = target.zone, en = target.en }
        end
        local zone = I.dataName(entry, function() return I.zoneOfWorld(target) end)
        if zone and not seen[zone] then
            seen[zone] = true
            zones[#zones + 1] = zone
        end
    end
    return zones
end

function I.transportName(item)
    local point = item.point
    local label = I.kindLabel(item.iconKind)
    local zones = I.targetZones(point)
    if #zones > 0 then
        return string.format(L.POI_TRANSPORT_TO, label, table.concat(zones, " / "))
    end
    local name = I.dataName(point)
    if name then
        return string.format(L.POI_TRANSPORT_AT, label, name)
    end
    return label
end

function I.graveyardName(item, mapID)
    local zone = I.zoneAt(item.mapID or mapID, item.x, item.y)
    if zone then
        return string.format(L.POI_GRAVEYARD_NAME, zone)
    end
    return L.POI_KIND_GRAVEYARD
end

function I.itemName(item, mapID)
    if item.kind == "dungeons" then
        return I.dungeonName(item.point)
    elseif item.kind == "transports" then
        return I.transportName(item)
    end
    return I.graveyardName(item, mapID)
end

function I.displayName(item, mapID)
    if item.kind == "dungeons" then
        return I.dungeonName(item.point)
    elseif item.kind == "transports" then
        return I.ownName(item.point)
            or I.dataName(item.point, function() return I.zoneAt(item.mapID or mapID, item.x, item.y) end)
            or I.kindLabel(item.iconKind)
    end
    return I.graveyardName(item, mapID)
end

function I.itemWorld(item, mapID)
    local point = item.point
    if not item.api and type(point) == "table" then
        local i, x, y = I.numberOrNil(point.i), I.numberOrNil(point.x), I.numberOrNil(point.y)
        if i and x and y then
            return i, x, y
        end
    end
    return I.worldPos(item.mapID or mapID, item.x, item.y)
end

function I.instanceMap(item)
    if item.kind ~= "dungeons" then
        return nil
    end
    return I.numberOrNil(item.point.map)
end

function I.instanceData(item)
    if item.kind ~= "dungeons" then
        return nil
    end
    local instance = I.numberOrNil(item.point.instance)
    local maps = ns.instanceMaps
    if not instance or type(maps) ~= "table" or type(maps.has) ~= "function" then
        return nil
    end
    local ok, present = pcall(maps.has, instance)
    if ok and present == true then
        return instance
    end
    return nil
end

function I.levelRange(point)
    if type(point) ~= "table" or I.isSecretTable(point) then
        return nil
    end
    local lmin, lmax = I.numberOrNil(point.lmin), I.numberOrNil(point.lmax)
    if not lmin and not lmax then
        return nil
    end
    lmin = lmin or lmax
    lmax = lmax or lmin
    if lmin > lmax then
        lmin, lmax = lmax, lmin
    end
    return lmin, lmax
end

function I.levelText(point)
    local lmin, lmax = I.levelRange(point)
    if not lmin then
        return nil
    end
    if lmin == lmax then
        return string.format(L.POI_LEVEL_ONE, lmin)
    end
    return string.format(L.POI_LEVEL_RANGE, lmin, lmax)
end

function I.dungeonPoint(instanceID)
    instanceID = I.numberOrNil(instanceID)
    if not instanceID then
        return nil
    end
    local list = I.list("dungeons")
    for index = 1, #list do
        local point = list[index]
        if type(point) == "table" and not I.isSecretTable(point) and I.numberOrNil(point.instance) == instanceID
            and I.levelRange(point) then
            return point
        end
    end
    return nil
end

function I.dungeonLevelText(instanceID)
    return I.levelText(I.dungeonPoint(instanceID))
end

function I.dungeonLevelRange(instanceID)
    return I.levelRange(I.dungeonPoint(instanceID))
end

ns.dungeonLevelText = I.dungeonLevelText
ns.dungeonLevelRange = I.dungeonLevelRange

function I.hint(left, right)
    local tip = ns.tip()
    if type(tip) ~= "table" then
        return
    end
    local gold = I.TIP_GOLD
    if type(tip.AddDoubleLine) == "function"
        and pcall(tip.AddDoubleLine, tip, left, right, gold[1], gold[2], gold[3], 1, 1, 1) then
        return
    end
    tip:AddLine(left .. ": " .. right, gold[1], gold[2], gold[3])
end

function I.pinEnter(pin)
    local tip = ns.tip()
    local item = pin.item
    if type(tip) ~= "table" or not item then
        return
    end
    ns.mapTooltipOwner(pin)
    tip:AddLine(I.displayName(item, pin.mapID), 1, 1, 1)
    tip:AddLine(I.typeLabel(item.iconKind), I.TIP_GRAY[1], I.TIP_GRAY[2], I.TIP_GRAY[3])
    if item.kind == "graveyards" and not item.api then
        tip:AddLine(item.learned and L.POI_SRC_LEARNED or L.POI_SRC_DATA, I.TIP_GRAY[1], I.TIP_GRAY[2],
            I.TIP_GRAY[3])
    end
    if item.kind == "dungeons" then
        local level = I.levelText(item.point)
        if level then
            tip:AddLine(level, I.TIP_GOLD[1], I.TIP_GOLD[2], I.TIP_GOLD[3])
        end
    end
    if item.kind == "transports" then
        local zones = I.targetZones(item.point)
        for index = 1, #zones do
            tip:AddLine(zones[index], I.TIP_GOLD[1], I.TIP_GOLD[2], I.TIP_GOLD[3])
        end
    end
    tip:AddLine(" ")
    if type(ns.waypoints) == "table" and type(ns.waypoints.set) == "function" then
        I.hint(L.POI_TIP_LEFT, pin.active and L.POI_TIP_REMOVE or L.POI_TIP_SET)
    end
    if type(ns.waypoints) == "table" and type(ns.waypoints.ownPinMiddle) == "function" then
        I.hint(L.TIP_MIDDLE, L.TIP_MIDDLE_SET)
    end
    if I.instanceData(item) or I.instanceMap(item) then
        I.hint(L.POI_TIP_RIGHT, L.POI_TIP_INSTMAP)
    end
    tip:Show()
end

function I.hideTooltip()
    local tip = ns.tip()
    if type(tip) == "table" then
        pcall(tip.Hide, tip)
    end
end

function I.ctrlDown()
    if type(IsControlKeyDown) ~= "function" then
        return false
    end
    local ok, value = pcall(IsControlKeyDown)
    return ok and not I.isSecret(value) and value and true or false
end

function I.click(pin, button)
    local item = pin.item
    if not item then
        return
    end
    if button == "LeftButton" then
        local waypoints = ns.waypoints
        if type(waypoints) ~= "table" or type(waypoints.set) ~= "function" then
            return
        end
        local ctrl = I.ctrlDown()
        if pin.active and not ctrl and type(waypoints.clear) == "function" then
            waypoints.clear()
            return
        end
        local i, x, y = I.itemWorld(item, pin.mapID)
        if not i then
            return
        end
        local point = { i = i, x = x, y = y, title = I.itemName(item, pin.mapID), mapID = pin.mapID }
        if ctrl and type(waypoints.ownPinClick) == "function" then
            waypoints.ownPinClick(point, "poi", "ctrl")
        else
            waypoints.set(point)
        end
    elseif button == "MiddleButton" then
        local waypoints = ns.waypoints
        if type(waypoints) ~= "table" or type(waypoints.ownPinMiddle) ~= "function" then
            return
        end
        local i, x, y = I.itemWorld(item, pin.mapID)
        if not i then
            return
        end
        waypoints.ownPinMiddle({ i = i, x = x, y = y, title = I.itemName(item, pin.mapID), mapID = pin.mapID }, "poi")
    elseif button == "RightButton" and item.kind == "dungeons" then
        local instance = I.instanceData(item)
        if instance then
            local ok, err = pcall(ns.instanceMaps.open, instance)
            if not ok then
                I.remember(err)
            end
            return
        end
        local map = I.instanceMap(item)
        if not map then
            I.say(L.POI_NO_INSTANCE_MAP)
            return
        end
        if type(ns.gamepadSafe) == "function" and ns.gamepadSafe() then
            I.say(L.GAMEPAD_SWITCH_HINT)
        elseif type(WorldMapFrame) == "table" and type(WorldMapFrame.SetMapID) == "function" then
            local ok, err = pcall(WorldMapFrame.SetMapID, WorldMapFrame, map)
            if not ok then
                I.remember(err)
            end
        end
    end
end

function I.addProvider(fn)
    if type(fn) ~= "function" then
        return false
    end
    for index = 1, #I.providers do
        if I.providers[index] == fn then
            return true
        end
    end
    I.providers[#I.providers + 1] = fn
    I.refresh()
    return true
end

function I.refresh()
    I.providerGen = I.providerGen + 1
    I.sig = {}
    I.rebuildSafe()
end

function I.questsOn()
    return I.db().poiQuests ~= false
end

function I.readExtra(raw)
    if type(raw) ~= "table" or I.isSecretTable(raw) then
        return nil
    end
    local x, y = I.numberOrNil(raw.x), I.numberOrNil(raw.y)
    if not I.inside(x, y) then
        return nil
    end
    local size = I.numberOrNil(raw.size)
    if size then
        size = math.max(I.SIZE_MIN, math.min(I.SIZE_MAX, size))
    end
    return { raw = raw, x = x, y = y, size = size or I.size() }
end

function I.extraItems(mapID)
    local out = {}
    if #I.providers == 0 or not I.questsOn() then
        return out
    end
    for index = 1, #I.providers do
        local ok, list = pcall(I.providers[index], mapID)
        if not ok then
            I.providerErrors = I.providerErrors + 1
            I.remember(list)
        elseif type(list) == "table" and not I.isSecretTable(list) then
            for position = 1, #list do
                if #out >= I.LIMIT then
                    break
                end
                local item = I.readExtra(list[position])
                if item then
                    out[#out + 1] = item
                end
            end
        end
    end
    return out
end

function I.applyExtraIcon(pin, raw)
    local icon = raw.icon
    local stamp = tostring(icon) .. (raw.atlas and ":a" or ":f")
    if pin.iconStamp == stamp then
        return
    end
    pin.iconStamp = stamp
    local texture = pin.texture
    if raw.atlas and type(icon) == "string" and I.try(texture, "SetAtlas", icon) then
        I.try(texture, "SetVertexColor", 1, 1, 1)
        return
    end
    if (type(icon) == "string" or type(icon) == "number") and I.try(texture, "SetTexture", icon) then
        I.try(texture, "SetTexCoord", 0, 1, 0, 1)
        I.try(texture, "SetVertexColor", 1, 1, 1)
        return
    end
    I.try(texture, "SetColorTexture", I.TIP_GOLD[1], I.TIP_GOLD[2], I.TIP_GOLD[3], 1)
end

function I.extraEnter(pin)
    local tip = ns.tip()
    local raw = pin.item
    if type(tip) ~= "table" or not raw then
        return
    end
    ns.mapTooltipOwner(pin)
    local title = I.stringOrNil(raw.title) or I.stringOrNil(raw.label)
    if title then
        tip:AddLine(title, 1, 1, 1)
    end
    local lines = type(raw.lines) == "table" and not I.isSecretTable(raw.lines) and raw.lines or I.EMPTY
    for index = 1, #lines do
        local line = lines[index]
        if type(line) == "string" then
            tip:AddLine(line, I.TIP_GOLD[1], I.TIP_GOLD[2], I.TIP_GOLD[3], true)
        elseif type(line) == "table" and type(line[1]) == "string" then
            tip:AddLine(line[1], I.numberOrNil(line[2]) or 1, I.numberOrNil(line[3]) or 1,
                I.numberOrNil(line[4]) or 1, true)
        end
    end
    tip:Show()
end

function I.extraMark(pin, raw, kind)
    local waypoints = ns.waypoints
    if type(waypoints) ~= "table" or type(waypoints.ownPinAt) ~= "function" then
        return false
    end
    I.hideTooltip()
    waypoints.ownPinAt(pin.mapID, pin.mapX, pin.mapY, I.stringOrNil(raw.title) or I.stringOrNil(raw.label), "poi",
        kind)
    return true
end

function I.extraClick(pin, button)
    local raw = pin.item
    if not raw then
        return
    end
    if button == "MiddleButton" then
        I.extraMark(pin, raw, "middle")
        return
    end
    if button == "LeftButton" and I.ctrlDown() then
        I.extraMark(pin, raw, "ctrl")
        return
    end
    local fn = raw.onClick
    if type(fn) ~= "function" then
        return
    end
    I.hideTooltip()
    local ok, err = pcall(fn, pin, raw, button)
    if not ok then
        I.remember(err)
    end
end

function I.createExtraPin(viewport)
    local pin = CreateFrame("Frame", nil, viewport)
    pin.ring = pin:CreateTexture(nil, "BACKGROUND")
    pin.ring:SetAllPoints(pin)
    pin.ring:Hide()
    pin.texture = pin:CreateTexture(nil, "ARTWORK")
    pin.texture:SetPoint("CENTER", pin, "CENTER", 0, 0)
    pin:EnableMouse(true)
    pin.ownClicks = true
    ns.hoverRegister(pin, I.safe(I.extraEnter), I.safe(I.hideTooltip))
    pin:SetScript("OnMouseUp", I.safe(I.extraClick))
    pin:Hide()
    return pin
end

function I.acquireExtra(index, viewport)
    local pin = I.extraPins[index]
    if not pin then
        local ok, created = pcall(I.createExtraPin, viewport)
        if not ok or type(created) ~= "table" then
            return nil
        end
        pin = created
        I.extraPins[index] = pin
    elseif I.call(pin, "GetParent") ~= viewport then
        I.try(pin, "SetParent", viewport)
    end
    return pin
end

function I.hideExtraFrom(first)
    for index = first, #I.extraPins do
        local pin = I.extraPins[index]
        pin.mapActive = false
        pin.active = false
        pin.item = nil
        I.try(pin, "Hide")
    end
end

function I.drawExtras(mapID, viewport, factor)
    local items = I.extraItems(mapID)
    local used = 0
    for index = 1, #items do
        local item = items[index]
        local pin = I.acquireExtra(used + 1, viewport)
        if pin then
            used = used + 1
            pin.item = item.raw
            pin.extraSize = item.size
            pin.mapID = mapID
            pin.key = item.raw.key
            pin.active = false
            I.applyExtraIcon(pin, item.raw)
            pin.mapX, pin.mapY, pin.mapActive = item.x, item.y, true
            if type(ns.mapLayerPin) == "function" then
                pcall(ns.mapLayerPin, pin, viewport, I.LEVEL)
            end
            I.layoutPin(pin, factor)
            I.placeFresh(pin)
        end
    end
    I.hideExtraFrom(used + 1)
    I.extraUsed = used
    return used
end

function I.createPin(viewport)
    local pin = CreateFrame("Frame", nil, viewport)
    pin.ring = pin:CreateTexture(nil, "BACKGROUND")
    pin.ring:SetAllPoints(pin)
    pin.ring:Hide()
    pin.texture = pin:CreateTexture(nil, "ARTWORK")
    pin.texture:SetPoint("CENTER", pin, "CENTER", 0, 0)
    pin:EnableMouse(true)
    pin.ownClicks = true
    ns.hoverRegister(pin, I.safe(I.pinEnter), I.safe(I.hideTooltip))
    pin:SetScript("OnMouseUp", I.safe(I.click))
    pin:Hide()
    return pin
end

function I.acquire(index, viewport)
    local pin = I.pins[index]
    if not pin then
        local ok, created = pcall(I.createPin, viewport)
        if not ok or type(created) ~= "table" then
            return nil
        end
        pin = created
        I.pins[index] = pin
    elseif I.call(pin, "GetParent") ~= viewport then
        I.try(pin, "SetParent", viewport)
    end
    return pin
end

function I.hideFrom(first)
    for index = first, #I.pins do
        local pin = I.pins[index]
        pin.mapActive = false
        pin.active = false
        pin.item = nil
        I.try(pin, "Hide")
    end
end

function I.hideAll()
    I.hideFrom(1)
    I.hideExtraFrom(1)
    I.extraUsed = 0
    I.used = 0
    I.sig = {}
    I.info.drawn = 0
end

function I.placeFresh(pin)
    if type(ns.mapPlacePin) == "function" then
        ns.mapPlacePin(pin, true)
    else
        pin:Hide()
    end
end

function I.activeTargets()
    local list = {}
    local waypoints = ns.waypoints
    if type(waypoints) ~= "table" then
        return list
    end
    for _, name in ipairs({ "get", "gameWaypoint" }) do
        if type(waypoints[name]) == "function" then
            local point = I.pcallValue(waypoints[name])
            if type(point) == "table" and not I.isSecretTable(point) then
                local i, x, y = I.numberOrNil(point.i), I.numberOrNil(point.x), I.numberOrNil(point.y)
                if i and x and y then
                    list[#list + 1] = { i = i, x = x, y = y }
                end
            end
        end
    end
    return list
end

function I.targetsKey(targets)
    local parts = {}
    for index = 1, #targets do
        local t = targets[index]
        parts[#parts + 1] = string.format("%.0f:%.1f:%.1f", t.i, t.x, t.y)
    end
    return table.concat(parts, "|")
end

function I.isActive(item, mapID, targets)
    if #targets == 0 then
        return false
    end
    local i, x, y = I.itemWorld(item, mapID)
    if not i then
        return false
    end
    for index = 1, #targets do
        local t = targets[index]
        if t.i == i then
            local dx, dy = t.x - x, t.y - y
            if dx * dx + dy * dy < I.NEAR * I.NEAR then
                return true
            end
        end
    end
    return false
end

function I.layoutPin(pin, factor)
    local size = (pin.extraSize or I.baseSize(pin.item)) * factor
    local dot = not pin.extraSize and I.isDot(pin.item)
    local ring = pin.active and I.resolveRing()
    if ring then
        local outer = math.max(size, I.RING_MIN)
        local inner = outer * I.RING_INNER
        if dot then
            inner = math.min(inner, size)
        end
        if pin.ringAtlas ~= ring then
            I.try(pin.ring, "SetAtlas", ring)
            pin.ringAtlas = ring
        end
        pin:SetSize(outer, outer)
        pin.texture:SetSize(inner, inner)
        pin.ring:Show()
    elseif dot then
        local hit = math.max(size, I.HIT_MIN)
        pin:SetSize(hit, hit)
        pin.texture:SetSize(size, size)
        pin.ring:Hide()
    else
        pin:SetSize(size, size)
        pin.texture:SetSize(size, size)
        pin.ring:Hide()
    end
    pin.layoutFactor = factor
end

function I.signature(mapID, viewport, graves, targets)
    local db = I.db()
    return { mapID, viewport, I.data(), graves, db.poiTransports and true or false,
        db.poiDungeons and true or false, db.poiGraveyards and true or false, I.size(), I.targetsKey(targets),
        db.poiQuests ~= false, I.providerGen }
end

function I.sameSig(a, b)
    for index = 1, 11 do
        if a[index] ~= b[index] then
            return false
        end
    end
    return true
end

function I.rebuild()
    if not I.frameShown(WorldMapFrame) then
        I.hideAll()
        return
    end
    local mapID = I.mapID()
    local viewport = I.viewport(I.canvas())
    if not mapID or not viewport then
        I.hideAll()
        return
    end
    local graves = I.graveyards(mapID)
    local targets = I.activeTargets()
    local sig = I.signature(mapID, viewport, graves, targets)
    if I.sameSig(sig, I.sig) then
        return
    end
    I.sig = sig
    local items, entry = I.items(mapID)
    local factor = I.zoomFactor()
    local used = 0
    for index = 1, #items do
        local item = items[index]
        local pin = I.acquire(used + 1, viewport)
        if pin then
            used = used + 1
            pin.item = item
            pin.mapID = mapID
            if pin.iconKey ~= item.iconKey then
                I.applyIcon(pin.texture, item.iconKey)
                pin.iconKey = item.iconKey
            end
            pin.active = I.isActive(item, mapID, targets)
            pin.mapX, pin.mapY, pin.mapActive = item.x, item.y, true
            if type(ns.mapLayerPin) == "function" then
                pcall(ns.mapLayerPin, pin, viewport, I.LEVEL)
            end
            I.layoutPin(pin, factor)
            I.placeFresh(pin)
        end
    end
    I.hideFrom(used + 1)
    I.used = used
    local extras = I.drawExtras(mapID, viewport, factor)
    I.info = { drawn = used, extras = extras, mapID = mapID, instanceID = entry.instanceID,
        continent = entry.continent }
end

function I.rebuildSafe()
    if (type(ns.mapQuiet) == "function" and ns.mapQuiet("pins"))
        or (type(ns.overlaysSuppressed) == "function" and ns.overlaysSuppressed() == true) then
        pcall(I.hideAll)
        I.sig = {}
        return
    end
    local ok, err = pcall(I.rebuild)
    if not ok then
        I.remember(err)
        I.sig = {}
    end
end

function I.reposition()
    if type(ns.mapPlacePin) ~= "function" then
        return
    end
    local factor = I.zoomFactor()
    for index = 1, I.used do
        local pin = I.pins[index]
        if pin.layoutFactor ~= factor then
            I.layoutPin(pin, factor)
        end
        ns.mapPlacePin(pin)
    end
    for index = 1, I.extraUsed do
        local pin = I.extraPins[index]
        if pin.layoutFactor ~= factor then
            I.layoutPin(pin, factor)
        end
        ns.mapPlacePin(pin)
    end
end

function I.relayer()
    if type(ns.mapLayerPin) ~= "function" then
        return
    end
    local viewport = I.viewport(I.canvas())
    if not viewport then
        return
    end
    for index = 1, I.used do
        local pin = I.pins[index]
        if pin.mapActive then
            pcall(ns.mapLayerPin, pin, viewport, I.LEVEL)
        end
    end
    for index = 1, I.extraUsed do
        local pin = I.extraPins[index]
        if pin.mapActive then
            pcall(ns.mapLayerPin, pin, viewport, I.LEVEL)
        end
    end
end

function I.invalidate()
    I.cache = {}
    I.graveCache = {}
    I.instanceCache = {}
    I.iconCache = {}
    I.ringSource = nil
    I.sig = {}
end

function I.settingsChanged()
    I.sig = {}
    I.rebuildSafe()
end

function I.register()
    if I.registered or type(ns.mapDriverRegister) ~= "function" then
        return
    end
    ns.mapDriverRegister({ name = "poi", rebuild = I.rebuildSafe, reposition = I.reposition, hide = I.hideAll,
        relayer = I.relayer })
    I.registered = true
end

function I.stateWord(value)
    return value and L.STATE_ON or L.STATE_OFF
end

function I.stateText()
    local db = I.db()
    return string.format(L.POI_STATE, I.stateWord(db.poiTransports), I.stateWord(db.poiDungeons),
        I.stateWord(db.poiGraveyards), I.dataText())
end

function I.graveText(graves)
    if graves.list then
        return string.format(L.POI_DBG_GRAVE_API, #graves.list)
    end
    return L.POI_DBG_GRAVE_NONE
end

function I.learnedDebug(mapID, instanceID)
    local learner = ns.graveyards
    if type(learner) ~= "table" or type(learner.debugLines) ~= "function" then
        return
    end
    local ok, lines = pcall(learner.debugLines, mapID, instanceID)
    if not ok then
        I.remember(lines)
        return
    end
    for index = 1, #lines do
        I.say(lines[index])
    end
end

function I.debug()
    I.say(string.format(L.POI_DBG_DATA, I.dataText(), #I.list("transports"), #I.list("dungeons"),
        #I.list("graveyards")))
    local mapID = I.mapID()
    if not mapID and type(C_Map) == "table" and type(C_Map.GetBestMapForUnit) == "function" then
        mapID = I.numberOrNil(I.pcallValue(C_Map.GetBestMapForUnit, "player"))
    end
    if mapID then
        local entry = I.mapEntries(mapID)
        local graves = I.graveyards(mapID)
        I.say(string.format(L.POI_DBG_MAP, tostring(mapID), tostring(entry.instanceID or "-"),
            entry.counts.transports, entry.counts.dungeons, entry.counts.graveyards, entry.total,
            entry.continent and L.POI_DBG_CONTINENT or ""))
        if graves.list then
            I.say(I.graveText(graves))
        elseif entry.counts.graveyards > 0 then
            I.say(string.format(L.POI_DBG_GRAVE_STATIC, entry.counts.graveyards))
        else
            I.say(L.POI_DBG_GRAVE_NONE)
        end
        I.learnedDebug(mapID, entry.instanceID)
    else
        I.say(L.POI_DBG_NOMAP)
        I.learnedDebug(nil, nil)
    end
    I.say(string.format(L.POI_DBG_DRAWN, I.info.drawn or 0))
    for index = 1, #I.ICON_ORDER do
        local iconKey = I.ICON_ORDER[index]
        I.say(string.format(L.POI_DBG_ICON, I.iconLabel(iconKey), I.sourceText(iconKey)))
    end
    local ring = I.resolveRing()
    I.say(string.format(L.POI_DBG_RING, ring and string.format(L.POI_DBG_ATLAS, ring) or L.POI_NONE))
    I.say(string.format(L.POI_DBG_ERROR, I.lastError or L.POI_NONE))
end

function I.setKind(kind, value)
    local db = I.db()
    if db == I.EMPTY then
        return
    end
    local key = I.SWITCH[kind]
    if value == nil then
        value = not db[key]
    end
    db[key] = value and true or false
    I.say(string.format(L.POI_CMD_SET, L[I.OPT_KEYS[kind]], I.stateWord(db[key])))
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, I.VARS[kind])
    end
end

function I.command(args)
    if type(args) ~= "table" then
        args = {}
    end
    local first = type(args[1]) == "string" and string.lower(args[1]) or nil
    local second = type(args[2]) == "string" and string.lower(args[2]) or nil
    if not first then
        I.say(I.stateText())
        return
    end
    if first == "debug" then
        I.debug()
        return
    end
    local value
    if first == "on" or first == "off" then
        value = first == "on"
        for _, kind in ipairs(I.KINDS) do
            I.setKind(kind, value)
        end
        I.settingsChanged()
        return
    end
    local kind = I.WORDS[first]
    if second == "on" then
        value = true
    elseif second == "off" then
        value = false
    elseif second ~= nil then
        kind = nil
    end
    if not kind then
        I.say(L.POI_CMD_INVALID)
        return
    end
    I.setKind(kind, value)
    I.settingsChanged()
end

function I.onEvent(event, ...)
    if I.isSecret(event) or type(event) ~= "string" then
        return
    end
    I.register()
end

pcall(I.register)

pcall(function()
    local events = CreateFrame("Frame")
    events:SetScript("OnEvent", function(_, event, ...)
        local ok, err = pcall(I.onEvent, event, ...)
        if not ok then
            I.remember(err)
        end
    end)
    for _, name in ipairs({ "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD" }) do
        pcall(events.RegisterEvent, events, name)
    end
    I.eventFrame = events
end)

pcall(function()
    local pending = ns.instanceQuestsPending
    if type(pending) ~= "table" then
        return
    end
    ns.instanceQuestsPending = nil
    for index = 1, #pending do
        if type(pending[index]) == "function" then
            pcall(pending[index])
        end
    end
end)
