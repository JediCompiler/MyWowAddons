local ADDON, ns = ...
local L = ns.L

local E = {}
ns.mapExplore = E

E.ZONE_TYPE = 3
E.LAYER_WIDTH = 1002
E.LAYER_HEIGHT = 668
E.TILE = 256
E.FILE_MIN = 16
E.GAP = 0.25
E.PAUSE = 2
E.PIN_OFFSET = 2
E.FALLBACK_LEVEL = 6
E.TERRAIN_OFFSET = 1
E.EXPLORATION = "MapExplorationPinTemplate"
E.LAYER = "ARTWORK"
E.FILTER = "TRILINEAR"
E.KEY = "exploreMode"
E.ALPHA_KEY = "exploreShadeAlpha"
E.VAR = "BMAPS_EXPLOREMODE"
E.ALPHA_VAR = "BMAPS_EXPLORESHADE"
E.ALPHA_MIN = 10
E.ALPHA_MAX = 80
E.ALPHA_STEP = 5
E.ALPHA_DEFAULT = 35
E.SIG_SIZE = 13
E.EVENT = "MAP_EXPLORATION_UPDATED"
E.SETUP_EVENTS = { "ADDON_LOADED", "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD" }
E.LEATRIX = "Leatrix_Maps"
E.MAPUTILS = "MapUtils"
E.OPENMAP = "OpenMap"
E.MODES = { show = true, dim = true, hide = true }
E.ORDER = { "show", "dim", "hide" }
E.NEXT = { show = "dim", dim = "hide", hide = "show" }
E.DEFAULT_MODE = "show"
E.MODE_TEXT = { show = "EXPLORE_MODE_SHOW", dim = "EXPLORE_MODE_DIM", hide = "EXPLORE_MODE_HIDE" }
E.WORDS = { on = "dim", an = "dim", ein = "dim", ["1"] = "dim", yes = "dim", ja = "dim",
    off = "hide", aus = "hide", ["0"] = "hide", no = "hide", nein = "hide",
    anzeigen = "show", aufdecken = "show", show = "show",
    abdunkeln = "dim", dim = "dim", dunkel = "dim",
    ausblenden = "hide", blizzard = "hide", hide = "hide", leer = "hide" }
E.TOGGLE = { toggle = true, umschalten = true, wechseln = true }
E.STRENGTH = { ["st\195\164rke"] = true, staerke = true, starke = true, strength = true, alpha = true }
E.STRENGTH[string.lower("st\195\164rke")] = true
E.STRENGTH[string.lower("ST\195\132RKE")] = true
E.EMPTY = {}

E.frame = nil
E.canvasRef = nil
E.driver = nil
E.eventFrame = nil
E.used = {}
E.free = {}
E.textureCount = 0
E.sig = {}
E.scratch = {}
E.dirty = true
E.since = E.GAP
E.pause = 0
E.lastError = nil
E.info = { reason = "closed", mapID = nil, artID = nil, layer = nil, total = 0, explored = 0, unexplored = 0,
    drawn = 0, mode = nil, foreign = nil, builds = 0 }

function E.isSecret(value)
    if type(ns.isSecret) == "function" then
        return ns.isSecret(value)
    end
    if issecretvalue and issecretvalue(value) then
        return true
    end
    return false
end

function E.numberOrNil(value)
    if E.isSecret(value) or type(value) ~= "number" then
        return nil
    end
    if value ~= value or value == math.huge or value == -math.huge then
        return nil
    end
    return value
end

function E.call(object, method, ...)
    if type(object) ~= "table" or type(object[method]) ~= "function" then
        return nil
    end
    local ok, value = pcall(object[method], object, ...)
    if ok then
        return value
    end
    return nil
end

function E.field(object, key)
    if type(object) ~= "table" then
        return nil
    end
    local ok, value = pcall(function()
        return object[key]
    end)
    if not ok or E.isSecret(value) then
        return nil
    end
    return value
end

