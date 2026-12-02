local ADDON, ns = ...
local L = ns.L

local Z = {}
ns.zoneInfo = Z

Z.INTERVAL = 0.1
Z.SCALE = 0.695
Z.FRAME_Y = -10
Z.LINE_Y = -62
Z.LINE_GAP = 5
Z.FONT_SIZE = 24
Z.FONT_FLAGS = "OUTLINE"
Z.WIDTH = 600
Z.HEIGHT = 80
Z.GREEN_SPAN = 4
Z.COLORS = {
    red = { 1, 0.25, 0.25 },
    yellow = { 1, 0.95, 0.3 },
    green = { 0.3, 1, 0.3 },
    gray = { 0.62, 0.62, 0.62 },
    unknown = { 0.8, 0.8, 0.8 },
    gold = { 1, 0.82, 0 },
    fishing = { 0.65, 0.88, 1 },
    recommended = { 0.9, 0.9, 0.9 },
}
Z.LINE_KEYS = { "levelLine", "recLine", "fishLine" }
Z.EMPTY = {}
Z.elapsed = 0
Z.current = nil
Z.shownKey = nil
Z.lastError = nil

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

function Z.remember(err)
    Z.lastError = tostring(err)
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

function Z.enabled()
    return Z.db().zoneInfo ~= false
end

function Z.zones()
    local zones = ns.mapZones
    if type(zones) ~= "table" then
        return Z.EMPTY
    end
    return zones
end

function Z.count()
    local count = 0
    for _ in pairs(Z.zones()) do
        count = count + 1
    end
    return count
end

function Z.entry(mapID)
    mapID = Z.numberOrNil(mapID)
    if not mapID then
        return nil
    end
    local entry = Z.zones()[mapID]
    if type(entry) ~= "table" then
        return nil
    end
    return entry
end

function Z.map()
    if type(WorldMapFrame) ~= "table" then
        return nil
    end
    return WorldMapFrame
end

function Z.container()
    local map = Z.map()
    if not map then
        return nil
    end
    local container = Z.call(map, "GetCanvasContainer")
    if type(container) ~= "table" then
        container = map.ScrollContainer
    end
    if type(container) ~= "table" or type(container.GetWidth) ~= "function" then
        return nil
    end
    return container
end

function Z.mapShown()
    local map = Z.map()
    if not map then
        return false
    end
    local shown = Z.call(map, "IsShown")
    return not Z.isSecret(shown) and shown == true
end

function Z.cursor()
    local map = Z.map()
    if not map then
        return nil
    end
    if type(map.IsCanvasMouseFocus) == "function" then
        local ok, focus = pcall(map.IsCanvasMouseFocus, map)
        if ok and not Z.isSecret(focus) and focus == false then
            return nil
        end
    end
    local container = map.ScrollContainer
    if type(container) ~= "table" or type(container.GetNormalizedCursorPosition) ~= "function" then
        container = map
        if type(container.GetNormalizedCursorPosition) ~= "function" then
            return nil
        end
    end
    local ok, nx, ny = pcall(container.GetNormalizedCursorPosition, container)
    nx, ny = ok and Z.numberOrNil(nx), ok and Z.numberOrNil(ny)
    if not nx or not ny or nx < 0 or nx > 1 or ny < 0 or ny > 1 then
        return nil
    end
    return nx, ny
end

function Z.zoneUnderCursor(mapID)
    if Z.isSecret(mapID) or type(mapID) ~= "number" then
        return nil
    end
    local nx, ny = Z.cursor()
    if not nx then
        return nil
    end
    if type(C_Map) ~= "table" or type(C_Map.GetMapInfoAtPosition) ~= "function" then
        return mapID
    end
    local info = Z.pcallValue(C_Map.GetMapInfoAtPosition, mapID, nx, ny)
    if type(info) ~= "table" or Z.isSecretTable(info) then
        return mapID
    end
    local hovered = Z.numberOrNil(info.mapID)
    if hovered and hovered ~= mapID and Z.linkRejected(mapID, hovered, nx, ny) then
        return mapID
    end
    return hovered or mapID
end

function Z.linkRejected(parentMap, childMap, nx, ny)
    local switch = ns.mapSwitch
    if type(switch) ~= "table" or type(switch.linkFits) ~= "function" then
        return false
    end
    local ok, fits = pcall(switch.linkFits, parentMap, childMap, nx, ny)
    return ok and fits == false
end

function Z.target()
    if not Z.enabled() or not Z.mapShown() then
        return nil
    end
    local mapID = Z.numberOrNil(Z.call(Z.map(), "GetMapID"))
    if not mapID then
        return nil
    end
    local hovered = Z.zoneUnderCursor(mapID)
    if not hovered then
        return nil
    end
    if hovered ~= mapID then
        local entry = Z.entry(hovered)
        if entry then
            return hovered, entry
        end
    end
    local entry = Z.entry(mapID)
    if entry then
        return mapID, entry
    end
    return nil
