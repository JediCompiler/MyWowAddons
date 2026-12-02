local ADDON, ns = ...
local L = ns.L
local C = ns.core

local say = C.say
local isSecret = C.isSecret
local isSecretTable = C.isSecretTable
local pcallValue = C.pcallValue
local numberOrNil = C.numberOrNil
local frameIsShown = C.frameIsShown

local FLIGHT_TEXTURES = {
    known = "Interface\\TaxiFrame\\UI-Taxi-Icon-Green",
    undiscovered = "Interface\\TaxiFrame\\UI-Taxi-Icon-Yellow",
    unknown = "Interface\\TaxiFrame\\UI-Taxi-Icon-White",
    other = "Interface\\TaxiFrame\\UI-Taxi-Icon-Gray",
}

local FLIGHT_NEUTRAL = 0
local FLIGHT_HORDE = 1
local FLIGHT_ALLIANCE = 2

local FLIGHT_FACTION_NAMES = {
    [FLIGHT_HORDE] = "FACTION_HORDE",
    [FLIGHT_ALLIANCE] = "FACTION_ALLIANCE",
    game = {},
}

function FLIGHT_FACTION_NAMES.get(faction)
    local game = FLIGHT_FACTION_NAMES.game[faction]
    if game and ns.languageSetting == "auto" then
        return game
    end
    local key = FLIGHT_FACTION_NAMES[faction]
    if type(key) == "string" then
        return L[key]
    end
    return nil
end

local FLIGHT_SIZE_MIN = 10
local FLIGHT_SIZE_MAX = 40

local FLIGHT_LEVEL_STEP = 2000
local FLIGHT_LEVEL_MAX = 9500

local FLIGHT_LIST_LIMIT = 10

do
    local horde, alliance = FACTION_HORDE, FACTION_ALLIANCE
    if not isSecret(horde) and type(horde) == "string" and horde ~= "" then
        FLIGHT_FACTION_NAMES.game[FLIGHT_HORDE] = horde
    end
    if not isSecret(alliance) and type(alliance) == "string" and alliance ~= "" then
        FLIGHT_FACTION_NAMES.game[FLIGHT_ALLIANCE] = alliance
    end
end

local flightPins = {}
local flightHooked = false

local refreshFlightPins

local function flightNodes(mapID)
    if not (C_TaxiMap and C_TaxiMap.GetTaxiNodesForMap) then
        return nil
    end
    if type(mapID) ~= "number" or mapID <= 0 then
        return nil
    end

    local nodes = pcallValue(C_TaxiMap.GetTaxiNodesForMap, mapID)
    if type(nodes) ~= "table" or isSecretTable(nodes) then
        return nil
    end
    return nodes
end

local flightTrack = {}

flightTrack.hinted = false

flightTrack.learnRange = 0.08

function flightTrack.store()
    if type(BetterMapsCharDB) ~= "table" or isSecretTable(BetterMapsCharDB) then
        BetterMapsCharDB = {}
    end

    local store = BetterMapsCharDB
    if type(store.flightKnown) ~= "table" or isSecretTable(store.flightKnown) then
        store.flightKnown = {}
    end
    if type(store.flightKnownNames) ~= "table" or isSecretTable(store.flightKnownNames) then
        store.flightKnownNames = {}
    end
    if type(store.flightSynced) ~= "table" or isSecretTable(store.flightSynced) then
        store.flightSynced = {}
    end
    return store
end

function flightTrack.init()
    local store = flightTrack.store()
    for key in pairs(store.flightKnown) do
        if type(key) ~= "number" then
            store.flightKnown[key] = nil
        end
    end
    for key in pairs(store.flightKnownNames) do
        if type(key) ~= "string" then
            store.flightKnownNames[key] = nil
        end
    end
    for key in pairs(store.flightSynced) do
        if type(key) ~= "number" then
            store.flightSynced[key] = nil
        end
    end
end

function flightTrack.reset()
    local store = flightTrack.store()
    store.flightKnown = {}
    store.flightKnownNames = {}
    store.flightSynced = {}
    flightTrack.hinted = false
end

function flightTrack.pointXY(vector)
    if type(vector) ~= "table" or isSecretTable(vector) then
        return nil
    end

    local x, y
    if type(vector.GetXY) == "function" then
        local ok, valueX, valueY = pcall(vector.GetXY, vector)
        if ok then
            x, y = valueX, valueY
        end
    end
    if x == nil or y == nil then
        x, y = vector.x, vector.y
    end

    x = numberOrNil(x)
    y = numberOrNil(y)
    if not x or not y then
        return nil
    end
    if x < 0 or x > 1 or y < 0 or y > 1 then
        return nil
    end
    return x, y
end

function flightTrack.markNode(nodeID, name)
    local store = flightTrack.store()
    local marked = false

    if not isSecret(nodeID) and type(nodeID) == "number" and nodeID > 0 then
        store.flightKnown[nodeID] = true
        marked = true
    end
    if not isSecret(name) and type(name) == "string" and name ~= "" then
        store.flightKnownNames[name] = true
        marked = true
    end
    return marked
end

function flightTrack.isKnown(nodeID, name)
    local store = flightTrack.store()
    if type(nodeID) == "number" and store.flightKnown[nodeID] then
        return true
    end
    if type(name) == "string" and name ~= "" and store.flightKnownNames[name] then
        return true
    end
    return false
end

function flightTrack.continentOf(mapID)
    if type(mapID) ~= "number" or mapID <= 0 then
        return nil
    end
    if not (C_Map and C_Map.GetMapInfo) then
        return nil
    end

    local continentType = 2
    local mapTypes = Enum and Enum.UIMapType
    if type(mapTypes) == "table" and type(mapTypes.Continent) == "number" then
        continentType = mapTypes.Continent
    end

    local current = mapID
    for _ = 1, 10 do
        local info = pcallValue(C_Map.GetMapInfo, current)
        if type(info) ~= "table" or isSecretTable(info) then
            return nil
        end

        local mapType = info.mapType
        if isSecret(mapType) then
            return nil
        end
        if mapType == continentType then
            return current
        end

        local parent = info.parentMapID
        if isSecret(parent) or type(parent) ~= "number" or parent <= 0 or parent == current then
            return nil
        end
        current = parent
    end
    return nil