function E.say(text)
    if type(ns.say) == "function" then
        ns.say(text)
    elseif type(print) == "function" then
        print(text)
    end
end

function E.remember(err)
    local ok, text = pcall(tostring, err)
    E.lastError = ok and text or "?"
    if type(ns.errorLog) == "table" and type(ns.errorLog.module) == "function" then
        pcall(ns.errorLog.module, "MapExplore", E.lastError)
    end
end

function E.db()
    if type(ns.getDB) == "function" then
        local ok, db = pcall(ns.getDB)
        if ok and type(db) == "table" then
            return db
        end
    end
    return E.EMPTY
end

function E.normalize(value)
    if E.isSecret(value) or type(value) ~= "string" or not E.MODES[value] then
        return nil
    end
    return value
end

function E.mode()
    return E.normalize(E.db()[E.KEY]) or E.DEFAULT_MODE
end

function E.enabled()
    return E.mode() ~= "hide"
end

function E.clampShade(value)
    value = E.numberOrNil(value)
    if not value then
        return nil
    end
    return math.min(E.ALPHA_MAX, math.max(E.ALPHA_MIN, math.floor(value + 0.5)))
end

function E.shadeValue()
    return E.clampShade(E.db()[E.ALPHA_KEY]) or E.ALPHA_DEFAULT
end

function E.quiet()
    if type(ns.mapQuiet) ~= "function" then
        return false
    end
    local ok, value = pcall(ns.mapQuiet, "explore")
    return ok and value == true
end

function E.dungeonHidden()
    if type(ns.overlaysSuppressedBy) ~= "function" then
        return false
    end
    local ok, hidden = pcall(ns.overlaysSuppressedBy, "dungeon")
    return ok and not E.isSecret(hidden) and hidden == true
end

function E.data()
    local data = ns.mapExploration
    if type(data) ~= "table" then
        return nil
    end
    return data
end

function E.mapFrame()
    local map = rawget(_G, "WorldMapFrame")
    if type(map) ~= "table" then
        return nil
    end
    return map
end

function E.terrain()
    local terrain = ns.mapTerrain
    if type(terrain) == "table" then
        return terrain
    end
    return nil
end

function E.canvas()
    local terrain = E.terrain()
    if terrain and type(terrain.canvas) == "function" then
        local ok, canvas = pcall(terrain.canvas)
        if ok and type(canvas) == "table" then
            return canvas
        end
    end
    local map = E.mapFrame()
    local canvas = E.call(map, "GetCanvas")
    if type(canvas) ~= "table" then
        local container = map and E.field(map, "ScrollContainer")
        canvas = container and E.field(container, "Child")
    end
    if type(canvas) ~= "table" or type(canvas.GetWidth) ~= "function" then
        return nil
    end
    return canvas
end

function E.mapID()
    return E.numberOrNil(E.call(E.mapFrame(), "GetMapID"))
end

function E.terrainShown()
    local terrain = E.terrain()
    if not terrain or type(terrain.visible) ~= "function" then
        return false
    end
    local ok, value = pcall(terrain.visible)
    return ok and value == true
end

function E.mapAPI(name)
    local api = rawget(_G, "C_Map")
    if type(api) ~= "table" or type(api[name]) ~= "function" then
        return nil
    end
    return api[name]
end

function E.isZone(mapID)
    local fn = E.mapAPI("GetMapInfo")
    if not fn then
        return false
    end
    local ok, info = pcall(fn, mapID)
    if not ok or type(info) ~= "table" then
        return false
    end
    return E.numberOrNil(E.field(info, "mapType")) == E.ZONE_TYPE
end

function E.artID(mapID)
    local fn = E.mapAPI("GetMapArtID")
    if not fn then
        return nil
    end
    local ok, value = pcall(fn, mapID)
    if not ok then
        return nil
    end
    return E.numberOrNil(value)
end

