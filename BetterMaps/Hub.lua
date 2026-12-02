local ADDON, ns = ...
local L = ns.L

local H = {}
ns.hub = H

H.NAME = "BetterMapsHubFrame"
H.WIDTH = 1200
H.HEIGHT = 760
H.MIN_WIDTH = 900
H.MIN_HEIGHT = 600
H.SCREEN_SHARE = 0.9
H.RELAYOUT_DELAY = 0.1
H.REFRESH_DELAY = 0.5
H.SIDEBAR = 190
H.ENTRY_HEIGHT = 40
H.ENTRY_GAP = 2
H.ENTRY_ICON = 24
H.FOOTER = 64
H.GAP = 8
H.GRIP = 16
H.PAD = 14
H.SCROLLBAR = 10
H.STACK_GAP = 8
H.SCROLL_STEP = 60
H.SCROLL_OWNER = "BetterMaps"
H.SCROLL_LIB = "BetterScroll-1.0"
H.SCROLL_PAGE = 4
H.SCROLL_GRIP_X = 2
H.TOGGLE_HEIGHT = 44
H.SECTION_HEIGHT = 36
H.SLIDER_HEIGHT = 56
H.CHOICE_HEIGHT = 58
H.ICON_CHOICE_HEIGHT = 70
H.ICON_BUTTON = 36
H.CHOICE_WIDTH = 124
H.CHOICE_GAP = 6
H.STEP_BUTTON = 30
H.STEP_VALUE = 220
H.PREVIEW_BUTTON = 120
H.BUTTON_HEIGHT = 34
H.BIG_BUTTON = 40
H.STEPPER = 22
H.HEAD_HEIGHT = 58
H.LEGEND_ROW = 26
H.FIT_MIN = 10
H.FIT_PAD = 24
H.FIT_INSET = 12
H.FIT_FONT_GAP = 6
H.SWITCH_DESC_GAP = 7
H.ELLIPSIS = "\226\128\166"
H.BUTTON_FONTS = {
    { normal = "GameFontNormal", highlight = "GameFontHighlight", disabled = "GameFontDisable" },
    { normal = "GameFontNormalSmall", highlight = "GameFontHighlightSmall", disabled = "GameFontDisableSmall" },
}

H.LAYOUTS = {
    game = { margin = 10, top = 28 },
    classic = { margin = 16, top = 36 },
    flat = { margin = 16, top = 36 },
}

H.PAGE_ORDER = { "start", "map", "symbols", "waypoints", "points", "passages", "instances", "settings" }
H.PAGE_ICONS = {
    start = { "Interface\\Icons\\INV_Misc_Book_09" },
    map = { "Interface\\Icons\\INV_Misc_Map_01" },
    symbols = { "Interface\\Icons\\INV_Misc_Spyglass_03", "Interface\\Icons\\INV_Misc_Map_01" },
    waypoints = { "Interface\\Icons\\Ability_Hunter_Pathfinding", "Interface\\Icons\\INV_Misc_Map02" },
    points = { "Interface\\Icons\\INV_Misc_Map02", "Interface\\Icons\\INV_Misc_Map_01" },
    passages = { "Interface\\Icons\\Ability_Rogue_Sprint", "Interface\\Icons\\INV_Misc_Map_01" },
    instances = { "Interface\\Icons\\INV_Misc_Key_14", "Interface\\Icons\\INV_Misc_Map_01" },
    settings = { "Interface\\Icons\\INV_Misc_Wrench_01" },
}
H.PAGE_TITLES = {
    start = "HUB_PAGE_START",
    map = "HUB_PAGE_MAP",
    symbols = "HUB_PAGE_SYMBOLS",
    waypoints = "HUB_PAGE_WAYPOINTS",
    points = "HUB_PAGE_POI",
    passages = "HUB_PAGE_PASSAGES",
    instances = "HUB_PAGE_INSTANCES",
    settings = "HUB_PAGE_SETTINGS",
}
H.PAGE_WORDS = {
    start = "start", home = "start",
    map = "map", karte = "map", flight = "map", flug = "map",
    symbols = "symbols", symbole = "symbols", symbol = "symbols", icons = "symbols",
    waypoints = "waypoints", waypoint = "waypoints", way = "waypoints", wegpunkte = "waypoints",
    wegpunkt = "waypoints",
    points = "points", poi = "points", kartenpunkte = "points",
    passages = "passages", uebergaenge = "passages", ["übergänge"] = "passages",
    instances = "instances", instance = "instances", dungeon = "instances", instanzen = "instances",
    instanz = "instances",
    settings = "settings", einstellungen = "settings", options = "settings",
}
H.FALLBACK_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"
H.GRIP_UP = "Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up"
H.GRIP_DOWN = "Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down"
H.GRIP_HIGHLIGHT = "Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight"
H.THUMB_TEXTURE = "Interface\\Buttons\\UI-SliderBar-Button-Horizontal"
H.HEADER_TEXTURE = { "Interface\\DialogFrame\\UI-DialogBox-Header" }
H.SLIDER_TEMPLATES = { "MinimalSliderTemplate", "UISliderTemplate" }

H.HOME_BY_PAGE = { flight = "map", map = "map", waypoints = "waypoints", points = "points",
    passages = "passages", instances = "instances" }
H.HOME_BY_VAR = { BMAPS_ROUTE = "waypoints", BMAPS_ROUTEMINIMAP = "waypoints", BMAPS_ROUTESIZE = "waypoints" }
H.WAY_VARS = { "BMAPS_ARROW", "BMAPS_ARROWALWAYS", "BMAPS_ARROWSCALE", "BMAPS_WAYMAP", "BMAPS_WAYMINIMAP", "BMAPS_WAYAUTOCLEAR",
    "BMAPS_WAYSHARE", "BMAPS_WAYADOPT", "BMAPS_WAYFLOAT", "BMAPS_WAYSOUND", "BMAPS_WAYPINGLOOK",
    "BMAPS_WAYNATIVE" }
H.ROUTE_VARS = { "BMAPS_ROUTE", "BMAPS_ROUTEMINIMAP", "BMAPS_ROUTESIZE" }
H.POI_VARS = { "BMAPS_POITRANSPORTS", "BMAPS_POIDUNGEONS", "BMAPS_POIGRAVEYARDS", "BMAPS_POISIZE",
    "BMAPS_GRAVESIZE" }
H.PASSAGE_VARS = { "BMAPS_PASSAGES", "BMAPS_PASSAGESIZE" }
H.INSTANCE_VARS = { "BMAPS_DUNGEONMAP", "BMAPS_DUNGEONJOURNAL", "BMAPS_DUNGEONBOSSSIZE", "BMAPS_DUNGEONBOSSES", "BMAPS_DUNGEONROOM", "BMAPS_INSTAUTOOPEN", "BMAPS_INSTAUTOCLOSE", "BMAPS_BOSSLEARN", "BMAPS_BOSSSHARE",
    "BMAPS_QUESTLEARN", "BMAPS_QUESTSHARE", "BMAPS_POIQUESTS", "BMAPS_QUESTMARKERS", "BMAPS_INSTHIDEOVERLAYS",
    "BMAPS_BOSSSIZE" }
H.SYMBOL_WORLD_VARS = { "BMAPS_FLIGHT", "BMAPS_FLIGHTALL", "BMAPS_POIDUNGEONS", "BMAPS_POITRANSPORTS",
    "BMAPS_POIGRAVEYARDS", "BMAPS_POIQUESTS", "BMAPS_PASSAGES", "BMAPS_WAYMAP", "BMAPS_ROUTE",
    "BMAPS_LABELZONES", "BMAPS_LABELLEVELS", "BMAPS_LABELSUBS", "BMAPS_OUTLINES", "BMAPS_CAVELABELS",
    "BMAPS_EXPLOREMODE" }
H.SYMBOL_MINIMAP_VARS = { "BMAPS_WAYMINIMAP", "BMAPS_ROUTEMINIMAP" }
H.SYMBOL_DUNGEON_VARS = { "BMAPS_DUNGEONBOSSES", "BMAPS_DUNGEONROOM" }
H.SYMBOL_GROUPS = { { title = "HUB_SECTION_SYM_WORLD", vars = H.SYMBOL_WORLD_VARS },
    { title = "HUB_SECTION_SYM_MINIMAP", vars = H.SYMBOL_MINIMAP_VARS },
    { title = "HUB_SECTION_SYM_DUNGEON", vars = H.SYMBOL_DUNGEON_VARS } }
H.SYMBOL_MESSAGES = { on = "CMD_SYMBOLS_ON", off = "CMD_SYMBOLS_OFF", default = "CMD_SYMBOLS_DEFAULT" }
H.CAVE_VARS = { "BMAPS_CAVES", "BMAPS_CAVEZOOM", "BMAPS_CAVEFLOORS", "BMAPS_CAVELABELS" }
H.TERRAIN_VARS = { "BMAPS_TERRAIN", "BMAPS_TERRAINBACKDROP", "BMAPS_TERRAINALPHA", "BMAPS_TERRAINPRELOAD",
    "BMAPS_TERRAINCACHE", "BMAPS_LABELZONES",
    "BMAPS_LABELSUBS", "BMAPS_LABELLEVELS", "BMAPS_OUTLINES", "BMAPS_LABELZONESIZE", "BMAPS_LABELSUBSIZE",
    "BMAPS_LABELZOOMSHRINK", "BMAPS_EXPLOREMODE", "BMAPS_EXPLORESHADE" }
H.MAPWINDOW_VARS = { "BMAPS_MAPRESIZE", "BMAPS_MAPSCALE", "BMAPS_BLACKOUT", "BMAPS_LOCATE",
    "BMAPS_LOCATEFOLLOW", "BMAPS_PLAYERARROWSIZE", "BMAPS_PLAYERARROWCOLOR" }
H.MAPZOOM_VARS = { "BMAPS_MAPZOOM", "BMAPS_WHEELZOOM", "BMAPS_WHEELSTEP", "BMAPS_WHEELSMOOTH" }
H.MAP_OWN_VARS = { BMAPS_MAPZOOM = true, BMAPS_WHEELZOOM = true, BMAPS_WHEELSTEP = true, BMAPS_WHEELSMOOTH = true, BMAPS_AUTOSWITCH = true, BMAPS_TERRAIN = true, BMAPS_CAVES = true,
    BMAPS_TERRAINBACKDROP = true, BMAPS_TERRAINALPHA = true, BMAPS_LABELZONES = true, BMAPS_LABELSUBS = true,
    BMAPS_LABELLEVELS = true, BMAPS_OUTLINES = true, BMAPS_LABELZONESIZE = true, BMAPS_LABELSUBSIZE = true,
    BMAPS_LABELZOOMSHRINK = true, BMAPS_MAPRESIZE = true, BMAPS_MAPSCALE = true, BMAPS_BLACKOUT = true,
    BMAPS_LOCATE = true, BMAPS_LOCATEFOLLOW = true, BMAPS_CAVEZOOM = true, BMAPS_CAVEFLOORS = true, BMAPS_CAVELABELS = true,
    BMAPS_PLAYERARROWSIZE = true, BMAPS_PLAYERARROWCOLOR = true, BMAPS_TERRAINPRELOAD = true,
    BMAPS_TERRAINCACHE = true, BMAPS_EXPLOREMODE = true, BMAPS_EXPLORESHADE = true, BMAPS_ROUTE = true,
    BMAPS_ROUTEMINIMAP = true, BMAPS_ROUTESIZE = true }
H.SETTINGS_GROUPS = {
    { page = "main", title = "OPT_SECTION_MINIMAP" },
    { page = "updates", title = "OPT_SECTION_UPDATES" },
}
H.COMMAND_KEYS = {
    "HELP_OPEN", "HELP_OPTIONS", "HELP_LANG", "HELP_MINIMAP", "HELP_BROKER", "HELP_FLIGHT", "HELP_FLIGHTS",
    "HELP_FLIGHTTIME", "HELP_ZOOM", "HELP_SWITCH", "HELP_SCALE", "HELP_BLACKOUT", "HELP_LOCATE", "HELP_LOCATE_FOLLOW", "HELP_PLAYERARROW", "HELP_TERRAIN", "HELP_PRELOAD", "HELP_EXPLORE", "HELP_LABELS", "HELP_LABELS_SIZE", "HELP_LABELS_ZOOM", "HELP_CAVES", "HELP_WAY", "HELP_WAY_CLEAR",
    "HELP_WAY_SHARE", "HELP_WAY_GAME", "HELP_POI", "HELP_DUNGEON", "HELP_PASSAGES", "HELP_SEARCH", "HELP_MAPDEBUG", "HELP_ERRORS",
}

H.COLOR_WINDOW = { 0.09, 0.11, 0.14, 0.97 }
H.COLOR_BAR = { 0.13, 0.17, 0.22, 1 }
H.COLOR_PANEL = { 0.05, 0.05, 0.06, 0.8 }
H.COLOR_FIELD = { 0.16, 0.19, 0.24, 1 }
H.COLOR_BUTTON = { 0.35, 0.08, 0.06, 1 }
H.COLOR_ACTIVE = { 0.35, 0.28, 0.05, 0.55 }
H.COLOR_HOVER = { 1, 1, 1, 0.07 }
H.COLOR_GOLD = { 1, 0.82, 0 }
H.COLOR_GOOD = { 0.3, 1, 0.3 }
H.COLOR_DIM = { 0.6, 0.6, 0.6 }
H.COLOR_TEXT = { 0.9, 0.9, 0.9 }
H.COLOR_TRACK = { 0, 0, 0, 0.5 }
H.COLOR_THUMB = { 1, 0.82, 0, 0.9 }

H.DIALOG_BACKDROP = {
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 32,
    insets = { left = 11, right = 12, top = 12, bottom = 11 },
}
H.INSET_BACKDROP = {
    bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true, tileSize = 16, edgeSize = 14,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
}
H.STYLE_WINDOW = { backdrop = H.DIALOG_BACKDROP, background = { 1, 1, 1, 1 },
    border = { 1, 1, 1, 1 }, flat = H.COLOR_WINDOW }
H.STYLE_INSET = { backdrop = H.INSET_BACKDROP, background = { 0, 0, 0, 0.55 },
    border = { 0.6, 0.6, 0.6, 1 }, flat = H.COLOR_PANEL }
H.GAME_TEMPLATES = { sidebar = "InsetFrameTemplate", tiles = "InsetFrameTemplate" }
H.STYLE_NAMES = { game = true, classic = true, flat = true }

H.FONT_TITLE = { "GameFontNormal", "GameFontHighlight" }
H.FONT_ENTRY = { "GameFontNormal", "GameFontHighlight" }
H.FONT_SECTION = { "GameFontNormalLarge", "GameFontNormal" }
H.FONT_HUGE = { "GameFontNormalHuge", "GameFontNormalLarge", "GameFontNormal" }
H.FONT_LABEL = { "GameFontHighlight", "GameFontNormal" }
H.FONT_DESC = { "GameFontDisableSmall", "GameFontHighlightSmall", "GameFontNormal" }
H.FONT_SMALL = { "GameFontHighlightSmall", "GameFontNormalSmall", "GameFontNormal" }
H.FONT_VALUE = { "GameFontNormal", "GameFontHighlight" }
H.FONT_INPUT = { "ChatFontNormal", "GameFontNormal" }