end

function flightTrack.mapSynced(mapID)
    local continent = flightTrack.continentOf(mapID)
    if not continent then
        return false, nil
    end
    local store = flightTrack.store()
    return store.flightSynced[continent] and true or false, continent
end

function flightTrack.status(nodeID, name, undiscovered, synced)
    if flightTrack.isKnown(nodeID, name) then
        return "known"
    end
    if undiscovered or synced then
        return "undiscovered"
    end
    return "unknown"
end

function flightTrack.hint()
    if flightTrack.hinted then
        return
    end
    flightTrack.hinted = true
    say(L.FLIGHT_HINT)
end

function flightTrack.taxiStates()
    local current, reachable = 0, 1
    local states = Enum and Enum.FlightPathState
    if type(states) == "table" then
        if type(states.Current) == "number" then
            current = states.Current
        end
        if type(states.Reachable) == "number" then
            reachable = states.Reachable
        end
    end
    return current, reachable
end

function flightTrack.taxiMapID()
    if type(GetTaxiMapID) == "function" then
        local value = numberOrNil(pcallValue(GetTaxiMapID))
        if value and value > 0 then
            return value
        end
    end
    if C_Map and C_Map.GetBestMapForUnit then
        return flightTrack.continentOf(numberOrNil(pcallValue(C_Map.GetBestMapForUnit, "player")))
    end
    return nil
end

function flightTrack.syncTaxiNodes()
    if not (C_TaxiMap and C_TaxiMap.GetAllTaxiNodes) then
        return 0
    end

    local taxiMapID = flightTrack.taxiMapID()
    local nodes
    if taxiMapID then
        nodes = pcallValue(C_TaxiMap.GetAllTaxiNodes, taxiMapID)
    else
        nodes = pcallValue(C_TaxiMap.GetAllTaxiNodes)
    end
    if type(nodes) ~= "table" or isSecretTable(nodes) then
        return 0
    end

    local current, reachable = flightTrack.taxiStates()
    local found = 0

    for index = 1, #nodes do
        local node = nodes[index]
        if type(node) == "table" and not isSecretTable(node) then
            local state = node.state
            if not isSecret(state) and (state == current or state == reachable) then
                if flightTrack.markNode(node.nodeID, node.name) then
                    found = found + 1
                end
            end
        end
    end
    return found
end

function flightTrack.syncLegacyNodes()
    if type(NumTaxiNodes) ~= "function" or type(TaxiNodeGetType) ~= "function"
        or type(TaxiNodeName) ~= "function" then
        return 0
    end

    local total = numberOrNil(pcallValue(NumTaxiNodes))
    if not total or total <= 0 then
        return 0
    end

    local found = 0
    for index = 1, total do
        local kind = pcallValue(TaxiNodeGetType, index)
        if not isSecret(kind) and (kind == "CURRENT" or kind == "REACHABLE") then
            if flightTrack.markNode(nil, pcallValue(TaxiNodeName, index)) then
                found = found + 1
            end
        end
    end
    return found
end

function flightTrack.syncFromTaxiMap()
    local found = 0

    local value = pcallValue(flightTrack.syncTaxiNodes)
    if type(value) == "number" then
        found = found + value
    end
    value = pcallValue(flightTrack.syncLegacyNodes)
    if type(value) == "number" then
        found = found + value
    end

    if found <= 0 then
        return false
    end

    local mapID
    if C_Map and C_Map.GetBestMapForUnit then
        mapID = numberOrNil(pcallValue(C_Map.GetBestMapForUnit, "player"))
    end

    local continent = flightTrack.continentOf(mapID)
    if continent then
        flightTrack.store().flightSynced[continent] = true
    end
    return true
end

function flightTrack.learnFromMessage(message)
    if isSecret(message) or type(message) ~= "string" or message == "" then
        return false
    end
    if isSecret(ERR_NEWTAXIPATH) or type(ERR_NEWTAXIPATH) ~= "string"
        or ERR_NEWTAXIPATH == "" or message ~= ERR_NEWTAXIPATH then
        return false
    end
    if not (C_Map and C_Map.GetBestMapForUnit and C_Map.GetPlayerMapPosition) then
        return false
    end

    local mapID = numberOrNil(pcallValue(C_Map.GetBestMapForUnit, "player"))
    if not mapID then
        return false
    end

    local playerX, playerY = flightTrack.pointXY(
        pcallValue(C_Map.GetPlayerMapPosition, mapID, "player"))
    if not playerX then
        return false
    end

    local nodes = flightNodes(mapID)
    if not nodes then
        return false
    end

    local bestNode
    local bestDistance

    for index = 1, #nodes do
        local node = nodes[index]
        if type(node) == "table" and not isSecretTable(node) then
            local x, y = flightTrack.pointXY(node.position)
            if x then
                local dx = x - playerX
                local dy = y - playerY
                local distance = math.sqrt(dx * dx + dy * dy)
                if not bestDistance or distance < bestDistance then
                    bestDistance = distance
                    bestNode = node
                end
            end
        end
    end

    if not bestNode or not bestDistance or bestDistance > flightTrack.learnRange then
        return false
    end
    return flightTrack.markNode(bestNode.nodeID, bestNode.name)
end

local function playerFlightFaction()
    if type(UnitFactionGroup) ~= "function" then
        return nil
    end
    local group = pcallValue(UnitFactionGroup, "player")
    if isSecret(group) or type(group) ~= "string" then
        return nil
    end
    if group == "Alliance" then
        return FLIGHT_ALLIANCE
    end
    if group == "Horde" then
        return FLIGHT_HORDE
    end
    return nil
end

local function foreignFlightNode(faction, ownFaction)
    if type(faction) ~= "number" or faction == FLIGHT_NEUTRAL then
        return false
    end
    if not ownFaction then
        return false
    end
    return faction ~= ownFaction
end