function E.layerIndex()
    local map = E.mapFrame()
    local container = map and E.field(map, "ScrollContainer")
    local index = E.numberOrNil(E.call(container, "GetCurrentLayerIndex"))
    if not index or index < 1 then
        return 1
    end
    return math.floor(index)
end

function E.layerInfo(mapID, index)
    local layer = { width = E.LAYER_WIDTH, height = E.LAYER_HEIGHT, tileWidth = E.TILE, tileHeight = E.TILE }
    local fn = E.mapAPI("GetMapArtLayers")
    if not fn then
        return layer
    end
    local ok, layers = pcall(fn, mapID)
    if not ok or type(layers) ~= "table" then
        return layer
    end
    local info = E.field(layers, index) or E.field(layers, 1)
    if type(info) ~= "table" then
        return layer
    end
    local width, height = E.numberOrNil(E.field(info, "layerWidth")), E.numberOrNil(E.field(info, "layerHeight"))
    local tileWidth, tileHeight = E.numberOrNil(E.field(info, "tileWidth")), E.numberOrNil(E.field(info, "tileHeight"))
    if width and width > 0 and height and height > 0 then
        layer.width, layer.height = width, height
    end
    if tileWidth and tileWidth > 0 and tileHeight and tileHeight > 0 then
        layer.tileWidth, layer.tileHeight = tileWidth, tileHeight
    end
    return layer
end

function E.key(x, y)
    return string.format("%d:%d", math.floor(x + 0.5), math.floor(y + 0.5))
end

function E.explored(mapID)
    local set = {}
    local api = rawget(_G, "C_MapExplorationInfo")
    if type(api) ~= "table" or type(api.GetExploredMapTextures) ~= "function" then
        return set, 0
    end
    local ok, list = pcall(api.GetExploredMapTextures, mapID)
    if not ok or type(list) ~= "table" then
        return set, 0
    end
    local count = 0
    for index = 1, #list do
        local entry = list[index]
        local x, y = E.numberOrNil(E.field(entry, "offsetX")), E.numberOrNil(E.field(entry, "offsetY"))
        if x and y then
            local key = E.key(x, y)
            if not set[key] then
                set[key] = true
                count = count + 1
            end
        end
    end
    return set, count
end

function E.exploredCount(mapID)
    local _, count = E.explored(mapID)
    return count
end

function E.addonLoaded(name)
    local api = rawget(_G, "C_AddOns")
    if type(api) == "table" and type(api.IsAddOnLoaded) == "function" then
        local ok, value = pcall(api.IsAddOnLoaded, name)
        if ok and not E.isSecret(value) then
            return value == true
        end
    end
    local legacy = rawget(_G, "IsAddOnLoaded")
    if type(legacy) == "function" then
        local ok, value = pcall(legacy, name)
        if ok and not E.isSecret(value) then
            return value == true
        end
    end
    return false
end

function E.foreign()
    if E.addonLoaded(E.LEATRIX) then
        local db = rawget(_G, "LeaMapsDB")
        if E.field(db, "RevealMap") ~= "Off" then
            return E.LEATRIX
        end
    end
    if E.addonLoaded(E.MAPUTILS) then
        local tab = rawget(_G, "MAUTTAB")
        if E.field(tab, "REVEALMAP") ~= false then
            return E.MAPUTILS
        end
    end
    if E.addonLoaded(E.OPENMAP) then
        return E.OPENMAP
    end
    return nil
end

function E.pinLevel()
    local map = E.mapFrame()
    if not map or type(map.EnumeratePinsByTemplate) ~= "function" then
        return nil
    end
    local ok, iter, state, init = pcall(map.EnumeratePinsByTemplate, map, E.EXPLORATION)
    if not ok or type(iter) ~= "function" then
        return nil
    end
    local okNext, first, second = pcall(iter, state, init)
    if not okNext then
        return nil
    end
    local pin = type(first) == "table" and first or (type(second) == "table" and second or nil)
    if not pin then
        return nil
    end
    return E.numberOrNil(E.call(pin, "GetFrameLevel"))
