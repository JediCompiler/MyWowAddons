local ADDON, ns = ...
local L = ns.L

local B = {}
ns.mapLabels = B

B.GOLD = { 255 / 255, 226 / 255, 138 / 255 }
B.CREAM = { 255 / 255, 245 / 255, 220 / 255 }
B.FACTION = {
    alliance = { 111 / 255, 177 / 255, 255 / 255 },
    horde = { 255 / 255, 122 / 255, 107 / 255 },
    contested = { 255 / 255, 209 / 255, 0 / 255 },
}
B.SIZE = { zone = 14, level = 10, city = 12, sub = 10 }
B.SIZE_GROUP = { zone = "zones", level = "zones", city = "zones", sub = "subs" }
B.SIZE_MIN = 6
B.WORLD_FACTOR = 0.75
B.SCALE_MIN = 50
B.SCALE_MAX = 200
B.SCALE_DEFAULT = 100
B.SHRINK_KEY = "labelZoomShrink"
B.SHRINK_VAR = "BMAPS_LABELZOOMSHRINK"
B.SHRINK_MIN = 0
B.SHRINK_MAX = 80
B.SHRINK_DEFAULT = 50
B.ZOOM_WORDS = { zoom = true, verkleinern = true, shrink = true }
B.SCALES = {
    zones = { key = "labelZoneScale", var = "BMAPS_LABELZONESIZE", text = "LABELS_OPT_ZONESIZE" },
    subs = { key = "labelSubScale", var = "BMAPS_LABELSUBSIZE", text = "LABELS_OPT_SUBSIZE" },
}
B.SIZE_WORDS = { size = true, groesse = true, ["gr\195\182\195\159e"] = true }
B.COLOR = { zone = B.GOLD, city = B.GOLD, sub = B.CREAM }
B.ORDER = { zone = 1, city = 2, sub = 3 }
B.FLAGS = "OUTLINE"
B.FALLBACK_FONT = "Fonts\\FRIZQT__.TTF"
B.SHADOW_X = 1
B.SHADOW_Y = -1
B.MAX_LABELS = 400
B.MAX_LINES = 4000
B.SUB_TILES = 160
B.LINE_COLOR = { 1, 1, 1, 0.85 }
B.LINE_WIDTH = 2
B.LINE_MIN = 3
B.MARGIN = 0.05
B.PAD = 2
B.LEVEL_GAP = 1
B.LEVEL_OFFSET = 2
B.LEVEL_FORMAT = "%d\226\128\147%d"
B.EMPTY = {}
B.SCALE_EPSILON = 0.0005
B.RESCALE_DELAY = 0.15
B.REGION_PAD = 0.5
B.OPTIONS = {
    zones = { key = "labelZones", var = "BMAPS_LABELZONES", text = "LABELS_OPT_ZONES", default = true },
    subs = { key = "labelSubs", var = "BMAPS_LABELSUBS", text = "LABELS_OPT_SUBS", default = true },
    levels = { key = "labelLevels", var = "BMAPS_LABELLEVELS", text = "LABELS_OPT_LEVELS", default = true },
    outlines = { key = "outlines", var = "BMAPS_OUTLINES", text = "LABELS_OPT_OUTLINES", default = false },
}
B.OPTION_ORDER = { "zones", "subs", "levels", "outlines" }
B.ALIASES = { zonen = "zones", orte = "subs", stufen = "levels", grenzen = "outlines", borders = "outlines" }
B.ON = { on = true, an = true, ein = true, ["1"] = true, yes = true, ja = true }
B.OFF = { off = true, aus = true, ["0"] = true, no = true, nein = true }

B.frame = nil
B.parentRef = nil
B.fontFile = nil
B.free = {}
B.used = {}
B.lines = {}
B.lineFree = {}
B.linesFailed = false
B.boxes = setmetatable({}, { __mode = "k" })
B.lastError = nil
B.counterScale = nil
B.lastContext = nil
B.region = nil
B.builtSubs = nil
B.driver = nil
B.sinceBuild = 0
B.sizes = { zone = 14, level = 10, city = 12, sub = 10 }
B.zoom = 0
B.info = { zone = 0, city = 0, sub = 0, level = 0, dropped = 0, shifted = 0, lines = 0, scale = nil, mapScale = nil, mapID = nil }

