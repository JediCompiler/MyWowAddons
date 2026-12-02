local ADDON, ns = ...
local L = ns.L

local C = {}
C.GAMEPAD_PARTS = {
    terrain = { key = "gamepadTerrain", default = true },
}
ns.core = C

local PREFIX = "|cff4fc3f7BetterMaps|r: "

C.VERSION = "1.2.0"
C.LAYOUT_VERSION = 1
C.GUILDATLAS = "GuildAtlas"
C.GUILDATLAS_MAPLESS = "4.11.0"
C.CATEGORY = "BetterMaps"
C.MINIMAP_NAME = "BetterMaps"
C.MINIMAP_ICON = "Interface\\Icons\\INV_Misc_Map_01"
C.VERSION_PREFIX = "BMAPVER"
C.VERSION_MAX_BYTES = 40
C.LOGIN_DELAY = 10
C.GROUP_GAP = 60
C.WHISPER_GAP = 300
C.failures = 0
C.lastError = nil

local defaults = {
    flight = true,
    flightAll = false,
    flightSize = 20,
    flightTimer = true,
    flightTimerLock = false,
    flightTimerNotice = true,
    flightTimerPos = {},
    mapZoom = 3,
    zoomKeep = true,
    zoneJump = true,
    wheelZoom = true,
    wheelStep = 2,
    wheelSmooth = true,
    gamepadSafe = true,
    gamepadForce = false,
    gamepadTerrain = true,
    gamepadUsedLast = false,
    zoneInfo = true,
    autoSwitch = true,
    mapResize = true,
    mapScale = 100,
    blackoutClear = true,
    locateButton = true,
    locateFollow = false,
    playerArrowSize = 100,
    playerArrowColor = "default",
    terrain = "zoom",
    terrainBefore = "zoom",
    terrainBackdrop = 100,
    terrainAlpha = 100,
    terrainPreloadMode = "near",
    terrainCache = true,
    labelZones = true,
    labelSubs = true,
    labelLevels = true,
    labelZoneScale = 100,
    labelSubScale = 100,
    labelZoomShrink = 50,
    outlines = false,
    exploreMode = "show",
    exploreShadeAlpha = 35,
    caves = "inside",
    caveZoom = true,
    caveFlip = false,
    caveFloors = "all",
    caveLabels = true,
    arrow = false,
    arrowAlways = true,
    arrowScale = 1,
    arrowAutoClear = true,
    waypointMinimap = true,
    waypointMap = true,
    waypointShare = true,
    waypointAdopt = true,
    waypointFloat = true,
    waypointSound = true,
    waypointPingLook = true,
    waypointNative = true,
    routeDots = true,
    routeMinimap = true,
    routeSize = 100,
    poiTransports = true,
    poiDungeons = true,
    poiGraveyards = true,
    poiSize = 20,
    graveyardSize = 11,
    instanceNotesAccept = true,
    instanceTerrain = true,
    bossLearn = true,
    bossShare = true,
    instanceAutoOpen = false,
    dungeonInMap = true,
    dungeonJournal = true,
    dungeonMapBossSize = 18,
    dungeonBosses = true,
    dungeonRoom = true,
    instanceAutoClose = true,
    questLearn = true,
    questShare = true,
    poiQuests = false,
    questMarkersInstance = false,
    instanceHideOverlays = true,
    bossIconSize = 36,
    passages = true,
    passageSize = 24,
    passageHidden = {},
    errorLogEnabled = true,
    language = "auto",
    startupNotice = true,
    updateNotice = true,
    minimap = true,
    minimapAngle = 195,
    brokerCoords = false,
    brokerZone = false,
    brokerSubzone = false,
    layoutVersion = C.LAYOUT_VERSION,
}
C.defaults = defaults

C.TABLE_KEYS = {
    passageHidden = true,
    flightTimerPos = true,
}

C.ADOPT_SETTINGS = {
    "flight", "flightAll", "flightSize", "flightTimer", "flightTimerLock", "flightTimerNotice", "mapZoom", "zoomKeep", "zoneJump", "wheelZoom", "wheelStep", "wheelSmooth", "autoSwitch", "mapResize", "mapScale", "blackoutClear",
    "locateButton", "locateFollow", "playerArrowSize", "playerArrowColor", "terrain",
    "terrainBackdrop",
    "terrainAlpha", "terrainBefore", "terrainPreloadMode", "terrainCache", "labelZones", "labelSubs", "labelLevels", "labelZoneScale", "labelSubScale",
    "labelZoomShrink", "outlines", "exploreMode", "exploreShadeAlpha", "caves", "caveZoom", "caveFlip", "caveFloors", "arrow", "arrowAlways", "arrowScale", "arrowAutoClear", "waypointMinimap",
    "waypointShare", "waypointAdopt", "waypointFloat", "waypointSound", "waypointPingLook", "routeDots", "routeMinimap", "routeSize",
    "poiTransports", "poiDungeons", "poiGraveyards", "poiSize", "graveyardSize", "instanceNotesAccept", "instanceTerrain",
    "passages", "passageSize", "passageHidden", "errorLogEnabled", "language", "startupNotice",
    "updateNotice", "brokerCoords", "brokerZone", "brokerSubzone",
}
C.ADOPT_DATA = { "waypoint", "arrowPos", "instanceNotes", "bossPositions", "instanceWindow" }
C.ADOPT_CHAR = { "flightKnown", "flightKnownNames", "flightSynced" }
C.ARROW_LAYOUT = 5
C.ARROW_KEYS = { arrow = true, arrowAlways = true }

C.PRELOAD_MODES = { off = true, near = true, all = true }
C.PRELOAD_MIGRATION = "preloadMigrated136"

C.PLAYER_ARROW_COLORS = {
    default = true, white = true, yellow = true, orange = true, red = true, green = true, cyan = true, pink = true,
}

C.HUB_PAGES = {
    start = true, map = true, waypoints = true, points = true, passages = true, instances = true,
    settings = true,
}

local function freshDefault(key, value)
    if C.TABLE_KEYS[key] then
        return {}
    end
    return value
end

local db = {}
for key, value in pairs(defaults) do
    db[key] = freshDefault(key, value)
end
C.db = db

ns.getDB = function()
    return db
end

local function say(text)
    print(PREFIX .. text)
    if type(ns.errorLog) == "table" and type(ns.errorLog.collect) == "function" then
        pcall(ns.errorLog.collect, text)
    end
end
C.say = say
ns.say = say

local function isSecret(value)
    if issecretvalue and issecretvalue(value) then
        return true
    end
    return false
end

local function isSecretTable(value)
    if issecrettable and issecrettable(value) then
        return true
    end
    return false
end
C.isSecret = isSecret
C.isSecretTable = isSecretTable
ns.isSecret = isSecret
ns.isSecretTable = isSecretTable