end

function E.terrainLevel()
    local terrain = E.terrain()
    local frame = terrain and terrain.frame
    if type(frame) ~= "table" then
        return nil
    end
    return E.numberOrNil(E.call(frame, "GetFrameLevel"))
end

function E.targetLevel(canvas)
    local level = E.pinLevel()
    if level then
        level = level + E.PIN_OFFSET
    else
        level = (E.numberOrNil(E.call(canvas, "GetFrameLevel")) or 0) + E.FALLBACK_LEVEL
    end
    local terrainLevel = E.terrainLevel()
    if terrainLevel and level <= terrainLevel then
        level = terrainLevel + E.TERRAIN_OFFSET
    end
    return level
end

function E.applyLevel(frame, canvas)
    local level = E.targetLevel(canvas)
    if E.numberOrNil(E.call(frame, "GetFrameLevel")) ~= level then
        pcall(frame.SetFrameLevel, frame, level)
    end
end

function E.syncLevel()
    local frame = E.frame
    if not frame then
        return
    end
    local canvas = E.canvasRef or E.canvas()
    if canvas then
        E.applyLevel(frame, canvas)
    end
end

function E.ownLevel()
    return E.frame and E.numberOrNil(E.call(E.frame, "GetFrameLevel"))
end

function E.ensureFrame(canvas)
    local frame = E.frame
    if not frame then
        frame = CreateFrame("Frame", "BetterMapsExplore", canvas)
        frame:SetAllPoints(canvas)
        pcall(frame.EnableMouse, frame, false)
        frame:Hide()
        E.frame = frame
        E.canvasRef = canvas
        return frame
    end
    if E.canvasRef ~= canvas then
        frame:SetParent(canvas)
        frame:ClearAllPoints()
        frame:SetAllPoints(canvas)
        E.canvasRef = canvas
    end
    return frame
end

