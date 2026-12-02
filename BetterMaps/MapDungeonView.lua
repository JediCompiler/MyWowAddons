local ADDON, ns = ...
local L = ns.L

local V = {}
ns.dungeonView = V

V.GAP = 0.25
V.LEVEL_GAP = 1
V.PAUSE = 2
V.UNDER_STEP = 100
V.MARKER_STEP = 300
V.LEVEL_MAX = 9500
V.UI_LEVEL = 5000
V.PIN_SCAN_MAX = 400
V.LIST_MAX = 12
V.HEAD_X = 8
V.HEAD_Y = 8
V.LIST_X = 8
V.LIST_Y = 44
V.PAD = 6
V.LINE = 14
V.FLOOR_GAP = 4
V.BUTTON_SIZE = 26
V.BUTTON_X = 6
V.BUTTON_Y = 6
V.EDGE = 1.5
V.SCALE_EPSILON = 0.0001
V.COLOR = { 24 / 255, 48 / 255, 66 / 255 }
V.EDGE_COLOR = { 18 / 255, 36 / 255, 50 / 255 }
V.PANEL_COLOR = { 0, 0, 0, 0.55 }
V.ROOM_FILL = { 1, 0.82, 0, 0.12 }
V.ROOM_EDGE = { 1, 0.82, 0, 0.65 }
V.RING_ACTIVE = { 1, 0.82, 0 }
V.DISC_ACTIVE = { 0.35, 0.28, 0.05 }
V.RING_IDLE = { 0.78, 0.62, 0.24 }
V.DISC_IDLE = { 0.06, 0.06, 0.06 }
V.TEXT_ACTIVE = { 1, 1, 1 }
V.TEXT_IDLE = { 0.7, 0.7, 0.7 }
V.GOLD = { 1, 0.82, 0 }
V.GRAY = { 0.65, 0.65, 0.65 }
V.HINT = { 0.4, 1, 0.4 }
V.WARN = { 1, 0.55, 0.3 }
V.KINDS = { party = true, raid = true }
V.ON = { on = true, an = true, ein = true, ["1"] = true, yes = true, ja = true }
V.OFF = { off = true, aus = true, ["0"] = true, no = true, nein = true }
V.TOGGLE = { toggle = true, umschalten = true, wechseln = true }
V.FONT_HEAD = { "GameFontNormalLarge", "GameFontNormal" }
V.FONT_LINE = { "GameFontHighlightSmall", "GameFontNormalSmall", "GameFontNormal" }
V.FONT_FLOOR = { "GameFontHighlightSmall", "GameFontNormalSmall", "GameFontNormal" }
V.EMPTY = {}
V.SIG_SIZE = 14
V.BOSS_SIZE = 18
V.BOSS_SIZE_MIN = 10
V.BOSS_SIZE_MAX = 40
V.NUMBER_FONT_FACTOR = 0.6
V.NUMBER_FONT_MIN = 7
V.NUMBER_FONT_MAX = 14
V.NAME_FONT_FACTOR = 0.5
V.NAME_FONT_MIN = 7
V.NAME_FONT_MAX = 10
V.SIZE_WORDS = { size = true, groesse = true, ["größe"] = true, ["grösse"] = true }
V.CONTINENTS = { [0] = 1415, [1] = 1414 }
V.ZONE_TYPE = 3
V.ENTRANCE_KINDS = { dungeon = true, raid = true }
V.WORLD_ON = { weltkarte = true, world = true, worldmap = true }
V.WORLD_OFF = { instanzkarte = true, instance = true }
V.WORLD_TOGGLE = { karte = true, map = true }
V.WORLD_BUTTON_H = 20
V.WORLD_BUTTON_MIN = 70
V.WORLD_BUTTON_PAD = 10
V.WORLD_GAP = 10

V.driver = nil
V.eventFrame = nil
V.frame = nil
V.canvasRef = nil
V.active = false
V.suppressing = false
V.reason = "closed"
V.instance = nil
V.room = nil
V.roomName = nil
V.manual = false
V.artFallback = false
V.floorSource = nil
V.roomSource = nil
V.layout = nil
V.since = 0
V.sinceLevel = 0
V.pause = 0
V.lastError = nil
V.uiScale = nil
V.sig = {}
V.scratch = {}
V.state = { id = nil, view = nil, floor = nil, jfloor = 1 }
V.textures = { art = {}, terrain = {}, wmo = {}, patch = {}, journal = {} }
V.markers = {}
V.edges = {}
V.floorButtons = {}
V.listLines = {}
V.levels = { base = nil, blizzard = nil, under = nil, marker = nil }
V.worldMode = false
V.worldInstance = nil
V.worldApplied = false
V.lastWorldSwitch = nil
V.worldPanel = nil
V.worldTargets = {}
V.zoneShapes = {}
V.info = { builds = 0, steps = 0, tiles = 0, bosses = 0, unplaced = 0, total = 0, relayers = 0 }

function V.isSecret(value)
    if type(ns.isSecret) == "function" then
        return ns.isSecret(value)
    end
    if issecretvalue and issecretvalue(value) then
        return true
    end
    return false
end

function V.numberOrNil(value)
    if V.isSecret(value) or type(value) ~= "number" then
        return nil
    end
    if value ~= value or value == math.huge or value == -math.huge then
        return nil
    end
    return value
end

function V.call(object, method, ...)
    if type(object) ~= "table" or type(object[method]) ~= "function" then
        return nil
    end
    local ok, value = pcall(object[method], object, ...)
    if ok then
        return value
    end
    return nil
end

function V.say(text)
    if type(ns.say) == "function" then
        ns.say(text)
    elseif type(print) == "function" then
        print(text)
    end
end

function V.remember(err)
    local ok, text = pcall(tostring, err)
    V.lastError = ok and text or "?"
    if type(ns.errorLog) == "table" and type(ns.errorLog.module) == "function" then
        pcall(ns.errorLog.module, "MapDungeonView", V.lastError)
    end
end