function B.isSecret(value)
    if type(ns.isSecret) == "function" then
        return ns.isSecret(value)
    end
    if issecretvalue and issecretvalue(value) then
        return true
    end
    return false
end

function B.numberOrNil(value)
    if B.isSecret(value) or type(value) ~= "number" then
        return nil
    end
    if value ~= value or value == math.huge or value == -math.huge then
        return nil
    end
    return value
end

function B.call(object, method, ...)
    if type(object) ~= "table" or type(object[method]) ~= "function" then
        return nil
    end
    local ok, value = pcall(object[method], object, ...)
    if ok then
        return value
    end
    return nil
end

function B.say(text)
    if type(ns.say) == "function" then
        ns.say(text)
    elseif type(print) == "function" then
        print(text)
    end
end

function B.remember(err)
    local ok, text = pcall(tostring, err)
    B.lastError = ok and text or "?"
    if type(ns.errorLog) == "table" and type(ns.errorLog.module) == "function" then
        pcall(ns.errorLog.module, "MapLabels", B.lastError)
    end
end

function B.db()
    if type(ns.getDB) == "function" then
        local ok, db = pcall(ns.getDB)
        if ok and type(db) == "table" then
            return db
        end
    end
    return B.EMPTY
end

function B.option(name)
    local spec = B.OPTIONS[name]
    local value = B.db()[spec.key]
    if type(value) ~= "boolean" then
        return spec.default
    end
    return value
end

function B.scaleValue(name)
    local spec = B.SCALES[name]
    local value = B.numberOrNil(B.db()[spec.key])
    if not value then
        return B.SCALE_DEFAULT
    end
    return math.min(B.SCALE_MAX, math.max(B.SCALE_MIN, math.floor(value + 0.5)))
end

function B.shrinkValue()
    local value = B.numberOrNil(B.db()[B.SHRINK_KEY])
    if not value then
        return B.SHRINK_DEFAULT
    end
    return math.min(B.SHRINK_MAX, math.max(B.SHRINK_MIN, math.floor(value + 0.5)))
end

function B.clamp01(value)
    value = B.numberOrNil(value)
    if not value then
        return nil
    end
    return math.min(1, math.max(0, value))
end

function B.zoomFromScale()
    local map = B.mapFrame()
    local container = map and map.ScrollContainer
    if type(container) ~= "table" then
        return nil
    end
    local scale = B.numberOrNil(B.call(container, "GetCanvasScale"))
    local low = B.numberOrNil(B.call(container, "GetScaleForMinZoom"))
    local high = B.numberOrNil(B.call(container, "GetScaleForMaxZoom"))
    if not scale or not low or not high or high <= low then
        return nil
    end
    return B.clamp01((scale - low) / (high - low))
end

function B.zoomPercent()
    local zoom = B.clamp01(B.call(B.mapFrame(), "GetCanvasZoomPercent"))
    if zoom then
        return zoom
    end
    return B.zoomFromScale() or 0
end

function B.sizeOf(kind, world, zoom)
    local size = B.SIZE[kind] * B.scaleValue(B.SIZE_GROUP[kind]) / 100
    if world then
        size = size * B.WORLD_FACTOR
    end
    zoom = B.clamp01(zoom) or 0
    size = size * (1 - B.shrinkValue() / 100 * zoom)
    return math.max(B.SIZE_MIN, math.floor(size + 0.5))
end

function B.updateSizes(world, zoom)
    if zoom == nil then
        zoom = B.zoomPercent()
    end
    B.zoom = B.clamp01(zoom) or 0
    for kind in pairs(B.SIZE) do
        B.sizes[kind] = B.sizeOf(kind, world, B.zoom)
    end
end

function B.terrain()
    local terrain = ns.mapTerrain
    if type(terrain) == "table" then
        return terrain
    end
    return nil
end

function B.changed()
    local terrain = B.terrain()
    if terrain then
        terrain.dirty = true
    end