local function readFlightNode(node)
    if type(node) ~= "table" or isSecretTable(node) then
        return nil
    end

    local x, y = flightTrack.pointXY(node.position)
    if not x then
        return nil
    end

    local undiscovered = node.isUndiscovered
    if isSecret(undiscovered) then
        return nil
    end

    local faction = node.faction
    if isSecret(faction) then
        return nil
    end

    local name = node.name
    if isSecret(name) or type(name) ~= "string" or name == "" then
        name = nil
    end

    local nodeID = node.nodeID
    if isSecret(nodeID) or type(nodeID) ~= "number" or nodeID <= 0 then
        nodeID = nil
    end

    return x, y, name, faction, nodeID, undiscovered == true
end

local function worldMapCanvas()
    if type(WorldMapFrame) ~= "table" then
        return nil
    end

    local canvas
    if type(WorldMapFrame.GetCanvas) == "function" then
        canvas = pcallValue(WorldMapFrame.GetCanvas, WorldMapFrame)
    end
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

local function flightPinEnter(self)
    local tip = ns.tip()
    pcall(function()
        if type(tip) ~= "table" then
            return
        end
        ns.mapTooltipOwner(self)
        tip:AddLine(self.flightName or L.FLIGHT_PIN_NAME)
        if self.flightStatus == "known" then
            tip:AddLine(L.FLIGHT_TIP_KNOWN, 0.2, 1, 0.2)
        elseif self.flightStatus == "undiscovered" then
            tip:AddLine(L.FLIGHT_TIP_UNDISCOVERED, 1, 0.85, 0.2)
        else
            tip:AddLine(L.FLIGHT_TIP_UNKNOWN, 0.9, 0.9, 0.9)
            tip:AddLine(L.FLIGHT_TIP_UNKNOWN_HINT, 0.7, 0.7, 0.7)
        end
        if self.flightFaction then
            tip:AddLine(self.flightFaction, 0.8, 0.8, 0.8)
        end
        if type(ns.waypoints) == "table" and type(ns.waypoints.ownPinMiddle) == "function" then
            tip:AddDoubleLine(L.TIP_MIDDLE, L.TIP_MIDDLE_SET, 1, 0.82, 0, 1, 1, 1)
        end
        tip:Show()
    end)
end

local function flightPinLeave()
    local tip = ns.tip()
    pcall(function()
        if type(tip) == "table" then
            tip:Hide()
        end
    end)
end

local function createFlightPin(canvas)
    local pin = CreateFrame("Frame", nil, canvas)
    pin.texture = pin:CreateTexture(nil, "ARTWORK")
    pin.texture:SetAllPoints(pin)
    pin:EnableMouse(true)
    if type(pin.SetMouseClickEnabled) == "function" then
        pcall(pin.SetMouseClickEnabled, pin, false)
    end
    ns.hoverRegister(pin, flightPinEnter, flightPinLeave)
    pin:Hide()
    return pin
end

ns.flightPinList = function()
    return flightPins
end

local function acquireFlightPin(index, parent)
    local pin = flightPins[index]
    if not pin then
        local ok, created = pcall(createFlightPin, parent)
        if not ok or type(created) ~= "table" then
            return nil
        end
        pin = created
        flightPins[index] = pin
    else
        pcall(function()
            if pin:GetParent() ~= parent then
                pin:SetParent(parent)
            end
        end)
    end
    return pin
end

local function hideFlightPinsFrom(first)
    for index = first, #flightPins do
        local pin = flightPins[index]
        if pin then
            pin.mapActive = false
            pcall(pin.Hide, pin)
        end
    end
end

flightTrack.LEVEL_FRAMES = { "BetterMapsTerrain", "BetterMapsExplore", "BetterMapsCaves", "BetterMapsLabels" }
flightTrack.LEVEL_STEPS = { 1850, 1900, 2000, 2200 }
flightTrack.LEVEL_TOP = 2200
flightTrack.LEVEL_SQUEEZE = 100
flightTrack.LEVEL_CEIL = 10000
flightTrack.LEVEL_CHECK = 1
flightTrack.relayers = 0
flightTrack.lastBase = nil

function flightTrack.frameLevel(frame)
    if type(frame) ~= "table" or type(frame.GetFrameLevel) ~= "function" then
        return nil
    end
    return numberOrNil(pcallValue(frame.GetFrameLevel, frame))
end

function flightTrack.explorationPin()
    local terrain = ns.mapTerrain
    if type(terrain) ~= "table" or type(terrain.explorationPin) ~= "function" then
        return nil
    end
    local pin = pcallValue(terrain.explorationPin)
    if type(pin) ~= "table" then
        return nil
    end
    return pin
end

function flightTrack.levelBase(parent)
    local base = flightTrack.frameLevel(parent) or 0
    local names = flightTrack.LEVEL_FRAMES
    for index = 1, #names do
        local level = flightTrack.frameLevel(rawget(_G, names[index]))
        if level and level > base then
            base = level
        end
    end
    local level = flightTrack.frameLevel(flightTrack.explorationPin())
    if level and level > base then
        base = level
    end
    return base
end

function flightTrack.levelRank(step)
    local steps = flightTrack.LEVEL_STEPS
    for index = 1, #steps do
        if step <= steps[index] then
            return index
        end
    end
    return #steps + 1
end

function flightTrack.levelFor(base, step)
    local room = FLIGHT_LEVEL_MAX - base
    if room >= flightTrack.LEVEL_TOP then
        return base + step
    end
    if room >= flightTrack.LEVEL_SQUEEZE then
        return base + math.max(1, math.floor(step * room / flightTrack.LEVEL_TOP))
    end
    return math.min(base + flightTrack.levelRank(step), flightTrack.LEVEL_CEIL)
end

local function layerFlightPin(pin, parent, step)
    pcall(function()
        local strata = parent:GetFrameStrata()
        if not isSecret(strata) and type(strata) == "string" then
            pin:SetFrameStrata(strata)
        end
    end)
    pcall(function()
        local level = flightTrack.levelFor(flightTrack.levelBase(parent), step)
        if flightTrack.frameLevel(pin) ~= level then
            pin:SetFrameLevel(level)
        end
    end)
end

function flightTrack.clipFrame(canvas)
    if type(WorldMapFrame) ~= "table" then
        return nil
    end
    local container = WorldMapFrame.ScrollContainer
    if type(container) == "table" and type(container.GetLeft) == "function" then
        return container, "scroll"
    end
    if type(canvas) == "table" and type(canvas.GetParent) == "function" then
        local parent = pcallValue(canvas.GetParent, canvas)
        if type(parent) == "table" and type(parent.GetLeft) == "function" then
            return parent, "parent"
        end
    end
    return WorldMapFrame, "world"
