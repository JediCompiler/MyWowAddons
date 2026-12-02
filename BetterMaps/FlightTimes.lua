local ADDON, ns = ...
local L = ns.L

local F = {}
ns.flightTimes = F

F.VERSION = "1.36.3"
F.CLICK_GAP = 0.05
F.FLIGHT_GAP = 0.2
F.DRAW_GAP = 0.1
F.SESSION_WINDOW = 5
F.RESUME_WINDOW = 5
F.LAND_RANGE = 0.05
F.MIN_SECONDS = 5
F.TOLERANCE = 0.15
F.MAX_SAMPLES = 5
F.PERK_SPELL = 1225490
F.PERK_FACTOR = 1.2
F.ARRIVED_TIME = 1.5
F.PREVIEW_TIME = 20
F.PREVIEW_SECONDS = 180
F.SAW_PERIOD = 10
F.PAUSE = 2
F.LIST_MAX = 15
F.WIDTH = 200
F.HEIGHT = 20
F.EDGE = 1
F.RIGHT_WIDTH = 92
F.TEXT_PAD = 5
F.TEXTURE = "Interface\\TargetingFrame\\UI-StatusBar"
F.FONTS = { "GameFontHighlightSmall", "GameFontNormalSmall", "GameFontHighlight" }
F.STRATA = "MEDIUM"
F.BAR_NAME = "BetterMapsFlightBar"
F.KEY = "flightTimer"
F.LOCK_KEY = "flightTimerLock"
F.NOTICE_KEY = "flightTimerNotice"
F.POS_KEY = "flightTimerPos"
F.STORE_KEY = "flightTimes"
F.NAMES_KEY = "flightTimeNodes"
F.VAR = "BMAPS_FLIGHTTIMER"
F.LOCK_VAR = "BMAPS_FLIGHTTIMERLOCK"
F.NOTICE_VAR = "BMAPS_FLIGHTTIMERNOTICE"
F.SEP = ">"
F.CURRENT_STATE = 0
F.TAXI_SPEED = 30
F.CALIB_MIN = 0.7
F.CALIB_MAX = 1.4
F.CALIB_ACCEPT_MIN = 0.5
F.CALIB_ACCEPT_MAX = 2
F.CALIB_WEIGHT = 8
F.CALIB_KEY = "flightSpeedFactor"
F.CALIB_COUNT_KEY = "flightSpeedSamples"
F.COLOR_KNOWN = { 0.25, 0.6, 1 }
F.COLOR_OVER = { 1, 0.55, 0.1 }
F.COLOR_LEARN = { 0.2, 0.4, 0.65 }
F.COLOR_ARRIVED = { 0.3, 0.85, 0.35 }
F.COLOR_BACK = { 0, 0, 0, 0.55 }
F.COLOR_EDGE = { 0, 0, 0, 0.9 }
F.COLOR_TITLE = { 1, 0.82, 0 }
F.COLOR_LINE = { 0.85, 0.85, 0.85 }
F.COLOR_HINT = { 0.6, 0.6, 0.6 }
F.POINTS = { TOP = true, BOTTOM = true, LEFT = true, RIGHT = true, CENTER = true,
    TOPLEFT = true, TOPRIGHT = true, BOTTOMLEFT = true, BOTTOMRIGHT = true }
F.EVENTS = { "TAXIMAP_OPENED", "TAXIMAP_CLOSED", "PLAYER_CONTROL_LOST", "PLAYER_CONTROL_GAINED",
    "PLAYER_ENTERING_WORLD", "PLAYER_LOGIN" }