function E.acquire(frame)
    local texture = table.remove(E.free)
    if not texture then
        texture = frame:CreateTexture(nil, E.LAYER)
        E.textureCount = E.textureCount + 1
    end
    E.used[#E.used + 1] = texture
    return texture
end

function E.releaseAll()
    for index = #E.used, 1, -1 do
        local texture = E.used[index]
        texture:Hide()
        E.free[#E.free + 1] = texture
        E.used[index] = nil
    end
end

function E.hideAll(reason)
    E.releaseAll()
    if E.frame then
        E.frame:Hide()
    end
    E.info.reason = reason
    E.info.drawn = 0
end

function E.fileSize(pixels)
    local size = E.FILE_MIN
    while size < pixels do
        size = size * 2
    end
    return size
end

function E.tileSize(total, tile, index, count)
    if index < count then
        return tile, tile
    end
    local pixels = total % tile
    if pixels == 0 then
        pixels = tile
    end
    return pixels, E.fileSize(pixels)
end

function E.setTexture(texture, fileID)
    if not pcall(texture.SetTexture, texture, fileID, nil, nil, E.FILTER) then
        pcall(texture.SetTexture, texture, fileID)
    end
end

function E.paint(texture, terrain, shade)
    if terrain then
        texture:SetVertexColor(0, 0, 0, shade)
    else
        local value = 1 - shade
        texture:SetVertexColor(value, value, value, 1)
    end
end

function E.drawOverlay(frame, overlay, layer, sx, sy, terrain, shade)
    local width, height = E.numberOrNil(overlay.w), E.numberOrNil(overlay.h)
    local ox, oy = E.numberOrNil(overlay.x), E.numberOrNil(overlay.y)
    local files = overlay.f
    if not width or not height or not ox or not oy or type(files) ~= "table" or width <= 0 or height <= 0 then
        return 0
    end
    local tileWidth, tileHeight = layer.tileWidth, layer.tileHeight
    local wide, tall = math.ceil(width / tileWidth), math.ceil(height / tileHeight)
    local count = 0
    for row = 1, tall do
        local pixelHeight, fileHeight = E.tileSize(height, tileHeight, row, tall)
        for col = 1, wide do
            local fileID = files[(row - 1) * wide + col]
            if fileID then
                local pixelWidth, fileWidth = E.tileSize(width, tileWidth, col, wide)
                local texture = E.acquire(frame)
                E.setTexture(texture, fileID)
                texture:SetTexCoord(0, pixelWidth / fileWidth, 0, pixelHeight / fileHeight)
                texture:SetSize(pixelWidth * sx, pixelHeight * sy)
                texture:ClearAllPoints()
                texture:SetPoint("TOPLEFT", frame, "TOPLEFT", (ox + tileWidth * (col - 1)) * sx,
                    -(oy + tileHeight * (row - 1)) * sy)
                E.paint(texture, terrain, shade)
                texture:Show()
                count = count + 1
            end
        end
    end
    return count
end

function E.rebuild()
    local info = E.info
    info.mapID, info.artID, info.layer, info.mode, info.foreign = nil, nil, nil, nil, nil
    info.total, info.explored, info.unexplored, info.drawn = 0, 0, 0, 0
    info.builds = info.builds + 1
    E.releaseAll()
    local mode = E.mode()
    if mode == "hide" then
        return E.hideAll("off")
    end
    if E.quiet() then
        return E.hideAll("quiet")
    end
    if E.dungeonHidden() then
        return E.hideAll("dungeon")
    end
    local mapID = E.mapID()
    info.mapID = mapID
    if not mapID then
        return E.hideAll("nomap")
    end
    if not E.isZone(mapID) then
        return E.hideAll("notzone")
    end
    local terrain = E.terrainShown()
    info.mode = terrain and "terrain" or "blizzard"
    if terrain and mode == "show" then
        return E.hideAll("terrain")
    end
    local artID = E.artID(mapID)
    info.artID = artID
    local data = E.data()
    local overlays = data and artID and data[artID]
    if type(overlays) ~= "table" then
        return E.hideAll("nodata")
    end
    local canvas = E.canvas()
    local width = canvas and E.numberOrNil(E.call(canvas, "GetWidth"))
    local height = canvas and E.numberOrNil(E.call(canvas, "GetHeight"))
    if not width or not height or width <= 0 or height <= 0 then
        return E.hideAll("nocanvas")
    end
    local index = E.layerIndex()
    info.layer = index
    local layer = E.layerInfo(mapID, index)
    info.foreign = E.foreign()
    local explored, count = E.explored(mapID)
    local open = {}
    for position = 1, #overlays do
        local overlay = overlays[position]
        if type(overlay) == "table" then
            local x, y = E.numberOrNil(overlay.x), E.numberOrNil(overlay.y)
            if x and y and not explored[E.key(x, y)] then
                open[#open + 1] = overlay
            end
        end
    end
    info.total, info.explored, info.unexplored = #overlays, count, #open
    if not terrain and info.foreign then
        return E.hideAll("foreign")
    end
    if #open == 0 then
        return E.hideAll("explored")
    end
    local frame = E.ensureFrame(canvas)
    E.applyLevel(frame, canvas)
    local sx, sy = width / layer.width, height / layer.height
    local shade = 0
    if mode == "dim" then
        shade = E.shadeValue() / 100
    end
    local drawn = 0
    for position = 1, #open do
        drawn = drawn + E.drawOverlay(frame, open[position], layer, sx, sy, terrain, shade)
    end
    info.drawn = drawn
    info.reason = "ok"
    frame:Show()
end

function E.readSignature(list)
    for index = 1, E.SIG_SIZE do
        list[index] = nil
    end
    list[1] = E.mode()
    list[2] = E.quiet()
    list[3] = E.dungeonHidden()
    if list[1] == "hide" or list[2] or list[3] then
        return
    end
    local mapID = E.mapID()
    local canvas = E.canvas()
    list[4] = mapID
    list[5] = E.shadeValue()
    list[6] = E.terrainShown()
    list[7] = E.foreign()
    list[8] = canvas
    list[9] = canvas and E.numberOrNil(E.call(canvas, "GetWidth")) or nil
    list[10] = canvas and E.numberOrNil(E.call(canvas, "GetHeight")) or nil
    if not mapID or not E.isZone(mapID) then
        return
    end
    list[11] = E.artID(mapID)
    list[12] = E.layerIndex()
    list[13] = E.exploredCount(mapID)
end

function E.changed()
    local current, previous = E.scratch, E.sig
    E.readSignature(current)
    local changed = false
    for index = 1, E.SIG_SIZE do
        if current[index] ~= previous[index] then
            changed = true
        end
        previous[index] = current[index]
    end
    return changed
end

function E.invalidate()
    E.dirty = true
    E.since = E.GAP
end

function E.step(elapsed)
    E.since = E.since + elapsed
    if E.since < E.GAP then
        return
    end
    E.since = 0
    if E.quiet() then
        E.dirty = true
        for index = 1, E.SIG_SIZE do
            E.sig[index] = nil
        end
        if E.info.reason ~= "quiet" or (E.frame and E.call(E.frame, "IsShown")) then
            E.hideAll("quiet")
        end
        return
    end
    local changed = E.changed()
    if changed or E.dirty then
        E.dirty = false
        E.rebuild()
    elseif E.frame and E.info.reason == "ok" then
        E.syncLevel()
    end
end

if type(ns.perfWrap) == "function" then
    E.step = ns.perfWrap("explore", E.step)
end

function E.onUpdate(_, elapsed)
    elapsed = E.numberOrNil(elapsed) or 0
    if E.pause > 0 then
        E.pause = E.pause - elapsed
        return
    end
    local ok, err = pcall(E.step, elapsed)
    if not ok then
        E.remember(err)
        E.pause = E.PAUSE
        E.dirty = true
    end
end

function E.ensureDriver()
    local map = E.mapFrame()
    if E.driver or not map or type(CreateFrame) ~= "function" then
        return
    end
    local driver = CreateFrame("Frame", nil, map)
    driver:SetScript("OnUpdate", E.onUpdate)
    E.driver = driver
end

function E.onMapShow()
    E.since = E.GAP
end

function E.setMode(value)
    local mode = E.normalize(value)
    local db = E.db()
    if not mode or db == E.EMPTY then
        return false
    end
    db[E.KEY] = mode
    E.invalidate()
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, E.VAR)
    end
    return true
end

function E.setShade(value)
    local db = E.db()
    value = E.numberOrNil(value)
    if db == E.EMPTY or not value or value < E.ALPHA_MIN or value > E.ALPHA_MAX then
        return false
    end
    db[E.ALPHA_KEY] = math.floor(value + 0.5)
    E.invalidate()
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, E.ALPHA_VAR)
    end
    return true
end

function E.settingText(mode)
    return L[E.MODE_TEXT[mode] or E.MODE_TEXT[E.DEFAULT_MODE]]
end

function E.options()
    local list = {}
    for index = 1, #E.ORDER do
        local mode = E.ORDER[index]
        list[#list + 1] = { value = mode, text = E.settingText(mode) }
    end
    return list
end

function E.stateText()
    return string.format(L.EXPLORE_STATE, E.settingText(E.mode()), E.shadeValue())
end

function E.reasonText(reason)
    local key = "EXPLORE_R_" .. string.upper(tostring(reason or "closed"))
    if type(ns.hasText) == "function" and not ns.hasText(key) then
        return tostring(reason)
    end
    local text = L[key]
    if type(text) ~= "string" then
        return tostring(reason)
    end
    return text
end

function E.modeText(mode)
    if mode == "terrain" then
        return L.EXPLORE_MODE_TERRAIN
    end
    if mode == "blizzard" then
        return L.EXPLORE_MODE_BLIZZARD
    end
    return "-"
end

function E.valueText(value)
    if value == nil then
        return "-"
    end
    return tostring(value)
end

function E.foreignText(name)
    if not name then
        return L.EXPLORE_FOREIGN_NONE
    end
    return string.format(L.EXPLORE_FOREIGN_HINT, name)
end

function E.summary()
    local info = E.info
    E.say(string.format(L.MAPDBG_EXPLORE, E.settingText(E.mode()), E.reasonText(info.reason),
        E.valueText(info.mapID), E.valueText(info.artID), info.unexplored or 0, info.drawn or 0))
end

function E.debug()
    local ok, err = pcall(E.rebuild)
    if not ok then
        E.remember(err)
    end
    local info = E.info
    E.say(string.format(L.EXPLORE_DBG_STATE, E.settingText(E.mode()), E.shadeValue(), E.reasonText(info.reason)))
    E.say(string.format(L.EXPLORE_DBG_MAP, E.valueText(info.mapID), E.valueText(info.artID),
        E.valueText(info.layer), E.valueText(ns.mapExplorationBuild)))
    E.say(string.format(L.EXPLORE_DBG_COUNT, info.total or 0, info.explored or 0, info.unexplored or 0))
    E.say(string.format(L.EXPLORE_DBG_POOL, info.drawn or 0, #E.free, E.textureCount))
    E.say(string.format(L.EXPLORE_DBG_MODE, E.settingText(E.mode()), E.modeText(info.mode), E.valueText(E.ownLevel())))
    E.say(string.format(L.EXPLORE_DBG_FOREIGN, E.foreignText(info.foreign or E.foreign())))
    E.say(string.format(L.EXPLORE_DBG_ERROR, E.lastError or L.TERRAIN_NONE))
end

function E.strengthCommand(value)
    if value == nil then
        E.say(E.stateText())
        return
    end
    local number = type(value) == "string" and not E.isSecret(value) and tonumber((string.gsub(value, "%%", "")))
    if not E.setShade(number) then
        E.say(L.EXPLORE_SHADE_INVALID)
        return
    end
    E.say(E.stateText())
end

function E.command(args)
    if type(args) ~= "table" then
        args = {}
    end
    local value = args[1]
    if value == nil then
        E.say(E.stateText())
        return
    end
    if type(value) ~= "string" or E.isSecret(value) then
        E.say(L.EXPLORE_INVALID)
        return
    end
    value = string.lower(value)
    if value == "debug" then
        E.debug()
        return
    end
    if E.STRENGTH[value] then
        E.strengthCommand(args[2])
        return
    end
    if E.TOGGLE[value] then
        E.setMode(E.NEXT[E.mode()])
    elseif E.WORDS[value] then
        E.setMode(E.WORDS[value])
    else
        E.say(L.EXPLORE_INVALID)
        return
    end
    E.say(E.stateText())
end

function E.onEvent(event, ...)
    if E.isSecret(event) or type(event) ~= "string" then
        return
    end
    if event == E.EVENT then
        E.invalidate()
        return
    end
    if event == "ADDON_LOADED" then
        local name = ...
        if E.isSecret(name) or name ~= "Blizzard_WorldMap" then
            return
        end
    end
    E.trySetup()
end

function E.trySetup()
    local ok, err = pcall(E.ensureDriver)
    if not ok then
        E.remember(err)
    end
end

if type(ns.onMapShow) == "function" then
    ns.onMapShow(E.onMapShow)
end

E.trySetup()

pcall(function()
    local events = CreateFrame("Frame")
    events:SetScript("OnEvent", function(_, event, ...)
        local ok, err = pcall(E.onEvent, event, ...)
        if not ok then
            E.remember(err)
        end
    end)
    for _, name in ipairs(E.SETUP_EVENTS) do
        pcall(events.RegisterEvent, events, name)
    end
    pcall(events.RegisterEvent, events, E.EVENT)
    E.eventFrame = events
end)