end

function flightTrack.viewport(canvas)
    if type(WorldMapFrame) ~= "table" then
        return nil
    end
    if type(canvas) == "table" and type(canvas.GetLeft) == "function" and type(canvas.GetScale) == "function" then
        return canvas, "canvas"
    end
    return flightTrack.clipFrame(canvas)
end

flightTrack.geo = { ok = false }

function flightTrack.readGeometry()
    local geo = flightTrack.geo
    geo.ok = false
    local canvas = worldMapCanvas()
    if not canvas then
        return false
    end
    local viewport, kind = flightTrack.clipFrame(canvas)
    if not viewport then
        return false
    end
    geo.canvas, geo.viewport, geo.kind = canvas, viewport, kind
    geo.cLeft = numberOrNil(canvas:GetLeft())
    geo.cTop = numberOrNil(canvas:GetTop())
    geo.cWidth = numberOrNil(canvas:GetWidth())
    geo.cHeight = numberOrNil(canvas:GetHeight())
    geo.cEff = numberOrNil(canvas:GetEffectiveScale())
    geo.vLeft = numberOrNil(viewport:GetLeft())
    geo.vTop = numberOrNil(viewport:GetTop())
    geo.vWidth = numberOrNil(viewport:GetWidth())
    geo.vHeight = numberOrNil(viewport:GetHeight())
    geo.vEff = numberOrNil(viewport:GetEffectiveScale())
    if not (geo.cLeft and geo.cTop and geo.cWidth and geo.cHeight and geo.cEff
        and geo.vLeft and geo.vTop and geo.vWidth and geo.vHeight and geo.vEff) then
        return false
    end
    if geo.cEff <= 0 or geo.vEff <= 0 or geo.cWidth <= 0 or geo.cHeight <= 0 then
        return false
    end
    geo.ok = true
    return true
end

function flightTrack.project(x, y)
    local geo = flightTrack.geo
    if not geo.ok or type(x) ~= "number" or type(y) ~= "number" then
        return nil
    end
    local ox = x * geo.cWidth
    local oy = -y * geo.cHeight
    local vx = (geo.cLeft + ox) * geo.cEff / geo.vEff - geo.vLeft
    local vy = (geo.cTop + oy) * geo.cEff / geo.vEff - geo.vTop
    local inside = vx >= 0 and vx <= geo.vWidth and vy <= 0 and vy >= -geo.vHeight
    return ox, oy, inside
end

function flightTrack.mapPoint(x, y)
    local ok, ready = pcall(flightTrack.readGeometry)
    if not ok or not ready then
        return nil
    end
    return flightTrack.project(x, y)
end
ns.mapPoint = flightTrack.mapPoint

flightTrack.SCALE_EPSILON = 0.0005
flightTrack.anchor = { ok = false }

function flightTrack.readAnchor()
    local anchor = flightTrack.anchor
    anchor.ok = false
    local canvas = worldMapCanvas()
    if not canvas then
        return false
    end
    local scale = numberOrNil(pcallValue(canvas.GetScale, canvas))
    if not scale or scale <= 0 then
        scale = 1
    end
    local width = numberOrNil(pcallValue(canvas.GetWidth, canvas))
    local height = numberOrNil(pcallValue(canvas.GetHeight, canvas))
    if not width or not height or width <= 0 or height <= 0 then
        return false
    end
    anchor.canvas, anchor.scale, anchor.width, anchor.height = canvas, scale, width, height
    anchor.ok = true
    return true
end

function flightTrack.placePin(pin, fresh)
    if not pin.mapActive then
        return
    end
    if fresh then
        pcall(flightTrack.readAnchor)
    end
    local anchor = flightTrack.anchor
    local x, y = pin.mapX, pin.mapY
    if not anchor.ok or type(x) ~= "number" or type(y) ~= "number" or x < 0 or x > 1 or y < 0 or y > 1 then
        pin.mapOffsetX, pin.mapOffsetY = nil, nil
        pin.mapAnchorParent = nil
        pin:Hide()
        return
    end
    local canvas, scale = anchor.canvas, pin.mapCanvasScale
    if not scale or math.abs(anchor.scale - scale) > flightTrack.SCALE_EPSILON then
        scale = anchor.scale
        pin:SetScale(1 / scale)
        pin.mapCanvasScale = scale
        pin.mapScaleApplied = 1 / scale
    end
    if pin.mapAnchorParent ~= canvas or pin.mapAnchorX ~= x or pin.mapAnchorY ~= y
        or pin.mapAnchorScale ~= scale or pin.mapAnchorWidth ~= anchor.width
        or pin.mapAnchorHeight ~= anchor.height then
        local ox = x * anchor.width * scale
        local oy = -y * anchor.height * scale
        pin:ClearAllPoints()
        pin:SetPoint("CENTER", canvas, "TOPLEFT", ox, oy)
        pin.mapOffsetX, pin.mapOffsetY = ox, oy
        pin.mapAnchorParent, pin.mapAnchorX, pin.mapAnchorY = canvas, x, y
        pin.mapAnchorScale, pin.mapAnchorWidth, pin.mapAnchorHeight = scale, anchor.width, anchor.height
    end
    pin:Show()
end
ns.mapPlacePin = flightTrack.placePin
ns.mapViewport = flightTrack.viewport
ns.mapLayerPin = layerFlightPin
ns.mapLevelBase = flightTrack.levelBase
ns.mapLevelFor = flightTrack.levelFor

local function flightIconTexture(status, foreign)
    if foreign then
        return FLIGHT_TEXTURES.other
    end
    return FLIGHT_TEXTURES[status] or FLIGHT_TEXTURES.unknown
end

local function flightSizeValue()
    local size = C.db.flightSize
    if type(size) ~= "number" or size < FLIGHT_SIZE_MIN or size > FLIGHT_SIZE_MAX then
        return C.defaults.flightSize
    end
    return size
end

