local ADDON, ns = ...
local L = ns.L

local D = {}
ns.instanceMaps = D

D.NAME = "BetterMapsInstanceMap"
D.PREFIX = "GQHNOTE"
D.GUILD = "GUILD"
D.PROTOCOL = "1"
D.WIDTH = 900
D.HEIGHT = 640
D.MIN_WIDTH = 600
D.MIN_HEIGHT = 420
D.ZOOM_MIN = 0.5
D.ZOOM_MAX = 4
D.ZOOM_STEP = 1.25
D.ART_WIDTH = 1002
D.ART_HEIGHT = 668
D.ART_TILE = 256
D.ART_COLS = 4
D.ART_ROWS = 3
D.ADT = 1600 / 3
D.WORLD_FILL = 0.95
D.MIN_SPAN = 1
D.NEAR = 0.01
D.TEXT_BYTES = 180
D.MAX_BYTES = 255
D.NOTE_LIMIT = 300
D.SEND_GAP = 0.3
D.BURST = 10
D.BURST_PAUSE = 2
D.RETRY = 5
D.QUEUE_LIMIT = 400
D.SUMMARY_DELAY = 2
D.POSITION_GAP = 0.2
D.MARKER_SIZE = 22
D.DOT_SIZE = 10
D.HEAD_HEIGHT = 30
D.BAR_HEIGHT = 30
D.STATUS_HEIGHT = 20
D.GAP = 6
D.GRIP = 16
D.FLOOR_BUTTON = 30
D.FLOOR_WIDE = 70
D.VIEW_BUTTON = 130
D.LIST_WIDTH = 260
D.LIST_ROW = 22
D.LIST_ROWS = 16
D.MENU_WIDTH = 250
D.MENU_HEIGHT = 150
D.MAX_FLOORS = 12
D.WMO_SUBLEVEL_MAX = 7
D.SCREEN_SHARE = 0.9
D.BOSS_SIZE = 36
D.BOSS_SIZE_MIN = 12
D.BOSS_SIZE_MAX = 64
D.BOSS_SCALE_MIN = 0.7
D.BOSS_SCALE_MAX = 1.4
D.BOSS_KIND = "bosspos"
D.BOSS_KEY_BYTES = 64
D.SIDE_WIDTH = 190
D.SIDE_ROW = 28
D.SIDE_ICON = 24
D.SIDE_HEAD = 28
D.SIDE_HINT = 36
D.SIDE_MORE = 16
D.DRAG_START = 4
D.SWIPE_START = 6
D.SCROLL_PRIORITY_LIST = 30
D.SCROLL_PRIORITY_LOOT = 25
D.SCROLL_PRIORITY_SIDE = 20
D.BOSS_LIST_BYTES = 220
D.BOSS_MENU_WIDTH = 200
D.BOSS_MENU_HEIGHT = 86
D.PULSE_TIME = 1.2
D.PULSE_COUNT = 2
D.STATUS_TIME = 4
D.FOCUS_MARGIN = 20
D.SIDE_CHECK = 14
D.CHECK_ATLAS = "common-icon-checkmark"
D.CHECK_FILE = "Interface\\RaidFrame\\ReadyCheck-Ready"
D.CHECK_TEXT = "\226\156\147"
D.LEARN_MAX = 20
D.ROOM_LOG_MAX = 9999
D.LOOT_WINDOW = 90
D.KILL_GAP = 15
D.CORPSE_GAP = 15
D.LEARN_EVENTS = { "BOSS_KILL", "ENCOUNTER_END", "PLAYER_TARGET_CHANGED", "UPDATE_MOUSEOVER_UNIT",
    "LOOT_OPENED", "LOOT_READY", "CHAT_MSG_LOOT" }
D.LEARN_KIND = "bosslearn"
D.LOOT_KIND = "bossloot"
D.QUEST_KIND = "Q"
D.SHARE_KINDS = { bosslearn = true, bossloot = true, Q = true }
D.FOCUS_PULSE = 2
D.FOCUS_PULSE_COUNT = 3
D.ROUGH_ALPHA = 0.55
D.ROOM_ALPHA = 0.7
D.ROOM_EVENTS = { "ZONE_CHANGED", "ZONE_CHANGED_INDOORS" }
D.TAB_HEIGHT = 22
D.TAB_GAP = 2
D.PANEL_BOSSES = "bosses"
D.PANEL_LOOT = "loot"
D.EXTRA_SIZE = 20
D.EXTRA_SIZE_MIN = 8
D.EXTRA_SIZE_MAX = 64
D.EXTRA_LIMIT = 200
D.LOOT_PANEL = "BetterMapsLootPanel"
D.LOOT_TOP = 72
D.LOOT_ROW = 22
D.LOOT_ICON = 18
D.LOOT_FOOT = 20
D.LOOT_FACE = 36
D.LOOT_BACK = 20
D.LOOT_BACK_UP = "Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Up"
D.LOOT_BACK_DOWN = "Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Down"
D.LOOT_BACK_HIGHLIGHT = "Interface\\Buttons\\UI-Common-MouseHilight"
D.ELLIPSIS = "\226\128\166"
D.LEGEND_LINE = 12
D.LEGEND_TOP = 6
D.LEGEND_BOTTOM = 5
D.LEGEND_SHORT = 20
D.LEGEND_MIN_ROWS = 6
D.LEGEND_LIST = { { "LEGEND_KEY_LEFT", "LEGEND_BOSS" }, { "LEGEND_KEY_RIGHT", "LEGEND_ROW" },
    { "LEGEND_KEY_RIGHT", "LEGEND_MAP" }, { "LEGEND_KEY_WHEEL", "LEGEND_WHEEL" } }
D.LEGEND_LOOT = { { "LEGEND_KEY_LEFT", "LEGEND_BOSS" }, { "LEGEND_KEY_SHIFT", "LEGEND_LINK" },
    { "LEGEND_KEY_RIGHT", "LEGEND_MAP" }, { "LEGEND_KEY_WHEEL", "LEGEND_WHEEL" } }
D.LEGEND_TIPS = { "LEGEND_TIP_BOSS", "LEGEND_TIP_ROW", "LEGEND_TIP_DRAG", "LEGEND_TIP_SYMBOL", "LEGEND_TIP_MAP",
    "LEGEND_TIP_LINK", "LEGEND_TIP_WHEEL" }
D.LOOT_QUALITY_MIN = 2
D.LOOT_SLOT_ITEM = 1
D.LOOT_UNKNOWN_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"
D.EXPORT_NAME = "BetterMapsBossExport"
D.EXPORT_WIDTH = 580
D.EXPORT_HEIGHT = 440

D.LAYOUTS = {
    game = { margin = 10, top = 28 },
    classic = { margin = 16, top = 36 },
    flat = { margin = 16, top = 36 },
}
D.STYLE_NAMES = { game = true, classic = true, flat = true }
D.VIEWS = { art = true, world = true }
D.MAP_WORDS = { map = true, weltkarte = true, worldmap = true }
D.KINDS = { boss = true, quest = true, note = true }
D.KIND_LABELS = { boss = "INST_KIND_BOSS", quest = "INST_KIND_QUEST", note = "INST_KIND_NOTE" }
D.PARTY = { "party1", "party2", "party3", "party4" }
D.POINTS_OK = { TOPLEFT = true }

D.COLOR_WINDOW = { 0.09, 0.11, 0.14, 0.97 }
D.COLOR_BAR = { 0.13, 0.17, 0.22, 1 }
D.COLOR_PANEL = { 0.05, 0.05, 0.06, 0.95 }
D.COLOR_CANVAS = { 0, 0, 0, 0.85 }
D.COLOR_FIELD = { 0.16, 0.19, 0.24, 1 }
D.COLOR_BUTTON = { 0.35, 0.08, 0.06, 1 }
D.COLOR_SELECTED = { 0.35, 0.28, 0.05, 0.8 }
D.COLOR_GOLD = { 1, 0.82, 0 }
D.COLOR_GRAY = { 0.6, 0.6, 0.6 }
D.COLOR_WHITE = { 1, 1, 1 }
D.COLOR_PLAYER = { 0.1, 1, 0.1, 1 }
D.COLOR_PARTY = { 1, 0.15, 0.15, 1 }
D.COLOR_CHECK = { 0.2, 1, 0.2 }
D.COLOR_PICKED = { 1, 1, 1, 0.18 }
D.COLOR_GLOW = { 1, 0.85, 0.3 }
D.COLOR_SEEN = "ff999999"
D.QUALITY_COLORS = {
    [0] = { 0.62, 0.62, 0.62 }, [1] = { 1, 1, 1 }, [2] = { 0.12, 1, 0 }, [3] = { 0, 0.44, 0.87 },
    [4] = { 0.64, 0.21, 0.93 }, [5] = { 1, 0.5, 0 }, [6] = { 0.9, 0.8, 0.5 }, [7] = { 0, 0.8, 1 },
    [8] = { 0, 0.8, 1 },
}
D.QUALITY_CODES = { ["9d9d9d"] = 0, ["ffffff"] = 1, ["1eff00"] = 2, ["0070dd"] = 3, ["a335ee"] = 4,
    ["ff8000"] = 5, ["e6cc80"] = 6, ["00ccff"] = 7 }
D.NAME_FOLD = {
    { "ä", "ae" }, { "ö", "oe" }, { "ü", "ue" }, { "Ä", "ae" }, { "Ö", "oe" }, { "Ü", "ue" }, { "ß", "ss" },
    { "à", "a" }, { "á", "a" }, { "â", "a" }, { "ã", "a" }, { "å", "a" }, { "À", "a" }, { "Á", "a" },
    { "Â", "a" }, { "Ã", "a" }, { "Å", "a" }, { "ç", "c" }, { "Ç", "c" }, { "è", "e" }, { "é", "e" },
    { "ê", "e" }, { "ë", "e" }, { "È", "e" }, { "É", "e" }, { "Ê", "e" }, { "Ë", "e" }, { "ì", "i" },
    { "í", "i" }, { "î", "i" }, { "ï", "i" }, { "Ì", "i" }, { "Í", "i" }, { "Î", "i" }, { "Ï", "i" },
    { "ñ", "n" }, { "Ñ", "n" }, { "ò", "o" }, { "ó", "o" }, { "ô", "o" }, { "õ", "o" }, { "Ò", "o" },
    { "Ó", "o" }, { "Ô", "o" }, { "Õ", "o" }, { "ù", "u" }, { "ú", "u" }, { "û", "u" }, { "Ù", "u" },
    { "Ú", "u" }, { "Û", "u" },
}

D.DIALOG_BACKDROP = {
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 32,
    insets = { left = 11, right = 12, top = 12, bottom = 11 },
}
D.INSET_BACKDROP = {
    bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true, tileSize = 16, edgeSize = 14,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
}
D.STYLE_WINDOW = { backdrop = D.DIALOG_BACKDROP, background = { 1, 1, 1, 1 },
    border = { 1, 1, 1, 1 }, flat = D.COLOR_WINDOW }
D.STYLE_POPUP = { backdrop = D.INSET_BACKDROP, background = { 0.05, 0.05, 0.06, 0.97 },
    border = { 0.6, 0.6, 0.6, 1 }, flat = D.COLOR_PANEL }

D.HEADER_TEXTURE = { "Interface\\DialogFrame\\UI-DialogBox-Header" }
D.GRIP_UP = "Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up"
D.GRIP_DOWN = "Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down"
D.GRIP_HIGHLIGHT = "Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight"
D.DOT_TEXTURE = "Interface\\ChatFrame\\ChatFrameBackground"

D.FONT_TITLE = { "GameFontNormal", "GameFontHighlight" }
D.FONT_LARGE = { "GameFontNormalLarge", "GameFontNormal" }
D.FONT_TEXT = { "GameFontHighlight", "GameFontNormal" }
D.FONT_SMALL = { "GameFontHighlightSmall", "GameFontNormalSmall", "GameFontNormal" }
D.FONT_DIM = { "GameFontDisableSmall", "GameFontHighlightSmall", "GameFontNormal" }
D.FONT_INPUT = { "ChatFontNormal", "GameFontNormal" }

D.ICONS = {
    boss = { { atlas = "DungeonSkull" }, { file = "Interface\\TargetingFrame\\UI-TargetingFrame-Skull" },
        color = { 0.9, 0.2, 0.2 } },
    quest = { { atlas = "QuestNormal" }, { file = "Interface\\GossipFrame\\AvailableQuestIcon" },
        color = { 1, 0.82, 0 } },
    note = { { file = "Interface\\Icons\\INV_Misc_Note_01" }, { atlas = "poi-workorders" },
        color = { 0.6, 0.9, 1 } },
}

D.BOSS_RINGS = {
    { file = "Interface\\Minimap\\MiniMap-TrackingBorder", shape = "tracking" },
    { atlas = "UI-Frame-PortraitMetal", shape = "center" },
    { file = "Interface\\Common\\RingBorder", shape = "center" },
}
D.BOSS_MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
D.BOSS_SKULL = "Interface\\TargetingFrame\\UI-TargetingFrame-Skull"
D.BOSS_HIGHLIGHT = "Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight"
D.BOSS_CROP = { 0.08, 0.92, 0.08, 0.92 }
D.FONT_BOSS_NAME = { "GameFontNormal", "GameFontHighlight" }
D.FONT_BOSS_NUMBER = { "GameFontNormalSmall", "GameFontNormal" }

D.EMPTY = {}
D.ART_FAIL_SHARE = 0.5
D.ART_PATH_PREFIX = "interface\\worldmap\\"
D.JOURNAL_PREFIX = "Interface\\AddOns\\" .. tostring(ADDON) .. "\\"
D.JOURNAL_ROTATIONS = { [0] = 0, [90] = 1, [180] = 2, [270] = 3 }
D.JOURNAL_ON = { on = true, an = true, ein = true, ["1"] = true, yes = true, ja = true }
D.JOURNAL_OFF = { off = true, aus = true, ["0"] = true, no = true, nein = true }

D.window = nil
D.broken = false
D.lastError = nil
D.failures = 0
D.state = { id = nil, view = nil, floor = nil, jfloor = 1, zoom = 1, panX = 0, panY = 0 }
D.lastLayout = nil
D.drag = nil
D.pending = nil
D.listOffset = 0
D.listShown = false
D.elapsed = 0
D.iconCache = {}
D.fileCache = {}
D.listCache = nil
D.listSource = nil
D.boundsCache = setmetatable({}, { __mode = "k" })
D.floorCache = setmetatable({}, { __mode = "k" })
D.journalCache = setmetatable({}, { __mode = "k" })
D.entryIDs = setmetatable({}, { __mode = "k" })
D.bossCache = setmetatable({}, { __mode = "k" })
D.bossDrag = nil
D.bossMenuTarget = nil
D.nameShown = {}
D.selected = nil
D.pulse = nil
D.statusToken = 0
D.statusText = nil
D.checkChoice = nil
D.focusMoved = false
D.incomingBoss = {}
D.ringChoice = nil
D.maskMode = nil
D.queue = {}
D.burst = 0
D.flushPending = false
D.incoming = {}
D.summaryPending = false
D.prefixTried = false
D.prefixOK = false
D.stats = { sent = 0, received = 0, added = 0, duplicates = 0, ignored = 0, errors = 0, dropped = 0,
    bossSent = 0, bossAdded = 0, bossKept = 0, learned = 0, measureFailed = 0, learnSent = 0, learnAdded = 0,
    lootLearned = 0, lootSent = 0, lootAdded = 0, killBoss = 0, killEncounter = 0, killCorpse = 0, killByID = 0,
    roomLearned = 0, providerErrors = 0, questForwarded = 0, sighted = 0, roomsLogged = 0 }
D.info = { position = "art", tiles = 0, markers = 0, dots = 0, bosses = 0 }
D.textures = { art = {}, terrain = {}, wmo = {}, patch = {}, journal = {} }
D.markers = {}
D.dots = {}
D.floorButtons = {}
D.listRows = {}
D.bossButtons = {}
D.sideRows = {}
D.lastKill = {}
D.lootWatch = nil
D.targetSeen = {}
D.roomsLogged = {}
D.corpseSeen = {}
D.itemRequested = {}
D.lootMismatch = {}
D.loot = nil
D.lootOffset = 0
D.lootRefreshPending = false
D.learnEventsOn = false
D.exportFrame = nil
D.roomCache = setmetatable({}, { __mode = "k" })
D.roomLookup = {}
D.lastInstance = nil
D.pendingOpen = nil
D.gamepadNoticeShown = false
D.roomFollow = false
D.autoOpened = 0
D.artFallback = nil
D.markerProviders = {}
D.extraMarkers = {}
D.panels = {}
D.panelOrder = {}
D.panelFrames = {}
D.panel = nil
D.tabButtons = {}

function D.isSecret(value)
    if type(ns.isSecret) == "function" then
        return ns.isSecret(value)
    end
    if issecretvalue and issecretvalue(value) then
        return true
    end
    return false
end

function D.isSecretTable(value)
    if type(ns.isSecretTable) == "function" then
        return ns.isSecretTable(value)
    end
    if issecrettable and issecrettable(value) then
        return true
    end
    return false
end

function D.numberOrNil(value)
    if D.isSecret(value) or type(value) ~= "number" then
        return nil
    end
    if value ~= value or value == math.huge or value == -math.huge then
        return nil
    end
    return value
end

function D.stringOrNil(value)
    if D.isSecret(value) or type(value) ~= "string" or value == "" then
        return nil
    end
    return value
end

function D.tableOrNil(value)
    if type(value) ~= "table" or D.isSecretTable(value) then
        return nil
    end
    return value
end