H.EMPTY = {}
H.pages = {}
H.containers = {}
H.stacks = {}
H.builtPages = {}
H.widgets = {}
H.placements = {}
H.fileCache = {}
H.window = nil
H.broken = false
H.current = nil
H.failures = 0
H.lastError = nil
H.relayoutPending = false
H.refreshPending = false
H.refreshing = false
H.updating = false
H.buildingPage = nil
H.scrollLibrary = nil
H.scrollHandles = {}
H.keyFrames = {}
H.keyEvents = nil
H.tooltipOwner = nil
H.fitList = {}

function H.isSecret(value)
    if type(ns.isSecret) == "function" then
        return ns.isSecret(value)
    end
    return false
end

function H.pcallValue(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, value = pcall(fn, ...)
    if ok then
        return value
    end
    return nil
end

function H.numberOrNil(value)
    if H.isSecret(value) or type(value) ~= "number" then
        return nil
    end
    if value ~= value or value == math.huge or value == -math.huge then
        return nil
    end
    return value
end

function H.stringOrNil(value)
    if H.isSecret(value) or type(value) ~= "string" or value == "" then
        return nil
    end
    return value
end

function H.bool(fn, ...)
    local value = H.pcallValue(fn, ...)
    if H.isSecret(value) then
        return false
    end
    return value and true or false
end

function H.fail(err)
    H.failures = H.failures + 1
    H.lastError = err
    if type(ns.errorLog) == "table" then
        ns.errorLog.module("Hub", err)
    end
end

function H.safe(fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            H.fail(err)
        end
    end
end

function H.call(fn, ...)
    if type(fn) ~= "function" then
        return false
    end
    local ok, err = pcall(fn, ...)
    if not ok then
        H.fail(err)
    end
    return ok
end

function H.try(object, method, ...)
    if type(object) == "table" and type(object[method]) == "function" then
        return pcall(object[method], object, ...)
    end
    return false
end

function H.after(delay, fn)
    if not (C_Timer and type(C_Timer.After) == "function") then
        return false
    end
    return pcall(C_Timer.After, math.max(0, delay or 0), H.safe(fn)) == true
end

function H.scrollLib()
    if H.scrollLibrary ~= nil then
        return H.scrollLibrary or nil
    end
    local found
    if type(LibStub) == "table" and type(LibStub.GetLibrary) == "function" then
        local ok, lib = pcall(LibStub.GetLibrary, LibStub, H.SCROLL_LIB, true)
        if ok and type(lib) == "table" and type(lib.Attach) == "function" then
            found = lib
        end
    end
    H.scrollLibrary = found or false
    if found and type(found.SetErrorSink) == "function" then
        pcall(found.SetErrorSink, found, function(err)
            if type(ns.errorLog) == "table" and type(ns.errorLog.module) == "function" then
                pcall(ns.errorLog.module, "BetterScroll", err)
            end
        end, H.SCROLL_OWNER)
    end
    return found
end

function H.scrollAttach(frame, scroll, step, priority, extra)
    local guarded = H.safe(scroll)
    local lib = H.scrollLib()
    if lib then
        local ok, handle = pcall(lib.Attach, lib, frame, { scroll = guarded, step = step, owner = H.SCROLL_OWNER,
            priority = priority or 0, page = H.SCROLL_PAGE, isShown = extra and extra.isShown or nil,
            drag = not (extra and extra.drag == false) })
        if ok and type(handle) == "table" then
            H.scrollHandles[#H.scrollHandles + 1] = { handle = handle, page = H.buildingPage }
            return handle
        end
    end
    H.try(frame, "EnableMouseWheel", true)
    frame:SetScript("OnMouseWheel", function(_, delta)
        guarded(delta)
    end)
    return { fallback = true, scroll = guarded }
end

function H.scrollRow(handle, row)
    if type(handle) ~= "table" or type(row) ~= "table" then
        return false
    end
    if handle.fallback then
        H.try(row, "EnableMouseWheel", true)
        row:SetScript("OnMouseWheel", function(_, delta)
            handle.scroll(delta)
        end)
        return true
    end
    local lib = H.scrollLib()
    if not lib then
        return false
    end
    local ok, added = pcall(lib.AddRow, lib, handle, row)
    return ok and added == true
end

function H.scrollGrip(handle, spec)
    local lib = H.scrollLib()
    if not lib or type(handle) ~= "table" or handle.fallback then
        return nil
    end
    spec.x = spec.x or H.SCROLL_GRIP_X
    local ok, grip = pcall(lib.Grip, lib, handle, spec)
    return ok and grip or nil
end

function H.scrollRefresh(handle)
    local lib = H.scrollLib()
    if lib and type(handle) == "table" and not handle.fallback and type(lib.Refresh) == "function" then
        pcall(lib.Refresh, lib, handle)
    end
end

function H.scrollDetach()
    local lib = H.scrollLib()
    local kept = {}
    for index = 1, #H.scrollHandles do
        local entry = H.scrollHandles[index]
        if entry.page ~= nil then
            if lib then
                pcall(lib.Detach, lib, entry.handle)
            end
        else
            kept[#kept + 1] = entry
        end
    end
    H.scrollHandles = kept
end

function H.scrollKey(direction, pages)
    local lib = H.scrollLib()
    if not lib then
        return false
    end
    local ok, done = pcall(lib.Key, lib, H.SCROLL_OWNER, direction, pages)
    return ok and done == true
end

function H.releaseKeys()
    for frame in pairs(H.keyFrames) do
        H.try(frame, "SetPropagateKeyboardInput", true)
    end
end

function H.watchKeys()
    if H.keyEvents or type(CreateFrame) ~= "function" then
        return
    end
    local ok, events = pcall(CreateFrame, "Frame")
    if not ok or type(events) ~= "table" then
        return
    end
    H.keyEvents = events
    events:SetScript("OnEvent", H.safe(H.releaseKeys))
    H.try(events, "RegisterEvent", "PLAYER_REGEN_DISABLED")
    H.try(events, "RegisterEvent", "PLAYER_REGEN_ENABLED")
end

function H.pageKey(frame, key)
    if not H.bool(InCombatLockdown) then
        H.try(frame, "SetPropagateKeyboardInput", false)
        H.after(0, function()
            if not H.bool(InCombatLockdown) then
                H.try(frame, "SetPropagateKeyboardInput", true)
            end
        end)
    end
    H.scrollKey(key == "PAGEUP" and 1 or -1, true)
end

function H.pageKeys(frame)
    if type(frame) ~= "table" then
        return false
    end
    if not H.keyFrames[frame] then
        H.keyFrames[frame] = true
        H.hookOrSet(frame, "OnKeyDown", H.safe(function(self, key)
            if key == "PAGEUP" or key == "PAGEDOWN" then
                H.pageKey(self, key)
            end
        end))
        H.watchKeys()
    end
    if H.bool(InCombatLockdown) then
        return false
    end
    H.try(frame, "EnableKeyboard", true)
    H.try(frame, "SetPropagateKeyboardInput", true)
    return true
end

function H.say(text)
    if type(ns.say) == "function" then
        ns.say(text)
    elseif type(print) == "function" then
        print(text)
    end
end

function H.db()
    if type(ns.getDB) == "function" then
        local db = H.pcallValue(ns.getDB)
        if type(db) == "table" then
            return db
        end
    end
    return H.EMPTY
end

function H.setFont(fontString, names)
    for index = 1, #names do
        local object = _G[names[index]]
        if object ~= nil and pcall(fontString.SetFontObject, fontString, object) then
            return true
        end
    end
    return false
end

function H.fill(parent, layer, color)
    local texture = parent:CreateTexture(nil, layer)
    texture:SetAllPoints(parent)
    texture:SetColorTexture(color[1], color[2], color[3], color[4] or 1)
    return texture
end

function H.text(parent, fonts, layer)
    local fontString = parent:CreateFontString(nil, layer or "OVERLAY")
    H.setFont(fontString, fonts)
    return fontString
end

function H.oneLine(fontString, width, justify)
    fontString:SetWidth(math.max(20, width))
    fontString:SetJustifyH(justify or "LEFT")
    H.try(fontString, "SetWordWrap", false)
    H.try(fontString, "SetMaxLines", 1)
end

function H.wrapText(fontString, width)
    fontString:SetWidth(math.max(20, width))
    fontString:SetJustifyH("LEFT")
    H.try(fontString, "SetWordWrap", true)
end

function H.chars(text)
    local list = {}
    for char in string.gmatch(text, "[%z\1-\127\194-\244][\128-\191]*") do
        list[#list + 1] = char
    end
    return list
end

function H.textWidth(fontString)
    local width
    if type(fontString.GetUnboundedStringWidth) == "function" then
        width = H.numberOrNil(H.pcallValue(fontString.GetUnboundedStringWidth, fontString))
    end
    if not width or width <= 0 then
        width = H.numberOrNil(H.pcallValue(fontString.GetStringWidth, fontString))
    end
    return width
end

function H.fontOf(fontString)
    local ok, file, size, flags = pcall(fontString.GetFont, fontString)
    if not ok or H.isSecret(file) or type(file) ~= "string" or file == "" then
        return nil
    end
    size = H.numberOrNil(size)
    if not size or size <= 0 then
        return nil
    end
    if H.isSecret(flags) or type(flags) ~= "string" then
        flags = ""
    end
    return file, size, flags
end

function H.fullText(fontString)
    local current = H.pcallValue(fontString.GetText, fontString)
    if H.isSecret(current) or type(current) ~= "string" then
        return nil
    end
    if fontString.fitShown == nil or current ~= fontString.fitShown then
        fontString.fitFull = current
    end
    return fontString.fitFull
end

function H.setShown(fontString, text)
    if H.pcallValue(fontString.GetText, fontString) ~= text then
        pcall(fontString.SetText, fontString, text)
    end
    fontString.fitShown = text
end

function H.trackFit(fontString, owner)
    H.fitList[fontString] = true
    if type(owner) ~= "table" then
        return
    end
    local list = owner.fitTexts
    if type(list) ~= "table" then
        list = {}
        owner.fitTexts = list
    end
    for index = 1, #list do
        if list[index] == fontString then
            return
        end
    end
    list[#list + 1] = fontString
end

function H.cutText(fontString, full, maxWidth)
    local chars = H.chars(full)
    local low, high = 0, #chars - 1
    local best = H.ELLIPSIS
    while low <= high do
        local middle = math.floor((low + high) / 2)
        local head = string.gsub(table.concat(chars, "", 1, middle), "%s+$", "")
        local candidate = head .. H.ELLIPSIS
        pcall(fontString.SetText, fontString, candidate)
        local width = H.textWidth(fontString)
        if width and width <= maxWidth then
            best = candidate
            low = middle + 1
        else
            high = middle - 1
        end
    end
    pcall(fontString.SetText, fontString, best)
    fontString.fitShown = best
    return best
end

function H.showCutTip(owner)
    local lines = {}
    local list = type(owner.fitTexts) == "table" and owner.fitTexts or H.EMPTY
    for index = 1, #list do
        local fontString = list[index]
        if fontString.fitState == "cut" and type(fontString.fitFull) == "string" then
            lines[#lines + 1] = fontString.fitFull
        end
    end
    if #lines == 0 or type(GameTooltip) ~= "table" then
        return
    end
    if H.tooltipOwner == owner and H.bool(GameTooltip.IsShown, GameTooltip) then
        for index = 1, #lines do
            GameTooltip:AddLine(lines[index], 1, 1, 1, true)
        end
        GameTooltip:Show()
        return
    end
    H.tooltip(owner, lines[1], lines[2])
end

function H.cutTooltip(owner)
    if type(owner) ~= "table" or owner.fitTipHooked or type(owner.SetScript) ~= "function" then
        return
    end
    owner.fitTipHooked = true
    H.try(owner, "EnableMouse", true)
    H.hookOrSet(owner, "OnEnter", H.safe(function(self)
        H.showCutTip(self)
    end))
    H.hookOrSet(owner, "OnLeave", H.safe(H.hideTooltip))
end

function H.fitText(fontString, maxWidth, minSize, maxSize, owner)
    if type(fontString) ~= "table" or type(fontString.SetText) ~= "function" then
        return nil
    end
    maxWidth = H.numberOrNil(maxWidth)
    if not maxWidth or maxWidth <= 0 then
        return nil
    end
    local full = H.fullText(fontString)
    if not full or full == "" then
        fontString.fitState = nil
        return nil
    end
    H.setShown(fontString, full)
    minSize = H.numberOrNil(minSize) or H.FIT_MIN
    if not fontString.fitBase then
        local file, size, flags = H.fontOf(fontString)
        if file then
            fontString.fitBase = { file = file, size = size, flags = flags }
        end
    end
    local base = fontString.fitBase
    local size
    if base then
        size = base.size
        maxSize = H.numberOrNil(maxSize)
        if maxSize and size > maxSize then
            size = math.max(math.min(minSize, size), math.floor(maxSize))
        end
        local _, current = H.fontOf(fontString)
        if current ~= size then
            pcall(fontString.SetFont, fontString, base.file, size, base.flags)
        end
    end
    H.trackFit(fontString, owner)
    fontString.fitWidth = maxWidth
    local width = H.textWidth(fontString)
    if not width then
        fontString.fitState = "unknown"
        return "unknown"
    end
    fontString.fitNatural = width
    while width > maxWidth and size and size > minSize do
        size = size - 1
        if not pcall(fontString.SetFont, fontString, base.file, size, base.flags) then
            break
        end
        width = H.textWidth(fontString) or width
    end
    local state = "fit"
    if width > maxWidth then
        H.cutText(fontString, full, maxWidth)
        state = "cut"
    elseif base and size < base.size then
        state = "shrunk"
    end
    fontString.fitState = state
    fontString.fitSize = size
    if state == "cut" and owner then
        H.cutTooltip(owner)
    end
    return state
end

function H.buttonLabel(button)
    if type(button) ~= "table" then
        return nil, false
    end
    if type(button.label) == "table" then
        return button.label, true
    end
    local label = H.pcallValue(button.GetFontString, button)
    if type(label) == "table" then
        return label, false
    end
    return nil, false
end

function H.buttonFonts(button, set)
    local normal = _G[set.normal]
    if normal == nil then
        return false
    end
    local ok = H.try(button, "SetNormalFontObject", normal)
    H.try(button, "SetHighlightFontObject", _G[set.highlight] or normal)
    H.try(button, "SetDisabledFontObject", _G[set.disabled] or normal)
    return ok
end

function H.restoreFont(fontString)
    local base = fontString.fitBase
    if base then
        local _, size = H.fontOf(fontString)
        if size ~= base.size then
            pcall(fontString.SetFont, fontString, base.file, base.size, base.flags)
        end
    end
end

function H.buttonTextWidth(button)
    local label, flat = H.buttonLabel(button)
    if not label then
        return nil
    end
    local full = H.fullText(label)
    if not full or full == "" then
        return 0
    end
    H.setShown(label, full)
    if flat then
        H.restoreFont(label)
    else
        H.buttonFonts(button, H.BUTTON_FONTS[1])
    end
    return H.textWidth(label)
end

function H.fitButton(button, maxWidth, height)
    local label, flat = H.buttonLabel(button)
    if not label then
        return nil
    end
    maxWidth = H.numberOrNil(maxWidth) or H.numberOrNil(H.pcallValue(button.GetWidth, button))
    if not maxWidth then
        return nil
    end
    local inner = math.max(10, maxWidth - H.FIT_INSET)
    height = H.numberOrNil(height) or H.numberOrNil(H.pcallValue(button.GetHeight, button))
    local maxSize = height and height - H.FIT_FONT_GAP or nil
    if flat then
        return H.fitText(label, inner, H.FIT_MIN, maxSize, button)
    end
    local full = H.fullText(label)
    if not full or full == "" then
        return nil
    end
    H.setShown(label, full)
    label.fitBase = nil
    local state
    for index = 1, #H.BUTTON_FONTS do
        H.buttonFonts(button, H.BUTTON_FONTS[index])
        local _, size = H.fontOf(label)
        local width = H.textWidth(label)
        if not width then
            state = "unknown"
            break
        end
        if width <= inner and (not maxSize or not size or size <= maxSize) then
            state = index == 1 and "fit" or "shrunk"
            break
        end
    end
    if state then
        H.trackFit(label, button)
        label.fitWidth = inner
        label.fitState = state
    else
        state = H.fitText(label, inner, 1000, nil, button)
        if state == "fit" then
            state = "shrunk"
            label.fitState = state
        end
    end
    if button.fitColor then
        H.labelColor(button, button.fitColor)
    end
    return state
end

function H.fileExists(path)
    if type(path) ~= "string" then
        return false
    end
    if type(GetFileIDFromPath) ~= "function" then
        return true
    end
    local cached = H.fileCache[path]
    if cached ~= nil then
        return cached
    end
    local fileID = H.numberOrNil(H.pcallValue(GetFileIDFromPath, path))
    local found = fileID ~= nil and fileID > 0
    H.fileCache[path] = found
    return found
end

function H.applyIcon(texture, path)
    if type(path) == "number" then
        return pcall(texture.SetTexture, texture, path) == true
    end
    if type(path) ~= "string" then
        return false
    end
    if type(GetFileIDFromPath) == "function" then
        if not H.fileExists(path) then
            return false
        end
        return pcall(texture.SetTexture, texture, path) == true
    end
    local ok, result = pcall(texture.SetTexture, texture, path)
    if not ok or (not H.isSecret(result) and result == false) then
        return false
    end
    return true
end

function H.gameTexture(texture, candidates)
    for index = 1, #candidates do
        if H.applyIcon(texture, candidates[index]) then
            return true
        end
    end
    return false
end

function H.setIcon(texture, candidates)
    if H.gameTexture(texture, candidates) or H.applyIcon(texture, H.FALLBACK_ICON) then
        texture:Show()
        return true
    end
    texture:Hide()
    return false
end

function H.chosenStyle()
    if H.buildStyle then
        return H.buildStyle
    end
    local style = H.db().messengerStyle
    if not H.STYLE_NAMES[style] then
        return "game"
    end
    return style
end

function H.noteStyle(element, mode)
    local notes = H.styles
    if type(notes) ~= "table" then
        notes = {}
        H.styles = notes
    end
    if notes[element] and notes[element] ~= mode then
        if not string.find(notes[element], mode, 1, true) then
            notes[element] = notes[element] .. "+" .. mode
        end
    elseif not notes[element] then
        notes[element] = mode
    end
end

function H.makeFrame(kind, name, parent, template)
    local ok, frame = pcall(CreateFrame, kind, name, parent, template)
    if ok and type(frame) == "table" then
        return frame, true
    end
    if name then
        local existing = _G[name]
        if type(existing) == "table" then
            return existing, false
        end
    end
    return CreateFrame(kind, name, parent), false
end

function H.flatStyle(frame, style)
    frame.styleMode = "flat"
    frame.flatFill = H.fill(frame, "BACKGROUND", style.flat)
end

function H.applyStyle(frame, style)
    if frame.styleMode == nil then
        local backdrop = style.backdrop
        local ok = false
        if type(frame.SetBackdrop) == "function"
            and H.fileExists(backdrop.bgFile) and H.fileExists(backdrop.edgeFile) then
            ok = pcall(frame.SetBackdrop, frame, backdrop)
        end
        if ok then
            frame.styleMode = "backdrop"
        else
            H.flatStyle(frame, style)
        end
    end
    local background, border = style.background, style.border
    if frame.styleMode == "backdrop" then
        pcall(frame.SetBackdropColor, frame,
            background[1], background[2], background[3], background[4])
        pcall(frame.SetBackdropBorderColor, frame, border[1], border[2], border[3], border[4])
    elseif frame.styleMode == "flat" then
        local color = style.flat
        frame.flatFill:SetColorTexture(color[1], color[2], color[3], color[4])
    end
end

function H.framed(parent, style, element)
    local chosen = H.chosenStyle()
    local frame
    if chosen == "game" then
        local ok, created = pcall(CreateFrame, "Frame", nil, parent, H.GAME_TEMPLATES[element])
        if ok and type(created) == "table" then
            frame = created
            frame.styleMode = "game"
        end
    end
    if not frame then
        if chosen == "flat" then
            frame = CreateFrame("Frame", nil, parent)
            H.flatStyle(frame, style)
        else
            frame = H.makeFrame("Frame", nil, parent, "BackdropTemplate")
        end
    end
    H.applyStyle(frame, style)
    local mode = frame.styleMode
    if mode == "backdrop" then
        mode = "classic"
    end
    H.noteStyle(element, mode)
    return frame
end

function H.flatButton(parent, width, height, label)
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(width, height)
    H.fill(button, "BACKGROUND", H.COLOR_BUTTON)
    local highlight = button:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints(button)
    highlight:SetColorTexture(1, 1, 1, 0.08)
    button.label = H.text(button, H.FONT_SMALL)
    button.label:SetPoint("CENTER", button, "CENTER", 0, 0)
    button.label:SetText(label)
    return button
end

function H.stdButton(parent, width, height, label)
    if H.chosenStyle() ~= "flat" then
        local ok, button = pcall(CreateFrame, "Button", nil, parent, "UIPanelButtonTemplate")
        if ok and type(button) == "table" and pcall(button.SetText, button, label) then
            button:SetSize(width, height)
            return button
        end
        if ok and type(button) == "table" then
            H.try(button, "Hide")
        end
    end
    return H.flatButton(parent, width, height, label)
end

function H.setLabel(button, text)
    if button.label then
        button.label:SetText(text)
    else
        pcall(button.SetText, button, text)
    end
end

function H.labelColor(button, color)
    button.fitColor = color
    local label = button.label
    if not label and type(button.GetFontString) == "function" then
        label = H.pcallValue(button.GetFontString, button)
    end
    if type(label) == "table" and type(label.SetTextColor) == "function" then
        pcall(label.SetTextColor, label, color[1], color[2], color[3])
    end
end

function H.stdInput(parent, maxLetters)
    local chosen = H.chosenStyle()
    local box, kind
    if chosen == "game" then
        local ok, created = pcall(CreateFrame, "EditBox", nil, parent, "SearchBoxTemplate")
        if ok and type(created) == "table" then
            box, kind = created, "game"
        end
    end
    if not box and chosen ~= "flat" then
        local ok, created = pcall(CreateFrame, "EditBox", nil, parent, "InputBoxTemplate")
        if ok and type(created) == "table" then
            box, kind = created, "classic"
        end
    end
    if not box then
        box, kind = CreateFrame("EditBox", nil, parent), "flat"
        H.fill(box, "BACKGROUND", H.COLOR_FIELD)
        H.try(box, "SetTextInsets", 8, 8, 0, 0)
    end
    if kind ~= "game" then
        H.setFont(box, H.FONT_INPUT)
    end
    box:SetAutoFocus(false)
    box:SetMaxLetters(maxLetters)
    box.templated = kind ~= "flat"
    box.styleKind = kind
    return box
end

function H.hookOrSet(frame, script, fn)
    local existing = H.pcallValue(frame.GetScript, frame, script)
    if type(existing) == "function" and type(frame.HookScript) == "function" then
        if pcall(frame.HookScript, frame, script, fn) then
            return
        end
    end
    frame:SetScript(script, fn)
end

function H.boxText(box)
    local text = H.pcallValue(box.GetText, box)
    if H.isSecret(text) or type(text) ~= "string" then
        return ""
    end
    return string.match(text, "^%s*(.-)%s*$") or ""
end

function H.placeholder(box, text)
    local instructions = box.Instructions
    if box.styleKind == "game" and type(instructions) == "table"
        and type(instructions.SetText) == "function"
        and pcall(instructions.SetText, instructions, text) then
        return
    end
    local label = H.text(box, H.FONT_DESC)
    label:SetPoint("LEFT", box, "LEFT", box.templated and 2 or 8, 0)
    label:SetText(text)
    box.placeholderLabel = label
    local function update()
        local value = H.pcallValue(box.GetText, box)
        if not box.focused and (type(value) ~= "string" or value == "") then
            label:Show()
        else
            label:Hide()
        end
    end
    H.hookOrSet(box, "OnTextChanged", H.safe(update))
    H.hookOrSet(box, "OnEditFocusGained", H.safe(function()
        box.focused = true
        update()
    end))
    H.hookOrSet(box, "OnEditFocusLost", H.safe(function()
        box.focused = false
        update()
    end))
end

function H.markTexture(button)
    local mark = button:CreateTexture(nil, "BACKGROUND")
    mark:SetPoint("TOPLEFT", button, "TOPLEFT", -3, 3)
    mark:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 3, -3)
    mark:SetColorTexture(H.COLOR_GOLD[1], H.COLOR_GOLD[2], H.COLOR_GOLD[3], 0.9)
    mark:Hide()
    return mark
end

function H.hideTooltip()
    if type(GameTooltip) ~= "table" or H.tooltipOwner == nil then
        return
    end
    local current = H.pcallValue(GameTooltip.GetOwner, GameTooltip)
    if current == nil or current == H.tooltipOwner then
        H.try(GameTooltip, "Hide")
    end
    H.tooltipOwner = nil
end

function H.tooltip(owner, title, text)
    if type(GameTooltip) ~= "table" or type(title) ~= "string" then
        return
    end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    H.tooltipOwner = owner
    GameTooltip:AddLine(title, 1, 1, 1)
    if type(text) == "string" then
        GameTooltip:AddLine(text, H.COLOR_DIM[1], H.COLOR_DIM[2], H.COLOR_DIM[3], true)
    end
    GameTooltip:Show()
end

function H.withTooltip(frame, title, text)
    frame:SetScript("OnEnter", H.safe(function(self)
        H.tooltip(self, title, text)
    end))
    frame:SetScript("OnLeave", H.safe(H.hideTooltip))
end

function H.textCloseButton(parent, frame)
    local close = CreateFrame("Button", nil, parent)
    close:SetSize(24, 24)
    close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -12, -8)
    local highlight = close:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints(close)
    highlight:SetColorTexture(0.8, 0.2, 0.2, 0.5)
    local cross = H.text(close, H.FONT_TITLE)
    cross:SetPoint("CENTER", close, "CENTER", 0, 0)
    cross:SetTextColor(0.9, 0.9, 0.9)
    cross:SetText(L.MSG_CLOSE)
    return close
end

function H.createWindowFrame(chosen)
    if chosen == "game" then
        local ok, frame = pcall(CreateFrame, "Frame", H.NAME, UIParent, "ButtonFrameTemplate")
        if ok and type(frame) == "table" then
            if type(ButtonFrameTemplate_HidePortrait) == "function" then
                pcall(ButtonFrameTemplate_HidePortrait, frame)
            end
            if type(ButtonFrameTemplate_HideButtonBar) == "function" then
                pcall(ButtonFrameTemplate_HideButtonBar, frame)
            end
            if type(frame.Inset) == "table" then
                H.try(frame.Inset, "Hide")
            end
            return frame, "game"
        end
    end
    local frame
    local existing = _G[H.NAME]
    if type(existing) == "table" then
        frame = existing
    elseif chosen == "flat" then
        frame = CreateFrame("Frame", H.NAME, UIParent)
        H.flatStyle(frame, H.STYLE_WINDOW)
    else
        frame = H.makeFrame("Frame", H.NAME, UIParent, "BackdropTemplate")
    end
    H.applyStyle(frame, H.STYLE_WINDOW)
    return frame, frame.styleMode == "backdrop" and "classic" or "flat"
end

function H.screenSize()
    if type(UIParent) ~= "table" then
        return nil
    end
    local width = H.numberOrNil(H.pcallValue(UIParent.GetWidth, UIParent))
    local height = H.numberOrNil(H.pcallValue(UIParent.GetHeight, UIParent))
    if not width or not height or width <= 0 or height <= 0 then
        return nil
    end
    return width, height
end

function H.clampSize(width, height)
    local screenWidth, screenHeight = H.screenSize()
    width = math.max(width, H.MIN_WIDTH)
    height = math.max(height, H.MIN_HEIGHT)
    if screenWidth then
        width = math.min(width, screenWidth)
        height = math.min(height, screenHeight)
    end
    return math.floor(width), math.floor(height)
end

function H.defaultSize()
    local width, height = H.WIDTH, H.HEIGHT
    local screenWidth, screenHeight = H.screenSize()
    if screenWidth then
        width = math.min(width, screenWidth * H.SCREEN_SHARE)
        height = math.min(height, screenHeight * H.SCREEN_SHARE)
    end
    return H.clampSize(width, height)
end

function H.windowStore(create)
    local db = H.db()
    if db == H.EMPTY then
        return nil
    end
    local saved = db.hubWindow
    if type(saved) ~= "table" then
        if not create then
            return nil
        end
        saved = {}
        db.hubWindow = saved
    end
    return saved
end

function H.savedGeometry()
    local saved = H.windowStore(false)
    if not saved then
        return nil
    end
    local x, y = H.numberOrNil(saved.x), H.numberOrNil(saved.y)
    local width, height = H.numberOrNil(saved.w), H.numberOrNil(saved.h)
    if not x or not y or not width or not height then
        return nil
    end
    width, height = H.clampSize(width, height)
    local screenWidth, screenHeight = H.screenSize()
    if screenWidth and (x < -1 or y > 1 or x + width > screenWidth + 1
        or height - y > screenHeight + 1) then
        saved.x, saved.y, saved.w, saved.h = nil, nil, nil, nil
        return nil
    end
    return x, y, width, height
end

function H.saveGeometry()
    local window = H.window
    if not window then
        return
    end
    local frame = window.frame
    local left = H.numberOrNil(H.pcallValue(frame.GetLeft, frame))
    local top = H.numberOrNil(H.pcallValue(frame.GetTop, frame))
    local width = H.numberOrNil(H.pcallValue(frame.GetWidth, frame))
    local height = H.numberOrNil(H.pcallValue(frame.GetHeight, frame))
    local _, screenHeight = H.screenSize()
    local saved = H.windowStore(true)
    if not saved or not left or not top or not width or not height or not screenHeight then
        return
    end
    saved.x = math.floor(left + 0.5)
    saved.y = math.floor(top - screenHeight + 0.5)
    saved.w = math.floor(width + 0.5)
    saved.h = math.floor(height + 0.5)
    H.try(frame, "SetUserPlaced", false)
end

function H.visible(frame)
    if type(frame) ~= "table" then
        return false
    end
    if type(frame.IsVisible) == "function" then
        return H.bool(frame.IsVisible, frame)
    end
    return H.bool(frame.IsShown, frame)
end

function H.placeWindow()
    local frame = H.window.frame
    frame:ClearAllPoints()
    local x, y, width, height = H.savedGeometry()
    if x then
        frame:SetSize(width, height)
        frame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", x, y)
        H.placed = "saved"
        return
    end
    width, height = H.defaultSize()
    frame:SetSize(width, height)
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    H.placed = "center"
end

function H.setBounds(frame)
    local screenWidth, screenHeight = H.screenSize()
    local maxWidth = screenWidth or H.WIDTH * 2
    local maxHeight = screenHeight or H.HEIGHT * 2
    H.try(frame, "SetResizable", true)
    if not H.try(frame, "SetResizeBounds", H.MIN_WIDTH, H.MIN_HEIGHT, maxWidth, maxHeight) then
        H.try(frame, "SetMinResize", H.MIN_WIDTH, H.MIN_HEIGHT)
        H.try(frame, "SetMaxResize", maxWidth, maxHeight)
    end
end

function H.windowTitle()
    return L.HUB_TITLE
end

function H.buildDragArea(window, frame, height, rightGap)
    local bar = CreateFrame("Frame", nil, frame)
    bar:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    bar:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -rightGap, 0)
    bar:SetHeight(height)
    bar:EnableMouse(true)
    bar:RegisterForDrag("LeftButton")
    bar:SetScript("OnDragStart", H.safe(function()
        frame:StartMoving()
    end))
    bar:SetScript("OnDragStop", H.safe(function()
        frame:StopMovingOrSizing()
        H.saveGeometry()
    end))
    window.titleBar = bar
    return bar
end

function H.buildGameTitle(window, frame)
    if type(frame.SetTitle) == "function" and pcall(frame.SetTitle, frame, L.HUB_TITLE) then
        window.setTitle = function(text)
            pcall(frame.SetTitle, frame, text)
        end
    else
        local container = frame.TitleContainer
        local titleText = type(container) == "table" and container.TitleText or frame.TitleText
        if type(titleText) == "table" and type(titleText.SetText) == "function"
            and pcall(titleText.SetText, titleText, L.HUB_TITLE) then
            window.setTitle = function(text)
                pcall(titleText.SetText, titleText, text)
            end
        end
    end
    local bar = H.buildDragArea(window, frame, 24, 28)
    if not window.setTitle then
        local title = H.text(bar, H.FONT_TITLE)
        title:SetPoint("TOP", frame, "TOP", 0, -6)
        title:SetText(L.HUB_TITLE)
        window.setTitle = function(text)
            title:SetText(text)
        end
    end
    local close = frame.CloseButton
    if type(close) ~= "table" or type(close.SetScript) ~= "function" then
        local ok, created = pcall(CreateFrame, "Button", nil, frame, "UIPanelCloseButton")
        if ok and type(created) == "table" then
            close = created
            close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -2, -2)
        else
            close = H.textCloseButton(frame, frame)
        end
    end
    close:SetScript("OnClick", H.safe(function()
        frame:Hide()
    end))
    window.close = close
end

function H.buildTitleBar(window, frame)
    if window.mode == "game" then
        H.buildGameTitle(window, frame)
        return
    end
    local bar = H.buildDragArea(window, frame, H.TITLE_HEIGHT, 0)
    local flat = H.chosenStyle() == "flat"
    local title = H.text(bar, H.FONT_TITLE)
    local header = bar:CreateTexture(nil, "ARTWORK")
    header:SetSize(420, 64)
    header:SetPoint("TOP", frame, "TOP", 0, 12)
    if not flat and H.gameTexture(header, H.HEADER_TEXTURE) then
        title:SetPoint("TOP", header, "TOP", 0, -14)
    else
        header:Hide()
        local inset = frame.styleMode == "backdrop" and 11 or 0
        local fill = bar:CreateTexture(nil, "BACKGROUND")
        fill:SetPoint("TOPLEFT", bar, "TOPLEFT", inset, -inset)
        fill:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", -inset, 0)
        fill:SetColorTexture(H.COLOR_BAR[1], H.COLOR_BAR[2], H.COLOR_BAR[3], H.COLOR_BAR[4])
        title:SetPoint("LEFT", bar, "LEFT", inset + 12, -inset / 2)
        title:SetTextColor(1, 1, 1)
    end
    title:SetText(L.HUB_TITLE)
    window.setTitle = function(text)
        title:SetText(text)
    end
    local close
    if not flat then
        local ok, created = pcall(CreateFrame, "Button", nil, bar, "UIPanelCloseButton")
        if ok and type(created) == "table" then
            close = created
            close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -4, -4)
        end
    end
    if not close then
        close = H.textCloseButton(bar, frame)
    end
    close:SetScript("OnClick", H.safe(function()
        frame:Hide()
    end))
    window.close = close
end

function H.buildGrip(window, frame)
    local grip = CreateFrame("Button", nil, frame)
    grip:SetSize(H.GRIP, H.GRIP)
    grip:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -3, 3)
    local textured = false
    if H.fileExists(H.GRIP_UP) then
        textured = H.try(grip, "SetNormalTexture", H.GRIP_UP)
        H.try(grip, "SetPushedTexture", H.GRIP_DOWN)
        H.try(grip, "SetHighlightTexture", H.GRIP_HIGHLIGHT)
    end
    if not textured then
        for step = 1, 3 do
            local mark = grip:CreateTexture(nil, "OVERLAY")
            mark:SetPoint("BOTTOMRIGHT", grip, "BOTTOMRIGHT", 0, (step - 1) * 5)
            mark:SetSize(step * 5, 3)
            mark:SetColorTexture(0.8, 0.8, 0.8, 0.7)
        end
    end
    grip:EnableMouse(true)
    grip:SetScript("OnMouseDown", H.safe(function()
        H.try(frame, "StartSizing", "BOTTOMRIGHT")
    end))
    grip:SetScript("OnMouseUp", H.safe(function()
        H.try(frame, "StopMovingOrSizing")
        H.saveGeometry()
        H.relayout()
    end))
    window.grip = grip
end

function H.version()
    local value
    if type(C_AddOns) == "table" and type(C_AddOns.GetAddOnMetadata) == "function" then
        value = H.pcallValue(C_AddOns.GetAddOnMetadata, ADDON, "Version")
    end
    if value == nil and type(GetAddOnMetadata) == "function" then
        value = H.pcallValue(GetAddOnMetadata, ADDON, "Version")
    end
    return H.stringOrNil(value)
end

function H.sideEntry(window, side, key, index)
    local entry = CreateFrame("Button", nil, side)
    local top = -(6 + (index - 1) * (H.ENTRY_HEIGHT + H.ENTRY_GAP))
    entry:SetHeight(H.ENTRY_HEIGHT)
    entry:SetPoint("TOPLEFT", side, "TOPLEFT", 5, top)
    entry:SetPoint("TOPRIGHT", side, "TOPRIGHT", -5, top)
    entry.active = entry:CreateTexture(nil, "BACKGROUND")
    entry.active:SetAllPoints(entry)
    entry.active:SetColorTexture(H.COLOR_ACTIVE[1], H.COLOR_ACTIVE[2], H.COLOR_ACTIVE[3], H.COLOR_ACTIVE[4])
    entry.active:Hide()
    entry.bar = entry:CreateTexture(nil, "ARTWORK")
    entry.bar:SetPoint("TOPLEFT", entry, "TOPLEFT", 0, 0)
    entry.bar:SetPoint("BOTTOMLEFT", entry, "BOTTOMLEFT", 0, 0)
    entry.bar:SetWidth(4)
    entry.bar:SetColorTexture(H.COLOR_GOLD[1], H.COLOR_GOLD[2], H.COLOR_GOLD[3], 1)
    entry.bar:Hide()
    local highlight = entry:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints(entry)
    highlight:SetColorTexture(H.COLOR_HOVER[1], H.COLOR_HOVER[2], H.COLOR_HOVER[3], H.COLOR_HOVER[4])
    entry.icon = entry:CreateTexture(nil, "ARTWORK")
    entry.icon:SetSize(H.ENTRY_ICON, H.ENTRY_ICON)
    entry.icon:SetPoint("LEFT", entry, "LEFT", 12, 0)
    H.setIcon(entry.icon, H.PAGE_ICONS[key] or H.EMPTY)
    entry.label = H.text(entry, H.FONT_ENTRY)
    entry.label:SetPoint("LEFT", entry.icon, "RIGHT", 10, 0)
    H.oneLine(entry.label, H.SIDEBAR - H.ENTRY_ICON - 40)
    entry.label:SetText(H.pageTitle(key))
    H.fitText(entry.label, H.SIDEBAR - H.ENTRY_ICON - 40, H.FIT_MIN, nil, entry)
    entry.pageKey = key
    entry:SetScript("OnClick", H.safe(function(self)
        H.show(self.pageKey)
    end))
    window.entries[key] = entry
    return entry
end

function H.buildSidebar(window, frame)
    local side = H.framed(frame, H.STYLE_INSET, "sidebar")
    side:SetPoint("TOPLEFT", frame, "TOPLEFT", H.MARGIN, -(H.TITLE_HEIGHT + 4))
    side:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", H.MARGIN, H.MARGIN)
    side:SetWidth(H.SIDEBAR)
    window.sidebar = side
    window.entries = {}
    local index = 0
    for _, key in ipairs(H.pageOrder()) do
        index = index + 1
        H.sideEntry(window, side, key, index)
    end
    local options = H.stdButton(side, H.SIDEBAR - 16, 24, L.HUB_GAME_OPTIONS)
    options:SetPoint("BOTTOM", side, "BOTTOM", 0, 10)
    H.fitButton(options, H.SIDEBAR - 16, 24)
    options:SetScript("OnClick", H.safe(function()
        H.openGameOptions()
    end))
    window.optionsButton = options
    local version = H.text(side, H.FONT_DESC)
    version:SetPoint("BOTTOM", options, "TOP", 0, 8)
    local number = H.version()
    if number then
        version:SetText(string.format(L.HUB_VERSION, number))
    else
        version:Hide()
    end
    window.versionText = version
end

function H.pageOrder()
    local keys = {}
    for key in pairs(H.pages) do
        keys[#keys + 1] = key
    end
    table.sort(keys, function(a, b)
        local orderA, orderB = H.pages[a].order or 99, H.pages[b].order or 99
        if orderA ~= orderB then
            return orderA < orderB
        end
        return a < b
    end)
    return keys
end

function H.applyLayout(style)
    local layout = H.LAYOUTS[style] or H.LAYOUTS.classic
    H.MARGIN = layout.margin
    H.TITLE_HEIGHT = layout.top
end

function H.contentSize()
    local window = H.window
    local width, height = H.WIDTH, H.HEIGHT
    if window then
        local frame = window.frame
        width = H.numberOrNil(H.pcallValue(frame.GetWidth, frame)) or width
        height = H.numberOrNil(H.pcallValue(frame.GetHeight, frame)) or height
    end
    local contentWidth = width - 2 * H.MARGIN - H.SIDEBAR - H.GAP
    local contentHeight = height - H.TITLE_HEIGHT - 4 - H.MARGIN - 6
    return math.max(200, math.floor(contentWidth)), math.max(200, math.floor(contentHeight))
end

function H.build()
    if type(CreateFrame) ~= "function" or not UIParent then
        return nil
    end
    local window = {}
    H.window = window
    H.buildStyle = nil
    H.buildStyle = H.chosenStyle()
    H.styles = {}
    local frame, mode = H.createWindowFrame(H.buildStyle)
    window.frame = frame
    window.mode = mode
    H.noteStyle("window", mode)
    H.applyLayout(mode)
    local width, height = H.defaultSize()

    frame:Hide()
    frame:SetFrameStrata("DIALOG")
    frame:SetSize(width, height)
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    frame:EnableMouse(true)
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    H.try(frame, "SetToplevel", true)
    H.try(frame, "SetDontSavePosition", true)
    H.setBounds(frame)

    H.buildTitleBar(window, frame)
    H.searchCall("attach", window, frame)
    H.buildSidebar(window, frame)
    local content = CreateFrame("Frame", nil, frame)
    content:SetPoint("TOPLEFT", frame, "TOPLEFT", H.MARGIN + H.SIDEBAR + H.GAP, -(H.TITLE_HEIGHT + 4))
    content:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -H.MARGIN, H.MARGIN + 6)
    window.content = content
    H.buildGrip(window, frame)

    H.hookOrSet(frame, "OnSizeChanged", H.safe(function()
        H.scheduleRelayout()
    end))
    frame:SetScript("OnHide", H.safe(function()
        H.onHide()
    end))
    if type(UISpecialFrames) == "table" then
        local present = false
        for index = 1, #UISpecialFrames do
            if UISpecialFrames[index] == H.NAME then
                present = true
            end
        end
        if not present then
            table.insert(UISpecialFrames, H.NAME)
        end
    end
    return window
end

function H.getWindow()
    if H.window and H.window.content then
        return H.window
    end
    if H.broken then
        return nil
    end
    local ok, window = pcall(H.build)
    if ok and type(window) == "table" then
        H.window = window
        return window
    end
    H.window = nil
    H.broken = true
    H.fail(window)
    local partial = _G[H.NAME]
    if type(partial) == "table" then
        H.try(partial, "Hide")
    end
    return nil
end

function H.searchCall(field, ...)
    local search = ns.hubSearch
    if type(search) ~= "table" or type(search[field]) ~= "function" then
        return nil
    end
    local ok, result = pcall(search[field], ...)
    if not ok then
        H.fail(result)
        return nil
    end
    return result
end

function H.onHide()
    H.searchCall("reset")
    for _, widget in ipairs(H.widgets) do
        if widget.box then
            H.try(widget.box, "ClearFocus")
        end
    end
    local spec = H.current and H.pages[H.current]
    if spec and H.builtPages[H.current] and type(spec.hide) == "function" then
        local ok, err = pcall(spec.hide)
        if not ok then
            H.fail(err)
        end
    end
    H.hideTooltip()
end

function H.pageTitle(key)
    local spec = H.pages[key]
    if spec and type(spec.title) == "string" then
        return spec.title
    end
    if spec and type(spec.titleKey) == "string" then
        return L[spec.titleKey]
    end
    return key
end

function H.registerPage(key, spec)
    if type(key) ~= "string" or type(spec) ~= "table" or type(spec.build) ~= "function" then
        return false
    end
    spec.key = key
    spec.titleKey = spec.titleKey or H.PAGE_TITLES[key]
    H.pages[key] = spec
    return true
end

function H.savedPage()
    local saved = H.windowStore(false)
    local page = saved and saved.page
    if type(page) == "string" and H.pages[page] then
        return page
    end
    return nil
end

function H.buildPage(key)
    local window = H.window
    local spec = H.pages[key]
    local container = CreateFrame("Frame", nil, window.content)
    container:SetAllPoints(window.content)
    container:Hide()
    H.containers[key] = container
    H.builtPages[key] = true
    H.buildingPage = key
    local ok, err = pcall(spec.build, container)
    H.buildingPage = nil
    if not ok then
        H.fail(err)
        local note = H.text(container, H.FONT_LABEL)
        note:SetPoint("CENTER", container, "CENTER", 0, 0)
        note:SetText(L.HUB_PAGE_FAILED)
    end
    return container
end

function H.layoutPage(key)
    local spec = H.pages[key]
    if not spec or not H.builtPages[key] or type(spec.layout) ~= "function" then
        return
    end
    local width, height = H.contentSize()
    local ok, err = pcall(spec.layout, width, height)
    if not ok then
        H.fail(err)
    end
end

function H.setActiveEntry(key)
    local window = H.window
    if not window then
        return
    end
    for entryKey, entry in pairs(window.entries) do
        local active = entryKey == key
        if active then
            entry.active:Show()
            entry.bar:Show()
            entry.label:SetTextColor(1, 1, 1)
        else
            entry.active:Hide()
            entry.bar:Hide()
            entry.label:SetTextColor(H.COLOR_GOLD[1], H.COLOR_GOLD[2], H.COLOR_GOLD[3])
        end
        entry.isActive = active
    end
end

function H.show(key)
    local window = H.window
    if not window then
        return false
    end
    if type(key) ~= "string" or not H.pages[key] then
        key = "start"
    end
    H.searchCall("reset")
    local previous = H.current
    if previous and previous ~= key then
        local old = H.pages[previous]
        if old and H.builtPages[previous] and type(old.hide) == "function" then
            local ok, err = pcall(old.hide)
            if not ok then
                H.fail(err)
            end
        end
    end
    H.current = key
    local saved = H.windowStore(true)
    if saved then
        saved.page = key
    end
    local container = H.containers[key] or H.buildPage(key)
    for otherKey, other in pairs(H.containers) do
        if otherKey ~= key then
            other:Hide()
        end
    end
    container:Show()
    H.hideTooltip()
    H.setActiveEntry(key)
    H.layoutPage(key)
    local spec = H.pages[key]
    if type(spec.show) == "function" then
        local ok, err = pcall(spec.show)
        if not ok then
            H.fail(err)
        end
    end
    H.refreshAll()
    return true
end

function H.open(key)
    local window = H.getWindow()
    if not window then
        H.say(L.HUB_FAILED)
        return nil
    end
    local frame = window.frame
    if not H.bool(frame.IsShown, frame) then
        H.placeWindow()
        H.pageKeys(frame)
        frame:Show()
    end
    H.show(key or H.current or H.savedPage() or "start")
    return true
end

function H.hide()
    local window = H.window
    if window then
        window.frame:Hide()
    end
end

function H.isShown(key)
    local window = H.window
    if not window then
        return false
    end
    local shown = H.bool(window.frame.IsShown, window.frame)
    if key ~= nil then
        return shown and H.current == key
    end
    return shown
end

function H.toggle(key)
    if H.isShown() and (key == nil or H.current == key) then
        H.hide()
        return false
    end
    return H.open(key)
end

function H.command(word)
    if type(word) ~= "string" or word == "" then
        return H.toggle()
    end
    if string.lower(word) == "debug" then
        return H.debugTexts()
    end
    local key = H.PAGE_WORDS[string.lower(word)]
    if not key or not H.pages[key] then
        H.say(string.format(L.HUB_PAGE_UNKNOWN, word))
        return H.open()
    end
    return H.open(key)
end

function H.pageOfFrame(frame)
    local window = H.window
    local depth = 0
    while type(frame) == "table" and depth < 40 do
        for key, container in pairs(H.containers) do
            if container == frame then
                return H.pageTitle(key)
            end
        end
        if window and frame == window.sidebar then
            return L.HUB_DEBUG_SIDEBAR
        end
        if type(frame.GetParent) ~= "function" then
            break
        end
        frame = H.pcallValue(frame.GetParent, frame)
        depth = depth + 1
    end
    return "?"
end

function H.overflows()
    local rows = {}
    for fontString in pairs(H.fitList) do
        local text = H.pcallValue(fontString.GetText, fontString)
        local room = H.numberOrNil(fontString.fitWidth)
        if not H.isSecret(text) and type(text) == "string" and text ~= "" and room then
            local width = H.textWidth(fontString)
            if width and width > room + 0.5 then
                rows[#rows + 1] = { page = H.pageOfFrame(fontString), text = fontString.fitFull or text,
                    width = width, room = room }
            end
        end
    end
    table.sort(rows, function(a, b)
        if a.page ~= b.page then
            return a.page < b.page
        end
        return a.text < b.text
    end)
    return rows
end

function H.debugTexts()
    local window = H.getWindow()
    if not window then
        H.say(L.HUB_FAILED)
        return nil
    end
    for _, key in ipairs(H.pageOrder()) do
        if not H.builtPages[key] then
            H.buildPage(key)
        end
        H.layoutPage(key)
    end
    local count = 0
    for _ in pairs(H.fitList) do
        count = count + 1
    end
    local rows = H.overflows()
    H.say(string.format(L.HUB_DEBUG_HEAD, count))
    for index = 1, #rows do
        local row = rows[index]
        H.say(string.format(L.HUB_DEBUG_ROW, row.page, row.text, math.floor(row.width + 0.5),
            math.floor(row.room + 0.5)))
    end
    if #rows == 0 then
        H.say(L.HUB_DEBUG_OK)
    end
    H.debugRows = rows
    return rows
end

function H.relayout()
    if not H.window then
        return
    end
    H.searchCall("layout")
    if not H.current then
        return
    end
    H.layoutPage(H.current)
end

function H.scheduleRelayout()
    if H.relayoutPending then
        return
    end
    H.relayoutPending = true
    if not H.after(H.RELAYOUT_DELAY, function()
        H.relayoutPending = false
        H.relayout()
    end) then
        H.relayoutPending = false
        H.relayout()
    end
end

function H.refreshAll()
    if H.refreshing or not H.window then
        return
    end
    H.refreshing = true
    if H.window.setTitle then
        pcall(H.window.setTitle, H.windowTitle())
    end
    for index = 1, #H.widgets do
        local ok, err = pcall(H.widgets[index].refresh)
        if not ok then
            H.fail(err)
        end
    end
    local spec = H.current and H.pages[H.current]
    if spec and H.builtPages[H.current] and type(spec.refresh) == "function" then
        local ok, err = pcall(spec.refresh)
        if not ok then
            H.fail(err)
        end
    end
    H.refreshing = false
end

function H.languageChanged()
    local window = H.window
    if not window then
        return
    end
    for _, container in pairs(H.containers) do
        container:Hide()
    end
    H.containers, H.stacks, H.builtPages = {}, {}, {}
    H.widgets, H.placements = {}, {}
    H.scrollDetach()
    H.startHead = nil
    H.errorCountRow = nil
    H.fitList = {}
    for key, entry in pairs(window.entries) do
        entry.label:SetText(H.pageTitle(key))
        H.fitText(entry.label, H.SIDEBAR - H.ENTRY_ICON - 40, H.FIT_MIN, nil, entry)
    end
    H.setLabel(window.optionsButton, L.HUB_GAME_OPTIONS)
    H.fitButton(window.optionsButton, H.SIDEBAR - 16, 24)
    local number = H.version()
    if number then
        window.versionText:SetText(string.format(L.HUB_VERSION, number))
    end
    if window.setTitle then
        pcall(window.setTitle, H.windowTitle())
    end
    H.searchCall("languageChanged")
    if H.isShown() and H.current then
        H.show(H.current)
    end
end

function H.settingChanged()
    if H.batching then
        return
    end
    if H.isShown() then
        H.refreshAll()
    end
end

function H.scheduleRefresh()
    if H.refreshPending or not H.isShown() then
        return
    end
    H.refreshPending = true
    if not H.after(H.REFRESH_DELAY, function()
        H.refreshPending = false
        H.refreshAll()
    end) then
        H.refreshPending = false
    end
end

function H.afterSet(variable)
    if type(variable) == "string" and type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, variable)
    end
    H.refreshAll()