end

function B.upper(text)
    if not string.find(text, "[\128-\255]") then
        return string.upper(text)
    end
    local rest = string.gsub(text, "\195[\128-\191]", "")
    if string.find(rest, "[\128-\255]") then
        return text
    end
    local upper = string.upper(text)
    upper = string.gsub(upper, "\195([\160-\190])", function(byte)
        local code = string.byte(byte)
        if code == 183 then
            return nil
        end
        return "\195" .. string.char(code - 32)
    end)
    return upper
end

function B.nameOf(entry)
    local first, second = entry.en, entry.name
    if ns.activeLocale == "deDE" then
        first, second = entry.name, entry.en
    end
    if type(first) == "string" and first ~= "" then
        return first
    end
    if type(second) == "string" and second ~= "" then
        return second
    end
    return nil
end

function B.levelRange(entry)
    local zones = ns.mapZones
    local map = B.numberOrNil(entry.map)
    local zone = type(zones) == "table" and map and zones[map]
    if type(zone) ~= "table" then
        return nil
    end
    local low, high = B.numberOrNil(zone.lmin), B.numberOrNil(zone.lmax)
    if not low or not high then
        return nil
    end
    return low, high
end

function B.levelText(entry)
    local low, high = B.levelRange(entry)
    if not low then
        return nil
    end
    if low == high then
        return tostring(low)
    end
    return string.format(B.LEVEL_FORMAT, low, high)
end

function B.factionColor(entry)
    return B.FACTION[entry.faction] or B.FACTION.contested
end

function B.font()
    if B.fontFile then
        return B.fontFile
    end
    local file
    if type(GameFontNormal) == "table" and type(GameFontNormal.GetFont) == "function" then
        local ok, value = pcall(GameFontNormal.GetFont, GameFontNormal)
        if ok and type(value) == "string" and value ~= "" and not B.isSecret(value) then
            file = value
        end
    end
    B.fontFile = file or B.FALLBACK_FONT
    return B.fontFile
end

function B.ensureFrame(parent)
    local frame = B.frame
    if not frame then
        frame = CreateFrame("Frame", "BetterMapsLabels", parent)
        pcall(frame.EnableMouse, frame, false)
        B.frame = frame
        B.parentRef = parent
    elseif B.parentRef ~= parent then
        frame:SetParent(parent)
        B.parentRef = parent
    end
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    return frame
end

function B.applyLevel()
    local frame, terrain = B.frame, B.terrain()
    if not frame or not terrain or not terrain.frame then
        return
    end
    local level = B.numberOrNil(B.call(terrain.frame, "GetFrameLevel"))
    if level then
        pcall(frame.SetFrameLevel, frame, level + B.LEVEL_OFFSET)
    end
end

function B.ownLevel()
    return B.frame and B.numberOrNil(B.call(B.frame, "GetFrameLevel"))
end