local function updateFlightPins()
    local canvas = worldMapCanvas()
    if not C.db.flight or not canvas or not frameIsShown(WorldMapFrame) or flightTrack.suppressed() then
        hideFlightPinsFrom(1)
        return
    end

    local mapID
    if type(WorldMapFrame.GetMapID) == "function" then
        mapID = numberOrNil(pcallValue(WorldMapFrame.GetMapID, WorldMapFrame))
    end

    local nodes = flightNodes(mapID)
    local viewport = flightTrack.viewport(canvas)
    if not nodes or not viewport then
        hideFlightPinsFrom(1)
        return
    end

    local size = flightSizeValue()
    local ownFaction = playerFlightFaction()
    local synced, continent = flightTrack.mapSynced(mapID)
    local used = 0

    for index = 1, #nodes do
        local x, y, name, faction, nodeID, undiscovered = readFlightNode(nodes[index])
        if x then
            local foreign = foreignFlightNode(faction, ownFaction)
            if not foreign or C.db.flightAll then
                local pin = acquireFlightPin(used + 1, viewport)
                if pin then
                    local status = flightTrack.status(nodeID, name, undiscovered, synced)
                    used = used + 1
                    pin.flightName = name
                    pin.flightStatus = status
                    if foreign then
                        pin.flightFaction = FLIGHT_FACTION_NAMES.get(faction)
                    else
                        pin.flightFaction = nil
                    end
                    pin.texture:SetTexture(flightIconTexture(status, foreign))
                    pin.mapX, pin.mapY, pin.mapActive = x, y, true
                    layerFlightPin(pin, viewport, FLIGHT_LEVEL_STEP)
                    pin:SetSize(size, size)
                end
            end
        end
    end

    hideFlightPinsFrom(used + 1)

    flightTrack.readAnchor()
    for index = 1, used do
        flightTrack.placePin(flightPins[index])
    end

    if continent and not synced and used > 0 then
        flightTrack.hint()
    end
end

flightTrack.REFRESH = 0.5
flightTrack.PAUSE = 2
flightTrack.clients = {}