end

function H.addWidget(widget)
    widget.page = H.buildingPage
    H.widgets[#H.widgets + 1] = widget
    local ok, err = pcall(widget.refresh)
    if not ok then
        H.fail(err)
    end
    return widget
end

function H.scrollPage(container)
    local scroll = CreateFrame("ScrollFrame", nil, container)
    scroll:SetPoint("TOPLEFT", container, "TOPLEFT", 0, 0)
    scroll:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT", -H.SCROLLBAR, 0)
    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(600, 10)
    H.try(scroll, "SetScrollChild", child)
    local track = container:CreateTexture(nil, "BACKGROUND")
    track:SetPoint("TOPRIGHT", container, "TOPRIGHT", -2, 0)
    track:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT", -2, 0)
    track:SetWidth(4)
    track:SetColorTexture(H.COLOR_TRACK[1], H.COLOR_TRACK[2], H.COLOR_TRACK[3], H.COLOR_TRACK[4])
    local thumb = container:CreateTexture(nil, "ARTWORK")
    thumb:SetWidth(4)
    thumb:SetColorTexture(H.COLOR_THUMB[1], H.COLOR_THUMB[2], H.COLOR_THUMB[3], H.COLOR_THUMB[4])
    local stack = { scroll = scroll, child = child, items = {}, offset = 0, container = container,
        track = track, thumb = thumb, contentHeight = 0, viewHeight = 0 }
    stack.handle = H.scrollAttach(scroll, function(delta)
        H.scrollBy(stack, delta)
    end, H.SCROLL_STEP, 10)
    stack.grip = H.scrollGrip(stack.handle, { container = container, track = track, thumb = thumb,
        get = function()
            return stack.offset, math.max(0, stack.contentHeight - stack.viewHeight)
        end,
        set = function(offset)
            stack.offset = math.floor(offset + 0.5)
            H.applyScroll(stack)
        end })
    container.stack = stack
    return stack
end

function H.stack(container)
    return H.scrollPage(container)
end

function H.scrollBy(stack, delta)
    delta = H.numberOrNil(delta)
    if not delta or delta == 0 then
        return
    end
    stack.offset = stack.offset + (delta > 0 and -H.SCROLL_STEP or H.SCROLL_STEP)
    H.applyScroll(stack)
end

function H.applyScroll(stack)
    local maxOffset = math.max(0, stack.contentHeight - stack.viewHeight)
    stack.offset = math.max(0, math.min(stack.offset, maxOffset))
    H.try(stack.scroll, "SetVerticalScroll", stack.offset)
    if maxOffset <= 0 or stack.viewHeight <= 0 then
        stack.thumb:Hide()
        stack.track:Hide()
        H.scrollRefresh(stack.handle)
        return
    end
    local share = stack.viewHeight / stack.contentHeight
    local size = math.max(20, math.floor(stack.viewHeight * share))
    local top = math.floor((stack.viewHeight - size) * stack.offset / maxOffset)
    stack.thumb:ClearAllPoints()
    stack.thumb:SetPoint("TOPRIGHT", stack.container, "TOPRIGHT", -2, -top)
    stack.thumb:SetHeight(size)
    stack.thumb:Show()
    stack.track:Show()
    H.scrollRefresh(stack.handle)
end

function H.add(stack, frame, height, layout, measure)
    local item = { frame = frame, height = height, layout = layout, measure = measure }
    stack.items[#stack.items + 1] = item
    if type(frame.EnableMouseWheel) == "function" then
        H.scrollRow(stack.handle, frame)
    end
    return item
end

function H.layoutStack(stack, width, height)
    stack.width, stack.height = width, height
    local inner = math.max(100, width - H.SCROLLBAR)
    stack.child:SetWidth(inner)
    local usable = inner - 2 * H.PAD
    local y = H.PAD
    for index = 1, #stack.items do
        local item = stack.items[index]
        local frame = item.frame
        if item.hidden then
            frame:Hide()
        else
            local itemHeight = item.height
            if item.measure then
                itemHeight = item.measure(usable) or itemHeight
            end
            frame:ClearAllPoints()
            frame:SetPoint("TOPLEFT", stack.child, "TOPLEFT", H.PAD, -y)
            frame:SetPoint("TOPRIGHT", stack.child, "TOPRIGHT", -H.PAD, -y)
            frame:SetHeight(itemHeight)
            item.top = y
            if item.layout then
                item.layout(usable, itemHeight)
            end
            frame:Show()
            y = y + itemHeight + H.STACK_GAP
        end
    end
    stack.contentHeight = y + H.PAD
    stack.viewHeight = height
    stack.child:SetHeight(stack.contentHeight)
    H.applyScroll(stack)
end

function H.relayoutStack(stack)
    if stack and stack.width then
        H.layoutStack(stack, stack.width, stack.height)
    end
end

function H.section(stack, title)
    local frame = CreateFrame("Frame", nil, stack.child)
    frame.title = H.text(frame, H.FONT_SECTION)
    frame.title:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 8)
    frame.title:SetText(title)
    stack.sectionTitle = title
    local line = frame:CreateTexture(nil, "ARTWORK")
    line:SetHeight(1)
    line:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 2)
    line:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 2)
    line:SetColorTexture(H.COLOR_GOLD[1], H.COLOR_GOLD[2], H.COLOR_GOLD[3], 0.35)
    H.add(stack, frame, H.SECTION_HEIGHT, function(width)
        H.oneLine(frame.title, width)
        H.fitText(frame.title, width, H.FIT_MIN, nil, frame)
    end)
    return frame
