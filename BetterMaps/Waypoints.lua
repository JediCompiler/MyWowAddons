local ADDON, ns = ...
local L = ns.L

local W = {}
ns.waypoints = W

W.TICK = 0.1
W.ARRIVE = 15
W.CLEAR_AFTER = 5
W.SCALE_MIN = 0.6
W.SCALE_MAX = 1.6
W.SCALE_DEFAULT = 1
W.PAUSE = 2
W.TWO_PI = math.pi * 2
W.COLOR = { 0.2, 0.9, 0.2 }
W.GRAY = { 0.55, 0.55, 0.55 }
W.IDLE_COLOR = { 0.6, 0.6, 0.6 }
W.IDLE_ALPHA = 0.7
W.NEAR = 5
W.ARROW_SIZE = 56
W.FRAME_WIDTH = 160
W.FRAME_HEIGHT = 100
W.PIN_SIZE = 18
W.PIN_LEVEL = 2200
W.DOT_SIZE = 10
W.DOT_MARGIN = 6
W.DOT_LEVEL = 5
W.OUTDOOR = { 233.3, 200, 166.7, 133.3, 100, 66.7 }
W.INDOOR = { 300, 240, 180, 120, 80, 60 }
W.ARROW_FILE = "Interface\\AddOns\\" .. ADDON .. "\\Textures\\arrow"
W.ARROW_ATLASES = {
    { atlas = "Navigation-Tracked-Arrow", rotate = true },
    { atlas = "NPE_ArrowUp", rotate = true },
    { atlas = "UI-QuestPoi-QuestNumber-SuperTracked", rotate = false },
}
W.GLYPHS = { "↑", "↖", "←", "↙", "↓", "↘", "→", "↗" }
W.DOT_SOURCES = {
    { file = "Interface\\COMMON\\Indicator-Green" },
    { atlas = "Waypoint-MapPin-Tracked" },
}
W.DEFAULT_POS = { point = "TOP", relPoint = "TOP", x = 0, y = -120 }
W.POINTS = { TOP = true, BOTTOM = true, LEFT = true, RIGHT = true, CENTER = true,
    TOPLEFT = true, TOPRIGHT = true, BOTTOMLEFT = true, BOTTOMRIGHT = true }
W.EMPTY = {}
W.SHARE_PREFIX = "GQHWAY"
W.SHARE_GAP = 5
W.ADOPT_GAP = 2
W.ADOPT_KEEP = 40
W.SHARE_TITLE_MAX = 60
W.SHARE_MAX_BYTES = 255
W.SHARE_TITLE_BYTES = 200
W.SHARE_CHANNELS = { PARTY = true, RAID = true, INSTANCE_CHAT = true }
W.LINK_FORMAT = "|cffffff00|Hworldmap:%d:%d:%d|h[%s]|h|r"
W.ADDON_FORMAT = "1;%d;%.4f;%.4f;%s"
W.FLOAT_ALPHA = 0.9
W.SOUND_SET = { "UI_MAP_WAYPOINT_SUPER_TRACK_ON", "UI_MAP_WAYPOINT_CLICK", "IG_MAINMENU_OPTION_CHECKBOX_ON" }
W.SOUND_CLEAR = { "UI_MAP_WAYPOINT_REMOVE", "IG_MAINMENU_OPTION_CHECKBOX_OFF" }
W.OWN_WINDOW = 0.5
W.OWN_EPS = 0.0005
W.CLICK_EPS = 0.01
W.PIN_TEMPLATE = "WaypointLocationPinTemplate"
W.PING_NAME = "BetterMapsPingMarker"
W.PING_SIZE = 100
W.PING_LEVEL = 10
W.PING_STEP = 0.2
W.PING_ICON_SIZE = 48
W.PING_GLOW_SIZE = 64
W.PING_BACK_SIZE = 64
W.PING_STEM_WIDTH = 12
W.PING_STEM_HEIGHT = 36
W.PING_STEM_OVERLAP = 8
W.PING_TEXT_GAP = 6
W.PING_PULSE_SCALE = 2.2
W.PING_PULSE_TIME = 0.6
W.PING_PULSES = 3
W.PING_ICONS = { "Ping_Marker_Icon_NonThreat", "Ping_Marker_Icon_Assist", "Ping_Wheel_Icon_Assist",
    "Waypoint-MapPin-Tracked" }
W.PING_ICON_FILE = "Interface\\COMMON\\Indicator-Green"
W.PING_BACKS = { "Ping_GroundMarker_BG_NonThreat", "Ping_GroundMarker_BG_Assist" }
W.PING_STEMS = { "Ping_GroundMarker_Pin_NonThreat", "Ping_GroundMarker_Pin_Assist" }
W.PING_RINGS = { "Ping_GroundMarker_Stroke_NonThreat", "Ping_GroundMarker_Stroke_Assist" }
W.PING_GLOWS = { "Ping_SpotGlw_NonThreat_Out", "Ping_SpotGlw_Assist_Out", "Ping_SpotGlw_NonThreat_In" }
W.PING_HIDE_KEYS = { "Icon", "DistanceText", "IconBorder" }
W.PING_GOLD = { 1, 0.82, 0 }

W.frame = nil
W.driver = nil
W.dot = nil
W.pin = nil
W.hooked = false
W.registered = false
W.since = 0
W.pause = 0
W.awake = false
W.wakes = 0
W.sleeps = 0
W.arrivedFor = 0
W.nativeSet = false
W.lastError = nil
W.arrowSource = nil
W.dotSource = nil
W.last = { state = "none" }
W.dotState = nil
W.instanceCache = {}
W.lastShare = nil
W.lastAdopt = nil
W.adoptTimes = {}
W.adoptCount = 0
W.prefixTried = false
W.prefixOK = false
W.floatMode = nil
W.floatForced = false
W.lastSound = nil
W.ready = false
W.settingNative = false
W.ownSet = nil
W.lastTake = nil
W.lastRefused = nil
W.foreignNoted = false
W.nativeWas = nil
W.foreignCache = nil
W.FOREIGN_CACHE = 0.5
W.FOREIGN_NAOWH = "Naowh Forever"
W.NAOWH_GLOBAL = "NaowhForever"
W.NAOWH_QOL = "NaowhForever_QoL"
W.OWNERS = { bettermaps = true, naowh = true }
W.CHOICE_NAME = "BetterMapsWaypointChoice"
W.CHOICE_DELAY = 10
W.CHOICE_WIDTH = 460
W.CHOICE_HEIGHT = 190
W.CHOICE_BUTTON = 130
W.choiceFrame = nil
W.choiceScheduled = false
W.choicePending = false
W.choiceShown = 0
W.CHOICE_BACKDROP = {
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 32,
    insets = { left = 11, right = 12, top = 12, bottom = 11 },
}
W.pinHook = nil
W.mixinClick = nil
W.pinHookCount = 0
W.pinHooked = setmetatable({}, { __mode = "k" })
W.lastPinLink = nil
W.ping = nil
W.pingSince = 0
W.pingHidden = false
W.pingVisible = false
W.pingSources = {}
W.pingName = nil
W.lastPulse = nil
W.pingPending = false
W.MIDDLE = "MiddleButton"
W.middleAt = nil
W.lastMiddle = nil
W.MIDDLE_CLICK_TIME = 0.6
W.MIDDLE_MOVE_MAX = 6
W.MIDDLE_PIN_FIELDS = { "questID", "pinTemplate", "normalizedX", "owningMap" }
W.PIN_NAME_KEYS = { "name", "title" }
W.PIN_INFO_KEYS = { "poiInfo", "vignetteInfo", "areaPoiInfo", "questInfo", "info" }
W.middleDown = nil
W.middleEvent = nil
W.SURFACE_DEPTH = 6
W.AREA_SHARE = 0.4
W.NATIVE_PARENTS = 4
W.CLICK_TYPES = { Button = true, CheckButton = true, EditBox = true, Slider = true }
W.NOTE_ONCE = { gamepad = true, option = true, naowh = true }
W.NOTE_EACH = { map = true, fail = true }
W.ctrlDown = nil
W.lastClick = nil
W.lastNative = nil
W.nativeReason = nil
W.nativeMap = nil
W.notedReasons = {}
W.MARK_STEP = 0.05
W.MARK_EDGE = 8
W.MARK_FADE = 0.15
W.HINT_GAP = 2
W.markSince = 0
W.markFrame = nil
W.markDown = nil
W.markEvent = nil
W.hintWant = false
W.hintAlpha = 0
W.ETA_STEP = 0.5
W.ETA_SAMPLES = 6
W.ETA_MIN_SAMPLES = 2
W.ETA_MIN_SPEED = 0.5
W.ETA_MAX_SPEED = 150
W.etaI = nil
W.etaX = nil
W.etaY = nil
W.etaLast = nil
W.etaSince = 0
W.etaRates = { 0, 0, 0, 0, 0, 0 }
W.etaCount = 0
W.etaIndex = 0
W.etaText = nil
W.arrowNoted = false
W.ZONE_ROOTS = { 946, 947 }
W.ZONE_TYPE = 3
W.CONTINENT_TYPE = 2
W.ZONE_DEPTH = 6
W.zoneKeys = nil
W.zoneMaps = nil
W.zoneTypes = nil
W.zoneCount = 0
W.FOLD = {
    ["\195\160"] = "a", ["\195\161"] = "a", ["\195\162"] = "a", ["\195\163"] = "a", ["\195\164"] = "a",
    ["\195\165"] = "a", ["\195\128"] = "a", ["\195\129"] = "a", ["\195\130"] = "a", ["\195\131"] = "a",
    ["\195\132"] = "a", ["\195\133"] = "a", ["\195\167"] = "c", ["\195\135"] = "c", ["\195\168"] = "e",
    ["\195\169"] = "e", ["\195\170"] = "e", ["\195\171"] = "e", ["\195\136"] = "e", ["\195\137"] = "e",
    ["\195\138"] = "e", ["\195\139"] = "e", ["\195\172"] = "i", ["\195\173"] = "i", ["\195\174"] = "i",
    ["\195\175"] = "i", ["\195\140"] = "i", ["\195\141"] = "i", ["\195\142"] = "i", ["\195\143"] = "i",
    ["\195\177"] = "n", ["\195\145"] = "n", ["\195\178"] = "o", ["\195\179"] = "o", ["\195\180"] = "o",
    ["\195\181"] = "o", ["\195\182"] = "o", ["\195\146"] = "o", ["\195\147"] = "o", ["\195\148"] = "o",
    ["\195\149"] = "o", ["\195\150"] = "o", ["\195\185"] = "u", ["\195\186"] = "u", ["\195\187"] = "u",
    ["\195\188"] = "u", ["\195\153"] = "u", ["\195\154"] = "u", ["\195\155"] = "u", ["\195\156"] = "u",
    ["\195\159"] = "ss",
}

W.atan2 = math.atan2 or function(y, x)
    return math.atan(y, x)
end

function W.isSecret(value)
    if type(ns.isSecret) == "function" then
        return ns.isSecret(value)
    end
    if issecretvalue and issecretvalue(value) then
        return true
    end
    return false
end

function W.isSecretTable(value)
    if type(ns.isSecretTable) == "function" then
        return ns.isSecretTable(value)
    end
    if issecrettable and issecrettable(value) then
        return true
    end
    return false
end

function W.numberOrNil(value)
    if W.isSecret(value) or type(value) ~= "number" then
        return nil
    end
    if value ~= value or value == math.huge or value == -math.huge then
        return nil
    end
    return value
end

function W.stringOrNil(value)
    if W.isSecret(value) or type(value) ~= "string" or value == "" then
        return nil
    end
    return value
end

