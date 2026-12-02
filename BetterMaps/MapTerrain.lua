local ADDON, ns = ...
local L = ns.L

local T = {}
ns.mapTerrain = T

T.MODES = { off = true, zoom = true, always = true, only = true }
T.ALIASES = { aus = "off", immer = "always", on = "always", an = "always", nur = "only", solo = "only" }
T.ORDER = { "off", "zoom", "always", "only" }
T.TOGGLE_WORDS = { toggle = true, umschalten = true }
T.DEFAULT = "zoom"
T.TILE = 1600 / 3
T.GRID = 64
T.CENTER = 32
T.MAX_TILES = 1200
T.POOL_MAX = 2600
T.HOLDER = "BetterMapsPreload"
T.HOLDER_SIZE = 2
T.PRELOAD_ALPHA = 0.02
T.PRELOAD_GRACE = 1
T.PRELOAD_STALL = 20
T.PROGRESS_GAP = 0.25
T.PROGRESS_Y = 8
T.PROGRESS_WIDTH = 600
T.PROGRESS_HEIGHT = 20
T.STRIP_LIMIT = 600
T.PART_KEY = 4096
T.CONTINENT_TYPE = 2
T.FULL_RECT = { x0 = 0, x1 = 1, y0 = 0, y1 = 1 }
T.ONLY_COLOR = { 18 / 255, 36 / 255, 50 / 255 }
T.BUTTON_SIZE = 26
T.BUTTON_DISC = 23
T.BUTTON_ICON = 19
T.BUTTON_LEVEL = 5000
T.BUTTON_X = 6
T.BUTTON_Y = 6
T.BUTTON_MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
T.BUTTON_HIGHLIGHT = "Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight"
T.BUTTON_ICONS = {
    off = { "Interface\\Icons\\INV_Misc_Map_01" },
    zoom = { "Interface\\Icons\\INV_Misc_Spyglass_03", "Interface\\Icons\\INV_Misc_Spyglass_02",
        "Interface\\Icons\\INV_Misc_Map02" },
    only = { "Interface\\Icons\\INV_Misc_Map02" },
    always = { "Interface\\Icons\\INV_Misc_Map02" },
}
T.CYCLE = { "off", "zoom", "only" }
T.LEGEND_MODES = { "off", "zoom", "only", "always" }
T.LEGEND_SECONDS = 2.5
T.LEGEND_LINGER = 0.4
T.LEGEND_ROW = 20
T.LEGEND_ICON = 16
T.LEGEND_DOT = 6
T.LEGEND_PAD = 4
T.LEGEND_GAP = 4
T.LEGEND_DOT_X = 5
T.LEGEND_ICON_X = 14
T.LEGEND_TEXT_X = 34
T.LEGEND_EXTRA = 40
T.LEGEND_MAX_WIDTH = 260
T.LEGEND_ALPHA = 0.92
T.LEGEND_ACTIVE_COLOR = { 1, 1, 1 }
T.LEGEND_IDLE_COLOR = { 0.6, 0.6, 0.6 }
T.LEGEND_HOVER_ALPHA = 0.12
T.BUTTON_RING_COLOR = { 0.78, 0.62, 0.24 }
T.BUTTON_DISC_COLOR = { 0.06, 0.06, 0.06 }
T.MARGIN = 1
T.FALLBACK_MARGIN = 3
T.BUDGET_PER_FRAME = 200
T.VIEW_GAP = 0.15
T.LEVEL_GAP = 0.25
T.VIEW_SIZE = 10
T.TOLERANCE = 0.01
T.CHECKS = { { 0.5, 0.5 }, { 0.25, 0.75 } }
T.REBUILD_GAP = 0.05
T.PAUSE = 2
T.FADE = 0.3
T.FALLBACK_LEVEL = 5
T.SCALE_EPSILON = 0.0001
T.EXPLORATION = "MapExplorationPinTemplate"
T.FILTER = "TRILINEAR"
T.EMPTY = {}
T.SIG_SIZE = 10
T.BACKDROP_COLOR = { 0.098, 0.192, 0.263 }
T.BACKDROP_DEFAULT = 100
T.ALPHA_DEFAULT = 100
T.ALPHA_MIN = 20
T.EDGE_SHARE = 0.25
T.MAX_STRIPS = 600
T.MASK_FOLDER = "Interface\\AddOns\\%s\\Masks\\%d_%d_%d.tga"
T.MASK_ADDON = "BetterMaps"
T.EMBED_FOLDER = "Interface\\AddOns\\%s\\Tiles\\%s.tga"
T.LEVEL_FOLLOWERS = { { "mapExplore", "syncLevel" }, { "mapLabels", "applyLevel" }, { "caveMaps", "syncLevel" } }
T.SIDES = {
    { name = "left", dx = -1, dy = 0, orientation = "HORIZONTAL", outerFirst = true },
    { name = "right", dx = 1, dy = 0, orientation = "HORIZONTAL", outerFirst = false },
    { name = "top", dx = 0, dy = -1, orientation = "VERTICAL", outerFirst = false },
    { name = "bottom", dx = 0, dy = 1, orientation = "VERTICAL", outerFirst = true },
}

T.frame = nil
T.driver = nil
T.eventFrame = nil
T.lastError = nil
T.geoCache = {}
T.active = {}
T.free = {}
T.freeFile = {}
T.layout = nil
T.labelContext = nil
T.viewSig = {}
T.viewPending = false
T.sinceView = 0
T.sinceLevel = 0
T.textureLoads = 0
T.textureCount = 0
T.preloads = 0
T.cacheHits = 0
T.cacheMisses = 0
T.repurposed = 0
T.holder = nil
T.inflight = {}
T.blank = {}
T.blanked = 0
T.preloadLoaded = 0
T.preloadStalls = 0
T.preloadPaused = false
T.objectApiMissing = false
T.progress = nil
T.progressLoaded = nil
T.progressTotal = nil
T.progressDone = {}
T.sinceProgress = 0
T.viewScratch = {}
T.rect = {}
T.strips = {}
T.stripFree = {}
T.maskFree = {}
T.maskBad = {}
T.maskApiMissing = false
T.backdrop = nil
T.activeColor = nil
T.alpha = 0
T.appliedAlpha = nil
T.leaving = false
T.gradientFailed = false
T.shown = false
T.dirty = true
T.pause = 0
T.sinceBuild = T.REBUILD_GAP
T.sig = {}
T.scratch = {}
T.levelMap = nil
T.levelSource = nil
T.pinLevelValue = nil
T.pinRef = nil
T.levelFixes = 0
T.filterFailed = false
T.button = nil
T.building = {}
T.info = { reason = "closed", visible = 0, box = 0, drawn = 0, strips = 0, masks = 0, maskFailed = 0, total = 0 }

function T.isSecret(value)
    if type(ns.isSecret) == "function" then
        return ns.isSecret(value)
    end
    if issecretvalue and issecretvalue(value) then
        return true
    end
    return false
end

function T.isSecretTable(value)
    if type(ns.isSecretTable) == "function" then
        return ns.isSecretTable(value)
    end
    if issecrettable and issecrettable(value) then
        return true
    end
    return false
end

function T.numberOrNil(value)
    if T.isSecret(value) or type(value) ~= "number" then
        return nil
    end
    if value ~= value or value == math.huge or value == -math.huge then
        return nil
    end
    return value
end