end

function H.checkButton(parent)
    local box
    if H.chosenStyle() ~= "flat" then
        local ok, created = pcall(CreateFrame, "CheckButton", nil, parent, "UICheckButtonTemplate")
        if ok and type(created) == "table" then
            box = created
            box:SetSize(30, 30)
        end
    end
    if not box then
        box = CreateFrame("Button", nil, parent)
        box:SetSize(22, 22)
        H.fill(box, "BACKGROUND", H.COLOR_FIELD)
        box.tick = box:CreateTexture(nil, "ARTWORK")
        box.tick:SetPoint("TOPLEFT", box, "TOPLEFT", 5, -5)
        box.tick:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", -5, 5)
        box.tick:SetColorTexture(H.COLOR_GOLD[1], H.COLOR_GOLD[2], H.COLOR_GOLD[3], 1)
        box.tick:Hide()
    end
    return box
end

function H.setChecked(box, value)
    box.state = value and true or false
    H.try(box, "SetChecked", box.state)
    if box.tick then
        if box.state then
            box.tick:Show()
        else
            box.tick:Hide()
        end
    end
end

function H.switch(stack, label, desc, get, set, variable)
    local row = CreateFrame("Button", nil, stack.child)
    local highlight = row:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints(row)
    highlight:SetColorTexture(H.COLOR_HOVER[1], H.COLOR_HOVER[2], H.COLOR_HOVER[3], H.COLOR_HOVER[4])
    local box = H.checkButton(row)
    box:SetPoint("LEFT", row, "LEFT", 4, 0)
    row.box = box
    row.label = H.text(row, H.FONT_LABEL)
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 44, -6)
    row.label:SetText(label)
    row.desc = H.text(row, H.FONT_DESC)
    row.desc:SetPoint("TOPLEFT", row.label, "BOTTOMLEFT", 0, -H.SWITCH_DESC_GAP)
    row.desc:SetText(desc or "")
    local function click()
        local value = not (get() and true or false)
        set(value)
        H.afterSet(variable)
    end
    box:SetScript("OnClick", H.safe(click))
    row:SetScript("OnClick", H.safe(click))
    local widget = { kind = "toggle", row = row, box = box, variable = variable }
    widget.refresh = function()
        H.setChecked(box, get())
        row.state = box.state
    end
    widget.click = click
    row.widget = widget
    H.add(stack, row, H.TOGGLE_HEIGHT, function(width)
        H.wrapText(row.label, width - 50)
        H.wrapText(row.desc, width - 50)
    end, function(width)
        H.wrapText(row.label, width - 50)
        H.wrapText(row.desc, width - 50)
        local labelHeight = H.numberOrNil(H.pcallValue(row.label.GetStringHeight, row.label)) or 14
        local descHeight = 0
        if (desc or "") ~= "" then
            descHeight = H.numberOrNil(H.pcallValue(row.desc.GetStringHeight, row.desc)) or 12
        end
        return math.max(H.TOGGLE_HEIGHT, math.ceil(6 + labelHeight + H.SWITCH_DESC_GAP + descHeight + 6))
    end)
    return H.addWidget(widget)