end

function Z.playerLevel()
    if type(UnitLevel) ~= "function" then
        return nil
    end
    local level = Z.numberOrNil(Z.pcallValue(UnitLevel, "player"))
    if not level or level < 1 then
        return nil
    end
    return level
end

function Z.levelColor(lmin, lmax, level)
    if level == nil then
        level = Z.playerLevel()
    end
    level = Z.numberOrNil(level)
    if not level then
        return "gold"
    end
    if level < lmin then
        return "red"
    end
    if level <= lmax then
        return "yellow"
    end
    if level <= lmax + Z.GREEN_SPAN then
        return "green"
    end
    return "gray"
end

function Z.range(low, high, rangeKey, oneKey, fromKey)
    low, high = Z.numberOrNil(low), Z.numberOrNil(high)
    if not low and not high then
        return nil
    end
    if fromKey and low and not high then
        return string.format(L[fromKey], low), low, nil
    end
    low = low or high
    high = high or low
    if low > high then
        low, high = high, low
    end
    if low == high then
        return string.format(L[oneKey], low), low, high
    end
    return string.format(L[rangeKey], low, high), low, high
end

function Z.recommended(entry)
    if type(entry) ~= "table" then
        return nil
    end
    local rec = Z.numberOrNil(entry.rec)
    if not rec then
        local lmin = Z.numberOrNil(entry.lmin)
        if not lmin or lmin <= 1 then
            return nil
        end
        rec = lmin
    end
    return string.format(L.ZONE_RECOMMENDED, rec)
end

function Z.lines(entry)
    if type(entry) ~= "table" then
        return nil, nil, nil, nil
    end
    local levelText, lmin, lmax = Z.range(entry.lmin, entry.lmax, "ZONE_LEVEL_RANGE", "ZONE_LEVEL_ONE")
    local fishText = Z.range(entry.fmin, entry.fmax, "ZONE_FISHING_RANGE", "ZONE_FISHING_ONE", "ZONE_FISHING_FROM")
    local color
    if levelText then
        color = Z.levelColor(lmin, lmax)
    elseif entry.unknown == true then
        levelText = L.ZONE_LEVEL_UNKNOWN
        color = "unknown"
    end
    local recText
    if levelText then
        recText = Z.recommended(entry)
    end
    return levelText, fishText, color, recText
end

function Z.ensureFrame()
    if Z.frame then
        return Z.frame
    end
    local container = Z.container()
    if not container or type(CreateFrame) ~= "function" then
        return nil
    end
    local frame = Z.pcallValue(CreateFrame, "Frame", nil, container)
    if type(frame) ~= "table" then
        return nil
    end
    pcall(frame.SetSize, frame, Z.WIDTH, Z.HEIGHT)
    pcall(frame.SetScale, frame, Z.SCALE)
    pcall(frame.SetPoint, frame, "TOP", container, "TOP", 0, Z.FRAME_Y)
    pcall(frame.SetFrameStrata, frame, "HIGH")
    pcall(frame.EnableMouse, frame, false)
    for _, key in ipairs(Z.LINE_KEYS) do
        local line = Z.pcallValue(frame.CreateFontString, frame, nil, "OVERLAY", "GameFontNormalHuge")
        if type(line) ~= "table" then
            return nil
        end
        Z.applyFont(line)
        if type(line.SetShadowOffset) == "function" then
            pcall(line.SetShadowOffset, line, 1, -1)
        end
        if type(line.SetShadowColor) == "function" then
            pcall(line.SetShadowColor, line, 0, 0, 0, 1)
        end
        pcall(line.SetJustifyH, line, "CENTER")
        frame[key] = line
    end
    pcall(frame.Hide, frame)
    Z.frame = frame
    return frame
end

function Z.applyFont(line)
    if type(line.GetFont) ~= "function" or type(line.SetFont) ~= "function" then
        return false
    end
    local ok, file = pcall(line.GetFont, line)
    if not ok or Z.isSecret(file) or type(file) ~= "string" or file == "" then
        return false
    end
    local set, result = pcall(line.SetFont, line, file, Z.FONT_SIZE, Z.FONT_FLAGS)
    return set and result ~= false
end

function Z.setLine(frame, line, text, rgb, anchor)
    pcall(line.ClearAllPoints, line)
    if not text then
        pcall(line.SetText, line, "")
        pcall(line.Hide, line)
        return anchor
    end
    if anchor then
        pcall(line.SetPoint, line, "TOP", anchor, "BOTTOM", 0, -Z.LINE_GAP)
    else
        pcall(line.SetPoint, line, "TOP", frame, "TOP", 0, Z.LINE_Y)
    end
    pcall(line.SetText, line, text)
    pcall(line.SetTextColor, line, rgb[1], rgb[2], rgb[3])
    pcall(line.Show, line)
    return line