F.ON = { on = true, an = true, ein = true, ["1"] = true }
F.OFF = { off = true, aus = true, ["0"] = true }
F.TOGGLE = { toggle = true, umschalten = true, wechseln = true }
F.LOCK = { sperren = true, lock = true, fixieren = true }
F.RESET = { ["zurücksetzen"] = true, zuruecksetzen = true, reset = true }
F.PREVIEW = { vorschau = true, preview = true }
F.LIST = { liste = true, list = true }
F.CLEAR = { ["löschen"] = true, loeschen = true, clear = true }
F.YES = { ja = true, yes = true }
F.CALIBRATION = { kalibrierung = true, calibration = true, kalibrieren = true }
F.EMPTY = {}
F.NO_FOCUS = {}
for _, words in ipairs({ F.RESET, F.CLEAR }) do
    local lowered = {}
    for word in pairs(words) do
        lowered[#lowered + 1] = string.lower(word)
    end
    for index = 1, #lowered do
        words[lowered[index]] = true
    end
end

F.driver = nil
F.eventFrame = nil
F.bar = nil
F.session = nil
F.flight = nil
F.arrival = nil
F.previewInfo = nil
F.resumeUntil = nil
F.lastOrigin = nil
F.lastLanding = nil
F.lastPath = nil
F.lastCalibration = nil
F.lastError = nil
F.pause = 0
F.clickSince = 0
F.pollSince = 0
F.drawSince = 0
F.focusOne = {}
F.info = { flights = 0, learned = 0, discarded = 0, resumed = 0, clicks = 0 }

function F.isSecret(value)
    if type(ns.isSecret) == "function" then
        return ns.isSecret(value)
    end
    if issecretvalue and issecretvalue(value) then
        return true
    end
    return false
end

function F.isSecretTable(value)
    if type(ns.isSecretTable) == "function" then
        return ns.isSecretTable(value)
    end
    if issecrettable and issecrettable(value) then
        return true
    end
    return false
end

function F.numberOrNil(value)
    if F.isSecret(value) or type(value) ~= "number" then
        return nil
    end
    if value ~= value or value == math.huge or value == -math.huge then
        return nil
    end
    return value
end

function F.textOrNil(value)
    if F.isSecret(value) or type(value) ~= "string" or value == "" then
        return nil
    end
    return value
end

function F.call(object, method, ...)
    if type(object) ~= "table" or F.isSecretTable(object) or type(object[method]) ~= "function" then
        return nil
    end
    local ok, value = pcall(object[method], object, ...)
    if ok and not F.isSecret(value) then
        return value
    end
    return nil
end

function F.try(object, method, ...)
    if type(object) ~= "table" or type(object[method]) ~= "function" then
        return false
    end
    return pcall(object[method], object, ...)
end

function F.field(object, key)
    if type(object) ~= "table" or F.isSecretTable(object) then
        return nil
    end
    local ok, value = pcall(function()
        return object[key]
    end)
    if not ok or F.isSecret(value) then
        return nil
    end
    return value
end

function F.api(name)
    local fn = rawget(_G, name)
    if type(fn) == "function" then
        return fn
    end
    return nil
end

function F.callApi(name, ...)
    local fn = F.api(name)
    if not fn then
        return nil
    end
    local ok, value = pcall(fn, ...)
    if not ok or F.isSecret(value) then
        return nil
    end
    return value
end

function F.apiTable(name, method)
    local api = rawget(_G, name)
    if type(api) ~= "table" or F.isSecretTable(api) or type(api[method]) ~= "function" then
        return nil
    end
    return api[method]
end

function F.say(text)
    if type(ns.say) == "function" then
        ns.say(text)
    elseif type(print) == "function" then
        print(text)
    end
end

function F.remember(err)
    local ok, text = pcall(tostring, err)
    F.lastError = ok and text or "?"
    local core = ns.core
    if type(core) == "table" and type(core.fail) == "function" then
        pcall(core.fail, "FlightTimes", F.lastError)
    elseif type(ns.errorLog) == "table" and type(ns.errorLog.module) == "function" then
        pcall(ns.errorLog.module, "FlightTimes", F.lastError)
    end
end

function F.safe(fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            F.remember(err)
        end
    end
end

function F.db()
    if type(ns.getDB) == "function" then
        local ok, db = pcall(ns.getDB)
        if ok and type(db) == "table" and not F.isSecretTable(db) then
            return db
        end
    end
    return F.EMPTY
end

function F.flag(key, default)
    local value = F.db()[key]
    if F.isSecret(value) or type(value) ~= "boolean" then
        return default
    end
    return value
end

function F.enabled()
    return F.flag(F.KEY, true)
end

function F.locked()
    return F.flag(F.LOCK_KEY, false)
end

function F.noticeOn()
    return F.flag(F.NOTICE_KEY, true)
end

function F.now()
    local value = F.numberOrNil(F.callApi("GetTime"))
    return value or 0
end

function F.store()
    local db = F.db()
    if db == F.EMPTY then
        return nil
    end
    local list = db[F.STORE_KEY]
    if type(list) ~= "table" or F.isSecretTable(list) then
        list = {}
        db[F.STORE_KEY] = list
    end
    return list
end

function F.nameStore()
    local db = F.db()
    if db == F.EMPTY then
        return nil
    end
    local list = db[F.NAMES_KEY]
    if type(list) ~= "table" or F.isSecretTable(list) then
        list = {}
        db[F.NAMES_KEY] = list
    end
    return list
end

function F.record(entry)
    if type(entry) == "number" then
        local seconds = F.numberOrNil(entry)
        if seconds and seconds > 0 then
            return seconds, 0
        end
        return nil
    end
    if type(entry) ~= "table" or F.isSecretTable(entry) then
        return nil
    end
    local seconds, count = F.numberOrNil(entry.d), F.numberOrNil(entry.n)
    if not seconds or seconds <= 0 then
        return nil
    end
    if not count or count < 1 then
        count = 1
    end
    return seconds, math.floor(count)
end

function F.clean()
    local store = F.store()
    if store then
        for key, entry in pairs(store) do
            if type(key) ~= "string" or F.isSecret(key) or not string.find(key, F.SEP, 1, true)
                or type(entry) ~= "table" or not F.record(entry) then
                store[key] = nil
            end
        end
    end
    local names = F.nameStore()
    if names then
        for key, name in pairs(names) do
            if type(key) ~= "string" or F.isSecret(key) or not F.textOrNil(name) then
                names[key] = nil
            end
        end
    end
end

function F.routeKey(origin, dest)
    if type(origin) ~= "string" or type(dest) ~= "string" or origin == "" or dest == "" then
        return nil
    end
    return origin .. F.SEP .. dest
end

function F.speedFactor()
    local db = F.db()
    local value = F.numberOrNil(db[F.CALIB_KEY])
    if not value or value < F.CALIB_MIN or value > F.CALIB_MAX then
        return 1
    end
    return value
end

function F.speedSamples()
    local value = F.numberOrNil(F.db()[F.CALIB_COUNT_KEY])
    if not value or value < 0 then
        return 0
    end
    return math.floor(value)
end

function F.pathEdge(from, to)
    local paths = ns.flightPaths
    local list = type(paths) == "table" and paths[from] or nil
    local length = type(list) == "table" and F.numberOrNil(list[to]) or nil
    if not length or length <= 0 then
        return nil
    end
    local delays = ns.flightPathDelays
    local delayList = type(delays) == "table" and delays[from] or nil
    local delay = type(delayList) == "table" and F.numberOrNil(delayList[to]) or nil
    if not delay or delay < 0 then
        delay = 0
    end
    return length, delay
end

function F.pathTime(path)
    if type(path) ~= "table" or not path.length then
        return nil
    end
    return path.length / (F.TAXI_SPEED * F.speedFactor()) + path.delay
end

function F.lookup(origin, dest, path)
    local key = F.routeKey(origin, dest)
    if key then
        local store = F.store()
        local seconds, count = F.record(store and store[key])
        if seconds then
            return seconds, count, "learned"
        end
    end
    local seconds = F.pathTime(path)
    if seconds and seconds > 0 then
        return seconds, 0, "seed"
    end
    return nil
end

function F.learnedCount()
    local count = 0
    local store = F.store()
    if store then
        for _ in pairs(store) do
            count = count + 1
        end
    end
    return count
end

function F.seedCount()
    local count = 0
    local paths = ns.flightPaths
    if type(paths) ~= "table" then
        return 0
    end
    for _, list in pairs(paths) do
        if type(list) == "table" then
            for _ in pairs(list) do
                count = count + 1
            end
        end
    end
    return count
end

function F.cleanName(name)
    name = F.textOrNil(name)
    if not name then
        return nil
    end
    local head = string.match(name, "^([^,]+)") or name
    head = string.match(head, "^%s*(.-)%s*$")
    if head == nil or head == "" then
        return nil
    end
    return head
end

function F.nodeKey(nodeID, name)
    nodeID = F.numberOrNil(nodeID)
    if nodeID and nodeID > 0 then
        return "n" .. math.floor(nodeID)
    end
    return F.cleanName(name)
end

function F.makeNode(slot, name, nodeID)
    name = F.cleanName(name)
    nodeID = F.numberOrNil(nodeID)
    if nodeID and nodeID <= 0 then
        nodeID = nil
    end
    local key = F.nodeKey(nodeID, name)
    if not key then
        return nil
    end
    return { slot = slot, name = name, nodeID = nodeID and math.floor(nodeID) or nil, key = key }
end

function F.rememberName(node)
    if type(node) ~= "table" or not node.key or not node.name then
        return
    end
    local names = F.nameStore()
    if names and names[node.key] ~= node.name then
        names[node.key] = node.name
    end
end

function F.nameOf(key)
    if type(key) ~= "string" then
        return "?"
    end
    local names = F.nameStore()
    local name = names and F.textOrNil(names[key])
    if name then
        return name
    end
    if string.find(key, "^n%d+$") then
        return key
    end
    return key
end

function F.taxiStates()
    local states = rawget(_G, "Enum")
    states = type(states) == "table" and F.field(states, "FlightPathState") or nil
    local current = type(states) == "table" and F.numberOrNil(F.field(states, "Current")) or nil
    return current or F.CURRENT_STATE
end

function F.taxiMapID()
    local value = F.numberOrNil(F.callApi("GetTaxiMapID"))
    if value and value > 0 then
        return value
    end
    return nil
end

function F.readNodes()
    local fn = F.apiTable("C_TaxiMap", "GetAllTaxiNodes")
    if not fn then
        return nil
    end
    local mapID = F.taxiMapID()
    local ok, list
    if mapID then
        ok, list = pcall(fn, mapID)
    else
        ok, list = pcall(fn)
    end
    if not ok or type(list) ~= "table" or F.isSecretTable(list) then
        return nil
    end
    local out = {}
    for index = 1, #list do
        local node = list[index]
        if type(node) == "table" and not F.isSecretTable(node) then
            local slot = F.numberOrNil(F.field(node, "slotIndex"))
            out[#out + 1] = {
                nodeID = F.numberOrNil(F.field(node, "nodeID")),
                name = F.cleanName(F.field(node, "name")),
                slot = slot and math.floor(slot) or nil,
                state = F.numberOrNil(F.field(node, "state")),
            }
        end
    end
    return out
end

function F.matchNode(nodes, slot, name)
    if type(nodes) ~= "table" then
        return nil
    end
    if slot then
        for index = 1, #nodes do
            local node = nodes[index]
            if node.slot == slot then
                if not name or not node.name or node.name == name then
                    return node
                end
                break
            end
        end
    end
    if name then
        for index = 1, #nodes do
            local node = nodes[index]
            if node.name == name then
                return node
            end
        end
    end
    return nil
end

function F.slotType(slot)
    local value = F.callApi("TaxiNodeGetType", slot)
    if type(value) == "string" then
        return value
    end
    return nil
end

function F.slotName(slot)
    return F.cleanName(F.callApi("TaxiNodeName", slot))
end

function F.nodeForSlot(slot, nodes)
    local name = F.slotName(slot)
    local node = F.matchNode(nodes, slot, name)
    if not name and node then
        name = node.name
    end
    return F.makeNode(slot, name, node and node.nodeID)
end

function F.hops(slot)
    local value = F.numberOrNil(F.callApi("GetNumRoutes", slot))
    if not value or value < 0 then
        return nil
    end
    return math.floor(value)
end

function F.route(slot, hops)
    local stops = {}
    if not hops or hops < 2 or not F.api("TaxiGetNodeSlot") then
        return stops
    end
    for hop = 2, hops do
        local stop = F.numberOrNil(F.callApi("TaxiGetNodeSlot", slot, hop, true))
        local name = stop and F.slotName(math.floor(stop))
        if name then
            stops[#stops + 1] = name
        end
    end
    return stops
end

function F.hopSlots(slot, hops, origin)
    local slots = {}
    if not hops or hops < 1 then
        return nil
    end
    for hop = 1, hops do
        local stop = F.numberOrNil(F.callApi("TaxiGetNodeSlot", slot, hop, true))
        if not stop and hop == 1 and origin then
            stop = origin
        end
        if not stop then
            return nil
        end
        slots[#slots + 1] = math.floor(stop)
    end
    if slots[1] ~= origin then
        return nil
    end
    slots[#slots + 1] = slot
    return slots
end

function F.pathFor(slot, hops, session)
    local origin = session and session.origin
    if not origin or not origin.slot then
        return nil
    end
    local slots = F.hopSlots(slot, hops, origin.slot)
    if not slots then
        return nil
    end
    local ids, names = {}, {}
    for index = 1, #slots do
        local node = index == 1 and origin or F.nodeForSlot(slots[index], session.nodes)
        if not node or not node.nodeID then
            return nil
        end
        ids[index], names[index] = node.nodeID, node.name or node.key
    end
    local length, delay = 0, 0
    for index = 2, #ids do
        local edge, wait = F.pathEdge(ids[index - 1], ids[index])
        if not edge then
            return { ids = ids, names = names, missing = index - 1 }
        end
        length, delay = length + edge, delay + wait
    end
    return { ids = ids, names = names, length = length, delay = delay }
end

function F.currentNode(nodes)
    local total = F.numberOrNil(F.callApi("NumTaxiNodes"))
    if total and total > 0 then
        for slot = 1, math.floor(total) do
            if F.slotType(slot) == "CURRENT" then
                return F.nodeForSlot(slot, nodes)
            end
        end
    end
    if type(nodes) == "table" then
        local current = F.taxiStates()
        for index = 1, #nodes do
            local node = nodes[index]
            if node.state == current then
                return F.makeNode(node.slot, node.name, node.nodeID)
            end
        end
    end
    return nil
end

function F.sessionValid(now)
    local session = F.session
    if not session then
        return false
    end
    if session.open then
        return true
    end
    return session.closed ~= nil and (now or F.now()) - session.closed <= F.SESSION_WINDOW
end

function F.slotInfo(slot)
    local session = F.session
    if not session then
        return nil
    end
    local cached = session.slots[slot]
    if cached ~= nil then
        return cached or nil
    end
    local info = F.nodeForSlot(slot, session.nodes)
    if info then
        info.kind = F.slotType(slot)
        info.hops = F.hops(slot)
        info.route = F.route(slot, info.hops)
        info.path = F.pathFor(slot, info.hops, session)
    end
    session.slots[slot] = info or false
    return info
end

function F.focusList()
    local fn = F.api("GetMouseFoci")
    if fn then
        local ok, list = pcall(fn)
        if ok and type(list) == "table" and not F.isSecretTable(list) then
            return list
        end
        return F.NO_FOCUS
    end
    fn = F.api("GetMouseFocus")
    if fn then
        local ok, frame = pcall(fn)
        if ok and type(frame) == "table" and not F.isSecretTable(frame) then
            F.focusOne[1] = frame
            return F.focusOne
        end
    end
    return F.NO_FOCUS
end

function F.slotOfFrame(frame)
    if type(frame) ~= "table" or F.isSecretTable(frame) then
        return nil
    end
    local name = F.textOrNil(F.call(frame, "GetName"))
    if name then
        local number = string.match(name, "^TaxiButton(%d+)$")
        if number then
            local id = F.numberOrNil(F.call(frame, "GetID"))
            if id and id > 0 then
                return math.floor(id)
            end
            return tonumber(number)
        end
    end
    local data = F.field(frame, "taxiNodeData")
    if type(data) == "table" and not F.isSecretTable(data) then
        local slot = F.numberOrNil(F.field(data, "slotIndex"))
        if slot and slot > 0 then
            return math.floor(slot)
        end
    end
    local id = F.numberOrNil(F.call(frame, "GetID"))
    if id and id > 0 then
        local parentName = F.textOrNil(F.call(F.call(frame, "GetParent"), "GetName"))
        if parentName == "TaxiRouteMap" or parentName == "TaxiFrame" then
            return math.floor(id)
        end
    end
    return nil
end

function F.focusTarget()
    local list = F.focusList()
    for index = 1, #list do
        local slot = F.slotOfFrame(list[index])
        if slot then
            local info = F.slotInfo(slot)
            if info and info.kind == "REACHABLE" then
                return info
            end
        end
    end
    return nil
end

function F.pollClick()
    local session = F.session
    if not session or not session.open then
        return
    end
    local target = F.focusTarget()
    if not target then
        return
    end
    session.hovered = target
    if F.callApi("IsMouseButtonDown", "LeftButton") == true then
        if session.picked ~= target then
            F.info.clicks = F.info.clicks + 1
        end
        session.picked = target
    end
end

function F.openSession()
    local nodes = F.readNodes()
    local origin = F.currentNode(nodes)
    F.rememberName(origin)
    F.session = { origin = origin, nodes = nodes, slots = {}, opened = F.now(), open = true }
    if origin then
        F.lastOrigin = origin
    end
    F.clickSince = 0
    F.wake()
end

function F.closeSession()
    local session = F.session
    if not session then
        return
    end
    if session.open then
        pcall(F.pollClick)
    end
    session.open = false
    session.closed = F.now()
    F.wake()
end

function F.perkActive()
    local fn = F.api("IsPlayerSpell")
    if not fn then
        return false
    end
    local ok, value = pcall(fn, F.PERK_SPELL)
    if not ok or F.isSecret(value) then
        return false
    end
    return value == true
end

function F.onTaxi()
    local fn = F.api("UnitOnTaxi")
    if not fn then
        return nil
    end
    local ok, value = pcall(fn, "player")
    if not ok or F.isSecret(value) then
        return nil
    end
    return value == true
end

function F.factor(perk)
    if perk then
        return F.PERK_FACTOR
    end
    return 1
end

function F.takeoff()
    local session = F.session
    F.session = nil
    local origin = session and session.origin or nil
    local dest, destSource = nil, nil
    if session and session.picked then
        dest, destSource = session.picked, "click"
    elseif session and session.hovered then
        dest, destSource = session.hovered, "hover"
    end
    if origin and dest and origin.key == dest.key then
        dest, destSource = nil, nil
    end
    F.rememberName(dest)
    local perk = F.perkActive()
    local flight = { start = F.now(), origin = origin, dest = dest, destSource = destSource, perk = perk,
        hops = dest and dest.hops or nil, route = dest and dest.route or {}, path = dest and dest.path or nil }
    F.lastPath = flight.path
    if origin and dest then
        local seconds, count, source = F.lookup(origin.key, dest.key, flight.path)
        if seconds then
            flight.normal = seconds
            flight.expected = seconds / F.factor(perk)
            flight.count = count
            flight.source = source
        end
    end
    F.flight = flight
    F.arrival = nil
    F.previewInfo = nil
    F.resumeUntil = nil
    F.info.flights = F.info.flights + 1
    F.wake()
    F.draw(F.now())
    return flight
end

function F.resume()
    F.flight = { start = F.now(), resumed = true, noSave = true, perk = F.perkActive(), route = {} }
    F.resumeUntil = nil
    F.arrival = nil
    F.info.resumed = F.info.resumed + 1
    F.wake()
    F.draw(F.now())
end

function F.pointXY(vector)
    if type(vector) ~= "table" or F.isSecretTable(vector) then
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
        x, y = F.field(vector, "x"), F.field(vector, "y")
    end
    x, y = F.numberOrNil(x), F.numberOrNil(y)
    if not x or not y or x < 0 or x > 1 or y < 0 or y > 1 then
        return nil
    end
    return x, y
end

function F.landingNode()
    local best = F.apiTable("C_Map", "GetBestMapForUnit")
    local position = F.apiTable("C_Map", "GetPlayerMapPosition")
    if not best or not position then
        return nil, false
    end
    local ok, mapID = pcall(best, "player")
    mapID = ok and F.numberOrNil(mapID) or nil
    if not mapID then
        return nil, false
    end
    local okPos, vector = pcall(position, mapID, "player")
    local x, y
    if okPos then
        x, y = F.pointXY(vector)
    end
    if not x then
        return nil, false
    end
    local nodesFn = F.apiTable("C_TaxiMap", "GetTaxiNodesForMap")
    if not nodesFn then
        return nil, true
    end
    local okNodes, nodes = pcall(nodesFn, mapID)
    if not okNodes or type(nodes) ~= "table" or F.isSecretTable(nodes) then
        return nil, true
    end
    local found, distance
    for index = 1, #nodes do
        local node = nodes[index]
        if type(node) == "table" and not F.isSecretTable(node) then
            local nx, ny = F.pointXY(F.field(node, "position"))
            if nx then
                local dx, dy = nx - x, ny - y
                local gap = math.sqrt(dx * dx + dy * dy)
                if gap <= F.LAND_RANGE and (not distance or gap < distance) then
                    local made = F.makeNode(nil, F.field(node, "name"), F.field(node, "nodeID"))
                    if made then
                        found, distance = made, gap
                    end
                end
            end
        end
    end
    if found then
        found.distance = distance
        found.mapID = mapID
    end
    return found, true
end

function F.sameNode(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then
        return false
    end
    if a.nodeID and b.nodeID then
        return a.nodeID == b.nodeID
    end
    return a.name ~= nil and a.name == b.name
end

function F.resolveDest(flight, landed, readable)
    local picked = flight.dest
    if landed then
        if picked and F.sameNode(picked, landed) then
            if not picked.nodeID and landed.nodeID then
                return F.makeNode(picked.slot, picked.name or landed.name, landed.nodeID), true
            end
            return picked, true
        end
        return landed, false
    end
    if not picked then
        return nil, false
    end
    if not readable or flight.destSource == "click" then
        return picked, true
    end
    return nil, false
end

function F.learn(key, seconds)
    local store = F.store()
    if not store then
        return nil
    end
    local old, count = F.record(store[key])
    local value
    if not old then
        value, count = seconds, 1
    elseif math.abs(seconds - old) <= old * F.TOLERANCE then
        value = (old * count + seconds) / (count + 1)
        count = math.min(count + 1, F.MAX_SAMPLES)
    else
        value, count = seconds, 1
    end
    value = math.floor(value + 0.5)
    store[key] = { d = value, n = count, t = F.numberOrNil(F.callApi("time")) or 0 }
    return value, count
end

function F.syncSend(origin, dest, seconds, hops, count)
    local sync = ns.sync
    if type(sync) ~= "table" or type(sync.flightTime) ~= "function" then
        return false
    end
    local ok, sent = pcall(sync.flightTime, origin, dest, seconds, hops or 0, count)
    return ok and sent == true
end

function F.save(flight, dest, matched, elapsed)
    local origin = flight.origin
    if flight.noSave or not origin or not dest or origin.key == dest.key or elapsed < F.MIN_SECONDS then
        return nil
    end
    local key = F.routeKey(origin.key, dest.key)
    if not key then
        return nil
    end
    local seconds = math.floor(elapsed * F.factor(flight.perk) + 0.5)
    local value, count = F.learn(key, seconds)
    if not value then
        return nil
    end
    F.rememberName(dest)
    F.info.learned = F.info.learned + 1
    F.syncSend(origin.key, dest.key, value, matched and flight.hops or 0, count)
    if count == 1 and F.noticeOn() then
        F.say(string.format(L.FT_LEARNED, origin.name or F.nameOf(origin.key), dest.name or F.nameOf(dest.key),
            F.clock(value)))
    end
    return value, count
end

function F.calibrate(flight, elapsed)
    local path = flight.path
    if type(path) ~= "table" or not path.length or path.length <= 0 then
        return nil
    end
    local flying = elapsed * F.factor(flight.perk) - path.delay
    if flying <= 0 then
        return nil
    end
    local ratio = path.length / F.TAXI_SPEED / flying
    F.lastCalibration = { ratio = ratio, used = false }
    if ratio < F.CALIB_ACCEPT_MIN or ratio > F.CALIB_ACCEPT_MAX then
        return nil
    end
    ratio = math.max(F.CALIB_MIN, math.min(F.CALIB_MAX, ratio))
    local db = F.db()
    if db == F.EMPTY then
        return nil
    end
    local samples = F.speedSamples()
    local weight = 1 / math.min(samples + 1, F.CALIB_WEIGHT)
    local value = F.speedFactor() * (1 - weight) + ratio * weight
    value = math.max(F.CALIB_MIN, math.min(F.CALIB_MAX, value))
    db[F.CALIB_KEY] = value
    db[F.CALIB_COUNT_KEY] = samples + 1
    F.lastCalibration.used = true
    return value
end

function F.resetCalibration()
    local db = F.db()
    if db ~= F.EMPTY then
        db[F.CALIB_KEY] = nil
        db[F.CALIB_COUNT_KEY] = nil
    end
    F.lastCalibration = nil
end

function F.calibrationText()
    return string.format(L.FT_CALIB_STATE, string.format("%.3f", F.speedFactor()), F.speedSamples(), F.TAXI_SPEED)
end

function F.land()
    local flight = F.flight
    if not flight then
        return
    end
    F.flight = nil
    local now = F.now()
    local elapsed = now - flight.start
    local landed, readable = F.landingNode()
    local dest, matched = nil, false
    if not flight.noSave then
        dest, matched = F.resolveDest(flight, landed, readable)
    end
    local seconds, count = F.save(flight, dest, matched, elapsed)
    if seconds and matched then
        F.calibrate(flight, elapsed)
    end
    F.lastLanding = { node = landed, readable = readable, elapsed = elapsed, dest = dest, saved = seconds,
        count = count }
    F.arrival = { untilTime = now + F.ARRIVED_TIME, dest = dest or flight.dest or landed }
    F.wake()
    F.draw(now)
end

function F.discard()
    if F.flight then
        F.flight = nil
        F.info.discarded = F.info.discarded + 1
    end
    F.session = nil
    F.arrival = nil
end

function F.clock(seconds)
    seconds = F.numberOrNil(seconds) or 0
    if seconds < 0 then
        seconds = 0
    end
    seconds = math.floor(seconds)
    local hours = math.floor(seconds / 3600)
    local minutes = math.floor((seconds % 3600) / 60)
    local rest = seconds % 60
    if hours > 0 then
        return string.format("%d:%02d:%02d", hours, minutes, rest)
    end
    return string.format("%d:%02d", minutes, rest)
end

function F.fontString(parent, justify)
    local text = parent:CreateFontString(nil, "OVERLAY")
    for index = 1, #F.FONTS do
        if F.try(text, "SetFontObject", F.FONTS[index]) then
            break
        end
    end
    F.try(text, "SetJustifyH", justify)
    F.try(text, "SetJustifyV", "MIDDLE")
    F.try(text, "SetWordWrap", false)
    return text
end

function F.edge(frame, a, b, horizontal)
    local line = frame:CreateTexture(nil, "BORDER")
    F.try(line, "SetColorTexture", F.COLOR_EDGE[1], F.COLOR_EDGE[2], F.COLOR_EDGE[3], F.COLOR_EDGE[4])
    line:SetPoint(a[1], frame, a[2], a[3], a[4])
    line:SetPoint(b[1], frame, b[2], b[3], b[4])
    if horizontal then
        line:SetHeight(F.EDGE)
    else
        line:SetWidth(F.EDGE)
    end
    return line
end

function F.newBar()
    local ok, bar = pcall(CreateFrame, "StatusBar", F.BAR_NAME, UIParent)
    if ok and type(bar) == "table" then
        return bar, true
    end
    bar = CreateFrame("Frame", F.BAR_NAME, UIParent)
    return bar, false
end

function F.ensureBar()
    if F.bar then
        return F.bar
    end
    if type(CreateFrame) ~= "function" or type(UIParent) ~= "table" then
        return nil
    end
    local bar, status = F.newBar()
    bar:SetSize(F.WIDTH, F.HEIGHT)
    F.try(bar, "SetFrameStrata", F.STRATA)
    F.try(bar, "SetClampedToScreen", true)
    F.try(bar, "SetMovable", true)
    bar:EnableMouse(true)
    F.try(bar, "RegisterForDrag", "LeftButton")
    bar.back = bar:CreateTexture(nil, "BACKGROUND")
    bar.back:SetAllPoints(bar)
    F.try(bar.back, "SetColorTexture", F.COLOR_BACK[1], F.COLOR_BACK[2], F.COLOR_BACK[3], F.COLOR_BACK[4])
    local e = F.EDGE
    bar.edges = {
        F.edge(bar, { "BOTTOMLEFT", "TOPLEFT", -e, 0 }, { "BOTTOMRIGHT", "TOPRIGHT", e, 0 }, true),
        F.edge(bar, { "TOPLEFT", "BOTTOMLEFT", -e, 0 }, { "TOPRIGHT", "BOTTOMRIGHT", e, 0 }, true),
        F.edge(bar, { "TOPRIGHT", "TOPLEFT", 0, 0 }, { "BOTTOMRIGHT", "BOTTOMLEFT", 0, 0 }, false),
        F.edge(bar, { "TOPLEFT", "TOPRIGHT", 0, 0 }, { "BOTTOMLEFT", "BOTTOMRIGHT", 0, 0 }, false),
    }
    bar.isStatus = status and type(bar.SetValue) == "function"
    if bar.isStatus then
        F.try(bar, "SetStatusBarTexture", F.TEXTURE)
        F.try(bar, "SetMinMaxValues", 0, 1)
        F.try(bar, "SetValue", 0)
    else
        bar.fill = bar:CreateTexture(nil, "ARTWORK")
        F.try(bar.fill, "SetTexture", F.TEXTURE)
        bar.fill:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
        bar.fill:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", 0, 0)
        bar.fill:SetWidth(1)
    end
    bar.right = F.fontString(bar, "RIGHT")
    bar.right:SetPoint("RIGHT", bar, "RIGHT", -F.TEXT_PAD, 0)
    bar.right:SetWidth(F.RIGHT_WIDTH)
    bar.left = F.fontString(bar, "LEFT")
    bar.left:SetPoint("LEFT", bar, "LEFT", F.TEXT_PAD, 0)
    bar.left:SetWidth(F.WIDTH - F.RIGHT_WIDTH - 3 * F.TEXT_PAD)
    bar:SetScript("OnDragStart", F.safe(F.dragStart))
    bar:SetScript("OnDragStop", F.safe(F.dragStop))
    bar:SetScript("OnEnter", F.safe(F.enter))
    bar:SetScript("OnLeave", F.safe(F.leave))
    bar:Hide()
    F.bar = bar
    F.restorePosition(bar)
    return bar
end

function F.setFill(bar, value)
    value = math.max(0, math.min(1, F.numberOrNil(value) or 0))
    bar.value = value
    if bar.isStatus then
        F.try(bar, "SetValue", value)
    elseif bar.fill then
        F.try(bar.fill, "SetWidth", math.max(1, F.WIDTH * value))
    end
end

function F.setColor(bar, color)
    bar.color = color
    if bar.isStatus then
        F.try(bar, "SetStatusBarColor", color[1], color[2], color[3])
    elseif bar.fill then
        F.try(bar.fill, "SetVertexColor", color[1], color[2], color[3])
    end
end

function F.defaultAnchor(bar)
    bar:ClearAllPoints()
    local minimap = rawget(_G, "Minimap")
    if type(minimap) == "table" and not F.isSecretTable(minimap) then
        bar:SetPoint("TOP", minimap, "BOTTOM", 0, -20)
    else
        bar:SetPoint("TOP", UIParent, "TOP", 0, -200)
    end
end

function F.savedPosition()
    local pos = F.db()[F.POS_KEY]
    if type(pos) ~= "table" or F.isSecretTable(pos) then
        return nil
    end
    local point, relPoint = pos.point, pos.relPoint
    local x, y = F.numberOrNil(pos.x), F.numberOrNil(pos.y)
    if F.isSecret(point) or not F.POINTS[point] or not x or not y then
        return nil
    end
    if F.isSecret(relPoint) or not F.POINTS[relPoint] then
        relPoint = point
    end
    return point, relPoint, x, y
end

function F.restorePosition(bar)
    bar = bar or F.bar
    if not bar then
        return
    end
    local point, relPoint, x, y = F.savedPosition()
    if not point then
        F.defaultAnchor(bar)
        return
    end
    bar:ClearAllPoints()
    bar:SetPoint(point, UIParent, relPoint, x, y)
end

function F.centerOffset(bar)
    local cx, cy = bar:GetCenter()
    local ux, uy = UIParent:GetCenter()
    cx, cy, ux, uy = F.numberOrNil(cx), F.numberOrNil(cy), F.numberOrNil(ux), F.numberOrNil(uy)
    if not cx or not cy or not ux or not uy then
        return nil
    end
    return "CENTER", "CENTER", cx - ux, cy - uy
end

function F.savePosition(bar)
    bar = bar or F.bar
    local db = F.db()
    if not bar or db == F.EMPTY then
        return false
    end
    local ok, point, relative, relPoint, x, y = pcall(bar.GetPoint, bar)
    if not ok or F.isSecret(point) or not F.POINTS[point] or (relative ~= nil and relative ~= UIParent) then
        point, relPoint, x, y = F.centerOffset(bar)
    end
    if point and (F.isSecret(relPoint) or not F.POINTS[relPoint]) then
        relPoint = point
    end
    x, y = F.numberOrNil(x), F.numberOrNil(y)
    if not point or not x or not y then
        return false
    end
    db[F.POS_KEY] = { point = point, relPoint = relPoint, x = x, y = y }
    return true
end

function F.resetPosition()
    local db = F.db()
    if db ~= F.EMPTY then
        db[F.POS_KEY] = {}
    end
    if F.bar then
        F.defaultAnchor(F.bar)
    end
    return true
end

function F.dragStart(bar)
    if F.locked() then
        return
    end
    bar.moving = true
    bar:StartMoving()
end

function F.dragStop(bar)
    if not bar.moving then
        return
    end
    bar.moving = false
    bar:StopMovingOrSizing()
    F.savePosition(bar)
end

function F.mode(now)
    if F.flight then
        if F.enabled() then
            return "flight"
        end
        return nil
    end
    if F.previewInfo then
        if now <= F.previewInfo.untilTime then
            return "preview"
        end
        F.previewInfo = nil
    end
    if F.arrival then
        if now <= F.arrival.untilTime and F.enabled() then
            return "arrived"
        end
        F.arrival = nil
    end
    return nil
end

function F.view(now)
    local mode = F.mode(now)
    if mode == "preview" then
        local info = F.previewInfo
        return { mode = mode, origin = L.FT_PREVIEW_FROM, dest = L.FT_PREVIEW_TO, elapsed = now - info.start,
            expected = F.PREVIEW_SECONDS, source = "preview", perk = false, route = {} }
    end
    if mode == "flight" then
        local flight = F.flight
        return { mode = mode, origin = flight.origin and flight.origin.name, dest = flight.dest and flight.dest.name,
            elapsed = now - flight.start, expected = flight.expected, source = flight.source,
            count = flight.count, perk = flight.perk, route = flight.route or {}, resumed = flight.resumed }
    end
    if mode == "arrived" then
        local dest = F.arrival.dest
        return { mode = mode, dest = dest and dest.name }
    end
    return nil
end

function F.draw(now)
    now = now or F.now()
    local view = F.view(now)
    if not view then
        if F.bar then
            F.bar:Hide()
            F.bar.view = nil
        end
        return
    end
    local bar = F.ensureBar()
    if not bar then
        return
    end
    bar.view = view
    if view.mode == "arrived" then
        F.setFill(bar, 1)
        F.setColor(bar, F.COLOR_ARRIVED)
        bar.left:SetText(view.dest or "?")
        bar.right:SetText(L.FT_ARRIVED)
    else
        local elapsed = math.max(0, view.elapsed)
        local expected = view.expected
        bar.left:SetText(view.dest or "?")
        if expected and expected > 0 then
            if elapsed <= expected then
                F.setFill(bar, elapsed / expected)
                F.setColor(bar, F.COLOR_KNOWN)
                bar.right:SetText(F.clock(math.ceil(expected - elapsed - 1e-6)))
            else
                F.setFill(bar, 1)
                F.setColor(bar, F.COLOR_OVER)
                bar.right:SetText("+" .. F.clock(elapsed - expected))
            end
        else
            F.setFill(bar, (elapsed % F.SAW_PERIOD) / F.SAW_PERIOD)
            F.setColor(bar, F.COLOR_LEARN)
            bar.right:SetText(string.format("%s %s", F.clock(elapsed), L.FT_LEARNING))
        end
    end
    bar:Show()
    if bar.hovered then
        F.enter(bar)
    end
end

function F.sourceText(view)
    if view.source == "learned" then
        return string.format(L.FT_SOURCE_LEARNED, view.count or 1)
    end
    if view.source == "seed" then
        return L.FT_SOURCE_SEED
    end
    if view.source == "preview" then
        return L.FT_SOURCE_PREVIEW
    end
    return L.FT_SOURCE_NONE
end

function F.enter(bar)
    bar.hovered = true
    if type(ns.tip) ~= "function" then
        return
    end
    local tip = ns.tip()
    if type(tip) ~= "table" then
        return
    end
    local view = bar.view or F.view(F.now())
    tip:SetOwner(bar, "ANCHOR_BOTTOM")
    if not view then
        tip:AddLine(L.FT_TITLE, F.COLOR_TITLE[1], F.COLOR_TITLE[2], F.COLOR_TITLE[3])
    elseif view.mode == "arrived" then
        tip:AddLine(L.FT_TITLE, F.COLOR_TITLE[1], F.COLOR_TITLE[2], F.COLOR_TITLE[3])
        tip:AddLine(string.format(L.FT_TIP_ARRIVED, view.dest or "?"), F.COLOR_LINE[1], F.COLOR_LINE[2],
            F.COLOR_LINE[3])
    else
        tip:AddLine(string.format(L.FT_TIP_ROUTE, view.origin or "?", view.dest or "?"), F.COLOR_TITLE[1],
            F.COLOR_TITLE[2], F.COLOR_TITLE[3])
        local line = F.COLOR_LINE
        if view.expected then
            tip:AddLine(string.format(L.FT_TIP_EXPECTED, F.clock(view.expected)), line[1], line[2], line[3])
        else
            tip:AddLine(L.FT_TIP_EXPECTED_NONE, line[1], line[2], line[3])
        end
        tip:AddLine(string.format(L.FT_TIP_ELAPSED, F.clock(view.elapsed)), line[1], line[2], line[3])
        local stops = view.route and #view.route > 0 and table.concat(view.route, ", ") or L.FT_NONE
        tip:AddLine(string.format(L.FT_TIP_STOPS, stops), line[1], line[2], line[3])
        tip:AddLine(string.format(L.FT_TIP_SOURCE, F.sourceText(view)), line[1], line[2], line[3])
        tip:AddLine(string.format(L.FT_TIP_PERK, view.perk and L.STATE_YES or L.STATE_NO), line[1], line[2],
            line[3])
        if view.resumed then
            tip:AddLine(L.FT_TIP_RESUMED, F.COLOR_HINT[1], F.COLOR_HINT[2], F.COLOR_HINT[3])
        end
        if view.mode == "preview" then
            tip:AddLine(L.FT_TIP_PREVIEW, F.COLOR_HINT[1], F.COLOR_HINT[2], F.COLOR_HINT[3])
        end
    end
    if F.locked() then
        tip:AddLine(L.FT_TIP_LOCKED, F.COLOR_HINT[1], F.COLOR_HINT[2], F.COLOR_HINT[3])
    else
        tip:AddLine(L.FT_TIP_DRAG, F.COLOR_HINT[1], F.COLOR_HINT[2], F.COLOR_HINT[3])
    end
    tip:Show()
end

function F.leave(bar)
    bar.hovered = false
    if type(ns.tip) ~= "function" then
        return
    end
    local tip = ns.tip()
    if type(tip) == "table" then
        pcall(tip.Hide, tip)
    end
end

function F.preview()
    if F.previewInfo then
        F.previewInfo = nil
        F.draw(F.now())
        return false
    end
    local now = F.now()
    F.previewInfo = { start = now, untilTime = now + F.PREVIEW_TIME }
    F.wake()
    F.draw(now)
    return true
end

function F.busy(now)
    return F.session ~= nil or F.flight ~= nil or F.arrival ~= nil or F.previewInfo ~= nil
        or (F.resumeUntil ~= nil and now <= F.resumeUntil)
end

function F.pollTaxi(now)
    local onTaxi = F.onTaxi()
    if F.flight then
        if onTaxi == false then
            F.land()
        end
        return
    end
    if onTaxi ~= true then
        return
    end
    if F.sessionValid(now) then
        F.takeoff()
    elseif F.resumeUntil and now <= F.resumeUntil then
        F.resume()
    end
end

function F.tick(elapsed)
    local now = F.now()
    local session = F.session
    if session then
        if session.open then
            F.clickSince = F.clickSince + elapsed
            if F.clickSince >= F.CLICK_GAP then
                F.clickSince = 0
                F.pollClick()
            end
        elseif not F.sessionValid(now) then
            F.session = nil
        end
    end
    F.pollSince = F.pollSince + elapsed
    if F.pollSince >= F.FLIGHT_GAP then
        F.pollSince = 0
        F.pollTaxi(now)
    end
    F.drawSince = F.drawSince + elapsed
    if F.drawSince >= F.DRAW_GAP then
        F.drawSince = 0
        F.draw(now)
    end
    if F.resumeUntil and now > F.resumeUntil then
        F.resumeUntil = nil
    end
    if not F.busy(now) then
        F.sleep()
    end
end

if type(ns.perfWrap) == "function" then
    F.tick = ns.perfWrap("flighttime", F.tick)
end

function F.onUpdate(_, elapsed)
    elapsed = F.numberOrNil(elapsed) or 0
    if F.pause > 0 then
        F.pause = F.pause - elapsed
        return
    end
    local now = F.now()
    if not F.busy(now) then
        if F.resumeUntil and now > F.resumeUntil then
            F.resumeUntil = nil
        end
        F.sleep()
        return
    end
    local ok, err = pcall(F.tick, elapsed)
    if not ok then
        F.remember(err)
        F.pause = F.PAUSE
    end
end

function F.ensureDriver()
    if F.driver or type(CreateFrame) ~= "function" or type(UIParent) ~= "table" then
        return F.driver
    end
    local driver = CreateFrame("Frame", nil, UIParent)
    driver:SetScript("OnUpdate", F.onUpdate)
    driver:Hide()
    F.driver = driver
    return driver
end

function F.wake()
    local driver = F.ensureDriver()
    if driver and not driver:IsShown() then
        driver:Show()
    end
end

function F.sleep()
    local driver = F.driver
    if driver and driver:IsShown() then
        driver:Hide()
    end
end

function F.notify(variable)
    if type(ns.notifySetting) == "function" then
        pcall(ns.notifySetting, variable)
    end
end

function F.setEnabled(value)
    local db = F.db()
    if db == F.EMPTY then
        return false
    end
    db[F.KEY] = value and true or false
    F.notify(F.VAR)
    F.draw(F.now())
    return true
end

function F.setLocked(value)
    local db = F.db()
    if db == F.EMPTY then
        return false
    end
    db[F.LOCK_KEY] = value and true or false
    F.notify(F.LOCK_VAR)
    return true
end

function F.setNotice(value)
    local db = F.db()
    if db == F.EMPTY then
        return false
    end
    db[F.NOTICE_KEY] = value and true or false
    F.notify(F.NOTICE_VAR)
    return true
end

function F.onOff(value)
    if value then
        return L.STATE_ON
    end
    return L.STATE_OFF
end

function F.yesNo(value)
    if value then
        return L.STATE_YES
    end
    return L.STATE_NO
end

function F.stateText()
    return string.format(L.FT_STATE, F.onOff(F.enabled()), F.yesNo(F.locked()), F.onOff(F.noticeOn()),
        F.learnedCount())
end

function F.list()
    local store = F.store() or F.EMPTY
    local origin = F.lastOrigin and F.lastOrigin.key or nil
    local rows = {}
    for key, entry in pairs(store) do
        local from, to = string.match(key, "^(.-)" .. F.SEP .. "(.+)$")
        local seconds, count = F.record(entry)
        if from and seconds and (not origin or from == origin) then
            rows[#rows + 1] = { from = F.nameOf(from), to = F.nameOf(to), seconds = seconds, count = count }
        end
    end
    table.sort(rows, function(a, b)
        if a.from ~= b.from then
            return a.from < b.from
        end
        return a.to < b.to
    end)
    if #rows == 0 then
        if origin then
            F.say(string.format(L.FT_LIST_EMPTY_FROM, F.nameOf(origin)))
        else
            F.say(L.FT_LIST_EMPTY)
        end
        return 0
    end
    if origin then
        F.say(string.format(L.FT_LIST_HEAD_FROM, F.nameOf(origin), #rows))
    else
        F.say(string.format(L.FT_LIST_HEAD, #rows))
    end
    for index = 1, math.min(#rows, F.LIST_MAX) do
        local row = rows[index]
        F.say(string.format(L.FT_LIST_LINE, row.from, row.to, F.clock(row.seconds), row.count))
    end
    if #rows > F.LIST_MAX then
        F.say(string.format(L.FT_LIST_MORE, #rows - F.LIST_MAX))
    end
    return #rows
end

function F.clear()
    local count = F.learnedCount()
    local db = F.db()
    if db ~= F.EMPTY then
        db[F.STORE_KEY] = {}
    end
    return count
end

function F.nodeText(node)
    if type(node) ~= "table" then
        return "-"
    end
    return string.format("%s [%s]", node.name or "?", node.key or "?")
end

function F.debug()
    local now = F.now()
    F.say(string.format(L.FT_DBG_STATE, F.onOff(F.enabled()), F.yesNo(F.locked()), F.onOff(F.noticeOn()),
        F.yesNo(F.perkActive()), tostring(F.onTaxi())))
    local session = F.session
    if session then
        local state = session.open and L.FT_DBG_OPEN or string.format(L.FT_DBG_CLOSED,
            string.format("%.1f", math.max(0, F.SESSION_WINDOW - (now - (session.closed or now)))))
        F.say(string.format(L.FT_DBG_SESSION, state, F.nodeText(session.origin), F.nodeText(session.picked),
            F.nodeText(session.hovered)))
    else
        F.say(string.format(L.FT_DBG_NO_SESSION, F.nodeText(F.lastOrigin)))
    end
    local flight = F.flight
    if flight then
        F.say(string.format(L.FT_DBG_FLIGHT, F.nodeText(flight.origin), F.nodeText(flight.dest),
            flight.expected and F.clock(flight.expected) or "-", F.clock(now - flight.start),
            F.yesNo(flight.perk), F.yesNo(flight.noSave)))
    else
        F.say(L.FT_DBG_NO_FLIGHT)
    end
    local landed, readable = F.landingNode()
    F.say(string.format(L.FT_DBG_LAND, F.nodeText(landed), F.yesNo(readable),
        landed and string.format("%.3f", landed.distance or 0) or "-", string.format("%.2f", F.LAND_RANGE)))
    local last = F.lastLanding
    if last then
        F.say(string.format(L.FT_DBG_LAST, F.nodeText(last.dest), F.clock(last.elapsed),
            last.saved and F.clock(last.saved) or "-", last.count or 0))
    end
    local path = F.lastPath
    local chain = type(path) == "table" and type(path.names) == "table" and table.concat(path.names, " → ") or "-"
    if type(path) == "table" and path.missing then
        chain = chain .. " " .. string.format(L.FT_DBG_PATH_GAP, path.missing)
    end
    F.say(string.format(L.FT_DBG_SEED, chain, path and path.length and tostring(math.floor(path.length + 0.5)) or "-",
        tostring(F.TAXI_SPEED), string.format("%.3f", F.speedFactor()), F.speedSamples(),
        path and path.length and tostring(path.delay) or "-"))
    F.say(string.format(L.FT_DBG_DATA, F.learnedCount(), F.seedCount(), tostring(ns.flightTimesSeedBuild or "-"),
        F.info.flights, F.info.learned, F.info.discarded, F.info.resumed, F.info.clicks))
    local point, relPoint, x, y = F.savedPosition()
    if point then
        F.say(string.format(L.FT_DBG_POS, string.format("%s/%s %.0f, %.0f", point, relPoint, x, y)))
    else
        F.say(string.format(L.FT_DBG_POS, L.FT_DBG_POS_DEFAULT))
    end
    F.say(string.format(L.FT_DBG_ERROR, F.lastError or L.FT_NONE))
end

function F.lockCommand(value)
    if value == nil then
        F.setLocked(not F.locked())
    elseif F.ON[value] or F.YES[value] then
        F.setLocked(true)
    elseif F.OFF[value] then
        F.setLocked(false)
    else
        F.say(L.FT_INVALID)
        return
    end
    F.say(string.format(L.FT_LOCK_STATE, F.yesNo(F.locked())))
end

function F.command(args)
    if type(args) ~= "table" then
        args = {}
    end
    local value = args[1]
    if value == nil then
        F.say(F.stateText())
        F.say(L.FT_USAGE)
        return
    end
    if type(value) ~= "string" or F.isSecret(value) then
        F.say(L.FT_INVALID)
        return
    end
    value = string.lower(value)
    local second = args[2]
    if type(second) ~= "string" or F.isSecret(second) then
        second = nil
    else
        second = string.lower(second)
    end
    if value == "debug" then
        F.debug()
    elseif F.TOGGLE[value] then
        F.setEnabled(not F.enabled())
        F.say(F.stateText())
    elseif F.ON[value] or F.OFF[value] then
        F.setEnabled(F.ON[value] == true)
        F.say(F.stateText())
    elseif F.LOCK[value] then
        F.lockCommand(second)
    elseif F.RESET[value] then
        F.resetPosition()
        F.say(L.FT_RESET_DONE)
    elseif F.PREVIEW[value] then
        if F.preview() then
            F.say(L.FT_PREVIEW_ON)
        else
            F.say(L.FT_PREVIEW_OFF)
        end
    elseif F.LIST[value] then
        F.list()
    elseif F.CALIBRATION[value] then
        if second and F.RESET[second] then
            F.resetCalibration()
            F.say(L.FT_CALIB_RESET)
        end
        F.say(F.calibrationText())
    elseif F.CLEAR[value] then
        if second and F.YES[second] then
            F.say(string.format(L.FT_CLEARED, F.clear()))
        else
            F.say(string.format(L.FT_CLEAR_CONFIRM, F.learnedCount()))
        end
    else
        F.say(L.FT_INVALID)
    end
end

function F.onEvent(event)
    if F.isSecret(event) or type(event) ~= "string" then
        return
    end
    if event == "TAXIMAP_OPENED" then
        F.openSession()
    elseif event == "TAXIMAP_CLOSED" then
        F.closeSession()
    elseif event == "PLAYER_CONTROL_LOST" then
        if not F.flight then
            local onTaxi = F.onTaxi()
            if F.sessionValid() and (onTaxi == true or onTaxi == nil) then
                F.takeoff()
            elseif F.sessionValid() then
                F.wake()
            end
        end
    elseif event == "PLAYER_CONTROL_GAINED" then
        if F.flight and F.onTaxi() ~= true then
            F.land()
        end
    elseif event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_LOGIN" then
        if event == "PLAYER_LOGIN" then
            F.clean()
        end
        if not (F.flight and F.flight.resumed) then
            F.discard()
        end
        F.session = nil
        F.resumeUntil = F.now() + F.RESUME_WINDOW
        if not F.flight and F.onTaxi() == true then
            F.resume()
        else
            F.wake()
        end
        F.draw(F.now())
    end
end

function F.trySetup()
    local ok, err = pcall(F.ensureDriver)
    if not ok then
        F.remember(err)
    end
end

F.trySetup()

pcall(function()
    local events = CreateFrame("Frame")
    events:SetScript("OnEvent", function(_, event, ...)
        local ok, err = pcall(F.onEvent, event, ...)
        if not ok then
            F.remember(err)
        end
    end)
    for _, name in ipairs(F.EVENTS) do
        pcall(events.RegisterEvent, events, name)
    end
    F.eventFrame = events
end)