function flightTrack.registerClient(client)
    if type(client) == "table" then
        if type(client.name) == "string" and type(ns.perfWrap) == "function" then
            client.reposition = ns.perfWrap("pins:" .. client.name, client.reposition)
        end
        flightTrack.clients[#flightTrack.clients + 1] = client
    end
end
ns.mapDriverRegister = flightTrack.registerClient

function flightTrack.callClients(field)
    local clients = flightTrack.clients
    for index = 1, #clients do
        local fn = clients[index][field]
        if type(fn) == "function" then
            pcall(fn)
        end
    end
end

function flightTrack.rebuildAll()
    pcall(updateFlightPins)
    flightTrack.callClients("rebuild")
end

function flightTrack.relayerAll(canvas)
    for index = 1, #flightPins do
        local pin = flightPins[index]
        if pin.mapActive then
            layerFlightPin(pin, canvas, FLIGHT_LEVEL_STEP)
        end
    end
    local clients = flightTrack.clients
    for index = 1, #clients do
        local client = clients[index]
        local fn = client.relayer
        if type(fn) ~= "function" then
            fn = client.rebuild
        end
        if type(fn) == "function" then
            pcall(fn)
        end
    end
    flightTrack.relayers = flightTrack.relayers + 1
end

function flightTrack.checkLevels()
    local canvas = worldMapCanvas()
    if not canvas then
        return false
    end
    local base = flightTrack.levelBase(canvas)
    if base == flightTrack.lastBase then
        return false
    end
    flightTrack.lastBase = base
    flightTrack.relayerAll(canvas)
    return true
end

function flightTrack.hideAll()
    flightTrack.placeDirty = true
    hideFlightPinsFrom(1)
    flightTrack.callClients("hide")
end

function flightTrack.suppressed()
    return type(ns.overlaysSuppressed) == "function" and ns.overlaysSuppressed() == true
end

function flightTrack.overlaysChanged(suppressed)
    if suppressed then
        flightTrack.hideAll()
        return
    end
    local driver = flightTrack.driver
    if driver then
        driver.mapID = nil
        driver.sinceRefresh = flightTrack.REFRESH
    end
    if type(ns.mapQuiet) == "function" and ns.mapQuiet("pins") then
        return
    end
    flightTrack.rebuildAll()
end

flightTrack.placed = { ok = false }
flightTrack.placeSkips = 0
flightTrack.placeRuns = 0

function flightTrack.zoomPercent()
    if type(WorldMapFrame.GetCanvasZoomPercent) ~= "function" then
        return nil
    end
    return numberOrNil(pcallValue(WorldMapFrame.GetCanvasZoomPercent, WorldMapFrame))
end

function flightTrack.anchorMoved()
    local anchor, placed = flightTrack.anchor, flightTrack.placed
    local zoom = flightTrack.zoomPercent()
    if placed.ok == anchor.ok and placed.canvas == anchor.canvas and placed.scale == anchor.scale
        and placed.width == anchor.width and placed.height == anchor.height and placed.zoom == zoom
        and not flightTrack.placeDirty then
        return false
    end
    placed.ok, placed.canvas, placed.scale = anchor.ok, anchor.canvas, anchor.scale
    placed.width, placed.height, placed.zoom = anchor.width, anchor.height, zoom
    flightTrack.placeDirty = false
    return true
end

function ns.mapPinsDirty()
    flightTrack.placeDirty = true
end

function flightTrack.driverStep(elapsed)
    local driver = flightTrack.driver
    if type(ns.mapQuiet) == "function" and ns.mapQuiet("pins") then
        if not driver.quiet then
            driver.quiet = true
            flightTrack.hideAll()
        end
        return
    end
    if driver.quiet then
        driver.quiet = false
        driver.mapID = nil
    end
    if flightTrack.suppressed() then
        if not driver.hidden then
            driver.hidden = true
            flightTrack.hideAll()
        end
        return
    end
    if driver.hidden then
        driver.hidden = false
        driver.mapID = nil
    end
    driver.sinceRefresh = driver.sinceRefresh + elapsed
    local mapID = numberOrNil(pcallValue(WorldMapFrame.GetMapID, WorldMapFrame))
    local changed = false
    if driver.sinceRefresh >= flightTrack.REFRESH or mapID ~= driver.mapID then
        driver.sinceRefresh = 0
        driver.mapID = mapID
        flightTrack.rebuildAll()
        changed = true
    end
    driver.sinceLevel = (driver.sinceLevel or 0) + elapsed
    if driver.sinceLevel >= flightTrack.LEVEL_CHECK then
        driver.sinceLevel = 0
        if flightTrack.checkLevels() then
            changed = true
        end
    end

    flightTrack.readAnchor()
    if not flightTrack.anchorMoved() and not changed then
        flightTrack.placeSkips = flightTrack.placeSkips + 1
        return
    end
    flightTrack.placeRuns = flightTrack.placeRuns + 1
    for index = 1, #flightPins do
        flightTrack.placePin(flightPins[index])
    end
    local clients = flightTrack.clients
    for index = 1, #clients do
        local reposition = clients[index].reposition
        if type(reposition) == "function" then
            reposition()
        end
    end
end

if type(ns.perfWrap) == "function" then
    flightTrack.driverStep = ns.perfWrap("pins", flightTrack.driverStep)
end

function flightTrack.ensureDriver()
    if flightTrack.driver or type(WorldMapFrame) ~= "table" or type(CreateFrame) ~= "function" then
        return
    end
    local driver = CreateFrame("Frame", nil, WorldMapFrame)
    driver.sinceRefresh = flightTrack.REFRESH
    driver.pause = 0
    driver.mapID = nil
    driver:SetScript("OnUpdate", function(self, elapsed)
        elapsed = numberOrNil(elapsed) or 0
        if self.pause > 0 then
            self.pause = self.pause - elapsed
            return
        end
        local ok, err = pcall(flightTrack.driverStep, elapsed)
        if not ok then
            flightTrack.lastError = tostring(err)
            self.pause = flightTrack.PAUSE
        end
    end)
    if type(ns.onMapHide) == "function" then
        ns.onMapHide(function()
            pcall(flightTrack.hideAll)
        end)
    end
    if type(ns.onOverlaysChanged) == "function" then
        ns.onOverlaysChanged(flightTrack.overlaysChanged)
    end
    flightTrack.driver = driver
end

local function setupFlightPins()
    pcall(flightTrack.ensureDriver)
    if flightHooked then
        return
    end
    if type(WorldMapFrame) ~= "table" or not worldMapCanvas() then
        return
    end
    if type(ns.onMapShow) == "function" then
        ns.onMapShow(function()
            refreshFlightPins()
        end)
        ns.onMapHide(function()
            refreshFlightPins()
        end)
    end

    flightHooked = true
end

local function tryFlightSetup()
    pcall(setupFlightPins)
end

function refreshFlightPins()
    tryFlightSetup()
    pcall(updateFlightPins)
end

function flightTrack.debug()
    local unreadable = L.MAPDBG_UNREADABLE
    local function num(value)
        value = numberOrNil(value)
        if not value then
            return unreadable
        end
        return string.format("%.2f", value)
    end
    local function text(value)
        if isSecret(value) or type(value) ~= "string" or value == "" then
            return unreadable
        end
        return value
    end
    local function call(object, method)
        if type(object) ~= "table" or type(object[method]) ~= "function" then
            return nil
        end
        return pcallValue(object[method], object)
    end

    if not frameIsShown(WorldMapFrame) then
        say(L.MAPDBG_CLOSED)
        return
    end

    local mapID = numberOrNil(call(WorldMapFrame, "GetMapID"))
    local mapName, parentID
    if mapID and C_Map and type(C_Map.GetMapInfo) == "function" then
        local info = pcallValue(C_Map.GetMapInfo, mapID)
        if type(info) == "table" and not isSecretTable(info) then
            mapName = info.name
            parentID = info.parentMapID
        end
    end
    say(string.format(L.MAPDBG_MAP, tostring(mapID or unreadable), text(mapName),
        tostring(numberOrNil(parentID) or unreadable)))

    local canvas = worldMapCanvas()
    say(string.format(L.MAPDBG_CANVAS, num(call(canvas, "GetWidth")), num(call(canvas, "GetHeight")),
        num(call(canvas, "GetScale")), num(call(canvas, "GetEffectiveScale")),
        num(call(canvas, "GetLeft")), num(call(canvas, "GetTop"))))

    local viewport, kind = flightTrack.viewport(canvas)
    local kindNames = { canvas = "ScrollContainer.Child", scroll = "ScrollContainer",
        parent = L.MAPDBG_KIND_PARENT, world = "WorldMapFrame" }
    say(string.format(L.MAPDBG_VIEWPORT, tostring(kindNames[kind] or unreadable),
        num(call(viewport, "GetWidth")), num(call(viewport, "GetHeight")),
        num(call(viewport, "GetEffectiveScale")), num(call(viewport, "GetLeft")),
        num(call(viewport, "GetTop"))))
    say(string.format(L.MAPDBG_LAYER, text(call(viewport, "GetFrameStrata")),
        num(call(viewport, "GetFrameLevel"))))

    local nodes = flightNodes(mapID)
    local total, valid, inside = 0, 0, 0
    local ready = pcall(flightTrack.readGeometry) and flightTrack.geo.ok
    if nodes then
        total = #nodes
        for index = 1, total do
            local x, y = readFlightNode(nodes[index])
            if x then
                valid = valid + 1
                if ready then
                    local _, _, visible = flightTrack.project(x, y)
                    if visible then
                        inside = inside + 1
                    end
                end
            end
        end
    end
    local shown = 0
    for index = 1, #flightPins do
        if frameIsShown(flightPins[index]) then
            shown = shown + 1
        end
    end
    say(string.format(L.MAPDBG_FLIGHT, tostring(total), tostring(valid), tostring(inside),
        tostring(shown)))

    local pin = flightPins[1]
    if pin and pin.mapActive then
        say(string.format(L.MAPDBG_FLIGHT_FIRST, text(pin.flightName), num(pin.mapX), num(pin.mapY),
            num(pin.mapOffsetX), num(pin.mapOffsetY),
            tostring(frameIsShown(pin) and L.STATE_YES or L.STATE_NO),
            tostring(call(pin, "IsVisible") and L.STATE_YES or L.STATE_NO),
            num(call(pin, "GetFrameLevel"))))
    else
        say(L.MAPDBG_FLIGHT_NONE)
    end
    if not pcall(flightTrack.debugLevels, canvas) then
        say(L.MAPDBG_FAILED)
    end
    if not pcall(flightTrack.debugPins, canvas) then
        say(L.MAPDBG_FAILED)
    end
end

function flightTrack.pinModules()
    local list = { { key = "MAPDBG_MOD_FLIGHT", pins = flightPins, err = flightTrack.lastError } }
    local poi = ns.mapPOI
    if type(poi) == "table" then
        list[#list + 1] = { key = "MAPDBG_MOD_POI", pins = poi.pins, err = poi.lastError }
        list[#list + 1] = { key = "MAPDBG_MOD_EXTRA", pins = poi.extraPins }
    end
    local passages = ns.passages
    if type(passages) == "table" then
        list[#list + 1] = { key = "MAPDBG_MOD_PASSAGES", pins = passages.pins, err = passages.lastError }
    end
    local waypoints = ns.waypoints
    if type(waypoints) == "table" then
        list[#list + 1] = { key = "MAPDBG_MOD_WAYPOINT", pins = { waypoints.pin }, err = waypoints.lastError }
    end
    return list
end
ns.mapPinModules = flightTrack.pinModules

function flightTrack.pinStats(pins, canvas)
    local stats = { pool = 0, active = 0, shown = 0, onCanvas = 0 }
    if type(pins) ~= "table" then
        return stats
    end
    for index = 1, #pins do
        local pin = pins[index]
        if type(pin) == "table" then
            stats.pool = stats.pool + 1
            if pin.mapActive then
                stats.active = stats.active + 1
                stats.first = stats.first or pin
            end
            if frameIsShown(pin) then
                stats.shown = stats.shown + 1
                if canvas and type(pin.GetParent) == "function" and pcallValue(pin.GetParent, pin) == canvas then
                    stats.onCanvas = stats.onCanvas + 1
                end
            end
        end
    end
    return stats
end

function flightTrack.debugText(value)
    local unreadable = L.MAPDBG_UNREADABLE
    if value == nil then
        return "-"
    end
    if isSecret(value) then
        return unreadable
    end
    if type(value) == "number" then
        if value == math.floor(value) then
            return tostring(value)
        end
        return string.format("%.2f", value)
    end
    if type(value) == "boolean" then
        return value and L.STATE_YES or L.STATE_NO
    end
    if type(value) == "string" then
        if value == "" then
            return "-"
        end
        return value
    end
    return unreadable
end

function flightTrack.debugCall(object, method, ...)
    if type(object) ~= "table" or type(object[method]) ~= "function" then
        return nil
    end
    return pcallValue(object[method], object, ...)
end

function flightTrack.frameText(frame)
    local show = flightTrack.debugText
    if type(frame) ~= "table" then
        return L.MAPDBG_LEVEL_NONE
    end
    return string.format(L.MAPDBG_LEVEL_FRAME, show(numberOrNil(flightTrack.debugCall(frame, "GetFrameLevel"))),
        show(flightTrack.debugCall(frame, "GetFrameStrata")),
        frameIsShown(frame) and L.STATE_YES or L.STATE_NO)
end

function flightTrack.debugLevels(canvas)
    local container = type(WorldMapFrame) == "table" and WorldMapFrame.ScrollContainer or nil
    local explore = flightTrack.explorationPin()
    say(string.format(L.MAPDBG_LEVELS, flightTrack.frameText(canvas), flightTrack.frameText(container),
        flightTrack.frameText(explore)))
    local terrain = ns.mapTerrain
    local mode = L.MAPDBG_UNREADABLE
    if type(terrain) == "table" and type(terrain.modeText) == "function" and type(terrain.mode) == "function" then
        mode = flightTrack.debugText(pcallValue(function()
            return terrain.modeText(terrain.mode())
        end))
    end
    say(string.format(L.MAPDBG_LEVELS_TERRAIN, flightTrack.frameText(rawget(_G, "BetterMapsTerrain")), mode))
    say(string.format(L.MAPDBG_LEVELS_OWN, flightTrack.frameText(rawget(_G, "BetterMapsCaves")),
        flightTrack.frameText(rawget(_G, "BetterMapsLabels"))))
    local base = canvas and flightTrack.levelBase(canvas)
    local show = flightTrack.debugText
    if base then
        say(string.format(L.MAPDBG_LEVELS_BASE, show(base), show(flightTrack.levelFor(base, 1850)),
            show(flightTrack.levelFor(base, 1900)), show(flightTrack.levelFor(base, FLIGHT_LEVEL_STEP)),
            show(flightTrack.levelFor(base, 2200)), show(flightTrack.relayers)))
    end
end

function flightTrack.pointText(pin, canvas)
    local show = flightTrack.debugText
    if type(pin.GetPoint) ~= "function" then
        return L.MAPDBG_UNREADABLE
    end
    local ok, point, relative, relativePoint, x, y = pcall(pin.GetPoint, pin, 1)
    if not ok or point == nil then
        return "-"
    end
    local relativeText
    if type(relative) == "table" then
        if canvas and relative == canvas then
            relativeText = "ScrollContainer.Child"
        else
            local name = flightTrack.debugCall(relative, "GetName")
            if not isSecret(name) and type(name) == "string" and name ~= "" then
                relativeText = name
            else
                relativeText = "<" .. show(flightTrack.debugCall(relative, "GetObjectType")) .. ">"
            end
        end
    else
        relativeText = show(relative)
    end
    return string.format(L.MAPDBG_PIN_POINT, show(point), relativeText, show(relativePoint),
        show(numberOrNil(x)), show(numberOrNil(y)))
end

function flightTrack.debugPins(canvas)
    local show = flightTrack.debugText
    local anchor = flightTrack.anchor
    say(string.format(L.MAPDBG_ANCHOR, show(anchor.ok == true), show(numberOrNil(anchor.scale)),
        show(numberOrNil(anchor.width)), show(numberOrNil(anchor.height))))
    local modules = flightTrack.pinModules()
    for index = 1, #modules do
        local module = modules[index]
        local name = L[module.key]
        local stats = flightTrack.pinStats(module.pins, canvas)
        say(string.format(L.MAPDBG_PINS, name, show(stats.pool), show(stats.active), show(stats.shown),
            show(stats.onCanvas)))
        local pin = stats.first
        if pin then
            local width = numberOrNil(flightTrack.debugCall(pin, "GetWidth"))
            local height = numberOrNil(flightTrack.debugCall(pin, "GetHeight"))
            say(string.format(L.MAPDBG_PIN_FIRST, show(numberOrNil(flightTrack.debugCall(pin, "GetFrameLevel"))),
                show(flightTrack.debugCall(pin, "GetFrameStrata")),
                show(numberOrNil(flightTrack.debugCall(pin, "GetScale"))), flightTrack.pointText(pin, canvas),
                show(width), show(height)))
        end
        if module.err ~= nil then
            say(string.format(L.MAPDBG_PIN_ERROR, name, show(tostring(module.err))))
        end
    end
end

function flightTrack.zoomDebug()
    local zoom = ns.mapZoom
    if type(zoom) ~= "table" or type(zoom.debugInfo) ~= "function" then
        say(L.MAPZOOM_UNAVAILABLE)
        return
    end
    local info = pcallValue(zoom.debugInfo)
    if type(info) ~= "table" then
        say(L.MAPDBG_FAILED)
        return
    end
    local unreadable = L.MAPDBG_UNREADABLE
    local function num(value)
        value = numberOrNil(value)
        if not value then
            return unreadable
        end
        return string.format("%.2f", value)
    end
    local function whole(value)
        value = numberOrNil(value)
        if not value then
            return unreadable
        end
        return tostring(math.floor(value + 0.5))
    end
    local hook = info.hooked and tostring(info.hookKind) or L.STATE_NO
    say(string.format(L.MAPDBG_ZOOM, tostring(zoom.factorText(info.factor)), hook))
    if info.lastError then
        say(string.format(L.MAPDBG_ZOOM_ERROR, tostring(info.lastError)))
    end
    say(string.format(L.MAPDBG_ZOOM_LEVELS, tostring(info.levels or 0), num(info.minScale),
        num(info.maxScale), num(info.scale)))
    local layers = type(info.layers) == "table" and info.layers or {}
    if #layers == 0 then
        say(L.MAPDBG_ZOOM_NOLAYERS)
    end
    for index = 1, #layers do
        local layer = layers[index]
        say(string.format(L.MAPDBG_ZOOM_LAYER, tostring(index), whole(layer.layerWidth),
            whole(layer.layerHeight), whole(layer.tileWidth), whole(layer.tileHeight),
            num(layer.minScale), num(layer.maxScale), whole(layer.additionalZoomSteps)))
    end
end

local function flightStatusText(status, foreign, faction)
    local text
    if status == "known" then
        text = L.FLIGHT_STATUS_KNOWN
    elseif status == "undiscovered" then
        text = L.FLIGHT_STATUS_UNDISCOVERED
    else
        text = L.FLIGHT_STATUS_UNKNOWN
    end
    if foreign then
        text = string.format(L.FLIGHT_STATUS_FOREIGN, tostring(text),
            tostring(FLIGHT_FACTION_NAMES.get(faction) or L.FLIGHT_OTHER_FACTION))
    end
    return text
end

local function commandFlights()
    local mapID
    if frameIsShown(WorldMapFrame) and type(WorldMapFrame.GetMapID) == "function" then
        mapID = numberOrNil(pcallValue(WorldMapFrame.GetMapID, WorldMapFrame))
    end
    if not mapID and C_Map and C_Map.GetBestMapForUnit then
        mapID = numberOrNil(pcallValue(C_Map.GetBestMapForUnit, "player"))
    end
    if not mapID then
        say(string.format(L.FLIGHT_MAP, tostring(L.STATE_UNKNOWN)))
        return
    end
    say(string.format(L.FLIGHT_MAP, tostring(mapID)))

    local synced, continent = flightTrack.mapSynced(mapID)
    say(string.format(L.FLIGHT_CONTINENT, tostring(continent or L.STATE_UNKNOWN),
        tostring(synced and L.STATE_YES or L.STATE_NO)))

    local nodes = flightNodes(mapID)
    if not nodes then
        say(L.FLIGHT_NO_DATA)
        return
    end

    local ownFaction = playerFlightFaction()
    local total = #nodes
    local shown = 0
    local skipped = 0
    local counts = { known = 0, undiscovered = 0, unknown = 0 }
    local names = {}

    for index = 1, total do
        local x, _, name, faction, nodeID, undiscovered = readFlightNode(nodes[index])
        if not x then
            skipped = skipped + 1
        else
            local status = flightTrack.status(nodeID, name, undiscovered, synced)
            counts[status] = counts[status] + 1

            local foreign = foreignFlightNode(faction, ownFaction)
            if not foreign or C.db.flightAll then
                shown = shown + 1
            end
            if #names < FLIGHT_LIST_LIMIT then
                names[#names + 1] = string.format(L.FLIGHT_LIST_ENTRY,
                    tostring(name or L.FLIGHT_NO_NAME),
                    tostring(flightStatusText(status, foreign, faction)))
            end
        end
    end

    say(string.format(L.FLIGHT_NODES, tostring(total), tostring(shown)))
    say(string.format(L.FLIGHT_COUNTS, tostring(counts.known),
        tostring(counts.undiscovered), tostring(counts.unknown)))
    if skipped > 0 then
        say(string.format(L.FLIGHT_SKIPPED, tostring(skipped)))
    end
    if counts.unknown > 0 then
        say(L.FLIGHT_UNKNOWN_HINT)
    end
    if not C.db.flight then
        say(L.FLIGHT_DISABLED)
    end
    for index = 1, #names do
        say(names[index])
    end
end

ns.flightTextures = FLIGHT_TEXTURES

ns.mapDriver = {
    track = flightTrack,
    refresh = refreshFlightPins,
    trySetup = tryFlightSetup,
    commandFlights = commandFlights,
    SIZE_MIN = FLIGHT_SIZE_MIN,
    SIZE_MAX = FLIGHT_SIZE_MAX,
}