end

function Z.hide()
    Z.current = nil
    Z.shownKey = nil
    if Z.frame then
        pcall(Z.frame.Hide, Z.frame)
    end
end

function Z.show(mapID, entry)
    local levelText, fishText, color, recText = Z.lines(entry)
    if not levelText and not fishText then
        Z.hide()
        return false
    end
    local frame = Z.ensureFrame()
    if not frame then
        return false
    end
    local key = tostring(mapID) .. ":" .. tostring(color)
    if key ~= Z.shownKey then
        local anchor = Z.setLine(frame, frame.levelLine, levelText, Z.COLORS[color] or Z.COLORS.gold, nil)
        anchor = Z.setLine(frame, frame.recLine, recText, Z.COLORS.recommended, anchor)
        Z.setLine(frame, frame.fishLine, fishText, Z.COLORS.fishing, anchor)
        Z.shownKey = key
    end
    Z.current = mapID
    pcall(frame.Show, frame)
    return true
end

function Z.suppressed()
    return type(ns.overlaysSuppressed) == "function" and ns.overlaysSuppressed() == true
end

function Z.overlaysChanged(suppressed)
    if suppressed then
        Z.hide()
        return
    end
    Z.elapsed = Z.INTERVAL
end

function Z.update()
    if Z.suppressed() then
        Z.hide()
        return nil
    end
    local mapID, entry = Z.target()
    if not mapID then
        Z.hide()
        return nil
    end
    if not Z.show(mapID, entry) then
        return nil
    end
    return mapID
end

function Z.onUpdate(_, elapsed)
    elapsed = Z.numberOrNil(elapsed) or 0
    if (type(ns.mapQuiet) == "function" and ns.mapQuiet("info")) or Z.suppressed() then
        if Z.current or Z.shownKey then
            pcall(Z.hide)
        end
        return
    end
    Z.elapsed = Z.elapsed + elapsed
    if Z.elapsed < Z.INTERVAL then
        return
    end
    Z.elapsed = 0
    local ok, err = pcall(Z.update)
    if not ok then
        Z.remember(err)
        pcall(Z.hide)
    end
end

function Z.register()
    if Z.driver then
        return true
    end
    local map = Z.map()
    if not map or type(CreateFrame) ~= "function" then
        return false
    end
    local driver = Z.pcallValue(CreateFrame, "Frame", nil, map)
    if type(driver) ~= "table" or type(driver.SetScript) ~= "function" then
        return false
    end
    pcall(driver.SetScript, driver, "OnUpdate", Z.onUpdate)
    if type(ns.onMapHide) == "function" then
        ns.onMapHide(function()
            pcall(Z.hide)
        end)
    end
    if type(ns.onOverlaysChanged) == "function" then
        ns.onOverlaysChanged(Z.overlaysChanged)
    end
    Z.driver = driver
    return true
end

function Z.setEnabled(value)
    local db = Z.db()
    if db == Z.EMPTY then
        return false
    end
    db.zoneInfo = value and true or false
    if not db.zoneInfo then
        Z.hide()
    else
        pcall(Z.update)
    end
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, "BMAPS_ZONEINFO")
    end
    return true
end

function Z.say(text)
    if type(ns.say) == "function" then
        pcall(ns.say, text)
    elseif type(print) == "function" then
        print("|cff4fc3f7BetterMaps|r: " .. tostring(text))
    end
end

function Z.command(args)
    local word = type(args) == "table" and args[1] or nil
    if Z.isSecret(word) or type(word) ~= "string" then
        word = ""
    end
    word = string.lower(word)
    if word == "on" or word == "an" then
        Z.setEnabled(true)
        Z.say(L.ZONEINFO_SET_ON)
        return
    end
    if word == "off" or word == "aus" then
        Z.setEnabled(false)
        Z.say(L.ZONEINFO_SET_OFF)
        return
    end
    local state = Z.enabled() and L.ZONEINFO_STATE_ON or L.ZONEINFO_STATE_OFF
    Z.say(string.format(L.ZONEINFO_STATUS, state, Z.count()))
end

pcall(Z.register)

if type(ns.onLanguageChanged) == "function" then
    pcall(ns.onLanguageChanged, function()
        Z.shownKey = nil
    end)
end

pcall(function()
    local events = CreateFrame("Frame")
    events:SetScript("OnEvent", function()
        local ok, err = pcall(Z.register)
        if not ok then
            Z.remember(err)
        end
    end)
    for _, name in ipairs({ "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD" }) do
        pcall(events.RegisterEvent, events, name)
    end
    Z.eventFrame = events
end)