end

function H.makeSlider(parent)
    if H.chosenStyle() ~= "flat" then
        for index = 1, #H.SLIDER_TEMPLATES do
            local ok, slider = pcall(CreateFrame, "Slider", nil, parent, H.SLIDER_TEMPLATES[index])
            if ok and type(slider) == "table" then
                slider.templated = true
                return slider
            end
        end
    end
    local slider = CreateFrame("Slider", nil, parent)
    H.try(slider, "SetOrientation", "HORIZONTAL")
    local track = slider:CreateTexture(nil, "BACKGROUND")
    track:SetPoint("LEFT", slider, "LEFT", 0, 0)
    track:SetPoint("RIGHT", slider, "RIGHT", 0, 0)
    track:SetHeight(6)
    track:SetColorTexture(H.COLOR_TRACK[1], H.COLOR_TRACK[2], H.COLOR_TRACK[3], 0.8)
    local thumbed = false
    if H.fileExists(H.THUMB_TEXTURE) then
        thumbed = H.try(slider, "SetThumbTexture", H.THUMB_TEXTURE)
    end
    if not thumbed then
        local thumb = slider:CreateTexture(nil, "ARTWORK")
        thumb:SetSize(10, 18)
        thumb:SetColorTexture(H.COLOR_THUMB[1], H.COLOR_THUMB[2], H.COLOR_THUMB[3], 1)
        H.try(slider, "SetThumbTexture", thumb)
    end
    slider.templated = false
    return slider