function D.pcallValue(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, value = pcall(fn, ...)
    if ok then
        return value
    end
    return nil
end

function D.call(object, method, ...)
    if type(object) ~= "table" or type(object[method]) ~= "function" then
        return nil
    end
    return D.pcallValue(object[method], object, ...)
end

function D.try(object, method, ...)
    if type(object) ~= "table" or type(object[method]) ~= "function" then
        return false
    end
    return pcall(object[method], object, ...)
end

function D.bool(fn, ...)
    local value = D.pcallValue(fn, ...)
    if D.isSecret(value) then
        return false
    end
    return value == true or value == 1
end

function D.say(text)
    if type(ns.say) == "function" then
        ns.say(text)
    elseif type(print) == "function" then
        print(text)
    end
end

function D.errorText(err)
    if D.isSecret(err) then
        return "?"
    end
    local ok, text = pcall(tostring, err)
    if ok and type(text) == "string" then
        return text
    end
    return "?"
end

function D.fail(err)
    D.failures = D.failures + 1
    D.lastError = D.errorText(err)
    if type(ns.errorLog) == "table" and type(ns.errorLog.module) == "function" then
        pcall(ns.errorLog.module, "InstanceMaps", D.lastError)
    end
end

function D.scrollAttach(frame, fn, step, priority)
    local hub = ns.hub
    if type(hub) == "table" and type(hub.scrollAttach) == "function" then
        local ok, handle = pcall(hub.scrollAttach, frame, fn, step, priority)
        if ok and type(handle) == "table" then
            return handle
        end
    end
    D.try(frame, "EnableMouseWheel", true)
    frame:SetScript("OnMouseWheel", function(_, delta)
        fn(delta)
    end)
    return nil
end

function D.scrollRow(handle, row, fn)
    local hub = ns.hub
    if handle and type(hub) == "table" and type(hub.scrollRow) == "function" then
        local ok, added = pcall(hub.scrollRow, handle, row)
        if ok and added then
            return
        end
    end
    D.try(row, "EnableMouseWheel", true)
    row:SetScript("OnMouseWheel", function(_, delta)
        fn(delta)
    end)
end

function D.pageKeys(frame)
    local hub = ns.hub
    if type(hub) == "table" and type(hub.pageKeys) == "function" then
        pcall(hub.pageKeys, frame)
    end
end

function D.listWheel(delta)
    D.scrollList(delta)
end

function D.sideWheel(delta)
    local drag = D.bossDrag
    if drag and drag.moved then
        return
    end
    D.scrollSide(delta)
end

function D.lootWheel(delta)
    D.scrollLoot(delta)
end

function D.safe(fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            D.fail(err)
        end
    end
end

function D.db()
    if type(ns.getDB) == "function" then
        local db = D.pcallValue(ns.getDB)
        if type(db) == "table" then
            return db
        end
    end
    return D.EMPTY
end

function D.after(delay, fn)
    if not (C_Timer and type(C_Timer.After) == "function") then
        return false
    end
    return pcall(C_Timer.After, math.max(0, delay or 0), D.safe(fn)) == true
end

function D.clock()
    local now = D.numberOrNil(D.pcallValue(time))
    if now then
        return now
    end
    return D.numberOrNil(D.pcallValue(GetTime)) or 0
end

function D.tick()
    local now = D.numberOrNil(D.pcallValue(GetTime))
    if now then
        return now
    end
    return D.clock()
end

function D.clamp(value, low, high)
    if value < low then
        return low
    end
    if value > high then
        return high
    end
    return value
end

function D.trim(text)
    return string.match(text, "^%s*(.-)%s*$") or ""
end

function D.atan2(y, x)
    if math.atan2 then
        return math.atan2(y, x)
    end
    return math.atan(y, x)
end

function D.data()
    local data = ns.mapInstances
    if type(data) ~= "table" or D.isSecretTable(data) then
        return nil
    end
    return data
end

function D.dataText()
    if not D.data() then
        return L.INST_NO_DATA
    end
    local build = ns.mapInstancesBuild
    if D.isSecret(build) or build == nil then
        return "?"
    end
    return tostring(build)
end

function D.entry(id)
    id = D.numberOrNil(id)
    local data = D.data()
    if not id or not data then
        return nil
    end
    return D.tableOrNil(data[id])
end

function D.tileList(floor)
    floor = D.tableOrNil(floor)
    local tiles = floor and D.tableOrNil(floor.tiles)
    if not tiles then
        return nil
    end
    local found = false
    for index = 1, D.ART_COLS * D.ART_ROWS do
        if D.numberOrNil(tiles[index]) then
            found = true
            break
        end
    end
    if not found then
        return nil
    end
    return tiles
end

function D.artFloors(entry)
    entry = D.tableOrNil(entry)
    if not entry then
        return D.EMPTY
    end
    local cached = D.floorCache[entry]
    if cached then
        return cached
    end
    local list = {}
    local art = D.tableOrNil(entry.art)
    if art then
        for index = 1, #art do
            local tiles = D.tileList(art[index])
            if tiles then
                local number = D.numberOrNil(art[index].floor)
                list[#list + 1] = { index = index, tiles = tiles, number = number and math.floor(number) or index,
                    path = D.artPath(art[index].path) }
            end
        end
    end
    D.floorCache[entry] = list
    return list
end

function D.journalOn()
    return D.db().dungeonJournal ~= false
end

function D.journalData()
    local data = ns.mapJournalArt
    if type(data) ~= "table" or D.isSecretTable(data) then
        return nil
    end
    return data
end

function D.journalSource()
    local source = ns.mapJournalArtSource
    if D.isSecret(source) or type(source) ~= "string" then
        return nil
    end
    return source
end

function D.entryID(entry)
    entry = D.tableOrNil(entry)
    if not entry then
        return nil
    end
    local known = D.entryIDs[entry]
    if known ~= nil then
        return known or nil
    end
    local data = D.data()
    local found = false
    if data then
        for id, value in pairs(data) do
            if value == entry then
                found = D.numberOrNil(id) or false
                break
            end
        end
    end
    D.entryIDs[entry] = found
    return found or nil
end

function D.journalEntry(entry)
    local data = D.journalData()
    local id = data and D.entryID(entry)
    local item = id and D.tableOrNil(data[id])
    return item and D.tableOrNil(item.floors) or nil
end

function D.journalPath(name)
    if D.isSecret(name) or type(name) ~= "string" or name == "" or string.find(name, "..", 1, true) then
        return nil
    end
    return D.JOURNAL_PREFIX .. name
end

function D.journalRect(raw)
    raw = D.tableOrNil(raw)
    if not raw then
        return nil
    end
    local x0, y0 = D.numberOrNil(raw.x0), D.numberOrNil(raw.y0)
    local x1, y1 = D.numberOrNil(raw.x1), D.numberOrNil(raw.y1)
    local path = D.journalPath(raw.tex)
    if not (path and x0 and y0 and x1 and y1) or x1 <= x0 or y1 <= y0 then
        return nil
    end
    local alpha = D.numberOrNil(raw.alpha) or 1
    return { path = path, x0 = x0, y0 = y0, x1 = x1, y1 = y1, alpha = D.clamp(alpha, 0, 1) }
end

function D.journalWorldFloor(key, raw)
    raw = D.tableOrNil(raw)
    local world = raw and D.tableOrNil(raw.world)
    local path = raw and D.journalPath(raw.texture)
    if not (path and world) then
        return nil
    end
    local minx, miny = D.numberOrNil(world.minx), D.numberOrNil(world.miny)
    local maxx, maxy = D.numberOrNil(world.maxx), D.numberOrNil(world.maxy)
    if not (minx and miny and maxx and maxy) or maxx <= minx or maxy <= miny then
        return nil
    end
    local right = D.clamp(D.numberOrNil(raw.right) or 1, 0.01, 1)
    local bottom = D.clamp(D.numberOrNil(raw.bottom) or 1, 0.01, 1)
    local turns = D.JOURNAL_ROTATIONS[D.numberOrNil(raw.rot) or 0] or 0
    return { key = key, number = key, index = key, path = path, right = right, bottom = bottom, turns = turns,
        minx = minx, miny = miny, maxx = maxx, maxy = maxy, fit = D.numberOrNil(raw.fit),
        fitOk = raw.fitOk ~= false, journal = true }
end

function D.journalParse(entry)
    entry = D.tableOrNil(entry)
    if not entry then
        return nil
    end
    local cached = D.journalCache[entry]
    if cached ~= nil then
        return cached or nil
    end
    local floors = D.journalEntry(entry)
    local result = false
    if floors then
        result = { world = {}, patches = {} }
        local keys = {}
        for key in pairs(floors) do
            key = D.numberOrNil(key)
            if key then
                keys[#keys + 1] = key
            end
        end
        table.sort(keys)
        for index = 1, #keys do
            local key = keys[index]
            local raw = D.tableOrNil(floors[key])
            if raw then
                local world = D.journalWorldFloor(key, raw)
                if world and #result.world < D.MAX_FLOORS then
                    result.world[#result.world + 1] = world
                end
                local patches = D.tableOrNil(raw.patches)
                if patches then
                    local list = {}
                    for position = 1, #patches do
                        local rect = D.journalRect(patches[position])
                        if rect then
                            list[#list + 1] = rect
                        end
                    end
                    if #list > 0 then
                        result.patches[key] = list
                    end
                end
            end
        end
    end
    D.journalCache[entry] = result
    return result or nil
end

function D.journalWorldList(entry)
    if not D.journalOn() then
        return D.EMPTY
    end
    local parsed = D.journalParse(entry)
    return parsed and parsed.world or D.EMPTY
end

function D.journalPatches(entry, number)
    if not D.journalOn() or number == nil then
        return nil
    end
    local parsed = D.journalParse(entry)
    return parsed and parsed.patches[number] or nil
end

function D.journalWorld(entry, state)
    local list = D.journalWorldList(entry)
    if #list == 0 then
        return nil, 0
    end
    local position = D.numberOrNil(state and state.jfloor) or 1
    if position < 1 or position > #list then
        position = 1
        if state then
            state.jfloor = 1
        end
    end
    return list[position], position
end

function D.journalPrefersWorld(entry)
    return #D.journalWorldList(entry) > 0 and D.hasWorld(entry)
end

function D.journalCoords(art)
    local r, b = art.right, art.bottom
    local corners = { { 0, 0 }, { r, 0 }, { r, b }, { 0, b } }
    local turns = art.turns or 0
    local ul = corners[turns % 4 + 1]
    local ur = corners[(1 + turns) % 4 + 1]
    local lr = corners[(2 + turns) % 4 + 1]
    local ll = corners[(3 + turns) % 4 + 1]
    return ul[1], ul[2], ll[1], ll[2], ur[1], ur[2], lr[1], lr[2]
end

function D.journalBlocks(layout, target)
    local art = target and target.journalActive
    return layout ~= nil and layout.view == "world" and type(art) == "table" and art.fitOk == false
end

function D.drawJournalWorld(layout, entry, target)
    target.journalActive = nil
    target.journalFailed = nil
    local pool = target.textures.journal
    local art = D.journalWorld(entry, target.state)
    if not art or not pool then
        if pool then
            D.hidePool(pool, 1)
        end
        return false
    end
    local texture = D.texture(pool, 1, "ARTWORK", target.canvas)
    D.try(texture, "SetDrawLayer", "ARTWORK", 0)
    if not D.textureLoaded(texture, art.path) then
        D.try(texture, "Hide")
        target.journalFailed = art
        return false
    end
    local x0, y0 = D.worldPoint(layout, art.maxx, art.maxy)
    local x1, y1 = D.worldPoint(layout, art.minx, art.miny)
    D.try(texture, "SetTexCoord", D.journalCoords(art))
    D.try(texture, "SetAlpha", 1)
    texture:ClearAllPoints()
    texture:SetPoint("TOPLEFT", target.canvas, "TOPLEFT", x0, -y0)
    texture:SetSize(math.max(x1 - x0, 1), math.max(y1 - y0, 1))
    texture:Show()
    D.hidePool(pool, 2)
    target.journalActive = art
    return true
end

function D.drawPatches(layout, entry, floor, target)
    local pool = target.textures.patch
    target.journalPatches = 0
    if not pool then
        return 0
    end
    local list = floor and D.journalPatches(entry, floor.number)
    local count = 0
    if list then
        for index = 1, #list do
            local rect = list[index]
            local texture = D.texture(pool, count + 1, "ARTWORK", target.canvas)
            D.try(texture, "SetDrawLayer", "ARTWORK", 1)
            if D.textureLoaded(texture, rect.path) then
                count = count + 1
                D.try(texture, "SetTexCoord", 0, 1, 0, 1)
                D.try(texture, "SetAlpha", rect.alpha)
                texture:ClearAllPoints()
                texture:SetPoint("TOPLEFT", target.canvas, "TOPLEFT", layout.left + rect.x0 * layout.width,
                    -(layout.top + rect.y0 * layout.height))
                texture:SetSize(math.max((rect.x1 - rect.x0) * layout.width, 1),
                    math.max((rect.y1 - rect.y0) * layout.height, 1))
                texture:Show()
            else
                D.try(texture, "Hide")
            end
        end
    end
    D.hidePool(pool, count + 1)
    target.journalPatches = count
    return count
end

function D.hideJournal(target)
    target = target or D.windowTarget()
    if target.textures.patch then
        D.hidePool(target.textures.patch, 1)
    end
    if target.textures.journal then
        D.hidePool(target.textures.journal, 1)
    end
    target.journalActive = nil
    target.journalPatches = 0
end

function D.journalFloorText(target)
    if type(target) ~= "table" then
        return "-"
    end
    local art = target.journalActive
    if art then
        return string.format(L.DUNGEON_JOURNAL_DBG_WORLD, tostring(art.key),
            art.fit and string.format("%.2f", art.fit) or "-", art.fitOk and L.STATE_YES or L.STATE_NO)
    end
    if (target.journalPatches or 0) > 0 then
        return string.format(L.DUNGEON_JOURNAL_DBG_PATCHES, tostring(target.artFloor or "-"),
            tostring(target.journalPatches))
    end
    if target.journalFailed then
        return L.DUNGEON_MAP_ART_FALLBACK
    end
    return "-"
end

function D.journalDebugLine()
    local view = ns.dungeonView
    local mapTarget = type(view) == "table" and view.target or nil
    local windowTarget = D.window and D.windowTarget() or nil
    return string.format(L.DUNGEON_JOURNAL_DBG, D.journalOn() and L.STATE_ON or L.STATE_OFF,
        D.journalSource() or L.INST_NONE, D.journalFloorText(mapTarget), D.journalFloorText(windowTarget))
end

function D.journalChanged()
    local entry = D.entry(D.state.id)
    if entry then
        D.resetView(D.state.id, entry)
    end
    D.refresh()
    local view = ns.dungeonView
    if type(view) == "table" and type(view.journalChanged) == "function" then
        pcall(view.journalChanged)
    end
end

function D.setJournal(value)
    local db = D.db()
    if db == D.EMPTY then
        return false
    end
    db.dungeonJournal = value and true or false
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, "BMAPS_DUNGEONJOURNAL")
    end
    D.journalChanged()
    return true
end

function D.journalCommand(value)
    if D.isSecret(value) then
        value = nil
    end
    value = type(value) == "string" and string.lower(value) or nil
    if value and (D.JOURNAL_ON[value] or D.JOURNAL_OFF[value]) then
        D.setJournal(D.JOURNAL_ON[value] == true)
    elseif value ~= nil then
        D.say(L.DUNGEON_JOURNAL_INVALID)
        return
    end
    D.say(string.format(L.DUNGEON_JOURNAL_STATE, D.journalOn() and L.STATE_ON or L.STATE_OFF))
end

function D.artPath(path)
    if D.isSecret(path) or type(path) ~= "string" or path == "" then
        return nil
    end
    if string.sub(string.lower(path), 1, string.len(D.ART_PATH_PREFIX)) ~= D.ART_PATH_PREFIX then
        return nil
    end
    return path
end

function D.artStateOf(entry, floorIndex)
    entry = D.tableOrNil(entry)
    local states = entry and D.tableOrNil(entry.artState)
    if not states or floorIndex == nil then
        return nil
    end
    return states[floorIndex]
end

function D.setArtState(entry, floorIndex, value)
    entry = D.tableOrNil(entry)
    if not entry or floorIndex == nil then
        return
    end
    if type(entry.artState) ~= "table" then
        entry.artState = {}
    end
    entry.artState[floorIndex] = value
end

function D.resetArtState(entry)
    entry = D.tableOrNil(entry)
    if entry then
        entry.artState = nil
    end
end

function D.artMissing(entry, floorIndex)
    return D.artStateOf(entry, floorIndex) == "missing"
end

function D.textureLoaded(texture, file)
    if type(texture) ~= "table" or type(texture.SetTexture) ~= "function" then
        return false
    end
    local ok, result = pcall(texture.SetTexture, texture, file)
    if not ok or D.isSecret(result) or result == false then
        return false
    end
    local fileID = D.call(texture, "GetTextureFileID")
    if not D.isSecret(fileID) and type(fileID) == "number" and fileID <= 0 then
        return false
    end
    local current = D.call(texture, "GetTexture")
    if not D.isSecret(current) and (current == "" or current == 0) then
        return false
    end
    if result == nil and fileID == nil and current == nil then
        return false
    end
    return true
end

function D.loadTile(texture, floor, tileNumber, fileID)
    if floor.path and D.textureLoaded(texture, floor.path .. tostring(tileNumber)) then
        return "path"
    end
    if fileID and D.textureLoaded(texture, fileID) then
        return "id"
    end
    return nil
end

function D.floorPosition(entry, artIndex)
    local floors = D.artFloors(entry)
    for position = 1, #floors do
        if floors[position].index == artIndex then
            return position
        end
    end
    return nil
end

function D.terrainTile(tile)
    tile = D.tableOrNil(tile)
    if not tile then
        return nil
    end
    local id = D.numberOrNil(tile.id) or D.numberOrNil(tile[1])
    local x = D.numberOrNil(tile.x) or D.numberOrNil(tile[2])
    local y = D.numberOrNil(tile.y) or D.numberOrNil(tile[3])
    if not (id and x and y) then
        return nil
    end
    return id, x, y
end

function D.terrainList(entry)
    local list = {}
    local terrain = entry and D.tableOrNil(entry.terrain)
    if terrain then
        for index = 1, #terrain do
            local id, x, y = D.terrainTile(terrain[index])
            if id then
                list[#list + 1] = { id = id, x = x, y = y }
            end
        end
    end
    return list
end

function D.validWmo(wmo)
    wmo = D.tableOrNil(wmo)
    if not wmo or not D.tableOrNil(wmo.tiles) then
        return false
    end
    return D.numberOrNil(wmo.x) and D.numberOrNil(wmo.y) and D.numberOrNil(wmo.rot)
        and true or false
end

function D.wmoList(entry)
    local list = {}
    local wmo = entry and D.tableOrNil(entry.wmo)
    if wmo then
        for index = 1, #wmo do
            if D.validWmo(wmo[index]) then
                list[#list + 1] = wmo[index]
            end
        end
    end
    return list
end

function D.tileBox(tile)
    tile = D.tableOrNil(tile)
    if not tile then
        return nil
    end
    local id = D.numberOrNil(tile.id)
    local lx, ly = D.numberOrNil(tile.lx), D.numberOrNil(tile.ly)
    local w, h = D.numberOrNil(tile.w), D.numberOrNil(tile.h)
    if not (id and lx and ly and w and h and w > 0 and h > 0) then
        return nil
    end
    return id, lx, ly, w, h
end

function D.hasArt(entry)
    return #D.artFloors(entry) > 0
end

function D.hasWorld(entry)
    return D.worldBounds(entry) ~= nil
end

function D.has(id)
    local entry = D.entry(id)
    if not entry then
        return false
    end
    return D.hasArt(entry) or D.hasWorld(entry)
end

function D.defaultView(entry, id)
    if D.journalPrefersWorld(entry) then
        return "world"
    end
    local art = D.hasArt(entry)
    if art and id and D.hasWorld(entry) then
        local list = D.bossList(id)
        local world, inArt = 0, 0
        for index = 1, #list do
            local boss = list[index]
            local pos = boss and D.pcallValue(D.bossSpot, id, boss.key, entry, boss)
            if type(pos) == "table" then
                if pos.view == "world" then
                    world = world + 1
                elseif pos.view == "art" then
                    inArt = inArt + 1
                end
            end
        end
        if world > 0 and inArt == 0 then
            return "world"
        end
    end
    if art then
        return "art"
    end
    if D.hasWorld(entry) then
        return "world"
    end
    return nil
end

function D.toWorld(wmo, lx, ly)
    local c, s = math.cos(wmo.rot), math.sin(wmo.rot)
    return wmo.x + c * lx - s * ly, wmo.y + s * lx + c * ly
end

function D.worldBounds(entry)
    entry = D.tableOrNil(entry)
    if not entry then
        return nil
    end
    local cached = D.boundsCache[entry]
    if cached ~= nil then
        return cached or nil
    end
    local b = { nMax = -math.huge, nMin = math.huge, wMax = -math.huge, wMin = math.huge, count = 0 }
    local function add(north, west)
        if north > b.nMax then b.nMax = north end
        if north < b.nMin then b.nMin = north end
        if west > b.wMax then b.wMax = west end
        if west < b.wMin then b.wMin = west end
    end
    local terrain = D.terrainList(entry)
    for index = 1, #terrain do
        local tile = terrain[index]
        add(tile.x, tile.y)
        add(tile.x - D.ADT, tile.y - D.ADT)
        b.count = b.count + 1
    end
    local wmos = D.wmoList(entry)
    for index = 1, #wmos do
        local wmo = wmos[index]
        local tiles = wmo.tiles
        for position = 1, #tiles do
            local id, lx, ly, w, h = D.tileBox(tiles[position])
            if id then
                add(D.toWorld(wmo, lx, ly))
                add(D.toWorld(wmo, lx + w, ly))
                add(D.toWorld(wmo, lx + w, ly + h))
                add(D.toWorld(wmo, lx, ly + h))
                b.count = b.count + 1
            end
        end
    end
    if b.count == 0 then
        D.boundsCache[entry] = false
        return nil
    end
    b.terrain = #terrain
    b.wmo = wmos
    D.boundsCache[entry] = b
    return b
end

function D.artBase(width, height)
    return math.min(width / D.ART_WIDTH, height / D.ART_HEIGHT)
end

function D.worldBase(bounds, width, height)
    local spanW = math.max(bounds.wMax - bounds.wMin, D.MIN_SPAN)
    local spanN = math.max(bounds.nMax - bounds.nMin, D.MIN_SPAN)
    return math.min(width / spanW, height / spanN) * D.WORLD_FILL, spanW, spanN
end

function D.panLimit(content, frame)
    return math.abs(content - frame) / 2
end

function D.layout(view, entry, width, height, zoom, panX, panY)
    zoom = D.clamp(zoom or 1, D.ZOOM_MIN, D.ZOOM_MAX)
    local result = { view = view, frameWidth = width, frameHeight = height, zoom = zoom }
    if view == "art" then
        local scale = D.artBase(width, height) * zoom
        result.scale = scale
        result.width = D.ART_WIDTH * scale
        result.height = D.ART_HEIGHT * scale
    else
        local bounds = D.worldBounds(entry)
        if not bounds then
            return nil
        end
        local base, spanW, spanN = D.worldBase(bounds, width, height)
        local scale = base * zoom
        result.scale = scale
        result.width = spanW * scale
        result.height = spanN * scale
        result.bounds = bounds
    end
    local limitX = D.panLimit(result.width, width)
    local limitY = D.panLimit(result.height, height)
    result.panX = D.clamp(panX or 0, -limitX, limitX)
    result.panY = D.clamp(panY or 0, -limitY, limitY)
    result.left = (width - result.width) / 2 + result.panX
    result.top = (height - result.height) / 2 + result.panY
    return result
end

function D.artTiles(layout)
    local list = {}
    local scale = layout.scale
    for index = 1, D.ART_COLS * D.ART_ROWS do
        local col = (index - 1) % D.ART_COLS
        local row = math.floor((index - 1) / D.ART_COLS)
        local tw = math.min(D.ART_TILE, D.ART_WIDTH - col * D.ART_TILE)
        local th = math.min(D.ART_TILE, D.ART_HEIGHT - row * D.ART_TILE)
        list[index] = {
            index = index,
            x = layout.left + col * D.ART_TILE * scale,
            y = layout.top + row * D.ART_TILE * scale,
            w = tw * scale, h = th * scale,
            u = tw / D.ART_TILE, v = th / D.ART_TILE,
        }
    end
    return list
end

function D.worldPoint(layout, north, west)
    local b = layout.bounds
    return layout.left + (b.wMax - west) * layout.scale, layout.top + (b.nMax - north) * layout.scale
end

function D.worldFromPoint(layout, x, y)
    local b = layout.bounds
    return b.nMax - (y - layout.top) / layout.scale, b.wMax - (x - layout.left) / layout.scale
end

function D.normFromPoint(layout, x, y)
    return (x - layout.left) / layout.width, (y - layout.top) / layout.height
end

function D.pointFromNorm(layout, nx, ny)
    return layout.left + nx * layout.width, layout.top + ny * layout.height
end

function D.flipped()
    return D.db().caveFlip == true
end

function D.wmoAngle(wmo)
    local c, s = math.cos(wmo.rot), math.sin(wmo.rot)
    local angle = D.atan2(c, -s)
    if D.flipped() then
        angle = -angle
    end
    return angle
end

function D.terrainRects(layout, entry)
    local list = {}
    local terrain = D.terrainList(entry)
    local size = D.ADT * layout.scale
    for index = 1, #terrain do
        local tile = terrain[index]
        local x, y = D.worldPoint(layout, tile.x, tile.y)
        list[#list + 1] = { id = tile.id, x = x, y = y, w = size, h = size }
    end
    return list
end

function D.wmoRects(layout, entry)
    local list = {}
    local wmos = D.wmoList(entry)
    for index = 1, #wmos do
        local wmo = wmos[index]
        local angle = D.wmoAngle(wmo)
        local tiles = wmo.tiles
        for position = 1, #tiles do
            local id, lx, ly, w, h = D.tileBox(tiles[position])
            if id then
                local north, west = D.toWorld(wmo, lx + w / 2, ly + h / 2)
                local x, y = D.worldPoint(layout, north, west)
                local group = D.numberOrNil(tiles[position].g) or 0
                list[#list + 1] = { id = id, x = x, y = y, w = w * layout.scale, h = h * layout.scale,
                    angle = angle, group = group }
            end
        end
    end
    return list
end

function D.list()
    local data = D.data()
    if not data then
        return D.EMPTY
    end
    if D.listCache and D.listSource == data then
        return D.listCache
    end
    local list = {}
    for id, entry in pairs(data) do
        if D.numberOrNil(id) and D.tableOrNil(entry) then
            local name = D.displayName(id, entry)
            list[#list + 1] = { id = id, name = name, lower = string.lower(name) }
        end
    end
    table.sort(list, function(a, b)
        if a.lower == b.lower then
            return a.id < b.id
        end
        return a.lower < b.lower
    end)
    D.listCache = list
    D.listSource = data
    return list
end

function D.dataName(entry, apiName)
    if type(ns.dataName) == "function" then
        return D.stringOrNil(D.pcallValue(ns.dataName, entry, apiName))
    end
    local name = apiName
    if type(apiName) == "function" then
        name = D.pcallValue(apiName)
    end
    return D.stringOrNil(name) or (type(entry) == "table" and D.stringOrNil(entry.name)) or nil
end

function D.displayName(id, entry)
    local name = D.dataName(D.tableOrNil(entry), function()
        if type(GetRealZoneText) == "function" then
            return D.pcallValue(GetRealZoneText, id)
        end
        return nil
    end)
    if name then
        return name
    end
    return "#" .. tostring(id)
end

function D.kindText(entry)
    if entry and entry.kind == "raid" then
        return L.POI_KIND_RAID
    end
    return L.POI_KIND_DUNGEON
end

function D.find(part)
    part = D.stringOrNil(part)
    if not part then
        return nil
    end
    local number = tonumber(part)
    if number and D.entry(number) then
        return number
    end
    local wanted = string.lower(D.trim(part))
    local list = D.list()
    for index = 1, #list do
        if list[index].lower == wanted then
            return list[index].id
        end
    end
    for index = 1, #list do
        if string.find(list[index].lower, wanted, 1, true) then
            return list[index].id
        end
    end
    return nil
end

function D.currentInstance()
    local inside = false
    if type(IsInInstance) == "function" then
        local value = D.pcallValue(IsInInstance)
        inside = not D.isSecret(value) and value == true
    end
    local name, id
    if type(GetInstanceInfo) == "function" then
        local ok, a, _, _, _, _, _, _, h = pcall(GetInstanceInfo)
        if ok then
            name = D.stringOrNil(a)
            id = D.numberOrNil(h)
        end
    end
    return id, inside, name
end

function D.unitWorld(unit)
    if type(UnitPosition) ~= "function" then
        return nil, nil, nil, "missing"
    end
    local ok, north, west, _, instance = pcall(UnitPosition, unit)
    if not ok then
        return nil, nil, nil, "error"
    end
    north, west = D.numberOrNil(north), D.numberOrNil(west)
    if not north or not west then
        return nil, nil, nil, "blocked"
    end
    return north, west, D.numberOrNil(instance), "ok"
end

function D.unitExists(unit)
    if type(UnitExists) ~= "function" then
        return false
    end
    return D.bool(UnitExists, unit)
end

function D.positions(id)
    local current, inside = D.currentInstance()
    if not inside or current ~= id then
        return nil, "outside"
    end
    local north, west, instance, status = D.unitWorld("player")
    if not north then
        return nil, status
    end
    if instance and instance ~= id then
        return nil, "outside"
    end
    local list = { { north = north, west = west, player = true } }
    for index = 1, #D.PARTY do
        local unit = D.PARTY[index]
        if D.unitExists(unit) then
            local pn, pw, pi = D.unitWorld(unit)
            if pn and (not pi or pi == id) then
                list[#list + 1] = { north = pn, west = pw, unit = unit }
            end
        end
    end
    return list, "ok"
end

function D.inUnit(x, y)
    return x and y and x >= 0 and x <= 1 and y >= 0 and y <= 1
end

function D.noteStore(create)
    local db = D.db()
    if db == D.EMPTY then
        return nil
    end
    local store = db.instanceNotes
    if type(store) ~= "table" then
        if not create then
            return nil
        end
        store = {}
        db.instanceNotes = store
    end
    return store
end

function D.validNote(note)
    if type(note) ~= "table" then
        return false
    end
    if not D.VIEWS[note.view] or not D.KINDS[note.kind] then
        return false
    end
    local x, y, floor = D.numberOrNil(note.x), D.numberOrNil(note.y), D.numberOrNil(note.floor)
    return D.inUnit(x, y) and floor ~= nil and type(note.text) == "string" and true or false
end

function D.notes(id, create)
    id = D.numberOrNil(id)
    local store = D.noteStore(create)
    if not id or not store then
        return D.EMPTY
    end
    local list = store[id]
    if type(list) ~= "table" then
        if not create then
            return D.EMPTY
        end
        list = {}
        store[id] = list
    end
    for index = #list, 1, -1 do
        if not D.validNote(list[index]) then
            table.remove(list, index)
        end
    end
    return list
end

function D.noteCount()
    local store = D.noteStore(false)
    local total, instances = 0, 0
    if store then
        for id in pairs(store) do
            local count = #D.notes(id, false)
            if count > 0 then
                total = total + count
                instances = instances + 1
            end
        end
    end
    return total, instances
end

function D.cutBytes(text, limit)
    if string.len(text) <= limit then
        return text
    end
    text = string.sub(text, 1, limit)
    while string.len(text) > 0 do
        local last = string.byte(text, string.len(text))
        if last < 128 then
            break
        end
        local start = string.len(text)
        while start > 1 do
            local byte = string.byte(text, start)
            if byte >= 192 or byte < 128 then
                break
            end
            start = start - 1
        end
        local lead = string.byte(text, start)
        local need = lead >= 240 and 4 or lead >= 224 and 3 or lead >= 192 and 2 or 1
        if string.len(text) - start + 1 >= need then
            break
        end
        text = string.sub(text, 1, start - 1)
    end
    return text
end

function D.cleanText(text)
    text = D.stringOrNil(text)
    if not text then
        return nil
    end
    text = string.gsub(text, "[\r\n\t]", " ")
    text = string.gsub(text, "|", "/")
    text = D.cutBytes(D.trim(text), D.TEXT_BYTES)
    if text == "" then
        return nil
    end
    return text
end

function D.isDuplicate(list, view, floor, x, y, text)
    for index = 1, #list do
        local note = list[index]
        if note.view == view and note.floor == floor and math.abs(note.x - x) <= D.NEAR + 1e-9
            and math.abs(note.y - y) <= D.NEAR + 1e-9 and note.text == text then
            return true
        end
    end
    return false
end

function D.round(value)
    return math.floor(value * 10000 + 0.5) / 10000
end

function D.addNote(id, view, floor, x, y, kind, text, by, stamp)
    id = D.numberOrNil(id)
    x, y, floor = D.numberOrNil(x), D.numberOrNil(y), D.numberOrNil(floor)
    text = D.cleanText(text)
    if not id or not D.VIEWS[view] or not D.KINDS[kind] or not D.inUnit(x, y) or not floor or not text then
        return nil, "invalid"
    end
    if view == "world" then
        floor = 0
    end
    x, y, floor = D.round(x), D.round(y), math.floor(floor)
    local list = D.notes(id, true)
    if list == D.EMPTY then
        return nil, "invalid"
    end
    if D.isDuplicate(list, view, floor, x, y, text) then
        return nil, "dup"
    end
    if #list >= D.NOTE_LIMIT then
        return nil, "full"
    end
    local note = { view = view, floor = floor, x = x, y = y, kind = kind, text = text,
        by = D.stringOrNil(by) or D.playerName() or "?", t = D.numberOrNil(stamp) or D.clock() }
    list[#list + 1] = note
    return note
end

function D.removeNote(id, note)
    local list = D.notes(id, false)
    for index = 1, #list do
        if list[index] == note then
            table.remove(list, index)
            return true
        end
    end
    return false
end

function D.strip(name)
    if type(ns.stripOwnRealm) == "function" then
        local ok, result = pcall(ns.stripOwnRealm, name)
        if ok and type(result) == "string" then
            return result
        end
    end
    return name
end

function D.playerName()
    local name = D.stringOrNil(D.pcallValue(UnitName, "player"))
    if not name then
        return nil
    end
    return D.strip(name)
end

function D.inGuild()
    return D.bool(IsInGuild)
end

function D.inCombat()
    if type(InCombatLockdown) ~= "function" then
        return false
    end
    local value = D.pcallValue(InCombatLockdown)
    if D.isSecret(value) then
        return true
    end
    return value and true or false
end

function D.chatLocked()
    if not (C_ChatInfo and type(C_ChatInfo.InChatMessagingLockdown) == "function") then
        return false
    end
    local value = D.pcallValue(C_ChatInfo.InChatMessagingLockdown)
    if D.isSecret(value) then
        return true
    end
    return value and true or false
end

function D.registerPrefix()
    if D.prefixTried then
        return D.prefixOK
    end
    D.prefixTried = true
    if not (C_ChatInfo and type(C_ChatInfo.RegisterAddonMessagePrefix) == "function") then
        D.prefixOK = false
        return false
    end
    local ok, result = pcall(C_ChatInfo.RegisterAddonMessagePrefix, D.PREFIX)
    if not ok or D.isSecret(result) then
        D.prefixOK = false
        return false
    end
    D.prefixOK = result == nil or result == true or result == 0 or result == 1
    return D.prefixOK
end

function D.encode(id, note)
    return string.format("%s;%d;%s;%d;%.4f;%.4f;%s;%s", D.PROTOCOL, id, note.view, note.floor,
        note.x, note.y, note.kind, note.text)
end

function D.parse(text)
    local version, id, view, floor, x, y, kind, rest =
        string.match(text, "^([^;]+);([^;]+);([^;]+);([^;]+);([^;]+);([^;]+);([^;]+);(.*)$")
    if version ~= D.PROTOCOL then
        return nil
    end
    id, floor, x, y = tonumber(id), tonumber(floor), tonumber(x), tonumber(y)
    if not id or not floor or not D.VIEWS[view]
        or not (D.KINDS[kind] or kind == D.BOSS_KIND or D.SHARE_KINDS[kind]) or not D.inUnit(x, y) then
        return nil
    end
    return id, view, floor, x, y, kind, rest
end

function D.enqueue(text)
    if type(text) ~= "string" or string.len(text) > D.MAX_BYTES then
        D.stats.errors = D.stats.errors + 1
        return false
    end
    if #D.queue >= D.QUEUE_LIMIT then
        D.stats.dropped = D.stats.dropped + 1
        return false
    end
    D.queue[#D.queue + 1] = text
    D.startFlush(0)
    return true
end

function D.startFlush(delay)
    if D.flushPending then
        return
    end
    D.flushPending = true
    if not D.after(delay, function()
        D.flushPending = false
        D.flush()
    end) then
        D.flushPending = false
    end
end

function D.transmit(text)
    if not (C_ChatInfo and type(C_ChatInfo.SendAddonMessage) == "function") then
        return false
    end
    local ok, result = pcall(C_ChatInfo.SendAddonMessage, D.PREFIX, text, D.GUILD)
    if not ok or D.isSecret(result) then
        return false
    end
    if result == nil or result == true or result == 0 then
        return true
    end
    if result == 3 or result == 8 then
        return nil
    end
    return false
end

function D.flush()
    local text = D.queue[1]
    if not text then
        return
    end
    local now = D.tick()
    if D.nextSend and now < D.nextSend then
        D.startFlush(D.nextSend - now)
        return
    end
    if D.inCombat() or D.chatLocked() then
        D.startFlush(D.RETRY)
        return
    end
    if not D.inGuild() or not D.registerPrefix() then
        D.stats.dropped = D.stats.dropped + #D.queue
        D.queue = {}
        return
    end
    if D.lastSend and now - D.lastSend >= D.BURST_PAUSE then
        D.burst = 0
    end
    table.remove(D.queue, 1)
    local result = D.transmit(text)
    if result == nil then
        table.insert(D.queue, 1, text)
        D.burst = 0
        D.nextSend = now + D.BURST_PAUSE
        D.startFlush(D.BURST_PAUSE)
        return
    end
    if result then
        D.stats.sent = D.stats.sent + 1
    else
        D.stats.errors = D.stats.errors + 1
    end
    D.lastSend = now
    D.burst = D.burst + 1
    local gap = D.SEND_GAP
    if D.burst >= D.BURST then
        D.burst = 0
        gap = D.BURST_PAUSE
    end
    D.nextSend = now + gap
    if #D.queue > 0 then
        D.startFlush(gap)
    end
end

function D.sendNotes(id)
    id = D.numberOrNil(id)
    if not D.inGuild() then
        D.say(L.INST_SEND_NO_GUILD)
        return 0
    end
    if not D.registerPrefix() then
        D.say(L.INST_SEND_NO_PREFIX)
        return 0
    end
    local list = id and D.notes(id, false) or D.EMPTY
    local bosses = id and D.ownBossList(id) or D.EMPTY
    if #list == 0 and #bosses == 0 then
        D.say(L.INST_SEND_NONE)
        return 0
    end
    local count, bossCount = 0, 0
    for index = 1, #list do
        if D.enqueue(D.encode(id, list[index])) then
            count = count + 1
        end
    end
    for index = 1, #bosses do
        if D.enqueue(D.encodeBoss(id, bosses[index].key, bosses[index].pos)) then
            bossCount = bossCount + 1
        end
    end
    D.stats.bossSent = D.stats.bossSent + bossCount
    D.say(string.format(L.INST_SEND_QUEUED, count, bossCount))
    return count + bossCount
end

function D.accepting()
    return D.db().instanceNotesAccept ~= false
end

function D.receive(prefix, text, channel, sender)
    if D.isSecret(prefix) or D.isSecret(text) or D.isSecret(channel) or D.isSecret(sender) then
        return
    end
    if prefix ~= D.PREFIX or channel ~= D.GUILD then
        return
    end
    if type(text) ~= "string" or text == "" or string.len(text) > D.MAX_BYTES then
        return
    end
    if type(sender) ~= "string" or sender == "" then
        return
    end
    local name = D.strip(sender)
    if type(name) ~= "string" or name == "" or name == D.playerName() then
        return
    end
    D.stats.received = D.stats.received + 1
    local id, view, floor, x, y, kind, rest = D.parse(text)
    if id and D.SHARE_KINDS[kind] then
        D.receiveShared(id, view, floor, x, y, kind, rest, name)
        return
    end
    if not D.accepting() then
        D.stats.ignored = D.stats.ignored + 1
        return
    end
    if not id then
        D.stats.errors = D.stats.errors + 1
        return
    end
    if kind == D.BOSS_KIND then
        D.receiveBoss(id, view, floor, x, y, rest, name)
        return
    end
    local note, reason = D.addNote(id, view, floor, x, y, kind, rest, name)
    if not note then
        if reason == "dup" then
            D.stats.duplicates = D.stats.duplicates + 1
        else
            D.stats.errors = D.stats.errors + 1
        end
        return
    end
    D.stats.added = D.stats.added + 1
    D.incoming[name] = (D.incoming[name] or 0) + 1
    D.scheduleSummary()
    if D.isShown() and D.state.id == id then
        D.refresh()
    end
end

function D.scheduleSummary()
    if D.summaryPending then
        return
    end
    D.summaryPending = true
    if not D.after(D.SUMMARY_DELAY, D.summary) then
        D.summaryPending = false
        D.summary()
    end
end

function D.summary()
    D.summaryPending = false
    local names = {}
    for name in pairs(D.incoming) do
        names[#names + 1] = name
    end
    table.sort(names)
    for index = 1, #names do
        D.say(string.format(L.INST_RECEIVED, D.incoming[names[index]], names[index]))
    end
    D.incoming = {}
    names = {}
    for name in pairs(D.incomingBoss) do
        names[#names + 1] = name
    end
    table.sort(names)
    for index = 1, #names do
        D.say(string.format(L.INST_RECEIVED_BOSS, D.incomingBoss[names[index]], names[index]))
    end
    D.incomingBoss = {}
end

function D.setFont(fontString, names)
    for index = 1, #names do
        local object = _G[names[index]]
        if object ~= nil and pcall(fontString.SetFontObject, fontString, object) then
            return true
        end
    end
    return false
end

function D.fill(parent, layer, color)
    local texture = parent:CreateTexture(nil, layer)
    texture:SetAllPoints(parent)
    texture:SetColorTexture(color[1], color[2], color[3], color[4])
    return texture
end

function D.text(parent, fonts, layer)
    local fontString = parent:CreateFontString(nil, layer or "OVERLAY")
    D.setFont(fontString, fonts)
    return fontString
end

function D.oneLine(fontString, justify)
    fontString:SetJustifyH(justify or "LEFT")
    D.try(fontString, "SetWordWrap", false)
    D.try(fontString, "SetMaxLines", 1)
end

function D.fileExists(path)
    if type(path) ~= "string" then
        return false
    end
    if type(GetFileIDFromPath) ~= "function" then
        return true
    end
    local cached = D.fileCache[path]
    if cached ~= nil then
        return cached
    end
    local fileID = D.numberOrNil(D.pcallValue(GetFileIDFromPath, path))
    local found = fileID ~= nil and fileID > 0
    D.fileCache[path] = found
    return found
end

function D.atlasExists(name)
    if type(C_Texture) ~= "table" or type(C_Texture.GetAtlasInfo) ~= "function" then
        return false
    end
    return type(D.pcallValue(C_Texture.GetAtlasInfo, name)) == "table"
end

function D.chosenStyle()
    if D.buildStyle then
        return D.buildStyle
    end
    local style = D.db().messengerStyle
    if not D.STYLE_NAMES[style] then
        return "game"
    end
    return style
end

function D.makeFrame(kind, name, parent, template)
    local ok, frame = pcall(CreateFrame, kind, name, parent, template)
    if ok and type(frame) == "table" then
        return frame
    end
    if name then
        local existing = _G[name]
        if type(existing) == "table" then
            return existing
        end
    end
    return CreateFrame(kind, name, parent)
end

function D.flatStyle(frame, style)
    frame.styleMode = "flat"
    frame.flatFill = D.fill(frame, "BACKGROUND", style.flat)
end

function D.applyStyle(frame, style)
    if frame.styleMode == nil then
        local backdrop = style.backdrop
        local ok = false
        if type(frame.SetBackdrop) == "function"
            and D.fileExists(backdrop.bgFile) and D.fileExists(backdrop.edgeFile) then
            ok = pcall(frame.SetBackdrop, frame, backdrop)
        end
        if ok then
            frame.styleMode = "backdrop"
        else
            D.flatStyle(frame, style)
        end
    end
    local background, border = style.background, style.border
    if frame.styleMode == "backdrop" then
        pcall(frame.SetBackdropColor, frame, background[1], background[2], background[3], background[4])
        pcall(frame.SetBackdropBorderColor, frame, border[1], border[2], border[3], border[4])
    elseif frame.styleMode == "flat" then
        local color = style.flat
        frame.flatFill:SetColorTexture(color[1], color[2], color[3], color[4])
    end
end

function D.popupFrame(parent)
    local frame
    if D.chosenStyle() == "flat" then
        frame = CreateFrame("Frame", nil, parent)
        D.flatStyle(frame, D.STYLE_POPUP)
    else
        frame = D.makeFrame("Frame", nil, parent, "BackdropTemplate")
    end
    D.applyStyle(frame, D.STYLE_POPUP)
    return frame
end

function D.flatButton(parent, width, height, label)
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(width, height)
    button.flatFill = D.fill(button, "BACKGROUND", D.COLOR_BUTTON)
    local highlight = button:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints(button)
    highlight:SetColorTexture(1, 1, 1, 0.08)
    button.label = D.text(button, D.FONT_SMALL)
    button.label:SetPoint("CENTER", button, "CENTER", 0, 0)
    button.label:SetText(label)
    return button
end

function D.stdButton(parent, width, height, label)
    if D.chosenStyle() ~= "flat" then
        local ok, button = pcall(CreateFrame, "Button", nil, parent, "UIPanelButtonTemplate")
        if ok and type(button) == "table" and pcall(button.SetText, button, label) then
            button:SetSize(width, height)
            return button
        end
        if ok and type(button) == "table" then
            D.try(button, "Hide")
        end
    end
    return D.flatButton(parent, width, height, label)
end

function D.setLabel(button, text)
    if button.label then
        button.label:SetText(text)
    else
        pcall(button.SetText, button, text)
    end
end

function D.markButton(button, selected)
    if button.flatFill then
        local color = selected and D.COLOR_SELECTED or D.COLOR_BUTTON
        button.flatFill:SetColorTexture(color[1], color[2], color[3], color[4])
    end
    if selected then
        D.try(button, "LockHighlight")
    else
        D.try(button, "UnlockHighlight")
    end
    button.selected = selected and true or false
end

function D.stdInput(parent, maxLetters)
    local box
    if D.chosenStyle() ~= "flat" then
        local ok, created = pcall(CreateFrame, "EditBox", nil, parent, "InputBoxTemplate")
        if ok and type(created) == "table" then
            box = created
            box.templated = true
        end
    end
    if not box then
        box = CreateFrame("EditBox", nil, parent)
        D.fill(box, "BACKGROUND", D.COLOR_FIELD)
        D.try(box, "SetTextInsets", 6, 6, 0, 0)
        D.setFont(box, D.FONT_INPUT)
    end
    box:SetAutoFocus(false)
    box:SetMaxLetters(maxLetters)
    return box
end

function D.textCloseButton(parent, frame)
    local close = CreateFrame("Button", nil, parent)
    close:SetSize(24, 24)
    close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -12, -8)
    local highlight = close:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints(close)
    highlight:SetColorTexture(0.8, 0.2, 0.2, 0.5)
    local cross = D.text(close, D.FONT_TITLE)
    cross:SetPoint("CENTER", close, "CENTER", 0, 0)
    cross:SetText("X")
    return close
end

function D.createWindowFrame(chosen)
    if chosen == "game" then
        local ok, frame = pcall(CreateFrame, "Frame", D.NAME, UIParent, "ButtonFrameTemplate")
        if ok and type(frame) == "table" then
            if type(ButtonFrameTemplate_HidePortrait) == "function" then
                pcall(ButtonFrameTemplate_HidePortrait, frame)
            end
            if type(ButtonFrameTemplate_HideButtonBar) == "function" then
                pcall(ButtonFrameTemplate_HideButtonBar, frame)
            end
            if type(frame.Inset) == "table" then
                D.try(frame.Inset, "Hide")
            end
            return frame, "game"
        end
    end
    local frame
    local existing = _G[D.NAME]
    if type(existing) == "table" then
        frame = existing
    elseif chosen == "flat" then
        frame = CreateFrame("Frame", D.NAME, UIParent)
        D.flatStyle(frame, D.STYLE_WINDOW)
    else
        frame = D.makeFrame("Frame", D.NAME, UIParent, "BackdropTemplate")
    end
    D.applyStyle(frame, D.STYLE_WINDOW)
    return frame, frame.styleMode == "backdrop" and "classic" or "flat"
end

function D.screenSize()
    if type(UIParent) ~= "table" then
        return nil
    end
    local width = D.numberOrNil(D.pcallValue(UIParent.GetWidth, UIParent))
    local height = D.numberOrNil(D.pcallValue(UIParent.GetHeight, UIParent))
    if not width or not height or width <= 0 or height <= 0 then
        return nil
    end
    return width, height
end

function D.clampSize(width, height)
    local screenWidth, screenHeight = D.screenSize()
    width = math.max(width, D.MIN_WIDTH)
    height = math.max(height, D.MIN_HEIGHT)
    if screenWidth then
        width = math.min(width, screenWidth)
        height = math.min(height, screenHeight)
    end
    return math.floor(width), math.floor(height)
end

function D.defaultSize()
    local width, height = D.WIDTH, D.HEIGHT
    local screenWidth, screenHeight = D.screenSize()
    if screenWidth then
        width = math.min(width, screenWidth * D.SCREEN_SHARE)
        height = math.min(height, screenHeight * D.SCREEN_SHARE)
    end
    return D.clampSize(width, height)
end

function D.windowStore(create)
    local db = D.db()
    if db == D.EMPTY then
        return nil
    end
    local saved = db.instanceWindow
    if type(saved) ~= "table" then
        if not create then
            return nil
        end
        saved = {}
        db.instanceWindow = saved
    end
    return saved
end

function D.savedGeometry()
    local saved = D.windowStore(false)
    if not saved then
        return nil
    end
    local x, y = D.numberOrNil(saved.x), D.numberOrNil(saved.y)
    local width, height = D.numberOrNil(saved.w), D.numberOrNil(saved.h)
    if not x or not y or not width or not height then
        return nil
    end
    width, height = D.clampSize(width, height)
    local screenWidth, screenHeight = D.screenSize()
    if screenWidth and (x < -1 or y > 1 or x + width > screenWidth + 1
        or height - y > screenHeight + 1) then
        saved.x, saved.y, saved.w, saved.h = nil, nil, nil, nil
        return nil
    end
    return x, y, width, height
end

function D.saveGeometry()
    local window = D.window
    if not window then
        return
    end
    local frame = window.frame
    local left = D.numberOrNil(D.call(frame, "GetLeft"))
    local top = D.numberOrNil(D.call(frame, "GetTop"))
    local width = D.numberOrNil(D.call(frame, "GetWidth"))
    local height = D.numberOrNil(D.call(frame, "GetHeight"))
    local _, screenHeight = D.screenSize()
    local saved = D.windowStore(true)
    if not saved or not left or not top or not width or not height or not screenHeight then
        return
    end
    saved.x = math.floor(left + 0.5)
    saved.y = math.floor(top - screenHeight + 0.5)
    saved.w = math.floor(width + 0.5)
    saved.h = math.floor(height + 0.5)
    D.try(frame, "SetUserPlaced", false)
end

function D.placeWindow()
    local frame = D.window.frame
    frame:ClearAllPoints()
    local x, y, width, height = D.savedGeometry()
    if x then
        frame:SetSize(width, height)
        frame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", x, y)
        D.placed = "saved"
        return
    end
    width, height = D.defaultSize()
    frame:SetSize(width, height)
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    D.placed = "center"
end

function D.setBounds(frame)
    local screenWidth, screenHeight = D.screenSize()
    local maxWidth = screenWidth or D.WIDTH * 2
    local maxHeight = screenHeight or D.HEIGHT * 2
    D.try(frame, "SetResizable", true)
    if not D.try(frame, "SetResizeBounds", D.MIN_WIDTH, D.MIN_HEIGHT, maxWidth, maxHeight) then
        D.try(frame, "SetMinResize", D.MIN_WIDTH, D.MIN_HEIGHT)
        D.try(frame, "SetMaxResize", maxWidth, maxHeight)
    end
end

function D.buildDragArea(window, frame, height, rightGap)
    local bar = CreateFrame("Frame", nil, frame)
    bar:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    bar:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -rightGap, 0)
    bar:SetHeight(height)
    bar:EnableMouse(true)
    bar:RegisterForDrag("LeftButton")
    bar:SetScript("OnDragStart", D.safe(function()
        frame:StartMoving()
    end))
    bar:SetScript("OnDragStop", D.safe(function()
        frame:StopMovingOrSizing()
        D.saveGeometry()
    end))
    window.titleBar = bar
    return bar
end

function D.buildTitleBar(window, frame)
    local close
    if window.mode == "game" then
        local titled = false
        if type(frame.SetTitle) == "function" then
            titled = pcall(frame.SetTitle, frame, L.INST_TITLE)
        end
        if not titled then
            local container = frame.TitleContainer
            local titleText = type(container) == "table" and container.TitleText or frame.TitleText
            if type(titleText) == "table" and type(titleText.SetText) == "function" then
                titled = pcall(titleText.SetText, titleText, L.INST_TITLE)
            end
        end
        local bar = D.buildDragArea(window, frame, 24, 28)
        if not titled then
            local title = D.text(bar, D.FONT_TITLE)
            title:SetPoint("TOP", frame, "TOP", 0, -6)
            title:SetText(L.INST_TITLE)
        end
        close = frame.CloseButton
        if type(close) ~= "table" or type(close.SetScript) ~= "function" then
            local ok, created = pcall(CreateFrame, "Button", nil, frame, "UIPanelCloseButton")
            if ok and type(created) == "table" then
                close = created
                close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -2, -2)
            else
                close = D.textCloseButton(frame, frame)
            end
        end
    else
        local bar = D.buildDragArea(window, frame, window.top, 0)
        local flat = D.chosenStyle() == "flat"
        local title = D.text(bar, D.FONT_TITLE)
        local header = bar:CreateTexture(nil, "ARTWORK")
        header:SetSize(360, 64)
        header:SetPoint("TOP", frame, "TOP", 0, 12)
        local textured = false
        if not flat and D.fileExists(D.HEADER_TEXTURE[1]) then
            textured = D.try(header, "SetTexture", D.HEADER_TEXTURE[1])
        end
        if textured then
            title:SetPoint("TOP", header, "TOP", 0, -14)
        else
            header:Hide()
            local inset = frame.styleMode == "backdrop" and 11 or 0
            local fill = bar:CreateTexture(nil, "BACKGROUND")
            fill:SetPoint("TOPLEFT", bar, "TOPLEFT", inset, -inset)
            fill:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", -inset, 0)
            fill:SetColorTexture(D.COLOR_BAR[1], D.COLOR_BAR[2], D.COLOR_BAR[3], D.COLOR_BAR[4])
            title:SetPoint("LEFT", bar, "LEFT", inset + 12, -inset / 2)
            title:SetTextColor(1, 1, 1)
        end
        title:SetText(L.INST_TITLE)
        if not flat then
            local ok, created = pcall(CreateFrame, "Button", nil, bar, "UIPanelCloseButton")
            if ok and type(created) == "table" then
                close = created
                close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -4, -4)
            end
        end
        if not close then
            close = D.textCloseButton(bar, frame)
        end
    end
    close:SetScript("OnClick", D.safe(function()
        frame:Hide()
    end))
    window.close = close
end

function D.buildHeader(window, frame)
    local margin, top = window.margin, window.top
    local list = D.stdButton(frame, 170, 24, L.INST_CHOOSE)
    list:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -margin, -top - 2)
    list:SetScript("OnClick", D.safe(D.toggleList))
    window.listButton = list
    local send = D.stdButton(frame, 200, 24, L.INST_SEND)
    send:SetPoint("RIGHT", list, "LEFT", -D.GAP, 0)
    send:SetScript("OnClick", D.safe(D.sendCurrent))
    window.sendButton = send
    local name = D.text(frame, D.FONT_LARGE)
    name:SetPoint("TOPLEFT", frame, "TOPLEFT", margin + 4, -top - 6)
    name:SetPoint("RIGHT", send, "LEFT", -D.GAP, 0)
    D.oneLine(name)
    window.nameText = name

    local rowY = -top - D.HEAD_HEIGHT
    window.viewButtons = {}
    local art = D.stdButton(frame, D.VIEW_BUTTON, 22, L.INST_VIEW_ART)
    art:SetPoint("TOPLEFT", frame, "TOPLEFT", margin, rowY)
    art:SetScript("OnClick", D.safe(function()
        D.setView("art")
    end))
    window.viewButtons.art = art
    local world = D.stdButton(frame, D.VIEW_BUTTON, 22, L.INST_VIEW_WORLD)
    world:SetPoint("LEFT", art, "RIGHT", D.GAP, 0)
    world:SetScript("OnClick", D.safe(function()
        D.setView("world")
    end))
    window.viewButtons.world = world
    local floorLabel = D.text(frame, D.FONT_TEXT)
    floorLabel:SetText(L.INST_FLOOR)
    window.floorLabel = floorLabel
    local terrain = D.stdButton(frame, D.VIEW_BUTTON, 22, L.INST_TERRAIN_ON)
    terrain:SetScript("OnClick", D.safe(D.toggleTerrain))
    terrain:Hide()
    window.terrainButton = terrain
end

function D.floorLabel(floor)
    if floor.number == 0 then
        return L.INST_FLOOR_MAP
    end
    return tostring(floor.number)
end

function D.terrainShown()
    return D.db().instanceTerrain ~= false
end

function D.toggleTerrain()
    local db = D.db()
    if db == D.EMPTY then
        return
    end
    db.instanceTerrain = not D.terrainShown()
    D.refresh()
end

function D.floorButton(window, index)
    local button = D.floorButtons[index]
    if button then
        return button
    end
    button = D.stdButton(window.frame, D.FLOOR_BUTTON, 22, tostring(index))
    button.position = index
    button:SetScript("OnClick", D.safe(function(self)
        D.setFloor(self.position)
    end))
    D.floorButtons[index] = button
    return button
end

function D.buildCanvas(window, frame)
    local margin, top = window.margin, window.top
    local canvas = CreateFrame("Frame", nil, frame)
    canvas:SetPoint("TOPLEFT", frame, "TOPLEFT", margin, -top - D.HEAD_HEIGHT - D.BAR_HEIGHT)
    canvas:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -margin - D.SIDE_WIDTH - D.GAP, margin + D.STATUS_HEIGHT)
    local background = D.fill(canvas, "BACKGROUND", D.COLOR_CANVAS)
    D.try(background, "SetDrawLayer", "BACKGROUND", -8)
    D.try(canvas, "SetClipsChildren", true)
    canvas:EnableMouse(true)
    D.try(canvas, "EnableMouseWheel", true)
    canvas:SetScript("OnMouseWheel", D.safe(D.onWheel))
    canvas:SetScript("OnMouseDown", D.safe(D.onMouseDown))
    canvas:SetScript("OnMouseUp", D.safe(D.onMouseUp))
    canvas:SetScript("OnUpdate", D.safe(D.onUpdate))
    canvas:SetScript("OnHide", D.safe(function()
        D.drag = nil
        D.endBossDrag()
    end))
    window.canvas = canvas
    local empty = D.text(canvas, D.FONT_TEXT)
    empty:SetPoint("CENTER", canvas, "CENTER", 0, 0)
    empty:SetText(L.INST_EMPTY_VIEW)
    empty:Hide()
    window.empty = empty
end

function D.buildStatus(window, frame)
    local margin = window.margin
    local status = D.text(frame, D.FONT_SMALL)
    status:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", margin + 2, margin + 3)
    D.oneLine(status)
    status:SetText(L.INST_HINT)
    window.status = status
    local bosses = D.text(frame, D.FONT_DIM)
    bosses:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -margin - D.GRIP - 4, margin + 3)
    D.oneLine(bosses, "RIGHT")
    window.bossText = bosses
end

function D.buildGrip(window, frame)
    local grip = CreateFrame("Button", nil, frame)
    grip:SetSize(D.GRIP, D.GRIP)
    grip:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -3, 3)
    local textured = false
    if D.fileExists(D.GRIP_UP) then
        textured = D.try(grip, "SetNormalTexture", D.GRIP_UP)
        D.try(grip, "SetPushedTexture", D.GRIP_DOWN)
        D.try(grip, "SetHighlightTexture", D.GRIP_HIGHLIGHT)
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
    grip:SetScript("OnMouseDown", D.safe(function()
        D.try(frame, "StartSizing", "BOTTOMRIGHT")
    end))
    grip:SetScript("OnMouseUp", D.safe(function()
        D.try(frame, "StopMovingOrSizing")
        D.saveGeometry()
        D.refresh()
    end))
    window.grip = grip
end

function D.buildList(window, frame)
    local popup = D.popupFrame(frame)
    popup:SetSize(D.LIST_WIDTH, D.LIST_ROWS * D.LIST_ROW + 12)
    popup:SetPoint("TOPRIGHT", window.listButton, "BOTTOMRIGHT", 0, -2)
    D.try(popup, "SetFrameStrata", "DIALOG")
    popup:EnableMouse(true)
    window.listHandle = D.scrollAttach(popup, D.safe(D.listWheel), 3 * D.LIST_ROW, D.SCROLL_PRIORITY_LIST)
    popup:Hide()
    window.list = popup
    for index = 1, D.LIST_ROWS do
        local row = CreateFrame("Button", nil, popup)
        row:SetSize(D.LIST_WIDTH - 12, D.LIST_ROW)
        row:SetPoint("TOPLEFT", popup, "TOPLEFT", 6, -6 - (index - 1) * D.LIST_ROW)
        local highlight = row:CreateTexture(nil, "HIGHLIGHT")
        highlight:SetAllPoints(row)
        highlight:SetColorTexture(1, 1, 1, 0.1)
        row.selection = D.fill(row, "BACKGROUND", D.COLOR_SELECTED)
        row.selection:Hide()
        row.label = D.text(row, D.FONT_TEXT)
        row.label:SetPoint("LEFT", row, "LEFT", 6, 0)
        row.label:SetPoint("RIGHT", row, "RIGHT", -6, 0)
        D.oneLine(row.label)
        row:SetScript("OnClick", D.safe(function(self)
            if self.id then
                D.hideList()
                D.show(self.id)
            end
        end))
        D.scrollRow(window.listHandle, row, D.safe(D.listWheel))
        D.listRows[index] = row
    end
end

function D.buildMenu(window, frame)
    local menu = D.popupFrame(frame)
    menu:SetSize(D.MENU_WIDTH, D.MENU_HEIGHT)
    D.try(menu, "SetFrameStrata", "DIALOG")
    menu:EnableMouse(true)
    menu:Hide()
    window.menu = menu
    local title = D.text(menu, D.FONT_TITLE)
    title:SetPoint("TOPLEFT", menu, "TOPLEFT", 10, -10)
    title:SetText(L.INST_MENU_TITLE)
    menu.title = title
    local box = D.stdInput(menu, 120)
    box:SetSize(D.MENU_WIDTH - 24, 22)
    box:SetPoint("TOPLEFT", menu, "TOPLEFT", 14, -30)
    box:SetScript("OnEnterPressed", D.safe(function()
        D.commitMenu("note")
    end))
    box:SetScript("OnEscapePressed", D.safe(D.hideMenu))
    menu.box = box
    menu.buttons = {}
    local labels = { { "boss", L.INST_MENU_BOSS }, { "quest", L.INST_MENU_QUEST }, { "note", L.INST_MENU_NOTE } }
    local width = math.floor((D.MENU_WIDTH - 20 - 2 * 4) / 3)
    for index = 1, #labels do
        local kind = labels[index][1]
        local button = D.stdButton(menu, width, 22, labels[index][2])
        button:SetPoint("TOPLEFT", menu, "TOPLEFT", 10 + (index - 1) * (width + 4), -62)
        button:SetScript("OnClick", D.safe(function()
            D.commitMenu(kind)
        end))
        button.kind = kind
        menu.buttons[kind] = button
    end
    local cancel = D.stdButton(menu, 110, 22, L.INST_MENU_CANCEL)
    cancel:SetPoint("BOTTOMRIGHT", menu, "BOTTOMRIGHT", -10, 10)
    cancel:SetScript("OnClick", D.safe(D.hideMenu))
    menu.cancel = cancel
end

function D.registerSpecial()
    if type(UISpecialFrames) ~= "table" then
        return
    end
    for index = 1, #UISpecialFrames do
        if UISpecialFrames[index] == D.NAME then
            return
        end
    end
    table.insert(UISpecialFrames, D.NAME)
end

function D.build()
    if type(CreateFrame) ~= "function" or not UIParent then
        return nil
    end
    local window = {}
    D.buildStyle = nil
    D.buildStyle = D.chosenStyle()
    local frame, mode = D.createWindowFrame(D.buildStyle)
    window.frame = frame
    window.mode = mode
    local layout = D.LAYOUTS[mode] or D.LAYOUTS.classic
    window.margin = layout.margin
    window.top = layout.top
    frame:Hide()
    frame:SetFrameStrata("HIGH")
    frame:SetSize(D.WIDTH, D.HEIGHT)
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    frame:EnableMouse(true)
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    D.try(frame, "SetToplevel", true)
    D.try(frame, "SetDontSavePosition", true)
    D.setBounds(frame)
    D.buildTitleBar(window, frame)
    D.buildHeader(window, frame)
    D.buildCanvas(window, frame)
    D.buildLegend(window, frame)
    D.buildTabs(window, frame)
    D.buildSide(window, frame)
    D.buildGhost(window, frame)
    D.buildStatus(window, frame)
    D.buildGrip(window, frame)
    D.buildList(window, frame)
    D.buildMenu(window, frame)
    D.buildBossMenu(window, frame)
    frame:SetScript("OnHide", D.safe(D.onHide))
    frame:SetScript("OnShow", D.safe(D.syncOverlays))
    frame:SetScript("OnSizeChanged", D.safe(D.refresh))
    D.registerSpecial()
    return window
end

function D.getWindow()
    if D.window then
        return D.window
    end
    if D.broken then
        return nil
    end
    D.window = nil
    local ok, window = pcall(D.build)
    if ok and type(window) == "table" then
        D.window = window
        return window
    end
    D.broken = true
    D.fail(window)
    local partial = _G[D.NAME]
    if type(partial) == "table" then
        D.try(partial, "Hide")
    end
    return nil
end

function D.isShown()
    local window = D.window
    if not window then
        return false
    end
    return D.bool(window.frame.IsShown, window.frame)
end

function D.hideOverlaysOn()
    return D.db().instanceHideOverlays ~= false
end

function D.syncOverlays()
    if type(ns.setOverlaysSuppressed) ~= "function" then
        return false
    end
    local wanted = D.isShown() and D.hideOverlaysOn()
    local ok, changed = pcall(ns.setOverlaysSuppressed, wanted, "instance")
    return ok and changed == true
end

function D.releaseOverlays()
    if type(ns.setOverlaysSuppressed) == "function" then
        pcall(ns.setOverlaysSuppressed, false, "instance")
    end
end

function D.onHide()
    D.releaseOverlays()
    D.hideLoot()
    D.drag = nil
    D.endBossDrag()
    D.hideBossMenu()
    D.hideList()
    D.hideMenu()
    D.hideTooltip()
end

function D.hideTooltip()
    if type(GameTooltip) == "table" then
        pcall(GameTooltip.Hide, GameTooltip)
    end
end

function D.resetView(id, entry)
    D.state.id = id
    D.state.view = D.defaultView(entry, id)
    D.state.floor = nil
    D.state.jfloor = 1
    D.artFallback = nil
    D.resetArtState(entry)
    local floors = D.artFloors(entry)
    if #floors > 0 then
        D.state.floor = floors[1].index
    end
    D.state.zoom = 1
    D.state.panX = 0
    D.state.panY = 0
end

function D.show(id)
    local entry = D.entry(id)
    if not entry then
        return false
    end
    if D.state.id ~= id or not D.state.view then
        D.resetView(id, entry)
    end
    local store = D.windowStore(true)
    if store then
        store.id = id
    end
    D.extern("refresh", id)
    D.hideMenu()
    D.refresh()
    return true
end

function D.pickDefault()
    local current, inside = D.currentInstance()
    if inside and current and D.entry(current) then
        return current
    end
    if D.state.id and D.entry(D.state.id) then
        return D.state.id
    end
    local store = D.windowStore(false)
    local saved = store and D.numberOrNil(store.id)
    if saved and D.entry(saved) then
        return saved
    end
    local list = D.list()
    return list[1] and list[1].id or nil
end

function D.open(id)
    if not D.data() then
        D.say(L.INST_NO_DATA)
        return false
    end
    id = D.numberOrNil(id) or D.pickDefault()
    if not id or not D.entry(id) then
        D.say(L.INST_NO_DATA)
        return false
    end
    local window = D.getWindow()
    if not window then
        D.say(L.INST_UNAVAILABLE)
        return false
    end
    local wasShown = D.isShown()
    if not wasShown then
        D.placeWindow()
        D.pageKeys(window.frame)
    end
    window.frame:Show()
    if D.state.id ~= id then
        D.resetView(id, D.entry(id))
    end
    local shown = D.show(id)
    D.syncOverlays()
    return shown
end

function D.hide()
    if D.window then
        D.try(D.window.frame, "Hide")
    end
    D.releaseOverlays()
end

function D.toggle()
    if D.isShown() then
        D.hide()
        return
    end
    D.open()
end

function D.setView(view)
    local entry = D.entry(D.state.id)
    if not entry or not D.VIEWS[view] then
        return
    end
    if view == "art" and not D.hasArt(entry) then
        return
    end
    if view == "world" and not D.hasWorld(entry) then
        return
    end
    if view == "art" then
        D.artFallback = nil
        D.resetArtState(entry)
    end
    if D.state.view ~= view then
        D.state.view = view
        D.state.zoom = 1
        D.state.panX = 0
        D.state.panY = 0
        D.roomFollow = false
    end
    D.hideMenu()
    D.refresh()
end

function D.setFloor(position)
    local entry = D.entry(D.state.id)
    if D.state.view == "world" then
        local list = D.journalWorldList(entry)
        if list[position] then
            D.state.jfloor = position
            D.hideMenu()
            D.refresh()
        end
        return
    end
    local floors = D.artFloors(entry)
    local floor = floors[position]
    if not floor then
        return
    end
    if D.state.floor ~= floor.index then
        D.state.floor = floor.index
        D.state.zoom = 1
        D.state.panX = 0
        D.state.panY = 0
        D.roomFollow = false
    end
    D.hideMenu()
    D.refresh()
end

function D.canvasSize()
    local window = D.window
    local canvas = window and window.canvas
    if not canvas then
        return nil
    end
    local width = D.numberOrNil(D.call(canvas, "GetWidth"))
    local height = D.numberOrNil(D.call(canvas, "GetHeight"))
    if not width or not height or width <= 1 or height <= 1 then
        local frameWidth = D.numberOrNil(D.call(window.frame, "GetWidth")) or D.WIDTH
        local frameHeight = D.numberOrNil(D.call(window.frame, "GetHeight")) or D.HEIGHT
        width = frameWidth - 2 * window.margin - D.SIDE_WIDTH - D.GAP
        height = frameHeight - window.top - D.HEAD_HEIGHT - D.BAR_HEIGHT - window.margin - D.STATUS_HEIGHT
    end
    return math.max(width, 1), math.max(height, 1)
end

function D.currentLayout()
    local entry = D.entry(D.state.id)
    if not entry or not D.state.view then
        return nil
    end
    local width, height = D.canvasSize()
    if not width then
        return nil
    end
    local layout = D.layout(D.state.view, entry, width, height, D.state.zoom, D.state.panX, D.state.panY)
    if layout then
        D.state.zoom = layout.zoom
        D.state.panX = layout.panX
        D.state.panY = layout.panY
    end
    return layout
end

function D.texture(pool, slot, layer, canvas)
    local texture = pool[slot]
    if not texture then
        texture = (canvas or D.window.canvas):CreateTexture(nil, layer)
        pool[slot] = texture
    end
    return texture
end

function D.windowTarget()
    local target = D.windowTargetCache
    if not target then
        target = { window = true }
        D.windowTargetCache = target
    end
    target.textures = D.textures
    target.bosses = D.bossButtons
    target.canvas = D.window and D.window.canvas or nil
    target.state = D.state
    return target
end

function D.hidePool(pool, first)
    for index = first, #pool do
        D.try(pool[index], "Hide")
    end
end

function D.drawArt(layout, entry, target)
    target = target or D.windowTarget()
    local state = target.state
    local floor
    local floors = D.artFloors(entry)
    for position = 1, #floors do
        if floors[position].index == state.floor then
            floor = floors[position]
        end
    end
    floor = floor or floors[1]
    if not floor then
        return 0
    end
    state.floor = floor.index
    local pool = target.textures.art
    local canvas = target.canvas
    local count = 0
    local rects = D.artTiles(layout)
    target.artFailed = 0
    target.artByPath = 0
    target.artByID = 0
    target.artFirst = nil
    target.artFloor = floor.index
    for index = 1, #rects do
        local rect = rects[index]
        local fileID = D.numberOrNil(floor.tiles[rect.index])
        if fileID or floor.path then
            count = count + 1
            local texture = D.texture(pool, count, "ARTWORK", canvas)
            D.try(texture, "SetDrawLayer", "ARTWORK", 0)
            local method = D.loadTile(texture, floor, rect.index, fileID)
            if rect.index == 1 then
                target.artFirst = method or "none"
            end
            if method == "path" then
                target.artByPath = target.artByPath + 1
            elseif method == "id" then
                target.artByID = target.artByID + 1
            else
                target.artFailed = target.artFailed + 1
            end
            D.try(texture, "SetTexCoord", 0, rect.u, 0, rect.v)
            texture:ClearAllPoints()
            texture:SetPoint("TOPLEFT", canvas, "TOPLEFT", rect.x, -rect.y)
            texture:SetSize(rect.w, rect.h)
            if method then
                texture:Show()
            else
                texture:Hide()
            end
        end
    end
    D.hidePool(pool, count + 1)
    target.artTotal = count
    if target.textures.journal then
        D.hidePool(target.textures.journal, 1)
    end
    target.journalActive = nil
    target.journalFailed = nil
    D.drawPatches(layout, entry, floor, target)
    local missing = count > 0 and target.artFailed > count * D.ART_FAIL_SHARE
    D.setArtState(entry, floor.index, missing and "missing" or "ok")
    target.artMissing = missing
    return count
end

function D.drawWorld(layout, entry, target)
    target = target or D.windowTarget()
    if target.textures.patch then
        D.hidePool(target.textures.patch, 1)
    end
    target.journalPatches = 0
    if D.drawJournalWorld(layout, entry, target) then
        D.hidePool(target.textures.terrain, 1)
        D.hidePool(target.textures.wmo, 1)
        return 1
    end
    local canvas = target.canvas
    local count = 0
    local pool = target.textures.terrain
    local terrain = D.terrainShown() and D.terrainRects(layout, entry) or D.EMPTY
    for index = 1, #terrain do
        local rect = terrain[index]
        local texture = D.texture(pool, index, "BORDER", canvas)
        D.try(texture, "SetDrawLayer", "BORDER", 0)
        texture:SetTexture(rect.id)
        texture:ClearAllPoints()
        texture:SetPoint("TOPLEFT", canvas, "TOPLEFT", rect.x, -rect.y)
        texture:SetSize(rect.w, rect.h)
        texture:Show()
    end
    D.hidePool(pool, #terrain + 1)
    count = count + #terrain
    pool = target.textures.wmo
    local wmo = D.wmoRects(layout, entry)
    for index = 1, #wmo do
        local rect = wmo[index]
        local texture = D.texture(pool, index, "ARTWORK", canvas)
        D.try(texture, "SetDrawLayer", "ARTWORK", D.clamp(rect.group, 0, D.WMO_SUBLEVEL_MAX))
        texture:SetTexture(rect.id)
        texture:ClearAllPoints()
        texture:SetPoint("CENTER", canvas, "TOPLEFT", rect.x, -rect.y)
        texture:SetSize(rect.w, rect.h)
        D.try(texture, "SetRotation", rect.angle)
        texture:Show()
    end
    D.hidePool(pool, #wmo + 1)
    return count + #wmo
end

function D.iconSource(key)
    local cached = D.iconCache[key]
    if cached then
        return cached
    end
    local spec = D.ICONS[key] or D.ICONS.note
    local result
    for index = 1, #spec do
        local candidate = spec[index]
        if candidate.atlas and D.atlasExists(candidate.atlas) then
            result = { kind = "atlas", value = candidate.atlas }
            break
        end
        if candidate.file and D.fileExists(candidate.file) then
            result = { kind = "file", value = candidate.file }
            break
        end
    end
    result = result or { kind = "color", value = spec.color }
    D.iconCache[key] = result
    return result
end

function D.applyIcon(texture, key)
    local source = D.iconSource(key)
    local spec = D.ICONS[key] or D.ICONS.note
    local tint = spec.tint or D.COLOR_WHITE
    if source.kind == "atlas" and D.try(texture, "SetAtlas", source.value) then
        D.try(texture, "SetVertexColor", tint[1], tint[2], tint[3])
        return
    end
    if source.kind == "file" and D.try(texture, "SetTexture", source.value) then
        D.try(texture, "SetTexCoord", 0, 1, 0, 1)
        D.try(texture, "SetVertexColor", tint[1], tint[2], tint[3])
        return
    end
    local color = spec.color
    D.try(texture, "SetColorTexture", color[1], color[2], color[3], 1)
end

function D.marker(slot)
    local marker = D.markers[slot]
    if marker then
        return marker
    end
    marker = CreateFrame("Button", nil, D.window.canvas)
    marker:SetSize(D.MARKER_SIZE, D.MARKER_SIZE)
    marker.icon = marker:CreateTexture(nil, "OVERLAY")
    marker.icon:SetAllPoints(marker)
    marker:EnableMouse(true)
    marker:SetScript("OnEnter", D.safe(D.markerEnter))
    marker:SetScript("OnLeave", D.safe(D.hideTooltip))
    marker:SetScript("OnMouseUp", D.safe(D.markerClick))
    D.markers[slot] = marker
    return marker
end

function D.markerItems(entry, layout)
    local items = {}
    local id = D.state.id
    local notes = D.notes(id, false)
    for index = 1, #notes do
        local note = notes[index]
        if note.view == layout.view and (layout.view == "world" or note.floor == D.state.floor) then
            items[#items + 1] = { source = "note", icon = note.kind, kind = note.kind, title = note.text,
                note = note, x = note.x, y = note.y }
        end
    end
    return items
end

function D.drawMarkers(entry, layout)
    local width, height = layout.frameWidth, layout.frameHeight
    local items = D.markerItems(entry, layout)
    local canvas = D.window.canvas
    local used = 0
    for index = 1, #items do
        local item = items[index]
        local x, y = D.pointFromNorm(layout, item.x, item.y)
        if x >= 0 and x <= width and y >= 0 and y <= height then
            used = used + 1
            local marker = D.marker(used)
            marker.item = item
            if marker.iconKey ~= item.icon then
                D.applyIcon(marker.icon, item.icon)
                marker.iconKey = item.icon
            end
            marker:ClearAllPoints()
            marker:SetPoint("CENTER", canvas, "TOPLEFT", x, -y)
            marker:Show()
        end
    end
    for index = used + 1, #D.markers do
        D.markers[index].item = nil
        D.try(D.markers[index], "Hide")
    end
    return used
end

function D.addMarkerProvider(fn)
    if type(fn) ~= "function" then
        return false
    end
    for index = 1, #D.markerProviders do
        if D.markerProviders[index] == fn then
            return true
        end
    end
    D.markerProviders[#D.markerProviders + 1] = fn
    D.refresh()
    return true
end

function D.readExtra(raw, layout)
    raw = D.tableOrNil(raw)
    if not raw then
        return nil
    end
    local x, y = D.numberOrNil(raw.x), D.numberOrNil(raw.y)
    if not D.inUnit(x, y) then
        return nil
    end
    local view = raw.view
    if view ~= "art" and view ~= "world" then
        return nil
    end
    if view ~= layout.view then
        return nil
    end
    if view == "art" then
        local floor = D.numberOrNil(raw.floor)
        if floor and floor ~= D.state.floor then
            return nil
        end
    end
    return raw, x, y
end

function D.extraItems(id, entry, layout)
    local items = {}
    for index = 1, #D.markerProviders do
        local ok, list = pcall(D.markerProviders[index], id, entry, layout)
        if not ok then
            D.stats.providerErrors = D.stats.providerErrors + 1
            D.fail(list)
        elseif type(list) == "table" and not D.isSecretTable(list) then
            for position = 1, #list do
                if #items >= D.EXTRA_LIMIT then
                    break
                end
                local raw, x, y = D.readExtra(list[position], layout)
                if raw then
                    items[#items + 1] = { raw = raw, x = x, y = y }
                end
            end
        end
    end
    return items
end

function D.extraMarker(slot)
    local marker = D.extraMarkers[slot]
    if marker then
        return marker
    end
    local canvas = D.window.canvas
    marker = CreateFrame("Button", nil, canvas)
    marker:SetSize(D.EXTRA_SIZE, D.EXTRA_SIZE)
    marker.icon = marker:CreateTexture(nil, "OVERLAY")
    marker.icon:SetAllPoints(marker)
    marker:EnableMouse(true)
    local level = D.numberOrNil(D.call(canvas, "GetFrameLevel"))
    if level then
        D.try(marker, "SetFrameLevel", level + 4)
    end
    marker:SetScript("OnMouseUp", D.safe(D.extraClick))
    if type(ns.hoverRegister) == "function" then
        ns.hoverRegister(marker, D.safe(D.extraEnter), D.safe(D.extraLeave))
    end
    D.extraMarkers[slot] = marker
    return marker
end

function D.extraIcon(marker, raw)
    local icon = raw.icon
    local stamp = tostring(icon) .. (raw.atlas and ":a" or ":f")
    if marker.iconStamp == stamp then
        return
    end
    marker.iconStamp = stamp
    local texture = marker.icon
    if raw.atlas and type(icon) == "string" and D.try(texture, "SetAtlas", icon) then
        D.try(texture, "SetVertexColor", 1, 1, 1)
        return
    end
    if (type(icon) == "string" or type(icon) == "number") and D.try(texture, "SetTexture", icon) then
        D.try(texture, "SetTexCoord", 0, 1, 0, 1)
        D.try(texture, "SetVertexColor", 1, 1, 1)
        return
    end
    local gold = D.COLOR_GOLD
    D.try(texture, "SetColorTexture", gold[1], gold[2], gold[3], 1)
end

function D.extraSize(raw, zoom)
    local size = D.numberOrNil(raw.size) or D.EXTRA_SIZE
    size = D.clamp(size, D.EXTRA_SIZE_MIN, D.EXTRA_SIZE_MAX)
    return math.floor(size * D.clamp(zoom or 1, D.BOSS_SCALE_MIN, D.BOSS_SCALE_MAX) + 0.5)
end

function D.hideExtras(first)
    for index = first, #D.extraMarkers do
        local marker = D.extraMarkers[index]
        marker.item = nil
        marker.key = nil
        D.try(marker, "Hide")
    end
end

function D.drawExtras(entry, layout)
    if #D.markerProviders == 0 then
        D.hideExtras(1)
        return 0
    end
    local items = D.extraItems(D.state.id, entry, layout)
    local canvas = D.window.canvas
    local used = 0
    for index = 1, #items do
        local item = items[index]
        local x, y = D.pointFromNorm(layout, item.x, item.y)
        if x >= 0 and x <= layout.frameWidth and y >= 0 and y <= layout.frameHeight then
            used = used + 1
            local marker = D.extraMarker(used)
            local raw = item.raw
            marker.item = raw
            marker.key = raw.key
            D.extraIcon(marker, raw)
            local size = D.extraSize(raw, layout.zoom)
            marker:SetSize(size, size)
            marker:ClearAllPoints()
            marker:SetPoint("CENTER", canvas, "TOPLEFT", x, -y)
            marker:Show()
        end
    end
    D.hideExtras(used + 1)
    return used
end

function D.extraClick(marker, button)
    local raw = marker.item
    if not raw then
        return
    end
    local fn
    if button == "RightButton" then
        fn = raw.onRightClick
    elseif button == "LeftButton" then
        fn = raw.onClick
    end
    if type(fn) ~= "function" then
        return
    end
    D.extraLeave()
    local ok, err = pcall(fn, marker, raw)
    if not ok then
        D.fail(err)
    end
end

function D.tipFrame()
    if type(ns.tip) ~= "function" then
        return nil
    end
    local tip = D.pcallValue(ns.tip)
    if type(tip) ~= "table" then
        return nil
    end
    return tip
end

function D.extraEnter(marker)
    local raw = marker.item
    local tip = D.tipFrame()
    if not raw or not tip or D.bossDrag then
        return
    end
    if not D.try(tip, "SetOwner", marker, "ANCHOR_RIGHT") then
        return
    end
    local gold = D.COLOR_GOLD
    local label = D.stringOrNil(raw.label)
    if label then
        D.try(tip, "AddLine", label, gold[1], gold[2], gold[3])
    end
    local lines = D.tableOrNil(raw.lines)
    if lines then
        for index = 1, #lines do
            local line = lines[index]
            if type(line) == "string" then
                D.try(tip, "AddLine", line, 1, 1, 1, true)
            elseif D.tableOrNil(line) and D.stringOrNil(line[1]) then
                D.try(tip, "AddLine", line[1], D.numberOrNil(line[2]) or 1, D.numberOrNil(line[3]) or 1,
                    D.numberOrNil(line[4]) or 1, true)
            end
        end
    end
    D.try(tip, "Show")
end

function D.extraLeave()
    local tip = D.tipFrame()
    if tip then
        D.try(tip, "Hide")
    end
end

function D.addPanel(key, def)
    if type(key) ~= "string" or key == "" or key == D.PANEL_BOSSES or key == D.PANEL_LOOT
        or type(def) ~= "table" or type(def.build) ~= "function" then
        return false
    end
    if not D.panels[key] then
        D.panelOrder[#D.panelOrder + 1] = key
    end
    local old = D.panelFrames[key]
    if old and old.def ~= def then
        if D.panel == key then
            D.closePanel()
        end
        D.try(old.holder, "Hide")
        D.panelFrames[key] = nil
    end
    D.panels[key] = def
    D.renderTabs()
    return true
end

function D.panelShown()
    if D.panel and D.panels[D.panel] then
        return D.panel
    end
    if D.lootShown() then
        return D.PANEL_LOOT
    end
    return D.PANEL_BOSSES
end

function D.panelContainer(key)
    local built = D.panelFrames[key]
    if built then
        return built.frame and built or nil
    end
    local window = D.window
    local def = D.panels[key]
    if not window or not window.side or not def then
        return nil
    end
    local holder = CreateFrame("Frame", nil, window.frame)
    holder:SetPoint("TOPLEFT", window.side, "TOPLEFT", 0, 0)
    holder:SetPoint("BOTTOMRIGHT", window.side, "BOTTOMRIGHT", 0, 0)
    D.fill(holder, "BACKGROUND", D.COLOR_PANEL)
    D.try(holder, "SetClipsChildren", true)
    holder:EnableMouse(true)
    holder:Hide()
    local ok, frame = pcall(def.build, holder)
    if not ok then
        D.fail(frame)
        D.panelFrames[key] = { holder = holder, def = def }
        return nil
    end
    if type(frame) ~= "table" then
        frame = holder
    end
    if frame ~= holder and (D.numberOrNil(D.call(frame, "GetNumPoints")) or 0) == 0 then
        D.try(frame, "SetAllPoints", holder)
    end
    built = { holder = holder, frame = frame, def = def }
    D.panelFrames[key] = built
    return built
end

function D.closePanel()
    local key = D.panel
    D.panel = nil
    local built = key and D.panelFrames[key]
    if built and built.frame then
        if type(built.def.hide) == "function" then
            local ok, err = pcall(built.def.hide, built.frame)
            if not ok then
                D.fail(err)
            end
        end
        D.try(built.holder, "Hide")
    end
    local window = D.window
    if key and window and window.side and not D.lootShown() then
        D.try(window.side, "Show")
    end
end

function D.lootTarget()
    local id = D.state.id
    if D.loot and D.loot.id == id then
        local boss = D.bossByKey(id, D.loot.key)
        if boss then
            return boss
        end
    end
    if D.selected and D.selected.id == id then
        local boss = D.bossByKey(id, D.selected.key)
        if boss then
            return boss
        end
    end
    return D.bossList(id)[1]
end

function D.showPanel(key)
    local window = D.window
    if not window or not window.side or type(key) ~= "string" then
        return false
    end
    if key == D.PANEL_BOSSES then
        D.closePanel()
        D.hideLoot()
        D.try(window.side, "Show")
        D.renderTabs()
        D.refresh()
        return true
    end
    if key == D.PANEL_LOOT then
        local boss = D.lootTarget()
        if not boss then
            D.flashStatus(L.INST_PANEL_NO_BOSS)
            D.renderTabs()
            return false
        end
        D.selectBoss(D.state.id, boss.key, true)
        local opened = D.openLoot(D.state.id, boss)
        D.refresh()
        return opened
    end
    if not D.panels[key] then
        return false
    end
    local built = D.panelContainer(key)
    if not built then
        D.renderTabs()
        return false
    end
    D.hideLoot()
    if D.panel ~= key then
        D.closePanel()
    end
    D.panel = key
    D.try(window.side, "Hide")
    D.try(built.holder, "Show")
    D.try(built.frame, "Show")
    D.renderPanel(D.entry(D.state.id))
    D.renderTabs()
    return true
end

function D.renderPanel(entry)
    local key = D.panel
    local built = key and D.panelFrames[key]
    if not built or not built.frame then
        return
    end
    local window = D.window
    if window and window.side then
        D.try(window.side, "Hide")
    end
    D.try(built.holder, "Show")
    if type(built.def.refresh) == "function" then
        local ok, err = pcall(built.def.refresh, built.frame, D.state.id, entry)
        if not ok then
            D.fail(err)
        end
    end
end

function D.buildTabs(window, frame)
    local bar = CreateFrame("Frame", nil, frame)
    bar:SetPoint("TOPLEFT", window.canvas, "TOPRIGHT", D.GAP, 0)
    bar:SetSize(D.SIDE_WIDTH, D.TAB_HEIGHT)
    window.tabs = bar
end

function D.tabList()
    local list = {
        { key = D.PANEL_BOSSES, label = L.INST_PANEL_BOSSES },
        { key = D.PANEL_LOOT, label = L.INST_PANEL_LOOT },
    }
    for index = 1, #D.panelOrder do
        local key = D.panelOrder[index]
        local def = D.panels[key]
        if def then
            local label = def.label
            local text = key
            if type(label) == "string" then
                text = (type(ns.hasText) == "function" and ns.hasText(label)) and L[label] or label
            end
            list[#list + 1] = { key = key, label = text }
        end
    end
    return list
end

function D.tabButton(index)
    local button = D.tabButtons[index]
    if button then
        return button
    end
    button = D.stdButton(D.window.tabs, 60, D.TAB_HEIGHT, "")
    button:SetScript("OnClick", D.safe(function(self)
        if self.panelKey then
            D.showPanel(self.panelKey)
        end
    end))
    D.tabButtons[index] = button
    return button
end

function D.renderTabs()
    local window = D.window
    if not window or not window.tabs then
        return
    end
    local list = D.tabList()
    local count = #list
    local width = math.floor((D.SIDE_WIDTH - (count - 1) * D.TAB_GAP) / count)
    local active = D.panelShown()
    for index = 1, count do
        local tab = list[index]
        local button = D.tabButton(index)
        button.panelKey = tab.key
        button:SetSize(width, D.TAB_HEIGHT)
        button:ClearAllPoints()
        button:SetPoint("TOPLEFT", window.tabs, "TOPLEFT", (index - 1) * (width + D.TAB_GAP), 0)
        D.setLabel(button, tab.label)
        D.markButton(button, tab.key == active)
        button:Show()
    end
    for index = count + 1, #D.tabButtons do
        D.tabButtons[index].panelKey = nil
        D.try(D.tabButtons[index], "Hide")
    end
    D.info.tabs = count
    D.info.panel = active
end

function D.dot(slot)
    local dot = D.dots[slot]
    if not dot then
        dot = D.window.canvas:CreateTexture(nil, "OVERLAY")
        dot:SetSize(D.DOT_SIZE, D.DOT_SIZE)
        D.dots[slot] = dot
    end
    return dot
end

function D.drawDots(layout)
    local used = 0
    if layout and layout.view == "world" then
        local list, status = D.positions(D.state.id)
        D.info.position = status
        if list then
            local canvas = D.window.canvas
            for index = 1, #list do
                local unit = list[index]
                local x, y = D.worldPoint(layout, unit.north, unit.west)
                if x >= 0 and x <= layout.frameWidth and y >= 0 and y <= layout.frameHeight then
                    used = used + 1
                    local dot = D.dot(used)
                    local color = unit.player and D.COLOR_PLAYER or D.COLOR_PARTY
                    dot:SetColorTexture(color[1], color[2], color[3], color[4])
                    D.try(dot, "SetDrawLayer", "OVERLAY", unit.player and 7 or 6)
                    dot:ClearAllPoints()
                    dot:SetPoint("CENTER", canvas, "TOPLEFT", x, -y)
                    dot.unit = unit.unit or "player"
                    dot:Show()
                end
            end
        end
    else
        D.info.position = "art"
    end
    for index = used + 1, #D.dots do
        D.dots[index].unit = nil
        D.try(D.dots[index], "Hide")
    end
    D.info.dots = used
    return used
end

function D.renderHeader(entry)
    local window = D.window
    local name = D.displayName(D.state.id, entry)
    local title = name .. " - " .. D.kindText(entry)
    local room = D.headerRoom()
    if room then
        title = title .. "  \194\183  " .. string.format(L.INST_ROOM, D.roomLabel(room))
    end
    D.info.room = room and room.name or nil
    if (D.artFallback ~= nil and D.artFallback == D.state.id and D.state.view == "world")
        or (D.state.view == "world" and D.windowTarget().journalFailed) then
        title = title .. "  \194\183  " .. L.DUNGEON_MAP_ART_FALLBACK
    end
    window.nameText:SetText(title)
    local hasArt, hasWorld = D.hasArt(entry), D.hasWorld(entry)
    local both = hasArt and hasWorld
    for view, button in pairs(window.viewButtons) do
        if both then
            button:Show()
            D.markButton(button, D.state.view == view)
        else
            button:Hide()
        end
    end
    local floors = D.artFloors(entry)
    local active = D.state.floor
    if D.state.view == "world" then
        floors = D.journalWorldList(entry)
        active = floors[D.state.jfloor or 1] and floors[D.state.jfloor or 1].index
    end
    local showFloors = #floors > 1 and (D.state.view == "art" or D.state.view == "world")
    local anchor = both and window.viewButtons.world or nil
    window.floorLabel:ClearAllPoints()
    if anchor then
        window.floorLabel:SetPoint("LEFT", anchor, "RIGHT", 16, 0)
    else
        window.floorLabel:SetPoint("TOPLEFT", window.frame, "TOPLEFT", window.margin + 4,
            -window.top - D.HEAD_HEIGHT - 4)
    end
    if showFloors then
        window.floorLabel:Show()
    else
        window.floorLabel:Hide()
    end
    local count = showFloors and math.min(#floors, D.MAX_FLOORS) or 0
    local previous = window.floorLabel
    for position = 1, count do
        local button = D.floorButton(window, position)
        button:ClearAllPoints()
        button:SetPoint("LEFT", previous, "RIGHT", position == 1 and 8 or 4, 0)
        D.setLabel(button, D.floorLabel(floors[position]))
        button:SetWidth(floors[position].number == 0 and D.FLOOR_WIDE or D.FLOOR_BUTTON)
        D.markButton(button, floors[position].index == active)
        button:Show()
        previous = button
    end
    for position = count + 1, #D.floorButtons do
        D.try(D.floorButtons[position], "Hide")
    end
    local terrainButton = window.terrainButton
    if D.state.view == "world" and #D.terrainList(entry) > 0 and not D.windowTarget().journalActive then
        terrainButton:ClearAllPoints()
        terrainButton:SetPoint("LEFT", both and window.viewButtons.world or window.floorLabel,
            both and "RIGHT" or "LEFT", both and 16 or 0, 0)
        D.markButton(terrainButton, D.terrainShown())
        D.setLabel(terrainButton, D.terrainShown() and L.INST_TERRAIN_ON or L.INST_TERRAIN_OFF)
        terrainButton:Show()
    else
        terrainButton:Hide()
    end
    D.renderBossStatus()
end

function D.render()
    local window = D.window
    if not window or not D.isShown() then
        return
    end
    local entry = D.entry(D.state.id)
    if not entry then
        window.nameText:SetText(L.INST_NO_DATA)
        D.hideBosses(1)
        D.hideExtras(1)
        D.hidePool(D.textures.art, 1)
        D.hidePool(D.textures.terrain, 1)
        D.hidePool(D.textures.wmo, 1)
        D.hideJournal()
        return
    end
    if not D.state.view or (D.state.view == "art" and not D.hasArt(entry)) then
        D.state.view = D.defaultView(entry, D.state.id)
    end
    if D.artFallback ~= nil and D.artFallback ~= D.state.id then
        D.artFallback = nil
    end
    if D.artFallback ~= nil and D.state.view == "world" and D.hasArt(entry)
        and not D.artMissing(entry, D.state.floor) then
        D.artFallback = nil
        D.state.view = "art"
    end
    D.renderHeader(entry)
    D.renderSide(entry)
    local layout = D.currentLayout()
    D.lastLayout = layout
    if not layout then
        window.empty:Show()
        D.hidePool(D.textures.art, 1)
        D.hidePool(D.textures.terrain, 1)
        D.hidePool(D.textures.wmo, 1)
        D.hideJournal()
        D.drawDots(nil)
        D.info.tiles = 0
        D.info.markers = 0
        for index = 1, #D.markers do
            D.try(D.markers[index], "Hide")
        end
        D.hideBosses(1)
        D.hideExtras(1)
        return
    end
    window.empty:Hide()
    if layout.view == "art" then
        D.hidePool(D.textures.terrain, 1)
        D.hidePool(D.textures.wmo, 1)
        D.info.tiles = D.drawArt(layout, entry)
        if D.artMissing(entry, D.state.floor) and D.hasWorld(entry) and not D.fallbackRendering then
            D.useFallback()
            return
        end
    else
        D.hidePool(D.textures.art, 1)
        local target = D.windowTarget()
        local active, failed = target.journalActive, target.journalFailed
        D.info.tiles = D.drawWorld(layout, entry)
        if target.journalActive ~= active or target.journalFailed ~= failed then
            D.renderHeader(entry)
        end
    end
    D.info.markers = D.drawMarkers(entry, layout)
    D.info.extras = D.drawExtras(entry, layout)
    D.info.bosses = D.drawBosses(entry, layout)
    D.drawDots(layout)
end

function D.useFallback()
    D.state.view = "world"
    D.state.zoom = 1
    D.state.panX = 0
    D.state.panY = 0
    D.artFallback = D.state.id
    D.fallbackRendering = true
    local ok, err = pcall(D.render)
    D.fallbackRendering = false
    if not ok then
        error(err, 0)
    end
end

function D.refresh()
    if not D.isShown() then
        return
    end
    local ok, err = pcall(D.render)
    if not ok then
        D.fail(err)
    end
end

function D.cursor()
    local canvas = D.window and D.window.canvas
    if not canvas or type(GetCursorPosition) ~= "function" then
        return nil
    end
    local ok, cx, cy = pcall(GetCursorPosition)
    cx, cy = ok and D.numberOrNil(cx), ok and D.numberOrNil(cy)
    local scale = D.numberOrNil(D.call(canvas, "GetEffectiveScale")) or 1
    if scale <= 0 then
        scale = 1
    end
    local left = D.numberOrNil(D.call(canvas, "GetLeft"))
    local top = D.numberOrNil(D.call(canvas, "GetTop"))
    if not (cx and cy and left and top) then
        return nil
    end
    return cx / scale - left, top - cy / scale
end

function D.zoomAt(delta, x, y)
    local layout = D.lastLayout or D.currentLayout()
    if not layout then
        return
    end
    local old = D.state.zoom
    local new = old
    if delta > 0 then
        new = old * D.ZOOM_STEP
    elseif delta < 0 then
        new = old / D.ZOOM_STEP
    end
    new = D.clamp(new, D.ZOOM_MIN, D.ZOOM_MAX)
    if math.abs(new - old) < 0.0001 then
        return
    end
    x = x or layout.frameWidth / 2
    y = y or layout.frameHeight / 2
    local mx, my = x - layout.frameWidth / 2, y - layout.frameHeight / 2
    local k = new / old
    D.roomFollow = false
    D.state.panX = mx - (mx - D.state.panX) * k
    D.state.panY = my - (my - D.state.panY) * k
    D.state.zoom = new
    D.hideMenu()
    D.refresh()
end

function D.onWheel(_, delta)
    delta = D.numberOrNil(delta)
    if not delta then
        return
    end
    local x, y = D.cursor()
    D.zoomAt(delta, x, y)
end

function D.onMouseDown(_, button)
    if button ~= "LeftButton" then
        return
    end
    local x, y = D.cursor()
    if not x then
        return
    end
    D.hideMenu()
    D.hideBossMenu()
    D.hideList()
    D.drag = { x = x, y = y, panX = D.state.panX, panY = D.state.panY, moved = false }
end

function D.dragTo(x, y)
    local drag = D.drag
    if not drag or not x then
        return
    end
    local dx, dy = x - drag.x, y - drag.y
    if math.abs(dx) > 1 or math.abs(dy) > 1 then
        drag.moved = true
        D.roomFollow = false
    end
    D.state.panX = drag.panX + dx
    D.state.panY = drag.panY + dy
    D.refresh()
end

function D.onMouseUp(_, button)
    if button == "LeftButton" then
        if D.drag then
            D.dragTo(D.cursor())
        end
        D.drag = nil
        return
    end
    if button == "RightButton" then
        local x, y = D.cursor()
        if x then
            D.openMenu(x, y)
        end
    end
end

function D.onUpdate(_, elapsed)
    elapsed = D.numberOrNil(elapsed) or 0
    if D.bossDrag then
        D.bossDragUpdate()
    end
    if D.drag then
        if type(IsMouseButtonDown) == "function" and not D.bool(IsMouseButtonDown, "LeftButton") then
            D.drag = nil
        else
            D.dragTo(D.cursor())
        end
    end
    D.elapsed = D.elapsed + elapsed
    if D.pulse then
        D.updatePulse()
    end
    if D.elapsed >= D.POSITION_GAP then
        D.elapsed = 0
        if D.state.view == "world" and D.lastLayout and D.isShown() then
            D.drawDots(D.lastLayout)
        end
    end
end

function D.openMenu(x, y)
    local window = D.window
    local layout = D.lastLayout
    if not window or not layout or not D.state.id then
        return false
    end
    local nx, ny = D.normFromPoint(layout, x, y)
    if not D.inUnit(nx, ny) then
        return false
    end
    D.hideList()
    D.pending = { id = D.state.id, view = layout.view, floor = layout.view == "art" and D.state.floor or 0,
        x = nx, y = ny }
    local menu = window.menu
    local mx = D.clamp(x, 0, math.max(0, layout.frameWidth - D.MENU_WIDTH))
    local my = D.clamp(y, 0, math.max(0, layout.frameHeight - D.MENU_HEIGHT))
    menu:ClearAllPoints()
    menu:SetPoint("TOPLEFT", window.canvas, "TOPLEFT", mx, -my)
    menu.box:SetText("")
    menu:Show()
    D.try(menu.box, "SetFocus")
    return true
end

function D.hideMenu()
    D.pending = nil
    local window = D.window
    if window and window.menu then
        D.try(window.menu.box, "ClearFocus")
        D.try(window.menu, "Hide")
    end
end

function D.kindLabel(kind)
    return L[D.KIND_LABELS[kind] or "INST_KIND_NOTE"]
end

function D.commitMenu(kind)
    local pending = D.pending
    local window = D.window
    if not pending or not window then
        return nil
    end
    local text = D.cleanText(D.call(window.menu.box, "GetText")) or D.kindLabel(kind)
    local note, reason = D.addNote(pending.id, pending.view, pending.floor, pending.x, pending.y, kind, text)
    D.hideMenu()
    if note then
        D.say(string.format(L.INST_NOTE_ADDED, note.text))
    elseif reason == "dup" then
        D.say(L.INST_NOTE_DUP)
    elseif reason == "full" then
        D.say(string.format(L.INST_NOTE_FULL, D.NOTE_LIMIT))
    end
    D.refresh()
    return note
end

function D.markerClick(marker, button)
    local item = marker.item
    if not item then
        return
    end
    if button == "RightButton" then
        if item.note then
            if D.removeNote(D.state.id, item.note) then
                D.say(string.format(L.INST_NOTE_DELETED, item.note.text))
            end
            D.hideTooltip()
            D.refresh()
        else
            local x, y = D.cursor()
            if x then
                D.openMenu(x, y)
            end
        end
    end
end

function D.tooltipLine(text, color, wrap)
    if not text then
        return
    end
    color = color or D.COLOR_WHITE
    GameTooltip:AddLine(text, color[1], color[2], color[3], wrap and true or false)
end

function D.hint(left, right)
    local gold = D.COLOR_GOLD
    if type(GameTooltip.AddDoubleLine) == "function"
        and pcall(GameTooltip.AddDoubleLine, GameTooltip, left, right, gold[1], gold[2], gold[3], 1, 1, 1) then
        return
    end
    GameTooltip:AddLine(left .. ": " .. right, gold[1], gold[2], gold[3])
end

function D.markerEnter(marker)
    local item = marker.item
    if not item or type(GameTooltip) ~= "table" then
        return
    end
    GameTooltip:SetOwner(marker, "ANCHOR_RIGHT")
    D.tooltipLine(item.title, D.COLOR_WHITE)
    D.tooltipLine(D.kindLabel(item.kind), D.COLOR_GRAY)
    if item.note then
        D.tooltipLine(string.format(L.INST_NOTE_BY, tostring(item.note.by or "?")), D.COLOR_GRAY)
        GameTooltip:AddLine(" ")
        D.hint(L.POI_TIP_RIGHT, L.INST_TIP_DELETE)
    end
    GameTooltip:Show()
end

function D.sendCurrent()
    return D.sendNotes(D.state.id)
end

function D.toggleList()
    if D.listShown then
        D.hideList()
        return
    end
    D.showList()
end

function D.showList()
    local window = D.window
    if not window then
        return
    end
    D.hideMenu()
    local list = D.list()
    local selected = 1
    for index = 1, #list do
        if list[index].id == D.state.id then
            selected = index
        end
    end
    D.listOffset = D.clamp(selected - math.floor(D.LIST_ROWS / 2), 0, math.max(0, #list - D.LIST_ROWS))
    D.listShown = true
    window.list:Show()
    D.renderList()
end

function D.hideList()
    D.listShown = false
    if D.window and D.window.list then
        D.try(D.window.list, "Hide")
    end
end

function D.scrollList(delta)
    local list = D.list()
    D.listOffset = D.clamp(D.listOffset - (delta > 0 and 3 or -3), 0, math.max(0, #list - D.LIST_ROWS))
    D.renderList()
end

function D.listName(item)
    local name = item.name
    if type(ns.dungeonLevelRange) ~= "function" or type(name) ~= "string" then
        return name
    end
    local ok, lmin, lmax = pcall(ns.dungeonLevelRange, item.id)
    if not ok or type(lmin) ~= "number" or type(lmax) ~= "number" then
        return name
    end
    if lmin == lmax then
        return string.format("%s (%d)", name, lmin)
    end
    return string.format("%s (%d–%d)", name, lmin, lmax)
end

function D.renderList()
    local list = D.list()
    for index = 1, D.LIST_ROWS do
        local row = D.listRows[index]
        local item = list[D.listOffset + index]
        if row and item then
            row.id = item.id
            row.label:SetText(D.listName(item))
            if item.id == D.state.id then
                row.selection:Show()
            else
                row.selection:Hide()
            end
            row:Show()
        elseif row then
            row.id = nil
            row:Hide()
        end
    end
end

function D.countData()
    local data = D.data()
    local total, art, wmo, terrain = 0, 0, 0, 0
    if data then
        for id, entry in pairs(data) do
            if D.numberOrNil(id) and D.tableOrNil(entry) then
                total = total + 1
                if D.hasArt(entry) then
                    art = art + 1
                end
                if #D.wmoList(entry) > 0 then
                    wmo = wmo + 1
                end
                if #D.terrainList(entry) > 0 then
                    terrain = terrain + 1
                end
            end
        end
    end
    return total, art, wmo, terrain
end

function D.yesNo(value)
    return value and L.STATE_YES or L.STATE_NO
end

function D.positionText()
    local north, west, _, status = D.unitWorld("player")
    if north then
        return string.format(L.INST_POS_OK, north, west)
    end
    if status == "missing" then
        return L.INST_POS_MISSING
    end
    return L.INST_POS_BLOCKED
end

function D.debug()
    local total, art, wmo, terrain = D.countData()
    D.say(string.format(L.INST_DBG_DATA, D.dataText(), total, art, wmo, terrain))
    local current, inside, name = D.currentInstance()
    D.say(string.format(L.INST_DBG_CURRENT, name or L.INST_NONE, tostring(current or "-"), D.yesNo(inside),
        D.yesNo(current and D.entry(current) ~= nil)))
    D.say(string.format(L.INST_DBG_POSITION, D.positionText()) .. " | " .. D.roomDebugText())
    D.say(D.zoneDebugText())
    D.bossDebug()
    local notes, instances = D.noteCount()
    local s = D.stats
    D.say(string.format(L.INST_DBG_NOTES, notes, instances, s.sent, s.received, s.added, s.duplicates,
        s.ignored, D.accepting() and L.STATE_ON or L.STATE_OFF))
    local floorText = "-"
    if D.state.view == "art" and D.state.floor then
        local floors = D.artFloors(D.entry(D.state.id))
        local position = D.floorPosition(D.entry(D.state.id), D.state.floor)
        floorText = position and D.floorLabel(floors[position]) or tostring(D.state.floor)
    end
    D.say(string.format(L.INST_DBG_WINDOW, D.yesNo(D.isShown()), tostring(D.state.id or "-"),
        tostring(D.state.view or "-"), floorText, D.state.zoom or 1))
    D.say(D.journalDebugLine())
    local view = ns.dungeonView
    if type(view) == "table" and type(view.debugLines) == "function" then
        local ok, lines = pcall(view.debugLines)
        if ok and type(lines) == "table" then
            for index = 1, #lines do
                D.say(lines[index])
            end
        end
    end
    D.say(string.format(L.INST_DBG_ERROR, D.lastError or L.INST_NONE))
end

function D.command(words)
    if type(words) ~= "table" then
        words = {}
    end
    local first = type(words[1]) == "string" and string.lower(words[1]) or nil
    if first == "debug" then
        D.debug()
        return
    end
    if first == "journal" then
        D.journalCommand(words[2])
        return
    end
    local view = ns.dungeonView
    if first and words[2] == nil and type(view) == "table" and type(view.isWorldWord) == "function"
        and type(view.worldCommand) == "function" and view.isWorldWord(first) then
        local ok, err = pcall(view.worldCommand, first)
        if not ok then
            D.fail(err)
        end
        return
    end
    if first and D.MAP_WORDS[first] then
        if type(view) ~= "table" or type(view.command) ~= "function" then
            D.say(L.DUNGEON_MAP_UNAVAILABLE)
            return
        end
        local rest = {}
        for index = 2, #words do
            rest[#rest + 1] = words[index]
        end
        local ok, err = pcall(view.command, rest)
        if not ok then
            D.fail(err)
        end
        return
    end
    if not first then
        D.open()
        return
    end
    local parts = {}
    for index = 1, #words do
        if type(words[index]) == "string" then
            parts[#parts + 1] = words[index]
        end
    end
    local query = table.concat(parts, " ")
    if not D.data() then
        D.say(L.INST_NO_DATA)
        return
    end
    local id = D.find(query)
    if not id then
        D.say(string.format(L.INST_NOT_FOUND, query))
        return
    end
    D.open(id)
end

function D.bossData()
    local data = ns.mapBosses
    if type(data) ~= "table" or D.isSecretTable(data) then
        return nil
    end
    return data
end

function D.bossDataText()
    if not D.bossData() then
        return L.INST_BOSS_NO_DATA
    end
    local build = ns.mapBossesBuild
    if D.isSecret(build) or build == nil then
        return "?"
    end
    return tostring(build)
end

function D.validKey(key)
    key = D.stringOrNil(key)
    if not key or string.len(key) > D.BOSS_KEY_BYTES or string.find(key, "[;|%c]") then
        return nil
    end
    return key
end

function D.readBoss(raw, index)
    raw = D.tableOrNil(raw)
    if not raw then
        return nil
    end
    local key = D.validKey(raw.key)
    local name = D.stringOrNil(raw.name)
    if not key or not name then
        return nil
    end
    local boss = {
        key = key, name = name, en = D.stringOrNil(raw.en),
        order = math.floor(D.numberOrNil(raw.order) or index),
        display = math.floor(D.numberOrNil(raw.display) or 0),
        icon = math.floor(D.numberOrNil(raw.icon) or 0),
        encounter = D.numberOrNil(raw.encounter),
        enc = D.numberOrNil(raw.enc),
    }
    local encs = D.tableOrNil(raw.encs)
    if encs then
        local list = {}
        for position = 1, #encs do
            local value = D.numberOrNil(encs[position])
            if value then
                list[#list + 1] = value
            end
        end
        if #list > 0 then
            boss.encs = list
        end
    end
    local x, y = D.numberOrNil(raw.x), D.numberOrNil(raw.y)
    if D.inUnit(x, y) then
        boss.x, boss.y = x, y
        local floor = D.numberOrNil(raw.floor)
        boss.floor = floor and math.floor(floor) or nil
    end
    boss.label = D.dataName(raw) or name
    return boss
end

function D.bossList(id)
    id = D.numberOrNil(id)
    local data = D.bossData()
    local raw = id and data and D.tableOrNil(data[id])
    if not raw then
        return D.EMPTY
    end
    local cached = D.bossCache[raw]
    if cached then
        return cached
    end
    local list, seen = {}, {}
    for index = 1, #raw do
        local boss = D.readBoss(raw[index], index)
        if boss and not seen[boss.key] then
            seen[boss.key] = true
            list[#list + 1] = boss
        end
    end
    table.sort(list, function(a, b)
        if a.order == b.order then
            return a.label < b.label
        end
        return a.order < b.order
    end)
    for index = 1, #list do
        list[index].rank = index
    end
    D.bossCache[raw] = list
    return list
end

function D.bossByKey(id, key)
    local list = D.bossList(id)
    for index = 1, #list do
        if list[index].key == key then
            return list[index]
        end
    end
    return nil
end

function D.bossStore(create)
    local db = D.db()
    if db == D.EMPTY then
        return nil
    end
    local store = db.bossPositions
    if type(store) ~= "table" then
        if not create then
            return nil
        end
        store = {}
        db.bossPositions = store
    end
    return store
end

function D.validBossPos(pos)
    if type(pos) ~= "table" or not D.VIEWS[pos.view] then
        return false
    end
    local x, y, floor = D.numberOrNil(pos.x), D.numberOrNil(pos.y), D.numberOrNil(pos.floor)
    return D.inUnit(x, y) and floor ~= nil and true or false
end

function D.bossPositions(id, create)
    id = D.numberOrNil(id)
    local store = D.bossStore(create)
    if not id or not store then
        return nil
    end
    local list = store[id]
    if type(list) ~= "table" then
        if not create then
            return nil
        end
        list = {}
        store[id] = list
    end
    for key, pos in pairs(list) do
        if type(key) ~= "string" or not D.validBossPos(pos) then
            list[key] = nil
        end
    end
    return list
end

function D.ownBossPos(id, key)
    local list = D.bossPositions(id, false)
    return list and list[key] or nil
end

function D.artIndexFor(entry, floor)
    local floors = D.artFloors(entry)
    if #floors == 0 then
        return nil
    end
    if not floor then
        return floors[1].index
    end
    for position = 1, #floors do
        if floors[position].number == floor then
            return floors[position].index
        end
    end
    if floors[floor] then
        return floors[floor].index
    end
    return floors[1].index
end

function D.floorNumber(entry, index)
    local floors = D.artFloors(entry)
    for position = 1, #floors do
        if floors[position].index == index then
            return floors[position].number
        end
    end
    return index
end

function D.placeFrom(entry, floor, x, y, view)
    if view == "world" then
        if D.hasWorld(entry) then
            return { view = "world", floor = 0, x = x, y = y }
        end
        return nil
    end
    if D.hasArt(entry) then
        return { view = "art", floor = D.artIndexFor(entry, floor), x = x, y = y }
    end
    return nil
end

function D.dataBossPos(entry, boss)
    if not boss.x then
        return nil
    end
    return D.placeFrom(entry, boss.floor, boss.x, boss.y)
end

function D.bossPlace(id, entry, boss)
    return D.bossSpot(id, boss.key, entry, boss)
end

function D.bossPlaceIn(id, entry, boss, view)
    local pos, source = D.bossSpot(id, boss.key, entry, boss)
    if not pos or pos.view == view or not entry then
        return pos, source
    end
    local candidates = {
        { D.learnedPos(id, boss.key), "learned" },
        { D.ownBossPos(id, boss.key), "own" },
        { D.spotPos(id, entry, boss.key), "spot" },
        { D.dataBossPos(entry, boss), "data" },
    }
    for index = 1, #candidates do
        local candidate = candidates[index][1]
        if type(candidate) == "table" and candidate.view == view and D.viewAvailable(entry, candidate) then
            return candidate, candidates[index][2]
        end
    end
    return pos, source
end

function D.roomFloorStore(create)
    local db = D.db()
    if db == D.EMPTY then
        return nil
    end
    local store = db.dungeonRoomFloors
    if type(store) ~= "table" or D.isSecretTable(store) then
        if not create then
            return nil
        end
        store = {}
        db.dungeonRoomFloors = store
    end
    return store
end

function D.rememberRoomFloor(id, room, floor)
    id = D.numberOrNil(id)
    floor = D.numberOrNil(floor)
    if not id or not floor or type(room) ~= "table" or not D.stringOrNil(room.name) then
        return false
    end
    local store = D.roomFloorStore(true)
    if not store then
        return false
    end
    local list = store[id]
    if type(list) ~= "table" then
        list = {}
        store[id] = list
    end
    list[room.name] = math.floor(floor)
    return true
end

function D.roomMatches(room, name)
    name = D.stringOrNil(name)
    if not name or type(room) ~= "table" then
        return false
    end
    if room.name == name or room.en == name then
        return true
    end
    local lower = D.lowerText(name)
    local fold, foldEn = D.roomFold(room)
    return fold == lower or (foldEn and foldEn == lower) or false
end

function D.roomFloor(id, entry, room)
    entry = entry or D.entry(id)
    if not entry or type(room) ~= "table" or not D.hasArt(entry) then
        return nil, nil
    end
    local number = D.numberOrNil(room.floor)
    if number then
        return D.artIndexFor(entry, math.floor(number)), "data"
    end
    local store = D.roomFloorStore(false)
    local saved = store and D.tableOrNil(store[id])
    local index = saved and D.numberOrNil(saved[room.name])
    if index and D.floorPosition(entry, index) then
        return index, "chosen"
    end
    local votes, best, bestCount = {}, nil, 0
    local list = D.bossList(id)
    for position = 1, #list do
        local boss = list[position]
        local art = D.bossPlaceIn(id, entry, boss, "art")
        local roomName
        local learned = D.learnedPos(id, boss.key)
        if learned and learned.room then
            roomName = learned.room
        end
        local spot = D.spotPos(id, entry, boss.key)
        if not roomName and spot and spot.room then
            roomName = spot.room
        end
        if type(art) == "table" and art.view == "art" and roomName and D.roomMatches(room, roomName) then
            votes[art.floor] = (votes[art.floor] or 0) + 1
            if votes[art.floor] > bestCount then
                best, bestCount = art.floor, votes[art.floor]
            end
        end
    end
    if best then
        return best, "boss"
    end
    return nil, nil
end

function D.ownBossList(id)
    local result = {}
    local list = D.bossList(id)
    for index = 1, #list do
        local pos = D.ownBossPos(id, list[index].key)
        if pos then
            result[#result + 1] = { key = list[index].key, pos = pos }
        end
    end
    return result
end

function D.setBossPosition(id, key, view, floor, x, y, by, stamp)
    id = D.numberOrNil(id)
    x, y, floor = D.numberOrNil(x), D.numberOrNil(y), D.numberOrNil(floor)
    if not id or not D.bossByKey(id, key) or not D.VIEWS[view] or not D.inUnit(x, y) or not floor then
        return nil
    end
    if view == "world" then
        floor = 0
    end
    local list = D.bossPositions(id, true)
    if not list then
        return nil
    end
    local pos = { view = view, floor = math.floor(floor), x = D.round(x), y = D.round(y),
        by = D.stringOrNil(by) or D.playerName() or "?", t = D.numberOrNil(stamp) or D.clock() }
    list[key] = pos
    return pos
end

function D.removeBossPosition(id, key)
    local list = D.bossPositions(id, false)
    if not list or not list[key] then
        return false
    end
    list[key] = nil
    return true
end

function D.encodeBoss(id, key, pos)
    return string.format("%s;%d;%s;%d;%.4f;%.4f;%s;%s", D.PROTOCOL, id, pos.view, pos.floor,
        pos.x, pos.y, D.BOSS_KIND, key)
end

function D.receiveBoss(id, view, floor, x, y, key, sender)
    key = D.validKey(key)
    if not key or not D.bossByKey(id, key) then
        D.stats.errors = D.stats.errors + 1
        return
    end
    if D.ownBossPos(id, key) then
        D.stats.bossKept = D.stats.bossKept + 1
        return
    end
    if not D.setBossPosition(id, key, view, floor, x, y, sender) then
        D.stats.errors = D.stats.errors + 1
        return
    end
    D.stats.bossAdded = D.stats.bossAdded + 1
    D.incomingBoss[sender] = (D.incomingBoss[sender] or 0) + 1
    D.scheduleSummary()
    if D.isShown() and D.state.id == id then
        D.refresh()
    end
end

function D.bossCounts(id)
    local entry = D.entry(id)
    local list = D.bossList(id)
    local placed, own = 0, 0
    for index = 1, #list do
        local pos, source = D.bossPlace(id, entry, list[index])
        if pos then
            placed = placed + 1
        end
        if source == "own" then
            own = own + 1
        end
    end
    return #list, placed, own
end

function D.renderBossStatus()
    local window = D.window
    if not window or not window.bossText then
        return
    end
    local total, placed = D.bossCounts(D.state.id)
    local text
    if total == 0 then
        text = L.INST_BOSS_NONE
    else
        text = string.format(L.INST_BOSS_STATUS, total, placed)
    end
    window.bossText:SetText(text)
    window.bossState = text
end

function D.ringSource()
    if D.ringChoice then
        return D.ringChoice
    end
    local result
    for index = 1, #D.BOSS_RINGS do
        local candidate = D.BOSS_RINGS[index]
        if candidate.atlas and D.atlasExists(candidate.atlas) then
            result = { kind = "atlas", value = candidate.atlas, shape = candidate.shape }
            break
        end
        if candidate.file and D.fileExists(candidate.file) then
            result = { kind = "file", value = candidate.file, shape = candidate.shape }
            break
        end
    end
    D.ringChoice = result or { kind = "color", shape = "color" }
    return D.ringChoice
end

function D.ringText()
    local source = D.ringSource()
    if source.kind == "atlas" then
        return source.value
    end
    if source.kind == "file" then
        return string.match(source.value, "([^\\]+)$") or source.value
    end
    return L.INST_RING_COLOR
end

function D.portraitAvailable()
    return type(SetPortraitTextureFromCreatureDisplayID) == "function"
end

function D.applyMask(texture)
    local ok = type(texture.SetMask) == "function" and D.try(texture, "SetMask", D.BOSS_MASK)
    if ok then
        D.maskMode = "mask"
    else
        D.maskMode = "texcoord"
    end
    return ok and true or false
end

function D.maskText()
    if D.maskMode == "mask" then
        return "SetMask"
    end
    if D.maskMode == "texcoord" then
        return L.INST_MASK_TEXCOORD
    end
    return "-"
end

function D.buildFace(holder)
    local source = D.ringSource()
    holder.back = holder:CreateTexture(nil, "BACKGROUND")
    holder.portrait = holder:CreateTexture(nil, "ARTWORK")
    holder.ring = holder:CreateTexture(nil, "OVERLAY")
    holder.masked = D.applyMask(holder.back)
    D.applyMask(holder.portrait)
    local gold = D.COLOR_GOLD
    if source.kind == "color" then
        holder.back:SetColorTexture(gold[1], gold[2], gold[3], 1)
        holder.ring:Hide()
    else
        holder.back:SetColorTexture(0.07, 0.05, 0.04, 1)
        if source.kind == "atlas" then
            D.try(holder.ring, "SetAtlas", source.value)
        else
            D.try(holder.ring, "SetTexture", source.value)
        end
    end
    holder.shape = source.shape
    holder.faceSize = nil
end

function D.faceGeometry(shape, size)
    if shape == "tracking" then
        local k = size / 31
        return 20 * k, k, 53 * k
    end
    if shape == "center" then
        return size * 0.74, 0, size
    end
    return size * 0.82, 0, nil
end

function D.sizeFace(holder, size)
    if holder.faceSize == size and holder.faceModeSized == holder.faceMode then
        return
    end
    holder.faceSize = size
    holder.faceModeSized = holder.faceMode
    holder:SetSize(size, size)
    local inner, lift, ring = D.faceGeometry(holder.shape, size)
    local back = holder.shape == "color" and size or inner
    holder.back:ClearAllPoints()
    holder.back:SetPoint("CENTER", holder, "CENTER", 0, lift)
    holder.back:SetSize(back, back)
    local picture = holder.faceMode == "skull" and inner * 0.72 or inner
    holder.portrait:ClearAllPoints()
    holder.portrait:SetPoint("CENTER", holder, "CENTER", 0, lift)
    holder.portrait:SetSize(picture, picture)
    if ring then
        holder.ring:ClearAllPoints()
        if holder.shape == "tracking" then
            holder.ring:SetPoint("TOPLEFT", holder, "TOPLEFT", 0, 0)
        else
            holder.ring:SetPoint("CENTER", holder, "CENTER", 0, 0)
        end
        holder.ring:SetSize(ring, ring)
    end
    if holder.highlight then
        holder.highlight:ClearAllPoints()
        holder.highlight:SetPoint("CENTER", holder, "CENTER", 0, lift)
        holder.highlight:SetSize(inner * 1.25, inner * 1.25)
    end
    holder.inner = inner
end

function D.portraitMode(texture, boss)
    if boss.display > 0 and D.portraitAvailable()
        and pcall(SetPortraitTextureFromCreatureDisplayID, texture, boss.display) then
        return "portrait"
    end
    if boss.icon > 0 and D.try(texture, "SetTexture", boss.icon) then
        return "icon"
    end
    D.try(texture, "SetTexture", D.BOSS_SKULL)
    return "skull"
end

function D.applyFace(holder, boss)
    local stamp = boss.key .. ":" .. boss.display .. ":" .. boss.icon
    if holder.faceKey == stamp then
        return holder.faceMode
    end
    local mode = D.portraitMode(holder.portrait, boss)
    if mode ~= "skull" and D.maskMode == "texcoord" then
        local crop = D.BOSS_CROP
        D.try(holder.portrait, "SetTexCoord", crop[1], crop[2], crop[3], crop[4])
    else
        D.try(holder.portrait, "SetTexCoord", 0, 1, 0, 1)
    end
    holder.faceKey = stamp
    holder.faceMode = mode
    holder.faceSize = nil
    return mode
end

function D.shadow(fontString)
    D.try(fontString, "SetShadowColor", 0, 0, 0, 1)
    D.try(fontString, "SetShadowOffset", 1, -1)
end

function D.bossButton(slot)
    local button = D.bossButtons[slot]
    if button then
        return button
    end
    local canvas = D.window.canvas
    button = D.bossMarker(canvas)
    local level = D.numberOrNil(D.call(canvas, "GetFrameLevel"))
    if level then
        D.try(button, "SetFrameLevel", level + 5)
    end
    button:SetScript("OnEnter", D.safe(D.bossEnter))
    button:SetScript("OnLeave", D.safe(D.hideTooltip))
    button:SetScript("OnMouseDown", D.safe(D.bossDown))
    button:SetScript("OnMouseUp", D.safe(D.bossUp))
    D.bossButtons[slot] = button
    return button
end

function D.bossMarker(parent)
    local button = CreateFrame("Button", nil, parent)
    D.buildFace(button)
    local highlight = button:CreateTexture(nil, "HIGHLIGHT")
    if D.fileExists(D.BOSS_HIGHLIGHT) and D.try(highlight, "SetTexture", D.BOSS_HIGHLIGHT) then
        D.try(highlight, "SetBlendMode", "ADD")
    else
        highlight:SetColorTexture(1, 1, 1, 0.15)
        D.try(highlight, "SetMask", D.BOSS_MASK)
    end
    button.highlight = highlight
    local glow = button:CreateTexture(nil, "OVERLAY")
    local tint = D.COLOR_GLOW
    if D.fileExists(D.BOSS_HIGHLIGHT) and D.try(glow, "SetTexture", D.BOSS_HIGHLIGHT) then
        D.try(glow, "SetBlendMode", "ADD")
        D.try(glow, "SetVertexColor", tint[1], tint[2], tint[3])
    else
        glow:SetColorTexture(tint[1], tint[2], tint[3], 0.6)
        D.try(glow, "SetMask", D.BOSS_MASK)
    end
    glow:SetPoint("CENTER", button, "CENTER", 0, 0)
    glow:Hide()
    button.glow = glow
    local gold = D.COLOR_GOLD
    button.number = D.text(button, D.FONT_BOSS_NUMBER, "OVERLAY")
    button.number:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 1, -1)
    button.number:SetTextColor(gold[1], gold[2], gold[3])
    D.shadow(button.number)
    button.nameLabel = D.text(button, D.FONT_BOSS_NAME, "OVERLAY")
    button.nameLabel:SetPoint("TOP", button, "BOTTOM", 0, -1)
    button.nameLabel:SetTextColor(gold[1], gold[2], gold[3])
    D.shadow(button.nameLabel)
    D.oneLine(button.nameLabel, "CENTER")
    button.nameLabel:Hide()
    button:EnableMouse(true)
    return button
end

function D.bossBase()
    local value = D.numberOrNil(D.db().bossIconSize)
    if not value then
        return D.BOSS_SIZE
    end
    return math.floor(D.clamp(value, D.BOSS_SIZE_MIN, D.BOSS_SIZE_MAX) + 0.5)
end

function D.bossSize(zoom)
    return math.floor(D.bossBase() * D.clamp(zoom or 1, D.BOSS_SCALE_MIN, D.BOSS_SCALE_MAX) + 0.5)
end

function D.nameKey(id, key)
    return tostring(id) .. ":" .. key
end

function D.hideBosses(first, pool)
    pool = pool or D.bossButtons
    for index = first, #pool do
        local button = pool[index]
        button.boss = nil
        button.mapActive = false
        D.try(button, "Hide")
    end
end

function D.drawBosses(entry, layout, target)
    target = target or D.windowTarget()
    local state = target.state
    local id = state.id
    local list = D.bossList(id)
    local canvas = target.canvas
    local size = target.size or D.bossSize(layout.zoom)
    local drag = target.window and D.bossDrag or nil
    local placeOf = target.placeOf or D.bossPlace
    local acquire = target.acquire or D.bossButton
    local used = 0
    if D.journalBlocks(layout, target) then
        list = D.EMPTY
    end
    for index = 1, #list do
        local boss = list[index]
        local pos, source = placeOf(id, entry, boss, layout.view)
        if pos and pos.view == layout.view and (layout.view == "world" or pos.floor == state.floor) then
            local x, y = D.pointFromNorm(layout, pos.x, pos.y)
            if x >= 0 and x <= layout.frameWidth and y >= 0 and y <= layout.frameHeight then
                used = used + 1
                local button = acquire(used)
                button.boss = boss
                button.instance = id
                button.pos = pos
                button.source = source
                button.own = source == "own"
                D.applyFace(button, boss)
                D.sizeFace(button, size)
                button.number:SetText(tostring(boss.rank))
                button.nameLabel:SetText(boss.label)
                if D.nameShown[D.nameKey(id, boss.key)] then
                    button.nameLabel:Show()
                else
                    button.nameLabel:Hide()
                end
                local dragged = drag and drag.moved and drag.id == id and drag.boss.key == boss.key
                local rough = pos.rough and (source == "learned" and D.ROOM_ALPHA or D.ROUGH_ALPHA) or 1
                D.try(button, "SetAlpha", dragged and 0.35 or rough)
                D.glowButton(button, D.pulseLevel(id, boss.key))
                if target.place then
                    target.place(button, x, y, layout)
                else
                    button:ClearAllPoints()
                    button:SetPoint("CENTER", canvas, "TOPLEFT", x, -y)
                    button:Show()
                end
            end
        end
    end
    D.hideBosses(used + 1, target.bosses)
    return used
end

function D.pulseLevel(id, key)
    local pulse = D.pulse
    if not pulse or pulse.id ~= id or pulse.key ~= key then
        return nil
    end
    local phase = (D.tick() - pulse.start) / (pulse.time or D.PULSE_TIME)
    if phase < 0 or phase >= 1 then
        return nil
    end
    return math.abs(math.sin(math.pi * (pulse.count or D.PULSE_COUNT) * phase))
end

function D.glowButton(button, level)
    local glow = button.glow
    if not glow then
        return
    end
    if not level then
        D.try(glow, "Hide")
        return
    end
    local size = (button.faceSize or D.bossBase()) * (1.3 + 0.5 * level)
    glow:SetSize(size, size)
    D.try(glow, "SetAlpha", 0.35 + 0.65 * level)
    glow:Show()
end

function D.updatePulse()
    local pulse = D.pulse
    if not pulse then
        return
    end
    local level = D.pulseLevel(pulse.id, pulse.key)
    if not level then
        D.pulse = nil
    end
    for index = 1, #D.bossButtons do
        local button = D.bossButtons[index]
        if button.boss and button.instance == pulse.id and button.boss.key == pulse.key then
            D.glowButton(button, level)
        else
            D.glowButton(button, nil)
        end
    end
end

function D.flashStatus(text)
    local window = D.window
    if not window or not window.status then
        return
    end
    D.statusToken = D.statusToken + 1
    local token = D.statusToken
    D.statusText = text
    window.status:SetText(text)
    D.after(D.STATUS_TIME, function()
        if D.statusToken == token and D.window and D.window.status then
            D.statusText = nil
            D.window.status:SetText(L.INST_HINT)
        end
    end)
end

function D.isSelected(id, key)
    local selected = D.selected
    return selected ~= nil and selected.id == id and selected.key == key
end

function D.selectBoss(id, key, scroll)
    D.selected = { id = id, key = key }
    if not scroll then
        return
    end
    local list = D.bossList(id)
    for index = 1, #list do
        if list[index].key == key then
            local capacity = D.sideCapacity()
            local offset = D.sideOffset or 0
            if index <= offset then
                offset = index - 1
            elseif index > offset + capacity then
                offset = index - capacity
            end
            D.sideOffset = math.max(0, offset)
            return
        end
    end
end

function D.viewAvailable(entry, pos)
    if pos.view == "art" then
        return D.hasArt(entry) and D.floorPosition(entry, pos.floor) ~= nil
    end
    return pos.view == "world" and D.hasWorld(entry)
end

function D.bringIntoView(entry, pos)
    if not D.viewAvailable(entry, pos) then
        return false
    end
    D.roomFollow = false
    if D.state.view ~= pos.view then
        D.state.view = pos.view
        D.state.zoom = 1
        D.state.panX = 0
        D.state.panY = 0
    end
    if pos.view == "art" and D.state.floor ~= pos.floor then
        D.state.floor = pos.floor
    end
    local layout = D.currentLayout()
    if not layout then
        return false
    end
    local x, y = D.pointFromNorm(layout, pos.x, pos.y)
    local margin = math.min(D.FOCUS_MARGIN, layout.frameWidth / 2, layout.frameHeight / 2)
    if x < margin or x > layout.frameWidth - margin or y < margin or y > layout.frameHeight - margin then
        D.state.panX = layout.panX + layout.frameWidth / 2 - x
        D.state.panY = layout.panY + layout.frameHeight / 2 - y
        D.currentLayout()
        D.focusMoved = true
    end
    return true
end

function D.focusBoss(id, boss)
    local entry = D.entry(id)
    if not entry or not boss or id ~= D.state.id then
        return false
    end
    D.selectBoss(id, boss.key, false)
    D.hideMenu()
    D.hideBossMenu()
    D.focusMoved = false
    local pos = D.bossPlace(id, entry, boss)
    if not pos then
        local text = string.format(L.INST_BOSS_UNKNOWN, boss.label)
        D.flashStatus(text)
        D.say(text)
        D.refresh()
        return false
    end
    if not D.bringIntoView(entry, pos) then
        D.flashStatus(string.format(L.INST_BOSS_NO_VIEW, boss.label))
        D.refresh()
        return false
    end
    D.nameShown[D.nameKey(id, boss.key)] = true
    D.pulse = { id = id, key = boss.key, start = D.tick(), time = D.FOCUS_PULSE, count = D.FOCUS_PULSE_COUNT }
    D.refresh()
    return true
end

function D.toggleBossName(id, key)
    local name = D.nameKey(id, key)
    if D.nameShown[name] then
        D.nameShown[name] = nil
    else
        D.nameShown[name] = true
    end
    D.refresh()
    return D.nameShown[name] == true
end

function D.shiftDown()
    if type(IsShiftKeyDown) ~= "function" then
        return false
    end
    return D.bool(IsShiftKeyDown)
end

function D.bossTooltipHead(owner, boss, id)
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    D.tooltipLine(boss.label, D.COLOR_GOLD)
    D.tooltipLine(string.format(L.INST_BOSS_OF, boss.rank, #D.bossList(id)), D.COLOR_GRAY)
end

function D.bossEnter(button)
    local boss = button.boss
    if not boss or D.bossDrag or type(GameTooltip) ~= "table" then
        return
    end
    D.bossTooltipHead(button, boss, button.instance)
    D.tooltipLine(D.sourceLine(button.source, button.pos), D.COLOR_GRAY)
    GameTooltip:AddLine(" ")
    D.hint(L.INST_TIP_CLICK, L.INST_TIP_LOOT_NAME)
    D.hint(L.INST_TIP_DRAG, L.INST_TIP_MOVE)
    if button.own or button.source == "learned" then
        D.hint(L.POI_TIP_RIGHT, L.INST_BOSS_REMOVE)
    end
    GameTooltip:Show()
end

function D.rowEnter(row)
    local boss = row.boss
    if not boss or D.bossDrag or type(GameTooltip) ~= "table" then
        return
    end
    D.bossTooltipHead(row, boss, row.instance)
    D.tooltipLine(D.sourceLine(row.placed and row.source or nil, row.pos), D.COLOR_GRAY)
    GameTooltip:AddLine(" ")
    D.hint(L.INST_TIP_CLICK, L.INST_TIP_LOOT)
    D.hint(L.POI_TIP_RIGHT, L.INST_TIP_SHOW)
    if row.placed then
        D.hint(L.INST_TIP_DRAG, L.INST_TIP_MOVE)
    else
        D.hint(L.INST_TIP_DRAG, L.INST_TIP_PLACE)
    end
    GameTooltip:Show()
end

function D.buildGhost(window, frame)
    local ghost = CreateFrame("Frame", nil, frame)
    D.try(ghost, "SetFrameStrata", "TOOLTIP")
    D.try(ghost, "EnableMouse", false)
    D.buildFace(ghost)
    D.try(ghost, "SetAlpha", 0.85)
    ghost:Hide()
    window.ghost = ghost
end

function D.bossDown(frame, button)
    if button ~= "LeftButton" or not frame.boss then
        return
    end
    local x, y = D.cursor()
    if not x then
        return
    end
    D.hideMenu()
    D.hideBossMenu()
    D.hideList()
    D.bossDrag = { frame = frame, id = frame.instance, boss = frame.boss, x = x, y = y, moved = false }
end

function D.placeGhost(x, y)
    local window = D.window
    local ghost = window and window.ghost
    if not ghost or not x then
        return
    end
    ghost:ClearAllPoints()
    ghost:SetPoint("CENTER", window.canvas, "TOPLEFT", x, -y)
end

function D.startGhost(drag)
    local ghost = D.window and D.window.ghost
    if not ghost then
        return
    end
    D.applyFace(ghost, drag.boss)
    D.sizeFace(ghost, D.bossSize(D.state.zoom))
    ghost:Show()
end

function D.bossDragUpdate()
    local drag = D.bossDrag
    if not drag then
        return
    end
    if type(IsMouseButtonDown) == "function" and not D.bool(IsMouseButtonDown, "LeftButton") then
        D.releaseBossDrag()
        return
    end
    local x, y = D.cursor()
    if not x then
        return
    end
    if not drag.moved and drag.frame.fromList and D.window and D.window.sideHandle then
        local dx, dy = math.abs(x - drag.x), math.abs(y - drag.y)
        if dy > D.SWIPE_START and dy > dx then
            D.bossDrag = nil
            return
        end
        if dx < D.DRAG_START or dx < dy then
            return
        end
    end
    if not drag.moved and (math.abs(x - drag.x) >= D.DRAG_START or math.abs(y - drag.y) >= D.DRAG_START) then
        drag.moved = true
        D.hideTooltip()
        D.startGhost(drag)
        D.refresh()
    end
    if drag.moved then
        D.placeGhost(x, y)
    end
end

function D.endBossDrag()
    local drag = D.bossDrag
    D.bossDrag = nil
    local window = D.window
    if window and window.ghost then
        D.try(window.ghost, "Hide")
    end
    if drag and drag.moved then
        D.refresh()
    end
end

function D.releaseBossDrag()
    local drag = D.bossDrag
    if not drag then
        return nil
    end
    local x, y = D.cursor()
    if x and (math.abs(x - drag.x) >= D.DRAG_START or math.abs(y - drag.y) >= D.DRAG_START) then
        drag.moved = true
    end
    D.bossDrag = nil
    if D.window and D.window.ghost then
        D.try(D.window.ghost, "Hide")
    end
    if not drag.moved then
        return "click"
    end
    if D.dropBoss(drag, x, y) then
        return "drop"
    end
    D.refresh()
    return "cancel"
end

function D.dropBoss(drag, x, y)
    local layout = D.lastLayout
    if not layout or not x or drag.id ~= D.state.id then
        return false
    end
    if x < 0 or y < 0 or x > layout.frameWidth or y > layout.frameHeight then
        return false
    end
    local nx, ny = D.normFromPoint(layout, x, y)
    if not D.inUnit(nx, ny) then
        return false
    end
    local floor = layout.view == "art" and D.state.floor or 0
    local pos = D.setBossPosition(drag.id, drag.boss.key, layout.view, floor, nx, ny, D.playerName())
    local _, shown = D.bossSpot(drag.id, drag.boss.key)
    if pos and shown ~= "own" then
        D.flashStatus(string.format(L.INST_BOSS_LEARNED_WINS, drag.boss.label))
    end
    D.refresh()
    return pos ~= nil
end

function D.bossUp(frame, button)
    if button == "RightButton" then
        if not frame.boss then
            return
        end
        if frame.fromList then
            D.focusBoss(frame.instance, frame.boss)
        else
            D.openBossMenu(frame)
        end
        return
    end
    if button ~= "LeftButton" then
        return
    end
    local drag = D.bossDrag
    if not drag or drag.frame ~= frame then
        return
    end
    local result = D.releaseBossDrag()
    if result ~= "click" then
        return
    end
    if frame.fromList then
        D.selectBoss(frame.instance, frame.boss.key, false)
        D.openLoot(frame.instance, frame.boss)
        D.refresh()
    elseif not D.shiftDown() then
        D.selectBoss(frame.instance, frame.boss.key, true)
        D.toggleBossName(frame.instance, frame.boss.key)
        D.toggleLoot(frame.instance, frame.boss)
    end
end

function D.buildSide(window, frame)
    local side = CreateFrame("Frame", nil, frame)
    side:SetPoint("TOPLEFT", window.canvas, "TOPRIGHT", D.GAP, -D.TAB_HEIGHT - D.TAB_GAP)
    side:SetPoint("BOTTOMLEFT", window.legend, "TOPLEFT", 0, 0)
    side:SetWidth(D.SIDE_WIDTH)
    D.fill(side, "BACKGROUND", D.COLOR_PANEL)
    D.try(side, "SetClipsChildren", true)
    side:EnableMouse(true)
    window.sideHandle = D.scrollAttach(side, D.safe(D.sideWheel), D.SIDE_ROW, D.SCROLL_PRIORITY_SIDE)
    local title = D.text(side, D.FONT_TITLE)
    title:SetPoint("TOPLEFT", side, "TOPLEFT", 8, -7)
    title:SetText(L.INST_BOSSES)
    side.title = title
    local count = D.text(side, D.FONT_DIM)
    count:SetPoint("TOPRIGHT", side, "TOPRIGHT", -8, -9)
    D.oneLine(count, "RIGHT")
    side.count = count
    local empty = D.text(side, D.FONT_SMALL)
    empty:SetPoint("TOPLEFT", side, "TOPLEFT", 8, -D.SIDE_HEAD)
    empty:SetPoint("TOPRIGHT", side, "TOPRIGHT", -8, -D.SIDE_HEAD)
    empty:SetJustifyH("LEFT")
    D.try(empty, "SetWordWrap", true)
    empty:SetText(L.INST_BOSS_NONE)
    empty:Hide()
    side.empty = empty
    local more = D.text(side, D.FONT_DIM)
    D.oneLine(more)
    more:Hide()
    side.more = more
    local hint = D.text(side, D.FONT_DIM)
    hint:SetPoint("BOTTOMLEFT", side, "BOTTOMLEFT", 8, 8)
    hint:SetPoint("BOTTOMRIGHT", side, "BOTTOMRIGHT", -8, 8)
    hint:SetJustifyH("LEFT")
    D.try(hint, "SetJustifyV", "BOTTOM")
    D.try(hint, "SetWordWrap", true)
    side.hint = hint
    window.side = side
end

function D.sideRow(index)
    local row = D.sideRows[index]
    if row then
        return row
    end
    local side = D.window.side
    row = CreateFrame("Button", nil, side)
    row:SetSize(D.SIDE_WIDTH - 8, D.SIDE_ROW)
    row:SetPoint("TOPLEFT", side, "TOPLEFT", 4, -D.SIDE_HEAD - (index - 1) * D.SIDE_ROW)
    local highlight = row:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints(row)
    highlight:SetColorTexture(1, 1, 1, 0.1)
    row.picked = D.fill(row, "BACKGROUND", D.COLOR_PICKED)
    row.picked:Hide()
    D.buildCheck(row)
    local face = CreateFrame("Frame", nil, row)
    D.try(face, "EnableMouse", false)
    D.buildFace(face)
    face:SetPoint("LEFT", row, "LEFT", 2, 0)
    row.face = face
    row.label = D.text(row, D.FONT_TEXT)
    row.label:SetPoint("LEFT", face, "RIGHT", 6, 0)
    row.label:SetPoint("RIGHT", row, "RIGHT", -D.SIDE_CHECK - 8, 0)
    D.oneLine(row.label)
    row.room = D.text(row, D.FONT_DIM)
    row.room:SetPoint("LEFT", face, "RIGHT", 6, -7)
    row.room:SetPoint("RIGHT", row, "RIGHT", -D.SIDE_CHECK - 8, -7)
    D.oneLine(row.room)
    row.room:Hide()
    row.twoLines = false
    row.fromList = true
    row:EnableMouse(true)
    D.try(row, "RegisterForClicks", "LeftButtonUp", "RightButtonUp")
    row:SetScript("OnEnter", D.safe(D.rowEnter))
    row:SetScript("OnLeave", D.safe(D.hideTooltip))
    row:SetScript("OnMouseDown", D.safe(D.bossDown))
    row:SetScript("OnMouseUp", D.safe(D.bossUp))
    D.scrollRow(D.window.sideHandle, row, D.safe(D.sideWheel))
    D.sideRows[index] = row
    return row
end

function D.checkSource()
    if D.checkChoice then
        return D.checkChoice
    end
    if D.atlasExists(D.CHECK_ATLAS) then
        D.checkChoice = "atlas"
    elseif type(GetFileIDFromPath) == "function" and D.fileExists(D.CHECK_FILE) then
        D.checkChoice = "file"
    else
        D.checkChoice = "text"
    end
    return D.checkChoice
end

function D.buildCheck(row)
    local source = D.checkSource()
    local color = D.COLOR_CHECK
    local check
    if source == "atlas" then
        check = row:CreateTexture(nil, "OVERLAY")
        if D.try(check, "SetAtlas", D.CHECK_ATLAS) then
            D.try(check, "SetVertexColor", color[1], color[2], color[3])
        else
            source = "text"
        end
    elseif source == "file" then
        check = row:CreateTexture(nil, "OVERLAY")
        if not D.try(check, "SetTexture", D.CHECK_FILE) then
            source = "text"
        end
    end
    if source == "text" then
        if check then
            D.try(check, "Hide")
        end
        check = D.text(row, D.FONT_TEXT, "OVERLAY")
        check:SetText(D.CHECK_TEXT)
        check:SetTextColor(color[1], color[2], color[3])
    else
        check:SetSize(D.SIDE_CHECK, D.SIDE_CHECK)
    end
    check:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    check:Hide()
    row.check = check
    row.checkMode = source
end

function D.sideCapacity()
    local reserved = D.SIDE_HEAD + D.SIDE_HINT + D.SIDE_MORE
    local height = D.columnHeight(reserved + D.SIDE_ROW)
    return math.max(1, math.floor((height - reserved) / D.SIDE_ROW))
end

function D.unplacedBosses(id)
    local entry = D.entry(id)
    local list = D.bossList(id)
    local result = {}
    for index = 1, #list do
        if not D.bossPlace(id, entry, list[index]) then
            result[#result + 1] = list[index]
        end
    end
    return result
end

function D.scrollSide(delta)
    delta = D.numberOrNil(delta)
    if not delta then
        return
    end
    D.sideOffset = (D.sideOffset or 0) - (delta > 0 and 1 or -1)
    D.renderSide(D.entry(D.state.id))
end

function D.renderSide(entry)
    local window = D.window
    local side = window and window.side
    if not side then
        return
    end
    local id = D.state.id
    if D.sideInstance ~= id then
        D.sideInstance = id
        D.sideOffset = 0
        D.selected = nil
        D.pulse = nil
    end
    if D.loot and D.loot.id ~= id then
        D.hideLoot()
    end
    D.renderLegend()
    local list = entry and D.bossList(id) or D.EMPTY
    local unplaced = entry and D.unplacedBosses(id) or D.EMPTY
    local capacity = D.sideCapacity()
    local shown = 0
    if #list == 0 then
        side.count:SetText("")
        side.empty:Show()
        side.hint:Hide()
        side.more:Hide()
        D.sideOffset = 0
    else
        side.empty:Hide()
        side.count:SetText(string.format(L.INST_BOSS_COUNT, #list - #unplaced, #list))
        D.sideOffset = D.clamp(D.sideOffset or 0, 0, math.max(0, #list - capacity))
        for index = 1, capacity do
            local boss = list[D.sideOffset + index]
            if boss then
                local row = D.sideRow(index)
                local pos, source = D.bossPlace(id, entry, boss)
                row.boss = boss
                row.instance = id
                row.pos = pos
                row.placed = pos ~= nil
                row.source = source
                row.own = source == "own"
                D.applyFace(row.face, boss)
                D.sizeFace(row.face, D.SIDE_ICON)
                row.label:SetText(boss.label)
                D.sideRoomLine(row, id, pos)
                if row.placed then
                    row.check:Show()
                else
                    row.check:Hide()
                end
                if D.isSelected(id, boss.key) then
                    row.picked:Show()
                else
                    row.picked:Hide()
                end
                row:Show()
                shown = index
            end
        end
        local rest = #list - D.sideOffset - capacity
        side.more:ClearAllPoints()
        side.more:SetPoint("TOPLEFT", side, "TOPLEFT", 10, -D.SIDE_HEAD - shown * D.SIDE_ROW - 2)
        if rest > 0 then
            side.more:SetText(string.format(L.INST_BOSS_MORE, rest))
            side.more:Show()
        else
            side.more:Hide()
        end
        side.hint:SetText(#unplaced > 0 and L.INST_BOSS_HINT or L.INST_BOSS_ALL_PLACED)
        side.hint:Show()
    end
    for index = shown + 1, #D.sideRows do
        D.sideRows[index].boss = nil
        D.sideRows[index].placed = false
        D.try(D.sideRows[index], "Hide")
    end
    D.info.unplaced = #unplaced
    D.info.sideRows = shown
    D.renderLoot()
    D.renderPanel(entry)
    D.renderTabs()
end

function D.sideRoomLine(row, id, pos)
    local room = pos and pos.room and D.roomText(id, pos.room) or nil
    local two = room ~= nil
    if row.twoLines ~= two then
        row.twoLines = two
        local offset = two and 6 or 0
        row.label:ClearAllPoints()
        row.label:SetPoint("LEFT", row.face, "RIGHT", 6, offset)
        row.label:SetPoint("RIGHT", row, "RIGHT", -D.SIDE_CHECK - 8, offset)
    end
    if two then
        row.room:SetText(string.format(L.INST_ROOM, room))
        row.room:Show()
    else
        row.room:SetText("")
        row.room:Hide()
    end
end

function D.buildBossMenu(window, frame)
    local menu = D.popupFrame(frame)
    menu:SetSize(D.BOSS_MENU_WIDTH, D.BOSS_MENU_HEIGHT)
    D.try(menu, "SetFrameStrata", "DIALOG")
    menu:EnableMouse(true)
    menu:Hide()
    local title = D.text(menu, D.FONT_TITLE)
    title:SetPoint("TOPLEFT", menu, "TOPLEFT", 10, -10)
    title:SetPoint("TOPRIGHT", menu, "TOPRIGHT", -10, -10)
    D.oneLine(title)
    menu.title = title
    local remove = D.stdButton(menu, D.BOSS_MENU_WIDTH - 20, 22, L.INST_BOSS_REMOVE)
    remove:SetPoint("TOPLEFT", menu, "TOPLEFT", 10, -30)
    remove:SetScript("OnClick", D.safe(D.commitBossRemove))
    menu.remove = remove
    local cancel = D.stdButton(menu, D.BOSS_MENU_WIDTH - 20, 22, L.INST_MENU_CANCEL)
    cancel:SetPoint("TOPLEFT", remove, "BOTTOMLEFT", 0, -4)
    cancel:SetScript("OnClick", D.safe(D.hideBossMenu))
    menu.cancel = cancel
    window.bossMenu = menu
end

function D.openBossMenu(button)
    local window = D.window
    local boss = button.boss
    if not window or not boss then
        return false
    end
    D.hideTooltip()
    D.hideMenu()
    if not (button.own or button.source == "learned") then
        D.say(L.INST_BOSS_DATA_ONLY)
        return false
    end
    local layout = D.lastLayout
    local x, y = D.cursor()
    if not layout or not x then
        return false
    end
    D.bossMenuTarget = { id = button.instance, key = boss.key, name = boss.label }
    local menu = window.bossMenu
    menu.title:SetText(boss.label)
    local mx = D.clamp(x, 0, math.max(0, layout.frameWidth - D.BOSS_MENU_WIDTH))
    local my = D.clamp(y, 0, math.max(0, layout.frameHeight - D.BOSS_MENU_HEIGHT))
    menu:ClearAllPoints()
    menu:SetPoint("TOPLEFT", window.canvas, "TOPLEFT", mx, -my)
    menu:Show()
    return true
end

function D.hideBossMenu()
    D.bossMenuTarget = nil
    local window = D.window
    if window and window.bossMenu then
        D.try(window.bossMenu, "Hide")
    end
end

function D.commitBossRemove()
    local target = D.bossMenuTarget
    D.hideBossMenu()
    if not target then
        return false
    end
    local removed = D.removeBossPosition(target.id, target.key)
    if D.removeLearned(target.id, target.key) then
        removed = true
    end
    if removed then
        D.say(string.format(L.INST_BOSS_REMOVED, target.name))
    end
    D.refresh()
    return removed
end

function D.bossDebug()
    local data = D.bossData()
    local ids = {}
    if data then
        for id in pairs(data) do
            if D.numberOrNil(id) and #D.bossList(id) > 0 then
                ids[#ids + 1] = id
            end
        end
    end
    table.sort(ids)
    local total, placed, own = 0, 0, 0
    local parts = {}
    for index = 1, #ids do
        local id = ids[index]
        local t, p, o = D.bossCounts(id)
        total, placed, own = total + t, placed + p, own + o
        local entry = D.entry(id)
        local name = entry and D.displayName(id, entry) or ("#" .. tostring(id))
        parts[#parts + 1] = string.format("%s (%d) %d/%d/%d", name, id, t, p, o)
    end
    D.say(string.format(L.INST_DBG_BOSSES, D.bossDataText(), #ids, total, placed, own))
    D.say(string.format(L.INST_DBG_BOSS_LOOK, D.yesNo(D.portraitAvailable()), D.ringText(), D.maskText()))
    local line = ""
    for index = 1, #parts do
        local piece = parts[index]
        if line ~= "" and string.len(line) + string.len(piece) + 2 > D.BOSS_LIST_BYTES then
            D.say(string.format(L.INST_DBG_BOSS_LIST, line))
            line = piece
        elseif line == "" then
            line = piece
        else
            line = line .. "; " .. piece
        end
    end
    if line ~= "" then
        D.say(string.format(L.INST_DBG_BOSS_LIST, line))
    end
    local s = D.stats
    D.say(string.format(L.INST_DBG_BOSS_SYNC, s.bossSent, s.bossAdded, s.bossKept))
    D.say(string.format(L.INST_DBG_SELECTED, D.selectedText(), D.checkSource()))
end

function D.selectedText()
    local selected = D.selected
    local boss = selected and D.bossByKey(selected.id, selected.key)
    if not boss then
        return L.INST_NONE
    end
    local pos = D.bossPlace(selected.id, D.entry(selected.id), boss)
    local where = L.INST_BOSS_UNPLACED
    if pos then
        where = pos.view == "art" and string.format("art %s", tostring(pos.floor)) or tostring(pos.view)
    end
    return string.format("%s (%s, %s)", boss.label, boss.key, where)
end

function D.foldName(name)
    name = D.stringOrNil(name)
    if not name then
        return nil
    end
    local text = string.lower(name)
    for index = 1, #D.NAME_FOLD do
        local pair = D.NAME_FOLD[index]
        text = string.gsub(text, pair[1], pair[2])
    end
    text = string.gsub(text, "[^a-z0-9]", "")
    if text == "" then
        return nil
    end
    return text
end

function D.bossByName(id, name)
    local wanted = D.foldName(name)
    if not wanted then
        return nil
    end
    local list = D.bossList(id)
    for index = 1, #list do
        local boss = list[index]
        if boss.key == wanted or D.foldName(boss.name) == wanted or D.foldName(boss.en) == wanted then
            return boss
        end
    end
    return nil
end

function D.extern(name, ...)
    local module = ns.encounterData
    if type(module) ~= "table" or type(module[name]) ~= "function" then
        return nil
    end
    return D.pcallValue(module[name], ...)
end

function D.learnOn()
    local db = D.db()
    return db ~= D.EMPTY and db.bossLearn ~= false
end

function D.shareOn()
    local db = D.db()
    return db ~= D.EMPTY and db.bossShare ~= false
end

function D.dbTable(field, create)
    local db = D.db()
    if db == D.EMPTY then
        return nil
    end
    local store = db[field]
    if type(store) ~= "table" or D.isSecretTable(store) then
        if not create then
            return nil
        end
        store = {}
        db[field] = store
    end
    return store
end

function D.subTable(store, key, create)
    if not store or key == nil then
        return nil
    end
    local sub = store[key]
    if type(sub) ~= "table" then
        if not create then
            return nil
        end
        sub = {}
        store[key] = sub
    end
    return sub
end

function D.readLearned(raw)
    if type(raw) ~= "table" then
        return nil
    end
    local x, y, floor = D.numberOrNil(raw.x), D.numberOrNil(raw.y), D.numberOrNil(raw.floor)
    if not D.inUnit(x, y) or not floor then
        return nil
    end
    local view = raw.view == "world" and "world" or "art"
    local n = math.floor(D.numberOrNil(raw.n) or 1)
    local pos = { view = view, floor = view == "world" and 0 or math.floor(floor), x = x, y = y,
        n = D.clamp(n, 1, D.LEARN_MAX), learned = true }
    pos.room = D.stringOrNil(raw.room)
    if raw.rough == true then
        pos.rough = true
    end
    return pos
end

function D.learnedList(id, create)
    id = D.numberOrNil(id)
    if not id then
        return nil
    end
    return D.subTable(D.dbTable("bossLearned", create), id, create)
end

function D.learnedPos(id, key)
    local list = D.learnedList(id, false)
    if not list or type(key) ~= "string" then
        return nil
    end
    return D.readLearned(list[key])
end

function D.removeLearned(id, key)
    local list = D.learnedList(id, false)
    if not list or type(key) ~= "string" or list[key] == nil then
        return false
    end
    list[key] = nil
    return true
end

function D.spotData()
    local data = ns.mapBossSpots
    if type(data) ~= "table" or D.isSecretTable(data) then
        return nil
    end
    return data
end

function D.spotPos(id, entry, key)
    local data = D.spotData()
    local list = data and D.tableOrNil(data[id])
    local raw = list and D.tableOrNil(list[key])
    if not raw or not entry then
        return nil
    end
    local x, y = D.numberOrNil(raw.x), D.numberOrNil(raw.y)
    if not D.inUnit(x, y) then
        return nil
    end
    local floor = D.numberOrNil(raw.floor)
    local pos = D.placeFrom(entry, floor and math.floor(floor) or nil, x, y, raw.view)
    if pos and raw.rough == true then
        pos.rough = true
    end
    if pos then
        pos.room = D.stringOrNil(raw.room)
    end
    return pos
end

function D.bossSpot(id, key, entry, boss)
    id = D.numberOrNil(id)
    key = D.validKey(key)
    if not id or not key then
        return nil, nil
    end
    entry = entry or D.entry(id)
    local blizzard = D.tableOrNil(D.extern("spot", id, key))
    if blizzard and entry and D.viewAvailable(entry, blizzard) then
        return blizzard, "blizzard"
    end
    local learned = D.learnedPos(id, key)
    if learned and (not entry or D.viewAvailable(entry, learned)) then
        return learned, "learned"
    end
    local own = D.ownBossPos(id, key)
    if own and (not entry or D.viewAvailable(entry, own)) then
        return own, "own"
    end
    local spot = entry and D.spotPos(id, entry, key)
    if spot then
        return spot, "spot"
    end
    boss = boss or D.bossByKey(id, key)
    local pos = entry and boss and D.dataBossPos(entry, boss)
    if pos then
        return pos, "data"
    end
    return nil, nil
end

function D.sourceLine(source, pos)
    if source == "blizzard" then
        return L.INST_BOSS_FROM_BLIZZARD
    end
    if source == "learned" then
        local text = string.format(L.INST_BOSS_LEARNED, pos and pos.n or 1)
        if pos and pos.rough then
            text = text .. " " .. L.INST_ROUGH
        end
        return text
    end
    if source == "own" then
        return string.format(L.INST_BOSS_BY, tostring(pos and pos.by or "?"))
    end
    if source == "spot" then
        return pos and pos.rough and L.INST_BOSS_ROUGH or L.INST_BOSS_FROM_SPOTS
    end
    if source == "data" then
        return L.INST_BOSS_FROM_DATA
    end
    return L.INST_BOSS_UNKNOWN_TIP
end

function D.floorForMap(entry, mapID)
    local floors = D.artFloors(entry)
    if #floors == 0 then
        return nil
    end
    if C_Map and type(C_Map.GetMapArtLayerTextures) == "function" then
        local textures = D.tableOrNil(D.pcallValue(C_Map.GetMapArtLayerTextures, mapID, 1))
        if textures and #textures > 0 then
            local set = {}
            for index = 1, #textures do
                local fileID = D.numberOrNil(textures[index])
                if fileID then
                    set[fileID] = true
                end
            end
            for position = 1, #floors do
                local tiles = floors[position].tiles
                for index = 1, D.ART_COLS * D.ART_ROWS do
                    local fileID = D.numberOrNil(tiles[index])
                    if fileID and set[fileID] then
                        return floors[position].index
                    end
                end
            end
            return nil
        end
    end
    if C_Map and type(C_Map.GetMapGroupID) == "function" and type(C_Map.GetMapGroupMembersInfo) == "function" then
        local group = D.numberOrNil(D.pcallValue(C_Map.GetMapGroupID, mapID))
        local members = group and D.tableOrNil(D.pcallValue(C_Map.GetMapGroupMembersInfo, group))
        if members then
            for position = 1, #members do
                local member = D.tableOrNil(members[position])
                if member and D.numberOrNil(member.mapID) == mapID then
                    for index = 1, #floors do
                        if floors[index].number == position then
                            return floors[index].index
                        end
                    end
                    return floors[position] and floors[position].index or nil
                end
            end
        end
    end
    if #floors == 1 then
        return floors[1].index
    end
    return nil
end

function D.vectorXY(vector)
    if type(vector) ~= "table" or D.isSecretTable(vector) then
        return nil
    end
    local x, y
    if type(vector.GetXY) == "function" then
        local ok, a, b = pcall(vector.GetXY, vector)
        if ok then
            x, y = D.numberOrNil(a), D.numberOrNil(b)
        end
    end
    if not x or not y then
        x, y = D.numberOrNil(vector.x), D.numberOrNil(vector.y)
    end
    return x, y
end

function D.measureArt(entry)
    if not (C_Map and type(C_Map.GetBestMapForUnit) == "function"
        and type(C_Map.GetPlayerMapPosition) == "function") then
        return nil
    end
    local mapID = D.numberOrNil(D.pcallValue(C_Map.GetBestMapForUnit, "player"))
    if not mapID then
        return nil
    end
    local floor = D.floorForMap(entry, mapID)
    if not floor then
        return nil
    end
    local x, y = D.vectorXY(D.pcallValue(C_Map.GetPlayerMapPosition, mapID, "player"))
    if not D.inUnit(x, y) or (x == 0 and y == 0) then
        return nil
    end
    return { view = "art", floor = floor, x = x, y = y }
end

function D.measureWorld(entry, id)
    local north, west, instance = D.unitWorld("player")
    if not north or (instance and instance ~= id) then
        return nil
    end
    local b = D.worldBounds(entry)
    if not b then
        return nil
    end
    local spanW = math.max(b.wMax - b.wMin, D.MIN_SPAN)
    local spanN = math.max(b.nMax - b.nMin, D.MIN_SPAN)
    local x, y = (b.wMax - west) / spanW, (b.nMax - north) / spanN
    if not D.inUnit(x, y) then
        return nil
    end
    return { view = "world", floor = 0, x = x, y = y }
end

function D.measure(id)
    local current, inside = D.currentInstance()
    if not inside or not id or current ~= id then
        return nil, "outside"
    end
    local entry = D.entry(id)
    if not entry then
        return nil, "nodata"
    end
    if D.hasArt(entry) then
        local pos = D.pcallValue(D.measureArt, entry)
        if pos then
            return pos, "art"
        end
    end
    if D.hasWorld(entry) then
        local pos = D.pcallValue(D.measureWorld, entry, id)
        if pos then
            return pos, "world"
        end
    end
    local room = D.pcallValue(D.measureRoom, id)
    if room then
        return room, "room"
    end
    local sub, mini = D.zoneTexts()
    if sub or mini then
        return nil, "zone"
    end
    return nil, "blocked"
end

function D.roomName(raw)
    return D.stringOrNil(raw.name) or D.stringOrNil(raw.en)
end

function D.normBox(b, nMin, nMax, wMin, wMax)
    local spanW = math.max(b.wMax - b.wMin, D.MIN_SPAN)
    local spanN = math.max(b.nMax - b.nMin, D.MIN_SPAN)
    local x1 = D.clamp((b.wMax - wMax) / spanW, 0, 1)
    local x2 = D.clamp((b.wMax - wMin) / spanW, 0, 1)
    local y1 = D.clamp((b.nMax - nMax) / spanN, 0, 1)
    local y2 = D.clamp((b.nMax - nMin) / spanN, 0, 1)
    return (x1 + x2) / 2, (y1 + y2) / 2, x2 - x1, y2 - y1
end

function D.wmoRoomBox(wmo, raw)
    local minx, miny = D.numberOrNil(raw.minx), D.numberOrNil(raw.miny)
    local maxx, maxy = D.numberOrNil(raw.maxx), D.numberOrNil(raw.maxy)
    if not (minx and miny and maxx and maxy) or maxx < minx or maxy < miny then
        return nil
    end
    local nMin, nMax, wMin, wMax = math.huge, -math.huge, math.huge, -math.huge
    local corners = { { minx, miny }, { maxx, miny }, { maxx, maxy }, { minx, maxy } }
    for index = 1, #corners do
        local north, west = D.toWorld(wmo, corners[index][1], corners[index][2])
        nMin, nMax = math.min(nMin, north), math.max(nMax, north)
        wMin, wMax = math.min(wMin, west), math.max(wMax, west)
    end
    return nMin, nMax, wMin, wMax
end

function D.addRoom(list, raw, name, b, nMin, nMax, wMin, wMax, source)
    local x, y, w, h = D.normBox(b, nMin, nMax, wMin, wMax)
    local floor = D.numberOrNil(raw.floor)
    list[#list + 1] = { name = name, en = D.stringOrNil(raw.en), view = "world", x = x, y = y, w = w, h = h,
        index = #list + 1, source = source, floor = floor and math.floor(floor) or nil }
end

function D.rooms(id)
    local entry = D.entry(id)
    if not entry then
        return D.EMPTY
    end
    local cached = D.roomCache[entry]
    if cached then
        return cached
    end
    local list = {}
    local b = D.worldBounds(entry)
    if b then
        local wmo = D.tableOrNil(entry.wmo)
        if wmo then
            for index = 1, #wmo do
                local item = D.tableOrNil(wmo[index])
                local rooms = item and D.validWmo(item) and D.tableOrNil(item.rooms)
                if rooms then
                    for position = 1, #rooms do
                        local raw = D.tableOrNil(rooms[position])
                        local name = raw and D.roomName(raw)
                        if name then
                            local nMin, nMax, wMin, wMax = D.wmoRoomBox(item, raw)
                            if nMin then
                                D.addRoom(list, raw, name, b, nMin, nMax, wMin, wMax, "wmo")
                            end
                        end
                    end
                end
            end
        end
        local areas = D.tableOrNil(entry.areas)
        if areas then
            for index = 1, #areas do
                local raw = D.tableOrNil(areas[index])
                local name = raw and D.roomName(raw)
                if name then
                    local nMin, nMax = D.numberOrNil(raw.nMin), D.numberOrNil(raw.nMax)
                    local wMin, wMax = D.numberOrNil(raw.wMin), D.numberOrNil(raw.wMax)
                    if nMin and nMax and wMin and wMax and nMax >= nMin and wMax >= wMin then
                        D.addRoom(list, raw, name, b, nMin, nMax, wMin, wMax, "area")
                    end
                end
            end
        end
    end
    D.addAliases(id, list)
    D.roomCache[entry] = list
    return list
end

function D.seenData(id)
    local data = D.tableOrNil(ns.mapRoomsSeen)
    return data and D.tableOrNil(data[id]) or nil
end

function D.findRoomFor(list, name)
    for index = 1, #list do
        if list[index].name == name or list[index].en == name then
            return list[index]
        end
    end
    local lower = D.lowerText(name)
    for index = 1, #list do
        local fold, foldEn = D.roomFold(list[index])
        if fold == lower or (foldEn and foldEn == lower) then
            return list[index]
        end
    end
    return nil
end

function D.addAliases(id, list)
    local data = #list > 0 and D.seenData(id)
    if not data then
        return
    end
    for key, raw in pairs(data) do
        raw = D.tableOrNil(raw)
        local name = raw and (D.stringOrNil(raw.name) or (type(key) == "string" and D.stringOrNil(key) or nil))
        local target = raw and D.stringOrNil(raw.room)
        local room = name and target and D.findRoomFor(list, target)
        if room and room.name ~= name and room.en ~= name then
            local aliases = room.aliases or {}
            room.aliases = aliases
            aliases[#aliases + 1] = name
        end
    end
end

function D.roomLabel(room)
    if type(room) ~= "table" then
        return nil
    end
    return D.dataName(room) or room.name
end

function D.roomByName(id, name)
    name = D.stringOrNil(name)
    if not name then
        return nil
    end
    local list = D.rooms(id)
    for index = 1, #list do
        if list[index].name == name or list[index].en == name then
            return list[index]
        end
    end
    return nil
end

function D.roomText(id, name)
    local room = D.roomByName(id, name)
    if room then
        return D.roomLabel(room)
    end
    return D.stringOrNil(name)
end

function D.zoneTexts()
    local sub, mini
    if type(GetSubZoneText) == "function" then
        sub = D.stringOrNil(D.pcallValue(GetSubZoneText))
    end
    if type(GetMinimapZoneText) == "function" then
        mini = D.stringOrNil(D.pcallValue(GetMinimapZoneText))
    end
    return sub, mini
end

function D.lowerText(text)
    local lower = string.gsub(text, "[A-Z]", function(letter)
        return string.char(string.byte(letter) + 32)
    end)
    lower = string.gsub(lower, "\195([\128-\158])", function(byte)
        local code = string.byte(byte)
        if code == 151 then
            return nil
        end
        return "\195" .. string.char(code + 32)
    end)
    lower = string.gsub(lower, "\195\159", "ss")
    lower = string.gsub(lower, "\225\186\158", "ss")
    return lower
end

function D.roomFold(room)
    if not room.fold then
        room.fold = D.lowerText(room.name)
        room.foldEn = room.en and D.lowerText(room.en) or false
    end
    return room.fold, room.foldEn
end

function D.matchRoom(list, text)
    for index = 1, #list do
        if list[index].name == text then
            return list[index]
        end
    end
    for index = 1, #list do
        if list[index].en == text then
            return list[index]
        end
    end
    for index = 1, #list do
        local aliases = list[index].aliases
        if aliases then
            for position = 1, #aliases do
                if aliases[position] == text then
                    return list[index]
                end
            end
        end
    end
    local lower = D.lowerText(text)
    for index = 1, #list do
        local fold = D.roomFold(list[index])
        if fold == lower then
            return list[index]
        end
    end
    for index = 1, #list do
        local _, foldEn = D.roomFold(list[index])
        if foldEn and foldEn == lower then
            return list[index]
        end
    end
    for index = 1, #list do
        local room = list[index]
        if room.aliases then
            if not room.aliasFold then
                room.aliasFold = {}
                for position = 1, #room.aliases do
                    room.aliasFold[position] = D.lowerText(room.aliases[position])
                end
            end
            for position = 1, #room.aliasFold do
                if room.aliasFold[position] == lower then
                    return room
                end
            end
        end
    end
    return nil
end

function D.currentRoom(id)
    local current, inside = D.currentInstance()
    id = D.numberOrNil(id) or current
    if not inside or not id or current ~= id then
        return nil, nil
    end
    local entry = D.entry(id)
    if not entry then
        return nil, nil
    end
    local list = D.rooms(id)
    if #list == 0 then
        return nil, entry
    end
    local sub, mini = D.zoneTexts()
    local key = (sub or "") .. "\001" .. (mini or "")
    local cached = D.roomLookup[id]
    if cached and cached.key == key and cached.list == list then
        return cached.room, entry
    end
    local room = (sub and D.matchRoom(list, sub)) or (mini and D.matchRoom(list, mini)) or nil
    D.roomLookup[id] = { key = key, list = list, room = room }
    return room, entry
end

function D.headerRoom()
    local current, inside = D.currentInstance()
    if not inside or not current or current ~= D.state.id then
        return nil
    end
    return D.currentRoom(current)
end

function D.locateRoom()
    local id, inside = D.currentInstance()
    if not inside or not id or not D.isShown() or D.state.id ~= id then
        return false
    end
    local room, entry = D.currentRoom(id)
    if not room or not entry or not D.hasWorld(entry) then
        D.refresh()
        return false
    end
    if D.state.view ~= "world" then
        D.state.view = "world"
        D.state.zoom = 1
        D.state.panX = 0
        D.state.panY = 0
    end
    local layout = D.currentLayout()
    if layout then
        local x, y = D.pointFromNorm(layout, room.x, room.y)
        D.state.panX = layout.panX + layout.frameWidth / 2 - x
        D.state.panY = layout.panY + layout.frameHeight / 2 - y
        D.currentLayout()
    end
    D.located = room.name
    D.refresh()
    return true
end

function D.autoOpenOn()
    local db = D.db()
    return db ~= D.EMPTY and db.instanceAutoOpen ~= false
end

function D.autoCloseOn()
    local db = D.db()
    return db ~= D.EMPTY and db.instanceAutoClose ~= false
end

function D.gamepadBlocked()
    if type(ns.gamepadSafe) == "function" then
        local ok, value = pcall(ns.gamepadSafe)
        if ok and not D.isSecret(value) and value == true then
            return true
        end
    end
    if type(ns.gamepadCursorPending) == "function" then
        local ok, value = pcall(ns.gamepadCursorPending)
        if ok and not D.isSecret(value) and value == true then
            return true
        end
    end
    return false
end

function D.charStore(create)
    if type(BetterMapsCharDB) == "table" and not D.isSecretTable(BetterMapsCharDB) then
        return BetterMapsCharDB
    end
    if not create then
        return nil
    end
    BetterMapsCharDB = {}
    return BetterMapsCharDB
end

function D.tryAutoOpen(id)
    if not D.autoOpenOn() then
        D.pendingOpen = nil
        return false
    end
    if D.gamepadBlocked() then
        D.pendingOpen = nil
        if not D.gamepadNoticeShown then
            D.gamepadNoticeShown = true
            D.say(L.INST_AUTO_GAMEPAD)
        end
        return false
    end
    if D.inCombat() then
        D.pendingOpen = id
        return false
    end
    D.pendingOpen = nil
    if not D.open(id) then
        return false
    end
    D.autoOpened = D.autoOpened + 1
    D.roomFollow = true
    D.locateRoom()
    return true
end

function D.onEnterInstance(id)
    id = D.numberOrNil(id)
    if not id or not D.entry(id) then
        return false
    end
    D.lastInstance = id
    D.pendingOpen = nil
    local char = D.charStore(true)
    if char and char.lastInstance == id then
        return false
    end
    if char then
        char.lastInstance = id
    end
    return D.tryAutoOpen(id)
end

function D.close()
    D.hide()
end

function D.onLeaveInstance()
    D.lastInstance = nil
    D.pendingOpen = nil
    D.roomFollow = false
    local char = D.charStore(false)
    if char then
        char.lastInstance = nil
    end
    if D.autoCloseOn() and D.isShown() then
        D.close()
    end
end

function D.checkInstance()
    local id, inside = D.currentInstance()
    local known = inside and id and D.entry(id) and id or nil
    if known then
        if known ~= D.lastInstance then
            D.onEnterInstance(known)
        end
        return
    end
    if D.lastInstance or D.pendingOpen then
        D.onLeaveInstance()
        return
    end
    local char = D.charStore(false)
    if char and char.lastInstance ~= nil then
        char.lastInstance = nil
    end
end

function D.resumeOpen()
    local wanted = D.pendingOpen
    if not wanted then
        return false
    end
    local id, inside = D.currentInstance()
    if not inside or id ~= wanted then
        D.pendingOpen = nil
        return false
    end
    return D.tryAutoOpen(wanted)
end

function D.knownInstance()
    local id = D.currentBossInstance()
    if id then
        return id
    end
    local current, inside = D.currentInstance()
    if inside and current and D.entry(current) then
        return current
    end
    return nil
end

function D.logRoom()
    local id = D.knownInstance()
    if not id then
        return false
    end
    local sub, mini = D.zoneTexts()
    local zone = sub or mini
    if not zone then
        return false
    end
    local tag = id .. "\001" .. zone .. "\001" .. (mini or "")
    if D.roomsLogged[tag] then
        return false
    end
    D.roomsLogged[tag] = true
    local list = D.subTable(D.dbTable("roomsSeen", true), id, true)
    if not list then
        return false
    end
    local matched = D.currentRoom(id) ~= nil
    local record = D.tableOrNil(list[zone])
    local fresh = record == nil
    if fresh then
        record = { n = 0 }
        list[zone] = record
    end
    local changed = fresh or record.mini ~= mini or record.matched ~= matched
    record.n = math.min((D.numberOrNil(record.n) or 0) + 1, D.ROOM_LOG_MAX)
    record.mini = mini
    record.matched = matched
    record.t = D.clock()
    D.stats.roomsLogged = D.stats.roomsLogged + 1
    if changed then
        D.syncCall("roomSeen", id, zone, mini, matched, record.n)
    end
    return true
end

function D.onZoneChanged(event)
    if event == "ZONE_CHANGED_NEW_AREA" then
        D.updateLearnEvents()
        D.checkInstance()
    end
    D.logRoom()
    if not D.isShown() then
        return
    end
    if D.roomFollow then
        D.locateRoom()
    else
        D.refresh()
    end
end

function D.positionState(id)
    local _, status = D.measure(id)
    if status == "art" or status == "world" then
        return L.INST_POS_STATE_POINT
    end
    if status == "room" then
        return L.INST_POS_STATE_ROOM
    end
    if status == "zone" then
        return L.INST_POS_STATE_ZONE
    end
    if status == "blocked" then
        return L.INST_POS_STATE_BLOCKED
    end
    return L.INST_POS_STATE_OUTSIDE
end

function D.roomDebugText()
    local id, inside = D.currentInstance()
    local known = inside and id and D.entry(id) and id or nil
    local room = known and D.currentRoom(known) or nil
    return string.format(L.INST_DBG_ROOM, room and D.roomLabel(room) or L.INST_NONE, D.positionState(known),
        known and #D.rooms(known) or 0, D.yesNo(D.autoOpenOn()))
end

function D.zoneDebugText()
    local sub, mini = D.zoneTexts()
    local id = D.knownInstance()
    local list = id and D.subTable(D.dbTable("roomsSeen", false), id, false)
    local logged = 0
    if list then
        for _, record in pairs(list) do
            if D.tableOrNil(record) then
                logged = logged + 1
            end
        end
    end
    return string.format(L.INST_DBG_ZONE, sub or L.INST_NONE, mini or L.INST_NONE, logged)
end

function D.measureRoom(id)
    local room = D.currentRoom(id)
    if not room then
        return nil
    end
    return { view = "world", floor = 0, x = room.x, y = room.y, room = room.name, rough = true }
end

function D.learnPosition(id, key, pos)
    id = D.numberOrNil(id)
    key = D.validKey(key)
    if not id or not key or type(pos) ~= "table" or not D.bossByKey(id, key) then
        return nil
    end
    local x, y = D.numberOrNil(pos.x), D.numberOrNil(pos.y)
    local view = pos.view == "world" and "world" or "art"
    local floor = view == "world" and 0 or D.numberOrNil(pos.floor)
    if not D.inUnit(x, y) or not floor then
        return nil
    end
    floor = math.floor(floor)
    local room = D.stringOrNil(pos.room)
    local rough = pos.rough == true
    local list = D.learnedList(id, true)
    if not list then
        return nil
    end
    local current = D.readLearned(list[key])
    local entry = D.entry(id)
    if current and entry and not D.viewAvailable(entry, current) then
        current = nil
    end
    if current and rough and not current.rough then
        return current
    end
    if current and current.rough and not rough then
        current = nil
    end
    if current and (current.view ~= view or current.floor ~= floor or current.room ~= room) then
        if current.n > 1 then
            list[key].n = current.n - 1
            current.n = current.n - 1
            return current
        end
        current = nil
    end
    local record
    if current then
        local n = current.n
        record = { floor = floor, x = D.round((current.x * n + x) / (n + 1)),
            y = D.round((current.y * n + y) / (n + 1)), n = math.min(n + 1, D.LEARN_MAX) }
    else
        record = { floor = floor, x = D.round(x), y = D.round(y), n = 1 }
    end
    if view == "world" then
        record.view = "world"
    end
    if room then
        record.room = room
    end
    if rough then
        record.rough = true
    end
    list[key] = record
    return D.readLearned(record)
end

function D.dungeonZone()
    if type(IsInInstance) ~= "function" then
        return false
    end
    local ok, inside, kind = pcall(IsInInstance)
    if not ok or D.isSecret(inside) or D.isSecret(kind) or inside ~= true then
        return false
    end
    return kind == "party" or kind == "raid"
end

function D.currentBossInstance()
    if not D.dungeonZone() then
        return nil
    end
    local id, inside = D.currentInstance()
    if not inside or not id or #D.bossList(id) == 0 then
        return nil
    end
    return id
end

function D.syncCall(name, ...)
    local sync = ns.sync
    if type(sync) == "table" and type(sync[name]) == "function" then
        local ok, result = pcall(sync[name], ...)
        return ok and result or nil
    end
    return nil
end

function D.seenList(id, create)
    id = D.numberOrNil(id)
    if not id then
        return nil
    end
    return D.subTable(D.dbTable("bossSeen", create), id, create)
end

function D.seenRecord(id, key)
    local list = D.seenList(id, false)
    return list and type(key) == "string" and D.tableOrNil(list[key]) or nil
end

function D.learnSighting(id, boss, sub, mini, announce)
    local key = boss and D.validKey(boss.key)
    local list = key and D.seenList(id, true)
    if not list then
        return nil
    end
    local record = D.tableOrNil(list[key])
    if not record then
        record = { n = 0 }
        list[key] = record
    end
    record.n = math.min((D.numberOrNil(record.n) or 0) + 1, D.LEARN_MAX)
    record.t = D.clock()
    record.zone = sub
    record.mini = mini
    D.stats.sighted = D.stats.sighted + 1
    D.syncCall("bossZone", id, key, sub, mini, record.n)
    if announce then
        D.say(string.format(L.INST_BOSS_SEEN_ZONE, boss.label or key, sub or mini or L.INST_NONE))
    end
    return record
end

function D.measureAndLearn(id, boss, announce, sighting)
    local pos = D.measure(id)
    if not pos then
        D.stats.measureFailed = D.stats.measureFailed + 1
        if D.currentBossInstance() == id and not (sighting and D.seenRecord(id, boss.key)) then
            local sub, mini = D.zoneTexts()
            D.learnSighting(id, boss, sub, mini, announce and not sighting)
        end
        return nil
    end
    local learned = D.learnPosition(id, boss.key, pos)
    if not learned then
        return nil
    end
    D.stats.learned = D.stats.learned + 1
    if pos.rough then
        D.stats.roomLearned = D.stats.roomLearned + 1
    end
    D.shareLearned(id, boss.key, pos)
    D.syncLearned(id, boss.key, learned)
    if announce then
        local text = string.format(L.INST_BOSS_LEARNED_NOW, boss.label, learned.n)
        if pos.rough then
            text = text .. " " .. L.INST_ROUGH
        end
        D.say(text)
    end
    if D.isShown() and D.state.id == id then
        D.refresh()
    end
    return learned
end

function D.learnKill(id, boss)
    if not D.learnOn() or not boss then
        return false
    end
    local tag = D.nameKey(id, boss.key)
    local now = D.tick()
    local last = D.lastKill[tag]
    if last and now - last < D.KILL_GAP then
        return false
    end
    D.lastKill[tag] = now
    D.lootWatch = { id = id, key = boss.key, untilTime = now + D.LOOT_WINDOW, seen = {} }
    D.measureAndLearn(id, boss, true)
    return true
end

function D.bossHasEncounter(boss, encounterID)
    if boss.enc == encounterID or boss.encounter == encounterID then
        return true
    end
    local encs = boss.encs
    if encs then
        for index = 1, #encs do
            if encs[index] == encounterID then
                return true
            end
        end
    end
    return false
end

function D.bossForEncounter(id, encounterID, name)
    encounterID = D.numberOrNil(encounterID)
    if encounterID then
        local list = D.bossList(id)
        for index = 1, #list do
            if D.bossHasEncounter(list[index], encounterID) then
                D.stats.killByID = D.stats.killByID + 1
                return list[index]
            end
        end
    end
    name = D.stringOrNil(name)
    return name and D.bossByName(id, name) or nil
end

function D.onBossKill(encounterID, name)
    local id = D.currentBossInstance()
    local boss = id and D.bossForEncounter(id, encounterID, name)
    if boss then
        D.stats.killBoss = D.stats.killBoss + 1
        D.learnKill(id, boss)
    end
end

function D.onEncounterEnd(encounterID, name, _, _, success)
    if D.isSecret(success) or (success ~= 1 and success ~= true) then
        return
    end
    local id = D.currentBossInstance()
    local boss = id and D.bossForEncounter(id, encounterID, name)
    if boss then
        D.stats.killEncounter = D.stats.killEncounter + 1
        D.learnKill(id, boss)
    end
end

function D.onCorpse(id, boss)
    local tag = D.nameKey(id, boss.key)
    local now = D.tick()
    local last = D.corpseSeen[tag]
    if last and now - last < D.CORPSE_GAP then
        return
    end
    D.corpseSeen[tag] = now
    D.stats.killCorpse = D.stats.killCorpse + 1
    D.learnKill(id, boss)
end

function D.onUnitSeen(unit)
    if not D.learnOn() then
        return
    end
    local id = D.currentBossInstance()
    if not id then
        return
    end
    local name = D.stringOrNil(D.pcallValue(UnitName, unit))
    local boss = name and D.bossByName(id, name)
    if not boss then
        return
    end
    if type(UnitIsDead) == "function" and D.bool(UnitIsDead, unit) then
        D.onCorpse(id, boss)
        return
    end
    local tag = D.nameKey(id, boss.key)
    if D.targetSeen[tag] then
        return
    end
    D.targetSeen[tag] = true
    if D.learnedPos(id, boss.key) then
        return
    end
    D.measureAndLearn(id, boss, true, true)
end

function D.updateLearnEvents()
    local frame = D.eventFrame
    if not frame then
        return
    end
    local want = D.learnOn() and D.currentBossInstance() ~= nil
    if want == D.learnEventsOn then
        return
    end
    for index = 1, #D.LEARN_EVENTS do
        D.try(frame, want and "RegisterEvent" or "UnregisterEvent", D.LEARN_EVENTS[index])
    end
    D.learnEventsOn = want
end

function D.lootActive()
    local watch = D.lootWatch
    if not watch then
        return nil
    end
    if D.tick() > watch.untilTime then
        D.lootWatch = nil
        return nil
    end
    if not D.learnOn() then
        return nil
    end
    return watch
end

function D.itemIDFromLink(link)
    link = D.stringOrNil(link)
    if not link then
        return nil
    end
    return tonumber(string.match(link, "item:(%d+)"))
end

function D.itemNameFromLink(link)
    link = D.stringOrNil(link)
    return link and D.stringOrNil(string.match(link, "%[(.-)%]")) or nil
end

function D.learnedLoot(id, key, create)
    id = D.numberOrNil(id)
    if not id or type(key) ~= "string" then
        return nil
    end
    return D.subTable(D.subTable(D.dbTable("lootLearned", create), id, create), key, create)
end

function D.storeItemName(itemID, name)
    name = D.stringOrNil(name)
    if not name then
        local info = D.itemInfo(itemID)
        name = info and info.name
    end
    if not name then
        return
    end
    local names = D.dbTable("itemNames", true)
    if names then
        names[itemID] = name
    end
end

function D.storedName(itemID)
    local names = D.dbTable("itemNames", false)
    return names and D.stringOrNil(names[itemID]) or nil
end

function D.learnItem(watch, itemID, name)
    if watch.seen[itemID] then
        return false
    end
    watch.seen[itemID] = true
    local list = D.learnedLoot(watch.id, watch.key, true)
    if not list then
        return false
    end
    list[itemID] = (D.numberOrNil(list[itemID]) or 0) + 1
    D.storeItemName(itemID, name)
    D.stats.lootLearned = D.stats.lootLearned + 1
    D.shareLoot(watch.id, watch.key, itemID)
    D.syncLoot(watch.id, watch.key, itemID, list[itemID])
    if D.loot and D.loot.id == watch.id and D.loot.key == watch.key then
        D.renderLoot()
    end
    return true
end

function D.onLootOpened()
    local watch = D.lootActive()
    if not watch then
        return
    end
    local count = D.numberOrNil(D.pcallValue(GetNumLootItems)) or 0
    for slot = 1, count do
        local kind = D.numberOrNil(D.pcallValue(GetLootSlotType, slot))
        local link = D.pcallValue(GetLootSlotLink, slot)
        local itemID = (kind == nil or kind == D.LOOT_SLOT_ITEM) and D.itemIDFromLink(link) or nil
        if itemID then
            local name, quality, currency
            if type(GetLootSlotInfo) == "function" then
                local ok, _, slotName, _, slotCurrency, slotQuality = pcall(GetLootSlotInfo, slot)
                if ok then
                    name = D.stringOrNil(slotName)
                    quality = D.numberOrNil(slotQuality)
                    currency = D.numberOrNil(slotCurrency)
                end
            end
            if not quality then
                local info = D.itemInfo(itemID)
                quality = info and info.quality
            end
            if not currency and quality and quality >= D.LOOT_QUALITY_MIN then
                D.learnItem(watch, itemID, name or D.itemNameFromLink(link))
            end
        end
    end
end

function D.linkQuality(prefix, itemID)
    if type(prefix) == "string" then
        local tagged = tonumber(string.match(prefix, "^nIQ(%d)"))
        if tagged then
            return tagged
        end
        local code = D.QUALITY_CODES[string.lower(string.sub(prefix, 3, 8))]
        if code then
            return code
        end
    end
    if C_Item and type(C_Item.GetItemQualityByID) == "function" then
        local quality = D.numberOrNil(D.pcallValue(C_Item.GetItemQualityByID, itemID))
        if quality then
            return quality
        end
    end
    local info = D.itemInfo(itemID)
    return info and info.quality or nil
end

function D.onLootChat(text)
    local watch = D.lootActive()
    text = D.stringOrNil(text)
    if not watch or not text then
        return
    end
    for prefix, id, name in string.gmatch(text, "|c([^|]*)|Hitem:(%d+)[^|]*|h%[([^%]]*)%]|h") do
        local itemID = tonumber(id)
        local quality = itemID and D.linkQuality(prefix, itemID)
        if quality and quality >= D.LOOT_QUALITY_MIN then
            D.learnItem(watch, itemID, name)
        end
    end
end

function D.shareReady()
    return D.shareOn() and D.inGuild() and D.registerPrefix()
end

function D.encodeShared(id, view, floor, x, y, kind, rest)
    return string.format("%s;%d;%s;%d;%.4f;%.4f;%s;%s", D.PROTOCOL, id, view, floor, x, y, kind, rest)
end

function D.shareLearned(id, key, pos)
    if not D.shareReady() then
        return false
    end
    local text = D.encodeShared(id, pos.view, pos.view == "world" and 0 or pos.floor, pos.x, pos.y, D.LEARN_KIND, key)
    if D.enqueue(text) then
        D.stats.learnSent = D.stats.learnSent + 1
        return true
    end
    return false
end

function D.shareLoot(id, key, itemID)
    if not D.shareReady() then
        return false
    end
    local text = D.encodeShared(id, "art", 0, 0, 0, D.LOOT_KIND, string.format("%s,%d", key, itemID))
    if D.enqueue(text) then
        D.stats.lootSent = D.stats.lootSent + 1
        return true
    end
    return false
end

function D.syncLearned(id, key, pos)
    local sync = ns.sync
    if type(sync) == "table" and type(sync.boss) == "function" then
        pcall(sync.boss, id, key, pos)
    end
end

function D.syncLoot(id, key, itemID, count)
    local sync = ns.sync
    if type(sync) == "table" and type(sync.loot) == "function" then
        pcall(sync.loot, id, key, itemID, count, D.storedName(itemID))
    end
end

D.SYNC_SILENT = { bz = true, rs = true, qg = true, qt = true }

function D.syncRoom(id, text)
    text = D.stringOrNil(text)
    if not text then
        return nil
    end
    local sync = ns.sync
    local lib = type(sync) == "table" and type(sync.lib) == "function" and D.pcallValue(sync.lib) or nil
    local clean = lib and type(lib.Clean) == "function" and lib.Clean or nil
    local limit = type(sync) == "table" and sync.NAME_MAX or nil
    local list = D.rooms(id)
    for index = 1, #list do
        local room = list[index]
        if room.name == text or room.en == text then
            return room.name
        end
        if clean and (D.pcallValue(clean, lib, room.name, limit) == text
            or (room.en and D.pcallValue(clean, lib, room.en, limit) == text)) then
            return room.name
        end
    end
    return nil
end

function D.syncReceive(kind, payload)
    if D.SYNC_SILENT[kind] then
        return false
    end
    if type(payload) ~= "string" then
        return false
    end
    if kind == "bs" then
        local id, key, floor, x, y, rest =
            string.match(payload, "^(%d+);([^;]+);([^;]+);([%d%.%-]+);([%d%.%-]+);%d+(.*)$")
        local room, flag = "", ""
        if rest and rest ~= "" then
            room, flag = string.match(rest, "^;([^;]*);?([^;]*)$")
        end
        id, key, x, y = tonumber(id), D.validKey(key), tonumber(x), tonumber(y)
        if not id or not key or not room or (flag ~= "" and flag ~= "R") or not D.bossByKey(id, key) then
            D.stats.errors = D.stats.errors + 1
            return false
        end
        local view = floor == "w" and "world" or "art"
        local pos = { view = view, floor = view == "world" and 0 or tonumber(floor), x = x, y = y }
        pos.room = D.syncRoom(id, room)
        if flag == "R" then
            pos.rough = true
        end
        if not D.learnPosition(id, key, pos) then
            D.stats.errors = D.stats.errors + 1
            return false
        end
        D.stats.learnAdded = D.stats.learnAdded + 1
        if D.isShown() and D.state.id == id then
            D.refresh()
        end
        return true
    end
    if kind == "bl" then
        local id, key, item, name = string.match(payload, "^(%d+);([^;]+);(%d+);%d+;(.*)$")
        id, key, item = tonumber(id), D.validKey(key), tonumber(item)
        local list = id and key and item and D.bossByKey(id, key) and D.learnedLoot(id, key, true)
        if not list then
            D.stats.errors = D.stats.errors + 1
            return false
        end
        list[item] = (D.numberOrNil(list[item]) or 0) + 1
        if name and name ~= "" and not D.storedName(item) then
            D.storeItemName(item, name)
        end
        D.stats.lootAdded = D.stats.lootAdded + 1
        if D.loot and D.loot.id == id and D.loot.key == key then
            D.renderLoot()
        end
        return true
    end
    return false
end

function D.questShareOn()
    local db = D.db()
    return db ~= D.EMPTY and db.questShare ~= false
end

function D.receiveQuest(id, view, floor, x, y, rest, sender)
    local quests = ns.instanceQuests
    if type(rest) ~= "string" or string.sub(rest, 1, 2) ~= "q;" or not D.questShareOn()
        or type(quests) ~= "table" or type(quests.receive) ~= "function" then
        D.stats.ignored = D.stats.ignored + 1
        return false
    end
    local ok, err = pcall(quests.receive, id, view, floor, x, y, rest, sender)
    if not ok then
        D.stats.errors = D.stats.errors + 1
        D.fail(err)
        return false
    end
    D.stats.questForwarded = D.stats.questForwarded + 1
    return true
end

function D.receiveShared(id, view, floor, x, y, kind, rest, sender)
    if kind == D.QUEST_KIND then
        D.receiveQuest(id, view, floor, x, y, rest, sender)
        return
    end
    if kind ~= D.LEARN_KIND and kind ~= D.LOOT_KIND then
        D.stats.ignored = D.stats.ignored + 1
        return
    end
    if not D.shareOn() or not D.learnOn() then
        D.stats.ignored = D.stats.ignored + 1
        return
    end
    if kind == D.LEARN_KIND then
        local key = D.validKey(rest)
        if not key or not D.bossByKey(id, key)
            or not D.learnPosition(id, key, { view = view, floor = floor, x = x, y = y }) then
            D.stats.errors = D.stats.errors + 1
            return
        end
        D.stats.learnAdded = D.stats.learnAdded + 1
        if D.isShown() and D.state.id == id then
            D.refresh()
        end
        return
    end
    local key, item = string.match(type(rest) == "string" and rest or "", "^([^,]+),(%d+)$")
    key = D.validKey(key)
    local itemID = tonumber(item)
    local list = key and itemID and D.bossByKey(id, key) and D.learnedLoot(id, key, true)
    if not list then
        D.stats.errors = D.stats.errors + 1
        return
    end
    list[itemID] = (D.numberOrNil(list[itemID]) or 0) + 1
    D.stats.lootAdded = D.stats.lootAdded + 1
    if D.loot and D.loot.id == id and D.loot.key == key then
        D.renderLoot()
    end
end

function D.itemInfo(itemID)
    itemID = D.numberOrNil(itemID)
    if not itemID then
        return nil
    end
    local fn = C_Item and C_Item.GetItemInfo or GetItemInfo
    if type(fn) ~= "function" then
        return nil
    end
    local ok, name, link, quality, _, _, itemType, subType, _, equipLoc, icon = pcall(fn, itemID)
    if not ok then
        return nil
    end
    name = D.stringOrNil(name)
    if not name then
        return nil
    end
    local info = { name = name, link = D.stringOrNil(link), quality = D.numberOrNil(quality),
        type = D.stringOrNil(itemType), subType = D.stringOrNil(subType), equipLoc = D.stringOrNil(equipLoc),
        icon = D.numberOrNil(icon) or D.stringOrNil(icon) }
    if not info.icon then
        local iconFn = C_Item and C_Item.GetItemIconByID or GetItemIcon
        local value = D.pcallValue(iconFn, itemID)
        info.icon = D.numberOrNil(value) or D.stringOrNil(value)
    end
    return info
end

function D.requestItem(itemID)
    if D.itemRequested[itemID] then
        return
    end
    D.itemRequested[itemID] = true
    local started = false
    if type(Item) == "table" and type(Item.CreateFromItemID) == "function" then
        started = pcall(function()
            local item = Item.CreateFromItemID(Item, itemID)
            item.ContinueOnItemLoad(item, D.safe(D.itemLoaded))
        end)
    end
    if not started and C_Item and type(C_Item.RequestLoadItemDataByID) == "function" then
        pcall(C_Item.RequestLoadItemDataByID, itemID)
    end
end

function D.itemLoaded()
    if D.lootRefreshPending then
        return
    end
    D.lootRefreshPending = true
    if not D.after(0, function()
        D.lootRefreshPending = false
        D.renderLoot()
    end) then
        D.lootRefreshPending = false
        D.renderLoot()
    end
end

function D.shippedLoot(id, key)
    local data = ns.mapBossLoot
    if type(data) ~= "table" or D.isSecretTable(data) then
        return D.EMPTY
    end
    local list = D.tableOrNil(data[id])
    return list and D.tableOrNil(list[key]) or D.EMPTY
end

function D.nameMatches(name, raw)
    local lower = string.lower(name)
    local en, de = D.stringOrNil(raw.en), D.stringOrNil(raw.de)
    if en and string.lower(en) == lower then
        return true
    end
    return de ~= nil and string.lower(de) == lower
end

function D.lootList(id, key)
    local rows, seen = {}, {}
    local pending, hidden = 0, 0
    local learned = D.learnedLoot(id, key, false)
    local blizzard = D.tableOrNil(D.extern("loot", id, key)) or D.EMPTY
    for index = 1, #blizzard do
        local itemID = D.numberOrNil(blizzard[index])
        if itemID and not seen[itemID] then
            seen[itemID] = true
            local info = D.itemInfo(itemID)
            if not info then
                D.requestItem(itemID)
            end
            rows[#rows + 1] = { id = itemID, info = info, count = learned and D.numberOrNil(learned[itemID]) or nil,
                blizzard = true }
        end
    end
    local shipped = D.shippedLoot(id, key)
    local rest = {}
    for index = 1, #shipped do
        local raw = D.tableOrNil(shipped[index])
        local itemID = raw and D.numberOrNil(raw.id)
        if itemID and not seen[itemID] then
            seen[itemID] = true
            local count = learned and D.numberOrNil(learned[itemID]) or nil
            local info = D.itemInfo(itemID)
            if info and D.nameMatches(info.name, raw) then
                D.lootMismatch[itemID] = nil
                rest[#rest + 1] = { id = itemID, info = info, count = count }
            elseif count then
                if not info then
                    D.requestItem(itemID)
                end
                rest[#rest + 1] = { id = itemID, info = info, count = count }
            elseif info then
                hidden = hidden + 1
                D.lootMismatch[itemID] = true
            else
                pending = pending + 1
                D.requestItem(itemID)
            end
        end
    end
    if learned then
        local extra = {}
        for rawID, rawCount in pairs(learned) do
            local itemID, count = D.numberOrNil(rawID), D.numberOrNil(rawCount)
            if itemID and count and count > 0 and not seen[itemID] then
                seen[itemID] = true
                local info = D.itemInfo(itemID)
                if not info then
                    D.requestItem(itemID)
                end
                extra[#extra + 1] = { id = itemID, info = info, count = count }
            end
        end
        table.sort(extra, function(a, b)
            if a.count == b.count then
                return a.id < b.id
            end
            return a.count > b.count
        end)
        for index = 1, #extra do
            rows[#rows + 1] = extra[index]
        end
    end
    for index = 1, #rest do
        rows[#rows + 1] = rest[index]
    end
    return rows, pending, hidden
end

function D.qualityColor(quality)
    if quality and type(ITEM_QUALITY_COLORS) == "table" then
        local color = D.tableOrNil(ITEM_QUALITY_COLORS[quality])
        local r, g, b = color and D.numberOrNil(color.r), color and D.numberOrNil(color.g),
            color and D.numberOrNil(color.b)
        if r and g and b then
            return r, g, b
        end
    end
    local color = quality and D.QUALITY_COLORS[quality] or D.COLOR_WHITE
    return color[1], color[2], color[3]
end

function D.slotText(info)
    if not info then
        return ""
    end
    local loc = info.equipLoc
    if loc and loc ~= "INVTYPE_NON_EQUIP_IGNORE" and loc ~= "INVTYPE_NON_EQUIP" then
        local text = D.stringOrNil(_G[loc])
        if text then
            return text
        end
    end
    return info.subType or info.type or ""
end

function D.lootShown()
    local frame = D.window and D.window.loot
    return frame ~= nil and D.bool(frame.IsShown, frame)
end

function D.specialIndex(name)
    if type(UISpecialFrames) ~= "table" then
        return nil
    end
    for index = 1, #UISpecialFrames do
        if UISpecialFrames[index] == name then
            return index
        end
    end
    return nil
end

function D.lootTakesEscape()
    if type(UISpecialFrames) ~= "table" then
        return
    end
    local index = D.specialIndex(D.NAME)
    if index then
        table.remove(UISpecialFrames, index)
    end
    if not D.specialIndex(D.LOOT_PANEL) then
        table.insert(UISpecialFrames, D.LOOT_PANEL)
    end
end

function D.restoreEscape()
    if D.lootShown() or type(UISpecialFrames) ~= "table" then
        return
    end
    local index = D.specialIndex(D.LOOT_PANEL)
    if index then
        table.remove(UISpecialFrames, index)
    end
    D.registerSpecial()
end

function D.lootClosed()
    D.loot = nil
    local window = D.window
    if window and window.side then
        D.try(window.side, "Show")
    end
    D.renderLegend()
    if not D.after(0, D.restoreEscape) then
        D.restoreEscape()
    end
end

function D.hideLoot()
    local frame = D.window and D.window.loot
    if frame then
        D.try(frame, "Hide")
    end
    if D.loot then
        D.lootClosed()
    end
end

function D.textWidth(fontString)
    local width = D.numberOrNil(D.call(fontString, "GetUnboundedStringWidth"))
    return width or D.numberOrNil(D.call(fontString, "GetStringWidth")) or 0
end

function D.dropLastChar(text)
    local cut = string.gsub(text, "[%z\1-\127\194-\244][\128-\191]*$", "")
    return (string.gsub(cut, "%s+$", ""))
end

function D.shorten(fontString, prefix, text, width)
    prefix = prefix or ""
    text = text or ""
    fontString:SetText(prefix .. text)
    if D.textWidth(fontString) <= width then
        return false
    end
    local rest = text
    while rest ~= "" do
        rest = D.dropLastChar(rest)
        fontString:SetText(prefix .. rest .. D.ELLIPSIS)
        if D.textWidth(fontString) <= width then
            return true
        end
    end
    return true
end

function D.closeButton(frame)
    local ok, close = pcall(CreateFrame, "Button", nil, frame, "UIPanelCloseButton")
    if ok and type(close) == "table" then
        close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -2, -2)
        return close
    end
    return D.textCloseButton(frame, frame)
end

function D.buildBackButton(panel)
    local back = CreateFrame("Button", nil, panel)
    back:SetSize(D.LOOT_BACK, D.LOOT_BACK)
    back:SetPoint("TOPLEFT", panel, "TOPLEFT", 4, -6)
    local textured = false
    if D.fileExists(D.LOOT_BACK_UP) then
        textured = D.try(back, "SetNormalTexture", D.LOOT_BACK_UP)
        D.try(back, "SetPushedTexture", D.LOOT_BACK_DOWN)
        D.try(back, "SetHighlightTexture", D.LOOT_BACK_HIGHLIGHT, "ADD")
    end
    back.textured = textured
    if not textured then
        local highlight = back:CreateTexture(nil, "HIGHLIGHT")
        highlight:SetAllPoints(back)
        highlight:SetColorTexture(1, 1, 1, 0.15)
        local arrow = D.text(back, D.FONT_TITLE)
        arrow:SetPoint("CENTER", back, "CENTER", 0, 0)
        arrow:SetText("<")
        back.arrow = arrow
    end
    back:SetScript("OnClick", D.safe(D.hideLoot))
    back:SetScript("OnEnter", D.safe(function(self)
        if type(GameTooltip) ~= "table" then
            return
        end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        D.tooltipLine(L.LOOT_BACK, D.COLOR_WHITE)
        GameTooltip:Show()
    end))
    back:SetScript("OnLeave", D.safe(D.hideTooltip))
    return back
end

function D.lootFocus()
    local state = D.loot
    if not state then
        return false
    end
    local boss = D.bossByKey(state.id, state.key)
    if not boss then
        return false
    end
    return D.focusBoss(state.id, boss)
end

function D.buildLoot()
    local window = D.window
    if not window or not window.side then
        return nil
    end
    if window.loot then
        return window.loot
    end
    local side = window.side
    local panel = CreateFrame("Frame", D.LOOT_PANEL, window.frame)
    panel:SetPoint("TOPLEFT", side, "TOPLEFT", 0, 0)
    panel:SetPoint("BOTTOMRIGHT", side, "BOTTOMRIGHT", 0, 0)
    D.fill(panel, "BACKGROUND", D.COLOR_PANEL)
    D.try(panel, "SetClipsChildren", true)
    panel:EnableMouse(true)
    panel.scrollHandle = D.scrollAttach(panel, D.safe(D.lootWheel), D.LOOT_ROW, D.SCROLL_PRIORITY_LOOT)
    panel:SetScript("OnHide", D.safe(function()
        if D.loot then
            D.lootClosed()
        end
    end))
    panel:Hide()
    local inner = D.SIDE_WIDTH - 12
    panel.back = D.buildBackButton(panel)
    local face = CreateFrame("Frame", nil, panel)
    D.try(face, "EnableMouse", false)
    D.buildFace(face)
    face:SetPoint("TOPLEFT", panel, "TOPLEFT", 6 + D.LOOT_BACK, -4)
    panel.face = face
    local textLeft = 10 + D.LOOT_BACK + D.LOOT_FACE
    panel.textWidth = D.SIDE_WIDTH - textLeft - 6
    local gold = D.COLOR_GOLD
    local title = D.text(panel, D.FONT_TITLE)
    title:SetPoint("TOPLEFT", panel, "TOPLEFT", textLeft, -9)
    title:SetWidth(panel.textWidth)
    D.oneLine(title)
    title:SetTextColor(gold[1], gold[2], gold[3])
    panel.title = title
    local sub = D.text(panel, D.FONT_DIM)
    sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
    sub:SetWidth(panel.textWidth)
    D.oneLine(sub)
    panel.sub = sub
    local show = D.stdButton(panel, inner, 20, L.LOOT_SHOW_MAP)
    show:SetPoint("TOPLEFT", panel, "TOPLEFT", 6, -46)
    show:SetScript("OnClick", D.safe(D.lootFocus))
    panel.show = show
    local empty = D.text(panel, D.FONT_SMALL)
    empty:SetPoint("TOPLEFT", panel, "TOPLEFT", 8, -D.LOOT_TOP - 2)
    empty:SetWidth(D.SIDE_WIDTH - 16)
    empty:SetJustifyH("LEFT")
    D.try(empty, "SetWordWrap", true)
    empty:Hide()
    panel.empty = empty
    local foot = D.text(panel, D.FONT_DIM)
    D.oneLine(foot)
    foot:SetWidth(D.SIDE_WIDTH - 16)
    panel.foot = foot
    panel.rows = {}
    window.loot = panel
    return panel
end

function D.lootRow(frame, index)
    local row = frame.rows[index]
    if row then
        return row
    end
    row = CreateFrame("Button", nil, frame)
    row:SetHeight(D.LOOT_ROW)
    row:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -D.LOOT_TOP - (index - 1) * D.LOOT_ROW)
    row:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -4, -D.LOOT_TOP - (index - 1) * D.LOOT_ROW)
    local highlight = row:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints(row)
    highlight:SetColorTexture(1, 1, 1, 0.1)
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(D.LOOT_ICON, D.LOOT_ICON)
    row.icon:SetPoint("LEFT", row, "LEFT", 2, 0)
    row.slot = D.text(row, D.FONT_DIM)
    row.slot:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    D.oneLine(row.slot, "RIGHT")
    row.label = D.text(row, D.FONT_TEXT)
    row.label:SetPoint("LEFT", row.icon, "RIGHT", 6, 0)
    row.label:SetPoint("RIGHT", row.slot, "LEFT", -6, 0)
    D.oneLine(row.label)
    row:EnableMouse(true)
    D.try(row, "RegisterForClicks", "LeftButtonUp", "RightButtonUp")
    row:SetScript("OnEnter", D.safe(D.lootEnter))
    row:SetScript("OnLeave", D.safe(D.hideTooltip))
    row:SetScript("OnClick", D.safe(D.lootClick))
    D.scrollRow(frame.scrollHandle, row, D.safe(D.lootWheel))
    frame.rows[index] = row
    return row
end

function D.columnTotal()
    local window = D.window
    local frameHeight = D.numberOrNil(D.call(window.frame, "GetHeight")) or D.HEIGHT
    return frameHeight - window.top - D.HEAD_HEIGHT - D.BAR_HEIGHT - window.margin - D.STATUS_HEIGHT
        - D.TAB_HEIGHT - D.TAB_GAP
end

function D.columnHeight(minimum)
    local window = D.window
    local height = D.numberOrNil(D.call(window.side, "GetHeight"))
    if not height or height < minimum then
        height = D.columnTotal() - (D.legendHeight or 0)
    end
    return height
end

function D.lootCapacity()
    local height = D.columnHeight(D.LOOT_TOP + D.LOOT_FOOT + D.LOOT_ROW)
    return math.max(1, math.floor((height - D.LOOT_TOP - D.LOOT_FOOT) / D.LOOT_ROW))
end

function D.openLoot(id, boss)
    if not boss or not D.entry(id) then
        return false
    end
    local frame = D.buildLoot()
    if not frame then
        return false
    end
    if D.panel then
        D.closePanel()
    end
    D.hideTooltip()
    if not D.loot or D.loot.id ~= id or D.loot.key ~= boss.key then
        D.lootOffset = 0
    end
    D.loot = { id = id, key = boss.key }
    D.try(D.window.side, "Hide")
    frame:Show()
    D.lootTakesEscape()
    D.renderLegend()
    D.renderLoot()
    return true
end

function D.toggleLoot(id, boss)
    if D.lootShown() and D.loot and D.loot.id == id and D.loot.key == boss.key then
        D.hideLoot()
        return false
    end
    return D.openLoot(id, boss)
end

function D.scrollLoot(delta)
    delta = D.numberOrNil(delta)
    if not delta or not D.loot then
        return
    end
    D.lootOffset = math.max(0, (D.lootOffset or 0) - (delta > 0 and 1 or -1))
    D.renderLoot()
end

function D.blizzardPending(id, key)
    local module = ns.encounterData
    local pending = type(module) == "table" and D.tableOrNil(module.pendingLoot)
    return pending ~= nil and pending.id == id and pending.key == key
end

function D.lootSources(rows)
    local game, guild, shipped = false, false, false
    for index = 1, #rows do
        local item = rows[index]
        if item.blizzard then
            game = true
        elseif item.count then
            guild = true
        else
            shipped = true
        end
    end
    local parts = {}
    if game then
        parts[#parts + 1] = L.LOOT_FROM_GAME
    end
    if guild then
        parts[#parts + 1] = L.LOOT_FROM_GUILD
    end
    if shipped then
        parts[#parts + 1] = L.LOOT_FROM_SHIPPED
    end
    return table.concat(parts, " \194\183 ")
end

function D.renderLoot()
    local state = D.loot
    local frame = D.window and D.window.loot
    if not state or not frame or not D.lootShown() then
        return
    end
    local boss = D.bossByKey(state.id, state.key)
    local entry = D.entry(state.id)
    if not boss or not entry then
        D.hideLoot()
        return
    end
    D.applyFace(frame.face, boss)
    D.sizeFace(frame.face, D.LOOT_FACE)
    frame.fullTitle = boss.label
    D.shorten(frame.title, "", boss.label, frame.textWidth)
    local rows, pending, hidden = D.lootList(state.id, state.key)
    local loading = pending > 0 or D.blizzardPending(state.id, state.key)
    local source = D.lootSources(rows)
    if source == "" then
        source = string.format(L.LOOT_SUB, D.displayName(state.id, entry))
    end
    frame.fullSub = source
    D.shorten(frame.sub, "", source, frame.textWidth)
    local capacity = D.lootCapacity()
    D.lootOffset = D.clamp(D.lootOffset or 0, 0, math.max(0, #rows - capacity))
    local offset = D.lootOffset
    local count = math.max(0, math.min(#rows - offset, capacity))
    for index = 1, count do
        local item = rows[offset + index]
        local row = D.lootRow(frame, index)
        local info = item.info
        row.itemID = item.id
        row.link = info and info.link or nil
        local name = info and info.name or D.storedName(item.id) or ("#" .. tostring(item.id))
        row.itemName = name
        if item.count then
            name = name .. "  |c" .. D.COLOR_SEEN .. string.format(L.LOOT_SEEN, item.count) .. "|r"
        end
        row.label:SetText(name)
        row.label:SetTextColor(D.qualityColor(info and info.quality))
        if not (info and info.icon and D.try(row.icon, "SetTexture", info.icon)) then
            D.try(row.icon, "SetTexture", D.LOOT_UNKNOWN_ICON)
        end
        row.slot:SetText(D.slotText(info))
        row.count = item.count
        row:Show()
    end
    for index = count + 1, #frame.rows do
        frame.rows[index].itemID = nil
        D.try(frame.rows[index], "Hide")
    end
    if #rows == 0 then
        frame.empty:SetText(loading and L.LOOT_LOADING or L.LOOT_EMPTY)
        frame.empty:Show()
    else
        frame.empty:Hide()
    end
    local rest = #rows - offset - count
    if rest > 0 then
        frame.foot:SetText(string.format(L.INST_BOSS_MORE, rest))
    elseif loading and #rows > 0 then
        frame.foot:SetText(L.LOOT_LOADING)
    else
        frame.foot:SetText(L.LOOT_HINT)
    end
    local lines = #rows == 0 and 2 or math.max(count, 1)
    frame.foot:ClearAllPoints()
    frame.foot:SetPoint("TOPLEFT", frame, "TOPLEFT", 8, -D.LOOT_TOP - lines * D.LOOT_ROW - 4)
    D.info.lootRows = count
    D.info.lootCapacity = capacity
    D.info.lootTotal = #rows
    D.info.lootPending = pending
    D.info.lootLoading = loading
    D.info.lootHidden = hidden
end

function D.buildLegend(window, frame)
    local legend = CreateFrame("Frame", nil, frame)
    legend:SetPoint("BOTTOMLEFT", window.canvas, "BOTTOMRIGHT", D.GAP, 0)
    legend:SetWidth(D.SIDE_WIDTH)
    legend:SetHeight(D.LEGEND_SHORT)
    D.fill(legend, "BACKGROUND", D.COLOR_PANEL)
    local line = legend:CreateTexture(nil, "ARTWORK")
    line:SetPoint("TOPLEFT", legend, "TOPLEFT", 6, 0)
    line:SetPoint("TOPRIGHT", legend, "TOPRIGHT", -6, 0)
    line:SetHeight(1)
    line:SetColorTexture(0.6, 0.6, 0.6, 0.45)
    legend.line = line
    legend.width = D.SIDE_WIDTH - 16
    legend.lines = {}
    for index = 1, #D.LEGEND_LIST do
        local text = D.text(legend, D.FONT_DIM)
        text:SetPoint("TOPLEFT", legend, "TOPLEFT", 8, -D.LEGEND_TOP - (index - 1) * D.LEGEND_LINE)
        text:SetWidth(legend.width)
        D.oneLine(text)
        legend.lines[index] = text
    end
    local short = D.text(legend, D.FONT_DIM)
    short:SetPoint("TOPLEFT", legend, "TOPLEFT", 8, -D.LEGEND_TOP)
    short:SetWidth(legend.width)
    D.oneLine(short)
    short:Hide()
    legend.short = short
    local tips = {}
    for index = 1, #D.LEGEND_TIPS do
        tips[index] = L[D.LEGEND_TIPS[index]]
    end
    legend.tips = tips
    legend:EnableMouse(true)
    legend:SetScript("OnEnter", D.safe(D.legendEnter))
    legend:SetScript("OnLeave", D.safe(D.hideTooltip))
    window.legend = legend
end

function D.legendEnter(legend)
    if type(GameTooltip) ~= "table" then
        return
    end
    GameTooltip:SetOwner(legend, "ANCHOR_LEFT")
    D.tooltipLine(L.LEGEND_TITLE, D.COLOR_GOLD)
    for index = 1, #legend.tips do
        D.tooltipLine(legend.tips[index], D.COLOR_WHITE, true)
    end
    GameTooltip:Show()
end

function D.legendFullHeight()
    return D.LEGEND_TOP + #D.LEGEND_LIST * D.LEGEND_LINE + D.LEGEND_BOTTOM
end

function D.renderLegend()
    local window = D.window
    local legend = window and window.legend
    if not legend then
        return
    end
    local full = D.legendFullHeight()
    local need = D.SIDE_HEAD + D.SIDE_HINT + D.SIDE_MORE + D.LEGEND_MIN_ROWS * D.SIDE_ROW
    local compact = D.columnTotal() - full < need
    local context = D.lootShown() and "loot" or "list"
    local height = compact and D.LEGEND_SHORT or full
    D.legendHeight = height
    legend:SetHeight(height)
    local stamp = (compact and "short" or "full") .. ":" .. context
    D.info.legend = compact and "short" or "full"
    D.info.legendContext = context
    if legend.stamp == stamp then
        return
    end
    legend.stamp = stamp
    if compact then
        for index = 1, #legend.lines do
            D.try(legend.lines[index], "Hide")
        end
        D.shorten(legend.short, "|cffffd100?|r  ", L.LEGEND_SHORT, legend.width)
        legend.short:Show()
        return
    end
    legend.short:Hide()
    local spec = context == "loot" and D.LEGEND_LOOT or D.LEGEND_LIST
    for index = 1, #legend.lines do
        local pair = spec[index]
        local text = legend.lines[index]
        if pair then
            D.shorten(text, "|cffffd100" .. L[pair[1]] .. "|r ", L[pair[2]], legend.width)
            text:Show()
        else
            D.try(text, "Hide")
        end
    end
end

function D.lootEnter(row)
    if not row.itemID or type(GameTooltip) ~= "table" then
        return
    end
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    if not D.try(GameTooltip, "SetItemByID", row.itemID) then
        D.tooltipLine(row.itemName, D.COLOR_WHITE)
    end
    if row.count then
        D.tooltipLine(string.format(L.LOOT_SEEN, row.count), D.COLOR_GRAY)
    end
    GameTooltip:Show()
end

function D.insertLink(link)
    if type(ChatFrameUtil) == "table" and type(ChatFrameUtil.InsertLink) == "function"
        and pcall(ChatFrameUtil.InsertLink, link) then
        return true
    end
    if type(ChatEdit_InsertLink) == "function" and pcall(ChatEdit_InsertLink, link) then
        return true
    end
    return false
end

function D.lootClick(row)
    if not row.itemID or not D.shiftDown() then
        return false
    end
    local link = row.link
    if not link then
        local info = D.itemInfo(row.itemID)
        link = info and info.link
    end
    if not link then
        return false
    end
    return D.insertLink(link)
end

function D.sortedIDs(store)
    local ids = {}
    if type(store) == "table" then
        for id, value in pairs(store) do
            if D.numberOrNil(id) and type(value) == "table" then
                ids[#ids + 1] = id
            end
        end
    end
    table.sort(ids)
    return ids
end

function D.sortedKeys(store)
    local keys = {}
    for key in pairs(store) do
        if D.validKey(key) then
            keys[#keys + 1] = key
        end
    end
    table.sort(keys)
    return keys
end

function D.exportItem(itemID, count)
    local info = D.itemInfo(itemID)
    local name = D.storedName(itemID) or (info and info.name) or ""
    local en, de = name, ""
    local locale = D.stringOrNil(D.pcallValue(GetLocale))
    if locale and string.sub(locale, 1, 2) == "de" then
        en, de = "", name
    end
    return string.format("      { id = %d, en = %q, de = %q, n = %d },", itemID, en, de, count)
end

function D.exportText()
    local lines = { "local spots = {" }
    local spotCount, itemCount = 0, 0
    local learned = D.dbTable("bossLearned", false)
    local ids = D.sortedIDs(learned)
    for index = 1, #ids do
        local id = ids[index]
        local entry = D.entry(id)
        local list = learned[id]
        local inner = {}
        local keys = D.sortedKeys(list)
        for position = 1, #keys do
            local key = keys[position]
            local pos = D.readLearned(list[key])
            if pos then
                local floor = pos.view == "world" and 0 or (entry and D.floorNumber(entry, pos.floor) or pos.floor)
                inner[#inner + 1] = string.format("    [%q] = { floor = %d, x = %.4f, y = %.4f, n = %d%s },", key,
                    floor, pos.x, pos.y, pos.n, pos.view == "world" and ", view = \"world\"" or "")
                spotCount = spotCount + 1
            end
        end
        if #inner > 0 then
            lines[#lines + 1] = string.format("  [%d] = {", id)
            for position = 1, #inner do
                lines[#lines + 1] = inner[position]
            end
            lines[#lines + 1] = "  },"
        end
    end
    lines[#lines + 1] = "}"
    lines[#lines + 1] = "local loot = {"
    local loot = D.dbTable("lootLearned", false)
    ids = D.sortedIDs(loot)
    for index = 1, #ids do
        local id = ids[index]
        local list = loot[id]
        local bosses = {}
        local keys = D.sortedKeys(list)
        for position = 1, #keys do
            local key = keys[position]
            local items = {}
            if type(list[key]) == "table" then
                for rawID, rawCount in pairs(list[key]) do
                    local itemID, count = D.numberOrNil(rawID), D.numberOrNil(rawCount)
                    if itemID and count and count > 0 then
                        items[#items + 1] = { id = itemID, count = math.floor(count) }
                    end
                end
            end
            table.sort(items, function(a, b)
                if a.count == b.count then
                    return a.id < b.id
                end
                return a.count > b.count
            end)
            if #items > 0 then
                bosses[#bosses + 1] = string.format("    [%q] = {", key)
                for item = 1, #items do
                    bosses[#bosses + 1] = D.exportItem(items[item].id, items[item].count)
                    itemCount = itemCount + 1
                end
                bosses[#bosses + 1] = "    },"
            end
        end
        if #bosses > 0 then
            lines[#lines + 1] = string.format("  [%d] = {", id)
            for position = 1, #bosses do
                lines[#lines + 1] = bosses[position]
            end
            lines[#lines + 1] = "  },"
        end
    end
    lines[#lines + 1] = "}"
    lines[#lines + 1] = "return spots, loot"
    return table.concat(lines, "\n"), spotCount, itemCount
end

function D.buildExport()
    if D.exportFrame then
        return D.exportFrame
    end
    local frame
    if D.chosenStyle() == "flat" then
        frame = CreateFrame("Frame", D.EXPORT_NAME, UIParent)
        D.flatStyle(frame, D.STYLE_WINDOW)
    else
        frame = D.makeFrame("Frame", D.EXPORT_NAME, UIParent, "BackdropTemplate")
    end
    D.applyStyle(frame, D.STYLE_WINDOW)
    frame:SetSize(D.EXPORT_WIDTH, D.EXPORT_HEIGHT)
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    D.try(frame, "SetFrameStrata", "DIALOG")
    D.try(frame, "SetClampedToScreen", true)
    D.try(frame, "SetToplevel", true)
    frame:EnableMouse(true)
    D.try(frame, "SetMovable", true)
    D.try(frame, "RegisterForDrag", "LeftButton")
    frame:SetScript("OnDragStart", D.safe(function(self)
        D.try(self, "StartMoving")
    end))
    frame:SetScript("OnDragStop", D.safe(function(self)
        D.try(self, "StopMovingOrSizing")
    end))
    local title = D.text(frame, D.FONT_TITLE)
    title:SetPoint("TOP", frame, "TOP", 0, -16)
    title:SetText(L.EXPORT_TITLE)
    frame.title = title
    local close = D.closeButton(frame)
    close:SetScript("OnClick", D.safe(function()
        frame:Hide()
    end))
    frame.close = close
    local ok, scroll = pcall(CreateFrame, "ScrollFrame", nil, frame, "UIPanelScrollFrameTemplate")
    if not ok or type(scroll) ~= "table" then
        scroll = CreateFrame("ScrollFrame", nil, frame)
    end
    scroll:SetPoint("TOPLEFT", frame, "TOPLEFT", 20, -42)
    scroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -40, 52)
    local box = CreateFrame("EditBox", nil, scroll)
    D.try(box, "SetMultiLine", true)
    D.try(box, "SetAutoFocus", false)
    D.try(box, "SetMaxLetters", 0)
    D.try(box, "SetMaxBytes", 0)
    D.setFont(box, { "ChatFontSmall", "ChatFontNormal", "GameFontHighlightSmall" })
    box:SetWidth(D.EXPORT_WIDTH - 70)
    box:SetHeight(D.EXPORT_HEIGHT - 100)
    box:SetScript("OnEscapePressed", D.safe(function()
        frame:Hide()
    end))
    box:SetScript("OnTextChanged", D.safe(function(self, user)
        if user == true and frame.exportText then
            D.try(self, "SetText", frame.exportText)
            D.try(self, "HighlightText")
        end
    end))
    D.try(scroll, "SetScrollChild", box)
    frame.scroll = scroll
    frame.box = box
    local select = D.stdButton(frame, 160, 22, L.EXPORT_SELECT)
    select:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 20, 18)
    select:SetScript("OnClick", D.safe(function()
        D.try(box, "SetFocus")
        D.try(box, "HighlightText")
    end))
    frame.select = select
    local hint = D.text(frame, D.FONT_DIM)
    hint:SetPoint("LEFT", select, "RIGHT", 10, 0)
    hint:SetPoint("RIGHT", frame, "RIGHT", -20, 0)
    D.oneLine(hint)
    hint:SetText(L.EXPORT_HINT)
    frame.hint = hint
    frame:Hide()
    if type(UISpecialFrames) == "table" and not D.specialIndex(D.EXPORT_NAME) then
        table.insert(UISpecialFrames, D.EXPORT_NAME)
    end
    D.exportFrame = frame
    return frame
end

function D.showCopy(text, title, hint)
    if type(text) ~= "string" then
        return false
    end
    local ok, frame = pcall(D.buildExport)
    if not ok or type(frame) ~= "table" then
        D.fail(frame)
        return false
    end
    frame.exportText = text
    if frame.title then
        D.try(frame.title, "SetText", title or L.EXPORT_TITLE)
    end
    if frame.hint then
        D.try(frame.hint, "SetText", hint or L.EXPORT_HINT)
    end
    frame.box:SetText(text)
    frame:Show()
    D.try(frame.box, "SetFocus")
    D.try(frame.box, "HighlightText")
    return true
end

function D.export()
    local text, spots, items = D.exportText()
    D.showCopy(text, L.EXPORT_TITLE, L.EXPORT_HINT)
    D.say(string.format(L.EXPORT_DONE, spots, items))
    return text
end

function D.countSpots()
    local spots, rough = 0, 0
    local data = D.spotData()
    if data then
        for id, list in pairs(data) do
            list = D.numberOrNil(id) and D.tableOrNil(list)
            if list then
                for key, raw in pairs(list) do
                    raw = D.tableOrNil(raw)
                    if type(key) == "string" and raw and D.inUnit(D.numberOrNil(raw.x), D.numberOrNil(raw.y)) then
                        spots = spots + 1
                        if raw.rough == true then
                            rough = rough + 1
                        end
                    end
                end
            end
        end
    end
    return spots, rough
end

function D.countLearned()
    local learned = 0
    local store = D.dbTable("bossLearned", false)
    if store then
        for id, list in pairs(store) do
            if D.numberOrNil(id) and type(list) == "table" then
                for key, raw in pairs(list) do
                    if type(key) == "string" and D.readLearned(raw) then
                        learned = learned + 1
                    end
                end
            end
        end
    end
    local manual = 0
    local own = D.bossStore(false)
    if own then
        for id, list in pairs(own) do
            if D.numberOrNil(id) and type(list) == "table" then
                for key, pos in pairs(list) do
                    if type(key) == "string" and D.validBossPos(pos) then
                        manual = manual + 1
                    end
                end
            end
        end
    end
    return learned, manual
end

function D.countShippedLoot()
    local total, checked, mismatch, uncached = 0, 0, 0, 0
    local data = ns.mapBossLoot
    if type(data) ~= "table" or D.isSecretTable(data) then
        return total, checked, mismatch, uncached
    end
    for id, bosses in pairs(data) do
        bosses = D.numberOrNil(id) and D.tableOrNil(bosses)
        if bosses then
            for _, items in pairs(bosses) do
                items = D.tableOrNil(items)
                if items then
                    for index = 1, #items do
                        local raw = D.tableOrNil(items[index])
                        local itemID = raw and D.numberOrNil(raw.id)
                        if itemID then
                            total = total + 1
                            local info = D.itemInfo(itemID)
                            if not info then
                                uncached = uncached + 1
                            elseif D.nameMatches(info.name, raw) then
                                checked = checked + 1
                                D.lootMismatch[itemID] = nil
                            else
                                checked = checked + 1
                                mismatch = mismatch + 1
                                D.lootMismatch[itemID] = true
                            end
                        end
                    end
                end
            end
        end
    end
    return total, checked, mismatch, uncached
end

function D.countLearnedLoot()
    local items, lists = 0, 0
    local store = D.dbTable("lootLearned", false)
    if store then
        for id, bosses in pairs(store) do
            if D.numberOrNil(id) and type(bosses) == "table" then
                for key, list in pairs(bosses) do
                    if type(key) == "string" and type(list) == "table" then
                        local found = 0
                        for itemID, count in pairs(list) do
                            if D.numberOrNil(itemID) and (D.numberOrNil(count) or 0) > 0 then
                                found = found + 1
                            end
                        end
                        if found > 0 then
                            items = items + found
                            lists = lists + 1
                        end
                    end
                end
            end
        end
    end
    local names = 0
    local stored = D.dbTable("itemNames", false)
    if stored then
        for itemID, name in pairs(stored) do
            if D.numberOrNil(itemID) and D.stringOrNil(name) then
                names = names + 1
            end
        end
    end
    return items, lists, names
end

function D.countSeen()
    local seen, rooms, matched = 0, 0, 0
    local store = D.dbTable("bossSeen", false)
    if store then
        for _, list in pairs(store) do
            if D.tableOrNil(list) then
                for _, record in pairs(list) do
                    if D.tableOrNil(record) then
                        seen = seen + 1
                    end
                end
            end
        end
    end
    store = D.dbTable("roomsSeen", false)
    if store then
        for _, list in pairs(store) do
            if D.tableOrNil(list) then
                for _, record in pairs(list) do
                    if D.tableOrNil(record) then
                        rooms = rooms + 1
                        if record.matched == true then
                            matched = matched + 1
                        end
                    end
                end
            end
        end
    end
    return seen, rooms, matched
end

function D.learnDebug()
    local spots, rough = D.countSpots()
    local learned, manual = D.countLearned()
    D.say(string.format(L.BOSS_DBG_FILES, D.yesNo(D.spotData() ~= nil),
        D.yesNo(type(ns.mapBossLoot) == "table" and not D.isSecretTable(ns.mapBossLoot))))
    D.say(string.format(L.BOSS_DBG_SPOTS, spots, rough, learned, manual))
    local total, checked, mismatch, uncached = D.countShippedLoot()
    local items, lists, names = D.countLearnedLoot()
    D.say(string.format(L.BOSS_DBG_LOOT, total, checked, mismatch, uncached, items, lists, names))
    local s = D.stats
    local watch = D.lootActive()
    D.extern("debug")
    D.say(string.format(L.BOSS_DBG_STATE, D.learnOn() and L.STATE_ON or L.STATE_OFF,
        D.shareOn() and L.STATE_ON or L.STATE_OFF, watch and tostring(watch.key) or L.INST_NONE,
        s.learned, s.measureFailed, s.learnSent, s.learnAdded, s.lootLearned, s.lootSent, s.lootAdded))
    D.say(string.format(L.BOSS_DBG_KILLS, s.killBoss, s.killEncounter, s.killCorpse))
    local seen, rooms, matched = D.countSeen()
    D.say(string.format(L.BOSS_DBG_SEEN, seen, s.sighted, rooms, matched))
    local sync = D.syncCall("counts")
    if type(sync) == "table" then
        D.say(string.format(L.BOSS_DBG_SYNC, sync.enabled and L.STATE_ON or L.STATE_OFF,
            sync.collecting and L.STATE_ON or L.STATE_OFF, sync.queue or 0, sync.received or 0))
    end
    return { spots = spots, rough = rough, learned = learned, manual = manual, loot = total, checked = checked,
        mismatch = mismatch, uncached = uncached, items = items, lists = lists, names = names, seen = seen,
        rooms = rooms, matched = matched }
end

function D.onEvent(event, ...)
    if D.isSecret(event) or type(event) ~= "string" then
        return
    end
    if event == "CHAT_MSG_ADDON" then
        D.receive(...)
    elseif event == "UPDATE_MOUSEOVER_UNIT" then
        D.onUnitSeen("mouseover")
    elseif event == "PLAYER_TARGET_CHANGED" then
        D.onUnitSeen("target")
    elseif event == "BOSS_KILL" then
        D.onBossKill(...)
    elseif event == "ENCOUNTER_END" then
        D.onEncounterEnd(...)
    elseif event == "LOOT_OPENED" or event == "LOOT_READY" then
        D.onLootOpened()
    elseif event == "CHAT_MSG_LOOT" then
        D.onLootChat(...)
    elseif event == "GET_ITEM_INFO_RECEIVED" then
        if D.lootShown() then
            D.itemLoaded()
        end
    elseif event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
        D.registerPrefix()
        if event == "PLAYER_ENTERING_WORLD" then
            D.updateLearnEvents()
            D.refresh()
            D.checkInstance()
            D.logRoom()
        end
    elseif event == "ZONE_CHANGED_NEW_AREA" or event == "ZONE_CHANGED" or event == "ZONE_CHANGED_INDOORS" then
        D.onZoneChanged(event)
    elseif event == "PLAYER_REGEN_ENABLED" then
        if #D.queue > 0 then
            D.startFlush(0)
        end
        D.resumeOpen()
    end
end

pcall(function()
    local events = CreateFrame("Frame")
    events:SetScript("OnEvent", function(_, event, ...)
        local ok, err = pcall(D.onEvent, event, ...)
        if not ok then
            D.fail(err)
        end
    end)
    for _, name in ipairs({ "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "CHAT_MSG_ADDON", "PLAYER_REGEN_ENABLED",
        "ZONE_CHANGED_NEW_AREA", "GET_ITEM_INFO_RECEIVED" }) do
        pcall(events.RegisterEvent, events, name)
    end
    for index = 1, #D.ROOM_EVENTS do
        pcall(events.RegisterEvent, events, D.ROOM_EVENTS[index])
    end
    D.eventFrame = events
end)

if type(ns.onLanguageChanged) == "function" then
    ns.onLanguageChanged(function()
        D.bossCache = setmetatable({}, { __mode = "k" })
        D.listCache = nil
        D.listSource = nil
        D.roomLookup = {}
        if D.window then
            D.renderTabs()
            D.refresh()
        end
    end)
end