function V.safe(fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            V.remember(err)
        end
    end
end

function V.db()
    if type(ns.getDB) == "function" then
        local ok, db = pcall(ns.getDB)
        if ok and type(db) == "table" then
            return db
        end
    end
    return V.EMPTY
end

function V.maps()
    local maps = ns.instanceMaps
    if type(maps) == "table" then
        return maps
    end
    return nil
end

function V.terrain()
    local terrain = ns.mapTerrain
    if type(terrain) == "table" then
        return terrain
    end
    return nil
end

function V.enabled()
    return V.db().dungeonInMap ~= false
end

function V.map()
    local map = rawget(_G, "WorldMapFrame")
    if type(map) ~= "table" then
        return nil
    end
    return map
end

function V.mapShown()
    return V.call(V.map(), "IsShown") == true
end

function V.container()
    local map = V.map()
    local container = map and map.ScrollContainer
    if type(container) ~= "table" then
        return nil
    end
    return container
end

function V.canvas()
    local map = V.map()
    if not map then
        return nil
    end
    local canvas = V.call(map, "GetCanvas")
    if type(canvas) ~= "table" then
        local container = V.container()
        canvas = container and container.Child
    end
    if type(canvas) ~= "table" or type(canvas.GetWidth) ~= "function" then
        return nil
    end
    return canvas
end

function V.gamepad()
    if type(ns.gamepadSafe) ~= "function" then
        return false
    end
    local ok, value = pcall(ns.gamepadSafe)
    return ok and not V.isSecret(value) and value == true
end

function V.inDungeon()
    if type(IsInInstance) ~= "function" then
        return false
    end
    local ok, inside, kind = pcall(IsInInstance)
    if not ok or V.isSecret(inside) or V.isSecret(kind) or inside ~= true then
        return false
    end
    return V.KINDS[kind] == true
end

function V.currentID()
    local D = V.maps()
    if not D then
        return nil
    end
    local id, inside = D.currentInstance()
    if not inside or not id then
        return nil
    end
    return id
end

function V.homeMap()
    if type(C_Map) ~= "table" or type(C_Map.GetBestMapForUnit) ~= "function" then
        return nil
    end
    local ok, mapID = pcall(C_Map.GetBestMapForUnit, "player")
    if not ok then
        return nil
    end
    return V.numberOrNil(mapID)
end

function V.otherMap()
    local home = V.homeMap()
    local shown = V.numberOrNil(V.call(V.map(), "GetMapID"))
    return home ~= nil and shown ~= nil and home ~= shown
end

function V.evaluate()
    local D = V.maps()
    if not D then
        return false, false, "nomodule"
    end
    if not V.enabled() then
        return false, false, "off"
    end
    if V.gamepad() then
        return false, false, "gamepad"
    end
    if not V.inDungeon() then
        return false, false, "outside"
    end
    local id = V.currentID()
    local entry = id and D.entry(id)
    if not entry or not D.has(id) then
        return false, false, "nodata", id
    end
    if V.worldActive(id) then
        return true, false, "world", id, entry
    end
    if not V.mapShown() then
        return true, false, "closed", id, entry
    end
    if V.otherMap() then
        return false, false, "othermap", id, entry
    end
    local canvas = V.canvas()
    local width = canvas and V.numberOrNil(V.call(canvas, "GetWidth"))
    local height = canvas and V.numberOrNil(V.call(canvas, "GetHeight"))
    if not canvas or not width or not height or width <= 1 or height <= 1 then
        return true, false, "nocanvas", id, entry
    end
    return true, true, "ok", id, entry, canvas
end

function V.suppress(wanted)
    if type(ns.setOverlaysSuppressed) ~= "function" then
        return
    end
    if wanted then
        local held = type(ns.overlaysSuppressedBy) == "function" and ns.overlaysSuppressedBy("dungeon") == true
        if not V.suppressing or not held then
            V.suppressing = true
            pcall(ns.setOverlaysSuppressed, true, "dungeon")
        end
    elseif V.suppressing then
        V.suppressing = false
        pcall(ns.setOverlaysSuppressed, false, "dungeon")
    end
end

function V.resetState(id, entry)
    local D = V.maps()
    if V.worldInstance ~= id then
        V.clearWorld()
    end
    V.instance = id
    V.state.id = id
    if D.journalPrefersWorld(entry) then
        V.state.view = "world"
    else
        V.state.view = D.hasArt(entry) and "art" or "world"
    end
    V.state.floor = nil
    V.state.jfloor = 1
    V.artFallback = false
    D.resetArtState(entry)
    local floors = D.artFloors(entry)
    if #floors > 0 then
        V.state.floor = floors[1].index
    end
    V.manual = false
    V.questForced = false
    V.floorSource = "default"
    V.roomSource = nil
    V.room = nil
    V.roomName = false
    V.clearSignature()
end

function V.clearSignature()
    for index = 1, V.SIG_SIZE do
        V.sig[index] = nil
    end
    V.sig.valid = false
end

function V.follow(id, entry)
    local D = V.maps()
    local room = D.currentRoom(id)
    local name = room and room.name or nil
    if name == V.roomName then
        return false
    end
    V.roomName = name
    V.room = room
    if not room or V.state.view ~= "art" then
        return true
    end
    local floor, source = D.roomFloor(id, entry, room)
    if floor and floor ~= V.state.floor then
        V.state.floor = floor
        V.manual = false
        V.floorSource = "room"
        V.roomSource = source
    elseif floor and not V.manual then
        V.floorSource = "room"
        V.roomSource = source
    end
    return true
end

function V.bossStamp(id, entry)
    local D = V.maps()
    local list = D.bossList(id)
    local parts = {}
    for index = 1, #list do
        local pos, source = D.bossPlaceIn(id, entry, list[index], V.state.view)
        if type(pos) == "table" then
            parts[#parts + 1] = table.concat({ list[index].key, tostring(pos.view), tostring(pos.floor),
                tostring(pos.x), tostring(pos.y), tostring(source), pos.rough and "r" or "" }, ":")
        end
        if D.nameShown[D.nameKey(id, list[index].key)] then
            parts[#parts + 1] = "n" .. list[index].key
        end
    end
    return #list .. "|" .. table.concat(parts, ";")
end

function V.readSignature(list, id, entry, canvas)
    local D = V.maps()
    list[1] = id
    list[2] = canvas
    list[3] = V.numberOrNil(V.call(canvas, "GetWidth"))
    list[4] = V.numberOrNil(V.call(canvas, "GetHeight"))
    list[5] = V.state.view
    list[6] = V.state.floor
    list[7] = V.roomName or ""
    list[8] = V.bossStamp(id, entry)
    list[9] = D.terrainShown()
    list[10] = V.bossSize()
    list[11] = L
    list[12] = D.flipped()
    list[13] = V.state.jfloor
    list[14] = D.journalOn()
end

function V.changed(id, entry, canvas)
    local current = V.scratch
    V.readSignature(current, id, entry, canvas)
    local changed = not V.sig.valid
    for index = 1, V.SIG_SIZE do
        if current[index] ~= V.sig[index] then
            changed = true
        end
        V.sig[index] = current[index]
    end
    V.sig.valid = true
    return changed
end

function V.ensureFrame(canvas)
    local frame = V.frame
    if not frame then
        frame = CreateFrame("Frame", "BetterMapsDungeon", canvas)
        frame:SetAllPoints(canvas)
        pcall(frame.EnableMouse, frame, false)
        pcall(frame.EnableMouseWheel, frame, false)
        V.matchStrata(frame, canvas)
        local back = frame:CreateTexture(nil, "BACKGROUND")
        back:SetAllPoints(frame)
        back:SetColorTexture(V.EDGE_COLOR[1], V.EDGE_COLOR[2], V.EDGE_COLOR[3], 1)
        frame.back = back
        local area = frame:CreateTexture(nil, "BACKGROUND", nil, 1)
        area:SetColorTexture(V.COLOR[1], V.COLOR[2], V.COLOR[3], 1)
        area:Hide()
        frame.area = area
        local fill = frame:CreateTexture(nil, "OVERLAY")
        fill:SetColorTexture(V.ROOM_FILL[1], V.ROOM_FILL[2], V.ROOM_FILL[3], V.ROOM_FILL[4])
        fill:Hide()
        frame.roomFill = fill
        frame:Hide()
        V.frame = frame
        V.canvasRef = canvas
        V.target.canvas = frame
        return frame
    end
    if V.canvasRef ~= canvas then
        frame:SetParent(canvas)
        frame:ClearAllPoints()
        frame:SetAllPoints(canvas)
        V.matchStrata(frame, canvas)
        V.canvasRef = canvas
        for index = 1, #V.markers do
            V.adopt(V.markers[index])
        end
    end
    return frame
end

function V.matchStrata(frame, parent)
    local strata = V.call(parent, "GetFrameStrata")
    if type(strata) == "string" and not V.isSecret(strata) and V.call(frame, "GetFrameStrata") ~= strata then
        pcall(frame.SetFrameStrata, frame, strata)
    end
end

function V.markerMouse(button)
    pcall(button.SetScript, button, "OnClick", nil)
    pcall(button.SetScript, button, "OnMouseDown", nil)
    pcall(button.SetScript, button, "OnMouseUp", nil)
    pcall(button.EnableMouseWheel, button, false)
    if type(button.SetMouseClickEnabled) == "function" and type(button.SetMouseMotionEnabled) == "function" then
        pcall(button.EnableMouse, button, true)
        pcall(button.SetMouseClickEnabled, button, false)
        pcall(button.SetMouseMotionEnabled, button, true)
        button.mouseMode = "motion"
    else
        pcall(button.EnableMouse, button, false)
        button.mouseMode = "off"
    end
end

function V.edge(slot)
    local edge = V.edges[slot]
    if not edge then
        edge = V.frame:CreateTexture(nil, "OVERLAY")
        edge:SetColorTexture(V.ROOM_EDGE[1], V.ROOM_EDGE[2], V.ROOM_EDGE[3], V.ROOM_EDGE[4])
        V.edges[slot] = edge
    end
    return edge
end

function V.hideRoom()
    if V.frame and V.frame.roomFill then
        V.frame.roomFill:Hide()
    end
    for index = 1, #V.edges do
        pcall(V.edges[index].Hide, V.edges[index])
    end
    V.info.roomBox = false
end

function V.drawRoom(layout)
    V.hideRoom()
    local room = V.room
    if layout.view ~= "world" or type(room) ~= "table" or room.view ~= "world" then
        return false
    end
    local D = V.maps()
    if D and D.journalBlocks(layout, V.target) then
        return false
    end
    local w = V.numberOrNil(room.w)
    local h = V.numberOrNil(room.h)
    local x = V.numberOrNil(room.x)
    local y = V.numberOrNil(room.y)
    if not (w and h and x and y) or w <= 0 or h <= 0 then
        return false
    end
    local left = layout.left + (x - w / 2) * layout.width
    local top = layout.top + (y - h / 2) * layout.height
    local width, height = w * layout.width, h * layout.height
    local frame = V.frame
    local fill = frame.roomFill
    fill:ClearAllPoints()
    fill:SetPoint("TOPLEFT", frame, "TOPLEFT", left, -top)
    fill:SetSize(width, height)
    fill:Show()
    local rects = {
        { left, top, width, V.EDGE },
        { left, top + height - V.EDGE, width, V.EDGE },
        { left, top, V.EDGE, height },
        { left + width - V.EDGE, top, V.EDGE, height },
    }
    for index = 1, #rects do
        local rect = rects[index]
        local edge = V.edge(index)
        edge:ClearAllPoints()
        edge:SetPoint("TOPLEFT", frame, "TOPLEFT", rect[1], -rect[2])
        edge:SetSize(rect[3], rect[4])
        edge:Show()
    end
    V.info.roomBox = true
    return true
end

function V.marker(slot)
    local button = V.markers[slot]
    if button then
        return button
    end
    local D = V.maps()
    local parent = V.frame or V.canvasRef or V.canvas()
    button = D.bossMarker(parent)
    V.matchStrata(button, parent)
    V.markerMouse(button)
    if type(ns.hoverRegister) == "function" then
        ns.hoverRegister(button, V.safe(V.markerEnter), V.safe(V.markerLeave))
    end
    V.markers[slot] = button
    return button
end

function V.clampSize(value)
    value = V.numberOrNil(value)
    if not value then
        return nil
    end
    return math.floor(math.min(V.BOSS_SIZE_MAX, math.max(V.BOSS_SIZE_MIN, value)) + 0.5)
end

function V.bossSize()
    return V.clampSize(V.db().dungeonMapBossSize) or V.BOSS_SIZE
end

function V.fontSizes(size)
    local number = math.floor(size * V.NUMBER_FONT_FACTOR + 0.5)
    local name = math.floor(size * V.NAME_FONT_FACTOR + 0.5)
    number = math.min(V.NUMBER_FONT_MAX, math.max(V.NUMBER_FONT_MIN, number))
    name = math.min(V.NAME_FONT_MAX, math.max(V.NAME_FONT_MIN, name))
    return number, name
end

function V.applyFont(label, size)
    if type(label) ~= "table" or type(label.GetFont) ~= "function" or type(label.SetFont) ~= "function" then
        return false
    end
    local ok, file, _, flags = pcall(label.GetFont, label)
    if not ok or V.isSecret(file) or type(file) ~= "string" or file == "" then
        return false
    end
    if V.isSecret(flags) or type(flags) ~= "string" then
        flags = ""
    end
    local set, result = pcall(label.SetFont, label, file, size, flags)
    return set and result ~= false
end

function V.markerFont(button, size)
    local number, name = V.fontSizes(size)
    if button.fontSize ~= size then
        button.fontSize = size
        V.applyFont(button.number, number)
        V.applyFont(button.nameLabel, name)
    end
    V.info.numberFont, V.info.nameFont = number, name
end

function V.markerFonts()
    local size = V.bossSize()
    for index = 1, #V.markers do
        V.markerFont(V.markers[index], size)
    end
end

function V.bossSizeChanged()
    local D = V.maps()
    local size = V.bossSize()
    V.target.size = size
    if D then
        for index = 1, #V.markers do
            local button = V.markers[index]
            pcall(D.sizeFace, button, size)
            V.markerFont(button, size)
        end
    end
    if V.sig.valid then
        V.sig[10] = size
    end
    if V.active then
        V.placeMarkers()
    end
    V.info.resized = (V.info.resized or 0) + 1
end

function V.setBossSize(value)
    local db = V.db()
    local size = V.clampSize(value)
    if db == V.EMPTY or not size then
        return false
    end
    db.dungeonMapBossSize = size
    V.bossSizeChanged()
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, "BMAPS_DUNGEONBOSSSIZE")
    end
    return true