end

function H.round(value, step, minValue, maxValue)
    step = step or 1
    value = math.floor((value - minValue) / step + 0.5) * step + minValue
    return math.max(minValue, math.min(maxValue, value))
end

function H.slider(stack, label, minValue, maxValue, step, get, set, format, variable, desc)
    local row = CreateFrame("Frame", nil, stack.child)
    row.label = H.text(row, H.FONT_LABEL)
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 4, -4)
    row.label:SetText(label)
    row.value = H.text(row, H.FONT_VALUE)
    row.value:SetPoint("TOPRIGHT", row, "TOPRIGHT", -4, -4)
    local slider = H.makeSlider(row)
    slider:SetPoint("TOPLEFT", row, "TOPLEFT", 4 + H.STEPPER + 8, -28)
    slider:SetPoint("TOPRIGHT", row, "TOPRIGHT", -(4 + H.STEPPER + 8), -28)
    slider:SetHeight(18)
    H.try(slider, "SetMinMaxValues", minValue, maxValue)
    H.try(slider, "SetValueStep", step)
    H.try(slider, "SetObeyStepOnDrag", true)
    row.slider = slider
    local function apply(value)
        value = H.numberOrNil(value)
        if not value then
            return
        end
        value = H.round(value, step, minValue, maxValue)
        if value ~= get() then
            set(value)
            H.afterSet(variable)
        end
    end
    slider:SetScript("OnValueChanged", H.safe(function(_, value)
        if H.updating then
            return
        end
        apply(value)
    end))
    local minus = H.stdButton(row, H.STEPPER, H.STEPPER, L.HUB_MINUS)
    minus:SetPoint("TOPLEFT", row, "TOPLEFT", 4, -26)
    minus:SetScript("OnClick", H.safe(function()
        apply((H.numberOrNil(get()) or minValue) - step)
    end))
    local plus = H.stdButton(row, H.STEPPER, H.STEPPER, L.HUB_PLUS)
    plus:SetPoint("TOPRIGHT", row, "TOPRIGHT", -4, -26)
    plus:SetScript("OnClick", H.safe(function()
        apply((H.numberOrNil(get()) or minValue) + step)
    end))
    row.minus, row.plus = minus, plus
    if type(desc) == "string" then
        row:EnableMouse(true)
        H.withTooltip(row, label, desc)
    end
    local widget = { kind = "slider", row = row, slider = slider, variable = variable, apply = apply }
    widget.refresh = function()
        local value = H.numberOrNil(get()) or minValue
        H.updating = true
        pcall(slider.SetValue, slider, value)
        H.updating = false
        local text = tostring(value)
        if type(format) == "string" then
            text = string.format(format, value)
        end
        row.value:SetText(text)
    end
    H.add(stack, row, H.SLIDER_HEIGHT, function(width)
        H.oneLine(row.label, width - 90)
        H.fitText(row.label, width - 90, H.FIT_MIN, nil, type(desc) ~= "string" and row or nil)
    end)
    return H.addWidget(widget)
end

function H.optionList(options)
    if type(options) == "function" then
        local ok, list = pcall(options)
        if ok and type(list) == "table" then
            return list
        end
        return H.EMPTY
    end
    if type(options) == "table" then
        return options
    end
    return H.EMPTY
end

function H.iconChoice(row, option)
    local button = CreateFrame("Button", nil, row)
    button:SetSize(H.ICON_BUTTON, H.ICON_BUTTON)
    button.mark = H.markTexture(button)
    local back = button:CreateTexture(nil, "BORDER")
    back:SetAllPoints(button)
    back:SetColorTexture(0, 0, 0, 0.6)
    button.icon = button:CreateTexture(nil, "ARTWORK")
    button.icon:SetPoint("TOPLEFT", button, "TOPLEFT", 3, -3)
    button.icon:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -3, 3)
    H.setIcon(button.icon, { option.texture })
    local highlight = button:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints(button)
    highlight:SetColorTexture(1, 1, 1, 0.2)
    H.withTooltip(button, option.text)
    button.iconMode = true
    return button
end

function H.choice(stack, label, options, get, set, variable, desc)
    local row = CreateFrame("Frame", nil, stack.child)
    row.label = H.text(row, H.FONT_LABEL)
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 4, -4)
    row.label:SetText(label)
    row.current = H.text(row, H.FONT_DESC)
    row.current:SetPoint("LEFT", row.label, "RIGHT", 10, 0)
    row.buttons = {}
    local list = H.optionList(options)
    local iconMode = list[1] ~= nil and type(list[1].texture) == "string"
    for index = 1, #list do
        local option = list[index]
        local button
        if iconMode then
            button = H.iconChoice(row, option)
        else
            button = H.stdButton(row, H.CHOICE_WIDTH, 26, option.text)
            button.mark = H.markTexture(button)
        end
        button.value = option.value
        button.text = option.text
        button:SetScript("OnClick", H.safe(function(self)
            if get() ~= self.value then
                set(self.value)
                H.afterSet(variable)
            end
        end))
        row.buttons[index] = button
    end
    if type(desc) == "string" then
        row:EnableMouse(true)
        H.withTooltip(row, label, desc)
    end
    local widget = { kind = "choice", row = row, buttons = row.buttons, variable = variable }
    widget.refresh = function()
        local value = get()
        local currentText
        for index = 1, #row.buttons do
            local button = row.buttons[index]
            local active = button.value == value
            if active then
                button.mark:Show()
                currentText = button.text
            else
                button.mark:Hide()
            end
            button.isActive = active
            if not button.iconMode then
                H.labelColor(button, active and H.COLOR_GOLD or H.COLOR_TEXT)
            end
        end
        if iconMode and currentText then
            row.current:SetText(currentText)
        else
            row.current:SetText("")
        end
    end
    local height = iconMode and H.ICON_CHOICE_HEIGHT or H.CHOICE_HEIGHT
    local buttonHeight = iconMode and H.ICON_BUTTON or 26
    local function plan(width)
        local count = #row.buttons
        local avail = math.max(40, width - 8)
        local buttonWidth = H.ICON_BUTTON
        if not iconMode then
            local longest = 0
            for index = 1, count do
                longest = math.max(longest, H.buttonTextWidth(row.buttons[index]) or 0)
            end
            buttonWidth = math.max(H.CHOICE_WIDTH, math.ceil(longest + H.FIT_PAD))
            buttonWidth = math.min(buttonWidth, avail)
        end
        local perRow = math.max(1, math.floor((avail + H.CHOICE_GAP) / (buttonWidth + H.CHOICE_GAP)))
        perRow = math.max(1, math.min(perRow, count))
        local lines = math.max(1, math.ceil(count / perRow))
        return buttonWidth, perRow, lines
    end
    H.add(stack, row, height, function(width)
        local buttonWidth, perRow, lines = plan(width)
        local labelRoom = width - 8 - (iconMode and 200 or 0)
        H.oneLine(row.label, labelRoom)
        H.fitText(row.label, labelRoom, H.FIT_MIN, nil, type(desc) ~= "string" and row or nil)
        for index = 1, #row.buttons do
            local button = row.buttons[index]
            local column = (index - 1) % perRow
            local line = math.floor((index - 1) / perRow)
            button:ClearAllPoints()
            button:SetPoint("TOPLEFT", row, "TOPLEFT", 6 + column * (buttonWidth + H.CHOICE_GAP),
                -26 - line * (buttonHeight + H.CHOICE_GAP))
            if not iconMode then
                button:SetSize(buttonWidth, buttonHeight)
                H.fitButton(button, buttonWidth, buttonHeight)
            end
        end
        widget.perRow, widget.lines, widget.buttonWidth = perRow, lines, buttonWidth
    end, function(width)
        local _, _, lines = plan(width)
        return height + (lines - 1) * (buttonHeight + H.CHOICE_GAP)
    end)
    return H.addWidget(widget)
end

function H.stepChoice(stack, label, options, get, set, variable, desc, preview)
    local row = CreateFrame("Frame", nil, stack.child)
    row.label = H.text(row, H.FONT_LABEL)
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 4, -4)
    row.label:SetText(label)
    row.prev = H.stdButton(row, H.STEP_BUTTON, 26, "<")
    row.next = H.stdButton(row, H.STEP_BUTTON, 26, ">")
    row.value = H.text(row, H.FONT_VALUE)
    if type(preview) == "function" then
        row.preview = H.stdButton(row, H.PREVIEW_BUTTON, 26, L.SOUND_PREVIEW)
        row.preview:SetScript("OnClick", H.safe(function()
            preview()
        end))
    end
    local function step(delta)
        local list = H.optionList(options)
        local count = #list
        if count == 0 then
            return
        end
        local current = get()
        local position = 1
        for index = 1, count do
            if list[index].value == current then
                position = index
            end
        end
        position = (position - 1 + delta) % count + 1
        local value = list[position].value
        if value ~= current then
            set(value)
            H.afterSet(variable)
        end
    end
    row.prev:SetScript("OnClick", H.safe(function()
        step(-1)
    end))
    row.next:SetScript("OnClick", H.safe(function()
        step(1)
    end))
    if type(desc) == "string" then
        row:EnableMouse(true)
        H.withTooltip(row, label, desc)
    end
    local widget = { kind = "choice", stepper = true, row = row, buttons = {}, variable = variable,
        prev = row.prev, next = row.next, previewButton = row.preview }
    widget.refresh = function()
        local list = H.optionList(options)
        local value = get()
        local text = tostring(value)
        for index = 1, #list do
            if list[index].value == value then
                text = list[index].text
            end
        end
        row.value:SetText(text)
        widget.text = text
        if row.valueWidth then
            H.fitText(row.value, row.valueWidth, H.FIT_MIN, nil, row)
        end
    end
    local function longestValue()
        local list = H.optionList(options)
        local saved = H.fullText(row.value)
        H.restoreFont(row.value)
        local longest = 0
        for index = 1, #list do
            local text = list[index].text
            if type(text) == "string" and pcall(row.value.SetText, row.value, text) then
                longest = math.max(longest, H.textWidth(row.value) or 0)
            end
        end
        if saved then
            pcall(row.value.SetText, row.value, saved)
            row.value.fitShown = saved
        end
        return longest
    end
    H.add(stack, row, H.CHOICE_HEIGHT, function(width)
        local limit = width - 2 * H.STEP_BUTTON - (row.preview and H.PREVIEW_BUTTON + 12 or 0) - 40
        local valueWidth = math.max(80, math.min(math.max(H.STEP_VALUE, math.ceil(longestValue() + 16)), limit))
        row.valueWidth = valueWidth
        widget.valueWidth = valueWidth
        H.oneLine(row.label, width - 8)
        H.fitText(row.label, width - 8, H.FIT_MIN, nil, type(desc) ~= "string" and row or nil)
        row.prev:ClearAllPoints()
        row.prev:SetPoint("TOPLEFT", row, "TOPLEFT", 6, -26)
        row.value:ClearAllPoints()
        row.value:SetPoint("LEFT", row.prev, "RIGHT", 8, 0)
        H.oneLine(row.value, valueWidth, "CENTER")
        H.fitText(row.value, valueWidth, H.FIT_MIN, nil, row)
        row.next:ClearAllPoints()
        row.next:SetPoint("LEFT", row.prev, "RIGHT", valueWidth + 16, 0)
        if row.preview then
            row.preview:ClearAllPoints()
            row.preview:SetPoint("LEFT", row.next, "RIGHT", 12, 0)
            H.fitButton(row.preview, H.PREVIEW_BUTTON, 26)
        end
    end)
    return H.addWidget(widget)
end

function H.button(stack, text, onClick, width)
    local row = CreateFrame("Frame", nil, stack.child)
    local button = H.stdButton(row, width or 240, 28, text)
    button:SetPoint("LEFT", row, "LEFT", 4, 0)
    button:SetScript("OnClick", H.safe(onClick))
    row.button = button
    H.add(stack, row, H.BUTTON_HEIGHT, function()
        H.fitButton(button, width or 240, 28)
    end)
    return button
end

function H.buttonRow(stack, list, height)
    local row = CreateFrame("Frame", nil, stack.child)
    row.buttons = {}
    for index = 1, #list do
        local button = H.stdButton(row, 160, (height or H.BIG_BUTTON) - 6, list[index].text)
        button:SetScript("OnClick", H.safe(list[index].click))
        row.buttons[index] = button
    end
    H.add(stack, row, height or H.BIG_BUTTON, function(width)
        local count = #row.buttons
        if count == 0 then
            return
        end
        local buttonWidth = math.floor((width - 8 - (count - 1) * H.GAP) / count)
        for index = 1, count do
            local button = row.buttons[index]
            button:ClearAllPoints()
            button:SetPoint("LEFT", row, "LEFT", 4 + (index - 1) * (buttonWidth + H.GAP), 0)
            button:SetSize(buttonWidth, (height or H.BIG_BUTTON) - 6)
            H.fitButton(button, buttonWidth, (height or H.BIG_BUTTON) - 6)
        end
    end)
    return row.buttons
end