function W.pcallValue(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, value = pcall(fn, ...)
    if ok then
        return value
    end
    return nil
end

function W.call(object, method, ...)
    if type(object) ~= "table" or type(object[method]) ~= "function" then
        return nil
    end
    return W.pcallValue(object[method], object, ...)
end

function W.try(object, method, ...)
    if type(object) ~= "table" or type(object[method]) ~= "function" then
        return false
    end
    return pcall(object[method], object, ...)
end

function W.say(text)
    if type(ns.say) == "function" then
        ns.say(text)
    elseif type(print) == "function" then
        print(text)
    end
end

function W.remember(err)
    if W.isSecret(err) then
        W.lastError = "?"
        return
    end
    local ok, text = pcall(tostring, err)
    W.lastError = ok and text or "?"
    if type(ns.errorLog) == "table" then
        ns.errorLog.module("Waypoints", W.lastError)
    end
end

function W.db()
    if type(ns.getDB) == "function" then
        local db = W.pcallValue(ns.getDB)
        if type(db) == "table" then
            return db
        end
    end
    return W.EMPTY
end

function W.frameShown(frame)
    if type(frame) ~= "table" or type(frame.IsShown) ~= "function" then
        return false
    end
    local shown = W.pcallValue(frame.IsShown, frame)
    return not W.isSecret(shown) and shown == true
end

function W.vectorXY(vector)
    if type(vector) ~= "table" or W.isSecretTable(vector) then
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
    x, y = W.numberOrNil(x), W.numberOrNil(y)
    if not x or not y then
        return nil
    end
    return x, y
end

function W.vector(x, y)
    if type(CreateVector2D) ~= "function" then
        return nil
    end
    return W.pcallValue(CreateVector2D, x, y)
end

function W.worldPos(mapID, x, y)
    if not mapID or type(C_Map) ~= "table" or type(C_Map.GetWorldPosFromMapPos) ~= "function" then
        return nil
    end
    local vector = W.vector(x, y)
    if not vector then
        return nil
    end
    local ok, instanceID, world = pcall(C_Map.GetWorldPosFromMapPos, mapID, vector)
    if not ok then
        return nil
    end
    instanceID = W.numberOrNil(instanceID)
    local wx, wy = W.vectorXY(world)
    if not instanceID or not wx then
        return nil
    end
    return instanceID, wx, wy
end

function W.mapPos(instanceID, x, y, mapID)
    if type(C_Map) ~= "table" or type(C_Map.GetMapPosFromWorldPos) ~= "function" then
        return nil
    end
    local vector = W.vector(x, y)
    if not vector then
        return nil
    end
    local ok, uiMapID, position = pcall(C_Map.GetMapPosFromWorldPos, instanceID, vector, mapID)
    if not ok then
        return nil
    end
    local mx, my = W.vectorXY(position)
    if not mx then
        return nil
    end
    return W.numberOrNil(uiMapID) or mapID, mx, my
end

function W.mapInstance(mapID)
    if not mapID then
        return nil
    end
    local cached = W.instanceCache[mapID]
    if cached == nil then
        cached = W.worldPos(mapID, 0.5, 0.5) or false
        W.instanceCache[mapID] = cached
    end
    return cached or nil
end

function W.mapInfoName(info)
    if type(info) ~= "table" or W.isSecretTable(info) then
        return nil
    end
    return W.stringOrNil(info.name)
end

function W.zoneName(mapID, x, y)
    if not mapID or type(C_Map) ~= "table" then
        return nil
    end
    local name
    if x and y and type(C_Map.GetMapInfoAtPosition) == "function" then
        name = W.mapInfoName(W.pcallValue(C_Map.GetMapInfoAtPosition, mapID, x, y))
    end
    if not name and type(C_Map.GetMapInfo) == "function" then
        name = W.mapInfoName(W.pcallValue(C_Map.GetMapInfo, mapID))
    end
    return name
end

function W.normalize(point)
    if type(point) ~= "table" or W.isSecretTable(point) then
        return nil
    end
    local i = W.numberOrNil(point.i)
    local x = W.numberOrNil(point.x)
    local y = W.numberOrNil(point.y)
    if not i or not x or not y then
        return nil
    end
    return { i = i, x = x, y = y, title = W.stringOrNil(point.title), mapID = W.numberOrNil(point.mapID),
        native = point.native == true or nil, from = W.stringOrNil(point.from),
        fromClass = W.stringOrNil(point.fromClass) }
end

function W.get()
    local db = W.db()
    local stored = db.waypoint
    if stored == nil then
        return nil
    end
    local point = W.normalize(stored)
    if not point and db ~= W.EMPTY then
        db.waypoint = nil
    end
    return point
end

function W.titleOf(point)
    if point and point.title then
        return point.title
    end
    return L.WAY_DEFAULT_TITLE
end

function W.nativeAvailable()
    return type(C_Map) == "table" and type(C_Map.SetUserWaypoint) == "function"
        and type(C_Map.CanSetUserWaypointOnMap) == "function"
        and type(UiMapPoint) == "table" and type(UiMapPoint.CreateFromCoordinates) == "function"
end

function W.gameWaypoint()
    if type(C_Map) ~= "table" or type(C_Map.GetUserWaypoint) ~= "function" then
        return nil
    end
    local point = W.pcallValue(C_Map.GetUserWaypoint)
    if type(point) ~= "table" or W.isSecretTable(point) then
        return nil
    end
    local mapID = W.numberOrNil(point.uiMapID)
    local mx, my = W.vectorXY(point.position)
    if not mapID or not mx then
        return nil
    end
    local instanceID, wx, wy = W.worldPos(mapID, mx, my)
    if not instanceID then
        return nil
    end
    return { i = instanceID, x = wx, y = wy, mapID = mapID, mx = mx, my = my }
end

function W.near(a, b)
    if type(a) ~= "table" or type(b) ~= "table" or a.i ~= b.i then
        return false
    end
    local dx, dy = a.x - b.x, a.y - b.y
    return dx * dx + dy * dy < W.NEAR * W.NEAR
end

function W.canSetOn(mapID)
    if not mapID or not W.nativeAvailable() then
        return false
    end
    local allowed = W.pcallValue(C_Map.CanSetUserWaypointOnMap, mapID)
    return not W.isSecret(allowed) and allowed == true
end

function W.superTracked()
    if type(C_SuperTrack) ~= "table" or type(C_SuperTrack.IsSuperTrackingUserWaypoint) ~= "function" then
        return nil
    end
    local value = W.pcallValue(C_SuperTrack.IsSuperTrackingUserWaypoint)
    if W.isSecret(value) then
        return nil
    end
    return value == true
end

function W.nativeBlocked()
    if type(ns.gamepadSafe) ~= "function" then
        return false
    end
    local ok, value = pcall(ns.gamepadSafe)
    return ok and value == true
end

function W.nativeWanted()
    return W.db().waypointNative ~= false
end

function W.fieldOf(owner, key)
    if type(owner) ~= "table" or W.isSecretTable(owner) then
        return nil
    end
    local ok, value = pcall(function()
        return owner[key]
    end)
    if not ok or W.isSecret(value) then
        return nil
    end
    return value
end

function W.naowh()
    local owner = rawget(_G, W.NAOWH_GLOBAL)
    if type(owner) ~= "table" or W.isSecretTable(owner) then
        return nil
    end
    return owner
end

function W.askNaowh(owner, key)
    local fn = W.fieldOf(owner, key)
    if type(fn) ~= "function" then
        return false
    end
    local ok, value = pcall(fn)
    if not ok or W.isSecret(value) then
        return false
    end
    return value ~= nil and value ~= false
end

function W.addonLoaded(name)
    if type(C_AddOns) == "table" and type(C_AddOns.IsAddOnLoaded) == "function" then
        return W.bool(C_AddOns.IsAddOnLoaded, name)
    end
    if type(IsAddOnLoaded) == "function" then
        return W.bool(IsAddOnLoaded, name)
    end
    return false
end

function W.naowhPinOn()
    local owner = W.naowh()
    return owner ~= nil and W.askNaowh(owner, "WaypointPinOn")
end

function W.naowhWaypoints()
    local owner = W.naowh()
    if not owner then
        return false
    end
    if W.askNaowh(owner, "WaypointPinOn") then
        return true
    end
    if type(W.fieldOf(owner, "JourneyStep")) == "function" or type(W.fieldOf(owner, "WaypointRoute")) == "function" then
        return true
    end
    return W.addonLoaded(W.NAOWH_QOL)
end

function W.owner()
    local value = W.db().waypointOwner
    if type(value) == "string" and W.OWNERS[value] then
        return value
    end
    return nil
end

function W.foreignOwner()
    local owner = W.naowh()
    if not owner then
        return nil
    end
    local placed = W.fieldOf(owner, "placedWaypoint")
    if placed ~= nil and placed ~= false then
        return W.FOREIGN_NAOWH
    end
    if W.askNaowh(owner, "JourneyStep") or W.askNaowh(owner, "WaypointRoute") then
        return W.FOREIGN_NAOWH
    end
    if W.owner() == "naowh" then
        return W.FOREIGN_NAOWH
    end
    return nil
end

function W.foreignOwnerCached()
    local now = W.now()
    local cache = W.foreignCache
    if cache and now >= cache.at and now - cache.at < W.FOREIGN_CACHE then
        return cache.owner
    end
    local owner = W.foreignOwner()
    W.foreignCache = { at = now, owner = owner }
    return owner
end

function W.gameAllowed()
    if not W.nativeWanted() then
        return false
    end
    return W.foreignOwnerCached() == nil or W.ownGame()
end

function W.refuse(kind, owner)
    W.lastRefused = { owner = owner, kind = kind, stamp = W.stamp() }
end

function W.ownCall(fn, ...)
    local outer = W.settingNative
    W.settingNative = true
    local ok, result = pcall(fn, ...)
    W.settingNative = outer
    return ok, result
end

function W.superTrack()
    if W.nativeBlocked() or not W.nativeWanted() then
        return
    end
    if type(C_SuperTrack) == "table" and type(C_SuperTrack.SetSuperTrackedUserWaypoint) == "function" then
        W.ownCall(C_SuperTrack.SetSuperTrackedUserWaypoint, true)
    end
end

function W.hasGameWaypoint()
    if type(C_Map) == "table" and type(C_Map.HasUserWaypoint) == "function" then
        return W.bool(C_Map.HasUserWaypoint)
    end
    return W.gameWaypoint() ~= nil
end

function W.floatEnabled()
    return W.db().waypointFloat == true
end

function W.navigation(name)
    if type(C_Navigation) ~= "table" or type(C_Navigation[name]) ~= "function" then
        return nil
    end
    return C_Navigation[name]
end

function W.navDistance()
    return W.numberOrNil(W.pcallValue(W.navigation("GetDistance")))
end

function W.floatWanted()
    if not W.floatEnabled() or W.superTracked() ~= true then
        return false
    end
    if W.navigation("GetDistance") then
        local distance = W.navDistance()
        return distance ~= nil and distance > 0
    end
    return W.hasGameWaypoint()
end

function W.afterUpdateAlpha(frame)
    W.floatForced = false
    if W.nativeBlocked() then
        return
    end
    if W.pingHidden then
        W.pingHideBlizzard()
    end
    if type(frame) ~= "table" or not W.floatWanted() or not W.frameShown(frame) then
        return
    end
    local alpha = W.numberOrNil(W.call(frame, "GetAlpha"))
    if alpha and alpha < W.FLOAT_ALPHA and W.try(frame, "SetAlpha", W.FLOAT_ALPHA) then
        W.floatForced = true
    end
end

function W.floatFix()
    if W.floatMode or not W.ready or not W.floatEnabled() then
        return W.floatMode
    end
    local frame = SuperTrackedFrame
    if type(frame) ~= "table" then
        return nil
    end
    W.floatMode = "poll"
    return W.floatMode
end

function W.floatFixSafe()
    local ok, err = pcall(W.floatFix)
    if not ok then
        W.remember(err)
    end
end

function W.ownGame()
    local point, game = W.get(), W.gameWaypoint()
    return point ~= nil and point.native == true and game ~= nil and W.near(point, game)
end

function W.retrack()
    if W.nativeBlocked() or not W.nativeWanted() or not W.floatEnabled() or W.superTracked() ~= false
        or not W.ownGame() then
        return false
    end
    W.superTrack()
    return true
end

function W.markNative(value)
    local db = W.db()
    local stored = db.waypoint
    if type(stored) == "table" and not W.isSecretTable(stored) then
        stored.native = value and true or nil
    end
end

function W.ownClear()
    if W.nativeBlocked() then
        return
    end
    W.ownSet = { clock = W.now(), cleared = true }
    W.ownCall(C_Map.ClearUserWaypoint)
end

function W.dropGameWaypoint()
    if W.gameWaypoint() and type(C_Map) == "table" and type(C_Map.ClearUserWaypoint) == "function" then
        W.ownClear()
    end
end

function W.dropUnowned()
    if W.foreignOwner() == nil then
        W.dropGameWaypoint()
    end
end

function W.ownEvent(game)
    if W.settingNative then
        return true
    end
    local own = W.ownSet
    if type(own) ~= "table" or W.now() - own.clock > W.OWN_WINDOW then
        return false
    end
    if own.cleared then
        return game == nil
    end
    return game ~= nil and game.mapID == own.mapID and math.abs(game.mx - own.mx) < W.OWN_EPS
        and math.abs(game.my - own.my) < W.OWN_EPS
end

function W.nativeRefusal()
    if W.nativeBlocked() then
        return "gamepad"
    end
    if not W.nativeWanted() then
        return W.owner() == "naowh" and "naowh" or "option"
    end
    if not W.nativeAvailable() then
        return "api"
    end
    return nil
end

function W.addCandidate(list, seen, mapID)
    mapID = W.numberOrNil(mapID)
    if mapID and mapID > 0 and not seen[mapID] then
        seen[mapID] = true
        list[#list + 1] = mapID
    end
end

function W.parentMap(mapID)
    if type(C_Map) ~= "table" or type(C_Map.GetMapInfo) ~= "function" then
        return nil
    end
    local info = W.pcallValue(C_Map.GetMapInfo, mapID)
    if type(info) ~= "table" or W.isSecretTable(info) then
        return nil
    end
    return W.numberOrNil(info.parentMapID)
end

function W.addParents(list, seen, mapID)
    for _ = 1, W.NATIVE_PARENTS do
        mapID = mapID and W.parentMap(mapID)
        if not mapID or mapID <= 0 then
            return
        end
        W.addCandidate(list, seen, mapID)
    end
end

function W.nativeCandidates(point)
    local list, seen = {}, {}
    local mapID = point.mapID
    W.addCandidate(list, seen, mapID)
    if mapID and type(C_Map) == "table" and type(C_Map.GetMapInfoAtPosition) == "function" then
        local _, mx, my = W.mapPos(point.i, point.x, point.y, mapID)
        if mx and mx >= 0 and mx <= 1 and my >= 0 and my <= 1 then
            local info = W.pcallValue(C_Map.GetMapInfoAtPosition, mapID, mx, my)
            if type(info) == "table" and not W.isSecretTable(info) then
                W.addCandidate(list, seen, info.mapID)
            end
        end
    end
    local best = W.mapPos(point.i, point.x, point.y, nil)
    W.addCandidate(list, seen, best)
    W.addParents(list, seen, mapID)
    W.addParents(list, seen, best)
    return list
end

function W.nativeSpot(point)
    local list = W.nativeCandidates(point)
    for index = 1, #list do
        local mapID, mx, my = W.mapPos(point.i, point.x, point.y, list[index])
        if mapID and mx and mx >= 0 and mx <= 1 and my >= 0 and my <= 1 and W.canSetOn(mapID) then
            return mapID, mx, my
        end
    end
    return nil
end

function W.setNative(point)
    W.nativeSet = false
    W.nativeMap = nil
    W.markNative(false)
    local refusal = W.nativeRefusal()
    W.nativeReason = refusal
    if refusal then
        return false
    end
    local mapID, mx, my = W.nativeSpot(point)
    if not mapID then
        W.nativeReason = "map"
        W.dropUnowned()
        return false
    end
    local mapPoint = W.pcallValue(UiMapPoint.CreateFromCoordinates, mapID, mx, my)
    if type(mapPoint) ~= "table" then
        W.nativeReason = "fail"
        W.dropUnowned()
        return false
    end
    W.ownSet = { clock = W.now(), mapID = mapID, mx = mx, my = my }
    if W.ownCall(C_Map.SetUserWaypoint, mapPoint) then
        W.nativeSet = true
        W.nativeMap = mapID
        W.markNative(true)
        W.superTrack()
        return true
    end
    W.nativeReason = "fail"
    return false
end

function W.nativeNote()
    local last = W.lastNative
    if type(last) ~= "table" or last.ok or not last.reason then
        return false
    end
    local reason = last.reason
    if W.NOTE_ONCE[reason] then
        if W.notedReasons[reason] then
            return false
        end
        W.notedReasons[reason] = true
    elseif not W.NOTE_EACH[reason] then
        return false
    end
    local text = L["WAY_NATIVE_NOTE_" .. string.upper(reason)]
    if not text then
        return false
    end
    W.say(text)
    return true
end

function W.clearNative()
    W.nativeSet = false
    if type(C_Map) == "table" and type(C_Map.ClearUserWaypoint) == "function" then
        W.ownClear()
    end
    W.nativeSet = false
end

function W.adopt(game)
    local db = W.db()
    if db == W.EMPTY then
        return
    end
    db.waypoint = { i = game.i, x = game.x, y = game.y, mapID = game.mapID,
        title = W.zoneName(game.mapID, game.mx, game.my) }
    W.arrivedFor = 0
    W.lastTake = { kind = "set", stamp = W.stamp(), title = W.titleOf(db.waypoint) }
end

function W.keepForeign(game, point)
    local mine = game ~= nil and point ~= nil and point.native == true and W.near(point, game)
    W.nativeSet = mine
    if not mine then
        W.markNative(false)
    end
    return mine
end

function W.takeOver(game, explicit)
    W.ownSet = nil
    local point = W.get()
    local owner = not explicit and W.foreignOwner() or nil
    if owner then
        W.keepForeign(game, point)
        W.refuse(game and "set" or "clear", owner)
        W.refresh()
        return false
    end
    if game then
        W.nativeSet = true
        if point and W.near(point, game) then
            W.refresh()
            return false
        end
        W.adopt(game)
        W.pingPulseSafe()
        W.refresh()
        pcall(W.playSound, "set")
        local adopted = W.get()
        if adopted and W.db().waypointShare then
            W.shareSafe(adopted, false)
        end
        return true
    end
    local had = W.nativeSet
    W.nativeSet = false
    local db = W.db()
    if point and had and db ~= W.EMPTY then
        db.waypoint = nil
        W.arrivedFor = 0
        W.lastTake = { kind = "clear", stamp = W.stamp() }
    end
    W.refresh()
    return false
end

function W.onWaypointUpdated()
    local game = W.gameWaypoint()
    if W.ownEvent(game) then
        W.refresh()
        return
    end
    W.takeOver(game)
end

function W.syncNative(restore)
    local game, point = W.gameWaypoint(), W.get()
    local owner = W.foreignOwner()
    if owner then
        if not W.keepForeign(game, point) and game then
            W.refuse("login", owner)
        end
        W.refresh()
        return
    end
    if game then
        W.nativeSet = true
        if not point or not W.near(point, game) then
            W.adopt(game)
        end
    elseif point and restore then
        W.setNative(point)
    elseif W.nativeSet then
        W.nativeSet = false
        local db = W.db()
        if point and db ~= W.EMPTY then
            db.waypoint = nil
            W.arrivedFor = 0
        end
    end
    W.refresh()
end

function W.soundEnabled()
    return W.db().waypointSound == true
end

function W.soundKey(list)
    if type(SOUNDKIT) ~= "table" or W.isSecretTable(SOUNDKIT) then
        return nil
    end
    for index = 1, #list do
        local key = list[index]
        local id = SOUNDKIT[key]
        if id ~= nil and not W.isSecret(id) then
            return key, id
        end
    end
    return nil
end

function W.playSound(kind)
    if not W.soundEnabled() or type(PlaySound) ~= "function" then
        return false
    end
    local key, id = W.soundKey(kind == "clear" and W.SOUND_CLEAR or W.SOUND_SET)
    if not key then
        return false
    end
    if not pcall(PlaySound, id) then
        return false
    end
    W.lastSound = key
    return true
end

function W.set(point, quiet, foreign)
    local clean = W.normalize(point)
    if not clean then
        return false
    end
    local db = W.db()
    if db == W.EMPTY then
        return false
    end
    clean.native = nil
    db.waypoint = clean
    W.arrivedFor = 0
    W.etaReset(clean)
    local owner = W.foreignOwner()
    if owner and foreign then
        W.nativeSet = false
    else
        local before = owner and W.gameWaypoint() or nil
        if W.setNative(clean) and before and not W.foreignNoted then
            W.foreignNoted = true
            W.say(string.format(L.WAY_FOREIGN_REPLACED, owner))
        end
        if not foreign then
            W.lastNative = { ok = W.nativeSet, reason = not W.nativeSet and W.nativeReason or nil,
                map = W.nativeMap, stamp = W.stamp() }
        end
    end
    W.foreignCache = nil
    W.pingPulseSafe()
    W.refresh()
    if not quiet then
        W.say(string.format(L.WAY_SET, W.titleOf(clean)))
        if not foreign then
            W.nativeNote()
        end
    end
    pcall(W.playSound, "set")
    if not foreign and db.waypointShare then
        W.shareSafe(clean, false)
    end
    return true
end

function W.clearWanted(point, reason)
    local own = point ~= nil and point.native == true
    if not W.nativeWanted() then
        return own and W.ownGame()
    end
    if reason == nil or reason == "user" then
        return point ~= nil or W.nativeSet or W.gameWaypoint() ~= nil
    end
    if own then
        return true
    end
    return W.nativeSet and W.foreignOwner() == nil
end

function W.clear(reason)
    local db = W.db()
    local point = W.get()
    local had = point ~= nil
    local wipe = W.clearWanted(point, reason)
    if db ~= W.EMPTY then
        db.waypoint = nil
    end
    W.arrivedFor = 0
    if wipe then
        W.clearNative()
    else
        W.nativeSet = false
    end
    W.refresh()
    if had and reason ~= "quiet" then
        pcall(W.playSound, "clear")
    end
    if reason == "arrived" then
        W.say(L.WAY_ARRIVED_CLEARED)
    elseif reason ~= "quiet" then
        W.say(had and L.WAY_CLEARED or L.WAY_NONE)
    end
    return had
end

function W.playerWorld()
    if type(C_Map) ~= "table" or type(C_Map.GetBestMapForUnit) ~= "function"
        or type(C_Map.GetPlayerMapPosition) ~= "function" then
        return nil
    end
    local mapID = W.numberOrNil(W.pcallValue(C_Map.GetBestMapForUnit, "player"))
    if not mapID then
        return nil
    end
    local px, py = W.vectorXY(W.pcallValue(C_Map.GetPlayerMapPosition, mapID, "player"))
    if not px then
        return nil
    end
    local instanceID, wx, wy = W.worldPos(mapID, px, py)
    if not instanceID then
        return nil
    end
    return instanceID, wx, wy, mapID, px, py
end

function W.facing()
    return W.numberOrNil(W.pcallValue(GetPlayerFacing))
end

function W.angle(value)
    local angle = value % W.TWO_PI
    if angle < 0 then
        angle = angle + W.TWO_PI
    end
    return angle
end

function W.compute(point, instanceID, px, py, facing)
    if not instanceID or not px or not py then
        return { state = "nopos" }
    end
    if instanceID ~= point.i then
        return { state = "other" }
    end
    local dNorth, dWest = point.x - px, point.y - py
    local distance = math.sqrt(dNorth * dNorth + dWest * dWest)
    local view = { dNorth = dNorth, dWest = dWest, distance = distance, facing = facing,
        bearing = W.angle(W.atan2(dWest, dNorth)) }
    if distance <= W.ARRIVE then
        view.state = "arrived"
        return view
    end
    if not facing then
        view.state = "nofacing"
        return view
    end
    view.rotation = W.angle(view.bearing - facing)
    view.state = "arrow"
    return view
end

function W.glyphFor(rotation)
    local index = math.floor((W.angle(rotation or 0) + math.pi / 8) / (math.pi / 4)) % 8
    return W.GLYPHS[index + 1]
end

function W.scale()
    local value = W.numberOrNil(W.db().arrowScale)
    if not value or value < W.SCALE_MIN or value > W.SCALE_MAX then
        return W.SCALE_DEFAULT
    end
    return value
end

function W.atlasExists(name)
    if type(C_Texture) ~= "table" or type(C_Texture.GetAtlasInfo) ~= "function" then
        return false
    end
    local info = W.pcallValue(C_Texture.GetAtlasInfo, name)
    return type(info) == "table"
end

function W.fileExists(path)
    if type(GetFileIDFromPath) ~= "function" then
        return true
    end
    local fileID = W.numberOrNil(W.pcallValue(GetFileIDFromPath, path))
    return fileID ~= nil and fileID ~= 0
end

function W.loadFile(texture, path)
    local ok, result = pcall(texture.SetTexture, texture, path)
    if not ok or W.isSecret(result) or result == false then
        return false
    end
    local current = W.pcallValue(texture.GetTexture, texture)
    if W.isSecret(current) or current == nil or current == "" or current == 0 then
        return false
    end
    return true
end

function W.applyDot(texture)
    for index = 1, #W.DOT_SOURCES do
        local source = W.DOT_SOURCES[index]
        if source.file and W.fileExists(source.file) and W.loadFile(texture, source.file) then
            return "file:" .. source.file
        end
        if source.atlas and W.atlasExists(source.atlas) and W.try(texture, "SetAtlas", source.atlas) then
            W.try(texture, "SetVertexColor", W.COLOR[1], W.COLOR[2], W.COLOR[3])
            return "atlas:" .. source.atlas
        end
    end
    W.try(texture, "SetColorTexture", W.COLOR[1], W.COLOR[2], W.COLOR[3], 1)
    return "color"
end

function W.applyArrow(frame)
    local texture = frame.arrow
    if W.loadFile(texture, W.ARROW_FILE) then
        W.arrowSource = { kind = "file", value = W.ARROW_FILE, rotate = true }
        return
    end
    for index = 1, #W.ARROW_ATLASES do
        local spec = W.ARROW_ATLASES[index]
        if W.atlasExists(spec.atlas) and W.try(texture, "SetAtlas", spec.atlas) then
            W.arrowSource = { kind = "atlas", value = spec.atlas, rotate = spec.rotate }
            return
        end
    end
    W.arrowSource = { kind = "text", value = W.GLYPHS[1] }
end

function W.sourceText(source)
    if type(source) ~= "table" then
        return L.WAY_SOURCE_NONE
    end
    if source.kind == "file" then
        return string.format(L.WAY_SOURCE_FILE, source.value)
    elseif source.kind == "atlas" then
        return string.format(L.WAY_SOURCE_ATLAS, source.value)
    end
    return L.WAY_SOURCE_TEXT
end

function W.fontString(parent, layer, fonts)
    local text = parent:CreateFontString(nil, layer)
    for index = 1, #fonts do
        if W.try(text, "SetFontObject", fonts[index]) then
            break
        end
    end
    W.try(text, "SetJustifyH", "CENTER")
    return text
end

function W.restorePosition(frame)
    local pos = W.db().arrowPos
    local point, relPoint, x, y
    if type(pos) == "table" and not W.isSecretTable(pos) then
        point, relPoint = pos.point, pos.relPoint
        x, y = W.numberOrNil(pos.x), W.numberOrNil(pos.y)
    end
    if type(point) ~= "string" or not W.POINTS[point] or type(relPoint) ~= "string"
        or not W.POINTS[relPoint] or not x or not y then
        point, relPoint, x, y = W.DEFAULT_POS.point, W.DEFAULT_POS.relPoint, W.DEFAULT_POS.x, W.DEFAULT_POS.y
    end
    frame:ClearAllPoints()
    frame:SetPoint(point, UIParent, relPoint, x, y)
end

function W.savePosition(frame)
    local ok, point, _, relPoint, x, y = pcall(frame.GetPoint, frame)
    if not ok or W.isSecret(point) or type(point) ~= "string" or not W.POINTS[point] then
        return
    end
    if W.isSecret(relPoint) or type(relPoint) ~= "string" or not W.POINTS[relPoint] then
        relPoint = point
    end
    x, y = W.numberOrNil(x), W.numberOrNil(y)
    if not x or not y then
        return
    end
    local db = W.db()
    if db ~= W.EMPTY then
        db.arrowPos = { point = point, relPoint = relPoint, x = x, y = y }
    end
end

function W.distanceText(distance)
    return string.format(L.ARROW_DISTANCE, math.floor(distance + 0.5))
end

function W.arrowEnter(frame)
    local tip = ns.tip()
    if type(tip) ~= "table" then
        return
    end
    tip:SetOwner(frame, "ANCHOR_BOTTOM")
    local point = W.get()
    if point then
        tip:AddLine(W.titleOf(point), W.COLOR[1], W.COLOR[2], W.COLOR[3])
        tip:AddLine(L.ARROW_TIP_CLEAR, 0.8, 0.8, 0.8)
    else
        tip:AddLine(L.ARROW_IDLE_TITLE, W.IDLE_COLOR[1], W.IDLE_COLOR[2], W.IDLE_COLOR[3])
        tip:AddLine(L.ARROW_IDLE_HINT, 0.8, 0.8, 0.8)
    end
    tip:AddLine(L.ARROW_TIP_DRAG, 0.8, 0.8, 0.8)
    tip:Show()
end

function W.hideTooltip()
    local tip = ns.tip()
    if type(tip) == "table" then
        pcall(tip.Hide, tip)
    end
end

function W.safe(fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            W.remember(err)
        end
    end
end

function W.ensureFrame()
    if W.frame then
        return W.frame
    end
    if type(CreateFrame) ~= "function" or type(UIParent) ~= "table" then
        return nil
    end
    local frame = CreateFrame("Frame", "BetterMapsArrow", UIParent)
    frame:SetSize(W.FRAME_WIDTH, W.FRAME_HEIGHT)
    W.try(frame, "SetFrameStrata", "MEDIUM")
    W.try(frame, "SetClampedToScreen", true)
    W.try(frame, "SetMovable", true)
    frame:EnableMouse(true)
    W.try(frame, "RegisterForDrag", "LeftButton")
    frame.arrow = frame:CreateTexture(nil, "ARTWORK")
    frame.arrow:SetSize(W.ARROW_SIZE, W.ARROW_SIZE)
    frame.arrow:SetPoint("TOP", frame, "TOP", 0, 0)
    frame.circle = frame:CreateTexture(nil, "ARTWORK")
    frame.circle:SetSize(W.ARROW_SIZE * 0.6, W.ARROW_SIZE * 0.6)
    frame.circle:SetPoint("CENTER", frame.arrow, "CENTER", 0, 0)
    W.dotSource = W.applyDot(frame.circle)
    frame.circle:Hide()
    frame.glyph = W.fontString(frame, "OVERLAY", { "GameFontNormalHuge", "GameFontNormalLarge", "GameFontNormal" })
    frame.glyph:SetPoint("CENTER", frame.arrow, "CENTER", 0, 0)
    frame.glyph:Hide()
    frame.title = W.fontString(frame, "OVERLAY", { "GameFontNormal", "GameFontHighlight" })
    frame.title:SetPoint("TOP", frame.arrow, "BOTTOM", 0, -2)
    frame.title:SetWidth(W.FRAME_WIDTH)
    frame.distance = W.fontString(frame, "OVERLAY", { "GameFontHighlightSmall", "GameFontNormalSmall", "GameFontNormal" })
    frame.distance:SetPoint("TOP", frame.title, "BOTTOM", 0, -2)
    frame.distance:SetWidth(W.FRAME_WIDTH)
    W.applyArrow(frame)
    frame:SetScript("OnDragStart", W.safe(function(self)
        self:StartMoving()
    end))
    frame:SetScript("OnDragStop", W.safe(function(self)
        self:StopMovingOrSizing()
        W.savePosition(self)
    end))
    frame:SetScript("OnMouseUp", W.safe(function(_, button)
        if button == "RightButton" then
            W.clear()
        end
    end))
    frame:SetScript("OnEnter", W.safe(W.arrowEnter))
    frame:SetScript("OnLeave", W.safe(W.hideTooltip))
    W.restorePosition(frame)
    frame:Hide()
    W.frame = frame
    return frame
end

function W.showArrowTexture(frame, color, rotation, alpha)
    alpha = alpha or 1
    if W.arrowSource and W.arrowSource.kind == "text" then
        frame.glyph:SetText(W.glyphFor(rotation))
        W.try(frame.glyph, "SetTextColor", color[1], color[2], color[3])
        W.try(frame.glyph, "SetAlpha", alpha)
        frame.glyph:Show()
        return
    end
    if W.arrowSource and W.arrowSource.rotate == false then
        rotation = 0
    end
    W.try(frame.arrow, "SetVertexColor", color[1], color[2], color[3])
    W.try(frame.arrow, "SetAlpha", alpha)
    W.try(frame.arrow, "SetRotation", rotation or 0)
    frame.arrow:Show()
end

function W.idleRotation(facing)
    if not facing then
        return 0
    end
    return W.angle(0 - facing)
end

function W.drawIdle(frame, facing)
    W.try(frame, "SetScale", W.scale())
    frame.arrow:Hide()
    frame.circle:Hide()
    frame.glyph:Hide()
    frame.title:SetText(L.ARROW_IDLE_TITLE)
    frame.distance:SetText(L.ARROW_IDLE_HINT)
    W.showArrowTexture(frame, W.IDLE_COLOR, W.idleRotation(facing), W.IDLE_ALPHA)
    frame:Show()
end

function W.drawArrow(point, view)
    local db = W.db()
    if not db.arrow or (not point and not db.arrowAlways) then
        if W.frame then
            W.frame:Hide()
        end
        return
    end
    local frame = W.ensureFrame()
    if not frame then
        return
    end
    if not point then
        W.drawIdle(frame, W.facing())
        return
    end
    W.try(frame, "SetScale", W.scale())
    frame.arrow:Hide()
    frame.circle:Hide()
    frame.glyph:Hide()
    frame.title:SetText(W.titleOf(point))
    local state = view.state
    if state == "arrived" then
        frame.circle:Show()
        frame.distance:SetText(L.ARROW_ARRIVED)
    elseif state == "arrow" then
        W.showArrowTexture(frame, W.COLOR, view.rotation)
        frame.distance:SetText(W.etaText or W.distanceText(view.distance))
    elseif state == "other" then
        W.showArrowTexture(frame, W.GRAY, 0)
        frame.distance:SetText(L.ARROW_OTHER_CONTINENT)
    else
        frame.distance:SetText(L.ARROW_NO_DIRECTION)
    end
    frame:Show()
end

function W.cvar(name)
    local value
    if type(C_CVar) == "table" and type(C_CVar.GetCVar) == "function" then
        value = W.pcallValue(C_CVar.GetCVar, name)
    end
    if value == nil and type(GetCVar) == "function" then
        value = W.pcallValue(GetCVar, name)
    end
    if W.isSecret(value) then
        return nil
    end
    return value
end

function W.minimapRadius()
    if type(Minimap) ~= "table" then
        return nil
    end
    local zoom = W.numberOrNil(W.call(Minimap, "GetZoom")) or 0
    zoom = math.max(0, math.min(5, math.floor(zoom)))
    local outdoor = tonumber(W.cvar("minimapZoom") or "")
    local indoor = tonumber(W.cvar("minimapInsideZoom") or "")
    local inside = outdoor ~= zoom and indoor == zoom
    local list = inside and W.INDOOR or W.OUTDOOR
    return list[zoom + 1], inside, zoom
end

function W.rotating()
    local value = W.cvar("rotateMinimap")
    return value == "1" or value == 1 or value == true
end

function W.minimapOffset(dNorth, dWest, facing)
    local radius = W.minimapRadius()
    local width = W.numberOrNil(W.call(Minimap, "GetWidth"))
    if not radius or not width or width <= 0 then
        return nil
    end
    local half = width / 2
    local east, north = -dWest, dNorth
    local x, y = east, north
    if W.rotating() then
        if not facing then
            return nil
        end
        local cos, sin = math.cos(facing), math.sin(facing)
        x = east * cos + north * sin
        y = north * cos - east * sin
    end
    local scale = half / radius
    x, y = x * scale, y * scale
    local limit = half - W.DOT_MARGIN
    local length = math.sqrt(x * x + y * y)
    local edge = false
    if length > limit and length > 0 then
        x, y = x * limit / length, y * limit / length
        edge = true
    end
    return x, y, edge
end

function W.ensureDot()
    if W.dot then
        return W.dot
    end
    if type(Minimap) ~= "table" or type(CreateFrame) ~= "function" then
        return nil
    end
    local dot = CreateFrame("Frame", "BetterMapsWaypointDot", Minimap)
    dot:SetSize(W.DOT_SIZE, W.DOT_SIZE)
    local level = W.numberOrNil(W.call(Minimap, "GetFrameLevel")) or 1
    W.try(dot, "SetFrameLevel", level + W.DOT_LEVEL)
    dot.texture = dot:CreateTexture(nil, "OVERLAY")
    dot.texture:SetAllPoints(dot)
    W.applyDot(dot.texture)
    dot:Hide()
    W.dot = dot
    return dot
end

function W.hideDot()
    W.dotState = nil
    if W.dot then
        W.dot:Hide()
    end
end

function W.drawDot(point, instanceID, px, py, facing)
    if not point or W.nativeSet or not W.db().waypointMinimap or not instanceID or instanceID ~= point.i then
        W.hideDot()
        return
    end
    local x, y, edge = W.minimapOffset(point.x - px, point.y - py, facing)
    if not x then
        W.hideDot()
        return
    end
    local dot = W.ensureDot()
    if not dot then
        return
    end
    dot:ClearAllPoints()
    dot:SetPoint("CENTER", Minimap, "CENTER", x, y)
    W.try(dot, "SetAlpha", edge and 0.6 or 1)
    dot:Show()
    W.dotState = { x = x, y = y, edge = edge }
end

function W.pingEnabled()
    return W.db().waypointPingLook == true
end

function W.unitClass(unit)
    if type(UnitClass) ~= "function" or type(unit) ~= "string" or unit == "" then
        return nil
    end
    local ok, _, classFile = pcall(UnitClass, unit)
    if not ok then
        return nil
    end
    return W.stringOrNil(classFile)
end

function W.classColor(classFile)
    if not classFile then
        return W.PING_GOLD[1], W.PING_GOLD[2], W.PING_GOLD[3]
    end
    local color
    if type(RAID_CLASS_COLORS) == "table" and not W.isSecretTable(RAID_CLASS_COLORS) then
        color = RAID_CLASS_COLORS[classFile]
    end
    if type(color) ~= "table" and type(C_ClassColor) == "table" then
        color = W.pcallValue(C_ClassColor.GetClassColor, classFile)
    end
    if type(color) == "table" and not W.isSecretTable(color) then
        local r, g, b = W.numberOrNil(color.r), W.numberOrNil(color.g), W.numberOrNil(color.b)
        if r and g and b then
            return r, g, b
        end
    end
    return W.PING_GOLD[1], W.PING_GOLD[2], W.PING_GOLD[3]
end

function W.pingOwner()
    local point = W.get()
    if point and point.from then
        return point.from, point.fromClass
    end
    return W.playerName(), W.unitClass("player")
end

function W.atlasSize(name)
    if type(C_Texture) ~= "table" or type(C_Texture.GetAtlasInfo) ~= "function" then
        return nil
    end
    local info = W.pcallValue(C_Texture.GetAtlasInfo, name)
    if type(info) ~= "table" or W.isSecretTable(info) then
        return nil
    end
    local width, height = W.numberOrNil(info.width), W.numberOrNil(info.height)
    if not width or not height or width <= 0 or height <= 0 then
        return nil
    end
    return width, height
end

function W.pingTexture(texture, list, file, width, height)
    for index = 1, #list do
        local name = list[index]
        if W.atlasExists(name) and W.try(texture, "SetAtlas", name) then
            local atlasWidth, atlasHeight = W.atlasSize(name)
            W.try(texture, "SetSize", atlasWidth or width, atlasHeight or height)
            return "atlas:" .. name
        end
    end
    if file and W.fileExists(file) and W.loadFile(texture, file) then
        W.try(texture, "SetSize", width, height)
        return "file:" .. file
    end
    W.try(texture, "Hide")
    return nil
end

function W.pingAnimation(texture)
    local group = W.call(texture, "CreateAnimationGroup")
    if type(group) ~= "table" then
        return nil
    end
    local scale = W.call(group, "CreateAnimation", "Scale")
    if type(scale) == "table" then
        if not W.try(scale, "SetScaleFrom", 1, 1) then
            W.try(scale, "SetFromScale", 1, 1)
        end
        if not W.try(scale, "SetScaleTo", W.PING_PULSE_SCALE, W.PING_PULSE_SCALE) then
            W.try(scale, "SetToScale", W.PING_PULSE_SCALE, W.PING_PULSE_SCALE)
        end
        W.try(scale, "SetDuration", W.PING_PULSE_TIME)
        W.try(scale, "SetOrigin", "CENTER", 0, 0)
    end
    local fade = W.call(group, "CreateAnimation", "Alpha")
    if type(fade) == "table" then
        W.try(fade, "SetFromAlpha", 1)
        W.try(fade, "SetToAlpha", 0)
        W.try(fade, "SetDuration", W.PING_PULSE_TIME)
    end
    W.try(group, "SetScript", "OnFinished", W.safe(W.pingAgain))
    return group
end

function W.pingAgain(group)
    local frame = W.ping
    if type(frame) ~= "table" or type(group) ~= "table" then
        return
    end
    frame.pulses = frame.pulses or {}
    local count = (frame.pulses[group] or 0) + 1
    frame.pulses[group] = count
    if count < W.PING_PULSES then
        W.try(group, "Play")
    end
end

function W.buildPing(parent)
    local frame = CreateFrame("Frame", W.PING_NAME, parent)
    frame:SetSize(W.PING_SIZE, W.PING_SIZE)
    frame:SetPoint("CENTER", parent, "CENTER", 0, 0)
    local level = W.numberOrNil(W.call(parent, "GetFrameLevel")) or 1
    W.try(frame, "SetFrameLevel", level + W.PING_LEVEL)
    W.try(frame, "EnableMouse", false)
    frame.pulses = {}
    frame.glow = frame:CreateTexture(nil, "BACKGROUND")
    frame.glow:SetPoint("CENTER", frame, "CENTER", 0, 0)
    frame.stem = frame:CreateTexture(nil, "BORDER")
    frame.stem:SetPoint("BOTTOM", frame, "CENTER", 0, 0)
    frame.back = frame:CreateTexture(nil, "ARTWORK")
    frame.ring = frame:CreateTexture(nil, "ARTWORK")
    frame.icon = frame:CreateTexture(nil, "OVERLAY")
    local sources = {}
    sources.glow = W.pingTexture(frame.glow, W.PING_GLOWS, W.PING_ICON_FILE, W.PING_GLOW_SIZE, W.PING_GLOW_SIZE)
    sources.stem = W.pingTexture(frame.stem, W.PING_STEMS, nil, W.PING_STEM_WIDTH, W.PING_STEM_HEIGHT)
    sources.back = W.pingTexture(frame.back, W.PING_BACKS, nil, W.PING_BACK_SIZE, W.PING_BACK_SIZE)
    sources.ring = W.pingTexture(frame.ring, W.PING_RINGS, nil, W.PING_BACK_SIZE, W.PING_BACK_SIZE)
    sources.icon = W.pingTexture(frame.icon, W.PING_ICONS, W.PING_ICON_FILE, W.PING_ICON_SIZE, W.PING_ICON_SIZE)
    local holder = frame
    if sources.back then
        if sources.stem then
            frame.back:SetPoint("BOTTOM", frame.stem, "TOP", 0, -W.PING_STEM_OVERLAP)
        else
            frame.back:SetPoint("CENTER", frame, "CENTER", 0, 0)
        end
        holder = frame.back
    else
        W.try(frame.stem, "Hide")
    end
    frame.icon:SetPoint("CENTER", holder, "CENTER", 0, 0)
    frame.ring:SetPoint("CENTER", holder, "CENTER", 0, 0)
    W.try(frame.glow, "SetAlpha", 0)
    W.try(frame.ring, "SetAlpha", 0)
    if sources.glow then
        frame.glowPulse = W.pingAnimation(frame.glow)
    end
    if sources.ring then
        frame.ringPulse = W.pingAnimation(frame.ring)
    end
    frame.name = W.fontString(frame, "OVERLAY", { "GameFontNormal", "GameFontHighlight" })
    frame.name:SetPoint("TOP", frame, "CENTER", 0, -W.PING_TEXT_GAP)
    frame.distance = W.fontString(frame, "OVERLAY", { "GameFontHighlightSmall", "GameFontNormalSmall",
        "GameFontNormal" })
    frame.distance:SetPoint("TOP", frame.name, "BOTTOM", 0, -2)
    frame.hint = W.fontString(frame, "OVERLAY", { "GameFontDisableSmall", "GameFontNormalSmall" })
    frame.hint:SetPoint("TOP", frame.distance, "BOTTOM", 0, -W.HINT_GAP)
    frame.hint:SetText(L.WAY_HINT_REMOVE)
    W.try(frame.hint, "SetAlpha", 0)
    frame.hint:Hide()
    frame:Hide()
    W.pingSources = sources
    return frame
end

function W.ensurePing()
    if W.ping then
        return W.ping
    end
    local parent = SuperTrackedFrame
    if type(parent) ~= "table" or type(CreateFrame) ~= "function" then
        return nil
    end
    W.ping = W.buildPing(parent)
    return W.ping
end

function W.pingChildren(alpha)
    local frame = SuperTrackedFrame
    if type(frame) ~= "table" then
        return
    end
    for index = 1, #W.PING_HIDE_KEYS do
        local child = frame[W.PING_HIDE_KEYS[index]]
        if type(child) == "table" then
            W.try(child, "SetAlpha", alpha)
        end
    end
end

function W.pingHideBlizzard()
    W.pingChildren(0)
    W.pingHidden = true
end

function W.pingRestore()
    if W.pingHidden then
        W.pingChildren(1)
        W.pingHidden = false
    end
end

function W.pingWanted()
    return not W.nativeBlocked() and W.pingEnabled() and type(SuperTrackedFrame) == "table" and W.superTracked() == true
        and W.gameAllowed()
end

function W.pingStop()
    W.pingVisible = false
    if W.ping then
        W.try(W.ping, "Hide")
    end
    W.pingRestore()
end

function W.pingPlay(frame)
    W.pingPending = false
    frame.pulses = {}
    local played = false
    local groups = { frame.glowPulse, frame.ringPulse }
    for index = 1, 2 do
        local group = groups[index]
        if group then
            W.try(group, "Stop")
            if W.try(group, "Play") then
                played = true
            end
        end
    end
    return played
end

function W.pingPulse()
    if not W.pingEnabled() then
        return false
    end
    W.lastPulse = W.stamp()
    local frame = W.ensurePing()
    if not frame then
        W.pingPending = true
        return false
    end
    return W.pingPlay(frame)
end

function W.pingPulseSafe()
    local ok, err = pcall(W.pingPulse)
    if not ok then
        W.remember(err)
    end
end

function W.pingDistance(frame)
    local distance = W.navDistance()
    local text = SuperTrackedFrame.DistanceText
    local hidden = type(text) == "table" and type(text.IsShown) == "function" and not W.frameShown(text)
    if not distance or hidden then
        frame.distance:Hide()
        return
    end
    frame.distance:SetText(W.distanceText(distance))
    frame.distance:Show()
end

function W.pingUpdate(elapsed)
    elapsed = W.numberOrNil(elapsed) or 0
    if elapsed > 0 then
        W.pingSince = W.pingSince + elapsed
        if W.pingSince < W.PING_STEP then
            return
        end
    end
    W.pingSince = 0
    if not W.pingWanted() then
        W.pingStop()
        return
    end
    local frame = W.ensurePing()
    if not frame then
        return
    end
    W.pingHideBlizzard()
    local name, classFile = W.pingOwner()
    W.pingName = name
    if name then
        frame.name:SetText(name)
        W.try(frame.name, "SetTextColor", W.classColor(classFile))
        frame.name:Show()
    else
        frame.name:Hide()
    end
    W.pingDistance(frame)
    frame:Show()
    W.pingVisible = true
    if W.pingPending then
        W.pingPlay(frame)
    end
end

function W.pingSafe(elapsed)
    local ok, err = pcall(W.pingUpdate, elapsed)
    if not ok then
        W.remember(err)
    end
end

function W.pingSourceText(source)
    if type(source) ~= "string" then
        return "-"
    end
    return (string.gsub(source, "^%a+:", ""))
end

function W.debugPing()
    local sources = W.pingSources or {}
    W.say(string.format(L.WAY_DBG_PING, W.pingEnabled() and L.STATE_ON or L.STATE_OFF,
        W.pingSourceText(sources.icon), W.pingSourceText(sources.back), W.pingSourceText(sources.glow),
        W.yesNo(W.pingVisible), W.pingName or "-", W.lastPulse or "-"))
end

function W.etaReset(point)
    W.etaI = point and point.i
    W.etaX = point and point.x
    W.etaY = point and point.y
    W.etaLast = nil
    W.etaSince = 0
    W.etaCount = 0
    W.etaIndex = 0
    W.etaText = nil
end

function W.etaClock(seconds)
    seconds = math.floor(seconds + 0.5)
    if seconds >= 3600 then
        local minutes = math.floor(seconds / 60)
        return string.format("%d:%02d", math.floor(minutes / 60), minutes % 60)
    end
    return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end

function W.etaSpeed()
    if W.etaCount < W.ETA_MIN_SAMPLES then
        return nil
    end
    local sum = 0
    for index = 1, W.etaCount do
        sum = sum + W.etaRates[index]
    end
    return sum / W.etaCount
end

function W.etaUpdate(point, view, elapsed)
    if point.i ~= W.etaI or point.x ~= W.etaX or point.y ~= W.etaY then
        W.etaReset(point)
    end
    local state = view.state
    if state ~= "arrow" or not view.distance then
        if state ~= "arrived" and state ~= "nofacing" then
            W.etaReset(point)
        end
        return
    end
    local distance = view.distance
    if not W.etaLast then
        W.etaLast = distance
        W.etaSince = 0
        return
    end
    W.etaSince = W.etaSince + (W.numberOrNil(elapsed) or 0)
    if W.etaSince < W.ETA_STEP then
        return
    end
    local rate = (W.etaLast - distance) / W.etaSince
    W.etaLast = distance
    W.etaSince = 0
    if math.abs(rate) > W.ETA_MAX_SPEED then
        W.etaCount = 0
        W.etaIndex = 0
        W.etaText = nil
        return
    end
    W.etaIndex = W.etaIndex % W.ETA_SAMPLES + 1
    W.etaRates[W.etaIndex] = rate
    if W.etaCount < W.ETA_SAMPLES then
        W.etaCount = W.etaCount + 1
    end
    local speed = W.etaSpeed()
    if speed and speed > W.ETA_MIN_SPEED then
        W.etaText = string.format(L.ARROW_DISTANCE_ETA, math.floor(distance + 0.5), W.etaClock(distance / speed))
    else
        W.etaText = nil
    end
end

function W.tick(elapsed)
    W.pingSafe(elapsed)
    local point = W.get()
    if not point then
        W.last = { state = "none" }
        W.arrivedFor = 0
        W.drawArrow(nil, W.last)
        W.hideDot()
        return
    end
    local instanceID, px, py = W.playerWorld()
    local facing = W.facing()
    local view = W.compute(point, instanceID, px, py, facing)
    W.last = view
    W.etaUpdate(point, view, elapsed)
    if view.state == "arrived" then
        W.arrivedFor = W.arrivedFor + (elapsed or 0)
        if W.db().arrowAutoClear and W.arrivedFor >= W.CLEAR_AFTER then
            W.clear("arrived")
            return
        end
    else
        W.arrivedFor = 0
    end
    W.drawArrow(point, view)
    W.drawDot(point, instanceID, px, py, facing)
end

if type(ns.perfWrap) == "function" then
    W.tick = ns.perfWrap("waypoints", W.tick)
end

function W.afterPinClick(_, button)
    if W.isSecret(button) or (button ~= nil and button ~= "LeftButton") then
        return false
    end
    if type(IsModifiedClick) ~= "function" or not W.bool(IsModifiedClick, "CHATLINK") then
        return false
    end
    local point = W.get()
    if not point or point.native ~= true then
        return false
    end
    local link = W.waypointLink()
    if not link then
        return false
    end
    return W.insertLink(link)
end

function W.linkPin()
    if type(WorldMapFrame) ~= "table" or type(WorldMapFrame.EnumeratePinsByTemplate) ~= "function" then
        return nil
    end
    local ok, iter, state, first = pcall(WorldMapFrame.EnumeratePinsByTemplate, WorldMapFrame, W.PIN_TEMPLATE)
    if not ok or type(iter) ~= "function" then
        return nil
    end
    for a, b in iter, state, first do
        local pin = type(a) == "table" and a or (type(b) == "table" and b or nil)
        if pin and not W.isSecretTable(pin) and type(pin.IsMouseOver) == "function" then
            local okOver, over = pcall(pin.IsMouseOver, pin)
            if okOver and not W.isSecret(over) and over == true then
                return pin
            end
        end
    end
    return nil
end

function W.leftIsDown()
    if type(IsMouseButtonDown) ~= "function" then
        return false
    end
    local down = W.pcallValue(IsMouseButtonDown, "LeftButton")
    return not W.isSecret(down) and down == true
end

function W.linkPoll()
    if not W.frameShown(WorldMapFrame) then
        W.linkDown = nil
        return
    end
    if W.leftIsDown() then
        if not W.linkDown then
            W.linkDown = { pin = W.linkPin() }
        end
        return
    end
    local press = W.linkDown
    if not press then
        return
    end
    W.linkDown = nil
    if press.pin then
        W.afterPinClick(press.pin, "LeftButton")
    end
end

function W.floatPoll()
    if W.floatMode ~= "poll" or not W.floatEnabled() or not W.gameAllowed() then
        W.floatForced = false
        return
    end
    local frame = rawget(_G, "SuperTrackedFrame")
    if type(frame) == "table" and not W.isSecretTable(frame) then
        W.afterUpdateAlpha(frame)
    end
end

function W.onUpdate(_, elapsed)
    elapsed = W.numberOrNil(elapsed) or 0
    local floatOk, floatErr = pcall(W.floatPoll)
    if not floatOk then
        W.remember(floatErr)
    end
    if type(ns.mapQuiet) == "function" and ns.mapQuiet("pins") then
        W.linkDown = nil
        W.middleDown = nil
        W.ctrlDown = nil
        W.markDown = nil
        return W.onUpdateRest(elapsed)
    end
    if not W.frameShown(WorldMapFrame) then
        W.linkDown = nil
        W.middleDown = nil
        W.ctrlDown = nil
        local markOk, markErr = pcall(W.markPoll, elapsed)
        if not markOk then
            W.markDown = nil
            W.markFrame = nil
            W.remember(markErr)
        end
        return W.onUpdateRest(elapsed)
    end
    local linkOk, linkErr = pcall(W.linkPoll)
    if not linkOk then
        W.linkDown = nil
        W.remember(linkErr)
    end
    local pollOk, pollErr = pcall(W.middlePoll)
    if not pollOk then
        W.middleDown = nil
        W.remember(pollErr)
    end
    local ctrlOk, ctrlErr = pcall(W.ctrlPoll)
    if not ctrlOk then
        W.ctrlDown = nil
        W.remember(ctrlErr)
    end
    local markOk, markErr = pcall(W.markPoll, elapsed)
    if not markOk then
        W.markDown = nil
        W.markFrame = nil
        W.remember(markErr)
    end
    W.onUpdateRest(elapsed)
end

function W.onUpdateRest(elapsed)
    if W.pause > 0 then
        W.pause = W.pause - elapsed
        return
    end
    W.since = W.since + elapsed
    if W.since < W.TICK then
        return
    end
    local step = W.since
    W.since = 0
    local ok, err = pcall(W.tick, step)
    if not ok then
        W.remember(err)
        W.pause = W.PAUSE
        return
    end
    local idleOk, idle = pcall(W.idle)
    if idleOk and idle then
        W.sleep()
    end
end

function W.idle()
    if W.pause > 0 or W.markFrame or W.markDown or W.hintAlpha > 0 or W.pingVisible then
        return false
    end
    if W.frameShown(WorldMapFrame) then
        return false
    end
    if W.db().waypoint ~= nil then
        return false
    end
    if W.floatMode == "poll" and W.floatEnabled() and W.hasGameWaypoint() then
        return false
    end
    return true
end

function W.wake()
    local driver = W.driver
    if driver and not W.awake then
        W.awake = true
        W.wakes = W.wakes + 1
        driver:Show()
    end
end

function W.sleep()
    local driver = W.driver
    if driver and W.awake then
        W.awake = false
        W.sleeps = W.sleeps + 1
        driver:Hide()
    end
end

function W.idleCheck()
    if not W.awake and not W.idle() then
        W.wake()
    end
end

function W.worldMarker()
    if W.frameShown(WorldMapFrame) then
        return nil
    end
    if W.pingVisible and W.frameShown(W.ping) then
        return W.ping
    end
    if not W.pingEnabled() and W.floatWanted() and W.frameShown(SuperTrackedFrame) then
        return SuperTrackedFrame
    end
    return nil
end

function W.markIsOver(frame)
    if not W.frameShown(frame) then
        return false
    end
    local over = W.call(frame, "IsMouseOver", W.MARK_EDGE, -W.MARK_EDGE, -W.MARK_EDGE, W.MARK_EDGE)
    return not W.isSecret(over) and over == true
end

function W.hintAllowed()
    if type(InCombatLockdown) == "function" and W.pcallValue(InCombatLockdown) == true then
        return false
    end
    if type(GetCursorInfo) == "function" and W.pcallValue(GetCursorInfo) ~= nil then
        return false
    end
    return true
end

function W.hintText()
    local frame = W.ping
    if type(frame) ~= "table" or type(frame.hint) ~= "table" then
        return nil
    end
    return frame.hint
end

function W.hintFade(elapsed)
    local hint = W.hintText()
    if not hint then
        return
    end
    local alpha = W.hintAlpha
    local target = W.hintWant and 1 or 0
    if alpha == target then
        return
    end
    local step = elapsed / W.MARK_FADE
    if target > alpha then
        alpha = math.min(target, alpha + step)
    else
        alpha = math.max(target, alpha - step)
    end
    W.hintAlpha = alpha
    W.try(hint, "SetAlpha", alpha)
    if alpha > 0 then
        W.try(hint, "Show")
    else
        W.try(hint, "Hide")
    end
end

function W.hintReset()
    W.hintWant = false
    W.hintAlpha = 0
    local hint = W.hintText()
    if hint then
        W.try(hint, "SetAlpha", 0)
        W.try(hint, "Hide")
    end
end

function W.markRefresh()
    local marker = W.worldMarker()
    W.markFrame = marker
    if not marker then
        W.markDown = nil
        W.hintReset()
        return
    end
    W.hintWant = rawequal(marker, W.ping) and W.markIsOver(marker) and W.hintAllowed()
end

function W.markRelease(press)
    local marker = W.markFrame
    if not W.middleClickValid(press) then
        W.markEvent = { result = "invalid", stamp = W.stamp() }
        return
    end
    if not marker or not W.markIsOver(marker) then
        W.markEvent = { result = "miss", stamp = W.stamp() }
        return
    end
    W.markEvent = { result = "cleared", stamp = W.stamp() }
    W.hintReset()
    W.clear()
    W.markFrame = nil
end

function W.markPoll(elapsed)
    elapsed = W.numberOrNil(elapsed) or 0
    W.markSince = W.markSince + elapsed
    if W.markSince >= W.MARK_STEP then
        W.markSince = 0
        W.markRefresh()
    end
    W.hintFade(elapsed)
    if not W.markFrame then
        return
    end
    if W.middleIsDown() then
        if not W.markDown then
            local x, y = W.middleCursor()
            W.markDown = { at = W.middleNow(), x = x, y = y }
        end
        return
    end
    local press = W.markDown
    if not press then
        return
    end
    W.markDown = nil
    W.markRelease(press)
end

function W.canvas()
    if type(WorldMapFrame) ~= "table" then
        return nil
    end
    local canvas = W.call(WorldMapFrame, "GetCanvas")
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

function W.viewport(canvas)
    if type(ns.mapViewport) == "function" then
        local ok, frame = pcall(ns.mapViewport, canvas)
        if ok and type(frame) == "table" then
            return frame
        end
    end
    return nil
end

function W.mapID()
    if type(WorldMapFrame) ~= "table" then
        return nil
    end
    return W.numberOrNil(W.call(WorldMapFrame, "GetMapID"))
end

function W.onMap(point, mapID)
    if not point or not mapID or W.mapInstance(mapID) ~= point.i then
        return nil
    end
    local _, mx, my = W.mapPos(point.i, point.x, point.y, mapID)
    if not mx or mx < 0 or mx > 1 or my < 0 or my > 1 then
        return nil
    end
    return mx, my
end

function W.pinEnter(pin)
    local tip = ns.tip()
    if type(tip) ~= "table" then
        return
    end
    local point = W.get()
    if not point then
        return
    end
    ns.mapTooltipOwner(pin)
    tip:AddLine(W.titleOf(point), W.COLOR[1], W.COLOR[2], W.COLOR[3])
    local instanceID, px, py = W.playerWorld()
    local view = W.compute(point, instanceID, px, py, W.facing())
    if view.distance then
        tip:AddLine(W.distanceText(view.distance), 1, 1, 1)
    elseif view.state == "other" then
        tip:AddLine(L.ARROW_OTHER_CONTINENT, 0.8, 0.8, 0.8)
    end
    tip:AddLine(L.ARROW_TIP_CLEAR, 0.7, 0.7, 0.7)
    tip:Show()
end

function W.ensurePin(viewport)
    local pin = W.pin
    if not pin then
        pin = CreateFrame("Frame", nil, viewport)
        pin.texture = pin:CreateTexture(nil, "OVERLAY")
        pin.texture:SetAllPoints(pin)
        W.applyDot(pin.texture)
        pin:EnableMouse(true)
        ns.hoverRegister(pin, W.safe(W.pinEnter), W.safe(W.hideTooltip))
        pin:SetScript("OnMouseUp", W.safe(function(_, button)
            if button == "RightButton" then
                W.clear()
            end
        end))
        pin:Hide()
        W.pin = pin
    elseif W.call(pin, "GetParent") ~= viewport then
        W.try(pin, "SetParent", viewport)
    end
    return pin
end

function W.mapHide()
    if W.pin then
        W.pin.mapActive = false
        W.try(W.pin, "Hide")
    end
end

function W.placeFresh(pin)
    if type(ns.mapPlacePin) == "function" then
        ns.mapPlacePin(pin, true)
    else
        pin:Hide()
    end
end

function W.mapRebuild()
    local point = W.get()
    if not point or W.nativeSet or W.db().waypointMap == false or not W.frameShown(WorldMapFrame) then
        W.mapHide()
        return
    end
    local mx, my = W.onMap(point, W.mapID())
    local canvas = mx and W.canvas()
    local viewport = canvas and W.viewport(canvas)
    if not viewport then
        W.mapHide()
        return
    end
    local pin = W.ensurePin(viewport)
    pin.mapX, pin.mapY, pin.mapActive = mx, my, true
    if type(ns.mapLayerPin) == "function" then
        pcall(ns.mapLayerPin, pin, viewport, W.PIN_LEVEL)
    end
    pin:SetSize(W.PIN_SIZE, W.PIN_SIZE)
    W.placeFresh(pin)
end

function W.mapRebuildSafe()
    if (type(ns.mapQuiet) == "function" and ns.mapQuiet("pins"))
        or (type(ns.overlaysSuppressed) == "function" and ns.overlaysSuppressed() == true) then
        pcall(W.mapHide)
        return
    end
    local ok, err = pcall(W.mapRebuild)
    if not ok then
        W.remember(err)
    end
end

function W.mapRelayer()
    local pin = W.pin
    if not pin or not pin.mapActive or type(ns.mapLayerPin) ~= "function" then
        return
    end
    local viewport = W.viewport(W.canvas())
    if viewport then
        pcall(ns.mapLayerPin, pin, viewport, W.PIN_LEVEL)
    end
end

function W.mapReposition()
    if W.pin and W.pin.mapActive and type(ns.mapPlacePin) == "function" then
        ns.mapPlacePin(W.pin)
    end
end

function W.refresh()
    W.wake()
    local ok, err = pcall(W.tick, 0)
    if not ok then
        W.remember(err)
    end
    W.mapRebuildSafe()
    local poi = ns.mapPOI
    if type(poi) == "table" and type(poi.rebuildSafe) == "function" then
        pcall(poi.rebuildSafe)
    end
    local passages = ns.passages
    if type(passages) == "table" and type(passages.rebuildSafe) == "function" then
        pcall(passages.rebuildSafe)
    end
end

function W.settingsChanged()
    W.nativeSwitch()
    W.floatFixSafe()
    W.refresh()
end

function W.nativeSwitch()
    local wanted = W.nativeWanted()
    local was = W.nativeWas
    W.nativeWas = wanted
    W.foreignCache = nil
    if was == nil or was == wanted then
        return false
    end
    local point = W.get()
    if wanted then
        if point and W.foreignOwner() == nil then
            W.setNative(point)
        end
    else
        if point and point.native == true and W.ownGame() then
            W.ownClear()
        end
        W.nativeSet = false
        W.markNative(false)
    end
    return true
end

function W.setNativeOption(value)
    local db = W.db()
    if db == W.EMPTY then
        return false
    end
    if W.nativeWas == nil then
        W.nativeWas = W.nativeWanted()
    end
    db.waypointNative = value and true or false
    W.settingsChanged()
    return true
end

function W.mapClick(button)
    if button ~= "LeftButton" or type(IsControlKeyDown) ~= "function" then
        return
    end
    if not W.ctrlKey() then
        return
    end
    local nx, ny = W.cursorOnMap()
    if not nx then
        return
    end
    local mapID = W.mapID()
    W.noteClick("ctrl", mapID, L.WAY_CLICK_AREA, W.surfaceSet("ctrl", mapID, nx, ny, nil, "map"))
end

function W.ctrlKey()
    if type(IsControlKeyDown) ~= "function" then
        return false
    end
    local down = W.pcallValue(IsControlKeyDown)
    return not W.isSecret(down) and down ~= nil and down ~= false
end

function W.cursorOnMap()
    local container = W.container()
    if not container or type(container.GetNormalizedCursorPosition) ~= "function" then
        return nil
    end
    local ok, nx, ny = pcall(container.GetNormalizedCursorPosition, container)
    nx, ny = ok and W.numberOrNil(nx), ok and W.numberOrNil(ny)
    if not nx or not ny or nx < 0 or nx > 1 or ny < 0 or ny > 1 then
        return nil
    end
    return nx, ny
end

function W.container()
    local world = WorldMapFrame
    if type(world) ~= "table" or W.isSecretTable(world) then
        return nil
    end
    local container = world.ScrollContainer
    if type(container) ~= "table" then
        return nil
    end
    return container
end

function W.gameClicked(mapID, nx, ny)
    local game = W.gameWaypoint()
    if not game or game.mapID ~= mapID or math.abs(game.mx - nx) >= W.CLICK_EPS
        or math.abs(game.my - ny) >= W.CLICK_EPS or W.ownEvent(game) then
        return false
    end
    W.takeOver(game, true)
    W.lastNative = { ok = true, map = game.mapID, stamp = W.stamp() }
    W.say(string.format(L.WAY_SET, W.titleOf(W.get())))
    return true
end

function W.surfaceSet(kind, mapID, nx, ny, title, source)
    if not mapID or not nx or not ny or nx < 0 or nx > 1 or ny < 0 or ny > 1 then
        return "nopos"
    end
    if kind == "ctrl" and W.gameClicked(mapID, nx, ny) then
        return "set"
    end
    local instanceID, wx, wy = W.worldPos(mapID, nx, ny)
    if not instanceID then
        W.say(L.WAY_NO_MAP)
        return "nomap"
    end
    local point = { i = instanceID, x = wx, y = wy, mapID = mapID,
        title = title or W.zoneName(mapID, nx, ny) or L.WAY_DEFAULT_TITLE }
    if kind == "middle" then
        return W.middleMark(point, source) and "set" or "fail"
    end
    return W.set(point) and "set" or "fail"
end

function W.noteClick(kind, mapID, label, result)
    local stamp = W.stamp()
    if kind == "middle" then
        W.middleEvent = { stamp = stamp, label = label, result = result }
    end
    if result == "own" then
        return
    end
    W.lastClick = { stamp = stamp, kind = kind, mapID = mapID, label = label, result = result,
        native = result == "set" and W.lastNative or nil }
end

function W.suppressed()
    return type(ns.overlaysSuppressed) == "function" and W.pcallValue(ns.overlaysSuppressed) == true
end

function W.pollQuiet()
    return type(ns.mapQuiet) == "function" and W.pcallValue(ns.mapQuiet, "pins") == true
end

function W.containerUp(button)
    if W.middleButton(button) then
        if W.middleDown then
            return
        end
        if W.pollQuiet() then
            W.containerMiddle()
            return
        end
        W.surfaceClick("middle", true)
        return
    end
    if button ~= "LeftButton" or not W.ctrlKey() then
        return
    end
    if W.ctrlDown then
        return
    end
    if W.pollQuiet() then
        W.mapClick(button)
        return
    end
    W.surfaceClick("ctrl", true)
end

function W.containerUpSafe(button)
    local ok, err = pcall(W.containerUp, button)
    if not ok then
        W.remember(err)
    end
end

function W.ctrlPoll()
    if not W.frameShown(WorldMapFrame) then
        W.ctrlDown = nil
        return
    end
    if W.leftIsDown() then
        if not W.ctrlDown then
            local x, y = W.middleCursor()
            W.ctrlDown = { at = W.middleNow(), x = x, y = y, ctrl = W.ctrlKey() }
        end
        return
    end
    local press = W.ctrlDown
    if not press then
        return
    end
    W.ctrlDown = nil
    if (press.ctrl or W.ctrlKey()) and W.middleClickValid(press) then
        W.surfaceClick("ctrl")
    end
end

function W.middleButton(button)
    if W.isSecret(button) then
        return false
    end
    if button == W.MIDDLE then
        return true
    end
    if button ~= nil or type(IsMouseButtonDown) ~= "function" then
        return false
    end
    local down = W.pcallValue(IsMouseButtonDown, W.MIDDLE)
    return not W.isSecret(down) and down == true
end

function W.middleFresh()
    local now = W.numberOrNil(W.pcallValue(GetTime))
    if now and W.middleAt == now then
        return false
    end
    W.middleAt = now
    return true
end

function W.mouseOver(pin)
    if not W.frameShown(pin) then
        return false
    end
    local over = W.call(pin, "IsMouseOver")
    return not W.isSecret(over) and over == true
end

function W.levelOf(pin)
    return W.numberOrNil(W.call(pin, "GetFrameLevel")) or 0
end

function W.questPin()
    local finder = ns.questFinder
    if type(finder) ~= "table" or W.isSecretTable(finder) then
        return nil
    end
    local pin = finder.pin
    if type(pin) ~= "table" or pin.mode ~= "zone" then
        return nil
    end
    local target = W.pcallValue(finder.target)
    local title
    if type(target) == "table" and not W.isSecretTable(target) then
        title = W.questTitle(target.questID) or W.stringOrNil(target.title)
    end
    return pin, title
end

function W.ownSources()
    local list = {}
    if type(ns.flightPinList) == "function" then
        local pins = W.pcallValue(ns.flightPinList)
        if type(pins) == "table" then
            list[#list + 1] = { pins = pins, field = "flightName", fallback = L.FLIGHT_PIN_NAME, source = "flight" }
        end
    end
    local questPin, questTitle = W.questPin()
    if questPin then
        list[#list + 1] = { pins = { questPin }, fallback = questTitle or L.WAY_DEFAULT_TITLE, source = "quest" }
    end
    if type(W.pin) == "table" then
        list[#list + 1] = { pins = { W.pin }, fallback = W.titleOf(W.get()), source = "waypoint" }
    end
    return list
end

function W.ownHit(pin, source)
    return { x = pin.mapX, y = pin.mapY, source = source.source,
        title = source.field and W.stringOrNil(pin[source.field]) or source.fallback }
end

function W.ownUsable(pin)
    return type(pin) == "table" and pin.mapActive == true and W.numberOrNil(pin.mapX) ~= nil
        and W.numberOrNil(pin.mapY) ~= nil
end

function W.sourceHit(frame)
    local sources = W.ownSources()
    for s = 1, #sources do
        local source = sources[s]
        for index = 1, #source.pins do
            local pin = source.pins[index]
            if rawequal(pin, frame) then
                if not W.ownUsable(pin) then
                    return nil
                end
                return W.ownHit(pin, source)
            end
        end
    end
    return nil
end

function W.ownMiddleHit()
    local best, bestSource, bestLevel
    local sources = W.ownSources()
    for s = 1, #sources do
        local source = sources[s]
        for index = 1, #source.pins do
            local pin = source.pins[index]
            if W.ownUsable(pin) and W.mouseOver(pin) then
                local level = W.levelOf(pin)
                if not best or level > bestLevel then
                    best, bestSource, bestLevel = pin, source, level
                end
            end
        end
    end
    if not best then
        return nil
    end
    return W.ownHit(best, bestSource)
end

function W.questTitle(questID)
    questID = W.numberOrNil(questID)
    if not questID or questID <= 0 then
        return nil
    end
    local title
    if type(C_QuestLog) == "table" and type(C_QuestLog.GetTitleForQuestID) == "function" then
        title = W.stringOrNil(W.pcallValue(C_QuestLog.GetTitleForQuestID, questID))
    end
    if not title and type(C_TaskQuest) == "table" and type(C_TaskQuest.GetQuestInfoByQuestID) == "function" then
        title = W.stringOrNil(W.pcallValue(C_TaskQuest.GetQuestInfoByQuestID, questID))
    end
    return title
end

function W.fieldTitle(pin)
    for index = 1, #W.PIN_NAME_KEYS do
        local text = W.stringOrNil(pin[W.PIN_NAME_KEYS[index]])
        if text then
            return text
        end
    end
    for index = 1, #W.PIN_INFO_KEYS do
        local info = pin[W.PIN_INFO_KEYS[index]]
        if type(info) == "table" and not W.isSecretTable(info) then
            local text = W.stringOrNil(info.name) or W.stringOrNil(info.title)
            if text then
                return text
            end
        end
    end
    return nil
end

function W.tooltipTitle(pin)
    if type(GameTooltip) ~= "table" or not W.frameShown(GameTooltip) then
        return nil
    end
    local owner = W.call(GameTooltip, "GetOwner")
    if not rawequal(owner, pin) then
        return nil
    end
    return W.stringOrNil(W.call(_G.GameTooltipTextLeft1, "GetText"))
end

function W.pinTitle(pin)
    local title = W.questTitle(pin.questID) or W.fieldTitle(pin) or W.tooltipTitle(pin)
    if not title then
        return nil
    end
    title = W.cleanTitle(title)
    if title == "" then
        return nil
    end
    return title
end

function W.pinCenter(pin)
    local canvas = W.canvas()
    if not canvas or type(pin.GetCenter) ~= "function" then
        return nil
    end
    local ok, px, py = pcall(pin.GetCenter, pin)
    px, py = ok and W.numberOrNil(px), ok and W.numberOrNil(py)
    local pe = W.numberOrNil(W.call(pin, "GetEffectiveScale"))
    local ce = W.numberOrNil(W.call(canvas, "GetEffectiveScale"))
    local left = W.numberOrNil(W.call(canvas, "GetLeft"))
    local top = W.numberOrNil(W.call(canvas, "GetTop"))
    local width = W.numberOrNil(W.call(canvas, "GetWidth"))
    local height = W.numberOrNil(W.call(canvas, "GetHeight"))
    if not (px and py and pe and ce and left and top and width and height) or ce <= 0 or width <= 0
        or height <= 0 then
        return nil
    end
    return (px * pe / ce - left) / width, (top - py * pe / ce) / height
end

function W.pinPosition(pin)
    if type(pin.GetPosition) == "function" then
        local ok, x, y = pcall(pin.GetPosition, pin)
        x, y = ok and W.numberOrNil(x), ok and W.numberOrNil(y)
        if x and y then
            return x, y
        end
    end
    local x, y = W.numberOrNil(pin.normalizedX), W.numberOrNil(pin.normalizedY)
    if x and y then
        return x, y
    end
    return W.pinCenter(pin)
end

function W.middleIsDown()
    if type(IsMouseButtonDown) ~= "function" then
        return false
    end
    local down = W.pcallValue(IsMouseButtonDown, W.MIDDLE)
    return not W.isSecret(down) and down == true
end

function W.middleCursor()
    if type(GetCursorPosition) ~= "function" then
        return nil, nil
    end
    local ok, x, y = pcall(GetCursorPosition)
    if not ok then
        return nil, nil
    end
    return W.numberOrNil(x), W.numberOrNil(y)
end

function W.middleNow()
    return W.numberOrNil(W.pcallValue(GetTime))
end

function W.middlePoll()
    if not W.frameShown(WorldMapFrame) then
        W.middleDown = nil
        return
    end
    if W.middleIsDown() then
        if not W.middleDown then
            local x, y = W.middleCursor()
            W.middleDown = { at = W.middleNow(), x = x, y = y }
        end
        return
    end
    local press = W.middleDown
    if not press then
        return
    end
    W.middleDown = nil
    if W.middleClickValid(press) then
        W.middleClick()
    end
end

function W.middleClickValid(press)
    local now = W.middleNow()
    if press.at and now and now - press.at > W.MIDDLE_CLICK_TIME then
        return false
    end
    local x, y = W.middleCursor()
    if press.x and press.y and x and y then
        local dx, dy = x - press.x, y - press.y
        if dx * dx + dy * dy > W.MIDDLE_MOVE_MAX * W.MIDDLE_MOVE_MAX then
            return false
        end
    end
    return true
end

function W.hasFoci()
    return type(GetMouseFoci) == "function"
end

function W.focusFrames()
    local list = {}
    if W.hasFoci() then
        local foci = W.pcallValue(GetMouseFoci)
        if type(foci) == "table" and not W.isSecretTable(foci) then
            for index = 1, #foci do
                list[#list + 1] = foci[index]
            end
        end
    elseif type(GetMouseFocus) == "function" then
        list[1] = W.pcallValue(GetMouseFocus)
    end
    return list
end

function W.frameForbidden(frame)
    if type(frame.IsForbidden) ~= "function" then
        return false
    end
    local ok, value = pcall(frame.IsForbidden, frame)
    return not ok or W.isSecret(value) or value == true
end

function W.pinLike(frame)
    if type(rawget(frame, "GetPosition")) == "function" then
        return true
    end
    for index = 1, #W.MIDDLE_PIN_FIELDS do
        local value = frame[W.MIDDLE_PIN_FIELDS[index]]
        if value ~= nil and not W.isSecret(value) then
            return true
        end
    end
    return false
end

function W.interactive(frame)
    local kind = W.stringOrNil(W.call(frame, "GetObjectType"))
    if kind and W.CLICK_TYPES[kind] then
        return true
    end
    return W.call(frame, "GetScript", "OnMouseUp") ~= nil or W.call(frame, "GetScript", "OnMouseDown") ~= nil
        or W.call(frame, "GetScript", "OnClick") ~= nil
end

function W.pinIsArea(pin)
    local canvas = W.canvas()
    if not canvas then
        return false
    end
    local width = W.numberOrNil(W.call(pin, "GetWidth"))
    local height = W.numberOrNil(W.call(pin, "GetHeight"))
    local scale = W.numberOrNil(W.call(pin, "GetEffectiveScale"))
    local canvasWidth = W.numberOrNil(W.call(canvas, "GetWidth"))
    local canvasHeight = W.numberOrNil(W.call(canvas, "GetHeight"))
    local canvasScale = W.numberOrNil(W.call(canvas, "GetEffectiveScale"))
    if not (width and height and scale and canvasWidth and canvasHeight and canvasScale) or canvasWidth <= 0
        or canvasHeight <= 0 then
        return false
    end
    return width * scale >= canvasWidth * canvasScale * W.AREA_SHARE
        or height * scale >= canvasHeight * canvasScale * W.AREA_SHARE
end

function W.ownKind(frame)
    if frame.ownClicks == true then
        return "own"
    end
    local hit = W.sourceHit(frame)
    if hit then
        return "ownpass", hit
    end
    return "foreign", frame
end

function W.blizzardKind(frame)
    if frame.pinTemplate == W.PIN_TEMPLATE then
        return "gamepin", frame
    end
    if W.pinIsArea(frame) then
        return "area"
    end
    return "blizzard", frame
end

function W.focusKind(frame)
    local world = WorldMapFrame
    local container = W.container()
    local canvas = container and container.Child or nil
    for depth = 0, W.SURFACE_DEPTH do
        if type(frame) ~= "table" or W.isSecretTable(frame) or W.frameForbidden(frame) then
            return "ui"
        end
        if rawequal(frame, container) or rawequal(frame, canvas) then
            return "area"
        end
        if rawequal(frame, world) then
            return "ui"
        end
        if frame.mapActive ~= nil then
            return W.ownKind(frame)
        end
        if W.pinLike(frame) then
            return W.blizzardKind(frame)
        end
        if depth == 0 and W.interactive(frame) then
            return "ui"
        end
        frame = W.call(frame, "GetParent")
    end
    return "ui"
end

function W.classify(fromContainer)
    local frames = W.focusFrames()
    local area = false
    for index = 1, #frames do
        local ok, kind, payload = pcall(W.focusKind, frames[index])
        if not ok then
            kind, payload = "ui", nil
        end
        if kind == "area" then
            area = true
        elseif kind ~= "ui" then
            return kind, payload, frames[index]
        elseif not area then
            return "ui", nil, frames[index]
        end
    end
    if area or (#frames == 0 and (fromContainer or W.mouseOver(W.container()))) then
        return "area", nil, frames[1]
    end
    return "nopin", nil, frames[1]
end

function W.surfaceClick(kind, fromContainer)
    local hit, payload, frame = W.classify(fromContainer)
    if hit == "area" then
        local own = W.ownMiddleHit()
        if own then
            hit, payload = "ownpass", own
        end
    end
    if (hit == "area" or hit == "blizzard" or hit == "ownpass") and W.suppressed() then
        hit = "suppressed"
    end
    local mapID = W.mapID()
    local result, label = hit, nil
    if hit == "ownpass" then
        label = payload.title
        result = W.surfaceSet(kind, mapID, W.numberOrNil(payload.x), W.numberOrNil(payload.y), payload.title,
            payload.source)
    elseif hit == "blizzard" then
        label = W.pinLabel(payload)
        local nx, ny = W.pinPosition(payload)
        result = nx and W.surfaceSet(kind, mapID, nx, ny, W.pinTitle(payload), "blizzard") or "nopos"
    elseif hit == "area" then
        label = L.WAY_CLICK_AREA
        local nx, ny = W.cursorOnMap()
        result = nx and W.surfaceSet(kind, mapID, nx, ny, nil, "map") or "nopos"
    else
        label = W.pinLabel(payload or frame)
    end
    W.noteClick(kind, mapID, label, result)
    return result == "set"
end

function W.middleClick()
    return W.surfaceClick("middle")
end

function W.pinLabel(pin)
    if type(pin) ~= "table" or W.isSecretTable(pin) then
        return nil
    end
    local template = W.stringOrNil(pin.pinTemplate) or W.stringOrNil(W.call(pin, "GetName"))
        or W.stringOrNil(W.call(pin, "GetObjectType"))
    local ok, title = pcall(W.pinTitle, pin)
    title = ok and W.stringOrNil(title) or nil
    if template and title then
        return template .. " / " .. title
    end
    return title or template
end

function W.middleMark(point, source)
    if not W.set(point, true) then
        return false
    end
    local title = W.titleOf(W.get())
    W.lastMiddle = { stamp = W.stamp(), title = title, source = source }
    W.say(string.format(L.WAY_MIDDLE_SET, title))
    W.nativeNote()
    return true
end

function W.containerMiddle()
    if not W.middleFresh() then
        return false
    end
    local hit = W.ownMiddleHit()
    if not hit then
        return false
    end
    local mapID = W.mapID()
    local result = W.surfaceSet("middle", mapID, W.numberOrNil(hit.x), W.numberOrNil(hit.y), hit.title, hit.source)
    W.noteClick("middle", mapID, hit.title, result)
    return result == "set"
end

function W.ownPinMark(point, source, kind)
    if kind == "ctrl" then
        return W.set(point)
    end
    return W.middleMark(point, source)
end

function W.ownPinClick(point, source, kind)
    kind = kind == "ctrl" and "ctrl" or "middle"
    local ok, result = pcall(W.ownPinMark, point, source, kind)
    if not ok then
        W.remember(result)
        result = false
    end
    local mapID = type(point) == "table" and W.numberOrNil(point.mapID) or nil
    local title = type(point) == "table" and W.stringOrNil(point.title) or nil
    W.noteClick(kind, mapID, title, result and "set" or "fail")
    return result == true
end

function W.ownPinMiddle(point, source)
    return W.ownPinClick(point, source, "middle")
end

function W.ownPinAtSet(mapID, nx, ny, title, source, kind)
    mapID, nx, ny = W.numberOrNil(mapID), W.numberOrNil(nx), W.numberOrNil(ny)
    local result = W.surfaceSet(kind, mapID, nx, ny, W.stringOrNil(title), source)
    W.noteClick(kind, mapID, W.stringOrNil(title), result)
    return result == "set"
end

function W.ownPinAt(mapID, nx, ny, title, source, kind)
    kind = kind == "ctrl" and "ctrl" or "middle"
    local ok, result = pcall(W.ownPinAtSet, mapID, nx, ny, title, source, kind)
    if not ok then
        W.remember(result)
        return false
    end
    return result
end

function W.middleSourceText(source)
    local text = L["WAY_MIDDLE_SRC_" .. string.upper(tostring(source))]
    return text or tostring(source)
end

function W.middleText()
    local last = W.lastMiddle
    if type(last) ~= "table" then
        return L.WAY_TAKE_NONE
    end
    return string.format(L.WAY_MIDDLE_LAST, last.stamp, last.title or L.WAY_DEFAULT_TITLE,
        W.middleSourceText(last.source))
end

function W.middleEventText()
    local event = W.middleEvent
    if type(event) ~= "table" then
        return L.WAY_TAKE_NONE
    end
    local result = L["WAY_MIDDLE_RES_" .. string.upper(tostring(event.result))] or tostring(event.result)
    return string.format(L.WAY_MIDDLE_EVENT, event.stamp, event.label or L.WAY_TAKE_NONE, result)
end

function W.debugMiddle()
    W.say(string.format(L.WAY_DBG_MIDDLE, W.yesNo(W.hasFoci()), W.middleEventText(), W.middleText()))
end

function W.nativeText(native)
    if type(native) ~= "table" then
        return "-"
    end
    if native.ok then
        return string.format(L.WAY_DBG_NATIVE_OK, tostring(native.map or "-"))
    end
    local reason = L["WAY_NATIVE_REASON_" .. string.upper(tostring(native.reason))] or tostring(native.reason)
    return string.format(L.WAY_DBG_NATIVE_NO, reason)
end

function W.clickText(click)
    local kind = L["WAY_CLICK_KIND_" .. string.upper(tostring(click.kind))] or tostring(click.kind)
    local result = L["WAY_MIDDLE_RES_" .. string.upper(tostring(click.result))] or tostring(click.result)
    return click.stamp or "-", kind, tostring(click.mapID or "-"), click.label or L.WAY_TAKE_NONE, result
end

function W.debugClick()
    local click = W.lastClick
    if type(click) ~= "table" then
        W.say(string.format(L.WAY_DBG_CLICK_NONE, W.nativeText(W.lastNative)))
        return
    end
    local stamp, kind, mapID, label, result = W.clickText(click)
    W.say(string.format(L.WAY_DBG_CLICK, stamp, kind, mapID, label, result, W.nativeText(click.native)))
end

function W.waypointLink()
    if type(C_Map) ~= "table" or type(C_Map.GetUserWaypointHyperlink) ~= "function" then
        return nil
    end
    local link = W.stringOrNil(W.pcallValue(C_Map.GetUserWaypointHyperlink))
    if link and string.find(link, "|H", 1, true) then
        return link
    end
    return nil
end

function W.activeEdit()
    local box
    if type(ChatEdit_GetActiveWindow) == "function" then
        box = W.pcallValue(ChatEdit_GetActiveWindow)
    end
    if box == nil and type(ChatFrameUtil) == "table" and type(ChatFrameUtil.GetActiveWindow) == "function" then
        box = W.pcallValue(ChatFrameUtil.GetActiveWindow)
    end
    if type(box) ~= "table" or W.isSecretTable(box) then
        return nil
    end
    return box
end

function W.copyWindow(text)
    local instanceMaps = ns.instanceMaps
    if type(instanceMaps) ~= "table" or type(instanceMaps.showCopy) ~= "function" then
        return false
    end
    local ok, shown = pcall(instanceMaps.showCopy, text, L.WAY_COPY_TITLE, L.WAY_COPY_HINT)
    return ok and shown == true
end

function W.insertLink(link)
    local box = W.activeEdit()
    if box then
        local text = W.call(box, "GetText")
        if not W.isSecret(text) and type(text) == "string" and string.find(text, link, 1, true) then
            W.lastPinLink = "dup"
            return false
        end
        local done = false
        if type(ChatFrameUtil) == "table" and type(ChatFrameUtil.InsertLink) == "function" then
            done = pcall(ChatFrameUtil.InsertLink, link) == true
        elseif type(ChatEdit_InsertLink) == "function" then
            done = pcall(ChatEdit_InsertLink, link) == true
        end
        if done then
            W.lastPinLink = "insert"
            return true
        end
    end
    if W.copyWindow(link) then
        W.lastPinLink = "copy"
        return true
    end
    W.lastPinLink = "none"
    return false
end

function W.hookMap()
    if W.hooked or type(WorldMapFrame) ~= "table" then
        return
    end
    local container = WorldMapFrame.ScrollContainer
    if type(container) ~= "table" or type(container.HookScript) ~= "function" then
        return
    end
    container:HookScript("OnMouseUp", function(_, button)
        W.containerUpSafe(button)
    end)
    W.hooked = true
end

function W.ensureDriver()
    if W.driver or type(CreateFrame) ~= "function" then
        return
    end
    local driver = CreateFrame("Frame")
    driver:SetScript("OnUpdate", W.onUpdate)
    W.driver = driver
    W.awake = true
    if type(ns.onIdleStep) == "function" then
        ns.onIdleStep(W.idleCheck)
    end
    if type(ns.onMapShow) == "function" then
        ns.onMapShow(W.wake)
    end
end

function W.register()
    if W.registered or type(ns.mapDriverRegister) ~= "function" then
        return
    end
    ns.mapDriverRegister({ name = "waypoints", rebuild = W.mapRebuildSafe, reposition = W.mapReposition,
        hide = W.mapHide, relayer = W.mapRelayer })
    W.registered = true
end

function W.setup()
    W.registerPrefix()
    W.ensureDriver()
    W.register()
    W.hookMap()
    W.floatFixSafe()
end

function W.inCombat()
    if type(InCombatLockdown) ~= "function" then
        return false
    end
    local value = W.pcallValue(InCombatLockdown)
    return not W.isSecret(value) and value == true
end

function W.choiceWanted()
    return W.db() ~= W.EMPTY and W.owner() == nil and W.naowhWaypoints()
end

function W.choiceSchedule()
    if W.choiceScheduled or type(C_Timer) ~= "table" or type(C_Timer.After) ~= "function" then
        return false
    end
    W.choiceScheduled = true
    pcall(C_Timer.After, W.CHOICE_DELAY, W.choiceDueSafe)
    return true
end

function W.choiceDue()
    if not W.choiceWanted() then
        W.choicePending = false
        return false
    end
    if W.inCombat() then
        W.choicePending = true
        return false
    end
    W.choicePending = false
    return W.choiceOpen()
end

function W.choiceDueSafe()
    local ok, err = pcall(W.choiceDue)
    if not ok then
        W.remember(err)
    end
end

function W.choiceButton(parent, text, onClick)
    local ok, button = pcall(CreateFrame, "Button", nil, parent, "UIPanelButtonTemplate")
    if not ok or type(button) ~= "table" then
        button = CreateFrame("Button", nil, parent)
    end
    W.try(button, "SetSize", W.CHOICE_BUTTON, 24)
    W.try(button, "SetText", text)
    button:SetScript("OnClick", function()
        local okClick, err = pcall(onClick)
        if not okClick then
            W.remember(err)
        end
    end)
    return button
end

function W.choiceBuild()
    if W.choiceFrame then
        return W.choiceFrame
    end
    local ok, frame = pcall(CreateFrame, "Frame", W.CHOICE_NAME, UIParent, "BackdropTemplate")
    if not ok or type(frame) ~= "table" then
        frame = CreateFrame("Frame", W.CHOICE_NAME, UIParent)
    end
    W.try(frame, "SetSize", W.CHOICE_WIDTH, W.CHOICE_HEIGHT)
    W.try(frame, "SetPoint", "CENTER", UIParent, "CENTER", 0, 120)
    W.try(frame, "SetFrameStrata", "DIALOG")
    W.try(frame, "SetToplevel", true)
    W.try(frame, "SetClampedToScreen", true)
    W.try(frame, "EnableMouse", true)
    W.try(frame, "SetMovable", true)
    W.try(frame, "RegisterForDrag", "LeftButton")
    frame:SetScript("OnDragStart", function(self)
        W.try(self, "StartMoving")
    end)
    frame:SetScript("OnDragStop", function(self)
        W.try(self, "StopMovingOrSizing")
    end)
    W.try(frame, "SetBackdrop", W.CHOICE_BACKDROP)
    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", frame, "TOP", 0, -20)
    title:SetText(L.WAY_CHOICE_TITLE)
    local text = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    text:SetPoint("TOPLEFT", frame, "TOPLEFT", 26, -50)
    text:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -26, -50)
    W.try(text, "SetJustifyH", "CENTER")
    text:SetText(L.WAY_CHOICE_TEXT)
    frame.title = title
    frame.text = text
    frame.ours = W.choiceButton(frame, L.WAY_CHOICE_BETTERMAPS, function()
        W.choose("bettermaps")
    end)
    frame.ours:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 22, 22)
    frame.naowh = W.choiceButton(frame, L.WAY_CHOICE_NAOWH, function()
        W.choose("naowh")
    end)
    frame.naowh:SetPoint("BOTTOM", frame, "BOTTOM", 0, 22)
    frame.later = W.choiceButton(frame, L.WAY_CHOICE_LATER, W.choiceLater)
    frame.later:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -22, 22)
    W.try(frame, "Hide")
    W.choiceFrame = frame
    return frame
end

function W.choiceOpen()
    local ok, frame = pcall(W.choiceBuild)
    if not ok then
        W.remember(frame)
        return false
    end
    if type(frame) ~= "table" then
        return false
    end
    W.try(frame, "Show")
    W.try(frame, "Raise")
    W.choiceShown = W.choiceShown + 1
    return true
end

function W.choiceClose()
    if W.choiceFrame then
        W.try(W.choiceFrame, "Hide")
    end
end

function W.choiceLater()
    W.choiceClose()
end

function W.choose(owner)
    local db = W.db()
    if db == W.EMPTY or type(owner) ~= "string" or not W.OWNERS[owner] then
        return false
    end
    if W.nativeWas == nil then
        W.nativeWas = W.nativeWanted()
    end
    local naowh = owner == "naowh"
    db.waypointOwner = owner
    db.waypointNative = not naowh
    db.waypointAdopt = not naowh
    W.choiceClose()
    W.settingsChanged()
    W.say(naowh and L.WAY_CHOICE_DONE_NAOWH or L.WAY_CHOICE_DONE_BETTERMAPS)
    return true
end

function W.ownerText()
    local owner = W.owner()
    if owner == "bettermaps" then
        return L.WAY_CHOICE_BETTERMAPS
    elseif owner == "naowh" then
        return L.WAY_CHOICE_NAOWH
    end
    return L.WAY_OWNER_NONE
end

function W.refusedText()
    local refused = W.lastRefused
    if type(refused) ~= "table" then
        return L.WAY_TAKE_NONE
    end
    local kind = L["WAY_REFUSE_" .. string.upper(tostring(refused.kind))]
    return string.format(L.WAY_REFUSED, tostring(refused.owner or "-"), kind, tostring(refused.stamp or "-"))
end

function W.debugForeign()
    W.say(string.format(L.WAY_DBG_FOREIGN, W.nativeWanted() and L.STATE_ON or L.STATE_OFF, W.yesNo(W.nativeSet),
        W.foreignOwner() or L.WAY_FOREIGN_NONE, W.yesNo(W.naowhPinOn()), W.ownerText()))
    W.say(string.format(L.WAY_DBG_REFUSED, W.refusedText()))
end

function W.gameCommand(word)
    local value = type(word) == "string" and not W.isSecret(word) and string.lower(word) or nil
    if value == "an" or value == "on" or value == "ein" then
        W.setNativeOption(true)
    elseif value == "aus" or value == "off" then
        W.setNativeOption(false)
    elseif value ~= nil then
        W.say(L.HELP_WAY_GAME)
        return
    end
    W.say(string.format(L.WAY_NATIVE_STATE, W.nativeWanted() and L.STATE_ON or L.STATE_OFF))
end

function W.parseNumber(text)
    if type(text) ~= "string" then
        return nil
    end
    local value = tonumber((string.gsub(text, ",", ".")))
    return W.numberOrNil(value)
end

function W.stateText()
    local point = W.get()
    if not point then
        return L.WAY_NONE
    end
    local instanceID, px, py = W.playerWorld()
    local view = W.compute(point, instanceID, px, py, W.facing())
    local info
    if view.state == "arrived" then
        info = L.ARROW_ARRIVED
    elseif view.distance then
        info = W.distanceText(view.distance)
    elseif view.state == "other" then
        info = L.ARROW_OTHER_CONTINENT
    else
        info = L.ARROW_NO_DIRECTION
    end
    return string.format(L.WAY_STATE, W.titleOf(point), info)
end

function W.debug()
    if not W.frame then
        pcall(W.ensureFrame)
    end
    local instanceID, px, py, mapID = W.playerWorld()
    if instanceID then
        W.say(string.format(L.WAY_DBG_PLAYER, tostring(mapID), tostring(instanceID),
            string.format("%.1f", px), string.format("%.1f", py)))
    else
        W.say(L.WAY_DBG_PLAYER_NONE)
    end
    local radius, inside, zoom = W.minimapRadius()
    W.say(string.format(L.WAY_DBG_MINIMAP, tostring(zoom or "-"),
        inside and L.WAY_DBG_INSIDE or L.WAY_DBG_OUTSIDE, tostring(radius or "-"),
        W.rotating() and L.STATE_ON or L.STATE_OFF))
    W.say(string.format(L.WAY_DBG_SOURCES, W.sourceText(W.arrowSource), tostring(W.dotSource or "-")))
    W.debugNative(mapID)
    W.debugForeign()
    W.debugOrigin()
    W.debugMiddle()
    W.debugClick()
    W.debugFloat()
    W.debugPing()
    W.debugSound()
    W.debugShare()
    local command = ns.waypointCommand
    if type(command) == "table" and type(command.debugText) == "function" then
        local ok, text = pcall(command.debugText)
        if ok and type(text) == "string" then
            W.say(text)
        end
    end
    W.say(string.format(L.WAY_DBG_ERROR, W.lastError or L.WAY_SOURCE_NONE))
end

function W.yesNo(value)
    if value == nil then
        return "-"
    end
    return value and L.WAY_DBG_YES or L.WAY_DBG_NO
end

function W.debugNative(playerMap)
    local mapID = W.mapID() or playerMap
    local available = W.nativeAvailable()
    local present = "-"
    local allowed = "-"
    if available then
        present = W.yesNo(W.gameWaypoint() ~= nil)
        allowed = W.yesNo(W.canSetOn(mapID))
    end
    W.say(string.format(L.WAY_DBG_NATIVE, present, tostring(mapID or "-"), allowed, W.yesNo(W.superTracked())))
end

function W.originText()
    local point = W.get()
    if not point then
        return "-"
    end
    local game = W.gameWaypoint()
    if not game or not W.near(point, game) then
        return L.WAY_ORIGIN_LOCAL
    end
    if point.native == true then
        return L.WAY_ORIGIN_OWN
    end
    return L.WAY_ORIGIN_GAME
end

function W.pinHookText()
    if W.pinHook == "mixin" then
        return L.WAY_PINHOOK_MIXIN
    elseif W.pinHook == "pin" then
        return string.format(L.WAY_PINHOOK_PIN, W.pinHookCount)
    end
    return L.WAY_PINHOOK_NONE
end

function W.takeText()
    local take = W.lastTake
    if type(take) ~= "table" then
        return L.WAY_TAKE_NONE
    end
    if take.kind == "clear" then
        return string.format(L.WAY_TAKE_CLEAR, take.stamp)
    end
    return string.format(L.WAY_TAKE_SET, take.stamp, take.title or L.WAY_DEFAULT_TITLE)
end

function W.debugOrigin()
    W.say(string.format(L.WAY_DBG_ORIGIN, W.originText(), W.pinHookText(), W.takeText()))
end

function W.floatModeText()
    if W.floatMode == "poll" then
        return L.WAY_FLOAT_MODE_POLL
    end
    return L.WAY_FLOAT_MODE_NONE
end

function W.debugFloat()
    local frame = SuperTrackedFrame
    local present = type(frame) == "table"
    local navFrame = nil
    local alpha = nil
    if present then
        navFrame = frame.navFrame ~= nil
        alpha = W.numberOrNil(W.call(frame, "GetAlpha"))
    end
    local distance = "-"
    if W.navigation("GetDistance") then
        local value = W.navDistance()
        distance = value and string.format("%.1f", value) or "?"
    end
    W.say(string.format(L.WAY_DBG_FLOAT, W.floatEnabled() and L.STATE_ON or L.STATE_OFF, W.yesNo(present),
        W.floatModeText(), W.yesNo(navFrame), distance, alpha and string.format("%.2f", alpha) or "-",
        W.yesNo(W.floatForced)))
end

function W.debugSound()
    local setKey = W.soundKey(W.SOUND_SET)
    local clearKey = W.soundKey(W.SOUND_CLEAR)
    W.say(string.format(L.WAY_DBG_SOUND, W.soundEnabled() and L.STATE_ON or L.STATE_OFF,
        setKey or "-", clearKey or "-", W.lastSound or "-"))
end

function W.bool(fn, ...)
    if type(fn) ~= "function" then
        return false
    end
    local ok, value = pcall(fn, ...)
    if not ok or W.isSecret(value) then
        return false
    end
    return value and true or false
end

function W.now()
    return W.numberOrNil(W.pcallValue(GetTime)) or W.numberOrNil(W.pcallValue(time)) or 0
end

function W.stamp()
    local value = W.numberOrNil(W.pcallValue(time))
    if not value or type(date) ~= "function" then
        return "-"
    end
    return W.stringOrNil(W.pcallValue(date, "%H:%M:%S", value)) or "-"
end

function W.strip(name)
    if type(ns.stripOwnRealm) == "function" then
        local ok, result = pcall(ns.stripOwnRealm, name)
        if ok and not W.isSecret(result) and type(result) == "string" then
            return result
        end
    end
    return name
end

function W.playerName()
    local name = W.stringOrNil(W.pcallValue(UnitName, "player"))
    if not name then
        return nil
    end
    return W.strip(name)
end

function W.groupChannel()
    if not W.bool(IsInGroup) then
        return nil
    end
    local instance = LE_PARTY_CATEGORY_INSTANCE
    if not W.isSecret(instance) and type(instance) == "number" and W.bool(IsInGroup, instance) then
        return "INSTANCE_CHAT"
    end
    if W.bool(IsInRaid) then
        return "RAID"
    end
    return "PARTY"
end

function W.channelName(channel)
    if channel == "INSTANCE_CHAT" then
        return L.WAY_CHANNEL_INSTANCE
    elseif channel == "RAID" then
        return L.WAY_CHANNEL_RAID
    elseif channel == "PARTY" then
        return L.WAY_CHANNEL_PARTY
    end
    return "-"
end

function W.chatLocked()
    if type(C_ChatInfo) ~= "table" or type(C_ChatInfo.InChatMessagingLockdown) ~= "function" then
        return false
    end
    local ok, value = pcall(C_ChatInfo.InChatMessagingLockdown)
    if not ok then
        return false
    end
    if W.isSecret(value) then
        return true
    end
    return value and true or false
end

function W.registerPrefix()
    if W.prefixTried then
        return W.prefixOK
    end
    W.prefixTried = true
    if type(C_ChatInfo) ~= "table" or type(C_ChatInfo.RegisterAddonMessagePrefix) ~= "function" then
        W.prefixOK = false
        return false
    end
    local ok, result = pcall(C_ChatInfo.RegisterAddonMessagePrefix, W.SHARE_PREFIX)
    if not ok or W.isSecret(result) then
        W.prefixOK = false
        return false
    end
    W.prefixOK = result == nil or result == true or result == 0 or result == 1
    return W.prefixOK
end

function W.cleanTitle(text)
    text = W.stringOrNil(text)
    if not text then
        return ""
    end
    text = string.gsub(text, "|c%x%x%x%x%x%x%x%x", "")
    text = string.gsub(text, "|r", "")
    text = string.gsub(text, "|H.-|h", "")
    text = string.gsub(text, "|T.-|t", "")
    text = string.gsub(text, "|A.-|a", "")
    text = string.gsub(text, "|", "")
    text = string.gsub(text, "[%[%];]", "")
    text = string.gsub(text, "%s+", " ")
    return string.match(text, "^%s*(.-)%s*$") or ""
end

function W.trimText(text, limit)
    local count, cut = 0, nil
    for start in string.gmatch(text, "()[^\128-\191]") do
        count = count + 1
        if count > limit then
            cut = start
            break
        end
    end
    if cut then
        text = string.sub(text, 1, cut - 1)
    end
    return text
end

function W.fitBytes(text, limit)
    if string.len(text) <= limit then
        return text
    end
    local cut = limit + 1
    while cut > 1 do
        local byte = string.byte(text, cut)
        if not byte or byte < 128 or byte > 191 then
            break
        end
        cut = cut - 1
    end
    return string.sub(text, 1, cut - 1)
end

function W.shareTitle(text)
    local title = W.fitBytes(W.trimText(W.cleanTitle(text), W.SHARE_TITLE_MAX), W.SHARE_TITLE_BYTES)
    if title == "" then
        title = L.WAY_DEFAULT_TITLE
    end
    return title
end

function W.inside(value)
    return value ~= nil and value >= 0 and value <= 1
end

function W.shareCoords(point)
    local game = W.gameWaypoint()
    if game and W.near(point, game) and W.inside(game.mx) and W.inside(game.my) then
        return game.mapID, game.mx, game.my
    end
    if not point.mapID then
        return nil
    end
    local mapID, mx, my = W.mapPos(point.i, point.x, point.y, point.mapID)
    if not mapID or not W.inside(mx) or not W.inside(my) then
        return nil
    end
    return mapID, mx, my
end

function W.gameLink(mapID)
    if type(C_Map) ~= "table" or type(C_Map.GetUserWaypointHyperlink) ~= "function" then
        return nil
    end
    local game = W.gameWaypoint()
    if not game or game.mapID ~= mapID then
        return nil
    end
    local link = W.stringOrNil(W.pcallValue(C_Map.GetUserWaypointHyperlink))
    if link and string.find(link, "|Hworldmap:", 1, true) then
        return link
    end
    return nil
end

function W.linkCoord(value)
    return math.max(0, math.min(10000, math.floor(value * 10000 + 0.5)))
end

function W.shareMessage(mapID, mx, my, title)
    local link = W.gameLink(mapID)
    if link then
        return link .. " " .. title, "game"
    end
    local label = W.stringOrNil(MAP_PIN_HYPERLINK)
    local kind = "global"
    if not label then
        label = W.trimText(W.cleanTitle(string.format(L.WAY_LINK_TITLE, title)), W.SHARE_TITLE_MAX)
        kind = "own"
    end
    link = string.format(W.LINK_FORMAT, mapID, W.linkCoord(mx), W.linkCoord(my), label)
    if kind == "own" then
        return link, kind
    end
    return link .. " " .. title, kind
end

function W.sendChat(text, channel)
    local send
    if type(C_ChatInfo) == "table" and type(C_ChatInfo.SendChatMessage) == "function" then
        send = C_ChatInfo.SendChatMessage
    elseif type(SendChatMessage) == "function" then
        send = SendChatMessage
    end
    if not send then
        return false
    end
    local ok, err = pcall(send, text, channel)
    if not ok then
        W.remember(err)
    end
    return ok
end

function W.sendAddon(text, channel)
    if not W.registerPrefix() then
        return false
    end
    if type(C_ChatInfo) ~= "table" or type(C_ChatInfo.SendAddonMessage) ~= "function" then
        return false
    end
    local ok, result = pcall(C_ChatInfo.SendAddonMessage, W.SHARE_PREFIX, text, channel)
    if not ok then
        W.remember(result)
        return false
    end
    if W.isSecret(result) then
        return true
    end
    return result == nil or result == true or result == 0
end

function W.share(point, manual)
    local channel = W.groupChannel()
    if not channel then
        if manual then
            W.say(L.WAY_SHARE_NO_GROUP)
        end
        return false
    end
    if W.chatLocked() then
        W.say(L.WAY_SHARE_LOCKED)
        return false
    end
    local now = W.now()
    if not manual and W.lastShare and now - W.lastShare.clock < W.SHARE_GAP then
        W.say(L.WAY_SHARE_WAIT)
        return false
    end
    local mapID, mx, my = W.shareCoords(point)
    if not mapID then
        W.say(L.WAY_SHARE_NO_MAP)
        return false
    end
    local title = W.shareTitle(W.titleOf(point))
    local text, kind = W.shareMessage(mapID, mx, my, title)
    local chatOK = W.sendChat(text, channel)
    local payload = string.format(W.ADDON_FORMAT, mapID, mx, my, title)
    local addonOK = string.len(payload) <= W.SHARE_MAX_BYTES and W.sendAddon(payload, channel)
    W.lastShare = { clock = now, stamp = W.stamp(), channel = channel, kind = kind,
        chat = chatOK, addon = addonOK and true or false }
    if chatOK or addonOK then
        W.say(string.format(L.WAY_SHARED, W.channelName(channel)))
        return true
    end
    W.say(L.WAY_SHARE_FAILED)
    return false
end

function W.shareSafe(point, manual)
    local ok, result = pcall(W.share, point, manual)
    if not ok then
        W.remember(result)
        return false
    end
    return result
end

function W.shareNow()
    local point = W.get()
    if not point then
        W.say(L.WAY_NONE)
        return false
    end
    return W.shareSafe(point, true)
end

function W.fraction(text)
    if type(text) ~= "string" or not string.match(text, "^%d+%.?%d*$") then
        return nil
    end
    local value = W.numberOrNil(tonumber(text))
    if not W.inside(value) then
        return nil
    end
    return value
end

function W.adoptAllowed(name, now)
    local last = W.adoptTimes[name]
    if last and now - last < W.ADOPT_GAP then
        return false
    end
    if not last then
        if W.adoptCount >= W.ADOPT_KEEP then
            W.adoptTimes = {}
            W.adoptCount = 0
        end
        W.adoptCount = W.adoptCount + 1
    end
    W.adoptTimes[name] = now
    return true
end

function W.receive(prefix, text, channel, sender)
    if W.isSecret(prefix) or W.isSecret(text) or W.isSecret(channel) or W.isSecret(sender) then
        return false
    end
    if prefix ~= W.SHARE_PREFIX or type(channel) ~= "string" or not W.SHARE_CHANNELS[channel] then
        return false
    end
    if type(text) ~= "string" or text == "" or string.len(text) > W.SHARE_MAX_BYTES then
        return false
    end
    if type(sender) ~= "string" or sender == "" then
        return false
    end
    local name = W.strip(sender)
    if type(name) ~= "string" or name == "" or name == W.playerName() then
        return false
    end
    if not W.db().waypointAdopt then
        return false
    end
    local mapText, xText, yText, titleText = string.match(text, "^1;(%d+);([^;]+);([^;]+);(.*)$")
    local mapID = W.numberOrNil(tonumber(mapText or ""))
    local x, y = W.fraction(xText), W.fraction(yText)
    if not mapID or mapID <= 0 or mapID ~= math.floor(mapID) or not x or not y then
        return false
    end
    local instanceID, wx, wy = W.worldPos(mapID, x, y)
    if not instanceID then
        return false
    end
    if not W.adoptAllowed(name, W.now()) then
        return false
    end
    local title = W.shareTitle(titleText)
    local replaced = W.get() ~= nil
    local fromClass = W.unitClass(sender) or W.unitClass(name)
    if not W.set({ i = instanceID, x = wx, y = wy, title = title, mapID = mapID, from = name,
        fromClass = fromClass }, true, true) then
        return false
    end
    W.lastAdopt = { name = name, stamp = W.stamp(), title = title }
    W.say(string.format(L.WAY_ADOPTED, name, title))
    if replaced then
        W.say(L.WAY_ADOPT_REPLACED)
    end
    return true
end

function W.debugShare()
    local db = W.db()
    W.say(string.format(L.WAY_DBG_SHARE, db.waypointShare and L.STATE_ON or L.STATE_OFF,
        db.waypointAdopt and L.STATE_ON or L.STATE_OFF, W.channelName(W.groupChannel())))
    local last = W.lastShare
    if last then
        W.say(string.format(L.WAY_DBG_SHARE_LAST, last.stamp, W.channelName(last.channel),
            L["WAY_LINK_KIND_" .. string.upper(last.kind)], W.yesNo(last.chat), W.yesNo(last.addon)))
    else
        W.say(L.WAY_DBG_SHARE_LAST_NONE)
    end
    local got = W.lastAdopt
    if got then
        W.say(string.format(L.WAY_DBG_SHARE_RECV, got.name, got.stamp, got.title))
    else
        W.say(L.WAY_DBG_SHARE_RECV_NONE)
    end
end

function W.coordClean(text)
    if type(text) ~= "string" or W.isSecret(text) then
        return nil, false
    end
    text = string.gsub(text, "[%(%)%[%]]", "")
    local separated = false
    if string.sub(text, -1) == "," then
        text = string.sub(text, 1, -2)
        separated = true
    end
    local lead = string.sub(text, 1, 1)
    if lead == "," or lead == "/" then
        text = string.sub(text, 2)
    end
    return text, separated
end

function W.coordStart(text)
    local clean = W.coordClean(text)
    if not clean then
        return false
    end
    return string.find(clean, "^%d") ~= nil or string.find(clean, "^%.%d") ~= nil
end

function W.coordNext(words, index)
    while words[index] ~= nil do
        local clean, separated = W.coordClean(words[index])
        if clean and clean ~= "" then
            return clean, index, separated
        end
        index = index + 1
    end
    return nil, index, false
end

function W.parseCoords(words)
    local first
    for index = 1, #words do
        if W.coordStart(words[index]) then
            first = index
            break
        end
    end
    if not first then
        return nil
    end
    local zone
    if first > 1 then
        zone = table.concat(words, " ", 1, first - 1)
        if not string.find(zone, "[^%s%(%)%[%],/]") then
            zone = nil
        end
    end
    local token, at, separated = W.coordNext(words, first)
    local x, y, rest
    local slashAt = string.find(token, "/", 1, true)
    if slashAt then
        x = W.parseNumber(string.sub(token, 1, slashAt - 1))
        local tail = string.sub(token, slashAt + 1)
        if tail ~= "" then
            y = W.parseNumber(tail)
            rest = at + 1
        else
            local second, secondAt = W.coordNext(words, at + 1)
            y = W.parseNumber(second)
            rest = secondAt + 1
        end
    else
        local left, right = string.match(token, "^([^,]+),([^,]+)$")
        local second, secondAt = W.coordNext(words, at + 1)
        if left and (separated or not W.parseNumber(second)) then
            x, y = W.parseNumber(left), W.parseNumber(right)
            rest = at + 1
        else
            x, y = W.parseNumber(token), W.parseNumber(second)
            rest = secondAt + 1
        end
    end
    if not x or not y then
        return nil
    end
    while words[rest] ~= nil and W.coordClean(words[rest]) == "" do
        rest = rest + 1
    end
    local title
    if words[rest] ~= nil then
        title = W.trimText(W.cleanTitle(table.concat(words, " ", rest)), W.SHARE_TITLE_MAX)
        if title == "" then
            title = nil
        end
    end
    return x, y, zone, title
end

function W.zoneKey(text)
    if type(text) ~= "string" or W.isSecret(text) then
        return nil
    end
    text = string.gsub(text, "\195[\128-\191]", W.FOLD)
    text = string.lower(text)
    text = string.gsub(text, "[%s%p]", "")
    if text == "" then
        return nil
    end
    return text
end

function W.zoneAdd(info)
    if type(info) ~= "table" or W.isSecretTable(info) then
        return nil, nil
    end
    local mapID = W.numberOrNil(info.mapID)
    local mapType = W.numberOrNil(info.mapType)
    if not mapID or (mapType ~= W.ZONE_TYPE and mapType ~= W.CONTINENT_TYPE) then
        return mapID, mapType
    end
    local key = W.zoneKey(W.stringOrNil(info.name))
    if not key then
        return mapID, mapType
    end
    local known = W.zoneMaps[key]
    if mapType == W.ZONE_TYPE then
        W.zoneCount = W.zoneCount + 1
    end
    if not known then
        W.zoneKeys[#W.zoneKeys + 1] = key
        W.zoneMaps[key] = mapID
        W.zoneTypes[key] = mapType
    elseif W.zoneTypes[key] ~= W.ZONE_TYPE and mapType == W.ZONE_TYPE then
        W.zoneMaps[key] = mapID
        W.zoneTypes[key] = mapType
    end
    return mapID, mapType
end

function W.zoneChildren(mapID, all)
    local list = W.pcallValue(C_Map.GetMapChildrenInfo, mapID, nil, all)
    if type(list) ~= "table" or W.isSecretTable(list) then
        return nil
    end
    return list
end

function W.zoneWalk(mapID, depth, seen)
    if depth > W.ZONE_DEPTH or seen[mapID] then
        return
    end
    seen[mapID] = true
    local list = W.zoneChildren(mapID, false)
    if not list then
        return
    end
    for index = 1, #list do
        local childID, childType = W.zoneAdd(list[index])
        if childID and childType and childType <= W.ZONE_TYPE then
            W.zoneWalk(childID, depth + 1, seen)
        end
    end
end

function W.zoneTypesFromEnum()
    if type(Enum) == "table" and type(Enum.UIMapType) == "table" and not W.isSecretTable(Enum.UIMapType) then
        W.ZONE_TYPE = W.numberOrNil(Enum.UIMapType.Zone) or W.ZONE_TYPE
        W.CONTINENT_TYPE = W.numberOrNil(Enum.UIMapType.Continent) or W.CONTINENT_TYPE
    end
end

function W.zoneIndex()
    if W.zoneKeys then
        return #W.zoneKeys > 0
    end
    if type(C_Map) ~= "table" or type(C_Map.GetMapChildrenInfo) ~= "function" then
        return false
    end
    W.zoneTypesFromEnum()
    W.zoneKeys, W.zoneMaps, W.zoneTypes = {}, {}, {}
    W.zoneCount = 0
    for index = 1, #W.ZONE_ROOTS do
        local list = W.zoneChildren(W.ZONE_ROOTS[index], true)
        if list then
            for item = 1, #list do
                W.zoneAdd(list[item])
            end
        end
    end
    if W.zoneCount == 0 then
        local seen = {}
        for index = 1, #W.ZONE_ROOTS do
            W.zoneWalk(W.ZONE_ROOTS[index], 1, seen)
        end
    end
    return #W.zoneKeys > 0
end

function W.findZone(text)
    local key = W.zoneKey(text)
    if not key then
        return nil
    end
    local exact = W.zoneMaps[key]
    if exact then
        return exact
    end
    local best, bestLength
    local length = string.len(key)
    for index = 1, #W.zoneKeys do
        local candidate = W.zoneKeys[index]
        if string.sub(candidate, 1, length) == key then
            local candidateLength = string.len(candidate)
            if not bestLength or candidateLength < bestLength then
                best, bestLength = W.zoneMaps[candidate], candidateLength
            end
        end
    end
    return best
end

function W.playerMap()
    if type(C_Map) ~= "table" or type(C_Map.GetBestMapForUnit) ~= "function" then
        return nil
    end
    return W.numberOrNil(W.pcallValue(C_Map.GetBestMapForUnit, "player"))
end

function W.zoneLookup(zone)
    local ok, ready = pcall(W.zoneIndex)
    if not ok then
        W.remember(ready)
        return nil, false
    end
    if not ready then
        return nil, false
    end
    local found, mapID = pcall(W.findZone, zone)
    if not found then
        W.remember(mapID)
        return nil, false
    end
    return mapID, true
end

function W.arrowOn()
    local db = W.db()
    if db == W.EMPTY or db.arrow then
        return
    end
    db.arrow = true
    local ok, err = pcall(W.settingsChanged)
    if not ok then
        W.remember(err)
    end
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, "BMAPS_ARROW")
    end
    if not W.arrowNoted then
        W.arrowNoted = true
        W.say(L.WAY_ARROW_ENABLED)
    end
end

function W.coordCommand(words)
    local x, y, zone, title = W.parseCoords(words)
    if not x or not y or x < 0 or x > 100 or y < 0 or y > 100 then
        W.say(L.WAY_INVALID)
        return false
    end
    local mapID
    if zone then
        local found, available = W.zoneLookup(zone)
        if available and not found then
            W.say(string.format(L.WAY_ZONE_UNKNOWN, W.cleanTitle(zone)))
            return false
        end
        mapID = found
    end
    mapID = mapID or W.playerMap()
    local instanceID, wx, wy = W.worldPos(mapID, x / 100, y / 100)
    if not instanceID then
        W.say(L.WAY_NO_MAP)
        return false
    end
    if not title then
        local zoneTitle = W.zoneName(mapID, x / 100, y / 100) or L.WAY_DEFAULT_TITLE
        title = string.format(L.WAY_COORD_TITLE, zoneTitle, x, y)
    end
    if not W.set({ i = instanceID, x = wx, y = wy, title = title, mapID = mapID }) then
        return false
    end
    W.arrowOn()
    return true
end

function W.command(words)
    if type(words) ~= "table" then
        words = {}
    end
    local first = type(words[1]) == "string" and string.lower(words[1]) or nil
    if not first then
        W.say(W.stateText())
        return
    end
    if first == "clear" or first == "off" or first == "reset" then
        W.clear()
        return
    end
    if first == "debug" then
        W.debug()
        return
    end
    if first == "share" or first == "teilen" then
        W.shareNow()
        return
    end
    if first == "spiel" or first == "game" then
        W.gameCommand(words[2])
        return
    end
    if first == "wahl" or first == "choose" or first == "choice" then
        W.choiceOpen()
        return
    end
    W.coordCommand(words)
end

function W.onEvent(event, ...)
    if W.isSecret(event) or type(event) ~= "string" then
        return
    end
    if event == "CHAT_MSG_ADDON" then
        W.receive(...)
        W.wake()
        return
    end
    W.wake()
    if event == "USER_WAYPOINT_UPDATED" then
        W.onWaypointUpdated()
        return
    end
    if event == "PLAYER_REGEN_ENABLED" then
        if W.choicePending then
            W.choiceDue()
        end
        return
    end
    if event == "PLAYER_LOGIN" then
        W.choiceSchedule()
    end
    if event == "ADDON_LOADED" then
        local name = ...
        if not W.isSecret(name) and name == ADDON then
            W.ready = true
        end
        W.floatFixSafe()
        if W.isSecret(name) or (name ~= ADDON and name ~= "Blizzard_WorldMap") then
            return
        end
    else
        W.ready = true
    end
    W.setup()
    if event == "PLAYER_ENTERING_WORLD" then
        if W.nativeWas == nil then
            W.nativeWas = W.nativeWanted()
        end
        W.syncNative(true)
        W.retrack()
        return
    end
    W.refresh()
end

pcall(W.setup)

pcall(function()
    local events = CreateFrame("Frame")
    events:SetScript("OnEvent", function(_, event, ...)
        local ok, err = pcall(W.onEvent, event, ...)
        if not ok then
            W.remember(err)
        end
    end)
    for _, name in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "USER_WAYPOINT_UPDATED",
        "CHAT_MSG_ADDON", "PLAYER_REGEN_ENABLED" }) do
        pcall(events.RegisterEvent, events, name)
    end
    W.eventFrame = events
end)