local function pcallValue(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, value = pcall(fn, ...)
    if ok then
        return value
    end
    return nil
end
C.pcallValue = pcallValue
ns.pcallValue = pcallValue

local function numberOrNil(value)
    if isSecret(value) or type(value) ~= "number" then
        return nil
    end
    return value
end
C.numberOrNil = numberOrNil
ns.numberOrNil = numberOrNil

local function frameIsShown(frame)
    if type(frame) ~= "table" then
        return false
    end
    if type(frame.IsShown) ~= "function" then
        return false
    end
    local ok, shown = pcall(frame.IsShown, frame)
    if ok and shown then
        return true
    end
    return false
end
C.frameIsShown = frameIsShown

local function inCombat()
    if type(InCombatLockdown) ~= "function" then
        return false
    end
    local value = pcallValue(InCombatLockdown)
    if isSecret(value) then
        return true
    end
    if value then
        return true
    end
    return false
end
C.inCombat = inCombat
ns.inCombat = inCombat

function ns.gamepadSupport()
    if type(C_GamePad) ~= "table" or type(C_GamePad.IsEnabled) ~= "function" then
        return false
    end
    local ok, value = pcall(C_GamePad.IsEnabled)
    if not ok or isSecret(value) then
        return false
    end
    return value == true
end

local gamepadUsedSession = false
local gamepadUsedBy = nil
local gamepadUsedBefore = false
local gamepadSessionStarted = false
local gamepadLoginSeen = false
local gamepadNoticeShown = false

local function gamepadSignal(fn, arg)
    if type(fn) ~= "function" then
        return false
    end
    local ok, value
    if arg == nil then
        ok, value = pcall(fn)
    else
        ok, value = pcall(fn, arg)
    end
    if not ok or isSecret(value) then
        return false
    end
    return value == true
end

function C.gamepadSessionStart()
    if gamepadSessionStarted then
        return
    end
    gamepadSessionStarted = true
    local last = db.gamepadUsedLast
    gamepadUsedBefore = not isSecret(last) and last == true
    db.gamepadUsedLast = gamepadUsedSession
end

function C.markGamepadUsed(reason)
    if gamepadUsedSession then
        return
    end
    gamepadUsedSession = true
    if type(reason) == "string" and not isSecret(reason) then
        gamepadUsedBy = reason
    end
    db.gamepadUsedLast = true
    if gamepadLoginSeen and not gamepadUsedBefore then
        pcall(C.gamepadNotice, true)
    end
end

function C.gamepadUsedState()
    if gamepadUsedSession then
        return "session"
    end
    if gamepadUsedBefore then
        return "last"
    end
    return nil
end

function C.gamepadUsedReason()
    return gamepadUsedBy
end

function C.gamepadDevices()
    if type(C_GamePad) ~= "table" or type(C_GamePad.GetAllDeviceIDs) ~= "function" then
        return 0
    end
    local ok, list = pcall(C_GamePad.GetAllDeviceIDs)
    if not ok or type(list) ~= "table" or isSecretTable(list) then
        return 0
    end
    local count = 0
    for _ in pairs(list) do
        count = count + 1
    end
    return count
end

function C.gamepadUIState()
    local frame = rawget(_G, "GamepadMainActionBarFrame")
    if type(frame) ~= "table" or isSecretTable(frame) or type(frame.IsVisible) ~= "function" then
        return nil
    end
    local ok, value = pcall(frame.IsVisible, frame)
    if not ok or isSecret(value) then
        return nil
    end
    return value == true
end

local gamepadUISeen = false
local mapWatch = { shown = false, show = {}, hide = {} }

local function mapWatchRun(list)
    for index = 1, #list do
        local ok, err = pcall(list[index])
        if not ok and type(C.fail) == "function" then
            pcall(C.fail, "MapWatch", err)
        end
    end
end

function ns.onMapShow(fn)
    if type(fn) == "function" then
        mapWatch.show[#mapWatch.show + 1] = fn
    end
end

function ns.onMapHide(fn)
    if type(fn) == "function" then
        mapWatch.hide[#mapWatch.hide + 1] = fn
    end
end

function ns.mapWatchShown()
    return mapWatch.shown == true
end

function ns.mapWatchFire(shown)
    mapWatch.shown = shown and true or false
    if mapWatch.shown then
        mapWatchRun(mapWatch.show)
    else
        mapWatchRun(mapWatch.hide)
    end
end

local overlayState = { suppressed = false, reason = nil, reasons = {}, callbacks = {} }
C.OVERLAY_ORDER = { "dungeon", "instance" }

function ns.overlaysSuppressed()
    return overlayState.suppressed == true
end

function ns.overlaysReason()
    return overlayState.reason
end

function ns.overlaysSuppressedBy(reason)
    return type(reason) == "string" and overlayState.reasons[reason] == true
end

function ns.overlaysReasons()
    local list = {}
    for index = 1, #C.OVERLAY_ORDER do
        if overlayState.reasons[C.OVERLAY_ORDER[index]] then
            list[#list + 1] = C.OVERLAY_ORDER[index]
        end
    end
    for reason in pairs(overlayState.reasons) do
        local known = false
        for index = 1, #C.OVERLAY_ORDER do
            if C.OVERLAY_ORDER[index] == reason then
                known = true
            end
        end
        if not known then
            list[#list + 1] = reason
        end
    end
    return list
end

function ns.onOverlaysChanged(fn)
    if type(fn) == "function" then
        overlayState.callbacks[#overlayState.callbacks + 1] = fn
    end
end

function ns.setOverlaysSuppressed(value, reason)
    value = value == true
    local key = type(reason) == "string" and reason or nil
    if value then
        key = key or "other"
        overlayState.reasons[key] = true
        overlayState.reason = key
    elseif key then
        overlayState.reasons[key] = nil
    else
        overlayState.reasons = {}
    end
    if not value then
        overlayState.reason = ns.overlaysReasons()[1]
    end
    local suppressed = next(overlayState.reasons) ~= nil
    if overlayState.suppressed == suppressed then
        return false
    end
    overlayState.suppressed = suppressed
    value = suppressed
    local list = overlayState.callbacks
    for index = 1, #list do
        local ok, err = pcall(list[index], value)
        if not ok and type(C.fail) == "function" then
            pcall(C.fail, "Overlays", err)
        end
    end
    return true
end

local hover = { frames = setmetatable({}, { __mode = "k" }), current = nil }

function ns.hoverRegister(frame, enter, leave)
    if type(frame) == "table" then
        hover.frames[frame] = { enter = enter, leave = leave }
    end
end

local function hoverCall(frame, field)
    local entry = frame and hover.frames[frame]
    local fn = entry and entry[field]
    if type(fn) == "function" then
        local ok, err = pcall(fn, frame)
        if not ok and type(C.fail) == "function" then
            pcall(C.fail, "Hover", err)
        end
    end
end

function ns.hoverFire(frame, entering)
    if entering then
        if hover.current ~= frame then
            hoverCall(hover.current, "leave")
        end
        hover.current = frame
        hoverCall(frame, "enter")
    else
        if hover.current == frame then
            hover.current = nil
        end
        hoverCall(frame, "leave")
    end
end

local function hoverFocus()
    if type(GetMouseFoci) == "function" then
        local ok, foci = pcall(GetMouseFoci)
        if ok and type(foci) == "table" and not isSecretTable(foci) then
            for index = 1, #foci do
                if hover.frames[foci[index]] then
                    return foci[index]
                end
            end
        end
        return nil
    end
    if type(GetMouseFocus) == "function" then
        local ok, frame = pcall(GetMouseFocus)
        if ok and type(frame) == "table" and hover.frames[frame] then
            return frame
        end
    end
    return nil
end

function ns.hoverStep()
    local found = hoverFocus()
    if found == hover.current then
        return
    end
    local old = hover.current
    hover.current = found
    hoverCall(old, "leave")
    hoverCall(found, "enter")
end

function ns.tip()
    if C.tipFrame then
        return C.tipFrame
    end
    if type(CreateFrame) ~= "function" then
        return nil
    end
    local ok, frame = pcall(CreateFrame, "GameTooltip", "BetterMapsTooltip", UIParent, "GameTooltipTemplate")
    if not ok or type(frame) ~= "table" then
        return nil
    end
    pcall(frame.SetFrameStrata, frame, "TOOLTIP")
    C.tipFrame = frame
    return frame
end

function ns.mapTooltipOwner(frame)
    local tip = ns.tip()
    if type(tip) ~= "table" then
        return
    end
    tip:SetOwner(UIParent, "ANCHOR_NONE")
    tip:ClearAllPoints()
    tip:SetPoint("BOTTOMLEFT", frame, "TOPRIGHT", 0, 0)
end

local watchTicks = {}

function ns.onWatchTick(fn, part)
    if type(fn) == "function" then
        watchTicks[#watchTicks + 1] = { fn = fn, part = part }
    end
end

function ns.watchTick()
    for index = 1, #watchTicks do
        local entry = watchTicks[index]
        if not ns.mapQuiet(entry.part) then
            local ok, err = pcall(entry.fn)
            if not ok and type(C.fail) == "function" then
                pcall(C.fail, "MapWatch", err)
            end
        end
    end
end

function ns.mapWatchStep()
    local frame = rawget(_G, "WorldMapFrame")
    if type(frame) ~= "table" or isSecretTable(frame) or type(frame.IsShown) ~= "function" then
        return
    end
    local ok, value = pcall(frame.IsShown, frame)
    if not ok or isSecret(value) then
        return
    end
    local shown = value == true
    if shown ~= mapWatch.shown then
        ns.mapWatchFire(shown)
    end
end

function ns.mapQuiet(part)
    if ns.gamepadSafe() ~= true then
        return false
    end
    local spec = part and C.GAMEPAD_PARTS[part]
    if spec and db[spec.key] == true and not isSecret(db[spec.key]) then
        return false
    end
    return true
end

local function mapQuietStep()
    if ns.mapQuiet() then
        if not mapWatch.quiet then
            mapWatch.quiet = true
            local old = hover.current
            hover.current = nil
            hoverCall(old, "leave")
            if C.tipFrame then
                pcall(C.tipFrame.Hide, C.tipFrame)
            end
            mapWatchRun(mapWatch.hide)
        end
        local frame = rawget(_G, "WorldMapFrame")
        if type(frame) == "table" and type(frame.IsShown) == "function" then
            local ok, value = pcall(frame.IsShown, frame)
            if ok and not isSecret(value) then
                mapWatch.shown = value == true
            end
        end
        return true
    end
    if mapWatch.quiet then
        mapWatch.quiet = false
        if mapWatch.shown then
            mapWatchRun(mapWatch.show)
        end
    end
    return false
end
ns.mapQuietStep = mapQuietStep

C.IDLE_STEP = 0.5
local idle = { since = 0, elapsed = 0, frames = 0, steps = 0, wake = true, tasks = {} }
C.idle = idle

function ns.onIdleStep(fn)
    if type(fn) == "function" then
        idle.tasks[#idle.tasks + 1] = fn
    end
end

function ns.wakeWatcher()
    idle.wake = true
end

local function idleTasks(elapsed)
    local list = idle.tasks
    for index = 1, #list do
        local ok, err = pcall(list[index], elapsed)
        if not ok and type(C.fail) == "function" then
            pcall(C.fail, "MapWatch", err)
        end
    end
end

function C.watchStep()
    local elapsed = idle.elapsed
    idle.elapsed = 0
    idle.steps = idle.steps + 1
    if not C.sentinel then
        C.ensureSentinel()
    end
    if mapQuietStep() then
        ns.watchTick()
        if not ns.mapQuiet("hover") then
            ns.hoverStep()
        elseif hover.current then
            local old = hover.current
            hover.current = nil
            hoverCall(old, "leave")
        end
        idleTasks(elapsed)
        return
    end
    ns.mapWatchStep()
    ns.watchTick()
    ns.hoverStep()
    if not gamepadUISeen and type(C.gamepadUI) == "function" then
        C.gamepadUI()
    end
    idleTasks(elapsed)
end

function C.watchUpdate(_, elapsed)
    idle.frames = idle.frames + 1
    if type(elapsed) == "number" then
        idle.elapsed = idle.elapsed + elapsed
    end
    if not mapWatch.shown and not idle.wake then
        if idle.elapsed < C.IDLE_STEP then
            return
        end
    end
    idle.wake = false
    C.watchStep()
end

function C.sentinelUpdate()
    if mapWatch.shown then
        return
    end
    C.watchStep()
end

function C.ensureSentinel()
    local map = rawget(_G, "WorldMapFrame")
    if C.sentinel or type(map) ~= "table" or isSecretTable(map) or type(CreateFrame) ~= "function" then
        return C.sentinel
    end
    local ok, frame = pcall(CreateFrame, "Frame", nil, map)
    if not ok or type(frame) ~= "table" then
        return nil
    end
    frame:SetScript("OnUpdate", C.sentinelUpdate)
    C.sentinel = frame
    return frame
end

pcall(function()
    local watcher = CreateFrame("Frame")
    watcher:SetScript("OnUpdate", C.watchUpdate)
    mapWatch.frame = watcher
    C.watcher = watcher
end)


function C.gamepadUI()
    if C.gamepadUIState() == true then
        gamepadUISeen = true
    end
    return gamepadUISeen
end
ns.gamepadUIActive = C.gamepadUI

function C.hookGamepadUI()
    C.gamepadUI()
end

function C.gamepadSignals()
    return gamepadSignal(IsGamePadCursorControlEnabled), gamepadSignal(IsGamePadFreelookEnabled),
        gamepadSignal(CanAutoSetGamePadCursorControl, true), gamepadSignal(CanAutoSetGamePadCursorControl, false)
end

function ns.gamepadUsed()
    if not gamepadUsedSession then
        local reason
        if C.gamepadDevices() > 0 then
            reason = "device"
        elseif gamepadSignal(IsGamePadCursorControlEnabled) then
            reason = "cursor"
        elseif gamepadSignal(IsGamePadFreelookEnabled) then
            reason = "freelook"
        elseif gamepadSignal(CanAutoSetGamePadCursorControl, true) then
            reason = "auto-on"
        elseif gamepadSignal(CanAutoSetGamePadCursorControl, false) then
            reason = "auto-off"
        end
        if reason then
            C.markGamepadUsed(reason)
        end
    end
    return gamepadUsedSession or gamepadUsedBefore
end

ns.gamepadEnabled = ns.gamepadUsed

function ns.gamepadCursorPending()
    if type(CanAutoSetGamePadCursorControl) ~= "function" then
        return false
    end
    local ok, value = pcall(CanAutoSetGamePadCursorControl, true)
    if not ok or isSecret(value) then
        return false
    end
    return value == true
end

function ns.gamepadCursorControl()
    if type(IsGamePadCursorControlEnabled) ~= "function" then
        return nil
    end
    local ok, value = pcall(IsGamePadCursorControlEnabled)
    if not ok or isSecret(value) then
        return nil
    end
    return value == true
end

function ns.gamepadSafeSetting()
    local value = db.gamepadSafe
    if isSecret(value) then
        return true
    end
    return value ~= false
end

function ns.gamepadForced()
    local value = db.gamepadForce
    return not isSecret(value) and value == true
end

function ns.gamepadSafe()
    if not ns.gamepadSafeSetting() then
        return false
    end
    if ns.gamepadForced() then
        return true
    end
    if C.gamepadUIState() ~= nil then
        return C.gamepadUI()
    end
    return ns.gamepadUsed()
end

function ns.canOpenWorldMapSafe()
    return type(C_Map) == "table" and type(C_Map.OpenWorldMap) == "function"
end

function ns.openWorldMapSafe(mapID)
    if ns.gamepadSafe() then
        return false
    end
    if inCombat() or ns.gamepadCursorPending() or not ns.canOpenWorldMapSafe() then
        return false
    end
    local ok
    if type(mapID) == "number" and not isSecret(mapID) then
        ok = pcall(C_Map.OpenWorldMap, mapID)
    else
        ok = pcall(C_Map.OpenWorldMap)
    end
    return ok == true
end

local function clampPercent(value, low, high, fallback)
    if isSecret(value) or type(value) ~= "number" or value ~= value
        or value == math.huge or value == -math.huge then
        return fallback
    end
    return math.min(high, math.max(low, math.floor(value + 0.5)))
end

local function normalizeAngle(value, fallback)
    if type(value) ~= "number" or value ~= value
        or value == math.huge or value == -math.huge then
        return fallback
    end
    local angle = value % 360
    if type(angle) ~= "number" or angle ~= angle then
        return fallback
    end
    if angle < 0 then
        angle = angle + 360
    end
    return angle
end
C.normalizeAngle = normalizeAngle
ns.normalizeAngle = normalizeAngle

function C.realmKey(text)
    if isSecret(text) or type(text) ~= "string" then
        return nil
    end
    local key = string.lower((string.gsub(text, "[%s%-']", "")))
    if key == "" then
        return nil
    end
    return key
end

function C.ownRealms()
    if C.realmCache then
        return C.realmCache, C.realmKeys
    end
    local realms, keys = {}, {}
    local function add(value)
        if isSecret(value) or type(value) ~= "string" or value == "" then
            return
        end
        realms[#realms + 1] = value
        local compact = string.gsub(value, "%s+", "")
        if compact ~= "" and compact ~= value then
            realms[#realms + 1] = compact
        end
        local key = C.realmKey(value)
        if key then
            keys[key] = true
        end
    end
    add(pcallValue(GetNormalizedRealmName))
    add(pcallValue(GetRealmName))
    if type(UnitFullName) == "function" then
        local ok, _, realm = pcall(UnitFullName, "player")
        if ok then
            add(realm)
        end
    end
    if #realms > 0 then
        C.realmCache, C.realmKeys = realms, keys
    end
    return realms, keys
end

function C.resetRealms()
    C.realmCache, C.realmKeys = nil, nil
end

function C.stripOwnRealm(name)
    if isSecret(name) or type(name) ~= "string" then
        return name
    end
    local realms, keys = C.ownRealms()
    local length = string.len(name)
    local lower = string.lower(name)
    for index = 1, #realms do
        local suffix = string.lower("-" .. realms[index])
        local suffixLength = string.len(suffix)
        if length > suffixLength and string.sub(lower, length - suffixLength + 1) == suffix then
            return string.sub(name, 1, length - suffixLength)
        end
    end
    for position = length - 1, 2, -1 do
        if string.sub(name, position, position) == "-" then
            local key = C.realmKey(string.sub(name, position + 1))
            if key and keys[key] then
                return string.sub(name, 1, position - 1)
            end
        end
    end
    return name
end
ns.stripOwnRealm = C.stripOwnRealm

local function driver()
    local module = ns.mapDriver
    if type(module) == "table" then
        return module
    end
    return nil
end

local function refreshFlightPins()
    local module = driver()
    if module and type(module.refresh) == "function" then
        pcall(module.refresh)
    end
end

local function tryFlightSetup()
    local module = driver()
    if module and type(module.trySetup) == "function" then
        pcall(module.trySetup)
    end
end

local function sanitize()
    if type(db.layoutVersion) ~= "number" then
        db.layoutVersion = C.LAYOUT_VERSION
    end
    local sizeMin, sizeMax = 10, 40
    if type(db.flightSize) ~= "number" or db.flightSize < sizeMin or db.flightSize > sizeMax then
        db.flightSize = defaults.flightSize
    end
    db.flight = db.flight and true or false
    db.flightAll = db.flightAll and true or false
    db.flightTimer = db.flightTimer ~= false
    db.flightTimerLock = db.flightTimerLock == true
    db.flightTimerNotice = db.flightTimerNotice ~= false
    local timerPos = db.flightTimerPos
    if type(timerPos) ~= "table" or isSecretTable(timerPos) then
        db.flightTimerPos = {}
    elseif next(timerPos) ~= nil then
        local valid = type(timerPos.point) == "string"
        for _, key in ipairs({ "x", "y" }) do
            local value = timerPos[key]
            if type(value) ~= "number" or value ~= value or value == math.huge or value == -math.huge then
                valid = false
            end
        end
        if not valid then
            db.flightTimerPos = {}
        end
    end
    db.minimap = db.minimap and true or false
    db.minimapAngle = normalizeAngle(db.minimapAngle, defaults.minimapAngle)
    db.brokerCoords = db.brokerCoords == true
    db.brokerZone = db.brokerZone == true
    db.brokerSubzone = db.brokerSubzone == true
    local mapZoom = db.mapZoom
    if mapZoom ~= 1 and mapZoom ~= 2 and mapZoom ~= 3 and mapZoom ~= 4 then
        db.mapZoom = defaults.mapZoom
    end
    db.zoomKeep = db.zoomKeep ~= false
    db.zoneJump = db.zoneJump ~= false
    db.wheelZoom = db.wheelZoom ~= false
    if db.wheelStep ~= 1 and db.wheelStep ~= 2 and db.wheelStep ~= 3 then
        db.wheelStep = defaults.wheelStep
    end
    db.wheelSmooth = db.wheelSmooth ~= false
    db.gamepadSafe = db.gamepadSafe ~= false
    db.gamepadForce = db.gamepadForce == true and db.gamepadSafe
    for _, spec in pairs(C.GAMEPAD_PARTS) do
        local value = db[spec.key]
        if isSecret(value) or type(value) ~= "boolean" then
            db[spec.key] = spec.default
        end
    end
    db.gamepadUsedLast = db.gamepadUsedLast == true
    db.zoneInfo = db.zoneInfo ~= false
    if db.zoomMemory ~= nil and (type(db.zoomMemory) ~= "table" or isSecretTable(db.zoomMemory)) then
        db.zoomMemory = nil
    end
    db.autoSwitch = db.autoSwitch and true or false
    db.mapResize = db.mapResize ~= false
    db.mapScale = clampPercent(db.mapScale, 50, 200, defaults.mapScale)
    db.blackoutClear = db.blackoutClear ~= false
    db.locateButton = db.locateButton ~= false
    db.locateFollow = db.locateFollow == true
    db.splitMode, db.splitKeepOpen, db.splitSpanPreset, db.splitPrev = nil, nil, nil, nil
    db.companion = nil
    db.stitch = nil
    local arrowSize = db.playerArrowSize
    if isSecret(arrowSize) or type(arrowSize) ~= "number" or arrowSize ~= arrowSize or arrowSize == math.huge
        or arrowSize == -math.huge then
        db.playerArrowSize = defaults.playerArrowSize
    else
        db.playerArrowSize = math.min(300, math.max(100, math.floor(arrowSize / 10 + 0.5) * 10))
    end
    if isSecret(db.playerArrowColor) or not C.PLAYER_ARROW_COLORS[db.playerArrowColor] then
        db.playerArrowColor = defaults.playerArrowColor
    end
    local terrain = db.terrain
    if terrain ~= "off" and terrain ~= "zoom" and terrain ~= "always" and terrain ~= "only" then
        db.terrain = defaults.terrain
    end
    local before = db.terrainBefore
    if before ~= "off" and before ~= "zoom" and before ~= "always" then
        db.terrainBefore = defaults.terrainBefore
    end
    db.labelZones = db.labelZones ~= false
    db.labelSubs = db.labelSubs ~= false
    db.labelLevels = db.labelLevels ~= false
    db.outlines = db.outlines == true
    db.terrainBackdrop = clampPercent(db.terrainBackdrop, 0, 100, defaults.terrainBackdrop)
    db.terrainAlpha = clampPercent(db.terrainAlpha, 20, 100, defaults.terrainAlpha)
    local preloadMode = db.terrainPreloadMode
    if isSecret(preloadMode) or not C.PRELOAD_MODES[preloadMode] then
        db.terrainPreloadMode = defaults.terrainPreloadMode
    end
    db.terrainPreload = nil
    db.terrainCache = isSecret(db.terrainCache) or db.terrainCache ~= false
    db.labelZoneScale = clampPercent(db.labelZoneScale, 50, 200, defaults.labelZoneScale)
    db.labelSubScale = clampPercent(db.labelSubScale, 50, 200, defaults.labelSubScale)
    db.labelZoomShrink = clampPercent(db.labelZoomShrink, 0, 80, defaults.labelZoomShrink)
    local exploreMode = db.exploreMode
    if isSecret(exploreMode) or (exploreMode ~= "show" and exploreMode ~= "dim" and exploreMode ~= "hide") then
        if not isSecret(db.exploreShade) and db.exploreShade == false then
            db.exploreMode = "hide"
        else
            db.exploreMode = defaults.exploreMode
        end
    end
    db.exploreShade = nil
    db.exploreShadeAlpha = clampPercent(db.exploreShadeAlpha, 10, 80, defaults.exploreShadeAlpha)
    local caves = db.caves
    if caves ~= "off" and caves ~= "inside" and caves ~= "always" then
        db.caves = defaults.caves
    end
    db.caveZoom = db.caveZoom and true or false
    db.caveFlip = db.caveFlip and true or false
    if db.caveFloors ~= "all" and db.caveFloors ~= "top" then
        db.caveFloors = defaults.caveFloors
    end
    db.caveLabels = db.caveLabels ~= false
    local arrowScale = db.arrowScale
    if type(arrowScale) ~= "number" or arrowScale ~= arrowScale or arrowScale < 0.6 or arrowScale > 1.6 then
        db.arrowScale = defaults.arrowScale
    end
    local poiSize = db.poiSize
    if type(poiSize) ~= "number" or poiSize ~= poiSize or poiSize == math.huge or poiSize == -math.huge then
        db.poiSize = defaults.poiSize
    else
        db.poiSize = math.min(32, math.max(12, math.floor(poiSize)))
    end
    local graveyardSize = db.graveyardSize
    if type(graveyardSize) ~= "number" or graveyardSize ~= graveyardSize or graveyardSize == math.huge
        or graveyardSize == -math.huge then
        db.graveyardSize = defaults.graveyardSize
    else
        db.graveyardSize = math.min(32, math.max(6, math.floor(graveyardSize + 0.5)))
    end
    local passageSize = db.passageSize
    if type(passageSize) ~= "number" or passageSize ~= passageSize or passageSize == math.huge
        or passageSize == -math.huge then
        db.passageSize = defaults.passageSize
    else
        db.passageSize = math.min(40, math.max(16, math.floor(passageSize)))
    end
    db.passages = db.passages and true or false
    db.bossLearn = db.bossLearn and true or false
    db.bossShare = db.bossShare and true or false
    db.instanceAutoOpen = db.instanceAutoOpen and true or false
    db.dungeonInMap = db.dungeonInMap ~= false
    db.dungeonJournal = db.dungeonJournal ~= false
    db.dungeonBosses = db.dungeonBosses ~= false
    db.dungeonRoom = db.dungeonRoom ~= false
    local dungeonMapBossSize = db.dungeonMapBossSize
    if type(dungeonMapBossSize) ~= "number" or dungeonMapBossSize ~= dungeonMapBossSize
        or dungeonMapBossSize == math.huge or dungeonMapBossSize == -math.huge then
        db.dungeonMapBossSize = defaults.dungeonMapBossSize
    else
        db.dungeonMapBossSize = math.min(40, math.max(10, math.floor(dungeonMapBossSize + 0.5)))
    end
    db.instanceAutoClose = db.instanceAutoClose and true or false
    db.questLearn = db.questLearn and true or false
    db.questShare = db.questShare and true or false
    db.poiQuests = db.poiQuests and true or false
    db.questMarkersInstance = db.questMarkersInstance and true or false
    db.instanceHideOverlays = db.instanceHideOverlays and true or false
    local bossIconSize = db.bossIconSize
    if type(bossIconSize) ~= "number" or bossIconSize ~= bossIconSize or bossIconSize == math.huge
        or bossIconSize == -math.huge then
        db.bossIconSize = defaults.bossIconSize
    else
        db.bossIconSize = math.min(64, math.max(12, math.floor(bossIconSize + 0.5)))
    end
    if type(db.passageHidden) ~= "table" then
        db.passageHidden = {}
    else
        for key, value in pairs(db.passageHidden) do
            if type(key) ~= "string" or value ~= true then
                db.passageHidden[key] = nil
            end
        end
    end
    db.arrow = db.arrow and true or false
    db.arrowAutoClear = db.arrowAutoClear and true or false
    db.waypointMinimap = db.waypointMinimap and true or false
    db.waypointMap = db.waypointMap ~= false
    db.waypointShare = db.waypointShare and true or false
    db.waypointAdopt = db.waypointAdopt and true or false
    db.waypointFloat = db.waypointFloat and true or false
    db.waypointSound = db.waypointSound and true or false
    db.waypointPingLook = db.waypointPingLook and true or false
    db.routeDots = db.routeDots ~= false
    db.routeMinimap = db.routeMinimap ~= false
    db.routeSize = clampPercent(db.routeSize, 50, 200, defaults.routeSize)
    db.arrowAlways = db.arrowAlways and true or false
    db.waypointNative = db.waypointNative ~= false
    if db.waypointOwner ~= "bettermaps" and db.waypointOwner ~= "naowh" then
        db.waypointOwner = nil
    end
    db.poiTransports = db.poiTransports and true or false
    db.poiDungeons = db.poiDungeons and true or false
    db.poiGraveyards = db.poiGraveyards and true or false
    db.errorLogEnabled = db.errorLogEnabled and true or false
    db.startupNotice = db.startupNotice and true or false
    db.updateNotice = db.updateNotice and true or false
    local language = type(ns.languageCode) == "function" and ns.languageCode(db.language) or nil
    if language then
        db.language = language
    else
        db.language = defaults.language
    end
    if not C.parseVersion(db.versionSeen) then
        db.versionSeen = nil
        db.versionSeenFrom = nil
    elseif isSecret(db.versionSeenFrom) or type(db.versionSeenFrom) ~= "string" then
        db.versionSeenFrom = nil
    end

    local hubWindow = db.hubWindow
    if type(hubWindow) ~= "table" or isSecretTable(hubWindow) then
        db.hubWindow = nil
    else
        local geometry = true
        for _, key in ipairs({ "x", "y", "w", "h" }) do
            local value = hubWindow[key]
            if type(value) ~= "number" or value ~= value or value == math.huge or value == -math.huge then
                geometry = false
            end
        end
        if not geometry or hubWindow.w <= 0 or hubWindow.h <= 0 then
            hubWindow.x, hubWindow.y, hubWindow.w, hubWindow.h = nil, nil, nil, nil
        end
        if type(hubWindow.page) ~= "string" or not C.HUB_PAGES[hubWindow.page] then
            hubWindow.page = nil
        end
        if next(hubWindow) == nil then
            db.hubWindow = nil
        end
    end
end
C.sanitize = sanitize

function C.parseVersion(text)
    if isSecret(text) or type(text) ~= "string" then
        return nil
    end
    local major, minor, patch = string.match(text, "^(%d+)%.(%d+)%.?(%d*)$")
    if not major then
        return nil
    end
    return { tonumber(major), tonumber(minor), tonumber(patch) or 0 }
end

function C.compareVersions(a, b)
    local left, right = C.parseVersion(a), C.parseVersion(b)
    if not left or not right then
        return nil
    end
    for index = 1, 3 do
        if left[index] ~= right[index] then
            return left[index] < right[index] and -1 or 1
        end
    end
    return 0
end

function C.metadata(addon, key)
    local value
    if type(C_AddOns) == "table" and type(C_AddOns.GetAddOnMetadata) == "function" then
        value = pcallValue(C_AddOns.GetAddOnMetadata, addon, key)
    end
    if (isSecret(value) or type(value) ~= "string" or value == "") and type(GetAddOnMetadata) == "function" then
        value = pcallValue(GetAddOnMetadata, addon, key)
    end
    if isSecret(value) or type(value) ~= "string" or value == "" then
        return nil
    end
    return value
end

function C.ownVersion()
    return C.metadata(ADDON, "Version") or C.VERSION
end

function C.addonLoaded(name)
    if type(C_AddOns) == "table" and type(C_AddOns.IsAddOnLoaded) == "function" then
        local ok, loaded = pcall(C_AddOns.IsAddOnLoaded, name)
        if ok and not isSecret(loaded) then
            return loaded and true or false
        end
    end
    if type(IsAddOnLoaded) == "function" then
        local ok, loaded = pcall(IsAddOnLoaded, name)
        if ok and not isSecret(loaded) then
            return loaded and true or false
        end
    end
    return false
end

local function notifySetting(variable)
    local hub = ns.hub
    if type(hub) == "table" and type(hub.settingChanged) == "function" then
        pcall(hub.settingChanged, variable)
    end
end
C.notifySetting = notifySetting
ns.notifySetting = notifySetting

local updateMinimapButton
local optionsCategory

local function moduleCall(name, field, ...)
    local module = ns[name]
    if type(module) == "table" and type(module[field]) == "function" then
        return pcall(module[field], ...)
    end
    return false
end

local function buildOptions()
    if ns.settingsBuilt then
        return
    end
    ns.settingsBuilt = true
    local registry = {}
    ns.settingsRegistry = registry

    local varType = {}
    local currentPage = "main"

    local function page(key)
        currentPage = key
    end

    local function proxy(variable, kind, labelKey, default, get, set)
        local entry = { var = variable, page = currentPage, label = L[labelKey], labelKey = labelKey,
            default = default, get = get }
        entry.set = function(value)
            set(value)
            local hub = ns.hub
            if type(hub) == "table" and type(hub.settingChanged) == "function" then
                pcall(hub.settingChanged, variable)
            end
        end
        registry[#registry + 1] = entry
        return { entry = entry }
    end

    local function checkbox(handle, tip)
        handle.entry.kind = "bool"
        handle.entry.tipKey = tip
        handle.entry.tip = L[tip]
    end

    local function slider(handle, minValue, maxValue, step, tip)
        local entry = handle.entry
        entry.kind = "number"
        entry.tipKey = tip
        entry.tip = L[tip]
        entry.min, entry.max, entry.step = minValue, maxValue, step
    end

    local function dropdown(handle, choices, tip)
        local entry = handle.entry
        entry.kind = "choice"
        entry.tipKey = tip
        entry.tip = L[tip]
        entry.options = choices
    end

    local language = proxy("BMAPS_LANGUAGE", varType.String, "OPT_LANGUAGE",
        defaults.language,
        function() return db.language end,
        function(value)
            ns.setLanguage(value)
        end)
    dropdown(language, function()
        local list = {}
        local order = ns.LANGUAGE_ORDER or { "auto", "en", "de" }
        for index = 1, #order do
            local code = order[index]
            list[#list + 1] = { value = code, text = C.languageName(code) }
        end
        return list
    end, "OPT_LANGUAGE_TIP")

    local minimap = proxy("BMAPS_MINIMAP", varType.Boolean, "OPT_MINIMAP", defaults.minimap,
        function() return db.minimap end,
        function(value)
            db.minimap = value and true or false
            if updateMinimapButton then
                updateMinimapButton()
            end
        end)
    checkbox(minimap, "OPT_MINIMAP_TIP")

    local function brokerBool(variable, key, labelKey)
        checkbox(proxy(variable, varType.Boolean, labelKey, defaults[key],
            function() return db[key] == true end,
            function(value)
                db[key] = value and true or false
                pcall(C.brokerRefresh)
            end), labelKey .. "_TIP")
    end

    brokerBool("BMAPS_BROKERZONE", "brokerZone", "BROKER_ZONE_OPT")
    brokerBool("BMAPS_BROKERSUBZONE", "brokerSubzone", "BROKER_SUBZONE_OPT")
    brokerBool("BMAPS_BROKERCOORDS", "brokerCoords", "BROKER_COORDS_OPT")

    page("flight")

    local sizeMin, sizeMax = 10, 40
    local module = driver()
    if module then
        sizeMin, sizeMax = module.SIZE_MIN or sizeMin, module.SIZE_MAX or sizeMax
    end

    local flight = proxy("BMAPS_FLIGHT", varType.Boolean, "OPT_FLIGHT", defaults.flight,
        function() return db.flight end,
        function(value)
            db.flight = value and true or false
            refreshFlightPins()
        end)
    checkbox(flight, "OPT_FLIGHT_TIP")

    local flightAll = proxy("BMAPS_FLIGHTALL", varType.Boolean, "OPT_FLIGHT_ALL",
        defaults.flightAll,
        function() return db.flightAll end,
        function(value)
            db.flightAll = value and true or false
            refreshFlightPins()
        end)
    checkbox(flightAll, "OPT_FLIGHT_ALL_TIP")

    local flightSize = proxy("BMAPS_FLIGHTSIZE", varType.Number, "OPT_FLIGHT_SIZE",
        defaults.flightSize,
        function() return db.flightSize end,
        function(value)
            db.flightSize = value
            sanitize()
            refreshFlightPins()
        end)
    slider(flightSize, sizeMin, sizeMax, 1, "OPT_FLIGHT_SIZE_TIP")

    if type(ns.flightTimes) == "table" then
        local flightTimer = proxy("BMAPS_FLIGHTTIMER", varType.Boolean, "FT_OPT_TIMER", defaults.flightTimer,
            function() return db.flightTimer ~= false end,
            function(value)
                if not moduleCall("flightTimes", "setEnabled", value) then
                    db.flightTimer = value and true or false
                end
                sanitize()
            end)
        checkbox(flightTimer, "FT_OPT_TIMER_TIP")

        local flightTimerLock = proxy("BMAPS_FLIGHTTIMERLOCK", varType.Boolean, "FT_OPT_LOCK",
            defaults.flightTimerLock,
            function() return db.flightTimerLock == true end,
            function(value)
                if not moduleCall("flightTimes", "setLocked", value) then
                    db.flightTimerLock = value and true or false
                end
                sanitize()
            end)
        checkbox(flightTimerLock, "FT_OPT_LOCK_TIP")

        local flightTimerNotice = proxy("BMAPS_FLIGHTTIMERNOTICE", varType.Boolean, "FT_OPT_NOTICE",
            defaults.flightTimerNotice,
            function() return db.flightTimerNotice ~= false end,
            function(value)
                if not moduleCall("flightTimes", "setNotice", value) then
                    db.flightTimerNotice = value and true or false
                end
                sanitize()
            end)
        checkbox(flightTimerNotice, "FT_OPT_NOTICE_TIP")
    end

    page("map")

    if type(ns.mapZoom) == "table" then
        local mapZoom = proxy("BMAPS_MAPZOOM", varType.Number, "MAPZOOM_OPT",
            defaults.mapZoom,
            function() return db.mapZoom end,
            function(value)
                moduleCall("mapZoom", "setFactor", value)
                sanitize()
            end)
        dropdown(mapZoom, function()
            local zoom = ns.mapZoom
            if type(zoom) == "table" and type(zoom.options) == "function" then
                return zoom.options()
            end
            return {}
        end, "MAPZOOM_OPT_TIP")

        local wheelZoom = proxy("BMAPS_WHEELZOOM", varType.Boolean, "WHEELZOOM_OPT",
            defaults.wheelZoom,
            function() return db.wheelZoom ~= false end,
            function(value)
                if not moduleCall("mapZoom", "setWheel", value) then
                    db.wheelZoom = value and true or false
                end
                sanitize()
            end)
        checkbox(wheelZoom, "WHEELZOOM_OPT_TIP")

        local wheelStep = proxy("BMAPS_WHEELSTEP", varType.Number, "WHEELSTEP_OPT",
            defaults.wheelStep,
            function() return db.wheelStep end,
            function(value)
                if not moduleCall("mapZoom", "setWheelStep", value) then
                    db.wheelStep = value
                end
                sanitize()
            end)
        dropdown(wheelStep, function()
            local zoom = ns.mapZoom
            if type(zoom) == "table" and type(zoom.stepOptions) == "function" then
                return zoom.stepOptions()
            end
            return {}
        end, "WHEELSTEP_OPT_TIP")

        local wheelSmooth = proxy("BMAPS_WHEELSMOOTH", varType.Boolean, "WHEELSMOOTH_OPT",
            defaults.wheelSmooth,
            function() return db.wheelSmooth ~= false end,
            function(value)
                if not moduleCall("mapZoom", "setWheelSmooth", value) then
                    db.wheelSmooth = value and true or false
                end
                sanitize()
            end)
        checkbox(wheelSmooth, "WHEELSMOOTH_OPT_TIP")

        local zoomKeep = proxy("BMAPS_ZOOMKEEP", varType.Boolean, "ZOOMKEEP_OPT",
            defaults.zoomKeep,
            function() return db.zoomKeep end,
            function(value)
                if not moduleCall("mapZoom", "setKeep", value) then
                    db.zoomKeep = value and true or false
                end
                sanitize()
            end)
        checkbox(zoomKeep, "ZOOMKEEP_OPT_TIP")

        local zoneJump = proxy("BMAPS_ZONEJUMP", varType.Boolean, "ZONEJUMP_OPT",
            defaults.zoneJump,
            function() return db.zoneJump ~= false end,
            function(value)
                if not moduleCall("mapZoom", "setZoneJump", value) then
                    db.zoneJump = value and true or false
                end
                sanitize()
            end)
        checkbox(zoneJump, "ZONEJUMP_OPT_TIP")

        local gamepadSafe = proxy("BMAPS_GAMEPADSAFE", varType.Boolean, "GAMEPAD_OPT",
            defaults.gamepadSafe,
            function() return db.gamepadSafe ~= false end,
            function(value)
                db.gamepadSafe = value and true or false
                sanitize()
            end)
        checkbox(gamepadSafe, "GAMEPAD_OPT_TIP")
    end

    if type(ns.zoneInfo) == "table" then
        local zoneInfo = proxy("BMAPS_ZONEINFO", varType.Boolean, "ZONEINFO_OPT",
            defaults.zoneInfo,
            function() return db.zoneInfo ~= false end,
            function(value)
                db.zoneInfo = value and true or false
                sanitize()
                if not db.zoneInfo then
                    moduleCall("zoneInfo", "hide")
                end
            end)
        checkbox(zoneInfo, "ZONEINFO_OPT_TIP")
    end

    if type(ns.mapTerrain) == "table" then
        local terrain = proxy("BMAPS_TERRAIN", varType.String, "TERRAIN_OPT",
            defaults.terrain,
            function() return db.terrain end,
            function(value)
                moduleCall("mapTerrain", "setMode", value)
                sanitize()
            end)
        dropdown(terrain, function()
            local terrainModule = ns.mapTerrain
            if type(terrainModule) == "table" and type(terrainModule.options) == "function" then
                return terrainModule.options()
            end
            return {}
        end, "TERRAIN_OPT_TIP")

        local terrainBackdrop = proxy("BMAPS_TERRAINBACKDROP", varType.Number, "TERRAIN_BACKDROP_OPT",
            defaults.terrainBackdrop,
            function() return db.terrainBackdrop end,
            function(value)
                db.terrainBackdrop = value
                sanitize()
                moduleCall("mapTerrain", "styleChanged")
            end)
        slider(terrainBackdrop, 0, 100, 5, "TERRAIN_BACKDROP_OPT_TIP")

        local terrainAlpha = proxy("BMAPS_TERRAINALPHA", varType.Number, "TERRAIN_ALPHA_OPT",
            defaults.terrainAlpha,
            function() return db.terrainAlpha end,
            function(value)
                db.terrainAlpha = value
                sanitize()
                moduleCall("mapTerrain", "styleChanged")
            end)
        slider(terrainAlpha, 20, 100, 5, "TERRAIN_ALPHA_OPT_TIP")

        if type(ns.mapPreload) == "table" then
            local terrainPreload = proxy("BMAPS_TERRAINPRELOAD", varType.String, "PRELOAD_OPT",
                defaults.terrainPreloadMode,
                function() return db.terrainPreloadMode end,
                function(value)
                    if not moduleCall("mapPreload", "setMode", value) then
                        db.terrainPreloadMode = value
                    end
                    sanitize()
                end)
            dropdown(terrainPreload, function()
                local preload = ns.mapPreload
                if type(preload) == "table" and type(preload.options) == "function" then
                    return preload.options()
                end
                return {}
            end, "PRELOAD_OPT_TIP")
        end

        local terrainCache = proxy("BMAPS_TERRAINCACHE", varType.Boolean, "PRELOAD_CACHE_OPT",
            defaults.terrainCache,
            function() return db.terrainCache ~= false end,
            function(value)
                db.terrainCache = value and true or false
                sanitize()
            end)
        checkbox(terrainCache, "PRELOAD_CACHE_OPT_TIP")

        if type(ns.mapLabels) == "table" then
            local labelOptions = {
                { "BMAPS_LABELZONES", "labelZones", "LABELS_OPT_ZONES" },
                { "BMAPS_LABELSUBS", "labelSubs", "LABELS_OPT_SUBS" },
                { "BMAPS_LABELLEVELS", "labelLevels", "LABELS_OPT_LEVELS" },
                { "BMAPS_OUTLINES", "outlines", "LABELS_OPT_OUTLINES" },
            }
            for _, spec in ipairs(labelOptions) do
                local variable, key, labelKey = spec[1], spec[2], spec[3]
                local handle = proxy(variable, varType.Boolean, labelKey,
                    defaults[key],
                    function() return db[key] == true end,
                    function(value)
                        db[key] = value and true or false
                        sanitize()
                        moduleCall("mapLabels", "changed")
                    end)
                checkbox(handle, labelKey .. "_TIP")
            end
            local sizeOptions = {
                { "BMAPS_LABELZONESIZE", "labelZoneScale", "LABELS_OPT_ZONESIZE" },
                { "BMAPS_LABELSUBSIZE", "labelSubScale", "LABELS_OPT_SUBSIZE" },
            }
            for _, spec in ipairs(sizeOptions) do
                local variable, key, labelKey = spec[1], spec[2], spec[3]
                local handle = proxy(variable, varType.Number, labelKey,
                    defaults[key],
                    function() return db[key] end,
                    function(value)
                        db[key] = value
                        sanitize()
                        moduleCall("mapLabels", "changed")
                    end)
                slider(handle, 50, 200, 5, labelKey .. "_TIP")
            end
            local shrink = proxy("BMAPS_LABELZOOMSHRINK", varType.Number, "LABELS_OPT_ZOOMSHRINK",
                defaults.labelZoomShrink,
                function() return db.labelZoomShrink end,
                function(value)
                    db.labelZoomShrink = value
                    sanitize()
                    moduleCall("mapLabels", "changed")
                end)
            slider(shrink, 0, 80, 5, "LABELS_OPT_ZOOMSHRINK_TIP")
        end

        if type(ns.mapExplore) == "table" then
            local explore = proxy("BMAPS_EXPLOREMODE", varType.String, "EXPLORE_OPT",
                defaults.exploreMode,
                function() return db.exploreMode end,
                function(value)
                    if not moduleCall("mapExplore", "setMode", value) then
                        db.exploreMode = value
                    end
                    sanitize()
                end)
            dropdown(explore, function()
                local exploreModule = ns.mapExplore
                if type(exploreModule) == "table" and type(exploreModule.options) == "function" then
                    return exploreModule.options()
                end
                return {}
            end, "EXPLORE_OPT_TIP")

            local exploreShade = proxy("BMAPS_EXPLORESHADE", varType.Number, "EXPLORE_SHADE_OPT",
                defaults.exploreShadeAlpha,
                function() return db.exploreShadeAlpha end,
                function(value)
                    db.exploreShadeAlpha = value
                    sanitize()
                    moduleCall("mapExplore", "invalidate")
                end)
            slider(exploreShade, 10, 80, 5, "EXPLORE_SHADE_OPT_TIP")
        end
    end

    if type(ns.caveMaps) == "table" then
        local caves = proxy("BMAPS_CAVES", varType.String, "CAVES_OPT",
            defaults.caves,
            function() return db.caves end,
            function(value)
                moduleCall("caveMaps", "setMode", value)
                sanitize()
            end)
        dropdown(caves, function()
            local caveModule = ns.caveMaps
            if type(caveModule) == "table" and type(caveModule.options) == "function" then
                return caveModule.options()
            end
            return {}
        end, "CAVES_OPT_TIP")

        local caveZoom = proxy("BMAPS_CAVEZOOM", varType.Boolean, "CAVES_ZOOM_OPT",
            defaults.caveZoom,
            function() return db.caveZoom end,
            function(value)
                db.caveZoom = value and true or false
                sanitize()
            end)
        checkbox(caveZoom, "CAVES_ZOOM_OPT_TIP")

        local caveFloors = proxy("BMAPS_CAVEFLOORS", varType.String, "CAVES_FLOORS_OPT",
            defaults.caveFloors,
            function() return db.caveFloors end,
            function(value)
                moduleCall("caveMaps", "setFloors", value)
                sanitize()
            end)
        dropdown(caveFloors, function()
            local caveModule = ns.caveMaps
            if type(caveModule) == "table" and type(caveModule.floorOptions) == "function" then
                return caveModule.floorOptions()
            end
            return {}
        end, "CAVES_FLOORS_OPT_TIP")

        local caveLabels = proxy("BMAPS_CAVELABELS", varType.Boolean, "CAVES_LABELS_OPT",
            defaults.caveLabels,
            function() return db.caveLabels ~= false end,
            function(value)
                db.caveLabels = value and true or false
                moduleCall("caveMaps", "setLabels", db.caveLabels)
                sanitize()
            end)
        checkbox(caveLabels, "CAVES_LABELS_OPT_TIP")
    end

    if type(ns.mapSwitch) == "table" then
        local autoSwitch = proxy("BMAPS_AUTOSWITCH", varType.Boolean, "SWITCH_OPT",
            defaults.autoSwitch,
            function() return db.autoSwitch end,
            function(value)
                local switchModule = ns.mapSwitch
                if type(switchModule) == "table" and type(switchModule.setEnabled) == "function" then
                    pcall(switchModule.setEnabled, value)
                else
                    db.autoSwitch = value and true or false
                end
                sanitize()
            end)
        checkbox(autoSwitch, "SWITCH_OPT_TIP")
    end

    if type(ns.mapResize) == "table" then
        local mapResize = proxy("BMAPS_MAPRESIZE", varType.Boolean, "MAPRESIZE_OPT",
            defaults.mapResize,
            function() return db.mapResize ~= false end,
            function(value)
                if not moduleCall("mapResize", "setEnabled", value) then
                    db.mapResize = value and true or false
                end
                sanitize()
            end)
        checkbox(mapResize, "MAPRESIZE_OPT_TIP")

        local mapScale = proxy("BMAPS_MAPSCALE", varType.Number, "MAPSCALE_OPT",
            defaults.mapScale,
            function() return db.mapScale end,
            function(value)
                db.mapScale = value
                sanitize()
                moduleCall("mapResize", "setPercent", db.mapScale)
            end)
        slider(mapScale, 50, 200, 5, "MAPSCALE_OPT_TIP")
    end

    if type(ns.mapBlackout) == "table" then
        local blackout = proxy("BMAPS_BLACKOUT", varType.Boolean, "BLACKOUT_OPT",
            defaults.blackoutClear,
            function() return db.blackoutClear ~= false end,
            function(value)
                if not moduleCall("mapBlackout", "setEnabled", value) then
                    db.blackoutClear = value and true or false
                end
                sanitize()
            end)
        checkbox(blackout, "BLACKOUT_OPT_TIP")
    end

    if type(ns.mapLocate) == "table" then
        local locate = proxy("BMAPS_LOCATE", varType.Boolean, "LOCATE_SWITCH",
            defaults.locateButton,
            function() return db.locateButton ~= false end,
            function(value)
                if not moduleCall("mapLocate", "setEnabled", value) then
                    db.locateButton = value and true or false
                end
                sanitize()
            end)
        checkbox(locate, "LOCATE_SWITCH_DESC")

        local locateFollow = proxy("BMAPS_LOCATEFOLLOW", varType.Boolean, "LOCATE_FOLLOW_SWITCH",
            defaults.locateFollow,
            function() return db.locateFollow == true end,
            function(value)
                if not moduleCall("mapLocate", "setFollow", value, "settings") then
                    db.locateFollow = value and true or false
                end
                sanitize()
            end)
        checkbox(locateFollow, "LOCATE_FOLLOW_SWITCH_DESC")
    end

    if type(ns.mapArrow) == "table" then
        local arrowSize = proxy("BMAPS_PLAYERARROWSIZE", varType.Number, "PLAYERARROW_SIZE_OPT",
            defaults.playerArrowSize,
            function() return db.playerArrowSize end,
            function(value)
                if not moduleCall("mapArrow", "setSize", value) then
                    db.playerArrowSize = value
                end
                sanitize()
            end)
        slider(arrowSize, 100, 300, 10, "PLAYERARROW_SIZE_OPT_TIP")

        local arrowColor = proxy("BMAPS_PLAYERARROWCOLOR", varType.String, "PLAYERARROW_COLOR_OPT",
            defaults.playerArrowColor,
            function() return db.playerArrowColor end,
            function(value)
                if not moduleCall("mapArrow", "setColor", value) then
                    db.playerArrowColor = value
                end
                sanitize()
            end)
        dropdown(arrowColor, function()
            local arrow = ns.mapArrow
            if type(arrow) == "table" and type(arrow.options) == "function" then
                return arrow.options()
            end
            return {}
        end, "PLAYERARROW_COLOR_OPT_TIP")
    end

    if type(ns.waypoints) == "table" then
        page("waypoints")

        local function waypointsChanged()
            sanitize()
            moduleCall("waypoints", "settingsChanged")
        end

        local function wayBool(variable, key, labelKey)
            checkbox(proxy(variable, varType.Boolean, labelKey, defaults[key],
                function() return db[key] end,
                function(value)
                    db[key] = value and true or false
                    waypointsChanged()
                end), labelKey .. "_TIP")
        end

        wayBool("BMAPS_ARROW", "arrow", "WAY_OPT_ARROW")
        wayBool("BMAPS_ARROWALWAYS", "arrowAlways", "WAY_OPT_ALWAYS")

        local arrowScale = proxy("BMAPS_ARROWSCALE", varType.Number, "WAY_OPT_SCALE",
            math.floor(defaults.arrowScale * 100 + 0.5),
            function() return math.floor((tonumber(db.arrowScale) or defaults.arrowScale) * 100 + 0.5) end,
            function(value)
                db.arrowScale = (tonumber(value) or 100) / 100
                waypointsChanged()
            end)
        slider(arrowScale, 60, 160, 1, "WAY_OPT_SCALE_TIP")

        wayBool("BMAPS_WAYMAP", "waypointMap", "WAY_OPT_MAP")
        wayBool("BMAPS_WAYMINIMAP", "waypointMinimap", "WAY_OPT_MINIMAP")
        wayBool("BMAPS_WAYAUTOCLEAR", "arrowAutoClear", "WAY_OPT_AUTOCLEAR")
        wayBool("BMAPS_WAYSHARE", "waypointShare", "WAY_OPT_SHARE")
        wayBool("BMAPS_WAYADOPT", "waypointAdopt", "WAY_OPT_ADOPT")
        wayBool("BMAPS_WAYFLOAT", "waypointFloat", "WAY_OPT_FLOAT")
        wayBool("BMAPS_WAYSOUND", "waypointSound", "WAY_OPT_SOUND")
        wayBool("BMAPS_WAYPINGLOOK", "waypointPingLook", "WAY_OPT_PINGLOOK")
        wayBool("BMAPS_WAYNATIVE", "waypointNative", "WAY_OPT_NATIVE")
    end

    if type(ns.mapRoute) == "table" then
        page("map")

        local function routeChanged()
            sanitize()
            moduleCall("mapRoute", "settingsChanged")
        end

        checkbox(proxy("BMAPS_ROUTE", varType.Boolean, "ROUTE_OPT", defaults.routeDots,
            function() return db.routeDots ~= false end,
            function(value)
                db.routeDots = value and true or false
                routeChanged()
            end), "ROUTE_OPT_TIP")

        checkbox(proxy("BMAPS_ROUTEMINIMAP", varType.Boolean, "ROUTE_MINIMAP_OPT", defaults.routeMinimap,
            function() return db.routeMinimap ~= false end,
            function(value)
                db.routeMinimap = value and true or false
                routeChanged()
            end), "ROUTE_MINIMAP_OPT_TIP")

        local routeSize = proxy("BMAPS_ROUTESIZE", varType.Number, "ROUTE_SIZE_OPT", defaults.routeSize,
            function() return db.routeSize end,
            function(value)
                db.routeSize = value
                routeChanged()
            end)
        slider(routeSize, 50, 200, 10, "ROUTE_SIZE_OPT_TIP")
    end

    if type(ns.mapPOI) == "table" then
        page("points")

        local function poiChanged()
            sanitize()
            moduleCall("mapPOI", "settingsChanged")
        end

        for _, spec in ipairs({
            { "BMAPS_POITRANSPORTS", "poiTransports", "POI_OPT_TRANSPORTS" },
            { "BMAPS_POIDUNGEONS", "poiDungeons", "POI_OPT_DUNGEONS" },
            { "BMAPS_POIGRAVEYARDS", "poiGraveyards", "POI_OPT_GRAVEYARDS" },
        }) do
            local key = spec[2]
            local handle = proxy(spec[1], varType.Boolean, spec[3], defaults[key],
                function() return db[key] end,
                function(value)
                    db[key] = value and true or false
                    poiChanged()
                end)
            checkbox(handle, spec[3] .. "_TIP")
        end

        local poiSize = proxy("BMAPS_POISIZE", varType.Number, "POI_OPT_SIZE", defaults.poiSize,
            function() return db.poiSize end,
            function(value)
                db.poiSize = value
                poiChanged()
            end)
        slider(poiSize, 12, 32, 1, "POI_OPT_SIZE_TIP")

        local graveyardSize = proxy("BMAPS_GRAVESIZE", varType.Number, "POI_OPT_GRAVE_SIZE",
            defaults.graveyardSize,
            function() return db.graveyardSize end,
            function(value)
                db.graveyardSize = value
                poiChanged()
            end)
        slider(graveyardSize, 6, 32, 1, "POI_OPT_GRAVE_SIZE_TIP")
    end

    if type(ns.passages) == "table" then
        page("passages")

        local function passagesChanged()
            sanitize()
            moduleCall("passages", "settingsChanged")
        end

        local passages = proxy("BMAPS_PASSAGES", varType.Boolean, "PASS_OPT", defaults.passages,
            function() return db.passages end,
            function(value)
                db.passages = value and true or false
                passagesChanged()
            end)
        checkbox(passages, "PASS_OPT_TIP")

        local passageSize = proxy("BMAPS_PASSAGESIZE", varType.Number, "PASS_OPT_SIZE",
            defaults.passageSize,
            function() return db.passageSize end,
            function(value)
                db.passageSize = value
                passagesChanged()
            end)
        slider(passageSize, 16, 40, 1, "PASS_OPT_SIZE_TIP")
    end

    if type(ns.instanceMaps) == "table" then
        page("instances")

        local bossLearn = proxy("BMAPS_BOSSLEARN", varType.Boolean, "INST_OPT_LEARN", defaults.bossLearn,
            function() return db.bossLearn end,
            function(value)
                db.bossLearn = value and true or false
                sanitize()
                moduleCall("instanceMaps", "updateLearnEvents")
            end)
        checkbox(bossLearn, "INST_OPT_LEARN_TIP")

        local bossShare = proxy("BMAPS_BOSSSHARE", varType.Boolean, "INST_OPT_SHARE", defaults.bossShare,
            function() return db.bossShare end,
            function(value)
                db.bossShare = value and true or false
                sanitize()
            end)
        checkbox(bossShare, "INST_OPT_SHARE_TIP")

        local function instanceSwitch(variable, field, label, after)
            local setting = proxy(variable, varType.Boolean, label, defaults[field],
                function() return db[field] end,
                function(value)
                    db[field] = value and true or false
                    sanitize()
                    if after then
                        after()
                    end
                end)
            checkbox(setting, label .. "_TIP")
        end

        instanceSwitch("BMAPS_DUNGEONMAP", "dungeonInMap", "DUNGEON_MAP_OPT", function()
            moduleCall("dungeonView", "settingChanged")
        end)
        instanceSwitch("BMAPS_DUNGEONJOURNAL", "dungeonJournal", "DUNGEON_JOURNAL_OPT", function()
            moduleCall("instanceMaps", "journalChanged")
        end)
        local dungeonBossSize = proxy("BMAPS_DUNGEONBOSSSIZE", varType.Number, "DUNGEON_MAP_BOSS_SIZE",
            defaults.dungeonMapBossSize,
            function() return db.dungeonMapBossSize end,
            function(value)
                db.dungeonMapBossSize = value
                sanitize()
                moduleCall("dungeonView", "bossSizeChanged")
            end)
        slider(dungeonBossSize, 10, 40, 1, "DUNGEON_MAP_BOSS_SIZE_TIP")
        instanceSwitch("BMAPS_DUNGEONBOSSES", "dungeonBosses", "DUNGEON_OPT_BOSSES", function()
            moduleCall("dungeonView", "settingChanged")
        end)
        instanceSwitch("BMAPS_DUNGEONROOM", "dungeonRoom", "DUNGEON_OPT_ROOM", function()
            moduleCall("dungeonView", "settingChanged")
        end)
        instanceSwitch("BMAPS_INSTAUTOOPEN", "instanceAutoOpen", "INST_OPT_AUTO_OPEN")
        instanceSwitch("BMAPS_INSTAUTOCLOSE", "instanceAutoClose", "INST_OPT_AUTO_CLOSE")
        instanceSwitch("BMAPS_QUESTLEARN", "questLearn", "INST_OPT_QUEST_LEARN")
        instanceSwitch("BMAPS_QUESTSHARE", "questShare", "INST_OPT_QUEST_SHARE")
        instanceSwitch("BMAPS_POIQUESTS", "poiQuests", "INST_OPT_POI_QUESTS", function()
            moduleCall("mapPOI", "settingsChanged")
        end)
        instanceSwitch("BMAPS_QUESTMARKERS", "questMarkersInstance", "INST_OPT_QUEST_MARKERS", function()
            moduleCall("instanceMaps", "refresh")
        end)
        instanceSwitch("BMAPS_INSTHIDEOVERLAYS", "instanceHideOverlays", "INST_OPT_HIDE_OVERLAYS", function()
            moduleCall("instanceMaps", "syncOverlays")
        end)

        local bossIconSize = proxy("BMAPS_BOSSSIZE", varType.Number, "INST_OPT_BOSS_SIZE", defaults.bossIconSize,
            function() return db.bossIconSize end,
            function(value)
                db.bossIconSize = value
                sanitize()
                moduleCall("instanceMaps", "refresh")
            end)
        slider(bossIconSize, 12, 64, 2, "INST_OPT_BOSS_SIZE_TIP")
    end

    page("updates")

    local updateNotice = proxy("BMAPS_UPDATENOTICE", varType.Boolean, "VER_OPT_NOTICE",
        defaults.updateNotice,
        function() return db.updateNotice end,
        function(value)
            db.updateNotice = value and true or false
            sanitize()
        end)
    checkbox(updateNotice, "VER_OPT_NOTICE_TIP")

    local startupNotice = proxy("BMAPS_STARTUPNOTICE", varType.Boolean, "VER_OPT_STARTUP",
        defaults.startupNotice,
        function() return db.startupNotice end,
        function(value)
            db.startupNotice = value and true or false
            sanitize()
        end)
    checkbox(startupNotice, "VER_OPT_STARTUP_TIP")

    if type(ns.sync) == "table" then
        local syncSetting = proxy("BMAPS_BETTERSYNC", varType.Boolean, "SYNC_OPT_ENABLED", true,
            function() return ns.sync.enabled() end,
            function(value)
                ns.sync.setEnabled(value and true or false)
            end)
        checkbox(syncSetting, "SYNC_OPT_ENABLED_TIP")
    end

    if type(ns.errorLog) == "table" then
        page("errorlog")

        local errorLog = proxy("BMAPS_ERRORLOG", varType.Boolean, "ERR_OPT_ENABLED",
            defaults.errorLogEnabled,
            function() return db.errorLogEnabled end,
            function(value)
                db.errorLogEnabled = value and true or false
                sanitize()
            end)
        checkbox(errorLog, "ERR_OPT_ENABLED_TIP")
    end
end
C.buildOptions = buildOptions
ns.buildSettings = buildOptions

local function openOptions(pageKey)
    if type(pageKey) == "string" and pageKey ~= "" then
        local hub = ns.hub
        local words = type(hub) == "table" and hub.PAGE_WORDS or nil
        local target = type(words) == "table" and words[string.lower(pageKey)] or nil
        if target and type(hub.open) == "function" and pcall(hub.open, target) then
            return
        end
    end

    if not optionsCategory or type(Settings) ~= "table"
        or type(Settings.OpenToCategory) ~= "function" then
        say(L.OPT_MISSING)
        return
    end

    if inCombat() then
        say(L.CMD_IN_COMBAT)
        return
    end

    if ns.gamepadCursorPending() then
        say(L.GAMEPAD_OPTIONS_HINT)
        return
    end

    local ok = pcall(function()
        Settings.OpenToCategory(optionsCategory:GetID())
    end)
    if not ok then
        say(L.OPT_MISSING)
    end
end
C.openOptions = openOptions
ns.openOptions = openOptions

function C.languageName(code)
    if type(ns.languageName) == "function" then
        local ok, name = pcall(ns.languageName, code)
        if ok and type(name) == "string" then
            return name
        end
    end
    return tostring(code)
end

function ns.setLanguage(value)
    db.language = value
    sanitize()
    if type(ns.applyLanguage) == "function" then
        pcall(ns.applyLanguage, db.language)
    end
    local hub = ns.hub
    if type(hub) == "table" and type(hub.languageChanged) == "function" then
        pcall(hub.languageChanged)
    end
    local canvas = ns.optionsCanvas
    if type(canvas) == "table" and type(canvas.refresh) == "function" then
        pcall(canvas.refresh)
    end
    notifySetting("BMAPS_LANGUAGE")
end

function ns.canvasButton(parent, width, height)
    local ok, button = pcall(CreateFrame, "Button", nil, parent, "UIPanelButtonTemplate")
    if not ok or type(button) ~= "table" then
        button = CreateFrame("Button", nil, parent)
        local fill = button:CreateTexture(nil, "BACKGROUND")
        fill:SetAllPoints(button)
        fill:SetColorTexture(0.35, 0.08, 0.06, 1)
        button.label = button:CreateFontString(nil, "OVERLAY")
        pcall(button.label.SetFontObject, button.label, GameFontHighlightSmall)
        button.label:SetPoint("CENTER", button, "CENTER", 0, 0)
    end
    button:SetSize(width, height)
    button.setText = function(text)
        if button.label then
            button.label:SetText(text)
        else
            pcall(button.SetText, button, text)
        end
    end
    return button
end

C.CANVAS_PAGES = { "start", "map", "symbols", "waypoints", "points", "passages", "instances", "settings" }

function ns.buildCanvas()
    if optionsCategory or type(Settings) ~= "table" or type(CreateFrame) ~= "function"
        or type(Settings.RegisterCanvasLayoutCategory) ~= "function"
        or type(Settings.RegisterAddOnCategory) ~= "function" then
        return
    end
    local frame = CreateFrame("Frame")
    local view = { frame = frame, pages = {}, languages = {} }
    ns.optionsCanvas = view

    view.title = frame:CreateFontString(nil, "OVERLAY")
    pcall(view.title.SetFontObject, view.title, GameFontNormalHuge)
    view.title:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -16)
    view.text = frame:CreateFontString(nil, "OVERLAY")
    pcall(view.text.SetFontObject, view.text, GameFontHighlight)
    view.text:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -52)
    view.text:SetWidth(600)
    view.text:SetJustifyH("LEFT")
    pcall(view.text.SetWordWrap, view.text, true)

    view.open = ns.canvasButton(frame, 280, 32)
    view.open:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -120)
    view.open:SetScript("OnClick", function()
        pcall(ns.toggleHub)
    end)

    view.pagesLabel = frame:CreateFontString(nil, "OVERLAY")
    pcall(view.pagesLabel.SetFontObject, view.pagesLabel, GameFontNormal)
    view.pagesLabel:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -172)
    local keys = C.CANVAS_PAGES
    for index = 1, #keys do
        local button = ns.canvasButton(frame, 150, 26)
        local column = (index - 1) % 4
        local row = math.floor((index - 1) / 4)
        button:SetPoint("TOPLEFT", frame, "TOPLEFT", 16 + column * 158, -196 - row * 32)
        button.pageKey = keys[index]
        button:SetScript("OnClick", function(self)
            local hub = ns.hub
            if type(hub) == "table" and type(hub.open) == "function" then
                pcall(hub.open, self.pageKey)
            end
        end)
        view.pages[index] = button
    end

    view.languageLabel = frame:CreateFontString(nil, "OVERLAY")
    pcall(view.languageLabel.SetFontObject, view.languageLabel, GameFontNormal)
    view.languageLabel:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -276)
    local codes = ns.LANGUAGE_ORDER or { "auto", "en", "de" }
    for index = 1, #codes do
        local button = ns.canvasButton(frame, 150, 26)
        local column = (index - 1) % 4
        local row = math.floor((index - 1) / 4)
        button:SetPoint("TOPLEFT", frame, "TOPLEFT", 16 + column * 158, -300 - row * 32)
        button.code = codes[index]
        button:SetScript("OnClick", function(self)
            pcall(ns.setLanguage, self.code)
        end)
        view.languages[index] = button
    end
    view.languageHint = frame:CreateFontString(nil, "OVERLAY")
    pcall(view.languageHint.SetFontObject, view.languageHint, GameFontDisableSmall)
    view.languageHint:SetPoint("TOPLEFT", frame, "TOPLEFT", 16,
        -334 - (math.ceil(#codes / 4) - 1) * 32)

    view.refresh = function()
        view.title:SetText(L.HUB_TITLE)
        view.text:SetText(L.OPT_CANVAS_TEXT)
        view.open.setText(L.OPT_CANVAS_OPEN)
        view.pagesLabel:SetText(L.OPT_CANVAS_PAGES)
        local hub = ns.hub
        for index = 1, #view.pages do
            local button = view.pages[index]
            local title = button.pageKey
            if type(hub) == "table" and type(hub.pageTitle) == "function" then
                title = hub.pageTitle(button.pageKey)
            end
            button.setText(title)
            if type(hub) == "table" then
                button:Show()
            else
                button:Hide()
            end
        end
        view.languageLabel:SetText(L.OPT_LANGUAGE)
        for index = 1, #view.languages do
            local button = view.languages[index]
            local name = C.languageName(button.code)
            if button.code == db.language then
                button.setText(string.format(L.OPT_CANVAS_ACTIVE, name))
            else
                button.setText(name)
            end
        end
        view.languageHint:SetText(L.LANG_RELOAD_HINT)
    end
    pcall(view.refresh)
    frame:SetScript("OnShow", function()
        pcall(view.refresh)
    end)

    local ok, category = pcall(Settings.RegisterCanvasLayoutCategory, frame, C.CATEGORY)
    if not ok or type(category) ~= "table" then
        return
    end
    if pcall(Settings.RegisterAddOnCategory, category) then
        optionsCategory = category
        C.category = category
    end
end

local function toggleEnabled()
    db.flight = not db.flight
    say(string.format(L.CMD_FLIGHT, tostring(db.flight and L.STATE_ON or L.STATE_OFF)))
    notifySetting("BMAPS_FLIGHT")
    refreshFlightPins()
end
C.toggleEnabled = toggleEnabled
ns.toggleEnabled = toggleEnabled

function ns.toggleHub(pageKey)
    local hub = ns.hub
    if type(hub) == "table" and type(hub.toggle) == "function" then
        local ok, shown = pcall(hub.toggle, pageKey)
        if ok and shown ~= nil then
            return true
        end
    end
    openOptions()
    return false
end

local minimapButton

function ns.minimapLibs()
    if type(LibStub) ~= "table" then
        return nil
    end
    local okIcon, icon = pcall(LibStub, "LibDBIcon-1.0", true)
    local okBroker, broker = pcall(LibStub, "LibDataBroker-1.1", true)
    if okIcon and okBroker and type(icon) == "table" and type(broker) == "table" then
        return icon, broker
    end
    return nil
end

function ns.minimapStore(key, angle, visible)
    local store = db[key]
    if type(store) ~= "table" or isSecretTable(store) then
        store = { minimapPos = angle, lock = false }
        db[key] = store
    end
    store.minimapPos = normalizeAngle(store.minimapPos, angle)
    store.hide = not visible
    if store.lock ~= true then
        store.lock = false
    end
    return store
end

function ns.minimapBroker()
    if type(LibStub) ~= "table" then
        return nil
    end
    local ok, broker = pcall(LibStub, "LibDataBroker-1.1", true)
    if ok and type(broker) == "table" then
        return broker
    end
    return nil
end

function ns.minimapDataObject(name, object)
    local broker = ns.minimapBroker()
    if not broker then
        return nil
    end
    local data = pcallValue(broker.GetDataObjectByName, broker, name)
    if type(data) ~= "table" then
        data = pcallValue(broker.NewDataObject, broker, name, object)
    end
    if type(data) ~= "table" then
        return nil
    end
    return data
end

function ns.registerMinimapIcon(name, object, store, withButton)
    local data = ns.minimapDataObject(name, object)
    if not data then
        return nil
    end
    if withButton == false then
        return nil, data
    end
    local icon = ns.minimapLibs()
    if not icon then
        return nil, data
    end
    if not pcallValue(icon.IsRegistered, icon, name) then
        pcall(icon.Register, icon, name, data, store)
    end
    return pcallValue(icon.GetMinimapButton, icon, name), data
end

local minimapParkFrame
local parkedParent = setmetatable({}, { __mode = "k" })

function ns.minimapPark()
    if minimapParkFrame then
        return minimapParkFrame
    end
    local ok, frame = pcall(CreateFrame, "Frame")
    if not ok or type(frame) ~= "table" then
        return nil
    end
    pcall(frame.Hide, frame)
    minimapParkFrame = frame
    return frame
end

function ns.minimapParked(button)
    if type(button) ~= "table" or not minimapParkFrame then
        return false
    end
    return pcallValue(button.GetParent, button) == minimapParkFrame
end

function ns.showMinimapIcon(name, store)
    local icon = ns.minimapLibs()
    if not icon or type(store) ~= "table" then
        return
    end
    local button = pcallValue(icon.GetMinimapButton, icon, name)
    if type(button) ~= "table" then
        button = nil
    end
    if store.hide then
        pcall(icon.Hide, icon, name)
        local park = ns.minimapPark()
        if button and park and not ns.minimapParked(button) then
            local parent = pcallValue(button.GetParent, button)
            if parent ~= nil then
                parkedParent[button] = parent
            end
            pcall(button.SetParent, button, park)
        end
    else
        if button and ns.minimapParked(button) then
            local parent = parkedParent[button] or Minimap
            parkedParent[button] = nil
            pcall(button.SetParent, button, parent)
        end
        pcall(icon.Show, icon, name)
    end
end

function ns.resetMinimapIcon(name, store, angle)
    if type(store) ~= "table" then
        return
    end
    store.minimapPos = angle
    local icon = ns.minimapLibs()
    if icon then
        pcall(icon.Refresh, icon, name, store)
    end
end

function C.mapStore()
    return ns.minimapStore("minimapIcon", normalizeAngle(db.minimapAngle, defaults.minimapAngle), db.minimap)
end

function C.mapClick(mouseButton)
    if mouseButton == "RightButton" then
        openOptions()
        return
    end
    local shift = pcallValue(IsShiftKeyDown)
    if not isSecret(shift) and shift then
        openOptions()
    else
        ns.toggleHub()
    end
end

function C.mapTooltip(tooltip)
    if type(tooltip) ~= "table" or type(tooltip.AddLine) ~= "function" then
        return
    end
    tooltip:AddLine(L.HUB_TITLE)
    if C.brokerAny() then
        local text = C.brokerText()
        if text then
            tooltip:AddLine(text, 1, 1, 1)
        end
    end
    tooltip:AddLine(L.MINIMAP_TIP_LEFT)
    tooltip:AddLine(L.MINIMAP_TIP_RIGHT)
    tooltip:AddLine(L.MINIMAP_TIP_DRAG)
end

function C.mapObject()
    return {
        type = "launcher",
        icon = C.MINIMAP_ICON,
        label = L.HUB_TITLE,
        text = L.HUB_TITLE,
        OnClick = function(_, mouseButton)
            pcall(C.mapClick, mouseButton)
        end,
        OnTooltipShow = function(tooltip)
            pcall(C.mapTooltip, tooltip)
        end,
    }
end

local function ensureMinimapData()
    if type(ns.minimapData) ~= "table" then
        local data = ns.minimapDataObject(C.MINIMAP_NAME, C.mapObject())
        if data then
            ns.minimapData = data
        end
    end
    return ns.minimapData
end

local function ensureMinimapButton()
    if minimapButton or db.minimap ~= true then
        return minimapButton
    end
    local store = C.mapStore()
    local button, data = ns.registerMinimapIcon(C.MINIMAP_NAME, C.mapObject(), store, true)
    if type(data) == "table" then
        ns.minimapData = data
    end
    if button then
        minimapButton = button
        C.minimapButton = button
    end
    return minimapButton
end

local function applyMinimapButton()
    if not minimapButton then
        return
    end
    pcall(function()
        ns.showMinimapIcon(C.MINIMAP_NAME, C.mapStore())
    end)
end
C.applyMinimapButton = applyMinimapButton

function updateMinimapButton()
    pcall(ensureMinimapButton)
    applyMinimapButton()
end

local function buildMinimapButton()
    local hadData = type(ns.minimapData) == "table"
    pcall(ensureMinimapData)
    pcall(ensureMinimapButton)
    applyMinimapButton()
    if not hadData and type(ns.minimapData) == "table" then
        pcall(C.brokerRefresh)
    end
end
C.buildMinimapButton = buildMinimapButton

function C.minimapLateApply()
    if db.minimap ~= false then
        return
    end
    if type(C_Timer) ~= "table" or type(C_Timer.After) ~= "function" then
        return
    end
    pcall(C_Timer.After, 2, function() pcall(applyMinimapButton) end)
    pcall(C_Timer.After, 8, function() pcall(applyMinimapButton) end)
end

function C.minimapDebug()
    local icon = ns.minimapLibs()
    local minor
    if type(LibStub) == "table" then
        local ok, lib, value = pcall(LibStub, "LibDBIcon-1.0", true)
        if ok and lib then
            minor = value
        end
    end
    local store = C.mapStore()
    local button = icon and pcallValue(icon.GetMinimapButton, icon, C.MINIMAP_NAME) or nil
    if type(button) ~= "table" then
        button = nil
    end
    local function yesNo(value)
        if isSecret(value) then
            return "?"
        end
        return value and L.STATE_YES or L.STATE_NO
    end
    local shown, visible, alpha, parentName = "-", "-", "-", "\226\128\147"
    if button then
        shown = yesNo(pcallValue(button.IsShown, button))
        visible = yesNo(pcallValue(button.IsVisible, button))
        local value = pcallValue(button.GetAlpha, button)
        if type(value) == "number" and not isSecret(value) then
            alpha = string.format("%.2f", value)
        end
        local parent = pcallValue(button.GetParent, button)
        if type(parent) == "table" then
            local name = pcallValue(parent.GetName, parent)
            if type(name) == "string" and not isSecret(name) and name ~= "" then
                parentName = name
            end
        end
    end
    local first = string.format(L.MINIMAP_DBG, db.minimap and L.STATE_ON or L.STATE_OFF,
        yesNo(store.hide), yesNo(button ~= nil), shown, visible, alpha)
    local second = string.format(L.MINIMAP_DBG_MORE, parentName, yesNo(ns.minimapParked(button)),
        tostring(minor or "-"), yesNo(type(ns.minimapData) == "table"))
    say(first .. ", " .. second)
end

C.BROKER_INTERVAL = 0.5
C.BROKER_SEP = " \194\183 "
C.BROKER_NONE = "\226\128\147"
C.BROKER_KEYS = {
    koordinaten = "brokerCoords", coords = "brokerCoords", coordinates = "brokerCoords", koords = "brokerCoords",
    zone = "brokerZone",
    unterzone = "brokerSubzone", subzone = "brokerSubzone",
}
C.BROKER_VARS = { brokerCoords = "BMAPS_BROKERCOORDS", brokerZone = "BMAPS_BROKERZONE",
    brokerSubzone = "BMAPS_BROKERSUBZONE" }
C.BROKER_ON = { on = true, an = true, ein = true, ["1"] = true, yes = true, ja = true }
C.BROKER_OFF = { off = true, aus = true, ["0"] = true, no = true, nein = true }
C.BROKER_TOGGLE = { toggle = true, umschalten = true, wechseln = true }
C.brokerState = { ticker = nil, text = nil, assigned = 0, lastError = nil }

function C.brokerAny()
    return db.brokerCoords == true or db.brokerZone == true or db.brokerSubzone == true
end

function C.brokerFail(err)
    local text = "?"
    if not isSecret(err) then
        local ok, value = pcall(tostring, err)
        if ok and type(value) == "string" then
            text = value
        end
    end
    C.brokerState.lastError = text
    if type(ns.errorLog) == "table" and type(ns.errorLog.module) == "function" then
        pcall(ns.errorLog.module, "Broker", text)
    end
end

function C.brokerString(fn)
    local value = pcallValue(fn)
    if isSecret(value) or type(value) ~= "string" or value == "" then
        return nil
    end
    return value
end

function C.brokerPosition()
    if ns.mapQuiet() then
        return nil
    end
    local zoom = ns.mapZoom
    if type(zoom) ~= "table" or type(zoom.vectorXY) ~= "function" or type(zoom.position) ~= "function" then
        return nil
    end
    if type(C_Map) ~= "table" or type(C_Map.GetBestMapForUnit) ~= "function"
        or type(C_Map.GetPlayerMapPosition) ~= "function" then
        return nil
    end
    local mapID = numberOrNil(pcallValue(C_Map.GetBestMapForUnit, "player"))
    if not mapID then
        return nil
    end
    local vector = pcallValue(C_Map.GetPlayerMapPosition, mapID, "player")
    local x, y = zoom.vectorXY(vector)
    x, y = zoom.position(x), zoom.position(y)
    if not x or not y then
        return nil
    end
    return x, y
end

function C.brokerText()
    local parts = {}
    if db.brokerZone == true then
        parts[#parts + 1] = C.brokerString(GetZoneText)
    end
    if db.brokerSubzone == true then
        parts[#parts + 1] = C.brokerString(GetSubZoneText)
    end
    if db.brokerCoords == true then
        local x, y = C.brokerPosition()
        if x then
            parts[#parts + 1] = string.format("%.1f, %.1f", x * 100, y * 100)
        else
            parts[#parts + 1] = C.BROKER_NONE
        end
    end
    if #parts == 0 then
        return nil
    end
    return table.concat(parts, C.BROKER_SEP)
end

function C.brokerUpdate()
    local data = ns.minimapData
    if type(data) ~= "table" then
        return
    end
    local text = C.brokerAny() and C.brokerText() or nil
    text = text or L.HUB_TITLE
    C.brokerState.text = text
    local ok, current = pcall(function() return data.text end)
    if ok and current == text then
        return
    end
    data.text = text
    C.brokerState.assigned = C.brokerState.assigned + 1
end

function C.brokerTick()
    local ok, err = pcall(C.brokerUpdate)
    if not ok then
        C.brokerFail(err)
    end
end

function C.brokerRefresh()
    local state = C.brokerState
    local want = C.brokerAny() and type(ns.minimapData) == "table"
    if want and not state.ticker and type(C_Timer) == "table" and type(C_Timer.NewTicker) == "function" then
        local ok, ticker = pcall(C_Timer.NewTicker, C.BROKER_INTERVAL, C.brokerTick)
        if ok and type(ticker) == "table" then
            state.ticker = ticker
        elseif not ok then
            C.brokerFail(ticker)
        end
    elseif not want and state.ticker then
        local ticker = state.ticker
        state.ticker = nil
        if type(ticker.Cancel) == "function" then
            pcall(ticker.Cancel, ticker)
        end
    end
    C.brokerTick()
end

function C.brokerOnOff(key)
    if db[key] == true then
        return L.STATE_ON
    end
    return L.STATE_OFF
end

function C.brokerStateText()
    return string.format(L.BROKER_STATE, C.brokerOnOff("brokerZone"), C.brokerOnOff("brokerSubzone"),
        C.brokerOnOff("brokerCoords"))
end

function C.brokerDebug()
    local state = C.brokerState
    say(string.format(L.BROKER_DBG, type(ns.minimapData) == "table" and L.STATE_YES or L.STATE_NO,
        state.ticker and L.STATE_YES or L.STATE_NO, tostring(state.assigned), tostring(state.text or "-")))
    say(string.format(L.BROKER_DBG_ERROR, tostring(state.lastError or "-")))
end

function C.brokerCommand(args)
    if type(args) ~= "table" then
        args = {}
    end
    local word, value = args[1], args[2]
    if word == nil then
        say(C.brokerStateText())
        return
    end
    if word == "debug" then
        C.brokerDebug()
        return
    end
    local key = C.BROKER_KEYS[word]
    if not key then
        say(L.BROKER_INVALID)
        return
    end
    local new
    if value == nil or C.BROKER_TOGGLE[value] then
        new = db[key] ~= true
    elseif C.BROKER_ON[value] then
        new = true
    elseif C.BROKER_OFF[value] then
        new = false
    else
        say(L.BROKER_INVALID)
        return
    end
    db[key] = new
    notifySetting(C.BROKER_VARS[key])
    local ok, err = pcall(C.brokerRefresh)
    if not ok then
        C.brokerFail(err)
    end
    say(C.brokerStateText())
end

function C.copy(value, seen)
    if type(value) ~= "table" then
        return value
    end
    seen = seen or {}
    if seen[value] then
        return seen[value]
    end
    local result = {}
    seen[value] = result
    for key, inner in pairs(value) do
        result[C.copy(key, seen)] = C.copy(inner, seen)
    end
    return result
end

function C.foreign(name)
    local store = _G[name]
    if type(store) ~= "table" or isSecretTable(store) then
        return nil
    end
    return store
end

function C.pristine()
    for index = 1, #C.ADOPT_SETTINGS do
        local key = C.ADOPT_SETTINGS[index]
        local value = db[key]
        if C.TABLE_KEYS[key] then
            if type(value) == "table" and next(value) ~= nil then
                return false
            end
        elseif value ~= defaults[key] then
            return false
        end
    end
    for index = 1, #C.ADOPT_DATA do
        if db[C.ADOPT_DATA[index]] ~= nil then
            return false
        end
    end
    return true
end

function C.adoptAccount(source)
    local version = source.layoutVersion
    local oldArrow = isSecret(version) or type(version) ~= "number" or version < C.ARROW_LAYOUT
    local settings, data = 0, 0
    for index = 1, #C.ADOPT_SETTINGS do
        local key = C.ADOPT_SETTINGS[index]
        local value = source[key]
        if not isSecret(value) and value ~= nil and type(value) == type(defaults[key])
            and not (oldArrow and C.ARROW_KEYS[key])
            and not (type(value) == "table" and isSecretTable(value)) then
            db[key] = C.copy(value)
            settings = settings + 1
        end
    end
    for index = 1, #C.ADOPT_DATA do
        local key = C.ADOPT_DATA[index]
        local value = source[key]
        if type(value) == "table" and not isSecretTable(value) then
            db[key] = C.copy(value)
            data = data + 1
        end
    end
    sanitize()
    if type(ns.applyLanguage) == "function" then
        pcall(ns.applyLanguage, db.language)
    end
    return settings, data
end

function C.charStore()
    if type(BetterMapsCharDB) ~= "table" or isSecretTable(BetterMapsCharDB) then
        BetterMapsCharDB = {}
    end
    return BetterMapsCharDB
end

function C.adoptChar(final)
    local char = C.charStore()
    if char.adoptChecked then
        return false
    end
    for index = 1, #C.ADOPT_CHAR do
        local value = char[C.ADOPT_CHAR[index]]
        if type(value) == "table" and next(value) ~= nil then
            char.adoptChecked = true
            return false
        end
    end
    local source = C.foreign("GuildAtlasCharDB")
    if not source then
        if final then
            char.adoptChecked = true
        end
        return false
    end
    local count = 0
    for index = 1, #C.ADOPT_CHAR do
        local key = C.ADOPT_CHAR[index]
        local value = source[key]
        if type(value) == "table" and not isSecretTable(value) then
            char[key] = C.copy(value)
            for _ in pairs(value) do
                count = count + 1
            end
        end
    end
    char.adoptChecked = true
    if count == 0 then
        return false
    end
    local module = driver()
    if module and type(module.track) == "table" and type(module.track.init) == "function" then
        pcall(module.track.init)
    end
    C.adoptedChar = true
    return true
end

function C.adoptAccountOnce(final)
    if db.adoptChecked then
        return false
    end
    local source = C.foreign("GuildAtlasDB")
    if not source then
        if final then
            db.adoptChecked = true
        end
        return false
    end
    db.adoptChecked = true
    if not C.pristine() then
        return false
    end
    local settings, data = C.adoptAccount(source)
    if settings + data == 0 then
        return false
    end
    C.adopted = { settings = settings, data = data }
    return true
end

function C.adopt(final)
    local okAccount, account = pcall(C.adoptAccountOnce, final)
    local okChar, char = pcall(C.adoptChar, final)
    return (okAccount and account) or (okChar and char) or false
end

function C.afterAdopt()
    moduleCall("waypoints", "settingsChanged")
    moduleCall("mapPOI", "settingsChanged")
    moduleCall("passages", "settingsChanged")
    local hub = ns.hub
    if type(hub) == "table" and type(hub.languageChanged) == "function" then
        pcall(hub.languageChanged)
    end
    refreshFlightPins()
end

function C.notifyAdopted()
    if C.adoptNotified then
        return
    end
    if C.adopted then
        C.adoptNotified = true
        say(string.format(L.ADOPTED, tostring(C.adopted.settings), tostring(C.adopted.data)))
    end
    if C.adoptedChar then
        C.adoptNotified = true
        say(L.ADOPTED_CHAR)
    end
end

function C.guildAtlasVersion()
    if not C.addonLoaded(C.GUILDATLAS) then
        return nil
    end
    return C.metadata(C.GUILDATLAS, "Version") or L.STATE_UNKNOWN
end

function C.guildAtlasOld()
    local version = C.guildAtlasVersion()
    if not version then
        return false
    end
    return C.compareVersions(version, C.GUILDATLAS_MAPLESS) == -1
end

function C.coexistHint()
    if db.guildAtlasHint == true or not C.guildAtlasOld() then
        return false
    end
    db.guildAtlasHint = true
    say(L.GUILDATLAS_HINT)
    return true
end

C.noticed = false
C.highest = nil
C.whispered = {}
C.lastGroupSend = nil
C.guildVersionSent = false
C.loginDone = false
C.prefixTried = false
C.prefixOK = false

function C.clock()
    local now = numberOrNil(pcallValue(GetTime))
    if now then
        return now
    end
    return numberOrNil(pcallValue(time)) or 0
end

function C.after(delay, fn)
    if not (C_Timer and type(C_Timer.After) == "function") then
        return false
    end
    return pcall(C_Timer.After, math.max(0, delay or 0), function()
        local ok, err = pcall(fn)
        if not ok then
            C.fail("Version", err)
        end
    end) == true
end

function C.fail(name, err)
    C.failures = C.failures + 1
    C.lastError = tostring(name) .. ": " .. tostring(err)
    if type(ns.errorLog) == "table" and type(ns.errorLog.module) == "function" then
        pcall(ns.errorLog.module, name, err)
    end
end

function C.bool(fn, ...)
    local value = pcallValue(fn, ...)
    if isSecret(value) then
        return false
    end
    return value and true or false
end

function C.registerPrefix()
    if C.prefixTried then
        return C.prefixOK
    end
    C.prefixTried = true
    if not (C_ChatInfo and type(C_ChatInfo.RegisterAddonMessagePrefix) == "function") then
        C.prefixOK = false
        return false
    end
    local ok, result = pcall(C_ChatInfo.RegisterAddonMessagePrefix, C.VERSION_PREFIX)
    if not ok or isSecret(result) then
        C.prefixOK = false
        return false
    end
    C.prefixOK = result == nil or result == true or result == 0 or result == 1
    return C.prefixOK
end

function C.chatLocked()
    if not (C_ChatInfo and type(C_ChatInfo.InChatMessagingLockdown) == "function") then
        return false
    end
    local value = pcallValue(C_ChatInfo.InChatMessagingLockdown)
    if isSecret(value) then
        return true
    end
    return value and true or false
end

function C.versionText()
    local own = C.ownVersion()
    if not own or not C.parseVersion(own) then
        return nil
    end
    return "V;1;" .. own
end

function C.sendVersion(channel, target)
    local text = C.versionText()
    if not text or not C.registerPrefix() or inCombat() or C.chatLocked() then
        return false
    end
    if not (C_ChatInfo and type(C_ChatInfo.SendAddonMessage) == "function") then
        return false
    end
    if target then
        return pcall(C_ChatInfo.SendAddonMessage, C.VERSION_PREFIX, text, channel, target) == true
    end
    return pcall(C_ChatInfo.SendAddonMessage, C.VERSION_PREFIX, text, channel) == true
end

function C.groupChannel()
    if type(IsInGroup) ~= "function" then
        return nil
    end
    if LE_PARTY_CATEGORY_INSTANCE and C.bool(IsInGroup, LE_PARTY_CATEGORY_INSTANCE) then
        return "INSTANCE_CHAT"
    end
    if C.bool(IsInRaid) then
        return "RAID"
    end
    if C.bool(IsInGroup) then
        return "PARTY"
    end
    return nil
end

function C.sendVersionGuild()
    if C.guildVersionSent or not C.bool(IsInGuild) then
        return false
    end
    C.guildVersionSent = true
    return C.sendVersion("GUILD")
end

function C.sendVersionGroup(force)
    local channel = C.groupChannel()
    if not channel then
        return false
    end
    local now = C.clock()
    if not force and C.lastGroupSend and now - C.lastGroupSend < C.GROUP_GAP then
        return false
    end
    C.lastGroupSend = now
    return C.sendVersion(channel)
end

function C.loginVersion()
    C.loginDone = true
    C.sendVersionGuild()
    C.sendVersionGroup(true)
end

function C.syncLib()
    if type(LibStub) ~= "table" then
        return nil
    end
    local ok, lib = pcall(LibStub, "BetterSync-1.0", true)
    if ok and type(lib) == "table" and type(lib.UpdateNotice) == "function" then
        return lib
    end
    return nil
end

function C.updateLine(version, own)
    if not db.updateNotice then
        return false
    end
    local line = L.VER_NOTICE_PREFIX .. string.format(L.VER_NOTICE, version, own)
    local lib = C.syncLib()
    if lib then
        local ok, shown = pcall(lib.UpdateNotice, lib, ADDON, version, own, line)
        if ok and shown ~= nil then
            return shown and true or false
        end
    end
    if C.noticed then
        return false
    end
    C.noticed = true
    print(line)
    return true
end

function C.knownNewer()
    local own = C.ownVersion()
    if C.highest and C.compareVersions(C.highest.version, own) == 1 then
        return C.highest.version, C.highest.from
    end
    if db.versionSeen then
        if C.compareVersions(db.versionSeen, own) == 1 then
            return db.versionSeen, db.versionSeenFrom
        end
        if C.compareVersions(db.versionSeen, own) ~= nil then
            db.versionSeen = nil
            db.versionSeenFrom = nil
        end
    end
    return nil
end

function C.playerName()
    local name = pcallValue(UnitName, "player")
    if isSecret(name) or type(name) ~= "string" then
        return nil
    end
    return name
end

function C.onVersion(name, sender, version)
    local own = C.ownVersion()
    local order = C.compareVersions(version, own)
    if order == nil then
        return
    end
    if not C.highest or C.compareVersions(version, C.highest.version) == 1 then
        C.highest = { version = version, from = name }
    end
    if order == 1 then
        if not db.versionSeen or C.compareVersions(version, db.versionSeen) == 1 then
            db.versionSeen = version
            db.versionSeenFrom = name
        end
        C.updateLine(version, own)
        return
    end
    if order == -1 then
        local now = C.clock()
        local last = C.whispered[sender]
        if last and now - last < C.WHISPER_GAP then
            return
        end
        C.whispered[sender] = now
        C.sendVersion("WHISPER", sender)
    end
end

C.VERSION_CHANNELS = { GUILD = true, PARTY = true, RAID = true, INSTANCE_CHAT = true, WHISPER = true }

function C.receive(prefix, text, channel, sender)
    if isSecret(prefix) or isSecret(text) or isSecret(channel) or isSecret(sender) then
        return
    end
    if prefix ~= C.VERSION_PREFIX or type(text) ~= "string" or text == ""
        or string.len(text) > C.VERSION_MAX_BYTES then
        return
    end
    if type(sender) ~= "string" or sender == "" or type(channel) ~= "string"
        or not C.VERSION_CHANNELS[channel] then
        return
    end
    local name = C.stripOwnRealm(sender)
    if type(name) ~= "string" or name == "" or name == C.playerName() then
        return
    end
    local version = string.match(text, "^V;1;([%d%.]+)$")
    if version then
        C.onVersion(name, sender, version)
    end
end

function C.startupLine()
    if C.startupShown then
        return
    end
    C.startupShown = true
    local own = C.ownVersion()
    if db.startupNotice then
        print(string.format(L.STARTUP, own))
    end
    local newer = C.knownNewer()
    if newer then
        C.updateLine(newer, own)
    end
end

function C.printVersion()
    local own = C.ownVersion()
    say(string.format(L.VER_OWN, own))
    local newer, from = C.knownNewer()
    if newer then
        say(string.format(L.VER_HIGHEST, newer, from or L.STATE_UNKNOWN))
    else
        say(L.VER_NONE)
    end
    local guildAtlas = C.guildAtlasVersion()
    if guildAtlas then
        say(string.format(L.VER_GUILDATLAS, guildAtlas))
    end
end

function C.startLogin()
    if C.loginStarted then
        return
    end
    C.loginStarted = true
    C.registerPrefix()
    pcall(C.startupLine)
    if not C.after(C.LOGIN_DELAY, C.loginVersion) then
        C.loginVersion()
    end
end

C.DEBUG_MODULES = {
    { "mapDriver", "MapDriver.lua" }, { "flightTimes", "FlightTimes.lua" }, { "mapZoom", "MapZoom.lua" }, { "mapSwitch", "MapSwitch.lua" },
    { "mapTerrain", "MapTerrain.lua" }, { "mapPreload", "MapPreload.lua" }, { "mapExplore", "MapExplore.lua" }, { "mapResize", "MapResize.lua" }, { "mapBlackout", "MapBlackout.lua" }, { "mapLocate", "MapLocate.lua" }, { "mapArrow", "MapArrow.lua" }, { "caveMaps", "CaveMaps.lua" }, { "waypoints", "Waypoints.lua" }, { "mapRoute", "MapRoute.lua" }, { "waypointCommand", "WaypointCommand.lua" },
    { "mapPOI", "MapPOI.lua" }, { "passages", "Passages.lua" }, { "instanceMaps", "InstanceMaps.lua" },
    { "dungeonView", "MapDungeonView.lua" }, { "hub", "Hub.lua" }, { "errorLog", "ErrorLog.lua" },
}

function C.commandDebug()
    say(string.format(L.DBG_VERSION, C.ownVersion(), tostring(ns.activeLanguage or "?"),
        tostring(db.language)))
    local guildAtlas = C.guildAtlasVersion()
    if guildAtlas then
        say(string.format(L.DBG_GUILDATLAS, guildAtlas,
            C.guildAtlasOld() and L.DBG_GUILDATLAS_OLD or L.DBG_GUILDATLAS_NEW))
    else
        say(L.DBG_GUILDATLAS_NONE)
    end
    local missing = {}
    for index = 1, #C.DEBUG_MODULES do
        local spec = C.DEBUG_MODULES[index]
        if type(ns[spec[1]]) ~= "table" then
            missing[#missing + 1] = spec[2]
        end
    end
    if #missing == 0 then
        say(L.DBG_MODULES_OK)
    else
        say(string.format(L.DBG_MODULES_MISSING, table.concat(missing, ", ")))
    end
    say(string.format(L.DBG_ADOPT, db.adoptChecked and L.STATE_YES or L.STATE_NO,
        C.charStore().adoptChecked and L.STATE_YES or L.STATE_NO))
    say(string.format(L.DBG_ERRORS, tostring(C.failures), tostring(C.lastError or L.DBG_NONE)))
end

function C.help()
    local keys = {
        "HELP_OPEN", "HELP_ALIAS", "HELP_HUB", "HELP_HUB_DEBUG", "HELP_SEARCH", "HELP_OPTIONS", "HELP_LANG",
        "HELP_MINIMAP", "HELP_MINIMAP_RESET", "HELP_BROKER", "HELP_FLIGHT", "HELP_FLIGHTS", "HELP_FLIGHTRESET",
        "HELP_FLIGHTTIME", "HELP_MAPDEBUG", "HELP_PERF", "HELP_ZOOM", "HELP_SWITCH", "HELP_SCALE", "HELP_BLACKOUT", "HELP_LOCATE", "HELP_LOCATE_FOLLOW", "HELP_PLAYERARROW", "HELP_GAMEPAD", "HELP_ZONES", "HELP_MAPTILE", "HELP_TERRAIN", "HELP_TERRAIN_DEBUG", "HELP_PRELOAD", "HELP_EXPLORE",
        "HELP_LABELS", "HELP_LABELS_SIZE", "HELP_LABELS_ZOOM", "HELP_CAVES", "HELP_CAVES_DEBUG", "HELP_WAY", "HELP_BM", "HELP_WAY_CLEAR", "HELP_WAY_SHARE", "HELP_WAY_GAME", "HELP_ROUTE", "HELP_SYMBOLS", "HELP_POI",
        "HELP_POI_DEBUG", "HELP_DUNGEON", "HELP_DUNGEON_DEBUG", "HELP_DUNGEON_MAP", "HELP_DUNGEON_WORLD", "HELP_DUNGEON_JOURNAL", "HELP_BOSSEXPORT", "HELP_BOSSDEBUG", "INSTQ_HELP_QUESTS", "HELP_PASSAGES",
        "HELP_PASSAGES_DEBUG", "VER_HELP", "HELP_DEBUG", "HELP_ERRORS", "HELP_BETTERSYNC",
    }
    for index = 1, #keys do
        local key = keys[index]
        if string.sub(key, 1, 6) == "INSTQ_" then
            if type(ns.hasText) == "function" and ns.hasText(key) then
                say(L[key])
            end
        else
            say(L[key])
        end
    end
end

function C.gamepadNotice(late)
    local safe = ns.gamepadSafe()
    if late ~= true then
        gamepadLoginSeen = true
    end
    if gamepadNoticeShown or not safe then
        return
    end
    gamepadNoticeShown = true
    if late == true then
        say(L.GAMEPAD_NOTICE_LATE)
    else
        say(L.GAMEPAD_NOTICE)
    end
end

local function yesNo(value)
    if value then
        return L.GAMEPAD_YES
    end
    return L.GAMEPAD_NO
end

function C.gamepadPartsLine()
    say(string.format(L.GAMEPAD_PARTS, yesNo(db.gamepadTerrain == true)))
end

function C.gamepadCommand(word)
    if isSecret(word) or type(word) ~= "string" then
        word = ""
    end
    word = string.lower(word)
    local partWords = { gelaende = "terrain", ["gelände"] = "terrain", terrain = "terrain" }
    local first, second = string.match(word, "^(%S+)%s+(%S+)$")
    if first and partWords[first] then
        local on = second == "on" or second == "an"
        local off = second == "off" or second == "aus"
        if on or off then
            db[C.GAMEPAD_PARTS[partWords[first]].key] = on
            C.gamepadPartsLine()
            return
        end
    end
    if word == "always" or word == "immer" then
        db.gamepadSafe = true
        db.gamepadForce = true
        notifySetting("BMAPS_GAMEPADSAFE")
        say(L.GAMEPAD_SET_ALWAYS)
        return
    end
    if word == "on" or word == "an" then
        db.gamepadSafe = true
        db.gamepadForce = false
        notifySetting("BMAPS_GAMEPADSAFE")
        say(L.GAMEPAD_SET_ON)
        return
    end
    if word == "off" or word == "aus" then
        db.gamepadSafe = false
        db.gamepadForce = false
        notifySetting("BMAPS_GAMEPADSAFE")
        say(L.GAMEPAD_SET_OFF)
        return
    end
    local mode
    if ns.gamepadSafeSetting() and ns.gamepadForced() then
        mode = L.GAMEPAD_MODE_ALWAYS
    elseif ns.gamepadSafe() then
        mode = L.GAMEPAD_MODE_ACTIVE
    elseif ns.gamepadSafeSetting() then
        mode = L.GAMEPAD_MODE_ON
    else
        mode = L.GAMEPAD_MODE_OFF
    end
    local usedState = C.gamepadUsedState()
    local used
    if usedState == "session" then
        used = L.GAMEPAD_USED_SESSION
    elseif usedState == "last" then
        used = L.GAMEPAD_USED_LAST
    else
        used = L.GAMEPAD_NO
    end
    local by = "-"
    if usedState == "session" and C.gamepadUsedReason() then
        by = C.gamepadUsedReason()
    end
    say(string.format(L.GAMEPAD_STATUS, yesNo(ns.gamepadSupport()), used, by, yesNo(ns.gamepadCursorPending()),
        mode, yesNo(ns.canOpenWorldMapSafe())))
    say(string.format(L.GAMEPAD_DEVICES, tostring(C.gamepadDevices())))
    C.gamepadPartsLine()
    local barState = C.gamepadUIState()
    local barText
    if barState == nil then
        barText = L.GAMEPAD_BAR_NONE
    elseif barState then
        barText = L.GAMEPAD_BAR_SHOWN
    elseif C.gamepadUI() then
        barText = L.GAMEPAD_BAR_SEEN
    else
        barText = L.GAMEPAD_BAR_HIDDEN
    end
    say(string.format(L.GAMEPAD_BAR, barText))
    local cursor, freelook, autoOn, autoOff = C.gamepadSignals()
    say(string.format(L.GAMEPAD_SIGNALS, yesNo(cursor), yesNo(freelook), yesNo(autoOn), yesNo(autoOff)))
end

local function restOf(list)
    local rest = {}
    for index = 2, #list do
        rest[#rest + 1] = list[index]
    end
    return rest
end

local function handleCommand(message)
    if isSecret(message) or type(message) ~= "string" then
        message = ""
    end
    local errorLog = ns.errorLog
    if type(errorLog) == "table" and type(errorLog.debugTitle) == "function" and type(errorLog.capture) == "function"
        and not errorLog.collecting then
        local title = errorLog.debugTitle(message)
        if title then
            errorLog.capture(title, handleCommand, message)
            return
        end
    end
    local args = {}
    local words = {}
    for word in string.gmatch(message, "%S+") do
        words[#words + 1] = word
        args[#args + 1] = string.lower(word)
    end

    local command = args[1]

    if not command then
        ns.toggleHub()
        return
    end

    if command == "help" or command == "?" then
        C.help()
    elseif command == "hub" or command == "window" then
        local hub = ns.hub
        if type(hub) ~= "table" or type(hub.command) ~= "function" then
            say(L.HUB_UNAVAILABLE)
            return
        end
        pcall(hub.command, args[2])
    elseif command == "suche" or command == "search" then
        local search = ns.hubSearch
        if type(search) ~= "table" or type(search.command) ~= "function" then
            say(L.HUB_UNAVAILABLE)
            return
        end
        pcall(search.command, table.concat(restOf(words), " "))
    elseif command == "lang" or command == "language" then
        local value = type(ns.languageCode) == "function" and ns.languageCode(args[2]) or nil
        if not value then
            say(L.CMD_LANG_INVALID)
            return
        end
        ns.setLanguage(value)
        say(string.format(L.CMD_LANG, C.languageName(value)))
        say(L.LANG_RELOAD_HINT)
    elseif command == "options" or command == "config" or command == "settings" then
        openOptions(args[2])
    elseif command == "minimap" then
        if args[2] == "debug" then
            pcall(C.minimapDebug)
            return
        end
        if args[2] == "reset" then
            db.minimapAngle = defaults.minimapAngle
            ns.resetMinimapIcon(C.MINIMAP_NAME, C.mapStore(), defaults.minimapAngle)
            say(L.CMD_MINIMAP_RESET)
        else
            db.minimap = not db.minimap
            say(string.format(L.CMD_MINIMAP, tostring(db.minimap and L.STATE_ON or L.STATE_OFF)))
            notifySetting("BMAPS_MINIMAP")
        end
        updateMinimapButton()
    elseif command == "version" then
        C.printVersion()
    elseif command == "flight" then
        toggleEnabled()
    elseif command == "flights" then
        local module = driver()
        if not module or type(module.commandFlights) ~= "function" then
            say(L.MAPDRIVER_UNAVAILABLE)
            return
        end
        if not pcall(module.commandFlights) then
            say(L.MAPDBG_FAILED)
        end
    elseif command == "flightreset" then
        local module = driver()
        if not module or type(module.track) ~= "table" then
            say(L.MAPDRIVER_UNAVAILABLE)
            return
        end
        pcall(module.track.reset)
        say(L.CMD_FLIGHTRESET)
        say(L.CMD_FLIGHTRESET_HINT)
        refreshFlightPins()
    elseif command == "flugzeit" or command == "flugzeiten" or command == "flighttime" or command == "flighttimes" then
        local flightTimes = ns.flightTimes
        if type(flightTimes) ~= "table" or type(flightTimes.command) ~= "function" then
            say(L.FT_UNAVAILABLE)
            return
        end
        local ok, err = pcall(flightTimes.command, restOf(args))
        if not ok and type(flightTimes.remember) == "function" then
            pcall(flightTimes.remember, err)
        end
    elseif command == "mapdebug" then
        tryFlightSetup()
        local module = driver()
        if not module or type(module.track) ~= "table" then
            say(L.MAPDRIVER_UNAVAILABLE)
        else
            if not pcall(module.track.debug) then
                say(L.MAPDBG_FAILED)
            end
            if not pcall(module.track.zoomDebug) then
                say(L.MAPDBG_FAILED)
            end
        end
        if type(ns.mapSwitch) == "table" and type(ns.mapSwitch.summary) == "function" then
            if not pcall(ns.mapSwitch.summary) then
                say(L.MAPDBG_FAILED)
            end
        end
        local terrain = ns.mapTerrain
        if type(terrain) == "table" and type(terrain.summary) == "function" then
            if not pcall(terrain.summary) then
                say(L.MAPDBG_FAILED)
            end
        end
        local preload = ns.mapPreload
        if type(preload) == "table" and type(preload.summary) == "function" then
            if not pcall(preload.summary) then
                say(L.MAPDBG_FAILED)
            end
        end
        local explore = ns.mapExplore
        if type(explore) == "table" and type(explore.summary) == "function" then
            if not pcall(explore.summary) then
                say(L.MAPDBG_FAILED)
            end
        end
        local caveMaps = ns.caveMaps
        if type(caveMaps) == "table" and type(caveMaps.summary) == "function" then
            if not pcall(caveMaps.summary) then
                say(L.MAPDBG_FAILED)
            end
        end
        local blackout = ns.mapBlackout
        if type(blackout) == "table" and type(blackout.summary) == "function" then
            if not pcall(blackout.summary) then
                say(L.MAPDBG_FAILED)
            end
        end
        local dungeonView = ns.dungeonView
        if type(dungeonView) == "table" and type(dungeonView.summary) == "function" then
            if not pcall(dungeonView.summary) then
                say(L.MAPDBG_FAILED)
            end
        end
    elseif command == "perf" then
        local perf = ns.perf
        if type(perf) ~= "table" or type(perf.command) ~= "function" then
            say(L.PERF_UNAVAILABLE)
            return
        end
        if not pcall(perf.command, args[2]) then
            say(L.MAPDBG_FAILED)
        end
    elseif command == "zoom" then
        local zoom = ns.mapZoom
        if type(zoom) ~= "table" or type(zoom.command) ~= "function" then
            say(L.MAPZOOM_UNAVAILABLE)
            return
        end
        pcall(zoom.command, { args[2], args[3] })
    elseif command == "switch" or command == "folgen" then
        local mapSwitch = ns.mapSwitch
        if type(mapSwitch) ~= "table" or type(mapSwitch.command) ~= "function" then
            say(L.SWITCH_UNAVAILABLE)
            return
        end
        pcall(mapSwitch.command, { args[2] })
    elseif command == "gamepad" or command == "controller" then
        C.gamepadCommand(table.concat(restOf(args), " "))
    elseif command == "zones" or command == "zonen" then
        local zoneInfo = ns.zoneInfo
        if type(zoneInfo) ~= "table" or type(zoneInfo.command) ~= "function" then
            say(L.ZONEINFO_UNAVAILABLE)
            return
        end
        pcall(zoneInfo.command, { args[2] })
    elseif command == "maptile" then
        local zoom = ns.mapZoom
        if type(zoom) ~= "table" or type(zoom.tileTest) ~= "function" then
            say(L.MAPZOOM_UNAVAILABLE)
            return
        end
        local fileID = tonumber(args[2])
        if not fileID or fileID ~= fileID or fileID < 1 or fileID ~= math.floor(fileID) then
            say(L.HELP_MAPTILE)
            return
        end
        if not pcall(zoom.tileTest, fileID) then
            say(L.MAPTILE_FAILED)
        end
    elseif command == "terrain" or command == "gelaende" or command == "gelände" then
        local terrain = ns.mapTerrain
        if type(terrain) ~= "table" or type(terrain.command) ~= "function" then
            say(L.TERRAIN_UNAVAILABLE)
            return
        end
        pcall(terrain.command, { args[2] })
    elseif command == "scale" or command == "kartengroesse" or command == "kartengröße" then
        local resize = ns.mapResize
        if type(resize) ~= "table" or type(resize.command) ~= "function" then
            say(L.MAPSCALE_UNAVAILABLE)
            return
        end
        pcall(resize.command, restOf(args))
    elseif command == "preload" or command == "vorladen" then
        local preload = ns.mapPreload
        if type(preload) ~= "table" or type(preload.command) ~= "function" then
            say(L.PRELOAD_UNAVAILABLE)
            return
        end
        pcall(preload.command, restOf(args))
    elseif command == "unerforscht" or command == "unexplored" then
        local explore = ns.mapExplore
        if type(explore) ~= "table" or type(explore.command) ~= "function" then
            say(L.EXPLORE_UNAVAILABLE)
            return
        end
        pcall(explore.command, restOf(args))
    elseif command == "blackout" or command == "vollbild" then
        local blackout = ns.mapBlackout
        if type(blackout) ~= "table" or type(blackout.command) ~= "function" then
            say(L.BLACKOUT_UNAVAILABLE)
            return
        end
        pcall(blackout.command, restOf(args))
    elseif command == "spielerpfeil" or command == "playerarrow" then
        local arrow = ns.mapArrow
        if type(arrow) ~= "table" or type(arrow.command) ~= "function" then
            say(L.PLAYERARROW_UNAVAILABLE)
            return
        end
        pcall(arrow.command, restOf(args))
    elseif command == "broker" then
        local ok, err = pcall(C.brokerCommand, restOf(args))
        if not ok then
            C.brokerFail(err)
        end
    elseif command == "standort" or command == "locate" then
        local locate = ns.mapLocate
        if type(locate) ~= "table" or type(locate.command) ~= "function" then
            say(L.LOCATE_UNAVAILABLE)
            return
        end
        pcall(locate.command, restOf(args))
    elseif command == "labels" or command == "beschriftung" then
        local labels = ns.mapLabels
        if type(labels) ~= "table" or type(labels.command) ~= "function" then
            say(L.LABELS_UNAVAILABLE)
            return
        end
        pcall(labels.command, restOf(args))
    elseif command == "caves" or command == "hoehlen" or command == "höhlen" then
        local caveMaps = ns.caveMaps
        if type(caveMaps) ~= "table" or type(caveMaps.command) ~= "function" then
            say(L.CAVES_UNAVAILABLE)
            return
        end
        pcall(caveMaps.command, restOf(args))
    elseif command == "way" or command == "wegpunkt" or command == "waypoint" then
        local waypoints = ns.waypoints
        if type(waypoints) ~= "table" or type(waypoints.command) ~= "function" then
            say(L.WAY_UNAVAILABLE)
            return
        end
        pcall(waypoints.command, restOf(words))
    elseif command == "symbols" or command == "symbole" or command == "icons" then
        local hub = ns.hub
        local word = args[2]
        if type(hub) ~= "table" or type(hub.setAllSymbols) ~= "function" or type(hub.open) ~= "function" then
            say(L.HUB_UNAVAILABLE)
            return
        end
        if word == nil or word == "" then
            pcall(hub.open, "symbols")
        elseif word == "on" or word == "an" then
            pcall(hub.setAllSymbols, "on")
        elseif word == "off" or word == "aus" then
            pcall(hub.setAllSymbols, "off")
        elseif word == "default" or word == "standard" then
            pcall(hub.setAllSymbols, "default")
        else
            say(L.HELP_SYMBOLS)
        end
    elseif command == "route" or command == "laufweg" then
        local route = ns.mapRoute
        if type(route) ~= "table" or type(route.command) ~= "function" then
            say(L.ROUTE_UNAVAILABLE)
            return
        end
        pcall(route.command, restOf(args))
    elseif command == "poi" or command == "kartenpunkte" then
        local poi = ns.mapPOI
        if type(poi) ~= "table" or type(poi.command) ~= "function" then
            say(L.POI_UNAVAILABLE)
            return
        end
        pcall(poi.command, restOf(args))
    elseif command == "dungeon" or command == "instanz" or command == "instance" then
        local instanceMaps = ns.instanceMaps
        if type(instanceMaps) ~= "table" or type(instanceMaps.command) ~= "function" then
            say(L.INST_UNAVAILABLE)
            return
        end
        pcall(instanceMaps.command, restOf(words))
    elseif command == "bossexport" or command == "bossdebug" then
        local instanceMaps = ns.instanceMaps
        local field = command == "bossexport" and "export" or "learnDebug"
        if type(instanceMaps) ~= "table" or type(instanceMaps[field]) ~= "function" then
            say(L.INST_UNAVAILABLE)
            return
        end
        pcall(instanceMaps[field])
    elseif command == "questscan" or command == "quests" then
        local quests = ns.instanceQuests
        if type(quests) ~= "table" or type(quests.command) ~= "function" then
            say(L.INST_UNAVAILABLE)
            return
        end
        pcall(quests.command, words)
    elseif command == "passages" or command == "uebergaenge" or command == "übergänge" then
        local passages = ns.passages
        if type(passages) ~= "table" or type(passages.command) ~= "function" then
            say(L.PASS_UNAVAILABLE)
            return
        end
        pcall(passages.command, restOf(args))
    elseif command == "errors" or command == "fehler" then
        local log = ns.errorLog
        if type(log) ~= "table" or type(log.command) ~= "function" then
            say(L.ERR_UNAVAILABLE)
            return
        end
        pcall(log.command, restOf(args))
    elseif command == "debug" then
        C.commandDebug()
    else
        C.help()
    end
end
C.handleCommand = handleCommand

function BetterMaps_OnAddonCompartmentClick(_, mouseButton)
    if mouseButton == "RightButton" then
        openOptions()
        return
    end
    ns.toggleHub()
end

SLASH_BETTERMAPS1 = "/bmaps"
SLASH_BETTERMAPS2 = "/bettermaps"
SlashCmdList["BETTERMAPS"] = function(message)
    local ok, err = pcall(handleCommand, message)
    if not ok then
        C.fail("Command", err)
    end
end

function C.migratePreload(store)
    local done = store[C.PRELOAD_MIGRATION]
    if not isSecret(done) and done == true then
        return false
    end
    local existing = next(store) ~= nil
    store.terrainPreloadMode = "near"
    store.terrainPreload = nil
    store[C.PRELOAD_MIGRATION] = true
    C.preloadNoticePending = existing
    return existing
end

function C.preloadNotice()
    if not C.preloadNoticePending then
        return false
    end
    C.preloadNoticePending = false
    say(L.PRELOAD_MIGRATED)
    return true
end

local function initDB()
    if type(BetterMapsDB) ~= "table" or isSecretTable(BetterMapsDB) then
        BetterMapsDB = {}
    end
    C.migratePreload(BetterMapsDB)
    local version = BetterMapsDB.layoutVersion
    if isSecret(version) or type(version) ~= "number" or version < C.LAYOUT_VERSION then
        BetterMapsDB.layoutVersion = C.LAYOUT_VERSION
    end
    if BetterMapsDB.dungeonInMap == nil and BetterMapsDB.instanceAutoOpen == true then
        BetterMapsDB.instanceAutoOpen = false
    end
    if BetterMapsDB.questMarkersInstance == nil and BetterMapsDB.poiQuests == true then
        BetterMapsDB.poiQuests = false
    end
    local exploreMode = BetterMapsDB.exploreMode
    if (isSecret(exploreMode) or type(exploreMode) ~= "string") and BetterMapsDB.exploreShade == false then
        BetterMapsDB.exploreMode = "hide"
    end
    for key, value in pairs(defaults) do
        if type(BetterMapsDB[key]) ~= type(value) then
            BetterMapsDB[key] = freshDefault(key, value)
        end
    end
    db = BetterMapsDB
    C.db = db
    sanitize()
    if type(ns.applyLanguage) == "function" then
        pcall(ns.applyLanguage, db.language)
    end
    C.charStore()
end
C.initDB = initDB

function C.initDriver()
    local module = driver()
    if module and type(module.track) == "table" and type(module.track.init) == "function" then
        pcall(module.track.init)
    end
end

function C.onEvent(event, arg1, arg2, arg3, arg4)
    if event == "ADDON_LOADED" or event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
        pcall(C.hookGamepadUI)
    end
    if event == "ADDON_LOADED" then
        if arg1 == ADDON then
            initDB()
            C.gamepadSessionStart()
            pcall(C.adopt, false)
            C.initDriver()
            pcall(buildOptions)
            pcall(ns.buildCanvas)
            pcall(buildMinimapButton)
            tryFlightSetup()
        elseif arg1 == "Blizzard_WorldMap" then
            tryFlightSetup()
        end
        return
    end

    if event == "PLAYER_LOGIN" then
        local ok, adopted = pcall(C.adopt, true)
        if ok and adopted then
            C.afterAdopt()
        end
        pcall(buildMinimapButton)
        pcall(C.minimapLateApply)
        tryFlightSetup()
        C.startLogin()
        pcall(C.notifyAdopted)
        pcall(C.coexistHint)
        pcall(C.gamepadNotice)
        pcall(C.preloadNotice)
        return
    end

    if event == "PLAYER_ENTERING_WORLD" then
        C.resetRealms()
        refreshFlightPins()
    elseif event == "TAXIMAP_OPENED" or event == "TAXI_NODE_STATUS_CHANGED" then
        local module = driver()
        if module and type(module.track) == "table" then
            pcall(module.track.syncFromTaxiMap)
        end
        refreshFlightPins()
    elseif event == "UI_INFO_MESSAGE" then
        local module = driver()
        if module and type(module.track) == "table"
            and pcallValue(module.track.learnFromMessage, arg2) then
            refreshFlightPins()
        end
    elseif event == "ZONE_CHANGED_NEW_AREA" then
        refreshFlightPins()
    elseif event == "CHAT_MSG_ADDON" then
        C.receive(arg1, arg2, arg3, arg4)
    elseif event == "GUILD_ROSTER_UPDATE" then
        if C.loginDone and not C.guildVersionSent then
            C.sendVersionGuild()
        end
    elseif event == "GROUP_ROSTER_UPDATE" then
        if C.loginDone then
            C.sendVersionGroup(false)
        end
    elseif event == "GAME_PAD_ACTIVE_CHANGED" then
        if not isSecret(arg1) and arg1 == true then
            C.markGamepadUsed("event")
        end
    elseif event == "GAME_PAD_CONNECTED" then
        C.markGamepadUsed("device")
    end
end

C.EVENTS = {
    "ADDON_LOADED",
    "PLAYER_LOGIN",
    "PLAYER_ENTERING_WORLD",
    "TAXI_NODE_STATUS_CHANGED",
    "TAXIMAP_OPENED",
    "UI_INFO_MESSAGE",
    "ZONE_CHANGED_NEW_AREA",
    "CHAT_MSG_ADDON",
    "GUILD_ROSTER_UPDATE",
    "GROUP_ROSTER_UPDATE",
    "GAME_PAD_ACTIVE_CHANGED",
    "GAME_PAD_CONNECTED",
}

pcall(function()
    local frame = CreateFrame("Frame")
    frame:SetScript("OnEvent", function(_, event, ...)
        local ok, err = pcall(C.onEvent, event, ...)
        if not ok then
            C.fail("Core", err)
        end
    end)
    for index = 1, #C.EVENTS do
        pcall(frame.RegisterEvent, frame, C.EVENTS[index])
    end
    C.eventFrame = frame
end)