function H.note(stack, text, fonts)
    local row = CreateFrame("Frame", nil, stack.child)
    row.text = H.text(row, fonts or H.FONT_SMALL)
    row.text:SetPoint("TOPLEFT", row, "TOPLEFT", 4, -2)
    row.text:SetText(text)
    H.add(stack, row, 20, nil, function(width)
        H.wrapText(row.text, width - 8)
        local height = H.numberOrNil(H.pcallValue(row.text.GetStringHeight, row.text)) or 14
        return math.max(18, math.ceil(height) + 6)
    end)
    return row
end

function H.custom(stack, frame, height, layout, measure)
    return H.add(stack, frame, height, layout, measure)
end

function H.registry()
    local list = ns.settingsRegistry
    if (type(list) ~= "table" or #list == 0) and type(ns.buildSettings) == "function" then
        pcall(ns.buildSettings)
        list = ns.settingsRegistry
    end
    if type(list) ~= "table" then
        return H.EMPTY
    end
    return list
end

function H.entry(variable)
    local list = H.registry()
    for index = 1, #list do
        if list[index].var == variable then
            return list[index]
        end
    end
    return nil
end

function H.homeOf(entry)
    return H.HOME_BY_VAR[entry.var] or H.HOME_BY_PAGE[entry.page] or "settings"
end

function H.entriesFor(home, filter)
    local out = {}
    local list = H.registry()
    for index = 1, #list do
        local entry = list[index]
        if H.homeOf(entry) == home and (not filter or filter(entry)) then
            out[#out + 1] = entry
        end
    end
    return out
end

function H.entryLabel(entry)
    if type(entry.labelKey) == "string" then
        return L[entry.labelKey]
    end
    return entry.label
end

function H.entryTip(entry)
    if type(entry.tipKey) == "string" then
        return L[entry.tipKey]
    end
    return entry.tip
end

function H.addEntry(stack, entry, collect)
    if type(entry) ~= "table" then
        return nil
    end
    local widget
    if entry.kind == "bool" then
        widget = H.switch(stack, H.entryLabel(entry), H.entryTip(entry), entry.get, entry.set, entry.var)
    elseif entry.kind == "number" then
        widget = H.slider(stack, H.entryLabel(entry), entry.min or 0, entry.max or 100, entry.step or 1,
            entry.get, entry.set, entry.format, entry.var, H.entryTip(entry))
    elseif entry.kind == "choice" and entry.stepper then
        widget = H.stepChoice(stack, H.entryLabel(entry), entry.options, entry.get, entry.set, entry.var,
            H.entryTip(entry), entry.preview)
    elseif entry.kind == "choice" then
        widget = H.choice(stack, H.entryLabel(entry), entry.options, entry.get, entry.set, entry.var,
            H.entryTip(entry))
    end
    if widget then
        widget.collect = collect and true or false
        if not collect then
            H.placements[#H.placements + 1] = { var = entry.var, page = H.buildingPage, section = stack.sectionTitle,
                stack = stack, item = H.itemOf(stack, widget.row) }
        end
    end
    return widget
end

function H.itemOf(stack, frame)
    local items = stack.items
    for index = #items, 1, -1 do
        if items[index].frame == frame then
            return items[index]
        end
    end
    return nil
end

function H.addEntries(stack, list, collect)
    for index = 1, #list do
        H.addEntry(stack, list[index], collect)
    end
end


function H.worldMapShown()
    local frame = WorldMapFrame
    if type(frame) ~= "table" or type(frame.IsShown) ~= "function" then
        return false
    end
    local ok, shown = pcall(frame.IsShown, frame)
    if not ok or ns.isSecret(shown) then
        return false
    end
    return shown == true
end

function H.openWorldMap()
    local guarded = type(ns.gamepadSafe) == "function" and ns.gamepadSafe()
    if not guarded and type(ns.gamepadCursorPending) == "function" and ns.gamepadCursorPending() then
        guarded = true
    end
    if guarded then
        if H.worldMapShown() then
            return true
        end
        if ns.openWorldMapSafe(nil) then
            return true
        end
        H.say(L.GAMEPAD_MAP_HINT)
        return false
    end
    if type(ToggleWorldMap) == "function" then
        if pcall(ToggleWorldMap) then
            return true
        end
    end
    if type(ShowUIPanel) == "function" and type(WorldMapFrame) == "table" then
        return pcall(ShowUIPanel, WorldMapFrame) == true
    end
    H.say(L.HUB_MAP_UNAVAILABLE)
    return false
end

function H.openGameOptions()
    if type(ns.openOptions) == "function" then
        pcall(ns.openOptions)
    end
end


function H.buildLegend(stack)
    local block = CreateFrame("Frame", nil, stack.child)
    local textures = type(ns.flightTextures) == "table" and ns.flightTextures or H.EMPTY
    local rows = {
        { texture = textures.known, text = L.FLIGHT_TIP_KNOWN },
        { texture = textures.undiscovered, text = L.FLIGHT_TIP_UNDISCOVERED },
        { texture = textures.unknown, text = L.FLIGHT_TIP_UNKNOWN },
        { texture = textures.other, text = L.HUB_LEGEND_OTHER },
    }
    block.rows = {}
    for index = 1, #rows do
        local icon = block:CreateTexture(nil, "ARTWORK")
        icon:SetSize(20, 20)
        icon:SetPoint("TOPLEFT", block, "TOPLEFT", 6, -(index - 1) * H.LEGEND_ROW - 2)
        H.setIcon(icon, { rows[index].texture })
        local label = H.text(block, H.FONT_LABEL)
        label:SetPoint("LEFT", icon, "RIGHT", 10, 0)
        label:SetText(rows[index].text)
        block.rows[index] = { icon = icon, label = label }
    end
    H.custom(stack, block, #rows * H.LEGEND_ROW)
    return block
end

function H.buildMap(stack)
    H.section(stack, L.OPT_PAGE_FLIGHT)
    H.addEntries(stack, H.entriesFor("map", function(entry)
        return not H.MAP_OWN_VARS[entry.var]
    end), false)
    if type(ns.flightTimes) == "table" then
        H.button(stack, L.FT_HUB_PREVIEW, H.flightTimerPreview)
        H.button(stack, L.FT_HUB_RESET, H.flightTimerReset)
        H.note(stack, L.FT_HUB_NOTE)
    end
    H.button(stack, L.HUB_WORLD_MAP, H.openWorldMap)
    local zoomEntries = H.entryList(H.MAPZOOM_VARS)
    if #zoomEntries > 0 then
        H.section(stack, L.HUB_SECTION_MAPZOOM)
        H.addEntries(stack, zoomEntries, false)
        H.note(stack, L.HUB_MAPZOOM_NOTE)
    end
    local switchEntry = H.entry("BMAPS_AUTOSWITCH")
    if switchEntry then
        H.section(stack, L.HUB_SECTION_SWITCH)
        H.addEntry(stack, switchEntry, false)
        H.note(stack, L.HUB_SWITCH_NOTE)
    end
    local resizeEntries = H.entryList(H.MAPWINDOW_VARS)
    if #resizeEntries > 0 then
        H.section(stack, L.HUB_SECTION_MAPWINDOW)
        H.addEntries(stack, resizeEntries, false)
        H.button(stack, L.MAPSCALE_RESET, H.resetMapScale)
        H.note(stack, L.HUB_MAPWINDOW_NOTE)
        H.buildMapScaleForeign(stack)
    end
    local terrainEntry = H.entry("BMAPS_TERRAIN")
    if terrainEntry then
        H.section(stack, L.HUB_SECTION_TERRAIN)
        H.addEntries(stack, H.entryList(H.TERRAIN_VARS), false)
        H.note(stack, L.HUB_TERRAIN_NOTE)
    end
    H.buildCaves(stack)
    H.section(stack, L.HUB_MAP_LEGEND)
    H.buildLegend(stack)
    H.note(stack, L.FLIGHT_UNKNOWN_HINT)
end

function H.flightTimerPreview()
    local flightTimes = ns.flightTimes
    if type(flightTimes) == "table" and type(flightTimes.preview) == "function" then
        flightTimes.preview()
    end
end

function H.flightTimerReset()
    local flightTimes = ns.flightTimes
    if type(flightTimes) == "table" and type(flightTimes.resetPosition) == "function" then
        flightTimes.resetPosition()
    end
end

function H.mapScaleForeign()
    local resize = ns.mapResize
    if type(resize) ~= "table" or type(resize.foreignOwnerCached) ~= "function" then
        return nil
    end
    local ok, owner = pcall(resize.foreignOwnerCached)
    if not ok or type(owner) ~= "string" then
        return nil
    end
    return owner
end

function H.buildMapScaleForeign(stack)
    local owner = H.mapScaleForeign()
    local row = H.note(stack, owner and string.format(L.MAPSCALE_FOREIGN, owner) or "")
    local item = stack.items[#stack.items]
    item.hidden = owner == nil
    H.addWidget({ refresh = function()
        local current = H.mapScaleForeign()
        if current then
            row.text:SetText(string.format(L.MAPSCALE_FOREIGN, current))
        end
        local hidden = current == nil
        if item.hidden ~= hidden then
            item.hidden = hidden
            H.relayoutStack(stack)
        end
    end })
end

function H.resetMapScale()
    local resize = ns.mapResize
    if type(resize) == "table" and type(resize.reset) == "function" then
        resize.reset()
    end
end

function H.entryList(vars)
    local out = {}
    for index = 1, #vars do
        local entry = H.entry(vars[index])
        if entry then
            out[#out + 1] = entry
        end
    end
    return out
end

function H.symbolTarget(mode, entry)
    if mode == "on" then
        return true
    elseif mode == "off" then
        return false
    end
    return entry.default == true
end

function H.setAllSymbols(mode)
    local message = H.SYMBOL_MESSAGES[mode]
    if not message then
        return false
    end
    H.batching = true
    for groupIndex = 1, #H.SYMBOL_GROUPS do
        local vars = H.SYMBOL_GROUPS[groupIndex].vars
        for index = 1, #vars do
            local entry = H.entry(vars[index])
            if type(entry) == "table" and entry.kind == "bool" and type(entry.get) == "function"
                and type(entry.set) == "function" then
                local value = H.symbolTarget(mode, entry)
                local ok, current = pcall(entry.get)
                if not ok or (current == true) ~= value then
                    local done, err = pcall(entry.set, value)
                    if not done then
                        H.fail(err)
                    end
                end
            end
        end
    end
    H.batching = false
    if H.isShown() then
        H.refreshAll()
    end
    H.say(L[message])
    return true
end

function H.buildSymbols(stack)
    H.note(stack, L.HUB_SYMBOLS_INTRO, H.FONT_LABEL)
    H.buttonRow(stack, {
        { text = L.HUB_SYMBOLS_ALL_ON, click = function() H.setAllSymbols("on") end },
        { text = L.HUB_SYMBOLS_ALL_OFF, click = function() H.setAllSymbols("off") end },
        { text = L.HUB_SYMBOLS_DEFAULT, click = function() H.setAllSymbols("default") end },
    })
    for index = 1, #H.SYMBOL_GROUPS do
        local group = H.SYMBOL_GROUPS[index]
        local list = H.entryList(group.vars)
        if #list > 0 then
            H.section(stack, L[group.title])
            H.addEntries(stack, list, false)
        end
    end
    H.note(stack, L.HUB_SYMBOLS_NOTE)
end

function H.clearWaypoint()
    local waypoints = ns.waypoints
    if type(waypoints) == "table" and type(waypoints.clear) == "function" then
        waypoints.clear()
    end
end

function H.shareWaypoint()
    local waypoints = ns.waypoints
    if type(waypoints) == "table" and type(waypoints.shareNow) == "function" then
        waypoints.shareNow()
    end
end

function H.chooseWaypoints()
    local waypoints = ns.waypoints
    if type(waypoints) == "table" and type(waypoints.choiceOpen) == "function" then
        waypoints.choiceOpen()
    end
end

function H.buildCaves(stack)
    local list = H.entryList(H.CAVE_VARS)
    if #list == 0 then
        return
    end
    H.section(stack, L.HUB_SECTION_CAVES)
    H.addEntries(stack, list, false)
    H.note(stack, L.HUB_CAVES_NOTE)
    local caves = ns.caveMaps
    local data = L.CAVES_NO_DATA
    if type(caves) == "table" and type(caves.dataText) == "function" then
        data = H.pcallValue(caves.dataText) or data
    end
    H.note(stack, string.format(L.HUB_CAVES_DATA, data))
end

function H.buildWaypoints(stack)
    local list = H.entryList(H.WAY_VARS)
    if #list == 0 then
        return
    end
    H.section(stack, L.HUB_SECTION_WAYPOINTS)
    H.addEntries(stack, list, false)
    H.note(stack, L.HUB_WAY_NOTE)
    H.note(stack, L.HUB_WAY_SHARE_NOTE)
    H.note(stack, L.HUB_WAY_FLOAT_NOTE)
    H.note(stack, L.HUB_WAY_PING_NOTE)
    H.note(stack, L.HUB_WAY_NATIVE_NOTE)
    H.button(stack, L.HUB_WAY_CLEAR, H.clearWaypoint)
    H.button(stack, L.HUB_WAY_SHARE, H.shareWaypoint)
    H.button(stack, L.HUB_WAY_CHOOSE, H.chooseWaypoints)
end

function H.buildRoute(stack)
    local list = H.entryList(H.ROUTE_VARS)
    if #list == 0 then
        return
    end
    H.section(stack, L.HUB_SECTION_ROUTE)
    H.addEntries(stack, list, false)
    H.note(stack, L.HUB_ROUTE_NOTE)
end

function H.buildMapPoints(stack)
    local list = H.entryList(H.POI_VARS)
    if #list == 0 then
        return
    end
    H.section(stack, L.HUB_SECTION_POI)
    H.addEntries(stack, list, false)
    H.note(stack, L.HUB_POI_NOTE)
    local poi = ns.mapPOI
    local data = L.POI_NO_DATA
    if type(poi) == "table" and type(poi.dataText) == "function" then
        data = H.pcallValue(poi.dataText) or data
    end
    H.note(stack, string.format(L.HUB_POI_DATA, data))
end

function H.openInstanceMaps()
    local maps = ns.instanceMaps
    if type(maps) ~= "table" or type(maps.open) ~= "function" then
        H.say(L.INST_UNAVAILABLE)
        return
    end
    maps.open()
end

function H.exportBosses()
    local maps = ns.instanceMaps
    if type(maps) ~= "table" or type(maps.export) ~= "function" then
        H.say(L.INST_UNAVAILABLE)
        return
    end
    maps.export()
end

function H.buildInstanceMaps(stack)
    H.section(stack, L.HUB_SECTION_INSTMAPS)
    H.note(stack, L.HUB_INSTMAPS_NOTE)
    H.button(stack, L.HUB_INSTMAPS_OPEN, H.openInstanceMaps)
    H.switch(stack, L.INST_OPT_ACCEPT, L.INST_OPT_ACCEPT_TIP, function()
        return H.db().instanceNotesAccept ~= false
    end, function(value)
        local db = H.db()
        if db ~= H.EMPTY then
            db.instanceNotesAccept = value and true or false
        end
    end)
    local list = H.entryList(H.INSTANCE_VARS)
    if #list > 0 then
        H.addEntries(stack, list, false)
    end
    H.buildQuestSearch(stack)
    H.note(stack, L.HUB_INSTMAPS_LEARN_NOTE)
    H.button(stack, L.HUB_INSTMAPS_EXPORT, H.exportBosses)
    local maps = ns.instanceMaps
    local data = L.INST_NO_DATA
    if type(maps) == "table" and type(maps.dataText) == "function" then
        data = H.pcallValue(maps.dataText) or data
    end
    H.note(stack, string.format(L.HUB_POI_DATA, data))
end

H.QSEARCH_BOX = 30
H.QSEARCH_ROW = 20
H.QSEARCH_MAX = 10
H.QSEARCH_CLEAR = 110

function H.questFinder()
    local finder = ns.questFinder
    if type(finder) ~= "table" or type(finder.search) ~= "function" then
        return nil
    end
    return finder
end

function H.questRow(block, index)
    local row = block.rows[index]
    if row then
        return row
    end
    row = CreateFrame("Button", nil, block)
    row:SetHeight(H.QSEARCH_ROW)
    local hover = row:CreateTexture(nil, "HIGHLIGHT")
    hover:SetAllPoints(row)
    hover:SetColorTexture(H.COLOR_HOVER[1], H.COLOR_HOVER[2], H.COLOR_HOVER[3], H.COLOR_HOVER[4])
    row.label = H.text(row, H.FONT_SMALL)
    row.label:SetPoint("LEFT", row, "LEFT", 6, 0)
    row.label:SetPoint("RIGHT", row, "RIGHT", -6, 0)
    row.label:SetJustifyH("LEFT")
    H.try(row.label, "SetWordWrap", false)
    H.try(row.label, "SetMaxLines", 1)
    row:SetScript("OnClick", H.safe(function(self)
        local finder = H.questFinder()
        if finder and self.questID then
            finder.show(self.questID)
        end
    end))
    if block.stack then
        H.scrollRow(block.stack.handle, row)
    end
    block.rows[index] = row
    return row
end

function H.questSearchUpdate(block)
    local finder = H.questFinder()
    if not finder then
        return
    end
    local list, needle = finder.search(H.boxText(block.box))
    block.results = list
    block.searched = needle ~= nil
    local shown = math.min(#list, H.QSEARCH_MAX)
    for index = 1, shown do
        local item = list[index]
        local row = H.questRow(block, index)
        row.questID = item.id
        row.label:SetText(finder.resultText(item))
        local color = item.showable and H.COLOR_TEXT or H.COLOR_DIM
        row.label:SetTextColor(color[1], color[2], color[3])
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", block, "TOPLEFT", 0, -H.QSEARCH_BOX - (index - 1) * H.QSEARCH_ROW)
        row:SetPoint("TOPRIGHT", block, "TOPRIGHT", 0, -H.QSEARCH_BOX - (index - 1) * H.QSEARCH_ROW)
        row:Show()
    end
    for index = shown + 1, #block.rows do
        block.rows[index].questID = nil
        block.rows[index]:Hide()
    end
    local status = nil
    if block.searched and #list == 0 then
        status = L.QFIND_NO_HITS
    elseif #list > shown then
        status = string.format(L.QFIND_MORE, #list - shown)
    end
    block.statusText = status
    block.status:ClearAllPoints()
    block.status:SetPoint("TOPLEFT", block, "TOPLEFT", 6, -H.QSEARCH_BOX - shown * H.QSEARCH_ROW - 3)
    if status then
        block.status:SetText(status)
        block.status:Show()
    else
        block.status:SetText("")
        block.status:Hide()
    end
    block.shownRows = shown
    H.questClearState(block)
    if block.stack then
        H.relayoutStack(block.stack)
    end
end

function H.questClearState(block)
    local finder = H.questFinder()
    local active = finder ~= nil and finder.target() ~= nil
    if active then
        block.clear:Show()
    else
        block.clear:Hide()
    end
end

function H.questSearchHeight(block)
    local height = H.QSEARCH_BOX + (block.shownRows or 0) * H.QSEARCH_ROW
    if block.statusText then
        height = height + H.QSEARCH_ROW
    end
    return height
end

function H.buildQuestSearch(stack)
    if not H.questFinder() then
        return
    end
    H.section(stack, L.QFIND_HUB_SECTION)
    H.note(stack, L.QFIND_HUB_NOTE)
    local block = CreateFrame("Frame", nil, stack.child)
    block.rows = {}
    block.stack = stack
    local box = H.stdInput(block, 40)
    box:SetHeight(24)
    block.box = box
    local clear = H.stdButton(block, H.QSEARCH_CLEAR, 24, L.QFIND_CLEAR_X)
    clear:SetPoint("TOPRIGHT", block, "TOPRIGHT", -4, -2)
    clear:SetScript("OnClick", H.safe(function()
        local finder = H.questFinder()
        if finder then
            finder.clear("user")
        end
        H.questClearState(block)
    end))
    block.clear = clear
    block.status = H.text(block, H.FONT_DESC)
    block.status:Hide()
    H.hookOrSet(box, "OnTextChanged", H.safe(function()
        H.questSearchUpdate(block)
    end))
    H.placeholder(box, L.QFIND_PLACEHOLDER)
    H.hookOrSet(box, "OnEscapePressed", H.safe(function(self)
        self:ClearFocus()
    end))
    H.hookOrSet(box, "OnEnterPressed", H.safe(function(self)
        self:ClearFocus()
    end))
    H.questBlock = block
    H.custom(stack, block, H.QSEARCH_BOX, function(width)
        box:ClearAllPoints()
        box:SetPoint("TOPLEFT", block, "TOPLEFT", box.templated and 10 or 4, -2)
        box:SetPoint("TOPRIGHT", block, "TOPRIGHT", -(H.QSEARCH_CLEAR + 12), -2)
        H.questClearState(block)
    end, function()
        return H.questSearchHeight(block)
    end)
end

function H.questFinderChanged()
    local block = H.questBlock
    if block and block.clear then
        H.questClearState(block)
    end
end

function H.resetPassages()
    local passages = ns.passages
    if type(passages) == "table" and type(passages.reset) == "function" then
        passages.reset()
    end
end

function H.buildPassages(stack)
    local list = H.entryList(H.PASSAGE_VARS)
    if #list == 0 then
        return
    end
    H.section(stack, L.HUB_SECTION_PASSAGES)
    H.addEntries(stack, list, false)
    H.button(stack, L.HUB_PASSAGES_RESET, H.resetPassages)
    H.note(stack, L.HUB_PASSAGES_NOTE)
    local passages = ns.passages
    local data = L.PASS_NO_DATA
    if type(passages) == "table" and type(passages.dataText) == "function" then
        data = H.pcallValue(passages.dataText) or data
    end
    H.note(stack, string.format(L.HUB_POI_DATA, data))
end


function H.buildWaypointPage(stack)
    if type(ns.waypoints) ~= "table" then
        H.note(stack, L.WAY_UNAVAILABLE, H.FONT_LABEL)
        return
    end
    H.buildWaypoints(stack)
    H.buildRoute(stack)
end

function H.buildPointsPage(stack)
    if type(ns.mapPOI) ~= "table" then
        H.note(stack, L.POI_UNAVAILABLE, H.FONT_LABEL)
        return
    end
    H.buildMapPoints(stack)
end

function H.buildPassagesPage(stack)
    if type(ns.passages) ~= "table" then
        H.note(stack, L.PASS_UNAVAILABLE, H.FONT_LABEL)
        return
    end
    H.buildPassages(stack)
end

function H.buildStartHead(stack)
    local head = CreateFrame("Frame", nil, stack.child)
    head.title = H.text(head, H.FONT_HUGE)
    head.title:SetPoint("TOPLEFT", head, "TOPLEFT", 4, -4)
    head.sub = H.text(head, H.FONT_LABEL)
    head.sub:SetPoint("TOPLEFT", head, "TOPLEFT", 4, -34)
    H.custom(stack, head, H.HEAD_HEIGHT, function(width)
        H.oneLine(head.title, width - 8)
        H.oneLine(head.sub, width - 8)
        H.fitText(head.title, width - 8, H.FIT_MIN, nil, head)
        H.fitText(head.sub, width - 8, H.FIT_MIN, nil, head)
    end)
    local widget = { kind = "head", row = head }
    widget.refresh = function()
        head.title:SetText(L.HUB_TITLE)
        local number = H.version()
        if number then
            head.sub:SetText(string.format(L.HUB_START_VERSION, number))
        else
            head.sub:SetText(L.HUB_START_SUB)
        end
    end
    H.startHead = widget
    return H.addWidget(widget)
end

function H.buildCommands(stack)
    H.section(stack, L.HUB_SECTION_COMMANDS)
    for index = 1, #H.COMMAND_KEYS do
        H.note(stack, L[H.COMMAND_KEYS[index]])
    end
end

function H.buildStart(stack)
    H.buildStartHead(stack)
    H.note(stack, L.HUB_START_INTRO, H.FONT_LABEL)
    H.buttonRow(stack, {
        { text = L.HUB_WORLD_MAP, click = H.openWorldMap },
        { text = L.HUB_INSTMAPS_OPEN, click = H.openInstanceMaps },
        { text = L.HUB_PAGE_SETTINGS, click = function() H.show("settings") end },
    })
    H.buildCommands(stack)
    H.buildErrorLog(stack, false)
end

function H.reload()
    if type(C_UI) == "table" and type(C_UI.Reload) == "function" then
        if pcall(C_UI.Reload) then
            return
        end
    end
    if type(ReloadUI) == "function" then
        pcall(ReloadUI)
    end
end

function H.errorLogModule()
    local module = ns.errorLog
    if type(module) == "table" and type(module.count) == "function" then
        return module
    end
    return nil
end

function H.errorCountText()
    local module = H.errorLogModule()
    if not module then
        return L.ERR_UNAVAILABLE
    end
    local ok, total, dropped = pcall(module.count)
    if not ok or type(total) ~= "number" then
        return L.ERR_UNAVAILABLE
    end
    return string.format(L.ERR_COUNT, total, type(dropped) == "number" and dropped or 0)
end

function H.openErrors()
    local module = H.errorLogModule()
    if module and type(module.show) == "function" then
        pcall(module.show)
    else
        H.say(L.ERR_UNAVAILABLE)
    end
end

function H.errorLogChanged()
    local row = H.errorCountRow
    if row and H.isShown() then
        pcall(row.text.SetText, row.text, H.errorCountText())
    end
end

function H.buildErrorLog(stack, withSwitch)
    if not H.errorLogModule() then
        return
    end
    H.section(stack, L.ERR_SECTION)
    local entry = withSwitch and H.entry("BMAPS_ERRORLOG") or nil
    if entry then
        H.addEntry(stack, entry, false)
    end
    local row = H.note(stack, H.errorCountText(), H.FONT_LABEL)
    if not withSwitch or not H.errorCountRow then
        H.errorCountRow = row
    end
    H.addWidget({ refresh = function()
        row.text:SetText(H.errorCountText())
    end })
    H.button(stack, L.ERR_SHOW, H.openErrors, 300)
    H.note(stack, L.ERR_HUB_HINT)
end

function H.buildSettings(stack)
    H.note(stack, L.HUB_SETTINGS_INTRO, H.FONT_LABEL)
    local language = H.entry("BMAPS_LANGUAGE")
    if language then
        H.section(stack, L.OPT_SECTION_LANGUAGE)
        H.addEntry(stack, language, false)
        H.note(stack, L.LANG_RELOAD_HINT)
        H.languageReload = H.button(stack, L.LANG_RELOAD, H.reload, 240)
    end
    local rest = H.entriesFor("settings", function(entry)
        return entry.var ~= "BMAPS_LANGUAGE" and entry.var ~= "BMAPS_ERRORLOG"
    end)
    local known = {}
    for index = 1, #H.SETTINGS_GROUPS do
        local group = H.SETTINGS_GROUPS[index]
        known[group.page] = true
        local list = {}
        for position = 1, #rest do
            if rest[position].page == group.page then
                list[#list + 1] = rest[position]
            end
        end
        if #list > 0 then
            H.section(stack, L[group.title])
            H.addEntries(stack, list, false)
        end
    end
    local other = {}
    for index = 1, #rest do
        if not known[rest[index].page] then
            other[#other + 1] = rest[index]
        end
    end
    if #other > 0 then
        H.section(stack, L.HUB_SECTION_OTHER)
        H.addEntries(stack, other, false)
    end
    H.buildErrorLog(stack, true)
    H.section(stack, L.HUB_SECTION_GAME_MENU)
    H.button(stack, L.HUB_GAME_OPTIONS_OPEN, H.openGameOptions, 300)
end

function H.stackPage(key, order, builder, extra)
    local spec = { order = order, icon = H.PAGE_ICONS[key] }
    spec.build = function(container)
        local stack = H.scrollPage(container)
        H.stacks[key] = stack
        builder(stack)
    end
    spec.layout = function(width, height)
        local stack = H.stacks[key]
        if stack then
            H.layoutStack(stack, width, height)
        end
    end
    spec.hide = function()
        H.hideTooltip()
    end
    if type(extra) == "table" then
        for field, value in pairs(extra) do
            spec[field] = value
        end
    end
    H.registerPage(key, spec)
end


H.stackPage("start", 1, function(stack)
    H.buildStart(stack)
end)
H.stackPage("map", 2, function(stack)
    H.buildMap(stack)
end)
H.stackPage("symbols", 3, function(stack)
    H.buildSymbols(stack)
end)
H.stackPage("waypoints", 4, function(stack)
    H.buildWaypointPage(stack)
end)
H.stackPage("points", 5, function(stack)
    H.buildPointsPage(stack)
end)
H.stackPage("passages", 6, function(stack)
    H.buildPassagesPage(stack)
end)
H.stackPage("instances", 7, function(stack)
    H.buildInstanceMaps(stack)
end)
H.stackPage("settings", 8, function(stack)
    H.buildSettings(stack)
end)

function H.bindingTexts()
    local texts = {
        BINDING_HEADER_BETTERMAPS = L.BINDING_HEADER,
        BINDING_NAME_BETTERMAPS_SCROLL_UP = L.BINDING_SCROLL_UP,
        BINDING_NAME_BETTERMAPS_SCROLL_DOWN = L.BINDING_SCROLL_DOWN,
        BINDING_NAME_BETTERMAPS_PAGE_UP = L.BINDING_PAGE_UP,
        BINDING_NAME_BETTERMAPS_PAGE_DOWN = L.BINDING_PAGE_DOWN,
    }
    for name, text in pairs(texts) do
        if type(text) == "string" and not H.isSecret(text) then
            _G[name] = text
        end
    end
end

function H.bindingScroll(direction, pages)
    local ok, err = pcall(H.scrollKey, direction, pages)
    if not ok then
        H.fail(err)
    end
end

_G.BetterMaps_ScrollUp = function()
    H.bindingScroll(1, false)
end
_G.BetterMaps_ScrollDown = function()
    H.bindingScroll(-1, false)
end
_G.BetterMaps_PageUp = function()
    H.bindingScroll(1, true)
end
_G.BetterMaps_PageDown = function()
    H.bindingScroll(-1, true)
end

do
    local ok, err = pcall(H.bindingTexts)
    if not ok then
        H.fail(err)
    end
end