function B.acquire(frame, kind)
    local text = table.remove(B.free)
    if not text then
        text = frame:CreateFontString(nil, "OVERLAY")
        pcall(text.SetShadowColor, text, 0, 0, 0, 1)
        pcall(text.SetShadowOffset, text, B.SHADOW_X, B.SHADOW_Y)
        pcall(text.SetJustifyH, text, "CENTER")
    end
    local size = B.sizes[kind] or B.SIZE[kind]
    if text.bmSize ~= size then
        local ok = pcall(text.SetFont, text, B.font(), size, B.FLAGS)
        if not ok and B.fontFile ~= B.FALLBACK_FONT then
            pcall(text.SetFont, text, B.FALLBACK_FONT, size, B.FLAGS)
        end
        text.bmSize = size
    end
    text.bmKind = kind
    B.used[#B.used + 1] = text
    return text
end

function B.releaseText(text)
    text:Hide()
    text:ClearAllPoints()
    text.bmKind = nil
    B.free[#B.free + 1] = text
end

function B.releaseAll()
    for index = #B.used, 1, -1 do
        B.releaseText(B.used[index])
        B.used[index] = nil
    end
    for index = #B.lines, 1, -1 do
        local line = B.lines[index]
        line:Hide()
        B.lineFree[#B.lineFree + 1] = line
        B.lines[index] = nil
    end
end

function B.hide()
    B.releaseAll()
    if B.frame then
        B.frame:Hide()
    end
end

function B.canvasScale(context)
    local scale = B.numberOrNil(B.call(context.canvas, "GetScale"))
    if not scale or scale <= 0 then
        local terrain = B.terrain()
        scale = terrain and B.numberOrNil(terrain.scale())
    end
    if not scale or scale <= 0 then
        return 1
    end
    return scale
end

function B.mapFrame()
    local map = rawget(_G, "WorldMapFrame")
    if type(map) ~= "table" then
        return nil
    end
    return map
end

function B.mapScale()
    local scale = B.numberOrNil(B.call(B.mapFrame(), "GetScale"))
    if not scale or scale <= 0 then
        return 1
    end
    return scale
end

function B.frameVisible()
    local frame = B.frame
    if not frame then
        return false
    end
    if type(frame.IsVisible) == "function" then
        return B.call(frame, "IsVisible") == true
    end
    return B.call(frame, "IsShown") == true
end

function B.driverStep(elapsed)
    elapsed = B.numberOrNil(elapsed) or 0
    if elapsed > 0 then
        B.sinceBuild = B.sinceBuild + elapsed
    end
    local built = B.numberOrNil(B.info.mapScale)
    if not B.lastContext or not built or not B.frameVisible() then
        return
    end
    if math.abs(B.mapScale() - built) <= B.SCALE_EPSILON then
        return
    end
    if B.sinceBuild < B.RESCALE_DELAY then
        return
    end
    B.rebuild(B.lastContext)
end

if type(ns.perfWrap) == "function" then
    B.driverStep = ns.perfWrap("labels", B.driverStep)
end

function B.regionOf(view)
    local padX = (view.nx1 - view.nx0) * B.REGION_PAD
    local padY = (view.ny1 - view.ny0) * B.REGION_PAD
    return { nx0 = math.max(0, view.nx0 - padX), nx1 = math.min(1, view.nx1 + padX),
        ny0 = math.max(0, view.ny0 - padY), ny1 = math.min(1, view.ny1 + padY),
        width = view.width, height = view.height }
end

function B.inside(view, region)
    if type(region) ~= "table" then
        return false
    end
    return view.nx0 >= region.nx0 - B.SCALE_EPSILON and view.nx1 <= region.nx1 + B.SCALE_EPSILON
        and view.ny0 >= region.ny0 - B.SCALE_EPSILON and view.ny1 <= region.ny1 + B.SCALE_EPSILON
end

function B.subsGate(context)
    return (context.visible or 0) <= B.SUB_TILES
end

function B.needsRebuild(context)
    local built = B.numberOrNil(B.info.scale)
    if not built or math.abs(B.canvasScale(context) - built) > B.SCALE_EPSILON then
        return true
    end
    local mapBuilt = B.numberOrNil(B.info.mapScale)
    if not mapBuilt or math.abs(B.mapScale() - mapBuilt) > B.SCALE_EPSILON then
        return true
    end
    if B.subsGate(context) ~= B.builtSubs then
        return true
    end
    return not B.inside(context.view, B.region)
end

function B.updateView(context)
    if type(context) ~= "table" or type(context.view) ~= "table" or not B.lastContext or not B.frameVisible() then
        return true
    end
    if context.mapID ~= B.lastContext.mapID then
        return true
    end
    B.lastContext = context
    if not B.needsRebuild(context) then
        return true
    end
    if B.sinceBuild < B.RESCALE_DELAY then
        return false
    end
    B.rebuild(context)
    return true
end

function B.onDriver(_, elapsed)
    local ok, err = pcall(B.driverStep, elapsed)
    if not ok then
        B.sinceBuild = 0
        B.remember(err)
    end
end

function B.ensureDriver()
    local map = B.mapFrame()
    if B.driver or not map or type(CreateFrame) ~= "function" then
        return
    end
    local driver = CreateFrame("Frame", nil, map)
    driver:SetScript("OnUpdate", B.onDriver)
    B.driver = driver
end

function B.toPart(part, north, west)
    local terrain = B.terrain()
    local nx, ny = terrain.toMap(part.geo, north, west)
    local rect = part.rect
    return rect.x0 + nx * (rect.x1 - rect.x0), rect.y0 + ny * (rect.y1 - rect.y0)
end

function B.inView(view, nx, ny, margin)
    return nx >= view.nx0 - margin and nx <= view.nx1 + margin and ny >= view.ny0 - margin
        and ny <= view.ny1 + margin
end

function B.wanted(kind, context)
    if kind == "zone" or kind == "city" then
        if not B.option("zones") then
            return false
        end
        return kind == "zone" or not context.composite
    end
    if kind == "sub" then
        return B.option("subs") and not context.composite and (context.visible or 0) <= B.SUB_TILES
    end
    return false
end

function B.candidates(context)
    local data = ns.mapZoneLabels
    local list = {}
    if type(data) ~= "table" then
        return list
    end
    local view, region = context.view, context.region or context.view
    for _, part in ipairs(context.parts) do
        local entries = data[part.instanceID]
        if type(entries) == "table" then
            for index = 1, #entries do
                local entry = entries[index]
                local kind = type(entry) == "table" and entry.kind
                local north, west = type(entry) == "table" and B.numberOrNil(entry.x), type(entry) == "table" and B.numberOrNil(entry.y)
                if B.ORDER[kind] and north and west and B.wanted(kind, context) then
                    local nx, ny = B.toPart(part, north, west)
                    if B.inView(region, nx, ny, B.MARGIN) then
                        local item = { entry = entry, kind = kind, nx = nx, ny = ny, order = B.ORDER[kind],
                            seq = #list + 1, inside = B.inView(view, nx, ny, B.MARGIN) }
                        if context.composite and kind == "zone" then
                            item.lmin = B.levelRange(entry)
                        end
                        list[#list + 1] = item
                    end
                end
            end
        end
    end
    table.sort(list, function(a, b)
        if a.order ~= b.order then
            return a.order < b.order
        end
        if a.inside ~= b.inside then
            return a.inside
        end
        if (a.lmin ~= nil) ~= (b.lmin ~= nil) then
            return a.lmin ~= nil
        end
        if a.lmin and a.lmin ~= b.lmin then
            return a.lmin < b.lmin
        end
        return a.seq < b.seq
    end)
    return list
end

function B.overlaps(boxes, box)
    for index = 1, #boxes do
        local other = boxes[index]
        if box[1] < other[3] and other[1] < box[3] and box[2] < other[4] and other[2] < box[4] then
            return true
        end
    end
    return false
end

function B.width(text)
    return B.numberOrNil(B.call(text, "GetStringWidth")) or 0
end

function B.boxAt(px, py, width, total)
    return { px - width / 2 - B.PAD, py - total / 2 - B.PAD, px + width / 2 + B.PAD, py + total / 2 + B.PAD }
end

function B.drop(text)
    B.used[#B.used] = nil
    B.releaseText(text)
    B.info.dropped = B.info.dropped + 1
end

function B.place(frame, item, px, py, boxes, world)
    local entry, kind = item.entry, item.kind
    local name = B.nameOf(entry)
    if not name then
        return
    end
    if kind ~= "sub" then
        name = B.upper(name)
    end
    local text = B.acquire(frame, kind)
    text:SetText(name)
    local width = B.width(text)
    local height = B.sizes[kind]
    local level, levelText
    if kind == "zone" and B.option("levels") then
        levelText = B.levelText(entry)
    end
    local total = height
    if levelText then
        total = total + B.LEVEL_GAP + B.sizes.level
    end
    local box = B.boxAt(px, py, width, total)
    if kind == "sub" and B.overlaps(boxes, box) then
        return B.drop(text)
    end
    if kind == "zone" and world and B.overlaps(boxes, box) then
        py = py + height
        box = B.boxAt(px, py, width, total)
        if B.overlaps(boxes, box) then
            return B.drop(text)
        end
        B.info.shifted = B.info.shifted + 1
    end
    boxes[#boxes + 1] = box
    local color = B.COLOR[kind]
    text:SetTextColor(color[1], color[2], color[3], 1)
    text:ClearAllPoints()
    text:SetPoint("CENTER", frame, "TOPLEFT", px, -(py - total / 2 + height / 2))
    text:Show()
    B.info[kind] = B.info[kind] + 1
    if levelText then
        level = B.acquire(frame, "level")
        level:SetText(levelText)
        local faction = B.factionColor(entry)
        level:SetTextColor(faction[1], faction[2], faction[3], 1)
        level:ClearAllPoints()
        level:SetPoint("TOP", text, "BOTTOM", 0, -B.LEVEL_GAP)
        level:Show()
        B.info.level = B.info.level + 1
    end
end

function B.ringBox(ring)
    local box = B.boxes[ring]
    if box then
        return box
    end
    local minN, maxN, minW, maxW
    for index = 1, #ring - 1, 2 do
        local north, west = B.numberOrNil(ring[index]), B.numberOrNil(ring[index + 1])
        if north and west then
            minN = minN and math.min(minN, north) or north
            maxN = maxN and math.max(maxN, north) or north
            minW = minW and math.min(minW, west) or west
            maxW = maxW and math.max(maxW, west) or west
        end
    end
    box = { minN = minN, maxN = maxN, minW = minW, maxW = maxW }
    B.boxes[ring] = box
    return box
end

function B.ringVisible(part, view, ring)
    local box = B.ringBox(ring)
    if not box.minN then
        return false
    end
    local ax, ay = B.toPart(part, box.maxN, box.maxW)
    local bx, by = B.toPart(part, box.minN, box.minW)
    local x0, x1 = math.min(ax, bx), math.max(ax, bx)
    local y0, y1 = math.min(ay, by), math.max(ay, by)
    return x1 >= view.nx0 and x0 <= view.nx1 and y1 >= view.ny0 and y0 <= view.ny1
end

function B.acquireLine(frame)
    if #B.lines >= B.MAX_LINES or B.linesFailed then
        return nil
    end
    local line = table.remove(B.lineFree)
    if not line then
        if type(frame.CreateLine) ~= "function" then
            B.linesFailed = true
            return nil
        end
        local ok, value = pcall(frame.CreateLine, frame, nil, "ARTWORK")
        if not ok or type(value) ~= "table" then
            B.linesFailed = true
            return nil
        end
        line = value
        local color = B.LINE_COLOR
        pcall(line.SetColorTexture, line, color[1], color[2], color[3], color[4])
    end
    pcall(line.SetThickness, line, B.LINE_WIDTH)
    B.lines[#B.lines + 1] = line
    return line
end

function B.segment(frame, ax, ay, bx, by)
    local line = B.acquireLine(frame)
    if not line then
        return false
    end
    line:SetStartPoint("TOPLEFT", frame, ax, -ay)
    line:SetEndPoint("TOPLEFT", frame, bx, -by)
    line:Show()
    return true
end

function B.drawRing(frame, part, ring, sx, sy)
    local count = math.floor(#ring / 2)
    if count < 2 then
        return true
    end
    local nx, ny = B.toPart(part, ring[1], ring[2])
    local startX, startY = nx * sx, ny * sy
    local lastX, lastY = startX, startY
    for index = 2, count do
        local north, west = B.numberOrNil(ring[index * 2 - 1]), B.numberOrNil(ring[index * 2])
        if north and west then
            nx, ny = B.toPart(part, north, west)
            local px, py = nx * sx, ny * sy
            local dx, dy = px - lastX, py - lastY
            if dx * dx + dy * dy >= B.LINE_MIN * B.LINE_MIN then
                if not B.segment(frame, lastX, lastY, px, py) then
                    return false
                end
                lastX, lastY = px, py
            end
        end
    end
    if lastX ~= startX or lastY ~= startY then
        return B.segment(frame, lastX, lastY, startX, startY)
    end
    return true
end

function B.drawOutlines(frame, context, sx, sy)
    if not B.option("outlines") or context.composite then
        return
    end
    local data = ns.mapOutlines
    if type(data) ~= "table" then
        return
    end
    for _, part in ipairs(context.parts) do
        local zones = data[part.instanceID]
        if type(zones) == "table" then
            for _, rings in pairs(zones) do
                if type(rings) == "table" then
                    for index = 1, #rings do
                        local ring = rings[index]
                        if type(ring) == "table" and B.ringVisible(part, context.region or context.view, ring) then
                            if not B.drawRing(frame, part, ring, sx, sy) then
                                return
                            end
                        end
                    end
                end
            end
        end
    end
end

function B.withRegion(context)
    local copy = {}
    for key, value in pairs(context) do
        copy[key] = value
    end
    copy.region = B.region
    return copy
end

function B.rebuild(context)
    local info = B.info
    info.zone, info.city, info.sub, info.level, info.dropped, info.lines = 0, 0, 0, 0, 0, 0
    info.shifted = 0
    info.mapID = context.mapID
    B.lastContext = context
    B.sinceBuild = 0
    B.region = B.regionOf(context.view)
    B.builtSubs = B.subsGate(context)
    local ok, err = pcall(B.ensureDriver)
    if not ok then
        B.remember(err)
    end
    B.releaseAll()
    local frame = B.ensureFrame(context.frame)
    local scale = B.canvasScale(context)
    local mapScale = B.mapScale()
    info.scale = scale
    info.mapScale = mapScale
    B.counterScale = 1 / (scale * mapScale)
    pcall(frame.SetScale, frame, B.counterScale)
    local sx, sy = context.view.width * scale * mapScale, context.view.height * scale * mapScale
    frame:SetSize(sx, sy)
    B.applyLevel()
    frame:Show()
    B.drawOutlines(frame, B.withRegion(context), sx, sy)
    info.lines = #B.lines
    local world = context.composite == true
    B.updateSizes(world)
    local list = B.candidates(B.withRegion(context))
    local boxes = {}
    for index = 1, #list do
        if #B.used >= B.MAX_LABELS then
            break
        end
        local item = list[index]
        B.place(frame, item, item.nx * sx, item.ny * sy, boxes, world)
    end
end

function B.onOff(value)
    if value then
        return L.STATE_ON
    end
    return L.STATE_OFF
end

function B.optionName(name)
    return L[B.OPTIONS[name].text]
end

function B.stateText()
    return string.format(L.LABELS_STATE, B.onOff(B.option("zones")), B.onOff(B.option("subs")),
        B.onOff(B.option("levels")), B.onOff(B.option("outlines")))
end

function B.set(name, value)
    local db = B.db()
    if db == B.EMPTY then
        return false
    end
    local spec = B.OPTIONS[name]
    db[spec.key] = value and true or false
    B.changed()
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, spec.var)
    end
    return true
end

function B.sizeText()
    return string.format(L.LABELS_SIZE_STATE, B.scaleValue("zones"), B.scaleValue("subs"))
end

function B.setScale(name, value)
    local db = B.db()
    local spec = B.SCALES[name]
    value = B.numberOrNil(value)
    if db == B.EMPTY or not spec or not value or value < B.SCALE_MIN or value > B.SCALE_MAX then
        return false
    end
    db[spec.key] = math.floor(value + 0.5)
    B.changed()
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, spec.var)
    end
    return true
end

function B.setShrink(value)
    local db = B.db()
    value = B.numberOrNil(value)
    if db == B.EMPTY or not value or value < B.SHRINK_MIN or value > B.SHRINK_MAX then
        return false
    end
    db[B.SHRINK_KEY] = math.floor(value + 0.5)
    B.changed()
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, B.SHRINK_VAR)
    end
    return true
end

function B.zoomCommand(value)
    if value == nil then
        B.say(string.format(L.LABELS_ZOOM_STATE, B.shrinkValue()))
        return
    end
    local number = type(value) == "string" and not B.isSecret(value) and tonumber((string.gsub(value, "%%", "")))
    if not B.setShrink(number) then
        B.say(L.LABELS_ZOOM_INVALID)
        return
    end
    B.say(string.format(L.LABELS_ZOOM_STATE, B.shrinkValue()))
end

function B.sizeCommand(name, value)
    if name == nil then
        B.say(B.sizeText())
        return
    end
    name = type(name) == "string" and not B.isSecret(name) and string.lower(name) or ""
    name = B.ALIASES[name] or name
    if not B.SCALES[name] then
        B.say(L.LABELS_SIZE_INVALID)
        return
    end
    if value == nil then
        B.say(B.sizeText())
        return
    end
    local number = type(value) == "string" and not B.isSecret(value) and tonumber((string.gsub(value, "%%", "")))
    if not B.setScale(name, number) then
        B.say(L.LABELS_SIZE_INVALID)
        return
    end
    B.say(string.format(L.LABELS_SIZE_SET, L[B.SCALES[name].text], B.scaleValue(name)))
end

function B.valueText(value)
    if value == nil then
        return "-"
    end
    if B.isSecret(value) then
        return L.STATE_SECRET
    end
    return tostring(value)
end

function B.debug()
    local terrain = B.terrain()
    if terrain and type(terrain.rebuild) == "function" then
        local ok, err = pcall(terrain.rebuild)
        if not ok then
            B.remember(err)
        end
    end
    local info = B.info
    B.say(B.stateText())
    B.say(string.format(L.LABELS_DBG_DATA, B.valueText(ns.mapZoneLabelsBuild or (ns.mapZoneLabels and "?")),
        B.valueText(ns.mapOutlinesBuild or (ns.mapOutlines and "?"))))
    B.say(string.format(L.LABELS_DBG_COUNT, tostring(info.zone), tostring(info.city), tostring(info.sub),
        tostring(info.dropped), tostring(info.level), tostring(info.lines)))
    local scaleText = info.scale and string.format("%.2f", info.scale) or "-"
    local mapScaleText = info.mapScale and string.format("%.2f", info.mapScale) or "-"
    local counterText = B.counterScale and string.format("%.3f", B.counterScale) or "-"
    local level = B.ownLevel()
    B.say(string.format(L.LABELS_DBG_SCALE, scaleText, mapScaleText, counterText, level and tostring(level) or "-"))
    local sizes = B.sizes
    B.say(string.format(L.LABELS_DBG_SIZE, sizes.zone, sizes.level, sizes.city, sizes.sub, B.scaleValue("zones"),
        B.scaleValue("subs"), tostring(info.shifted or 0)))
    B.say(string.format(L.LABELS_DBG_ZOOM, string.format("%.2f", B.zoom or 0), B.shrinkValue()))
    B.say(string.format(L.LABELS_DBG_ERROR, B.lastError or "-"))
end

function B.command(args)
    if type(args) ~= "table" then
        args = {}
    end
    local name, value = args[1], args[2]
    if name == nil then
        B.say(B.stateText())
        return
    end
    if type(name) ~= "string" or B.isSecret(name) then
        B.say(L.LABELS_CMD_INVALID)
        return
    end
    name = string.lower(name)
    if name == "debug" then
        B.debug()
        return
    end
    if B.SIZE_WORDS[name] then
        B.sizeCommand(args[2], args[3])
        return
    end
    if B.ZOOM_WORDS[name] then
        B.zoomCommand(args[2])
        return
    end
    name = B.ALIASES[name] or name
    if not B.OPTIONS[name] then
        B.say(L.LABELS_CMD_INVALID)
        return
    end
    if value == nil then
        B.say(string.format(L.LABELS_SET, B.optionName(name), B.onOff(B.option(name))))
        return
    end
    value = type(value) == "string" and not B.isSecret(value) and string.lower(value) or ""
    local enable
    if B.ON[value] then
        enable = true
    elseif B.OFF[value] then
        enable = false
    else
        B.say(L.LABELS_CMD_INVALID)
        return
    end
    B.set(name, enable)
    B.say(string.format(L.LABELS_SET, B.optionName(name), B.onOff(B.option(name))))
end