function T.pcallValue(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, value = pcall(fn, ...)
    if ok then
        return value
    end
    return nil
end

function T.call(object, method, ...)
    if type(object) ~= "table" or type(object[method]) ~= "function" then
        return nil
    end
    return T.pcallValue(object[method], object, ...)
end

function T.say(text)
    if type(ns.say) == "function" then
        ns.say(text)
    elseif type(print) == "function" then
        print(text)
    end
end

function T.errorText(err)
    if T.isSecret(err) then
        return "?"
    end
    local ok, text = pcall(tostring, err)
    if ok and type(text) == "string" then
        return text
    end
    return "?"
end

function T.remember(err)
    T.lastError = T.errorText(err)
    if type(ns.errorLog) == "table" then
        ns.errorLog.module("MapTerrain", T.lastError)
    end
end

function T.db()
    if type(ns.getDB) == "function" then
        local db = T.pcallValue(ns.getDB)
        if type(db) == "table" then
            return db
        end
    end
    return T.EMPTY
end

function T.normalize(value)
    if T.isSecret(value) or type(value) ~= "string" then
        return nil
    end
    value = string.lower(value)
    value = T.ALIASES[value] or value
    if T.MODES[value] then
        return value
    end
    return nil
end

function T.mode()
    return T.normalize(T.db().terrain) or T.DEFAULT
end

function T.percent(value, low, high, fallback)
    value = T.numberOrNil(value)
    if not value then
        return fallback
    end
    return math.min(high, math.max(low, value))
end

function T.backdropShare()
    if T.mode() == "only" then
        return 1
    end
    return T.percent(T.db().terrainBackdrop, 0, 100, T.BACKDROP_DEFAULT) / 100
end

function T.targetAlpha()
    if T.mode() == "only" then
        return 1
    end
    return T.percent(T.db().terrainAlpha, T.ALPHA_MIN, 100, T.ALPHA_DEFAULT) / 100
end

function T.styleChanged()
    T.dirty = true
    T.appliedAlpha = nil
end

function T.modeText(mode)
    if mode == "off" then
        return L.TERRAIN_OFF
    elseif mode == "always" then
        return L.TERRAIN_ALWAYS
    elseif mode == "only" then
        return L.TERRAIN_ONLY
    end
    return L.TERRAIN_ZOOM
end

function T.options()
    local list = {}
    for index = 1, #T.ORDER do
        local mode = T.ORDER[index]
        list[#list + 1] = { value = mode, text = T.modeText(mode) }
    end
    return list
end

function T.setMode(value)
    local mode = T.normalize(value)
    if not mode then
        return false
    end
    local db = T.db()
    if db == T.EMPTY then
        return false
    end
    local current = T.mode()
    if mode == "only" and current ~= "only" then
        db.terrainBefore = current
    end
    db.terrain = mode
    T.dirty = true
    T.refreshButton()
    return true
end

function T.viewText(mode)
    if mode == "off" then
        return L.TERRAIN_VIEW_NORMAL
    elseif mode == "always" then
        return L.TERRAIN_VIEW_ALWAYS
    elseif mode == "only" then
        return L.TERRAIN_VIEW_ONLY
    end
    return L.TERRAIN_VIEW_ZOOM
end

function T.nextMode()
    local current = T.mode()
    local count = #T.CYCLE
    for index = 1, count do
        if T.CYCLE[index] == current then
            return T.CYCLE[index % count + 1]
        end
    end
    return T.CYCLE[1]
end

function T.cycle()
    if T.db() == T.EMPTY then
        return false
    end
    if not T.setMode(T.nextMode()) then
        return false
    end
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, "BMAPS_TERRAIN")
    end
    local ok, err = pcall(T.showLegend, T.LEGEND_SECONDS)
    if not ok then
        T.remember(err)
    end
    return true
end

T.toggle = T.cycle

function T.data()
    local data = ns.mapTiles
    if type(data) ~= "table" then
        return nil
    end
    return data
end

function T.instanceTiles(instanceID)
    local data = T.data()
    if not data or not instanceID then
        return nil
    end
    local entry = data[instanceID]
    if type(entry) ~= "table" or type(entry.tiles) ~= "table" then
        return nil
    end
    return entry.tiles
end

function T.instanceMasks(instanceID)
    local data = T.data()
    local entry = data and instanceID and data[instanceID]
    if type(entry) ~= "table" or type(entry.masks) ~= "table" or T.isSecretTable(entry.masks) then
        return nil
    end
    return entry.masks
end

function T.maskPath(instanceID, x, y)
    local addon = type(ADDON) == "string" and ADDON ~= "" and ADDON or T.MASK_ADDON
    return string.format(T.MASK_FOLDER, addon, instanceID, x, y)
end

function T.instanceEmbeds(instanceID)
    local data = ns.mapEmbeds
    if type(data) ~= "table" or not instanceID or T.isSecretTable(data) then
        return nil
    end
    local entry = data[instanceID]
    if type(entry) ~= "table" or T.isSecretTable(entry) then
        return nil
    end
    return entry
end

function T.embedPath(name)
    local addon = type(ADDON) == "string" and ADDON ~= "" and ADDON or T.MASK_ADDON
    return string.format(T.EMBED_FOLDER, addon, name)
end

function T.tileFile(tiles, embeds, key)
    local name = embeds and embeds[key]
    if type(name) == "string" and name ~= "" and not T.isSecret(name) then
        return T.embedPath(name)
    end
    return T.numberOrNil(tiles[key])
end

function T.channel(value)
    value = T.numberOrNil(value)
    if not value or value < 0 or value > 1 then
        return nil
    end
    return value
end

function T.instanceWater(instanceID)
    local data = T.data()
    local entry = data and instanceID and data[instanceID]
    local water = type(entry) == "table" and entry.water
    if type(water) ~= "table" then
        return T.BACKDROP_COLOR
    end
    local r, g, b = T.channel(water[1] or water.r), T.channel(water[2] or water.g), T.channel(water[3] or water.b)
    if not r or not g or not b then
        return T.BACKDROP_COLOR
    end
    return { r, g, b }
end

function T.backdropColor()
    if T.mode() == "only" then
        return T.ONLY_COLOR
    end
    return T.activeColor or T.BACKDROP_COLOR
end

function T.container()
    if type(WorldMapFrame) ~= "table" then
        return nil
    end
    local container = WorldMapFrame.ScrollContainer
    if type(container) ~= "table" then
        return nil
    end
    return container
end

function T.canvas()
    if type(WorldMapFrame) ~= "table" then
        return nil
    end
    local canvas = T.call(WorldMapFrame, "GetCanvas")
    if type(canvas) ~= "table" then
        local container = T.container()
        if container then
            canvas = container.Child
        end
    end
    if type(canvas) ~= "table" or type(canvas.GetWidth) ~= "function" then
        return nil
    end
    return canvas
end

function T.viewport(canvas)
    local container = T.container()
    if container and type(container.GetLeft) == "function" then
        return container
    end
    if type(canvas) == "table" then
        local parent = T.call(canvas, "GetParent")
        if type(parent) == "table" and type(parent.GetLeft) == "function" then
            return parent
        end
    end
    return nil
end

function T.mapID()
    if type(WorldMapFrame) ~= "table" then
        return nil
    end
    return T.numberOrNil(T.call(WorldMapFrame, "GetMapID"))
end

function T.vectorXY(vector)
    if type(vector) ~= "table" or T.isSecretTable(vector) then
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
    x, y = T.numberOrNil(x), T.numberOrNil(y)
    if not x or not y then
        return nil
    end
    return x, y
end

function T.worldPos(mapID, x, y)
    if type(C_Map) ~= "table" or type(C_Map.GetWorldPosFromMapPos) ~= "function"
        or type(CreateVector2D) ~= "function" then
        return nil
    end
    local ok, instanceID, world = pcall(C_Map.GetWorldPosFromMapPos, mapID, CreateVector2D(x, y))
    if not ok then
        return nil
    end
    instanceID = T.numberOrNil(instanceID)
    local wx, wy = T.vectorXY(world)
    if not instanceID or not wx then
        return nil
    end
    return instanceID, wx, wy
end

function T.mapPos(instanceID, a, b, mapID)
    local ok, _, position = pcall(C_Map.GetMapPosFromWorldPos, instanceID, CreateVector2D(a, b), mapID)
    if not ok then
        return nil
    end
    return T.vectorXY(position)
end

function T.worldVector(geo, north, west)
    if geo.swap then
        return west, north
    end
    return north, west
end

function T.toMap(geo, north, west)
    return (west - geo.west0) / geo.westSpan, (north - geo.north0) / geo.northSpan
end

function T.verify(mapID, geo)
    if type(C_Map.GetMapPosFromWorldPos) ~= "function" then
        return not geo.swap, false
    end
    for index = 1, #T.CHECKS do
        local nx, ny = T.CHECKS[index][1], T.CHECKS[index][2]
        local west = geo.west0 + nx * geo.westSpan
        local north = geo.north0 + ny * geo.northSpan
        local a, b = T.worldVector(geo, north, west)
        local mx, my = T.mapPos(geo.instanceID, a, b, mapID)
        if not mx or math.abs(mx - nx) > T.TOLERANCE or math.abs(my - ny) > T.TOLERANCE then
            return false, true
        end
    end
    return true, true
end

function T.buildGeometry(mapID)
    local geo = T.buildPlain(mapID)
    if geo.ok then
        return geo
    end
    return T.buildComposite(mapID) or geo
end

function T.mapRect(childID, mapID)
    if type(C_Map) ~= "table" or type(C_Map.GetMapRectOnMap) ~= "function" then
        return nil
    end
    local ok, x0, x1, y0, y1 = pcall(C_Map.GetMapRectOnMap, childID, mapID)
    if not ok then
        return nil
    end
    x0, x1, y0, y1 = T.numberOrNil(x0), T.numberOrNil(x1), T.numberOrNil(y0), T.numberOrNil(y1)
    if not x0 or not x1 or not y0 or not y1 or x1 <= x0 or y1 <= y0 then
        return nil
    end
    return { x0 = x0, x1 = x1, y0 = y0, y1 = y1 }
end

function T.continentType()
    if type(Enum) == "table" and type(Enum.UIMapType) == "table" then
        local value = T.numberOrNil(Enum.UIMapType.Continent)
        if value then
            return value
        end
    end
    return T.CONTINENT_TYPE
end

function T.children(mapID, kind)
    if type(C_Map) ~= "table" or type(C_Map.GetMapChildrenInfo) ~= "function" then
        return nil
    end
    local list = T.pcallValue(C_Map.GetMapChildrenInfo, mapID, kind)
    if type(list) ~= "table" or T.isSecretTable(list) or #list == 0 then
        list = T.pcallValue(C_Map.GetMapChildrenInfo, mapID)
    end
    if type(list) ~= "table" or T.isSecretTable(list) then
        return nil
    end
    return list
end

function T.buildComposite(mapID)
    if T.building[mapID] then
        return nil
    end
    local kind = T.continentType()
    local list = T.children(mapID, kind)
    if not list then
        return nil
    end
    T.building[mapID] = true
    local parts = {}
    for index = 1, #list do
        local child = list[index]
        if type(child) == "table" and not T.isSecretTable(child) then
            local childID = T.numberOrNil(child.mapID)
            local childType = T.numberOrNil(child.mapType)
            if childID and childID ~= mapID and childType == kind then
                local geo = T.geometry(childID)
                local rect = geo.ok and not geo.composite and T.mapRect(childID, mapID)
                if rect then
                    parts[#parts + 1] = { instanceID = geo.instanceID, geo = geo, rect = rect, mapID = childID }
                end
            end
        end
    end
    T.building[mapID] = nil
    if #parts == 0 then
        return nil
    end
    return { ok = true, composite = true, parts = parts }
end

function T.buildPlain(mapID)
    local instanceID, ax, ay = T.worldPos(mapID, 0, 0)
    local otherID, bx, by = T.worldPos(mapID, 1, 1)
    if not instanceID or not otherID or instanceID ~= otherID then
        return { ok = false, instanceID = instanceID }
    end
    for _, swap in ipairs({ false, true }) do
        local geo = { ok = false, instanceID = instanceID, swap = swap }
        if swap then
            geo.north0, geo.northSpan = ay, by - ay
            geo.west0, geo.westSpan = ax, bx - ax
        else
            geo.north0, geo.northSpan = ax, bx - ax
            geo.west0, geo.westSpan = ay, by - ay
        end
        if geo.northSpan < -1 and geo.westSpan < -1 then
            local good, checked = T.verify(mapID, geo)
            if good then
                geo.ok = true
                geo.checked = checked
                return geo
            end
        end
    end
    return { ok = false, instanceID = instanceID }
end

function T.geometry(mapID)
    local geo = T.geoCache[mapID]
    if geo == nil then
        local ok, result = pcall(T.buildGeometry, mapID)
        if not ok then
            T.remember(result)
            result = nil
        end
        geo = type(result) == "table" and result or { ok = false }
        T.geoCache[mapID] = geo
    end
    return geo
end

function T.parts(geo)
    if geo.composite then
        return geo.parts
    end
    return { { instanceID = geo.instanceID, geo = geo, rect = T.FULL_RECT } }
end

function T.localView(view, rect)
    local w, h = rect.x1 - rect.x0, rect.y1 - rect.y0
    if w <= 0 or h <= 0 then
        return nil
    end
    local nx0 = T.clamp((view.nx0 - rect.x0) / w, 0, 1)
    local nx1 = T.clamp((view.nx1 - rect.x0) / w, 0, 1)
    local ny0 = T.clamp((view.ny0 - rect.y0) / h, 0, 1)
    local ny1 = T.clamp((view.ny1 - rect.y0) / h, 0, 1)
    if nx1 <= nx0 or ny1 <= ny0 then
        return nil
    end
    return { nx0 = nx0, nx1 = nx1, ny0 = ny0, ny1 = ny1, width = view.width * w, height = view.height * h,
        left = rect.x0 * view.width, top = rect.y0 * view.height }
end

function T.countRange(tiles, x0, x1, y0, y1)
    local count = 0
    for y = y0, y1 do
        for x = x0, x1 do
            if tiles[y * T.GRID + x] ~= nil then
                count = count + 1
            end
        end
    end
    return count
end

function T.tileOf(geo, north, west)
    local x = math.floor(T.CENTER - west / T.TILE)
    local y = math.floor(T.CENTER - north / T.TILE)
    return x, y
end

function T.clamp(value, low, high)
    if value < low then
        return low
    end
    if value > high then
        return high
    end
    return value
end

function T.view(canvas, viewport)
    local cLeft = T.numberOrNil(canvas:GetLeft())
    local cTop = T.numberOrNil(canvas:GetTop())
    local cWidth = T.numberOrNil(canvas:GetWidth())
    local cHeight = T.numberOrNil(canvas:GetHeight())
    local cEff = T.numberOrNil(canvas:GetEffectiveScale())
    local vLeft = T.numberOrNil(viewport:GetLeft())
    local vTop = T.numberOrNil(viewport:GetTop())
    local vWidth = T.numberOrNil(viewport:GetWidth())
    local vHeight = T.numberOrNil(viewport:GetHeight())
    local vEff = T.numberOrNil(viewport:GetEffectiveScale())
    if not (cLeft and cTop and cWidth and cHeight and cEff and vLeft and vTop and vWidth and vHeight and vEff) then
        return nil
    end
    if cWidth <= 0 or cHeight <= 0 or cEff <= 0 or vEff <= 0 then
        return nil
    end
    local sx, sy = cLeft * cEff, cTop * cEff
    local sw, sh = cWidth * cEff, cHeight * cEff
    local nx0 = T.clamp((vLeft * vEff - sx) / sw, 0, 1)
    local nx1 = T.clamp(((vLeft + vWidth) * vEff - sx) / sw, 0, 1)
    local ny0 = T.clamp((sy - vTop * vEff) / sh, 0, 1)
    local ny1 = T.clamp((sy - (vTop - vHeight) * vEff) / sh, 0, 1)
    if nx1 <= nx0 or ny1 <= ny0 then
        return nil
    end
    return { nx0 = nx0, nx1 = nx1, ny0 = ny0, ny1 = ny1, width = cWidth, height = cHeight }
end

function T.tileRange(geo, view, margin)
    margin = margin or T.MARGIN
    local westA = geo.west0 + view.nx0 * geo.westSpan
    local westB = geo.west0 + view.nx1 * geo.westSpan
    local northA = geo.north0 + view.ny0 * geo.northSpan
    local northB = geo.north0 + view.ny1 * geo.northSpan
    local x0, y0 = T.tileOf(geo, northA, westA)
    local x1, y1 = T.tileOf(geo, northB, westB)
    local last = T.GRID - 1
    x0 = T.clamp(x0 - margin, 0, last)
    y0 = T.clamp(y0 - margin, 0, last)
    x1 = T.clamp(x1 + margin, 0, last)
    y1 = T.clamp(y1 + margin, 0, last)
    if x1 < x0 or y1 < y0 then
        return nil
    end
    return x0, x1, y0, y1
end

function T.threshold()
    local zoom = ns.mapZoom
    if type(zoom) == "table" then
        local value = T.numberOrNil(zoom.blizzardMax)
        if value and value > 0 then
            return value
        end
    end
    local value = T.numberOrNil(T.call(T.container(), "GetScaleForMaxZoom"))
    if value and value > 0 then
        return value
    end
    return nil
end

function T.scale()
    return T.numberOrNil(T.call(T.container(), "GetCanvasScale"))
end

function T.pinLevel(pin)
    if type(pin) ~= "table" or T.isSecretTable(pin) then
        return nil
    end
    return T.numberOrNil(T.call(pin, "GetFrameLevel"))
end

function T.firstPin(iter, state, init)
    if type(iter) ~= "function" then
        return nil
    end
    local ok, first, second = pcall(iter, state, init)
    if not ok then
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

function T.explorationPin()
    if type(WorldMapFrame) ~= "table" or type(WorldMapFrame.EnumeratePinsByTemplate) ~= "function" then
        return nil
    end
    local ok, iter, state, init = pcall(WorldMapFrame.EnumeratePinsByTemplate, WorldMapFrame, T.EXPLORATION)
    if not ok then
        return nil
    end
    return T.firstPin(iter, state, init)
end

function T.otherPin()
    if type(WorldMapFrame) ~= "table" then
        return nil
    end
    local pools = WorldMapFrame.pinPools
    if type(pools) ~= "table" or T.isSecretTable(pools) then
        return nil
    end
    local bestLevel, bestTemplate
    for template, pool in pairs(pools) do
        if template ~= T.EXPLORATION and type(pool) == "table" and type(pool.EnumerateActive) == "function" then
            local ok, iter, state, init = pcall(pool.EnumerateActive, pool)
            if ok then
                local level = T.pinLevel(T.firstPin(iter, state, init))
                if level and (not bestLevel or level < bestLevel) then
                    bestLevel, bestTemplate = level, template
                end
            end
        end
    end
    return bestLevel, bestTemplate
end

function T.applyLevel(frame, canvas)
    local pin = T.explorationPin()
    local level = T.pinLevel(pin)
    if level then
        pcall(frame.SetFrameLevel, frame, level + 1)
        T.levelSource = "pin"
        T.pinLevelValue = level
        T.pinRef = pin
    else
        local base = T.numberOrNil(T.call(canvas, "GetFrameLevel")) or 0
        pcall(frame.SetFrameLevel, frame, base + T.FALLBACK_LEVEL)
        T.levelSource = "canvas"
        T.pinLevelValue = nil
        T.pinRef = nil
    end
    T.levelChanged()
end

function T.levelChanged()
    for _, name in ipairs(T.LEVEL_FOLLOWERS) do
        local module = ns[name[1]]
        local fn = type(module) == "table" and module[name[2]]
        if type(fn) == "function" then
            local ok, err = pcall(fn)
            if not ok then
                T.remember(err)
            end
        end
    end
end

function T.ownLevel()
    return T.frame and T.numberOrNil(T.call(T.frame, "GetFrameLevel"))
end

function T.visible()
    if not T.shown or T.leaving or not T.frame then
        return false
    end
    return T.call(T.frame, "IsShown") == true
end

function T.levelStale()
    if not T.frame or not T.shown then
        return false
    end
    return T.levelDrift()
end

function T.levelDrift()
    if not T.frame then
        return true
    end
    local pin = T.explorationPin()
    local level = T.pinLevel(pin)
    if T.levelSource ~= "pin" then
        return level ~= nil
    end
    if not level or pin ~= T.pinRef or level ~= T.pinLevelValue then
        return true
    end
    local own = T.ownLevel()
    return not own or own <= level
end

function T.checkLevel()
    if not T.levelStale() then
        return false
    end
    local canvas = T.canvasRef or T.canvas()
    if not canvas then
        return false
    end
    T.applyLevel(T.frame, canvas)
    T.levelFixes = T.levelFixes + 1
    return true
end

if type(ns.perfWrap) == "function" then
    T.checkLevel = ns.perfWrap("terrain:level", T.checkLevel)
end

function T.ensureFrame(canvas)
    local frame = T.frame
    if not frame then
        frame = CreateFrame("Frame", "BetterMapsTerrain", canvas)
        frame:SetAllPoints(canvas)
        pcall(frame.EnableMouse, frame, false)
        frame:SetAlpha(0)
        frame:Hide()
        T.frame = frame
        T.canvasRef = canvas
        return frame
    end
    if T.canvasRef ~= canvas then
        frame:SetParent(canvas)
        frame:ClearAllPoints()
        frame:SetAllPoints(canvas)
        T.canvasRef = canvas
        T.levelMap = nil
    end
    return frame
end

function T.setTexture(texture, fileID)
    if not T.filterFailed then
        local ok = pcall(texture.SetTexture, texture, fileID, nil, nil, T.FILTER)
        if ok then
            return true
        end
        T.filterFailed = true
    end
    return pcall(texture.SetTexture, texture, fileID)
end

function T.takeFree(texture)
    local index = texture.freeIndex
    if index then
        local count = #T.free
        local last = T.free[count]
        T.free[index] = last
        last.freeIndex = index
        T.free[count] = nil
        texture.freeIndex = nil
    end
    local fileID = texture.tileID
    if fileID ~= nil and T.freeFile[fileID] == texture then
        T.freeFile[fileID] = nil
    end
end

function T.cacheOn()
    local value = T.db().terrainCache
    return T.isSecret(value) or value ~= false
end

function T.newTexture(frame)
    local texture = frame:CreateTexture(nil, "ARTWORK")
    pcall(texture.SetSnapToPixelGrid, texture, false)
    pcall(texture.SetTexelSnappingBias, texture, 0)
    T.textureCount = T.textureCount + 1
    return texture
end

function T.parentOf(region)
    local ok, parent = pcall(region.GetParent, region)
    if ok then
        return parent
    end
    return nil
end

function T.adopt(frame, texture)
    T.dropInflight(texture)
    if T.parentOf(texture) == frame then
        return false
    end
    pcall(texture.SetParent, texture, frame)
    local mask = texture.maskRef
    if mask then
        pcall(mask.SetParent, mask, frame)
    end
    return true
end

function T.acquire(frame, fileID)
    local texture = T.freeFile[fileID]
    if texture then
        T.takeFree(texture)
        T.adopt(frame, texture)
        T.cacheHits = T.cacheHits + 1
        return texture
    end
    T.cacheMisses = T.cacheMisses + 1
    if not T.cacheOn() or T.textureCount >= T.POOL_MAX then
        texture = T.free[#T.free]
    end
    if texture then
        T.takeFree(texture)
        T.dropMask(texture)
        T.adopt(frame, texture)
        T.repurposed = T.repurposed + 1
    else
        texture = T.takeBlank(frame) or T.newTexture(frame)
    end
    texture.tileID = fileID
    T.textureLoads = T.textureLoads + 1
    T.setTexture(texture, fileID)
    return texture
end

function T.hasFile(fileID, activeFiles)
    if fileID == nil then
        return false
    end
    if T.freeFile[fileID] then
        return true
    end
    return activeFiles ~= nil and activeFiles[fileID] ~= nil
end

function T.activeFiles()
    local set = {}
    for _, texture in pairs(T.active) do
        if texture.tileID ~= nil then
            set[texture.tileID] = texture
        end
    end
    return set
end

function T.activeCount()
    local count = 0
    for _ in pairs(T.active) do
        count = count + 1
    end
    return count
end

function T.now()
    if type(GetTime) ~= "function" then
        return 0
    end
    local ok, value = pcall(GetTime)
    if not ok then
        return 0
    end
    return T.numberOrNil(value) or 0
end

function T.objectLoaded(texture)
    local fn = texture.IsObjectLoaded
    if type(fn) ~= "function" then
        T.objectApiMissing = true
        return nil
    end
    local ok, value = pcall(fn, texture)
    if not ok or T.isSecret(value) or type(value) ~= "boolean" then
        return nil
    end
    return value
end

function T.preloadHolder()
    if T.holder then
        return T.holder
    end
    if type(CreateFrame) ~= "function" or type(UIParent) ~= "table" then
        return nil
    end
    local holder = CreateFrame("Frame", T.HOLDER, UIParent)
    pcall(holder.EnableMouse, holder, false)
    pcall(holder.SetSize, holder, T.HOLDER_SIZE, T.HOLDER_SIZE)
    pcall(holder.ClearAllPoints, holder)
    pcall(holder.SetPoint, holder, "BOTTOMLEFT", UIParent, "BOTTOMLEFT", 0, 0)
    pcall(holder.SetFrameStrata, holder, "BACKGROUND")
    pcall(holder.SetFrameLevel, holder, 0)
    pcall(holder.SetAlpha, holder, T.PRELOAD_ALPHA)
    if T.preloadPaused then
        holder:Hide()
    else
        holder:Show()
    end
    T.holder = holder
    return holder
end

function T.preloadOwner()
    return T.preloadHolder()
end

function T.addInflight(texture)
    if texture.inflightIndex then
        return false
    end
    local list = T.inflight
    local count = #list + 1
    list[count] = texture
    texture.inflightIndex = count
    texture.preloadAt = T.now()
    texture.preloadRetry = nil
    return true
end

function T.dropInflight(texture)
    local index = texture.inflightIndex
    if not index then
        return false
    end
    local list = T.inflight
    local count = #list
    local last = list[count]
    list[index] = last
    last.inflightIndex = index
    list[count] = nil
    texture.inflightIndex = nil
    texture.preloadAt = nil
    texture.preloadRetry = nil
    return true
end

function T.stage(holder, texture)
    texture:ClearAllPoints()
    texture:SetPoint("BOTTOMLEFT", holder, "BOTTOMLEFT", 0, 0)
    texture:SetSize(1, 1)
    pcall(texture.SetAlpha, texture, 1)
end

function T.preloadTile(fileID, maskPath)
    if fileID == nil or T.freeFile[fileID] then
        return false
    end
    local holder = T.preloadOwner()
    if not holder then
        return false
    end
    local texture = T.takeBlank(holder) or T.newTexture(holder)
    texture.tileID = fileID
    T.textureLoads = T.textureLoads + 1
    T.preloads = T.preloads + 1
    T.setTexture(texture, fileID)
    T.stage(holder, texture)
    if maskPath then
        T.attachMask(holder, texture, maskPath)
    end
    texture:Show()
    T.free[#T.free + 1] = texture
    texture.freeIndex = #T.free
    T.freeFile[fileID] = texture
    T.addInflight(texture)
    return true
end

function T.preloadRevive(fileID)
    local texture = fileID ~= nil and T.freeFile[fileID]
    local holder = T.holder
    if not texture or not holder or texture.inflightIndex or T.parentOf(texture) ~= holder then
        return false
    end
    if T.objectLoaded(texture) ~= false then
        return false
    end
    T.stage(holder, texture)
    texture:Show()
    return T.addInflight(texture)
end

function T.preloadSettle(now)
    local list = T.inflight
    local index = 1
    while index <= #list do
        local texture = list[index]
        local waited = now - (texture.preloadAt or now)
        local loaded = T.objectLoaded(texture)
        if loaded == nil then
            loaded = waited >= T.PRELOAD_GRACE
        end
        if loaded then
            T.dropInflight(texture)
            texture:Hide()
            T.preloadLoaded = T.preloadLoaded + 1
        else
            if waited >= T.PRELOAD_STALL and not texture.preloadRetry then
                texture.preloadRetry = true
                T.preloadStalls = T.preloadStalls + 1
                T.setTexture(texture, texture.tileID)
            end
            index = index + 1
        end
    end
    return #list
end

function T.preloadPause()
    T.preloadPaused = true
    if T.holder then
        T.holder:Hide()
    end
    local list = T.inflight
    for index = #list, 1, -1 do
        local texture = list[index]
        list[index] = nil
        texture.inflightIndex = nil
        texture.preloadAt = nil
        texture.preloadRetry = nil
        texture:Hide()
    end
end

function T.preloadResume()
    T.preloadPaused = false
    if T.holder then
        T.holder:Show()
    end
end

function T.holderShown()
    local holder = T.holder
    if not holder then
        return false
    end
    local ok, value = pcall(holder.IsShown, holder)
    return ok and not T.isSecret(value) and value == true
end

function T.textureFor(tiles, embeds, key)
    local fileID = T.tileFile(tiles, embeds, key)
    if fileID == nil then
        return nil, nil
    end
    local texture = T.freeFile[fileID]
    if texture then
        return fileID, texture
    end
    texture = T.active[key]
    if texture and texture.tileID == fileID then
        return fileID, texture
    end
    return fileID, nil
end

function T.preloadProgress(instanceID)
    local tiles = T.instanceTiles(instanceID)
    if not tiles then
        return nil, 0
    end
    local embeds = T.instanceEmbeds(instanceID)
    local loaded, total = 0, 0
    for key in pairs(tiles) do
        if type(key) == "number" and not T.isSecret(key) then
            local fileID, texture = T.textureFor(tiles, embeds, key)
            if fileID ~= nil then
                total = total + 1
                if texture and T.objectLoaded(texture) ~= false then
                    loaded = loaded + 1
                end
            end
        end
    end
    if T.objectApiMissing then
        return nil, total
    end
    return loaded, total
end

function T.loadedCount()
    local loaded, total, known = 0, 0, false
    for index = 1, #T.free do
        total = total + 1
        local value = T.objectLoaded(T.free[index])
        if value ~= nil then
            known = true
            if value then
                loaded = loaded + 1
            end
        end
    end
    for _, texture in pairs(T.active) do
        total = total + 1
        local value = T.objectLoaded(texture)
        if value ~= nil then
            known = true
            if value then
                loaded = loaded + 1
            end
        end
    end
    if not known then
        return nil, total
    end
    return loaded, total
end

function T.acquireMask(frame)
    local mask = table.remove(T.maskFree)
    if mask then
        return mask
    end
    if T.maskApiMissing or type(frame.CreateMaskTexture) ~= "function" then
        T.maskApiMissing = true
        return nil
    end
    local ok, value = pcall(frame.CreateMaskTexture, frame)
    if not ok or type(value) ~= "table" or type(value.SetTexture) ~= "function" then
        T.maskApiMissing = true
        return nil
    end
    return value
end

function T.releaseMask(mask)
    pcall(mask.ClearAllPoints, mask)
    T.maskFree[#T.maskFree + 1] = mask
end

function T.dropMask(texture)
    local mask = texture.maskRef
    texture.maskRef = nil
    texture.maskPath = nil
    if not mask then
        return
    end
    if type(texture.RemoveMaskTexture) == "function" then
        pcall(texture.RemoveMaskTexture, texture, mask)
    end
    T.releaseMask(mask)
end

function T.attachMask(frame, texture, path)
    if T.maskBad[path] then
        return false
    end
    if type(texture.AddMaskTexture) ~= "function" then
        T.maskApiMissing = true
        return false
    end
    local mask = T.acquireMask(frame)
    if not mask then
        return false
    end
    if T.parentOf(mask) ~= frame then
        pcall(mask.SetParent, mask, frame)
    end
    local ok, result = pcall(mask.SetTexture, mask, path)
    if not ok or result == false then
        T.maskBad[path] = true
        T.releaseMask(mask)
        return false
    end
    pcall(mask.ClearAllPoints, mask)
    pcall(mask.SetAllPoints, mask, texture)
    if not pcall(texture.AddMaskTexture, texture, mask) then
        T.releaseMask(mask)
        T.maskApiMissing = true
        return false
    end
    texture.maskRef = mask
    texture.maskPath = path
    return true
end

function T.applyMask(frame, texture, path)
    if texture.maskPath == path and texture.maskRef then
        T.info.masks = T.info.masks + 1
        return true
    end
    T.dropMask(texture)
    if not path then
        return false
    end
    if T.attachMask(frame, texture, path) then
        T.info.masks = T.info.masks + 1
        return true
    end
    T.info.maskFailed = T.info.maskFailed + 1
    return false
end

function T.release(texture)
    if not T.cacheOn() then
        T.dropMask(texture)
    end
    texture:Hide()
    texture:ClearAllPoints()
    if texture.freeIndex then
        return
    end
    T.free[#T.free + 1] = texture
    texture.freeIndex = #T.free
    if texture.tileID ~= nil then
        T.freeFile[texture.tileID] = texture
    end
end

function T.takeBlank(frame)
    local list = T.blank
    local count = #list
    if count == 0 then
        return nil
    end
    local texture = list[count]
    list[count] = nil
    texture.blankIndex = nil
    T.adopt(frame, texture)
    return texture
end

function T.blankTexture(texture)
    if texture.blankIndex or texture.inflightIndex then
        return false
    end
    T.takeFree(texture)
    T.dropMask(texture)
    pcall(texture.SetTexture, texture, nil)
    texture:Hide()
    texture:ClearAllPoints()
    texture.tileID = nil
    local list = T.blank
    list[#list + 1] = texture
    texture.blankIndex = #list
    T.blanked = T.blanked + 1
    return true
end

function T.trimFree(keep, limit, budget)
    local list = T.free
    local kept, cleared = 0, 0
    local index = #list
    while index >= 1 do
        local texture = list[index]
        local fileID = texture.tileID
        if texture.inflightIndex or (keep and fileID ~= nil and keep[fileID] and kept < limit) then
            kept = kept + 1
        elseif cleared < budget then
            if T.blankTexture(texture) then
                cleared = cleared + 1
            end
        else
            return cleared, false
        end
        index = index - 1
    end
    return cleared, true
end

function T.heldCount()
    return #T.free + T.activeCount()
end

function T.applyBackdrop(frame, canvas)
    local backdrop = T.backdrop
    if not backdrop then
        backdrop = frame:CreateTexture(nil, "BACKGROUND")
        T.backdrop = backdrop
    end
    backdrop:ClearAllPoints()
    backdrop:SetAllPoints(canvas)
    local share = T.backdropShare()
    if share <= 0 then
        backdrop:Hide()
        return 0
    end
    local color = T.backdropColor()
    pcall(backdrop.SetColorTexture, backdrop, color[1], color[2], color[3], share)
    backdrop:Show()
    return share
end

function T.color(alpha)
    if type(CreateColor) ~= "function" then
        return nil
    end
    local color = T.backdropColor()
    local ok, value = pcall(CreateColor, color[1], color[2], color[3], alpha)
    if ok and type(value) == "table" then
        return value
    end
    return nil
end

function T.shade(strip, side, share)
    local outer, inner = T.color(share), T.color(0)
    if not outer or not inner or type(strip.SetGradient) ~= "function" then
        return false
    end
    pcall(strip.SetColorTexture, strip, 1, 1, 1, 1)
    local first, second = inner, outer
    if side.outerFirst then
        first, second = outer, inner
    end
    return pcall(strip.SetGradient, strip, side.orientation, first, second)
end

function T.acquireStrip(frame)
    local strip = table.remove(T.stripFree)
    if not strip then
        strip = frame:CreateTexture(nil, "OVERLAY")
        pcall(strip.SetSnapToPixelGrid, strip, false)
        pcall(strip.SetTexelSnappingBias, strip, 0)
    end
    return strip
end

function T.releaseStrip(strip)
    strip:Hide()
    strip:ClearAllPoints()
    strip.side = nil
    strip.tileKey = nil
    T.stripFree[#T.stripFree + 1] = strip
end

function T.releaseStrips()
    for index = #T.strips, 1, -1 do
        T.releaseStrip(T.strips[index])
        T.strips[index] = nil
    end
end

function T.hasTile(tiles, x, y)
    if x < 0 or x >= T.GRID or y < 0 or y >= T.GRID then
        return false
    end
    return T.numberOrNil(tiles[y * T.GRID + x]) ~= nil
end

function T.stripRect(side, left, top, width, height)
    local share = T.EDGE_SHARE
    if side.name == "left" then
        return left, top, width * share, height
    elseif side.name == "right" then
        return left + width * (1 - share), top, width * share, height
    elseif side.name == "top" then
        return left, top, width, height * share
    end
    return left, top - height * (1 - share), width, height * share
end

function T.edges(frame, canvas, tiles, key, x, y, rect, share)
    for index = 1, #T.SIDES do
        if #T.strips >= T.MAX_STRIPS or T.gradientFailed then
            return
        end
        local side = T.SIDES[index]
        if not T.hasTile(tiles, x + side.dx, y + side.dy) then
            local strip = T.acquireStrip(frame)
            if T.shade(strip, side, share) then
                local sx, sy, sw, sh = T.stripRect(side, rect[1], rect[2], rect[3], rect[4])
                strip.side = side.name
                strip.tileKey = key
                strip:ClearAllPoints()
                strip:SetPoint("TOPLEFT", canvas, "TOPLEFT", sx, sy)
                strip:SetSize(sw, sh)
                strip:Show()
                T.strips[#T.strips + 1] = strip
            else
                T.gradientFailed = true
                T.releaseStrip(strip)
            end
        end
    end
end

function T.hideAll(reason)
    T.leaving = false
    T.appliedAlpha = nil
    if T.frame then
        T.frame:Hide()
        T.frame:SetAlpha(0)
    end
    T.shown = false
    T.alpha = 0
    T.info.reason = reason
    T.info.drawn = 0
    T.info.strips = 0
    T.info.masks = 0
end

function T.fadeOut(reason)
    if T.shown and T.frame and T.alpha > 0 then
        T.leaving = true
        T.info.reason = reason
        return
    end
    return T.hideAll(reason)
end

function T.fullView(view)
    return { nx0 = 0, nx1 = 1, ny0 = 0, ny1 = 1, width = view.width, height = view.height }
end

function T.collect(parts, view, margin)
    local ranges, count, box, anyTiles = {}, 0, 0, false
    for index = 1, #parts do
        local part = parts[index]
        local tiles = T.instanceTiles(part.instanceID)
        anyTiles = anyTiles or tiles ~= nil
        local lv = tiles and T.localView(view, part.rect)
        if lv then
            local x0, x1, y0, y1 = T.tileRange(part.geo, lv, margin)
            if x0 then
                box = box + (x1 - x0 + 1) * (y1 - y0 + 1)
                count = count + T.countRange(tiles, x0, x1, y0, y1)
                ranges[#ranges + 1] = { part = part, index = index, tiles = tiles, view = lv,
                    x0 = x0, x1 = x1, y0 = y0, y1 = y1 }
            end
        end
    end
    return ranges, count, box, anyTiles
end

function T.covers(outer, inner)
    for index = 1, #inner do
        local range = inner[index]
        local found = false
        for other = 1, #outer do
            local wide = outer[other]
            if wide.index == range.index and wide.x0 <= range.x0 and wide.x1 >= range.x1 and wide.y0 <= range.y0
                and wide.y1 >= range.y1 then
                found = true
            end
        end
        if not found then
            return false
        end
    end
    return true
end

function T.rangeText(ranges)
    local list = {}
    for index = 1, #ranges do
        local range = ranges[index]
        list[#list + 1] = string.format("%d:%d-%d/%d-%d", range.index, range.x0, range.x1, range.y0, range.y1)
    end
    return table.concat(list, ",")
end

function T.maskText(ranges)
    local list = {}
    for index = 1, #ranges do
        local masks = T.instanceMasks(ranges[index].part.instanceID)
        list[#list + 1] = masks and tostring(masks) or "-"
    end
    return table.concat(list, ",")
end

function T.embedText(ranges)
    local list = {}
    for index = 1, #ranges do
        local embeds = T.instanceEmbeds(ranges[index].part.instanceID)
        list[#list + 1] = embeds and tostring(embeds) or "-"
    end
    return table.concat(list, ",")
end

function T.stampOf(mapID, canvas, ranges, share, edges)
    local color = T.backdropColor()
    return { mapID, canvas, ranges[1] and ranges[1].view.width, ranges[1] and ranges[1].view.height, T.data(),
        share, color[1], color[2], color[3], edges, T.gradientFailed, T.rangeText(ranges), T.maskText(ranges),
        T.embedText(ranges) }
end

function T.sameStamp(a, b)
    if type(a) ~= "table" or type(b) ~= "table" or #a ~= #b then
        return false
    end
    for index = 1, #a do
        if a[index] ~= b[index] then
            return false
        end
    end
    return true
end

function T.inRange(range, x, y)
    return range and x >= range.x0 and x <= range.x1 and y >= range.y0 and y <= range.y1
end

function T.queueOf(ranges, seen)
    local near = {}
    for index = 1, #seen do
        near[seen[index].index] = seen[index]
    end
    local first, rest, wanted = {}, {}, {}
    for index = 1, #ranges do
        local range = ranges[index]
        local base = (range.index - 1) * T.PART_KEY
        local focus = near[range.index]
        local embeds = T.instanceEmbeds(range.part.instanceID)
        for y = range.y0, range.y1 do
            for x = range.x0, range.x1 do
                local fileID = T.tileFile(range.tiles, embeds, y * T.GRID + x)
                if fileID then
                    local key = base + y * T.GRID + x
                    local entry = { range = range, x = x, y = y, key = key, fileID = fileID }
                    wanted[key] = fileID
                    if T.inRange(focus, x, y) then
                        first[#first + 1] = entry
                    else
                        rest[#rest + 1] = entry
                    end
                end
            end
        end
    end
    local viewEnd = #first
    for index = 1, #rest do
        first[#first + 1] = rest[index]
    end
    return first, viewEnd, wanted
end

function T.layoutMoved(layout, mapID, canvas, ranges)
    if not layout then
        return true
    end
    return layout.mapID ~= mapID or layout.canvas ~= canvas or layout.stamp[3] ~= (ranges[1] and ranges[1].view.width)
        or layout.stamp[4] ~= (ranges[1] and ranges[1].view.height)
end

function T.restoreInfo(layout)
    local info = T.info
    info.drawn = layout.drawn
    info.masks = layout.masks
    info.maskFailed = layout.maskFailed
    info.strips = #T.strips
end

function T.beginLayout(ranges, seen, frame, canvas, mapID, fallback)
    T.activeColor = T.instanceWater(ranges[1] and ranges[1].part.instanceID)
    local share = T.applyBackdrop(frame, canvas)
    local queue, viewEnd, wanted = T.queueOf(ranges, seen)
    local edges = share > 0 and #queue <= T.STRIP_LIMIT
    local stamp = T.stampOf(mapID, canvas, ranges, share, edges)
    local layout = T.layout
    if layout and T.sameStamp(layout.stamp, stamp) then
        T.restoreInfo(layout)
        return false
    end
    local moved = T.layoutMoved(layout, mapID, canvas, ranges)
    for key, texture in pairs(T.active) do
        if wanted[key] ~= texture.tileID then
            T.release(texture)
            T.active[key] = nil
        elseif moved then
            texture:Hide()
        end
    end
    T.releaseStrips()
    local cached = T.allCached(queue)
    T.layout = { stamp = stamp, mapID = mapID, canvas = canvas, frame = frame, queue = queue, pos = 1,
        viewEnd = viewEnd, share = share, edges = edges, fallback = fallback, ranges = ranges, drawn = 0, masks = 0,
        maskFailed = 0, complete = false, cached = cached, instant = false }
    T.info.drawn, T.info.masks, T.info.maskFailed, T.info.strips = 0, 0, 0, 0
    local misses = T.cacheMisses
    local budget = T.BUDGET_PER_FRAME
    if cached then
        budget = math.max(1, math.min(#queue, T.MAX_TILES))
    end
    T.placeStep(budget)
    local layout = T.layout
    layout.instant = cached and layout.complete and T.cacheMisses == misses
    return true
end

function T.allCached(queue)
    if #queue == 0 then
        return false
    end
    local activeFiles = T.activeFiles()
    for index = 1, #queue do
        local fileID = queue[index].fileID
        if not T.hasFile(fileID, activeFiles) then
            return false
        end
        local texture = T.freeFile[fileID] or activeFiles[fileID]
        if texture and T.objectLoaded(texture) == false then
            return false
        end
    end
    return true
end

function T.placeTile(layout, entry)
    local frame, canvas, range = layout.frame, layout.canvas, entry.range
    local geo, lv, tiles = range.part.geo, range.view, range.tiles
    local instanceID = range.part.instanceID
    local x, y, key, fileID = entry.x, entry.y, entry.key, entry.fileID
    local texture = T.active[key]
    if texture and texture.tileID ~= fileID then
        T.release(texture)
        texture = nil
    end
    if not texture then
        texture = T.acquire(frame, fileID)
    end
    local width, height = lv.width, lv.height
    local tileWidth = -T.TILE / geo.westSpan * width
    local tileHeight = -T.TILE / geo.northSpan * height
    local nx, ny = T.toMap(geo, (T.CENTER - y) * T.TILE, (T.CENTER - x) * T.TILE)
    local rect = T.rect
    rect[1], rect[2] = lv.left + nx * width, -(lv.top + ny * height)
    rect[3], rect[4] = tileWidth, tileHeight
    texture:ClearAllPoints()
    texture:SetPoint("TOPLEFT", canvas, "TOPLEFT", rect[1], rect[2])
    texture:SetSize(tileWidth, tileHeight)
    texture:Show()
    local masks = T.instanceMasks(instanceID)
    local path = masks and masks[y * T.GRID + x] == true and T.maskPath(instanceID, x, y) or nil
    local masked = T.applyMask(frame, texture, path)
    if layout.edges and not masked then
        T.edges(frame, canvas, tiles, key, x, y, rect, layout.share)
    end
    T.active[key] = texture
    layout.drawn = layout.drawn + 1
end

function T.placeStep(budget)
    local layout = T.layout
    if not layout or layout.complete then
        return
    end
    local queue = layout.queue
    local info = T.info
    info.masks, info.maskFailed = layout.masks, layout.maskFailed
    local stop = math.min(#queue, layout.pos + budget - 1)
    for index = layout.pos, stop do
        T.placeTile(layout, queue[index])
    end
    layout.pos = stop + 1
    layout.masks, layout.maskFailed = info.masks, info.maskFailed
    if layout.pos > #queue then
        layout.complete = true
        layout.queue = T.EMPTY
    end
    T.restoreInfo(layout)
end

if type(ns.perfWrap) == "function" then
    T.placeStep = ns.perfWrap("terrain:place", T.placeStep)
end

function T.viewReady()
    local layout = T.layout
    return not layout or layout.complete or layout.pos > layout.viewEnd
end

function T.hiddenByCity(mapID)
    local caves = ns.caveMaps
    if type(caves) ~= "table" or type(caves.hidesTerrain) ~= "function" then
        return false
    end
    local ok, hidden = pcall(caves.hidesTerrain, mapID)
    return ok and not T.isSecret(hidden) and hidden == true
end

function T.dungeonHidden()
    if type(ns.overlaysSuppressedBy) ~= "function" then
        return false
    end
    local ok, hidden = pcall(ns.overlaysSuppressedBy, "dungeon")
    return ok and not T.isSecret(hidden) and hidden == true
end

function T.zoomReady()
    local scale, threshold = T.scale(), T.threshold()
    return scale ~= nil and threshold ~= nil and scale >= threshold - T.SCALE_EPSILON
end

function T.rebuild()
    local info = T.info
    info.visible, info.box, info.drawn, info.strips, info.total = 0, 0, 0, 0, 0
    info.masks, info.maskFailed = 0, 0
    info.composite = nil
    info.instanceID, info.scale, info.threshold = nil, nil, nil
    local mode = T.mode()
    info.mode = mode
    local mapID = T.mapID()
    info.mapID = mapID
    if T.dungeonHidden() then
        return T.hideAll("dungeon")
    end
    if mode == "off" then
        return T.hideAll("off")
    end
    if not mapID then
        return T.hideAll("nomap")
    end
    if T.hiddenByCity(mapID) then
        return T.hideAll("city")
    end
    if not T.data() then
        return T.hideAll("nodata")
    end
    local geo = T.geometry(mapID)
    info.instanceID = geo.instanceID
    info.composite = geo.composite or nil
    if not geo.composite then
        if not geo.instanceID then
            return T.hideAll("unmappable")
        end
        if not T.instanceTiles(geo.instanceID) then
            return T.hideAll("noinstance")
        end
        if not geo.ok then
            return T.hideAll("unmappable")
        end
    end
    info.scale, info.threshold = T.scale(), T.threshold()
    if mode == "zoom" and not T.zoomReady() then
        return T.fadeOut("scale")
    end
    local canvas = T.canvas()
    local viewport = canvas and T.viewport(canvas)
    local view = viewport and T.view(canvas, viewport)
    if not view then
        return T.hideAll("geometry")
    end
    local parts = T.parts(geo)
    local full, total, _, anyTiles = T.collect(parts, T.fullView(view), T.MARGIN)
    if not anyTiles then
        return T.hideAll("noinstance")
    end
    local seen, visible, box = T.collect(parts, view, T.MARGIN)
    info.visible, info.box, info.total = visible, box, total
    local ranges, fallback = full, false
    if total > T.MAX_TILES then
        fallback = true
        local count
        ranges, count = T.collect(parts, view, T.FALLBACK_MARGIN)
        if count > T.MAX_TILES then
            ranges, count = seen, visible
        end
        if count > T.MAX_TILES then
            info.visible = count
            return T.hideAll("toomany")
        end
    end
    if #ranges == 0 or #seen == 0 then
        return T.hideAll("geometry")
    end
    local frame = T.ensureFrame(canvas)
    if T.levelMap ~= mapID or T.levelSource ~= "pin" or T.levelDrift() then
        T.applyLevel(frame, canvas)
        T.levelMap = mapID
    end
    local fresh = T.beginLayout(ranges, seen, frame, canvas, mapID, fallback)
    info.reason = "ok"
    T.leaving = false
    local instant = fresh and T.layout and T.layout.instant == true
    if not T.shown then
        T.shown = true
        T.alpha = instant and 1 or 0
        T.appliedAlpha = T.alpha * T.targetAlpha()
        frame:SetAlpha(T.appliedAlpha)
        frame:Show()
    elseif instant and T.alpha < 1 then
        T.alpha = 1
    end
    info.instant = instant
    T.readView(canvas, viewport, T.viewSig)
    T.viewPending = false
    T.labelContext = { mapID = mapID, geo = geo, parts = parts, view = view, canvas = canvas, frame = frame,
        visible = visible, composite = geo.composite == true }
    T.updateLabels(T.labelContext)
end

function T.updateLabels(context)
    local labels = ns.mapLabels
    if type(labels) ~= "table" or type(labels.rebuild) ~= "function" then
        return
    end
    local ok, err = pcall(labels.rebuild, context)
    if not ok then
        T.remember(err)
    end
end

function T.labelView(context)
    local labels = ns.mapLabels
    if type(labels) ~= "table" or type(labels.updateView) ~= "function" then
        return true
    end
    local ok, result = pcall(labels.updateView, context)
    if not ok then
        T.remember(result)
        return true
    end
    return result ~= false
end

function T.readView(canvas, viewport, list)
    list[1] = canvas
    list[2] = T.numberOrNil(T.call(canvas, "GetLeft"))
    list[3] = T.numberOrNil(T.call(canvas, "GetTop"))
    list[4] = T.numberOrNil(T.call(canvas, "GetScale"))
    list[5] = T.numberOrNil(T.call(canvas, "GetEffectiveScale"))
    list[6] = T.numberOrNil(T.call(viewport, "GetLeft"))
    list[7] = T.numberOrNil(T.call(viewport, "GetTop"))
    list[8] = T.numberOrNil(T.call(viewport, "GetWidth"))
    list[9] = T.numberOrNil(T.call(viewport, "GetHeight"))
    list[10] = T.numberOrNil(T.call(viewport, "GetEffectiveScale"))
end

function T.viewMoved(canvas, viewport)
    local current, previous = T.viewScratch, T.viewSig
    T.readView(canvas, viewport, current)
    local moved = false
    for index = 1, T.VIEW_SIZE do
        if current[index] ~= previous[index] then
            moved = true
        end
        previous[index] = current[index]
    end
    return moved
end

function T.viewStep(elapsed)
    T.sinceView = T.sinceView + elapsed
    local due = T.sinceView >= T.VIEW_GAP
    if not due and not T.viewPending then
        return
    end
    if due then
        T.sinceView = 0
    end
    local context = T.labelContext
    if not T.shown or T.leaving or not context or not T.layout then
        return
    end
    local canvas = context.canvas
    local viewport = T.viewport(canvas)
    if not viewport then
        return
    end
    if due and T.viewMoved(canvas, viewport) then
        local view = T.view(canvas, viewport)
        if not view then
            return
        end
        local seen, visible, box = T.collect(context.parts, view, T.MARGIN)
        T.info.visible, T.info.box = visible, box
        if T.layout.fallback and not T.covers(T.layout.ranges, seen) then
            T.dirty = true
            return
        end
        local fresh = {}
        for key, value in pairs(context) do
            fresh[key] = value
        end
        fresh.view, fresh.visible = view, visible
        T.labelContext = fresh
        T.viewPending = true
    end
    if T.viewPending then
        T.viewPending = not T.labelView(T.labelContext)
    end
end

if type(ns.perfWrap) == "function" then
    T.viewStep = ns.perfWrap("terrain:view", T.viewStep)
end

function T.readSignature(list)
    local canvas = T.canvas()
    local mode = T.mode()
    list[1] = T.mapID()
    list[2] = mode
    list[3] = T.data()
    list[4] = canvas
    list[5] = canvas and T.numberOrNil(T.call(canvas, "GetWidth")) or nil
    list[6] = canvas and T.numberOrNil(T.call(canvas, "GetHeight")) or nil
    list[7] = T.backdropShare()
    list[8] = T.targetAlpha()
    list[9] = mode == "zoom" and T.zoomReady()
    list[10] = T.dungeonHidden()
end

function T.changed()
    local current = T.scratch
    T.readSignature(current)
    local previous = T.sig
    if (previous[1] == nil or previous[4] == nil) and current[1] ~= nil and current[4] ~= nil then
        T.opened()
    end
    local changed = false
    for index = 1, T.SIG_SIZE do
        if current[index] ~= previous[index] then
            changed = true
        end
        previous[index] = current[index]
    end
    return changed
end

function T.opened()
    if T.sinceBuild < T.REBUILD_GAP then
        T.sinceBuild = T.REBUILD_GAP
    end
end

function T.onMapShow()
    T.opened()
end

function T.fade(elapsed)
    if not T.shown or not T.frame then
        return
    end
    if T.leaving then
        T.alpha = math.max(0, T.alpha - elapsed / T.FADE)
        if T.alpha <= 0 then
            return T.hideAll(T.info.reason)
        end
    elseif T.alpha < 1 and T.viewReady() then
        T.alpha = math.min(1, T.alpha + elapsed / T.FADE)
    end
    local value = T.alpha * T.targetAlpha()
    if value ~= T.appliedAlpha then
        T.appliedAlpha = value
        T.frame:SetAlpha(value)
    end
end

function T.ensureProgress()
    if T.progress then
        return T.progress
    end
    local container = T.container()
    if not container or type(CreateFrame) ~= "function" then
        return nil
    end
    local frame = T.pcallValue(CreateFrame, "Frame", nil, container)
    if type(frame) ~= "table" then
        return nil
    end
    pcall(frame.SetSize, frame, T.PROGRESS_WIDTH, T.PROGRESS_HEIGHT)
    pcall(frame.SetPoint, frame, "BOTTOM", container, "BOTTOM", 0, T.PROGRESS_Y)
    pcall(frame.SetFrameStrata, frame, "HIGH")
    pcall(frame.EnableMouse, frame, false)
    local text = T.pcallValue(frame.CreateFontString, frame, nil, "OVERLAY", "GameFontNormal")
    if type(text) ~= "table" then
        return nil
    end
    pcall(text.SetPoint, text, "BOTTOM", frame, "BOTTOM", 0, 0)
    pcall(text.SetJustifyH, text, "CENTER")
    pcall(text.SetShadowOffset, text, 1, -1)
    pcall(text.SetShadowColor, text, 0, 0, 0, 1)
    frame.text = text
    pcall(frame.Hide, frame)
    T.progress = frame
    return frame
end

function T.hideProgress()
    local frame = T.progress
    if frame then
        pcall(frame.Hide, frame)
    end
    return false
end

function T.progressWanted()
    local instanceID = T.info.instanceID
    if not instanceID or T.progressDone[instanceID] or T.mode() == "off" or T.dungeonHidden() then
        return nil
    end
    return instanceID
end

function T.updateProgress()
    local instanceID = T.progressWanted()
    if not instanceID then
        return T.hideProgress()
    end
    local loaded, total = T.preloadProgress(instanceID)
    if loaded == nil or total <= 0 then
        return T.hideProgress()
    end
    if loaded >= total then
        T.progressDone[instanceID] = true
        return T.hideProgress()
    end
    local frame = T.ensureProgress()
    if not frame then
        return false
    end
    if loaded ~= T.progressLoaded or total ~= T.progressTotal then
        T.progressLoaded, T.progressTotal = loaded, total
        pcall(frame.text.SetText, frame.text, string.format(L.TERRAIN_LOADING_TILES, loaded, total))
    end
    pcall(frame.Show, frame)
    return true
end

function T.progressStep(elapsed)
    T.sinceProgress = T.sinceProgress + elapsed
    if T.sinceProgress < T.PROGRESS_GAP then
        return
    end
    T.sinceProgress = 0
    T.updateProgress()
end

function T.step(elapsed)
    T.sinceBuild = T.sinceBuild + elapsed
    T.sinceLevel = T.sinceLevel + elapsed
    if T.changed() then
        T.dirty = true
    end
    if T.dirty and T.sinceBuild >= T.REBUILD_GAP then
        T.sinceBuild = 0
        T.dirty = false
        T.rebuild()
    elseif T.shown and T.layout and not T.layout.complete then
        T.placeStep(T.BUDGET_PER_FRAME)
    elseif T.sinceLevel >= T.LEVEL_GAP then
        T.sinceLevel = 0
        T.checkLevel()
    end
    T.viewStep(elapsed)
    T.fade(elapsed)
    T.progressStep(elapsed)
    T.refreshButton()
    T.hideLegendLater()
end

if type(ns.perfWrap) == "function" then
    T.step = ns.perfWrap("terrain", T.step)
end

function T.onUpdate(_, elapsed)
    elapsed = T.numberOrNil(elapsed) or 0
    if type(ns.mapQuiet) == "function" and ns.mapQuiet("terrain") then
        if T.frame then
            pcall(T.frame.Hide, T.frame)
        end
        T.hideProgress()
        T.dirty = true
        return
    end
    if T.pause > 0 then
        T.pause = T.pause - elapsed
        return
    end
    local ok, err = pcall(T.step, elapsed)
    if not ok then
        T.remember(err)
        T.pause = T.PAUSE
        T.dirty = true
    end
end

function T.ensureDriver()
    if T.driver or type(WorldMapFrame) ~= "table" or type(CreateFrame) ~= "function" then
        return
    end
    local driver = CreateFrame("Frame", nil, WorldMapFrame)
    driver:SetScript("OnUpdate", T.onUpdate)
    T.driver = driver
    T.ensureButton()
end

function T.onButton(button)
    local ok, err = pcall(T.cycle)
    if not ok then
        T.remember(err)
        return
    end
    if T.buttonHover then
        ok, err = pcall(T.buttonEnter, button or T.button)
        if not ok then
            T.remember(err)
        end
    end
end

T.iconPaths = {}

function T.iconList(mode)
    return T.BUTTON_ICONS[mode] or T.BUTTON_ICONS[T.DEFAULT]
end

function T.iconFound(path)
    if type(GetFileIDFromPath) ~= "function" then
        return true
    end
    local fileID = T.numberOrNil(T.pcallValue(GetFileIDFromPath, path))
    return fileID ~= nil and fileID > 0
end

function T.loadIcon(texture, path)
    if type(GetFileIDFromPath) == "function" then
        if not T.iconFound(path) then
            return false
        end
        return pcall(texture.SetTexture, texture, path) == true
    end
    local ok, result = pcall(texture.SetTexture, texture, path)
    if not ok or (not T.isSecret(result) and result == false) then
        return false
    end
    return true
end

function T.applyIcon(texture, mode)
    local list = T.iconList(mode)
    local known = T.iconPaths[mode]
    if known and T.loadIcon(texture, known) then
        return known
    end
    for index = 1, #list do
        local path = list[index]
        if path ~= known and T.loadIcon(texture, path) then
            T.iconPaths[mode] = path
            return path
        end
    end
    return nil
end

function T.buttonIcon(mode)
    mode = mode or T.mode()
    local known = T.iconPaths[mode]
    if known then
        return known
    end
    local list = T.iconList(mode)
    for index = 1, #list do
        if T.iconFound(list[index]) then
            return list[index]
        end
    end
    return list[1]
end

function T.roundLayer(button, layer, sublevel, size)
    local texture = button:CreateTexture(nil, layer, nil, sublevel)
    texture:SetSize(size, size)
    texture:SetPoint("CENTER", button, "CENTER", 0, 0)
    return texture
end

function T.roundMask(texture)
    if type(texture.SetMask) == "function" then
        pcall(texture.SetMask, texture, T.BUTTON_MASK)
    end
end

function T.buttonEnter(button)
    T.buttonHover = true
    T.legendEnter()
    local tip = type(ns.tip) == "function" and ns.tip() or nil
    if type(tip) ~= "table" then
        return
    end
    if type(ns.mapTooltipOwner) == "function" then
        local legend = T.legend
        if legend and legend.visible then
            ns.mapTooltipOwner(legend)
        else
            ns.mapTooltipOwner(button)
        end
    end
    pcall(tip.AddLine, tip, L.TERRAIN_VIEW_TITLE, 1, 1, 1)
    pcall(tip.AddLine, tip, string.format(L.TERRAIN_BTN_ACTIVE, T.viewText(T.mode())), 1, 0.82, 0)
    pcall(tip.AddLine, tip, string.format(L.TERRAIN_BTN_NEXT, T.viewText(T.nextMode())), 0.75, 0.75, 0.75)
    pcall(tip.Show, tip)
end

function T.buttonLeave()
    T.buttonHover = false
    T.legendLeave()
    local tip = type(ns.tip) == "function" and ns.tip() or nil
    if type(tip) == "table" then
        pcall(tip.Hide, tip)
    end
end

T.legendUntil = 0
T.legendHover = false
T.buttonHover = false

function T.mouseOver(frame)
    if type(frame) ~= "table" or type(MouseIsOver) ~= "function" then
        return false
    end
    local ok, over = pcall(MouseIsOver, frame)
    return ok and not T.isSecret(over) and over ~= nil and over ~= false
end

function T.legendAllowed()
    local button = T.button
    if not button or button.dungeonHidden or T.dungeonHidden() then
        return false
    end
    local shown = T.call(WorldMapFrame, "IsShown")
    return not T.isSecret(shown) and shown ~= nil and shown ~= false
end

function T.legendEdge(legend)
    local edge = legend:CreateTexture(nil, "BORDER")
    pcall(edge.SetColorTexture, edge, T.BUTTON_RING_COLOR[1], T.BUTTON_RING_COLOR[2], T.BUTTON_RING_COLOR[3], 1)
    return edge
end

function T.legendBorder(legend)
    local top = T.legendEdge(legend)
    top:SetPoint("TOPLEFT", legend, "TOPLEFT", 0, 0)
    top:SetPoint("TOPRIGHT", legend, "TOPRIGHT", 0, 0)
    top:SetHeight(1)
    local bottom = T.legendEdge(legend)
    bottom:SetPoint("BOTTOMLEFT", legend, "BOTTOMLEFT", 0, 0)
    bottom:SetPoint("BOTTOMRIGHT", legend, "BOTTOMRIGHT", 0, 0)
    bottom:SetHeight(1)
    local left = T.legendEdge(legend)
    left:SetPoint("TOPLEFT", legend, "TOPLEFT", 0, 0)
    left:SetPoint("BOTTOMLEFT", legend, "BOTTOMLEFT", 0, 0)
    left:SetWidth(1)
    local right = T.legendEdge(legend)
    right:SetPoint("TOPRIGHT", legend, "TOPRIGHT", 0, 0)
    right:SetPoint("BOTTOMRIGHT", legend, "BOTTOMRIGHT", 0, 0)
    right:SetWidth(1)
    legend.edges = { top, bottom, left, right }
end

function T.legendRow(legend, mode, index)
    local row = CreateFrame("Button", nil, legend)
    local offset = -(T.LEGEND_PAD + (index - 1) * T.LEGEND_ROW)
    row.mode = mode
    row:SetHeight(T.LEGEND_ROW)
    row:SetPoint("TOPLEFT", legend, "TOPLEFT", 1, offset)
    row:SetPoint("TOPRIGHT", legend, "TOPRIGHT", -1, offset)
    pcall(row.SetFrameLevel, row, T.BUTTON_LEVEL + 2)
    pcall(row.EnableMouse, row, true)
    local glow = row:CreateTexture(nil, "HIGHLIGHT")
    pcall(glow.SetColorTexture, glow, 1, 1, 1, T.LEGEND_HOVER_ALPHA)
    glow:SetAllPoints(row)
    local dot = row:CreateTexture(nil, "ARTWORK")
    dot:SetSize(T.LEGEND_DOT, T.LEGEND_DOT)
    dot:SetPoint("LEFT", row, "LEFT", T.LEGEND_DOT_X, 0)
    pcall(dot.SetColorTexture, dot, T.BUTTON_RING_COLOR[1], T.BUTTON_RING_COLOR[2], T.BUTTON_RING_COLOR[3], 1)
    T.roundMask(dot)
    pcall(dot.Hide, dot)
    local icon = row:CreateTexture(nil, "ARTWORK")
    icon:SetSize(T.LEGEND_ICON, T.LEGEND_ICON)
    icon:SetPoint("LEFT", row, "LEFT", T.LEGEND_ICON_X, 0)
    row.iconFile = T.applyIcon(icon, mode)
    local text = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    text:SetPoint("LEFT", row, "LEFT", T.LEGEND_TEXT_X, 0)
    text:SetPoint("RIGHT", row, "RIGHT", -T.LEGEND_PAD, 0)
    pcall(text.SetJustifyH, text, "LEFT")
    pcall(text.SetWordWrap, text, false)
    row.glow = glow
    row.dot = dot
    row.icon = icon
    row.text = text
    row:SetScript("OnClick", T.onLegendRow)
    if type(ns.hoverRegister) == "function" then
        ns.hoverRegister(row, T.safeHover(T.legendEnter), T.safeHover(T.legendLeave))
    end
    return row
end

function T.ensureLegend()
    if T.legend then
        return T.legend
    end
    local button = T.button
    if not button or type(WorldMapFrame) ~= "table" or type(CreateFrame) ~= "function" then
        return nil
    end
    local legend = CreateFrame("Frame", nil, WorldMapFrame)
    local strata = T.call(button, "GetFrameStrata")
    if type(strata) == "string" and not T.isSecret(strata) then
        pcall(legend.SetFrameStrata, legend, strata)
    end
    pcall(legend.SetFrameLevel, legend, T.BUTTON_LEVEL + 1)
    legend:ClearAllPoints()
    legend:SetPoint("BOTTOMLEFT", button, "TOPLEFT", 0, T.LEGEND_GAP)
    pcall(legend.EnableMouse, legend, true)
    local back = legend:CreateTexture(nil, "BACKGROUND")
    pcall(back.SetColorTexture, back, T.BUTTON_DISC_COLOR[1], T.BUTTON_DISC_COLOR[2], T.BUTTON_DISC_COLOR[3],
        T.LEGEND_ALPHA)
    back:SetAllPoints(legend)
    legend.back = back
    T.legendBorder(legend)
    legend.rows = {}
    for index = 1, #T.LEGEND_MODES do
        legend.rows[index] = T.legendRow(legend, T.LEGEND_MODES[index], index)
    end
    legend.visible = false
    pcall(legend.Hide, legend)
    if type(ns.hoverRegister) == "function" then
        ns.hoverRegister(legend, T.safeHover(T.legendEnter), T.safeHover(T.legendLeave))
    end
    T.legend = legend
    return legend
end

function T.textWidth(text)
    local measure = text.GetUnboundedStringWidth or text.GetStringWidth
    if type(measure) ~= "function" then
        return 0
    end
    local ok, width = pcall(measure, text)
    if not ok or T.isSecret(width) then
        return 0
    end
    return T.numberOrNil(width) or 0
end

function T.refreshLegend()
    local legend = T.legend
    if not legend then
        return
    end
    local mode = T.mode()
    local changed = legend.shownMode ~= mode
    local rows = legend.rows
    for index = 1, #rows do
        local row = rows[index]
        local label = T.viewText(row.mode)
        if row.shownText ~= label then
            row.shownText = label
            pcall(row.text.SetText, row.text, label)
            changed = true
        end
    end
    if not changed then
        return
    end
    legend.shownMode = mode
    local count, widest = 0, 0
    for index = 1, #rows do
        local row = rows[index]
        local active = row.mode == mode
        if row.mode ~= "always" or active then
            count = count + 1
            local color = active and T.LEGEND_ACTIVE_COLOR or T.LEGEND_IDLE_COLOR
            pcall(row.text.SetTextColor, row.text, color[1], color[2], color[3])
            if active then
                pcall(row.dot.Show, row.dot)
            else
                pcall(row.dot.Hide, row.dot)
            end
            row.active = active
            pcall(row.Show, row)
            widest = math.max(widest, T.textWidth(row.text))
        else
            row.active = false
            pcall(row.Hide, row)
        end
    end
    local width = math.min(T.LEGEND_MAX_WIDTH, math.floor(widest + 0.5) + T.LEGEND_EXTRA)
    local height = count * T.LEGEND_ROW + 2 * T.LEGEND_PAD
    if legend.shownWidth ~= width or legend.shownHeight ~= height then
        legend.shownWidth, legend.shownHeight = width, height
        legend:SetSize(width, height)
    end
end

function T.showLegend(seconds)
    if not T.legendAllowed() then
        return false
    end
    local legend = T.ensureLegend()
    if not legend then
        return false
    end
    T.refreshLegend()
    seconds = T.numberOrNil(seconds)
    if seconds then
        local deadline = T.now() + seconds
        if deadline > T.legendUntil then
            T.legendUntil = deadline
        end
    end
    if not legend.visible then
        legend.visible = true
        pcall(legend.Show, legend)
    end
    return true
end

function T.hideLegend()
    local legend = T.legend
    if not legend or not legend.visible then
        return
    end
    legend.visible = false
    pcall(legend.Hide, legend)
end

function T.hideLegendLater()
    local legend = T.legend
    if not legend or not legend.visible or T.legendHover then
        return
    end
    if T.now() < T.legendUntil then
        return
    end
    if T.mouseOver(T.button) or T.mouseOver(legend) then
        return
    end
    T.hideLegend()
end

function T.legendEnter()
    T.legendHover = true
    T.showLegend(nil)
end

function T.legendLeave()
    T.legendHover = false
    local linger = T.now() + T.LEGEND_LINGER
    if linger > T.legendUntil then
        T.legendUntil = linger
    end
end

function T.chooseView(mode)
    if not T.setMode(mode) then
        return false
    end
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, "BMAPS_TERRAIN")
    end
    T.refreshLegend()
    T.showLegend(T.LEGEND_SECONDS)
    return true
end

function T.onLegendRow(row)
    local ok, err = pcall(T.chooseView, type(row) == "table" and row.mode or nil)
    if not ok then
        T.remember(err)
    end
end

function T.safeHover(fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            T.remember(err)
        end
    end
end

function T.roundButton(parent)
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(T.BUTTON_SIZE, T.BUTTON_SIZE)
    local ring = T.roundLayer(button, "BACKGROUND", 0, T.BUTTON_SIZE)
    pcall(ring.SetColorTexture, ring, T.BUTTON_RING_COLOR[1], T.BUTTON_RING_COLOR[2], T.BUTTON_RING_COLOR[3], 1)
    T.roundMask(ring)
    local disc = T.roundLayer(button, "BACKGROUND", 1, T.BUTTON_DISC)
    pcall(disc.SetColorTexture, disc, T.BUTTON_DISC_COLOR[1], T.BUTTON_DISC_COLOR[2], T.BUTTON_DISC_COLOR[3], 1)
    T.roundMask(disc)
    local highlight = T.roundLayer(button, "HIGHLIGHT", 0, T.BUTTON_SIZE)
    pcall(highlight.SetTexture, highlight, T.BUTTON_HIGHLIGHT)
    pcall(highlight.SetBlendMode, highlight, "ADD")
    button.ring = ring
    button.disc = disc
    button.highlight = highlight
    local strata = T.call(WorldMapFrame, "GetFrameStrata")
    if type(strata) == "string" and not T.isSecret(strata) then
        pcall(button.SetFrameStrata, button, strata)
    end
    pcall(button.SetFrameLevel, button, T.BUTTON_LEVEL)
    pcall(button.EnableMouse, button, true)
    return button
end

function T.ensureButton()
    if T.button or type(WorldMapFrame) ~= "table" or type(CreateFrame) ~= "function" then
        return
    end
    local button = T.roundButton(WorldMapFrame)
    local icon = T.roundLayer(button, "ARTWORK", 0, T.BUTTON_ICON)
    T.roundMask(icon)
    button.icon = icon
    local anchor = T.container() or WorldMapFrame
    button:ClearAllPoints()
    button:SetPoint("BOTTOMLEFT", anchor, "BOTTOMLEFT", T.BUTTON_X, T.BUTTON_Y)
    button:SetScript("OnClick", T.onButton)
    if type(ns.hoverRegister) == "function" then
        ns.hoverRegister(button, T.safeHover(T.buttonEnter), T.safeHover(T.buttonLeave))
    end
    T.button = button
    T.refreshButton()
end

function T.refreshButton()
    T.updateButton()
    T.refreshLocate()
end

function T.refreshLocate()
    local locate = ns.mapLocate
    if type(locate) ~= "table" or type(locate.refresh) ~= "function" then
        return
    end
    local ok, err = pcall(locate.refresh)
    if not ok then
        T.remember(err)
    end
end

function T.updateButton()
    local button = T.button
    if not button or not button.icon then
        return
    end
    local hidden = T.dungeonHidden()
    if button.dungeonHidden ~= hidden then
        button.dungeonHidden = hidden
        if hidden then
            pcall(button.Hide, button)
        else
            pcall(button.Show, button)
        end
    end
    if hidden then
        T.hideLegend()
    elseif T.legend and T.legend.visible then
        T.refreshLegend()
    end
    local mode = T.mode()
    if button.shownMode == mode then
        return
    end
    button.shownMode = mode
    button.shownIcon = T.applyIcon(button.icon, mode)
end

function T.bindingTexts()
    local header, name = L.BINDING_HEADER, L.BINDING_TERRAIN_TOGGLE
    if type(header) == "string" then
        _G.BINDING_HEADER_BETTERMAPS = header
    end
    if type(name) == "string" then
        _G.BINDING_NAME_BETTERMAPS_TERRAIN_TOGGLE = name
    end
end

function T.bindingToggle()
    local ok, err = pcall(T.cycle)
    if not ok then
        T.remember(err)
        return
    end
    T.say(string.format(L.TERRAIN_CMD_SET, T.modeText(T.mode())))
end

_G.BetterMaps_ToggleTerrain = T.bindingToggle

function T.trySetup()
    local ok, err = pcall(T.ensureDriver)
    if not ok then
        T.remember(err)
    end
    ok, err = pcall(T.bindingTexts)
    if not ok then
        T.remember(err)
    end
end

function T.playerTile()
    if type(C_Map) ~= "table" or type(C_Map.GetBestMapForUnit) ~= "function"
        or type(C_Map.GetPlayerMapPosition) ~= "function" then
        return nil
    end
    local mapID = T.numberOrNil(T.pcallValue(C_Map.GetBestMapForUnit, "player"))
    if not mapID then
        return nil
    end
    local position = T.pcallValue(C_Map.GetPlayerMapPosition, mapID, "player")
    local px, py = T.vectorXY(position)
    if not px then
        return nil
    end
    local instanceID, a, b = T.worldPos(mapID, px, py)
    if not instanceID then
        return nil
    end
    local geo = T.geometry(mapID)
    if geo.composite then
        for _, part in ipairs(geo.parts) do
            if part.instanceID == instanceID then
                geo = part.geo
            end
        end
        if geo.composite then
            return nil
        end
    end
    local north, west = a, b
    if geo.ok and geo.swap then
        north, west = b, a
    end
    local x, y = T.tileOf(geo, north, west)
    if x < 0 or x >= T.GRID or y < 0 or y >= T.GRID then
        return nil
    end
    local tiles = T.instanceTiles(instanceID)
    local fileID = tiles and T.tileFile(tiles, T.instanceEmbeds(instanceID), y * T.GRID + x)
    return x, y, fileID, instanceID
end

function T.reasonText(reason)
    local key = "TERRAIN_R_" .. string.upper(tostring(reason or "closed"))
    local text = L[key]
    if type(text) ~= "string" or text == key then
        return tostring(reason)
    end
    if reason == "toomany" then
        return string.format(text, T.info.visible or 0, T.MAX_TILES)
    end
    return text
end

function T.numberText(value)
    value = T.numberOrNil(value)
    if not value then
        return L.MAPDBG_UNREADABLE
    end
    return string.format("%.2f", value)
end

function T.valueText(value)
    if value == nil then
        return "-"
    end
    if T.isSecret(value) then
        return L.STATE_SECRET
    end
    return tostring(value)
end

function T.dataText()
    if not T.data() then
        return L.TERRAIN_NO_DATA
    end
    return T.valueText(ns.mapTilesBuild)
end

function T.countTiles(tiles)
    local count = 0
    if type(tiles) == "table" then
        for _ in pairs(tiles) do
            count = count + 1
        end
    end
    return count
end

function T.countMasks(instanceID)
    local masks = T.instanceMasks(instanceID)
    if not masks then
        return 0
    end
    return T.countTiles(masks)
end

function T.debug()
    local ok, err = pcall(T.rebuild)
    if not ok then
        T.remember(err)
    end
    local info = T.info
    local mapID = info.mapID or T.mapID()
    local instanceID = info.instanceID
    local geo = mapID and T.geometry(mapID)
    if not instanceID and geo then
        instanceID = geo.instanceID
    end
    local instanceText, tileText = T.valueText(instanceID), L.TERRAIN_NONE
    local tiles = T.instanceTiles(instanceID)
    if tiles then
        tileText = tostring(T.countTiles(tiles))
    end
    if geo and geo.composite then
        local ids, total = {}, 0
        for _, part in ipairs(geo.parts) do
            ids[#ids + 1] = tostring(part.instanceID)
            total = total + T.countTiles(T.instanceTiles(part.instanceID))
        end
        instanceText, tileText = table.concat(ids, "+"), tostring(total)
    end
    local maskTotal = 0
    if geo and geo.composite then
        for _, part in ipairs(geo.parts) do
            maskTotal = maskTotal + T.countMasks(part.instanceID)
        end
    else
        maskTotal = T.countMasks(instanceID)
    end
    T.say(string.format(L.TERRAIN_DBG_MODE, T.modeText(T.mode()), T.reasonText(info.reason)))
    T.say(string.format(L.TERRAIN_DBG_MAP, T.valueText(mapID), instanceText, T.dataText(), tileText))
    T.say(string.format(L.TERRAIN_DBG_COUNT, tostring(info.visible or 0), tostring(info.drawn or 0),
        T.numberText(info.scale or T.scale()), T.numberText(info.threshold or T.threshold())))
    T.say(string.format(L.TERRAIN_DBG_MASKS, tostring(maskTotal), tostring(info.masks or 0),
        tostring(info.maskFailed or 0), T.maskApiMissing and L.STATE_NO or L.STATE_YES))
    local frameLevel = T.frame and T.numberOrNil(T.call(T.frame, "GetFrameLevel"))
    local pinLevel = T.pinLevel(T.explorationPin())
    local otherLevel, otherTemplate = T.otherPin()
    local otherText = L.TERRAIN_NONE
    if otherLevel then
        otherText = string.format("%d (%s)", otherLevel, T.valueText(otherTemplate))
    end
    local sourceText = T.levelSource == "pin" and L.TERRAIN_LEVEL_PIN or L.TERRAIN_LEVEL_CANVAS
    T.say(string.format(L.TERRAIN_DBG_LEVELS, pinLevel and tostring(pinLevel) or L.TERRAIN_NONE,
        frameLevel and tostring(frameLevel) or L.TERRAIN_NONE, sourceText, otherText))
    T.say(string.format(L.TERRAIN_DBG_LEVELFIX, T.pinLevelValue and tostring(T.pinLevelValue) or L.TERRAIN_NONE,
        frameLevel and tostring(frameLevel) or L.TERRAIN_NONE, tostring(T.levelFixes or 0)))
    local ok, x, y, fileID = pcall(T.playerTile)
    if ok and x then
        T.say(string.format(L.TERRAIN_DBG_PLAYER, x, y, fileID and tostring(fileID) or L.TERRAIN_NONE))
    else
        T.say(string.format(L.TERRAIN_DBG_PLAYER_NONE))
    end
    T.say(string.format(L.TERRAIN_DBG_ERROR, T.lastError and T.lastError or L.TERRAIN_NONE))
end

function T.summary()
    T.say(string.format(L.MAPDBG_TERRAIN, T.modeText(T.mode()), tostring(T.info.drawn or 0),
        T.reasonText(T.info.reason)))
end

function T.stateText()
    return string.format(L.TERRAIN_CMD_STATE, T.modeText(T.mode()), T.dataText())
end

function T.command(args)
    if type(args) ~= "table" then
        args = {}
    end
    local value = args[1]
    if value == nil then
        T.say(T.stateText())
        return
    end
    if value == "debug" then
        T.debug()
        return
    end
    if type(value) == "string" and not T.isSecret(value) and T.TOGGLE_WORDS[string.lower(value)] then
        if T.cycle() then
            T.say(string.format(L.TERRAIN_CMD_SET, T.modeText(T.mode())))
        end
        return
    end
    if not T.setMode(value) then
        T.say(L.TERRAIN_CMD_INVALID)
        return
    end
    T.say(string.format(L.TERRAIN_CMD_SET, T.modeText(T.mode())))
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, "BMAPS_TERRAIN")
    end
end

function T.onEvent(event, ...)
    if T.isSecret(event) or type(event) ~= "string" then
        return
    end
    if event == "ADDON_LOADED" then
        local name = ...
        if T.isSecret(name) or name ~= "Blizzard_WorldMap" then
            return
        end
    end
    T.trySetup()
end

if type(ns.onMapShow) == "function" then
    ns.onMapShow(T.onMapShow)
end

T.trySetup()

pcall(function()
    local events = CreateFrame("Frame")
    events:SetScript("OnEvent", function(_, event, ...)
        local ok, err = pcall(T.onEvent, event, ...)
        if not ok then
            T.remember(err)
        end
    end)
    for _, name in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD" }) do
        pcall(events.RegisterEvent, events, name)
    end
    T.eventFrame = events
end)