end

function V.sizeCommand(value)
    if value == nil then
        V.say(string.format(L.DUNGEON_MAP_SIZE_STATE, V.bossSize(), V.BOSS_SIZE_MIN, V.BOSS_SIZE_MAX))
        return
    end
    local number = type(value) == "string" and not V.isSecret(value) and tonumber(value) or nil
    if not number or number ~= number or number < V.BOSS_SIZE_MIN or number > V.BOSS_SIZE_MAX then
        V.say(string.format(L.DUNGEON_MAP_SIZE_INVALID, V.BOSS_SIZE_MIN, V.BOSS_SIZE_MAX))
        return
    end
    V.setBossSize(number)
    V.say(string.format(L.DUNGEON_MAP_SIZE_STATE, V.bossSize(), V.BOSS_SIZE_MIN, V.BOSS_SIZE_MAX))
end

function V.layerMarker(button)
    local level = V.levels.marker
    if level and V.call(button, "GetFrameLevel") ~= level then
        pcall(button.SetFrameLevel, button, level)
    end
end

function V.adopt(button)
    local parent = V.frame
    if not parent or V.call(button, "GetParent") == parent then
        return false
    end
    pcall(button.SetParent, button, parent)
    V.matchStrata(button, parent)
    button.mapCanvasScale = nil
    V.info.adopted = (V.info.adopted or 0) + 1
    return true
end

function V.place(button, x, y, layout)
    V.adopt(button)
    local width, height = layout.frameWidth, layout.frameHeight
    button.mapX = width > 0 and x / width or 0
    button.mapY = height > 0 and y / height or 0
    button.mapActive = true
    V.layerMarker(button)
    if type(ns.mapPlacePin) == "function" then
        button.mapCanvasScale = nil
        ns.mapPlacePin(button, true)
    else
        button:ClearAllPoints()
        button:SetPoint("CENTER", V.canvasRef, "TOPLEFT", x, -y)
        button:Show()
    end
end

function V.placeMarkers()
    if type(ns.mapPlacePin) ~= "function" then
        return
    end
    local fresh = true
    for index = 1, #V.markers do
        local button = V.markers[index]
        if button.mapActive then
            ns.mapPlacePin(button, fresh)
            fresh = false
        end
    end
end

function V.hideMarkers()
    local D = V.maps()
    if D then
        D.hideBosses(1, V.markers)
    end
end

V.target = {
    window = false,
    textures = V.textures,
    bosses = V.markers,
    state = V.state,
    acquire = V.marker,
    place = V.place,
}

function V.positionIn(id, entry, boss, view)
    local D = V.maps()
    return D.bossPlaceIn(id, entry, boss, view)
end

V.target.placeOf = V.positionIn

function V.unplaced(id, entry)
    local D = V.maps()
    local list = D.bossList(id)
    local result = {}
    for index = 1, #list do
        local pos = D.bossPlaceIn(id, entry, list[index], V.state.view)
        if type(pos) ~= "table" or pos.view ~= V.state.view then
            result[#result + 1] = list[index]
        end
    end
    return result, #list
end

function V.mapScale()
    local scale = V.numberOrNil(V.call(V.map(), "GetScale"))
    if not scale or scale <= 0 then
        return 1
    end
    return scale
end

function V.panel(name, point, x, y)
    local map = V.map()
    local frame = CreateFrame("Frame", name, map)
    local strata = V.call(map, "GetFrameStrata")
    if type(strata) == "string" and not V.isSecret(strata) then
        pcall(frame.SetFrameStrata, frame, strata)
    end
    pcall(frame.SetFrameLevel, frame, V.UI_LEVEL)
    pcall(frame.EnableMouse, frame, false)
    local back = frame:CreateTexture(nil, "BACKGROUND")
    back:SetAllPoints(frame)
    back:SetColorTexture(V.PANEL_COLOR[1], V.PANEL_COLOR[2], V.PANEL_COLOR[3], V.PANEL_COLOR[4])
    frame.back = back
    frame.anchorPoint, frame.anchorX, frame.anchorY = point, x, y
    frame:Hide()
    return frame
end

function V.anchorPanel(frame)
    local anchor = V.container() or V.map()
    frame:ClearAllPoints()
    local sign = frame.anchorPoint == "TOPRIGHT" and -1 or 1
    frame:SetPoint(frame.anchorPoint, anchor, frame.anchorPoint, sign * frame.anchorX, -frame.anchorY)
end

function V.textWidth(fontString)
    local width = V.numberOrNil(V.call(fontString, "GetStringWidth"))
    if not width or width <= 0 then
        local text = V.call(fontString, "GetText")
        width = type(text) == "string" and string.len(text) * 7 or 0
    end
    return width
end

function V.ensureHeader()
    local D = V.maps()
    local header = V.header
    if header then
        return header
    end
    header = V.panel("BetterMapsDungeonHeader", "TOPLEFT", V.HEAD_X, V.HEAD_Y)
    header.title = D.text(header, V.FONT_HEAD, "OVERLAY")
    header.title:SetPoint("TOPLEFT", header, "TOPLEFT", V.PAD, -V.PAD)
    header.title:SetTextColor(V.GOLD[1], V.GOLD[2], V.GOLD[3])
    D.oneLine(header.title, "LEFT")
    D.shadow(header.title)
    header.room = D.text(header, V.FONT_LINE, "OVERLAY")
    header.room:SetPoint("TOPLEFT", header.title, "BOTTOMLEFT", 0, -2)
    D.oneLine(header.room, "LEFT")
    D.shadow(header.room)
    header.note = D.text(header, V.FONT_LINE, "OVERLAY")
    header.note:SetTextColor(V.WARN[1], V.WARN[2], V.WARN[3])
    D.oneLine(header.note, "LEFT")
    D.shadow(header.note)
    header.note:Hide()
    header.world = V.worldButton(header, L.DUNGEON_WORLD_BUTTON, function()
        V.setWorldMode(true)
    end, V.worldEnter)
    V.header = header
    return header
end

function V.renderHeader(id, entry)
    local D = V.maps()
    local header = V.ensureHeader()
    header.title:SetText(D.displayName(id, entry))
    local width = V.placeButton(header.world, header, L.DUNGEON_WORLD_BUTTON, V.textWidth(header.title))
    local height = math.max(V.LINE + 4, V.WORLD_BUTTON_H)
    if V.room then
        header.room:SetText(string.format(L.INST_ROOM, D.roomLabel(V.room) or V.room.name))
        header.room:Show()
        width = math.max(width, V.textWidth(header.room))
        height = height + V.LINE
    else
        header.room:SetText("")
        header.room:Hide()
    end
    if (V.artFallback or V.target.journalFailed) and V.state.view == "world" then
        header.note:ClearAllPoints()
        header.note:SetPoint("TOPLEFT", V.room and header.room or header.title, "BOTTOMLEFT", 0, -2)
        header.note:SetText(L.DUNGEON_MAP_ART_FALLBACK)
        header.note:Show()
        width = math.max(width, V.textWidth(header.note))
        height = height + V.LINE
        V.info.note = true
    else
        header.note:SetText("")
        header.note:Hide()
        V.info.note = false
    end
    header:SetSize(width + 2 * V.PAD, height + 2 * V.PAD)
    V.anchorPanel(header)
    header:Show()
end

function V.listLine(index)
    local line = V.listLines[index]
    if not line then
        local D = V.maps()
        line = D.text(V.list, V.FONT_LINE, "OVERLAY")
        D.oneLine(line, "LEFT")
        D.shadow(line)
        V.listLines[index] = line
    end
    return line
end

function V.ensureList()
    local D = V.maps()
    local list = V.list
    if list then
        return list
    end
    list = V.panel("BetterMapsDungeonBosses", "TOPRIGHT", V.LIST_X, V.LIST_Y)
    list.title = D.text(list, V.FONT_LINE, "OVERLAY")
    list.title:SetPoint("TOPLEFT", list, "TOPLEFT", V.PAD, -V.PAD)
    list.title:SetTextColor(V.GOLD[1], V.GOLD[2], V.GOLD[3])
    D.oneLine(list.title, "LEFT")
    D.shadow(list.title)
    V.list = list
    return list
end

function V.renderList(id, entry)
    local missing, total = V.unplaced(id, entry)
    V.info.unplaced = #missing
    V.info.total = total
    if #missing == 0 then
        if V.list then
            V.list:Hide()
        end
        V.info.listRows = 0
        return
    end
    local list = V.ensureList()
    list.title:SetText(L.DUNGEON_MAP_UNPLACED)
    local width = V.textWidth(list.title)
    local rows = math.min(#missing, V.LIST_MAX)
    local more = #missing - rows
    if more > 0 then
        rows = V.LIST_MAX - 1
        more = #missing - rows
    end
    local used = 0
    for index = 1, rows do
        local boss = missing[index]
        used = used + 1
        local line = V.listLine(used)
        line:SetText(string.format("%d. %s", boss.rank or index, boss.label or boss.name or "?"))
        line:SetTextColor(V.TEXT_ACTIVE[1], V.TEXT_ACTIVE[2], V.TEXT_ACTIVE[3])
        line:ClearAllPoints()
        line:SetPoint("TOPLEFT", list, "TOPLEFT", V.PAD, -V.PAD - used * V.LINE)
        line:Show()
        width = math.max(width, V.textWidth(line))
    end
    if more > 0 then
        used = used + 1
        local line = V.listLine(used)
        line:SetText(string.format(L.DUNGEON_MAP_MORE, more))
        line:SetTextColor(V.GRAY[1], V.GRAY[2], V.GRAY[3])
        line:ClearAllPoints()
        line:SetPoint("TOPLEFT", list, "TOPLEFT", V.PAD, -V.PAD - used * V.LINE)
        line:Show()
        width = math.max(width, V.textWidth(line))
    end
    for index = used + 1, #V.listLines do
        V.listLines[index]:Hide()
    end
    V.info.listRows = used
    list:SetSize(width + 2 * V.PAD, (used + 1) * V.LINE + 2 * V.PAD)
    V.anchorPanel(list)
    list:Show()
end

function V.applyUiScale(force)
    local scale = V.mapScale()
    if not force and V.uiScale and math.abs(V.uiScale - scale) <= V.SCALE_EPSILON then
        return false
    end
    V.uiScale = scale
    local counter = 1 / scale
    if V.header then
        pcall(V.header.SetScale, V.header, counter)
    end
    if V.list then
        pcall(V.list.SetScale, V.list, counter)
    end
    if V.worldPanel then
        pcall(V.worldPanel.SetScale, V.worldPanel, counter)
    end
    return true
end

function V.paint(texture, color)
    if texture then
        pcall(texture.SetColorTexture, texture, color[1], color[2], color[3], 1)
    end
end

function V.floorButton(index)
    local button = V.floorButtons[index]
    if button then
        return button
    end
    local D = V.maps()
    local terrain = V.terrain()
    local map = V.map()
    if terrain and type(terrain.roundButton) == "function" then
        button = terrain.roundButton(map)
    else
        button = CreateFrame("Button", nil, map)
        button:SetSize(V.BUTTON_SIZE, V.BUTTON_SIZE)
        pcall(button.SetFrameLevel, button, V.UI_LEVEL)
        pcall(button.EnableMouse, button, true)
    end
    button.label = D.text(button, V.FONT_FLOOR, "OVERLAY")
    button.label:SetPoint("CENTER", button, "CENTER", 0, 0)
    D.shadow(button.label)
    button.position = index
    button:SetScript("OnClick", V.safe(function(self)
        V.setFloor(self.position)
    end))
    if type(ns.hoverRegister) == "function" then
        ns.hoverRegister(button, V.safe(V.floorEnter), V.safe(V.markerLeave))
    end
    button:Hide()
    V.floorButtons[index] = button
    return button
end

function V.floorText(floor, position)
    if floor.number and floor.number > 0 then
        return tostring(floor.number)
    end
    return tostring(position)
end

function V.hideFloors()
    for index = 1, #V.floorButtons do
        pcall(V.floorButtons[index].Hide, V.floorButtons[index])
    end
    V.info.floorButtons = 0
end

function V.terrainButtonShown()
    local terrain = V.terrain()
    local button = terrain and terrain.button
    if not button or V.call(terrain, "dungeonHidden") == true then
        return false
    end
    return V.call(button, "IsShown") == true
end

function V.floorList(entry)
    local D = V.maps()
    if V.state.view == "world" then
        local list = D.journalWorldList(entry)
        local current = list[V.state.jfloor or 1]
        return list, current and current.index or nil
    end
    if V.state.view == "art" then
        return D.artFloors(entry), V.state.floor
    end
    return V.EMPTY, nil
end

function V.renderFloors(entry)
    local D = V.maps()
    local floors, current = V.floorList(entry)
    if #floors < 2 then
        V.hideFloors()
        return
    end
    local count = math.min(#floors, D.MAX_FLOORS)
    local anchor = V.container() or V.map()
    local size = V.BUTTON_SIZE
    local terrain = V.terrain()
    if terrain and V.numberOrNil(terrain.BUTTON_SIZE) then
        size = terrain.BUTTON_SIZE
    end
    local x = V.BUTTON_X
    if V.terrainButtonShown() then
        x = x + size + V.FLOOR_GAP
    end
    for position = 1, count do
        local floor = floors[position]
        local button = V.floorButton(position)
        local active = floor.index == current
        button.floor = floor
        button.active = active
        button.label:SetText(V.floorText(floor, position))
        local text = active and V.TEXT_ACTIVE or V.TEXT_IDLE
        button.label:SetTextColor(text[1], text[2], text[3])
        V.paint(button.ring, active and V.RING_ACTIVE or V.RING_IDLE)
        V.paint(button.disc, active and V.DISC_ACTIVE or V.DISC_IDLE)
        button:ClearAllPoints()
        button:SetPoint("BOTTOMLEFT", anchor, "BOTTOMLEFT", x + (position - 1) * (size + V.FLOOR_GAP), V.BUTTON_Y)
        button:Show()
    end
    for position = count + 1, #V.floorButtons do
        pcall(V.floorButtons[position].Hide, V.floorButtons[position])
    end
    V.info.floorButtons = count
end

function V.floorEnter(button)
    local tip = type(ns.tip) == "function" and ns.tip() or nil
    if type(tip) ~= "table" or not button.floor then
        return
    end
    if type(ns.mapTooltipOwner) == "function" then
        ns.mapTooltipOwner(button)
    end
    local D = V.maps()
    pcall(tip.AddLine, tip, string.format(L.DUNGEON_MAP_FLOOR, D.floorLabel(button.floor)), 1, 1, 1)
    if button.active then
        pcall(tip.AddLine, tip, L.DUNGEON_MAP_FLOOR_SHOWN, V.GRAY[1], V.GRAY[2], V.GRAY[3])
    else
        pcall(tip.AddLine, tip, L.DUNGEON_MAP_FLOOR_CLICK, V.HINT[1], V.HINT[2], V.HINT[3])
    end
    pcall(tip.Show, tip)
end

function V.markerEnter(button)
    local tip = type(ns.tip) == "function" and ns.tip() or nil
    local boss = button.boss
    if type(tip) ~= "table" or not boss then
        return
    end
    if type(ns.mapTooltipOwner) == "function" then
        ns.mapTooltipOwner(button)
    end
    local D = V.maps()
    pcall(tip.AddLine, tip, boss.label or boss.name, V.GOLD[1], V.GOLD[2], V.GOLD[3])
    pcall(tip.AddLine, tip, string.format(L.INST_BOSS_OF, boss.rank or 1, #D.bossList(button.instance)),
        V.GRAY[1], V.GRAY[2], V.GRAY[3])
    pcall(tip.AddLine, tip, D.sourceLine(button.source, button.pos), V.GRAY[1], V.GRAY[2], V.GRAY[3])
    local room = type(button.pos) == "table" and button.pos.room
    if type(room) == "string" and not V.isSecret(room) then
        pcall(tip.AddLine, tip, string.format(L.INST_ROOM, D.roomText(button.instance, room) or room),
            V.GRAY[1], V.GRAY[2], V.GRAY[3])
    end
    pcall(tip.Show, tip)
end

function V.markerLeave()
    local tip = type(ns.tip) == "function" and ns.tip() or nil
    if type(tip) == "table" then
        pcall(tip.Hide, tip)
    end
end

function V.setFloor(position)
    local D = V.maps()
    local entry = D and D.entry(V.state.id)
    if D and V.state.view == "world" then
        local list = D.journalWorldList(entry)
        if not list[position] then
            return false
        end
        V.state.jfloor = position
        V.since = V.GAP
        V.step()
        return true
    end
    local floors = D and D.artFloors(entry) or V.EMPTY
    local floor = floors[position]
    if not floor or V.state.view ~= "art" then
        return false
    end
    V.state.floor = floor.index
    V.manual = true
    V.floorSource = "manual"
    V.roomSource = nil
    if V.room then
        D.rememberRoomFloor(V.state.id, V.room, floor.index)
    end
    V.since = V.GAP
    V.step()
    return true
end

function V.blizzardTop()
    local map = V.map()
    local pools = map and map.pinPools
    if type(pools) ~= "table" or V.isSecret(pools) then
        return nil
    end
    local top, scanned = nil, 0
    for _, pool in pairs(pools) do
        if type(pool) == "table" and type(pool.EnumerateActive) == "function" then
            local ok, iter, state, init = pcall(pool.EnumerateActive, pool)
            if ok and type(iter) == "function" then
                pcall(function()
                    for first, second in iter, state, init do
                        local pin = type(first) == "table" and first or second
                        local level = type(pin) == "table" and V.numberOrNil(V.call(pin, "GetFrameLevel"))
                        if level and (not top or level > top) then
                            top = level
                        end
                        scanned = scanned + 1
                        if scanned >= V.PIN_SCAN_MAX then
                            break
                        end
                    end
                end)
            end
        end
        if scanned >= V.PIN_SCAN_MAX then
            break
        end
    end
    return top
end

function V.levelFor(base, step)
    if type(ns.mapLevelFor) == "function" then
        local ok, level = pcall(ns.mapLevelFor, base, step)
        level = ok and V.numberOrNil(level)
        if level then
            return level
        end
    end
    return math.min(base + step, V.LEVEL_MAX)
end

function V.checkLevels(canvas)
    local base = V.numberOrNil(V.call(canvas, "GetFrameLevel")) or 0
    if type(ns.mapLevelBase) == "function" then
        local ok, value = pcall(ns.mapLevelBase, canvas)
        value = ok and V.numberOrNil(value)
        if value and value > base then
            base = value
        end
    end
    local top = V.blizzardTop()
    if top and top > base then
        base = top
    end
    local levels = V.levels
    levels.blizzard = top
    if levels.base == base and V.frame and V.call(V.frame, "GetFrameLevel") == levels.under then
        return false
    end
    levels.base = base
    levels.under = V.levelFor(base, V.UNDER_STEP)
    levels.marker = V.levelFor(base, V.MARKER_STEP)
    if V.frame then
        pcall(V.frame.SetFrameLevel, V.frame, levels.under)
    end
    for index = 1, #V.markers do
        if V.markers[index].mapActive then
            V.layerMarker(V.markers[index])
        end
    end
    V.info.relayers = V.info.relayers + 1
    return true
end

function V.hidePools()
    local D = V.maps()
    D.hidePool(V.textures.art, 1)
    D.hidePool(V.textures.terrain, 1)
    D.hidePool(V.textures.wmo, 1)
    D.hideJournal(V.target)
end

function V.shownCount(pool)
    local count = 0
    for index = 1, #pool do
        if V.call(pool[index], "IsShown") == true then
            count = count + 1
        end
    end
    return count
end

function V.placeArea(layout)
    local area = V.frame and V.frame.area
    if not area then
        return
    end
    if not layout then
        area:Hide()
        return
    end
    area:ClearAllPoints()
    area:SetPoint("TOPLEFT", V.frame, "TOPLEFT", layout.left, -layout.top)
    area:SetSize(math.max(layout.width, 1), math.max(layout.height, 1))
    area:Show()
end

function V.render(id, entry, canvas)
    local D = V.maps()
    local frame = V.ensureFrame(canvas)
    V.checkLevels(canvas)
    local width = V.numberOrNil(V.call(canvas, "GetWidth")) or 1
    local height = V.numberOrNil(V.call(canvas, "GetHeight")) or 1
    if V.state.view == "art" and not D.hasArt(entry) and D.hasWorld(entry) then
        V.state.view = "world"
    end
    local layout = D.layout(V.state.view, entry, width, height, 1, 0, 0)
    V.layout = layout
    V.info.builds = V.info.builds + 1
    if not layout then
        V.placeArea(nil)
        V.hidePools()
        V.hideRoom()
        V.hideMarkers()
        V.info.tiles, V.info.bosses = 0, 0
        frame:Show()
        V.renderHeader(id, entry)
        V.renderList(id, entry)
        V.renderFloors(entry)
        return
    end
    if layout.view == "art" then
        D.hidePool(V.textures.terrain, 1)
        D.hidePool(V.textures.wmo, 1)
        V.info.tiles = D.drawArt(layout, entry, V.target)
        local fallback = D.artMissing(entry, V.state.floor) and D.hasWorld(entry)
            and D.layout("world", entry, width, height, 1, 0, 0)
        if fallback then
            V.useFallback()
            layout = fallback
            V.layout = layout
        end
    end
    if layout.view ~= "art" then
        D.hidePool(V.textures.art, 1)
        V.info.tiles = D.drawWorld(layout, entry, V.target)
    end
    V.placeArea(layout)
    local db = V.db()
    if db.dungeonRoom ~= false then
        V.drawRoom(layout)
    else
        V.hideRoom()
    end
    V.target.size = V.bossSize()
    if db.dungeonBosses ~= false then
        V.info.bosses = D.drawBosses(entry, layout, V.target)
    else
        V.hideMarkers()
        V.info.bosses = 0
    end
    V.markerFonts()
    frame:Show()
    V.renderHeader(id, entry)
    V.renderList(id, entry)
    V.renderFloors(entry)
    V.applyUiScale(true)
end

function V.questView(entry)
    local D = V.maps()
    local finder = ns.questFinder
    local want = type(finder) == "table" and type(finder.wantsWorld) == "function"
        and finder.wantsWorld(V.state.id) == true
    if want and D.hasWorld(entry) then
        if V.state.view ~= "world" then
            V.state.view = "world"
            V.questForced = true
        end
    elseif V.questForced then
        V.questForced = false
        if D.journalPrefersWorld(entry) then
            V.state.view = "world"
        elseif D.hasArt(entry) and not V.artFallback then
            V.state.view = "art"
        end
    end
end

function V.useFallback()
    V.state.view = "world"
    V.artFallback = true
    V.manual = false
    V.info.fallbacks = (V.info.fallbacks or 0) + 1
    if V.sig.valid then
        V.sig[5] = "world"
    end
end

function V.hideUi()
    if V.frame then
        V.frame:Hide()
    end
    V.hideMarkers()
    V.hideFloors()
    if V.header then
        V.header:Hide()
    end
    if V.list then
        V.list:Hide()
    end
end

function V.deactivate()
    V.active = false
    V.hideUi()
    V.clearSignature()
end

function V.step()
    V.info.steps = V.info.steps + 1
    local wanted, show, reason, id, entry, canvas = V.evaluate()
    V.reason = reason
    if reason == "outside" then
        V.clearWorld()
    end
    if not wanted then
        if V.active then
            V.deactivate()
        end
        V.hideWorldPanel()
        V.suppress(false)
        if reason ~= "othermap" then
            V.instance = nil
            V.state.id = nil
            V.questForced = false
        end
        return
    end
    if reason == "world" then
        V.suppress(false)
        if V.active then
            V.deactivate()
        end
        if V.instance ~= id then
            V.resetState(id, entry)
        end
        V.stepWorld(id, entry)
        return
    end
    V.hideWorldPanel()
    V.suppress(true)
    if V.instance ~= id then
        V.resetState(id, entry)
    end
    if not show then
        if V.active then
            V.deactivate()
        end
        return
    end
    if not V.active then
        V.active = true
        V.clearSignature()
    end
    V.follow(id, entry)
    V.questView(entry)
    if V.changed(id, entry, canvas) then
        V.render(id, entry, canvas)
    elseif V.sinceLevel >= V.LEVEL_GAP then
        V.sinceLevel = 0
        V.checkLevels(canvas)
    end
    V.applyUiScale(false)
end

function V.tick(elapsed)
    V.since = V.since + elapsed
    V.sinceLevel = V.sinceLevel + elapsed
    local mapID = V.numberOrNil(V.call(V.map(), "GetMapID"))
    if mapID ~= V.lastMapID then
        V.lastMapID = mapID
        V.since = V.GAP
    end
    if V.since >= V.GAP then
        V.since = 0
        V.step()
    end
    if V.active then
        V.placeMarkers()
    end
end

if type(ns.perfWrap) == "function" then
    V.tick = ns.perfWrap("dungeon", V.tick)
end

function V.onUpdate(_, elapsed)
    elapsed = V.numberOrNil(elapsed) or 0
    if V.pause > 0 then
        V.pause = V.pause - elapsed
        return
    end
    local ok, err = pcall(V.tick, elapsed)
    if not ok then
        V.remember(err)
        V.pause = V.PAUSE
    end
end

function V.now()
    local ok, err = pcall(V.step)
    if not ok then
        V.remember(err)
    end
end

function V.onMapShow()
    V.since = 0
    V.now()
end

function V.onMapHide()
    V.now()
end

function V.setEnabled(value)
    local db = V.db()
    if db == V.EMPTY then
        return false
    end
    db.dungeonInMap = value and true or false
    V.now()
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, "BMAPS_DUNGEONMAP")
    end
    return true
end

function V.settingChanged()
    V.clearSignature()
    V.now()
end

function V.journalChanged()
    local D = V.maps()
    local entry = D and V.state.id and D.entry(V.state.id)
    if entry then
        V.resetState(V.state.id, entry)
    end
    V.now()
end

function V.ensureDriver()
    local map = V.map()
    if V.driver or not map or type(CreateFrame) ~= "function" then
        return
    end
    local driver = CreateFrame("Frame", nil, map)
    driver:SetScript("OnUpdate", V.onUpdate)
    V.driver = driver
end

function V.trySetup()
    local ok, err = pcall(V.ensureDriver)
    if not ok then
        V.remember(err)
    end
    V.now()
end

function V.clock()
    if type(GetTime) ~= "function" then
        return nil
    end
    local ok, value = pcall(GetTime)
    return ok and V.numberOrNil(value) or nil
end

function V.inCombat()
    if type(InCombatLockdown) ~= "function" then
        return false
    end
    local ok, value = pcall(InCombatLockdown)
    return ok and not V.isSecret(value) and value == true
end

function V.shownMapID()
    return V.numberOrNil(V.call(V.map(), "GetMapID"))
end

function V.vectorXY(vector)
    if type(vector) ~= "table" then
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
    x, y = V.numberOrNil(x), V.numberOrNil(y)
    if not x or not y then
        return nil
    end
    return x, y
end

function V.vector(x, y)
    if type(CreateVector2D) ~= "function" then
        return nil
    end
    local ok, vector = pcall(CreateVector2D, x, y)
    if ok and type(vector) == "table" then
        return vector
    end
    return nil
end

function V.mapPosOf(instanceID, x, y, mapID)
    if type(C_Map) ~= "table" or type(C_Map.GetMapPosFromWorldPos) ~= "function" then
        return nil
    end
    local vector = V.vector(x, y)
    if not vector then
        return nil
    end
    local ok, _, position = pcall(C_Map.GetMapPosFromWorldPos, instanceID, vector, mapID)
    if not ok then
        return nil
    end
    return V.vectorXY(position)
end

function V.worldOf(mapID, x, y)
    if type(C_Map) ~= "table" or type(C_Map.GetWorldPosFromMapPos) ~= "function" then
        return nil
    end
    local vector = V.vector(x, y)
    if not vector then
        return nil
    end
    local ok, instanceID, world = pcall(C_Map.GetWorldPosFromMapPos, mapID, vector)
    if not ok then
        return nil
    end
    instanceID = V.numberOrNil(instanceID)
    local wx, wy = V.vectorXY(world)
    if not instanceID or not wx then
        return nil
    end
    return instanceID, wx, wy
end

function V.zoneShape(mapID)
    local cached = V.zoneShapes[mapID]
    if cached ~= nil then
        return cached or nil
    end
    local shape = false
    local instanceID, ax, ay = V.worldOf(mapID, 0, 0)
    local otherID, bx, by = V.worldOf(mapID, 1, 1)
    if instanceID and otherID == instanceID then
        local area
        if type(C_Map) == "table" and type(C_Map.GetMapWorldSize) == "function" then
            local ok, width, height = pcall(C_Map.GetMapWorldSize, mapID)
            width, height = ok and V.numberOrNil(width), ok and V.numberOrNil(height)
            if width and height and width > 0 and height > 0 then
                area = width * height
            end
        end
        area = area or math.abs((bx - ax) * (by - ay))
        if area > 0 then
            shape = { instance = instanceID, area = area }
        end
    end
    V.zoneShapes[mapID] = shape
    return shape or nil
end

function V.entrance(id)
    local points = ns.mapPoints
    local list = type(points) == "table" and points.dungeons
    if type(list) ~= "table" or not id then
        return nil
    end
    for index = 1, #list do
        local point = list[index]
        if type(point) == "table" and V.ENTRANCE_KINDS[point.kind] and V.numberOrNil(point.instance) == id then
            local i, x, y = V.numberOrNil(point.i), V.numberOrNil(point.x), V.numberOrNil(point.y)
            if i and x and y then
                return i, x, y
            end
        end
    end
    return nil
end

function V.insideUnit(x, y)
    return x ~= nil and y ~= nil and x >= 0 and x <= 1 and y >= 0 and y <= 1
end

function V.zoneAt(continent, x, y)
    if type(C_Map) ~= "table" or type(C_Map.GetMapInfoAtPosition) ~= "function" then
        return nil
    end
    local ok, info = pcall(C_Map.GetMapInfoAtPosition, continent, x, y)
    if not ok or type(info) ~= "table" or (type(ns.isSecretTable) == "function" and ns.isSecretTable(info)) then
        return nil
    end
    local mapID = V.numberOrNil(info.mapID)
    if not mapID or mapID == continent then
        return nil
    end
    local zones = ns.mapZones
    if V.numberOrNil(info.mapType) == V.ZONE_TYPE or (type(zones) == "table" and zones[mapID] ~= nil) then
        return mapID
    end
    return nil
end

function V.findWorldTarget(id)
    local i, wx, wy = V.entrance(id)
    if not i then
        return false
    end
    local continent = V.CONTINENTS[i]
    local cx, cy
    if continent then
        cx, cy = V.mapPosOf(i, wx, wy, continent)
        if not V.insideUnit(cx, cy) then
            cx, cy = nil, nil
        end
    end
    local shown = cx and V.zoneAt(continent, cx, cy)
    if shown then
        local x, y = V.mapPosOf(i, wx, wy, shown)
        if V.insideUnit(x, y) then
            return { map = shown, x = x, y = y, kind = "zone" }
        end
    end
    local zones = ns.mapZones
    local best, bestArea, bestX, bestY
    if type(zones) == "table" then
        for key in pairs(zones) do
            local mapID = V.numberOrNil(key)
            local shape = mapID and V.zoneShape(mapID)
            if shape and shape.instance == i then
                local x, y = V.mapPosOf(i, wx, wy, mapID)
                if V.insideUnit(x, y) and (not best or shape.area < bestArea
                    or (shape.area == bestArea and mapID < best)) then
                    best, bestArea, bestX, bestY = mapID, shape.area, x, y
                end
            end
        end
    end
    if best then
        return { map = best, x = bestX, y = bestY, kind = "zone" }
    end
    if not continent then
        return false
    end
    return { map = continent, x = cx, y = cy, kind = "continent" }
end

function V.worldTarget(id)
    if not id then
        return nil
    end
    local cached = V.worldTargets[id]
    if cached == nil then
        cached = V.findWorldTarget(id)
        V.worldTargets[id] = cached
    end
    return cached or nil
end

function V.zoom()
    local zoom = ns.mapZoom
    if type(zoom) == "table" then
        return zoom
    end
    return nil
end

function V.centerScale(zoom, mapID)
    if type(zoom.jumpScale) ~= "function" then
        return nil
    end
    local ok, scale = pcall(zoom.jumpScale, mapID)
    scale = ok and V.numberOrNil(scale) or nil
    if scale and scale > 0 then
        return scale
    end
    return nil
end

function V.applyWorldTarget(id)
    local target = V.worldTarget(id)
    V.info.worldApplied = "none"
    if not target then
        return false
    end
    if V.gamepad() then
        V.info.worldApplied = "gamepad"
        return false
    end
    local map = V.map()
    if not map or type(map.SetMapID) ~= "function" then
        return false
    end
    local zoom = V.zoom()
    local scale = target.x and zoom and not V.inCombat() and V.centerScale(zoom, target.map) or nil
    if V.shownMapID() == target.map then
        if scale and type(zoom.locateHere) == "function" then
            pcall(zoom.locateHere, target.map, scale, target.x, target.y)
            V.info.worldApplied = "centered"
        else
            V.info.worldApplied = "kept"
        end
        return true
    end
    if scale and type(zoom.setLocate) == "function" then
        pcall(zoom.setLocate, target.map, scale, target.x, target.y)
    end
    V.lastWorldSwitch = V.clock()
    local ok, err = pcall(map.SetMapID, map, target.map)
    if not ok then
        V.remember(err)
        if scale then
            zoom.locateTarget = nil
        end
        V.info.worldApplied = "failed"
        return false
    end
    V.info.worldApplied = scale and "centered" or "switched"
    return true
end

function V.clearWorld()
    V.worldMode = false
    V.worldInstance = nil
    V.worldApplied = false
end

function V.worldActive(id)
    return V.worldMode == true and id ~= nil and V.worldInstance == id
end

function V.worldButton(parent, label, onClick, enter)
    local D = V.maps()
    local button
    if D and type(D.stdButton) == "function" then
        local ok, made = pcall(D.stdButton, parent, V.WORLD_BUTTON_MIN, V.WORLD_BUTTON_H, label)
        if ok and type(made) == "table" then
            button = made
        end
    end
    if not button then
        button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
        button:SetSize(V.WORLD_BUTTON_MIN, V.WORLD_BUTTON_H)
        pcall(button.SetText, button, label)
    end
    pcall(button.EnableMouse, button, true)
    button:SetScript("OnClick", V.safe(onClick))
    if type(ns.hoverRegister) == "function" then
        ns.hoverRegister(button, V.safe(enter), V.safe(V.markerLeave))
    end
    return button
end

function V.setButtonText(button, text)
    local D = V.maps()
    if D and type(D.setLabel) == "function" then
        pcall(D.setLabel, button, text)
    else
        pcall(button.SetText, button, text)
    end
end

function V.buttonWidth(button, text)
    local label = button.label
    local width
    if type(label) == "table" then
        width = V.textWidth(label)
    else
        local fontString = V.call(button, "GetFontString")
        width = type(fontString) == "table" and V.textWidth(fontString) or nil
    end
    width = width or string.len(text or "") * 7
    return math.max(V.WORLD_BUTTON_MIN, math.ceil(width + 2 * V.WORLD_BUTTON_PAD))
end

function V.placeButton(button, panel, text, titleWidth)
    V.setButtonText(button, text)
    local width = V.buttonWidth(button, text)
    pcall(button.SetSize, button, width, V.WORLD_BUTTON_H)
    button:ClearAllPoints()
    button:SetPoint("TOPLEFT", panel, "TOPLEFT", V.PAD + titleWidth + V.WORLD_GAP, -(V.PAD - 2))
    button:Show()
    return titleWidth + V.WORLD_GAP + width
end

function V.tipLines(button, title, text)
    local tip = type(ns.tip) == "function" and ns.tip() or nil
    if type(tip) ~= "table" then
        return
    end
    if type(ns.mapTooltipOwner) == "function" then
        ns.mapTooltipOwner(button)
    end
    pcall(tip.AddLine, tip, title, 1, 1, 1)
    pcall(tip.AddLine, tip, text, V.GRAY[1], V.GRAY[2], V.GRAY[3], true)
    pcall(tip.Show, tip)
end

function V.worldEnter(button)
    V.tipLines(button, L.DUNGEON_WORLD_BUTTON, L.DUNGEON_WORLD_TIP)
end

function V.instanceEnter(button)
    V.tipLines(button, L.DUNGEON_INSTANCE_BUTTON, L.DUNGEON_INSTANCE_TIP)
end

function V.ensureWorldPanel()
    local panel = V.worldPanel
    if panel then
        return panel
    end
    local D = V.maps()
    panel = V.panel("BetterMapsDungeonWorld", "TOPLEFT", V.HEAD_X, V.HEAD_Y)
    panel.title = D.text(panel, V.FONT_HEAD, "OVERLAY")
    panel.title:SetPoint("TOPLEFT", panel, "TOPLEFT", V.PAD, -V.PAD)
    panel.title:SetTextColor(V.GOLD[1], V.GOLD[2], V.GOLD[3])
    D.oneLine(panel.title, "LEFT")
    D.shadow(panel.title)
    panel.button = V.worldButton(panel, L.DUNGEON_INSTANCE_BUTTON, function()
        V.setWorldMode(false)
    end, V.instanceEnter)
    V.worldPanel = panel
    if V.uiScale then
        pcall(panel.SetScale, panel, 1 / V.uiScale)
    end
    return panel
end

function V.renderWorldPanel(id, entry)
    local D = V.maps()
    local panel = V.ensureWorldPanel()
    if panel.shownID == id and panel.shownLocale == L and V.call(panel, "IsShown") == true then
        return
    end
    panel.shownID, panel.shownLocale = id, L
    panel.title:SetText(D.displayName(id, entry))
    local width = V.placeButton(panel.button, panel, L.DUNGEON_INSTANCE_BUTTON, V.textWidth(panel.title))
    panel:SetSize(width + 2 * V.PAD, math.max(V.LINE + 4, V.WORLD_BUTTON_H) + 2 * V.PAD)
    V.anchorPanel(panel)
    panel:Show()
    V.info.worldPanel = true
end

function V.hideWorldPanel()
    if V.worldPanel then
        V.worldPanel:Hide()
        V.worldPanel.shownID = nil
    end
    V.info.worldPanel = false
end

function V.stepWorld(id, entry)
    if not V.mapShown() then
        V.worldApplied = false
        V.hideWorldPanel()
        return
    end
    if not V.worldApplied then
        V.worldApplied = true
        V.applyWorldTarget(id)
    end
    V.renderWorldPanel(id, entry)
    V.applyUiScale(false)
end

function V.worldReady()
    local D = V.maps()
    if not D or not V.enabled() or not V.inDungeon() then
        return nil
    end
    local id = V.currentID()
    if not id or not D.entry(id) or not D.has(id) then
        return nil
    end
    return id
end

function V.setWorldMode(value, quiet)
    value = value == true
    local id = V.worldReady()
    if not id then
        if not quiet then
            V.say(L.DUNGEON_WORLD_OUTSIDE)
        end
        return false
    end
    if value == V.worldActive(id) then
        if value and V.mapShown() then
            V.applyWorldTarget(id)
        end
        return true
    end
    V.worldMode = value
    V.worldInstance = value and id or nil
    V.worldApplied = false
    V.lastWorldSwitch = V.clock()
    if not value then
        local home = V.homeMap()
        local map = V.map()
        if home and V.mapShown() and V.shownMapID() ~= home and not V.gamepad()
            and map and type(map.SetMapID) == "function" then
            pcall(map.SetMapID, map, home)
        end
    elseif V.gamepad() then
        V.say(L.GAMEPAD_SWITCH_HINT)
    elseif not V.mapShown() and type(ns.openWorldMapSafe) == "function" then
        local target = V.worldTarget(id)
        pcall(ns.openWorldMapSafe, target and target.map or nil)
    end
    V.now()
    return true
end

function V.toggleWorldMode(quiet)
    local id = V.worldReady()
    return V.setWorldMode(not V.worldActive(id), quiet)
end

function V.bindingToggle()
    local ok, err = pcall(V.toggleWorldMode)
    if not ok then
        V.remember(err)
    end
end

_G.BetterMaps_ToggleDungeonWorld = V.bindingToggle

function V.bindingText()
    if type(L.BINDING_DUNGEON_WORLD) == "string" then
        _G.BINDING_NAME_BETTERMAPS_DUNGEON_WORLD = L.BINDING_DUNGEON_WORLD
    end
end

pcall(V.bindingText)

function V.isWorldWord(word)
    if type(word) ~= "string" or V.isSecret(word) then
        return false
    end
    word = string.lower(word)
    return V.WORLD_ON[word] == true or V.WORLD_OFF[word] == true or V.WORLD_TOGGLE[word] == true
end

function V.worldCommand(word)
    if not V.isWorldWord(word) then
        return false
    end
    word = string.lower(word)
    local done
    if V.WORLD_ON[word] then
        done = V.setWorldMode(true)
    elseif V.WORLD_OFF[word] then
        done = V.setWorldMode(false)
    else
        done = V.toggleWorldMode()
    end
    if done then
        V.say(string.format(L.DUNGEON_WORLD_STATE, V.onOff(V.worldActive(V.worldInstance))))
    end
    return true
end

function V.targetText()
    local id = V.worldInstance or V.state.id
    local target = id and V.worldTarget(id)
    if not target then
        return L.INST_NONE
    end
    local name
    if type(C_Map) == "table" and type(C_Map.GetMapInfo) == "function" then
        local ok, info = pcall(C_Map.GetMapInfo, target.map)
        if ok and type(info) == "table" and type(info.name) == "string" and not V.isSecret(info.name) then
            name = info.name
        end
    end
    local kind = target.kind == "zone" and L.DUNGEON_WORLD_KIND_ZONE or L.DUNGEON_WORLD_KIND_CONTINENT
    local spot = "-"
    if target.x and target.y then
        spot = string.format("%.1f/%.1f", target.x * 100, target.y * 100)
    end
    return string.format(L.DUNGEON_WORLD_DBG_TARGET, tostring(target.map), name or "?", kind, spot)
end

function V.worldDebugText()
    return string.format(L.DUNGEON_WORLD_DBG, V.onOff(V.worldActive(V.worldInstance)), V.targetText())
end

function V.onOff(value)
    if value then
        return L.STATE_ON
    end
    return L.STATE_OFF
end

function V.reasonText(reason)
    local key = "DUNGEON_MAP_R_" .. string.upper(tostring(reason or "closed"))
    local text = L[key]
    if type(text) ~= "string" or text == key then
        return tostring(reason)
    end
    return text
end

function V.stateText()
    return string.format(L.DUNGEON_MAP_STATE, V.onOff(V.enabled()))
end

function V.floorLabelText()
    local D = V.maps()
    if D and V.state.view == "world" then
        local art = D.journalWorld(D.entry(V.state.id), V.state)
        return art and D.floorLabel(art) or "-"
    end
    if V.state.view ~= "art" or not V.state.floor or not D then
        return "-"
    end
    local entry = D.entry(V.state.id)
    local position = D.floorPosition(entry, V.state.floor)
    local floors = D.artFloors(entry)
    if position and floors[position] then
        return D.floorLabel(floors[position])
    end
    return tostring(V.state.floor)
end

function V.floorSourceText()
    local key = "DUNGEON_MAP_FS_" .. string.upper(tostring(V.floorSource or "default"))
    local text = L[key]
    if type(text) ~= "string" then
        text = tostring(V.floorSource)
    end
    if V.floorSource == "room" and V.roomSource then
        local sub = L["DUNGEON_MAP_RS_" .. string.upper(tostring(V.roomSource))]
        if type(sub) == "string" then
            text = text .. ", " .. sub
        end
    end
    return text
end

function V.roomText()
    local D = V.maps()
    if type(V.room) == "table" and D then
        return D.roomLabel(V.room) or V.room.name or "-"
    end
    return "-"
end

function V.levelText(value)
    value = V.numberOrNil(value)
    if not value then
        return "-"
    end
    return tostring(math.floor(value))
end

function V.reasonsText()
    if type(ns.overlaysReasons) ~= "function" then
        return "-"
    end
    local ok, list = pcall(ns.overlaysReasons)
    if not ok or type(list) ~= "table" or #list == 0 then
        return "-"
    end
    return table.concat(list, ", ")
end

function V.flag(value)
    if V.isSecret(value) then
        return "?"
    end
    if value == true then
        return L.STATE_YES
    end
    if value == false then
        return L.STATE_NO
    end
    return "?"
end

function V.numberText(value, digits)
    value = V.numberOrNil(value)
    if not value then
        return "-"
    end
    return string.format("%." .. tostring(digits or 0) .. "f", value)
end

function V.mouseText()
    local under = L.STATE_OFF
    if V.frame and V.call(V.frame, "IsMouseEnabled") == true then
        under = L.STATE_ON
    end
    local marker = "-"
    local button = V.markers[1]
    if button then
        if button.mouseMode == "motion" then
            marker = L.DUNGEON_MAP_MOUSE_MOTION
        elseif button.mouseMode == "off" then
            marker = L.STATE_OFF
        else
            marker = L.STATE_ON
        end
    end
    return string.format(L.DUNGEON_MAP_DBG_MOUSE, under, marker)
end

function V.parentName(frame)
    if not frame then
        return "-"
    end
    if frame == V.frame then
        return "BetterMapsDungeon"
    end
    if frame == (V.canvasRef or V.canvas()) then
        return "Canvas"
    end
    local name = V.call(frame, "GetName")
    if type(name) == "string" and not V.isSecret(name) then
        return name
    end
    return "?"
end

function V.blizzardBossPins()
    local map = V.map()
    local pools = map and map.pinPools
    local count = 0
    if type(pools) ~= "table" or V.isSecret(pools) then
        return count
    end
    for template, pool in pairs(pools) do
        if type(template) == "string" and string.find(template, "Encounter", 1, true)
            and type(pool) == "table" and type(pool.EnumerateActive) == "function" then
            local ok, iter, state, init = pcall(pool.EnumerateActive, pool)
            if ok and type(iter) == "function" then
                pcall(function()
                    for first, second in iter, state, init do
                        local pin = type(first) == "table" and first or second
                        if type(pin) == "table" and V.call(pin, "IsShown") == true then
                            count = count + 1
                        end
                    end
                end)
            end
        end
    end
    return count
end

function V.markerText()
    local button
    for index = 1, #V.markers do
        if V.markers[index].mapActive then
            button = V.markers[index]
            break
        end
    end
    local canvasScale = V.numberOrNil(V.call(V.canvasRef or V.canvas(), "GetScale")) or 1
    local size = button and V.numberOrNil(button.faceSize) or V.bossSize()
    local scale = button and V.numberOrNil(V.call(button, "GetScale")) or 1
    return string.format(L.DUNGEON_MAP_DBG_MARKER, V.parentName(button and V.call(button, "GetParent")),
        V.numberText(size), V.numberText(scale, 3), V.numberText(size * scale * canvasScale, 1),
        V.numberText(V.bossSize()), tostring(V.blizzardBossPins()))
end

function V.visibleText()
    local frame = V.frame
    local width = V.numberText(V.call(frame, "GetWidth"))
    local height = V.numberText(V.call(frame, "GetHeight"))
    local strata = V.call(frame, "GetFrameStrata")
    if type(strata) ~= "string" or V.isSecret(strata) then
        strata = "-"
    end
    return string.format(L.DUNGEON_MAP_DBG_VISIBLE, V.flag(V.call(frame, "IsVisible")),
        V.numberText(V.call(frame, "GetEffectiveAlpha"), 2), V.numberText(V.call(frame, "GetFrameLevel")), strata,
        width .. "x" .. height, V.flag(V.call(V.canvasRef or V.canvas(), "IsVisible")),
        V.flag(V.call(V.container(), "IsVisible")))
end

function V.textureFile(texture)
    local file = V.call(texture, "GetTextureFileID")
    if file == nil then
        file = V.call(texture, "GetTexture")
    end
    if V.isSecret(file) or (type(file) ~= "number" and type(file) ~= "string") then
        return "-"
    end
    return tostring(file)
end

function V.artText()
    local texture = V.textures.art[1]
    local D = V.maps()
    local window = D and D.textures and D.textures.art and D.textures.art[1]
    local width = V.numberText(V.call(texture, "GetWidth"))
    local height = V.numberText(V.call(texture, "GetHeight"))
    local failed = V.numberOrNil(V.target.artFailed) or 0
    local windowFailed = D and D.windowTargetCache and V.numberOrNil(D.windowTargetCache.artFailed) or 0
    return string.format(L.DUNGEON_MAP_DBG_ART, V.textureFile(texture), tostring(failed),
        V.flag(V.call(texture, "IsVisible")), width .. "x" .. height, V.textureFile(window), tostring(windowFailed),
        V.flag(V.call(window, "IsVisible")))
end

function V.loadWord(method)
    if method == "path" then
        return L.DUNGEON_MAP_LOAD_PATH
    end
    if method == "id" then
        return L.DUNGEON_MAP_LOAD_ID
    end
    if method == "none" then
        return L.DUNGEON_MAP_LOAD_NONE
    end
    return "-"
end

function V.loadPart(target)
    if type(target) ~= "table" or target.artTotal == nil then
        return "-"
    end
    local state = target.artMissing and L.DUNGEON_MAP_ART_MISSING or L.DUNGEON_MAP_ART_OK
    return string.format(L.DUNGEON_MAP_DBG_LOAD_PART, tostring(target.artFloor or "-"), state,
        V.loadWord(target.artFirst), tostring(target.artByPath or 0), tostring(target.artByID or 0),
        tostring(target.artFailed or 0), tostring(target.artTotal or 0))
end

function V.loadText()
    local D = V.maps()
    local window = D and D.windowTargetCache or nil
    local windowFallback = D and D.artFallback ~= nil and D.artFallback == D.state.id or false
    return string.format(L.DUNGEON_MAP_DBG_LOAD, V.loadPart(V.target), V.loadPart(window),
        V.flag(V.artFallback == true), V.flag(windowFallback))
end

function V.debugLines()
    local lines = {}
    lines[#lines + 1] = string.format(L.DUNGEON_MAP_DBG_STATE, V.onOff(V.enabled()),
        V.active and L.DUNGEON_MAP_ACTIVE or L.DUNGEON_MAP_INACTIVE, V.reasonText(V.reason))
    lines[#lines + 1] = string.format(L.DUNGEON_MAP_DBG_VIEW, tostring(V.state.view or "-"), V.floorLabelText(),
        V.floorSourceText(), V.roomText(), V.info.roomBox and L.STATE_YES or L.STATE_NO)
    lines[#lines + 1] = string.format(L.DUNGEON_MAP_DBG_BOSSES, tostring(V.info.bosses or 0),
        tostring(V.info.unplaced or 0), tostring(V.info.total or 0))
    lines[#lines + 1] = string.format(L.DUNGEON_MAP_DBG_LEVELS, V.levelText(V.call(V.frame, "GetFrameLevel")),
        V.levelText(V.levels.marker), V.levelText(V.levels.base), V.levelText(V.levels.blizzard), V.reasonsText())
    lines[#lines + 1] = string.format(L.DUNGEON_MAP_DBG_TEXTURES, tostring(V.shownCount(V.textures.art)),
        tostring(V.shownCount(V.textures.terrain)), tostring(V.shownCount(V.textures.wmo)),
        tostring(V.info.builds or 0), V.lastError or "-")
    lines[#lines + 1] = V.mouseText()
    lines[#lines + 1] = V.visibleText()
    lines[#lines + 1] = V.artText()
    lines[#lines + 1] = V.loadText()
    lines[#lines + 1] = V.markerText()
    lines[#lines + 1] = V.worldDebugText()
    return lines
end

function V.debug()
    local lines = V.debugLines()
    for index = 1, #lines do
        V.say(lines[index])
    end
end

function V.summary()
    V.say(string.format(L.DUNGEON_MAP_SUMMARY, V.onOff(V.enabled()),
        V.active and L.DUNGEON_MAP_ACTIVE or L.DUNGEON_MAP_INACTIVE, V.reasonText(V.reason),
        tostring(V.state.id or "-"), tostring(V.state.view or "-"), V.floorLabelText(), tostring(V.info.bosses or 0)))
    V.say(V.worldDebugText())
end

function V.command(args)
    if type(args) ~= "table" then
        args = {}
    end
    local value = args[1]
    if value == nil then
        V.say(V.stateText())
        return
    end
    if type(value) ~= "string" or V.isSecret(value) then
        V.say(L.DUNGEON_MAP_INVALID)
        return
    end
    value = string.lower(value)
    if value == "debug" then
        V.debug()
        return
    end
    if V.worldCommand(value) then
        return
    end
    if V.SIZE_WORDS[value] or V.SIZE_WORDS[(string.gsub(args[1], "[A-Z]", string.lower))] then
        V.sizeCommand(args[2])
        return
    end
    if V.TOGGLE[value] then
        V.setEnabled(not V.enabled())
    elseif V.ON[value] or V.OFF[value] then
        V.setEnabled(V.ON[value] == true)
    else
        V.say(L.DUNGEON_MAP_INVALID)
        return
    end
    V.say(V.stateText())
end

function V.onEvent(event, ...)
    if V.isSecret(event) or type(event) ~= "string" then
        return
    end
    if event == "ADDON_LOADED" then
        local name = ...
        if V.isSecret(name) or name ~= "Blizzard_WorldMap" then
            return
        end
    end
    V.trySetup()
end

if type(ns.onMapShow) == "function" then
    ns.onMapShow(V.onMapShow)
end
if type(ns.onMapHide) == "function" then
    ns.onMapHide(V.onMapHide)
end

pcall(V.ensureDriver)

pcall(function()
    local events = CreateFrame("Frame")
    events:SetScript("OnEvent", function(_, event, ...)
        local ok, err = pcall(V.onEvent, event, ...)
        if not ok then
            V.remember(err)
        end
    end)
    for _, name in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA" }) do
        pcall(events.RegisterEvent, events, name)
    end
    V.eventFrame = events
end)
