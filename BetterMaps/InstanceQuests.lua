local ADDON, ns = ...
local L = ns.L

local Q = {}
ns.instanceQuests = Q

Q.PANEL_KEY = "quests"
Q.PANEL_LABEL = "INSTQ_PANEL"
Q.QUEST_KIND = "Q"
Q.TAG = "q"
Q.ICON_GIVER = "Interface\\GossipFrame\\AvailableQuestIcon"
Q.ICON_TURNIN = "Interface\\GossipFrame\\ActiveQuestIcon"
Q.ICON_UNKNOWN = "Interface\\Icons\\INV_Misc_QuestionMark"
Q.MARKER_SIZE = 20
Q.MARKER_PULSE = 30
Q.MARKER_MIN = 12
Q.MARKER_RATIO = 0.55
Q.MARKER_PULSE_RATIO = 1.5
Q.MARKER_SPREAD = 0.018
Q.POI_SIZE = 18
Q.SCALE = 10000
Q.MAX_ID = 10000000
Q.MAX_MAP = 100000
Q.MAX_ROOM = 999
Q.ROOM_MATCH = 0.002
Q.REST_BYTES = 120
Q.TEXT_LIMIT = 200
Q.REWARD_LIMIT = 10
Q.SCAN_BATCH = 5
Q.SCAN_GAP = 1
Q.SCAN_REPORT = 500
Q.SCAN_SPAN = 1000000
Q.SCAN_LINGER = 5
Q.CLEAR_WINDOW = 30
Q.PULSE_HALF = 0.4
Q.PULSE_COUNT = 3
Q.ACCEPT_RECHECK = 1
Q.HEAD = 24
Q.FOOT = 16
Q.ROW = 34
Q.ICON = 18
Q.REWARD_ROW = 22
Q.GAP = 4
Q.WHEEL = 24
Q.SCROLL_PRIORITY = 20
Q.BUTTON_HEIGHT = 20
Q.BACK = 20
Q.SEARCH = 24
Q.SEARCH_LETTERS = 40
Q.CLEAR_X_WIDTH = 74
Q.SHOW_WIDTH = 50
Q.SHOW_HEIGHT = 18
Q.WIDTH = 190
Q.HEIGHT = 400
Q.ELLIPSIS = "\226\128\166"
Q.SEP = " \194\183 "
Q.CLEAR_WORDS = { confirm = true, yes = true, ja = true }
Q.ESCORT_PATTERNS = {
    "%f[%a]begleit", "%f[%a]besch\195\188tz", "%f[%a]beschuetz", "%f[%a]eskort", "%f[%a]folgt%f[%A]",
    "%f[%a]escort", "%f[%a]protect%f[%A]", "%f[%a]protects%f[%A]", "%f[%a]follow%f[%A]",
}
Q.KIND_TAGS = { group = "INSTQ_TAG_GROUP", raid = "INSTQ_TAG_RAID", elite = "INSTQ_TAG_ELITE",
    pvp = "INSTQ_TAG_PVP" }
Q.KIND_NAMES = { group = "INSTQ_KIND_GROUP", raid = "INSTQ_KIND_RAID", elite = "INSTQ_KIND_ELITE",
    pvp = "INSTQ_KIND_PVP", dungeon = "INSTQ_KIND_DUNGEON" }
Q.KIND_BADGES = { dungeon = "INSTQ_BADGE_DUNGEON" }
Q.COLOR_BADGE = "ff7fbfff"
Q.STATUS_COLORS = { log = { 1, 0.82, 0 }, done = { 0.55, 0.55, 0.55 }, open = { 1, 1, 1 } }
Q.STATUS_TEXT = { log = "INSTQ_STATUS_LOG", done = "INSTQ_STATUS_DONE", open = "INSTQ_STATUS_OPEN" }
Q.COLOR_GOLD = { 1, 0.82, 0 }
Q.COLOR_GRAY = { 0.6, 0.6, 0.6 }
Q.COLOR_WHITE = { 1, 1, 1 }
Q.COLOR_ESCORT = "ffff9933"
Q.COLOR_GUESS = "ffb0b0b0"
Q.COLOR_PANEL = { 0.05, 0.05, 0.06, 0.95 }
Q.FONT_TITLE = { "GameFontNormal", "GameFontHighlight" }
Q.FONT_TEXT = { "GameFontHighlight", "GameFontNormal" }
Q.FONT_SMALL = { "GameFontHighlightSmall", "GameFontNormalSmall", "GameFontNormal" }
Q.FONT_DIM = { "GameFontDisableSmall", "GameFontHighlightSmall", "GameFontNormal" }
Q.EVENTS = { "PLAYER_LOGIN", "PLAYER_LOGOUT", "QUEST_DETAIL", "QUEST_COMPLETE", "QUEST_ACCEPTED",
    "GET_ITEM_INFO_RECEIVED" }
Q.SCAN_EVENT = "QUEST_DATA_LOAD_RESULT"

Q.EMPTY = {}
Q.failures = 0
Q.lastError = nil
Q.connected = { panel = false, markers = false, poi = false }
Q.pendingRegistered = false
Q.index = nil
Q.indexSource = nil
Q.shipIndex = nil
Q.shipSource = nil
Q.heard = {}
Q.frame = nil
Q.inst = nil
Q.detail = nil
Q.listOffset = 0
Q.detailOffset = 0
Q.pulse = nil
Q.pulseToken = 0
Q.clearArmed = nil
Q.renderPending = false
Q.itemAsked = {}
Q.filter = ""
Q.stats = { learned = 0, sent = 0, received = 0, added = 0, merged = 0, duplicates = 0, rejected = 0,
    ignored = 0 }
Q.scan = { active = false, token = 0, range = 1, id = nil, requested = 0, loaded = 0, failed = 0,
    total = 0, registered = false }

function Q.isSecret(value)
    if type(ns.isSecret) == "function" then
        return ns.isSecret(value)
    end
    if issecretvalue and issecretvalue(value) then
        return true
    end
    return false
end

function Q.isSecretTable(value)
    if type(ns.isSecretTable) == "function" then
        return ns.isSecretTable(value)
    end
    if issecrettable and issecrettable(value) then
        return true
    end
    return false
end

function Q.numberOrNil(value)
    if Q.isSecret(value) or type(value) ~= "number" then
        return nil
    end
    if value ~= value or value == math.huge or value == -math.huge then
        return nil
    end
    return value
end

function Q.stringOrNil(value)
    if Q.isSecret(value) or type(value) ~= "string" or value == "" then
        return nil
    end
    return value
end

function Q.tableOrNil(value)
    if type(value) ~= "table" or Q.isSecretTable(value) then
        return nil
    end
    return value
end

function Q.idOrNil(value, limit)
    value = Q.numberOrNil(value)
    if not value or value <= 0 or value ~= math.floor(value) or value > (limit or Q.MAX_ID) then
        return nil
    end
    return value
end

function Q.pcallValue(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, value = pcall(fn, ...)
    if ok then
        return value
    end
    return nil
end

function Q.call(object, method, ...)
    if type(object) ~= "table" or type(object[method]) ~= "function" then
        return nil
    end
    return Q.pcallValue(object[method], object, ...)
end

function Q.try(object, method, ...)
    if type(object) ~= "table" or type(object[method]) ~= "function" then
        return false
    end
    return pcall(object[method], object, ...)
end

function Q.bool(fn, ...)
    local value = Q.pcallValue(fn, ...)
    if Q.isSecret(value) then
        return false
    end
    return value == true or value == 1
end

function Q.errorText(err)
    if Q.isSecret(err) then
        return "?"
    end
    local ok, text = pcall(tostring, err)
    if ok and type(text) == "string" then
        return text
    end
    return "?"
end

function Q.fail(err)
    Q.failures = Q.failures + 1
    Q.lastError = Q.errorText(err)
    if type(ns.errorLog) == "table" and type(ns.errorLog.module) == "function" then
        pcall(ns.errorLog.module, "InstanceQuests", Q.lastError)
    end
end

function Q.safe(fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            Q.fail(err)
        end
    end
end

function Q.say(text)
    if type(text) ~= "string" then
        return
    end
    if type(ns.say) == "function" then
        pcall(ns.say, text)
    elseif type(print) == "function" then
        print(text)
    end
end

function Q.after(delay, fn)
    if not (C_Timer and type(C_Timer.After) == "function") then
        return false
    end
    return pcall(C_Timer.After, math.max(0, delay or 0), Q.safe(fn)) == true
end

function Q.tick()
    local now = Q.numberOrNil(Q.pcallValue(GetTime))
    if now then
        return now
    end
    return Q.numberOrNil(Q.pcallValue(time)) or 0
end

function Q.clock()
    return Q.numberOrNil(Q.pcallValue(time)) or Q.tick()
end

function Q.round4(value)
    return math.floor(value * Q.SCALE + 0.5) / Q.SCALE
end

function Q.inUnit(x, y)
    return x ~= nil and y ~= nil and x >= 0 and x <= 1 and y >= 0 and y <= 1
end

function Q.cut(text, limit)
    if type(text) ~= "string" or string.len(text) <= limit then
        return text
    end
    local cut = string.sub(text, 1, limit)
    cut = string.gsub(cut, "[\192-\255][\128-\191]*$", "")
    return cut .. Q.ELLIPSIS
end

function Q.lower(text)
    return (string.gsub(text, "[A-Z]", function(char)
        return string.char(string.byte(char) + 32)
    end))
end

function Q.maps()
    return Q.tableOrNil(ns.instanceMaps)
end

function Q.mapsCall(name, ...)
    local d = Q.maps()
    if not d or type(d[name]) ~= "function" then
        return nil
    end
    return Q.pcallValue(d[name], ...)
end

function Q.db()
    if type(ns.getDB) == "function" then
        local db = Q.pcallValue(ns.getDB)
        if type(db) == "table" and not Q.isSecretTable(db) then
            return db
        end
    end
    if type(BetterMapsDB) == "table" and not Q.isSecretTable(BetterMapsDB) then
        return BetterMapsDB
    end
    return Q.EMPTY
end

function Q.option(key)
    local db = Q.db()
    if db == Q.EMPTY then
        return false
    end
    local value = db[key]
    if Q.isSecret(value) then
        return false
    end
    return value ~= false
end

function Q.learnOn()
    return Q.option("questLearn")
end

function Q.shareOn()
    return Q.option("questShare")
end

function Q.poiOn()
    return Q.option("poiQuests")
end

function Q.markersOn()
    local db = Q.db()
    return db ~= Q.EMPTY and not Q.isSecret(db.questMarkersInstance) and db.questMarkersInstance == true
end

function Q.finder()
    local finder = ns.questFinder
    if type(finder) ~= "table" or type(finder.show) ~= "function" then
        return nil
    end
    return finder
end

function Q.store(create)
    local db = Q.db()
    if db == Q.EMPTY then
        return nil
    end
    local store = db.questLearned
    if type(store) ~= "table" or Q.isSecretTable(store) then
        if not create then
            return nil
        end
        store = {}
        db.questLearned = store
    end
    return store
end

function Q.record(questID, create)
    questID = Q.idOrNil(questID)
    local store = questID and Q.store(create)
    if not store then
        return nil, false
    end
    local rec = Q.tableOrNil(store[questID])
    if rec then
        return rec, false
    end
    if not create then
        return nil, false
    end
    rec = { n = 1, src = "own" }
    store[questID] = rec
    return rec, true
end

function Q.sortedIDs(store)
    local ids = {}
    if type(store) == "table" then
        for id, rec in pairs(store) do
            if Q.idOrNil(id) and Q.tableOrNil(rec) then
                ids[#ids + 1] = id
            end
        end
    end
    table.sort(ids)
    return ids
end

function Q.dataIndex()
    local data = Q.tableOrNil(ns.mapQuests)
    if not data then
        return Q.EMPTY
    end
    if Q.index and Q.indexSource == data then
        return Q.index
    end
    local index = {}
    for inst, list in pairs(data) do
        inst = Q.idOrNil(inst, Q.MAX_MAP)
        list = Q.tableOrNil(list)
        if inst and list then
            for position = 1, #list do
                local quest = Q.tableOrNil(list[position])
                local id = quest and Q.idOrNil(quest.id)
                if id and not index[id] then
                    index[id] = { inst = inst, quest = quest }
                end
            end
        end
    end
    Q.index = index
    Q.indexSource = data
    return index
end

function Q.dataQuest(questID)
    local hit = Q.dataIndex()[questID]
    if not hit then
        return nil, nil
    end
    return hit.quest, hit.inst
end

function Q.dataList(inst)
    local data = Q.tableOrNil(ns.mapQuests)
    return data and Q.tableOrNil(data[inst]) or Q.EMPTY
end

function Q.dataCount()
    local count = Q.numberOrNil(ns.mapQuestCount)
    if count then
        return count
    end
    count = 0
    for _ in pairs(Q.dataIndex()) do
        count = count + 1
    end
    return count
end

function Q.hasPlace(place)
    place = Q.tableOrNil(place)
    if not place then
        return false
    end
    if Q.idOrNil(place.map, Q.MAX_MAP) then
        return true
    end
    if Q.idOrNil(place.inst, Q.MAX_MAP) then
        return Q.stringOrNil(place.room) ~= nil or Q.inUnit(Q.numberOrNil(place.x), Q.numberOrNil(place.y))
    end
    return false
end

function Q.roomByName(inst, name)
    if not name then
        return nil
    end
    local list = Q.rooms(inst)
    for index = 1, #list do
        local room = Q.tableOrNil(list[index])
        if room and (Q.stringOrNil(room.name) == name or Q.stringOrNil(room.en) == name) then
            return room
        end
    end
    return nil
end

function Q.shippedPlace(raw)
    raw = Q.tableOrNil(raw)
    if not raw then
        return nil
    end
    local place = { npc = Q.idOrNil(raw.npc, Q.MAX_ID), name = Q.stringOrNil(raw.name) }
    local x, y = Q.numberOrNil(raw.x), Q.numberOrNil(raw.y)
    local known = Q.inUnit(x, y) and not (x == 0 and y == 0)
    local map, inst = Q.idOrNil(raw.map, Q.MAX_MAP), Q.idOrNil(raw.inst, Q.MAX_MAP)
    if map then
        place.map = map
        if known then
            place.x, place.y = Q.round4(x), Q.round4(y)
        end
    elseif inst then
        place.inst = inst
        local name = Q.stringOrNil(raw.room)
        local room = Q.roomByName(inst, name)
        place.room = room and Q.roomName(room) or name
        if known then
            place.x, place.y = Q.round4(x), Q.round4(y)
        elseif room then
            local cx, cy = Q.roomCenter(room)
            if cx then
                place.x, place.y = Q.round4(cx), Q.round4(cy)
            end
        end
    elseif not place.name then
        return nil
    end
    return place
end

function Q.shippedIndex()
    local data = Q.tableOrNil(ns.mapQuestsLearned)
    if not data then
        return Q.EMPTY
    end
    if Q.shipIndex and Q.shipSource == data then
        return Q.shipIndex
    end
    local index = {}
    for questID, raw in pairs(data) do
        questID = Q.idOrNil(questID)
        raw = Q.tableOrNil(raw)
        if questID and raw then
            index[questID] = {
                inst = Q.idOrNil(raw.inst, Q.MAX_MAP), t = Q.stringOrNil(raw.t),
                giver = Q.shippedPlace(raw.giver), turnin = Q.shippedPlace(raw.turnin),
            }
        end
    end
    Q.shipIndex = index
    Q.shipSource = data
    return index
end

function Q.shipped(questID)
    questID = Q.idOrNil(questID)
    return questID and Q.shippedIndex()[questID] or nil
end

function Q.shipBelongs(ship, inst)
    if ship.inst == inst then
        return true
    end
    return (ship.giver ~= nil and ship.giver.inst == inst) or (ship.turnin ~= nil and ship.turnin.inst == inst)
end

function Q.fieldPlace(rec, ship, field)
    local own = rec and Q.tableOrNil(rec[field])
    if Q.hasPlace(own) then
        return own, false
    end
    local data = ship and ship[field]
    if data and (Q.hasPlace(data) or not own) then
        return data, true
    end
    return own, false
end

function Q.allIDs(store)
    local ids = Q.sortedIDs(store)
    local seen = {}
    for index = 1, #ids do
        seen[ids[index]] = true
    end
    local added = false
    for questID in pairs(Q.shippedIndex()) do
        if not seen[questID] then
            ids[#ids + 1] = questID
            added = true
        end
    end
    if added then
        table.sort(ids)
    end
    return ids
end

function Q.syncQuest(questID, field, rec)
    local sync = Q.tableOrNil(ns.sync)
    if not sync or type(sync.quest) ~= "function" then
        return false
    end
    local ok, done = pcall(sync.quest, questID, field, rec)
    return ok and done == true
end

function Q.instanceData()
    return Q.tableOrNil(ns.mapInstances)
end

function Q.instanceEntry(id)
    id = Q.idOrNil(id, Q.MAX_MAP)
    if not id then
        return nil
    end
    local entry = Q.mapsCall("entry", id)
    if Q.tableOrNil(entry) then
        return entry
    end
    local data = Q.instanceData()
    return data and Q.tableOrNil(data[id]) or nil
end

function Q.instanceName(id)
    local name = Q.stringOrNil(Q.mapsCall("displayName", id, Q.instanceEntry(id)))
    if name then
        return name
    end
    local entry = Q.instanceEntry(id)
    return entry and (Q.stringOrNil(entry.name) or Q.stringOrNil(entry.en)) or ("#" .. tostring(id))
end

function Q.instanceForSort(sort)
    sort = Q.numberOrNil(sort)
    local bySort = Q.tableOrNil(ns.mapQuestsBySort)
    if not sort or not bySort then
        return nil
    end
    return Q.idOrNil(bySort[sort], Q.MAX_MAP)
end

function Q.instanceByName(name)
    name = Q.stringOrNil(name)
    local data = Q.instanceData()
    if not name or not data then
        return nil
    end
    local wanted = Q.lower(name)
    for id, entry in pairs(data) do
        entry = Q.tableOrNil(entry)
        if entry and Q.idOrNil(id, Q.MAX_MAP) then
            local de, en = Q.stringOrNil(entry.name), Q.stringOrNil(entry.en)
            if (de and Q.lower(de) == wanted) or (en and Q.lower(en) == wanted) then
                return id
            end
        end
    end
    return nil
end

function Q.logHeader(questID)
    if not (C_QuestLog and type(C_QuestLog.GetLogIndexForQuestID) == "function"
        and type(C_QuestLog.GetInfo) == "function") then
        return nil
    end
    local index = Q.idOrNil(Q.pcallValue(C_QuestLog.GetLogIndexForQuestID, questID))
    while index and index > 0 do
        local info = Q.tableOrNil(Q.pcallValue(C_QuestLog.GetInfo, index))
        if info and not Q.isSecret(info.isHeader) and info.isHeader == true then
            return Q.stringOrNil(info.title)
        end
        index = index - 1
    end
    return nil
end

function Q.instanceFor(questID, sort)
    local _, inst = Q.dataQuest(questID)
    if inst then
        return inst
    end
    inst = Q.instanceForSort(sort)
    if inst then
        return inst
    end
    return Q.instanceByName(Q.logHeader(questID))
end

function Q.logInfo(questID)
    if not (C_QuestLog and type(C_QuestLog.GetLogIndexForQuestID) == "function"
        and type(C_QuestLog.GetInfo) == "function") then
        return nil
    end
    local index = Q.idOrNil(Q.pcallValue(C_QuestLog.GetLogIndexForQuestID, questID))
    return index and Q.tableOrNil(Q.pcallValue(C_QuestLog.GetInfo, index)) or nil
end

function Q.questLevel(questID)
    local info = Q.logInfo(questID)
    if not info then
        return nil
    end
    local level = Q.idOrNil(info.level, 1000) or Q.idOrNil(info.difficultyLevel, 1000)
    return level
end

function Q.titleOf(questID)
    if C_QuestLog and type(C_QuestLog.GetTitleForQuestID) == "function" then
        local title = Q.stringOrNil(Q.pcallValue(C_QuestLog.GetTitleForQuestID, questID))
        if title then
            return title
        end
    end
    local rec = Q.record(questID, false)
    if rec and Q.stringOrNil(rec.t) then
        return rec.t
    end
    local quest = Q.dataQuest(questID)
    if quest and Q.stringOrNil(quest.name) then
        return quest.name
    end
    local ship = Q.shipped(questID)
    if ship and ship.t then
        return ship.t
    end
    return "#" .. tostring(questID)
end

function Q.isEscort(text)
    text = Q.stringOrNil(text)
    if not text then
        return false
    end
    local lower = Q.lower(text)
    for index = 1, #Q.ESCORT_PATTERNS do
        if string.find(lower, Q.ESCORT_PATTERNS[index]) then
            return true
        end
    end
    return false
end

function Q.objectiveTexts(questID)
    local texts = {}
    if not (C_QuestLog and type(C_QuestLog.GetQuestObjectives) == "function") then
        return texts
    end
    local list = Q.tableOrNil(Q.pcallValue(C_QuestLog.GetQuestObjectives, questID))
    if not list then
        return texts
    end
    for index = 1, #list do
        local objective = Q.tableOrNil(list[index])
        local text = objective and Q.stringOrNil(objective.text)
        if text then
            texts[#texts + 1] = text
        end
    end
    return texts
end

function Q.npcFromGUID(guid)
    guid = Q.stringOrNil(guid)
    if not guid then
        return nil, nil
    end
    local kind, id = string.match(guid, "^(%a+)%-[^%-]*%-[^%-]*%-[^%-]*%-[^%-]*%-(%d+)")
    id = Q.idOrNil(tonumber(id))
    if not id then
        return nil, nil
    end
    if kind == "Creature" or kind == "Vehicle" then
        return id, nil
    end
    if kind == "GameObject" then
        return nil, id
    end
    return nil, nil
end

function Q.dialogNPC()
    local units = { "questnpc", "npc" }
    for index = 1, #units do
        local guid = Q.pcallValue(UnitGUID, units[index])
        local npc, obj = Q.npcFromGUID(guid)
        if npc or obj then
            local name = Q.stringOrNil(Q.pcallValue(UnitName, units[index]))
            return npc, obj, name
        end
    end
    for index = 1, #units do
        local name = Q.stringOrNil(Q.pcallValue(UnitName, units[index]))
        if name then
            return nil, nil, name
        end
    end
    return nil, nil, nil
end

function Q.vectorXY(vector)
    vector = Q.tableOrNil(vector)
    if not vector then
        return nil, nil
    end
    local x, y
    if type(vector.GetXY) == "function" then
        local ok, a, b = pcall(vector.GetXY, vector)
        if ok then
            x, y = Q.numberOrNil(a), Q.numberOrNil(b)
        end
    end
    if not x or not y then
        local ok, a, b = pcall(function()
            return vector.x, vector.y
        end)
        if ok then
            x, y = Q.numberOrNil(a), Q.numberOrNil(b)
        end
    end
    return x, y
end

function Q.currentInstance()
    local d = Q.maps()
    if not d or type(d.currentInstance) ~= "function" then
        return nil, false
    end
    local ok, id, inside = pcall(d.currentInstance)
    if not ok then
        return nil, false
    end
    return Q.idOrNil(id, Q.MAX_MAP), inside == true
end

function Q.roomCenter(room)
    room = Q.tableOrNil(room)
    if not room then
        return nil, nil
    end
    local cx, cy = Q.numberOrNil(room.cx), Q.numberOrNil(room.cy)
    if not (cx and cy) then
        cx, cy = Q.numberOrNil(room.x), Q.numberOrNil(room.y)
    end
    if not Q.inUnit(cx, cy) then
        return nil, nil
    end
    return cx, cy
end

function Q.currentRoom(id)
    local d = Q.maps()
    if not d or type(d.currentRoom) ~= "function" then
        return nil
    end
    local ok, room = pcall(d.currentRoom, id)
    if not ok then
        return nil
    end
    room = Q.tableOrNil(room)
    if not room or not (Q.stringOrNil(room.name) or Q.stringOrNil(room.en)) then
        return nil
    end
    return room
end

function Q.rooms(id)
    local d = Q.maps()
    if not d or type(d.rooms) ~= "function" then
        return Q.EMPTY
    end
    local ok, list = pcall(d.rooms, id)
    if not ok then
        return Q.EMPTY
    end
    return Q.tableOrNil(list) or Q.EMPTY
end

function Q.roomName(room)
    return Q.stringOrNil(room.name) or Q.stringOrNil(room.en)
end

function Q.roomIndex(id, name)
    if not name then
        return 0
    end
    local list = Q.rooms(id)
    for index = 1, #list do
        local room = Q.tableOrNil(list[index])
        if room and (Q.stringOrNil(room.name) == name or Q.stringOrNil(room.en) == name) then
            return index
        end
    end
    return 0
end

function Q.here()
    local id, inside = Q.currentInstance()
    if inside then
        if not id then
            return nil
        end
        local spot = { inst = id }
        local room = Q.currentRoom(id)
        if room then
            spot.room = Q.roomName(room)
            local x, y = Q.roomCenter(room)
            if x then
                spot.x, spot.y = Q.round4(x), Q.round4(y)
            end
        end
        return spot
    end
    if not (C_Map and type(C_Map.GetBestMapForUnit) == "function") then
        return nil
    end
    local map = Q.idOrNil(Q.pcallValue(C_Map.GetBestMapForUnit, "player"), Q.MAX_MAP)
    if not map then
        return nil
    end
    local spot = { map = map }
    if type(C_Map.GetPlayerMapPosition) == "function" then
        local x, y = Q.vectorXY(Q.pcallValue(C_Map.GetPlayerMapPosition, map, "player"))
        if Q.inUnit(x, y) then
            spot.x, spot.y = Q.round4(x), Q.round4(y)
        end
    end
    return spot
end

function Q.dialogQuestID()
    return Q.idOrNil(Q.pcallValue(GetQuestID))
end

function Q.dialogItem(kind, index)
    if type(GetQuestItemInfo) ~= "function" then
        return nil, nil
    end
    local ok, _, _, count, _, _, itemID = pcall(GetQuestItemInfo, kind, index)
    if not ok then
        return nil, nil
    end
    itemID = Q.idOrNil(itemID)
    if not itemID and type(GetQuestItemLink) == "function" then
        local link = Q.stringOrNil(Q.pcallValue(GetQuestItemLink, kind, index))
        itemID = link and Q.idOrNil(tonumber(string.match(link, "item:(%d+)")))
    end
    if not itemID then
        return nil, nil
    end
    return itemID, Q.idOrNil(count) or 1
end

function Q.dialogItems(kind, countFn)
    local count = Q.numberOrNil(Q.pcallValue(countFn)) or 0
    local list = {}
    for index = 1, math.min(count, Q.REWARD_LIMIT) do
        local itemID, amount = Q.dialogItem(kind, index)
        if itemID then
            list[#list + 1] = { i = itemID, n = amount }
        end
    end
    return list
end

function Q.readRewards(rec)
    local rewards = Q.dialogItems("reward", GetNumQuestRewards)
    local choices = Q.dialogItems("choice", GetNumQuestChoices)
    if #rewards > 0 then
        rec.rewards = rewards
    end
    if #choices > 0 then
        rec.choices = choices
    end
    local money = Q.numberOrNil(Q.pcallValue(GetRewardMoney))
    if money and money > 0 then
        rec.money = math.floor(money)
    end
    local xp = Q.numberOrNil(Q.pcallValue(GetRewardXP))
    if xp and xp > 0 then
        rec.xp = math.floor(xp)
    end
end

function Q.samePlace(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then
        return false
    end
    return a.npc == b.npc and a.obj == b.obj and a.map == b.map and a.inst == b.inst and a.room == b.room
        and a.x == b.x and a.y == b.y
end

function Q.placeFrom(spot, npc, obj, name)
    local place = { npc = npc, obj = obj, name = name }
    if spot then
        place.map, place.inst, place.room, place.x, place.y = spot.map, spot.inst, spot.room, spot.x, spot.y
    end
    return place
end

function Q.learnDialog(field)
    if not Q.learnOn() then
        return nil
    end
    local questID = Q.dialogQuestID()
    if not questID then
        return nil
    end
    local npc, obj, name = Q.dialogNPC()
    local spot = Q.here()
    local rec, fresh = Q.record(questID, true)
    if not rec then
        return nil
    end
    rec.src = "own"
    local title = Q.stringOrNil(Q.pcallValue(GetTitleText))
    if title then
        rec.t = title
    end
    rec.lvl = Q.questLevel(questID) or rec.lvl
    local place = Q.placeFrom(spot, npc, obj, name)
    local changed = not Q.samePlace(rec[field], place)
    rec[field] = place
    if spot and spot.inst then
        rec.inst = spot.inst
    elseif not rec.inst then
        rec.inst = Q.instanceFor(questID)
    end
    local dataQuest = Q.dataQuest(questID)
    if field == "giver" then
        local objective = Q.stringOrNil(Q.pcallValue(GetObjectiveText))
        if Q.isEscort(title) or Q.isEscort(objective) then
            rec.esc = true
        end
        if objective and not dataQuest then
            rec.obj = Q.cut(objective, Q.TEXT_LIMIT)
        end
    end
    if not dataQuest then
        Q.readRewards(rec)
    end
    rec.seen = Q.clock()
    if fresh then
        Q.stats.learned = Q.stats.learned + 1
    end
    if changed and rec.inst then
        Q.share(questID, field)
    end
    if rec.inst then
        Q.syncQuest(questID, field, rec)
    end
    Q.changed(rec.inst)
    return rec
end

function Q.checkEscort(questID, rec)
    local texts = Q.objectiveTexts(questID)
    for index = 1, #texts do
        if Q.isEscort(texts[index]) then
            rec.esc = true
            return true
        end
    end
    return rec.esc == true
end

function Q.onAccepted(first, second)
    if not Q.learnOn() then
        return nil
    end
    local questID = Q.idOrNil(second) or Q.idOrNil(first)
    if not questID then
        return nil
    end
    local rec, fresh = Q.record(questID, true)
    if not rec then
        return nil
    end
    local title = C_QuestLog and Q.stringOrNil(Q.pcallValue(C_QuestLog.GetTitleForQuestID, questID))
    if title then
        rec.t = title
    end
    rec.lvl = Q.questLevel(questID) or rec.lvl
    local id, inside = Q.currentInstance()
    if inside and id then
        rec.inst = id
    elseif not rec.inst then
        rec.inst = Q.instanceFor(questID)
    end
    if Q.isEscort(rec.t) then
        rec.esc = true
    end
    if not Q.checkEscort(questID, rec) then
        Q.after(Q.ACCEPT_RECHECK, function()
            local again = Q.record(questID, false)
            if again and Q.checkEscort(questID, again) then
                Q.changed(again.inst)
            end
        end)
    end
    if fresh then
        Q.stats.learned = Q.stats.learned + 1
    end
    Q.changed(rec.inst)
    return rec
end

function Q.shareReady()
    if not Q.shareOn() then
        return false
    end
    local d = Q.maps()
    if not d or type(d.encodeShared) ~= "function" or type(d.enqueue) ~= "function"
        or type(d.QUEST_KIND) ~= "string" then
        return false
    end
    if type(d.inGuild) == "function" and Q.pcallValue(d.inGuild) ~= true then
        return false
    end
    if type(d.registerPrefix) == "function" and Q.pcallValue(d.registerPrefix) ~= true then
        return false
    end
    return true
end

function Q.encode(questID, field)
    local rec = Q.record(questID, false)
    local place = rec and Q.tableOrNil(rec[field])
    local inst = rec and Q.idOrNil(rec.inst, Q.MAX_MAP)
    local d = Q.maps()
    if not place or not inst or not d or type(d.encodeShared) ~= "function" then
        return nil
    end
    local map = Q.idOrNil(place.map, Q.MAX_MAP) or 0
    local mx, my, hx, hy, room = 0, 0, 0, 0, 0
    if map > 0 then
        local x, y = Q.numberOrNil(place.x), Q.numberOrNil(place.y)
        if Q.inUnit(x, y) then
            mx, my = math.floor(x * Q.SCALE + 0.5), math.floor(y * Q.SCALE + 0.5)
        end
    elseif place.inst == inst then
        room = Q.roomIndex(inst, Q.stringOrNil(place.room))
        local x, y = Q.numberOrNil(place.x), Q.numberOrNil(place.y)
        if Q.inUnit(x, y) then
            hx, hy = x, y
        end
    end
    if map == 0 and room == 0 then
        return nil
    end
    local rest = string.format("%s;%d;%s;%d;%d;%d;%d;%d;%d", Q.TAG, questID, field == "turnin" and "t" or "g",
        Q.idOrNil(place.npc) or 0, map, mx, my, inst, room)
    local kind = type(d.QUEST_KIND) == "string" and d.QUEST_KIND or Q.QUEST_KIND
    local ok, text = pcall(d.encodeShared, inst, "world", 0, hx, hy, kind, rest)
    if not ok or type(text) ~= "string" then
        return nil
    end
    return text
end

function Q.share(questID, field)
    if not Q.shareReady() then
        return false
    end
    local text = Q.encode(questID, field)
    if not text then
        return false
    end
    local d = Q.maps()
    local ok, queued = pcall(d.enqueue, text)
    if ok and queued then
        Q.stats.sent = Q.stats.sent + 1
        return true
    end
    return false
end

function Q.roomNear(room, x, y)
    local cx, cy = Q.roomCenter(room)
    return cx ~= nil and math.abs(cx - x) <= Q.ROOM_MATCH and math.abs(cy - y) <= Q.ROOM_MATCH
end

function Q.sharedRoom(inst, index, x, y)
    local list = Q.rooms(inst)
    local found = Q.tableOrNil(list[index])
    x, y = Q.numberOrNil(x), Q.numberOrNil(y)
    if not Q.inUnit(x, y) or (x == 0 and y == 0) then
        return found
    end
    if found and Q.roomNear(found, x, y) then
        return found
    end
    for position = 1, #list do
        local room = Q.tableOrNil(list[position])
        if room and Q.roomNear(room, x, y) then
            return room
        end
    end
    return nil
end

function Q.decode(id, rest, x, y)
    rest = Q.stringOrNil(rest)
    if not rest or string.len(rest) > Q.REST_BYTES then
        return nil
    end
    local quest, kind, npc, map, mx, my, inst, room =
        string.match(rest, "^q;(%d+);([gt]);(%d+);(%d+);(%d+);(%d+);(%d+);(%d+)$")
    if not quest then
        return nil
    end
    quest, npc, map = Q.idOrNil(tonumber(quest)), tonumber(npc), tonumber(map)
    mx, my, inst, room = tonumber(mx), tonumber(my), Q.idOrNil(tonumber(inst), Q.MAX_MAP), tonumber(room)
    if not quest or not inst or inst ~= Q.numberOrNil(id) then
        return nil
    end
    if npc > Q.MAX_ID or map > Q.MAX_MAP or mx > Q.SCALE or my > Q.SCALE or room > Q.MAX_ROOM then
        return nil
    end
    if not Q.instanceEntry(inst) then
        return nil
    end
    local place = { npc = npc > 0 and npc or nil }
    if room > 0 then
        local found = Q.sharedRoom(inst, room, x, y)
        local name = found and Q.roomName(found)
        if not name then
            return nil
        end
        place.inst, place.room = inst, name
        local cx, cy = Q.roomCenter(found)
        if cx then
            place.x, place.y = Q.round4(cx), Q.round4(cy)
        end
    elseif map > 0 then
        if C_Map and type(C_Map.GetMapInfo) == "function"
            and not Q.tableOrNil(Q.pcallValue(C_Map.GetMapInfo, map)) then
            return nil
        end
        place.map, place.x, place.y = map, mx / Q.SCALE, my / Q.SCALE
    else
        return nil
    end
    return { quest = quest, field = kind == "t" and "turnin" or "giver", inst = inst, place = place }
end

function Q.receive(id, view, floor, x, y, rest, sender)
    Q.stats.received = Q.stats.received + 1
    if not Q.learnOn() or not Q.shareOn() then
        Q.stats.ignored = Q.stats.ignored + 1
        return false
    end
    local parsed = Q.decode(id, rest, x, y)
    if not parsed then
        Q.stats.rejected = Q.stats.rejected + 1
        return false
    end
    local who = Q.stringOrNil(sender) or "?"
    local key = string.format("%d:%s:%s", parsed.quest, parsed.field, who)
    if Q.heard[key] then
        Q.stats.duplicates = Q.stats.duplicates + 1
        return false
    end
    Q.heard[key] = true
    local store = Q.store(true)
    if not store then
        return false
    end
    local rec = Q.tableOrNil(store[parsed.quest])
    if rec then
        rec.n = (Q.numberOrNil(rec.n) or 1) + 1
        rec.inst = Q.idOrNil(rec.inst, Q.MAX_MAP) or parsed.inst
        if not Q.tableOrNil(rec[parsed.field]) then
            rec[parsed.field] = parsed.place
        end
        Q.stats.merged = Q.stats.merged + 1
    else
        rec = { n = 1, src = "guild", inst = parsed.inst }
        rec[parsed.field] = parsed.place
        local title = C_QuestLog and Q.stringOrNil(Q.pcallValue(C_QuestLog.GetTitleForQuestID, parsed.quest))
        if title then
            rec.t = title
        elseif C_QuestLog and type(C_QuestLog.RequestLoadQuestByID) == "function" then
            pcall(C_QuestLog.RequestLoadQuestByID, parsed.quest)
        end
        local quest = Q.dataQuest(parsed.quest)
        if quest and quest.escort == true then
            rec.esc = true
        end
        store[parsed.quest] = rec
        Q.stats.added = Q.stats.added + 1
    end
    Q.changed(rec.inst)
    return true
end

function Q.status(questID)
    if C_QuestLog and Q.bool(C_QuestLog.IsOnQuest, questID) then
        return "log"
    end
    if C_QuestLog and Q.bool(C_QuestLog.IsQuestFlaggedCompleted, questID) then
        return "done"
    end
    return "open"
end

function Q.zoneName(map)
    if not (C_Map and type(C_Map.GetMapInfo) == "function") then
        return nil
    end
    local info = Q.tableOrNil(Q.pcallValue(C_Map.GetMapInfo, map))
    return info and Q.stringOrNil(info.name) or nil
end

function Q.placeText(place, plain)
    place = Q.tableOrNil(place)
    if not place then
        return nil
    end
    local where
    if place.room then
        where = place.room
    elseif place.inst then
        where = Q.instanceName(place.inst)
    elseif place.map then
        where = Q.zoneName(place.map) or ("#" .. tostring(place.map))
    end
    local name = Q.stringOrNil(place.name)
    if name and where then
        if plain then
            return name .. ", " .. where
        end
        return string.format(L.INSTQ_AT, name, where)
    end
    if name then
        return name
    end
    if where then
        return string.format(L.INSTQ_IN, where)
    end
    return nil
end

function Q.belongs(rec, inst)
    if Q.idOrNil(rec.inst, Q.MAX_MAP) == inst then
        return true
    end
    local giver, turnin = Q.tableOrNil(rec.giver), Q.tableOrNil(rec.turnin)
    return (giver ~= nil and giver.inst == inst) or (turnin ~= nil and turnin.inst == inst)
end

function Q.entries(inst)
    local list, seen = {}, {}
    inst = Q.idOrNil(inst, Q.MAX_MAP)
    if not inst then
        return list
    end
    local data = Q.dataList(inst)
    for index = 1, #data do
        local quest = Q.tableOrNil(data[index])
        local id = quest and Q.idOrNil(quest.id)
        if id and not seen[id] then
            seen[id] = true
            local rec = Q.record(id, false)
            list[#list + 1] = { id = id, quest = quest, rec = rec }
        end
    end
    local store = Q.store(false)
    local ids = Q.sortedIDs(store)
    for index = 1, #ids do
        local id = ids[index]
        local rec = store[id]
        if not seen[id] and Q.belongs(rec, inst) then
            seen[id] = true
            list[#list + 1] = { id = id, quest = Q.dataQuest(id), rec = rec }
        end
    end
    for id, ship in pairs(Q.shippedIndex()) do
        if not seen[id] and Q.shipBelongs(ship, inst) then
            seen[id] = true
            list[#list + 1] = { id = id, quest = Q.dataQuest(id), rec = Q.record(id, false) }
        end
    end
    for index = 1, #list do
        local item = list[index]
        item.ship = Q.shipped(item.id)
        if not item.rec and not item.quest and item.ship and item.ship.t then
            item.title = item.ship.t
        else
            item.title = Q.titleOf(item.id)
        end
        item.lvl = (item.quest and Q.idOrNil(item.quest.lvl, 1000)) or (item.rec and Q.idOrNil(item.rec.lvl, 1000))
        item.esc = (item.quest and item.quest.escort == true) or (item.rec and item.rec.esc == true) or false
        item.kind = item.quest and Q.stringOrNil(item.quest.kind) or nil
    end
    table.sort(list, function(a, b)
        local la, lb = a.lvl or 1000, b.lvl or 1000
        if la ~= lb then
            return la < lb
        end
        if a.title ~= b.title then
            return a.title < b.title
        end
        return a.id < b.id
    end)
    return list
end

function Q.isGuess(item)
    return type(item) == "table" and type(item.quest) == "table" and item.quest.src == "text"
end

function Q.itemLabel(item)
    local text = string.format("[%s] %s", item.lvl and tostring(item.lvl) or "?", item.title)
    local tag = item.kind and Q.KIND_TAGS[item.kind]
    if tag then
        text = text .. " (" .. L[tag] .. ")"
    end
    local badge = item.kind and Q.KIND_BADGES[item.kind]
    if badge then
        text = string.format("%s |c%s%s|r", text, Q.COLOR_BADGE, L[badge])
    end
    if item.esc then
        text = string.format("%s |c%s%s|r", text, Q.COLOR_ESCORT, L.INSTQ_BADGE_ESCORT)
    end
    if Q.isGuess(item) then
        text = string.format("%s |c%s%s|r", text, Q.COLOR_GUESS, L.INSTQ_SRC_TEXT)
    end
    return text
end

function Q.itemSub(item)
    local status = Q.status(item.id)
    local parts = { L[Q.STATUS_TEXT[status]] }
    local giver = Q.placeText((Q.fieldPlace(item.rec, item.ship, "giver")))
    if giver then
        parts[#parts + 1] = giver
    end
    return table.concat(parts, Q.SEP), status
end

function Q.changed(inst)
    local d = Q.maps()
    if d and inst and type(d.isShown) == "function" and Q.pcallValue(d.isShown) == true
        and type(d.state) == "table" and d.state.id == inst and type(d.refresh) == "function" then
        local ok, err = pcall(d.refresh)
        if not ok then
            Q.fail(err)
        end
    end
    Q.schedulePanel()
    local poi = Q.tableOrNil(ns.mapPOI)
    if poi and type(poi.refresh) == "function" then
        pcall(poi.refresh)
    end
end

function Q.panelShown()
    local frame = Q.frame
    return frame ~= nil and Q.bool(frame.IsVisible, frame)
end

function Q.schedulePanel()
    if not Q.panelShown() or Q.renderPending then
        return
    end
    Q.renderPending = true
    if not Q.after(0, function()
        Q.renderPending = false
        Q.render()
    end) then
        Q.renderPending = false
        Q.render()
    end
end

function Q.ui(name, ...)
    local d = Q.maps()
    if d and type(d[name]) == "function" then
        return d[name](...)
    end
    return nil
end

function Q.text(parent, fonts, layer)
    local d = Q.maps()
    if d and type(d.text) == "function" then
        return d.text(parent, fonts, layer)
    end
    local fontString = parent:CreateFontString(nil, layer or "OVERLAY")
    for index = 1, #fonts do
        local object = _G[fonts[index]]
        if object ~= nil and pcall(fontString.SetFontObject, fontString, object) then
            break
        end
    end
    return fontString
end

function Q.oneLine(fontString, justify)
    fontString:SetJustifyH(justify or "LEFT")
    Q.try(fontString, "SetWordWrap", false)
    Q.try(fontString, "SetMaxLines", 1)
end

function Q.wrapText(fontString)
    fontString:SetJustifyH("LEFT")
    Q.try(fontString, "SetJustifyV", "TOP")
    Q.try(fontString, "SetWordWrap", true)
end

function Q.fill(parent, layer, color)
    local texture = parent:CreateTexture(nil, layer)
    texture:SetAllPoints(parent)
    texture:SetColorTexture(color[1], color[2], color[3], color[4])
    return texture
end

function Q.button(parent, width, label)
    local d = Q.maps()
    if d and type(d.stdButton) == "function" then
        local ok, button = pcall(d.stdButton, parent, width, Q.BUTTON_HEIGHT, label)
        if ok and type(button) == "table" then
            return button
        end
    end
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(width, Q.BUTTON_HEIGHT)
    Q.fill(button, "BACKGROUND", { 0.35, 0.08, 0.06, 1 })
    button.label = Q.text(button, Q.FONT_SMALL)
    button.label:SetPoint("CENTER", button, "CENTER", 0, 0)
    button.label:SetText(label)
    return button
end

function Q.setLabel(button, text)
    if button.label then
        button.label:SetText(text)
    else
        pcall(button.SetText, button, text)
    end
end

function Q.setColor(fontString, color)
    fontString:SetTextColor(color[1], color[2], color[3])
end

function Q.tip()
    if type(ns.tip) ~= "function" then
        return nil
    end
    local tip = Q.pcallValue(ns.tip)
    if type(tip) ~= "table" then
        return nil
    end
    return tip
end

function Q.tipLine(tip, text, color, wrap)
    if not text then
        return
    end
    color = color or Q.COLOR_WHITE
    pcall(tip.AddLine, tip, text, color[1], color[2], color[3], wrap and true or false)
end

function Q.hideTip()
    local tip = Q.tip()
    if tip then
        pcall(tip.Hide, tip)
    end
end

function Q.gamepad()
    if type(ns.gamepadSafe) ~= "function" then
        return false
    end
    local value = Q.pcallValue(ns.gamepadSafe)
    return value == true
end

function Q.width()
    local frame = Q.frame
    local width = frame and Q.numberOrNil(Q.call(frame, "GetWidth"))
    if not width or width < 60 then
        local d = Q.maps()
        width = d and Q.numberOrNil(d.SIDE_WIDTH) or Q.WIDTH
    end
    return width
end

function Q.height()
    local frame = Q.frame
    local height = frame and Q.numberOrNil(Q.call(frame, "GetHeight"))
    if not height or height < Q.HEAD + Q.ROW then
        height = Q.HEIGHT
    end
    return height
end

function Q.scrollStep()
    if Q.detail then
        return Q.WHEEL
    end
    return Q.ROW
end

function Q.wheel(delta)
    Q.scroll(delta)
end

function Q.scrollRow(row)
    local hub = ns.hub
    local handle = Q.scrollHandle
    if handle and type(hub) == "table" and type(hub.scrollRow) == "function" then
        local ok, added = pcall(hub.scrollRow, handle, row)
        if ok and added then
            return
        end
    end
    Q.try(row, "EnableMouseWheel", true)
    row:SetScript("OnMouseWheel", Q.safe(function(_, delta)
        Q.scroll(delta)
    end))
end

function Q.scrollAttach(frame)
    local hub = ns.hub
    if type(hub) == "table" and type(hub.scrollAttach) == "function" then
        local ok, handle = pcall(hub.scrollAttach, frame, Q.safe(Q.wheel), Q.scrollStep, Q.SCROLL_PRIORITY)
        if ok and type(handle) == "table" then
            Q.scrollHandle = handle
            return handle
        end
    end
    Q.scrollHandle = nil
    Q.try(frame, "EnableMouseWheel", true)
    frame:SetScript("OnMouseWheel", Q.safe(function(_, delta)
        Q.scroll(delta)
    end))
    return nil
end

function Q.buildPanel(parent)
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetAllPoints(parent)
    Q.fill(frame, "BACKGROUND", Q.COLOR_PANEL)
    Q.try(frame, "SetClipsChildren", true)
    frame:EnableMouse(true)
    Q.scrollAttach(frame)
    Q.frame = frame

    local list = CreateFrame("Frame", nil, frame)
    list:SetAllPoints(frame)
    frame.list = list
    local head = Q.text(list, Q.FONT_TITLE)
    head:SetPoint("TOPLEFT", list, "TOPLEFT", 8, -6)
    head:SetPoint("TOPRIGHT", list, "TOPRIGHT", -8, -6)
    Q.oneLine(head)
    Q.setColor(head, Q.COLOR_GOLD)
    list.head = head
    local empty = Q.text(list, Q.FONT_SMALL)
    empty:SetPoint("TOPLEFT", list, "TOPLEFT", 8, -Q.HEAD - Q.SEARCH - 4)
    empty:SetPoint("TOPRIGHT", list, "TOPRIGHT", -8, -Q.HEAD - Q.SEARCH - 4)
    Q.wrapText(empty)
    empty:Hide()
    list.empty = empty
    local foot = Q.text(list, Q.FONT_DIM)
    foot:SetPoint("BOTTOMLEFT", list, "BOTTOMLEFT", 8, 3)
    foot:SetPoint("BOTTOMRIGHT", list, "BOTTOMRIGHT", -8, 3)
    Q.oneLine(foot)
    list.foot = foot
    list.rows = {}
    Q.buildSearch(list)

    local detail = CreateFrame("Frame", nil, frame)
    detail:SetAllPoints(frame)
    Q.try(detail, "SetClipsChildren", true)
    detail:Hide()
    frame.detail = detail
    local back = CreateFrame("Button", nil, detail)
    back:SetSize(Q.BACK, Q.BACK)
    back:SetPoint("TOPLEFT", detail, "TOPLEFT", 4, -4)
    local highlight = back:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints(back)
    highlight:SetColorTexture(1, 1, 1, 0.15)
    local arrow = Q.text(back, Q.FONT_TITLE)
    arrow:SetPoint("CENTER", back, "CENTER", 0, 0)
    arrow:SetText("<")
    back:SetScript("OnClick", Q.safe(Q.backToList))
    back:SetScript("OnEnter", Q.safe(function(self)
        local tip = Q.tip()
        if not tip then
            return
        end
        tip:SetOwner(self, "ANCHOR_RIGHT")
        Q.tipLine(tip, L.INSTQ_BACK)
        tip:Show()
    end))
    back:SetScript("OnLeave", Q.safe(Q.hideTip))
    detail.back = back
    local content = CreateFrame("Frame", nil, detail)
    content:SetPoint("TOPLEFT", detail, "TOPLEFT", 0, -(Q.BACK + 6))
    content:SetPoint("TOPRIGHT", detail, "TOPRIGHT", 0, -(Q.BACK + 6))
    content:SetHeight(1)
    detail.content = content
    detail.lines = {}
    detail.rewards = {}
    detail.showButton = Q.button(content, 80, L.INSTQ_SHOW_MAP)
    detail.showButton:SetScript("OnClick", Q.safe(function()
        local finder = Q.finder()
        if finder and finder.canShow(Q.detail) then
            finder.show(Q.detail)
        else
            Q.showOnMap(Q.detail)
        end
    end))
    detail.wayButton = Q.button(content, 80, L.INSTQ_WAYPOINT)
    detail.wayButton:SetScript("OnClick", Q.safe(function()
        Q.setWaypoint(Q.detail)
    end))
    frame:Hide()
    return frame
end

function Q.buildSearch(list)
    local ok, box = pcall(CreateFrame, "EditBox", nil, list, "InputBoxTemplate")
    local templated = ok and type(box) == "table"
    if not templated then
        box = CreateFrame("EditBox", nil, list)
        Q.fill(box, "BACKGROUND", { 0.16, 0.19, 0.24, 1 })
        Q.try(box, "SetTextInsets", 6, 6, 0, 0)
        Q.try(box, "SetFontObject", _G.ChatFontNormal or _G.GameFontHighlightSmall)
    end
    box.templated = templated
    box:SetHeight(Q.SEARCH - 4)
    Q.try(box, "SetAutoFocus", false)
    Q.try(box, "SetMaxLetters", Q.SEARCH_LETTERS)
    local hint = Q.text(box, Q.FONT_DIM)
    hint:SetPoint("LEFT", box, "LEFT", templated and 2 or 6, 0)
    hint:SetText(L.QFIND_PLACEHOLDER)
    box.hint = hint
    box:SetScript("OnTextChanged", Q.safe(function(self)
        local text = self:GetText()
        if Q.isSecret(text) or type(text) ~= "string" then
            text = ""
        end
        Q.updateHint(self)
        if text ~= Q.filter then
            Q.filter = text
            Q.listOffset = 0
            if Q.frame and not Q.detail then
                Q.renderList()
            end
        end
    end))
    box:SetScript("OnEditFocusGained", Q.safe(function(self)
        self.focused = true
        Q.updateHint(self)
    end))
    box:SetScript("OnEditFocusLost", Q.safe(function(self)
        self.focused = false
        Q.updateHint(self)
    end))
    box:SetScript("OnEscapePressed", Q.safe(function(self)
        self:ClearFocus()
    end))
    box:SetScript("OnEnterPressed", Q.safe(function(self)
        self:ClearFocus()
    end))
    list.search = box
    local clearX = Q.button(list, Q.CLEAR_X_WIDTH, L.QFIND_CLEAR_X)
    clearX:SetPoint("TOPRIGHT", list, "TOPRIGHT", -6, -Q.HEAD + 1)
    clearX:SetScript("OnClick", Q.safe(function()
        local finder = Q.finder()
        if finder then
            finder.clear("user")
        end
    end))
    clearX:Hide()
    list.clearX = clearX
end

function Q.updateHint(box)
    local text = box:GetText()
    if box.focused or (type(text) == "string" and not Q.isSecret(text) and text ~= "") then
        box.hint:Hide()
    else
        box.hint:Show()
    end
end

function Q.searchTop()
    if Q.finder() then
        return Q.HEAD + Q.SEARCH
    end
    return Q.HEAD
end

function Q.listRow(list, index)
    local row = list.rows[index]
    if row then
        return row
    end
    row = CreateFrame("Button", nil, list)
    row:SetHeight(Q.ROW)
    row:SetPoint("TOPLEFT", list, "TOPLEFT", 4, -Q.searchTop() - (index - 1) * Q.ROW)
    row:SetPoint("TOPRIGHT", list, "TOPRIGHT", -4, -Q.searchTop() - (index - 1) * Q.ROW)
    local highlight = row:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints(row)
    highlight:SetColorTexture(1, 1, 1, 0.1)
    row.show = Q.button(row, Q.SHOW_WIDTH, L.QFIND_SHOW)
    Q.try(row.show, "SetHeight", Q.SHOW_HEIGHT)
    row.show:SetPoint("RIGHT", row, "RIGHT", -2, 0)
    row.show:SetScript("OnClick", Q.safe(function()
        local finder = Q.finder()
        if finder and row.questID then
            finder.show(row.questID)
        end
    end))
    row.show:Hide()
    row.label = Q.text(row, Q.FONT_TEXT)
    row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 4, -3)
    row.label:SetPoint("TOPRIGHT", row, "TOPRIGHT", -4, -3)
    Q.oneLine(row.label)
    row.sub = Q.text(row, Q.FONT_DIM)
    row.sub:SetPoint("TOPLEFT", row.label, "BOTTOMLEFT", 0, -3)
    row.sub:SetPoint("TOPRIGHT", row.label, "BOTTOMRIGHT", 0, -3)
    Q.oneLine(row.sub)
    row:EnableMouse(true)
    Q.try(row, "RegisterForClicks", "LeftButtonUp")
    row:SetScript("OnClick", Q.safe(function(self)
        if self.questID then
            Q.showDetail(self.questID)
        end
    end))
    row:SetScript("OnEnter", Q.safe(Q.rowEnter))
    row:SetScript("OnLeave", Q.safe(Q.hideTip))
    Q.scrollRow(row)
    Q.scrollRow(row.show)
    list.rows[index] = row
    return row
end

function Q.questLines(item)
    local lines = {}
    if item.lvl then
        lines[#lines + 1] = string.format(L.INSTQ_LEVEL, item.lvl)
    end
    local kind = item.kind and Q.KIND_NAMES[item.kind]
    if kind then
        lines[#lines + 1] = L[kind]
    end
    if item.esc then
        lines[#lines + 1] = L.INSTQ_ESCORT
    end
    if Q.isGuess(item) then
        lines[#lines + 1] = L.INSTQ_SRC_TEXT_TIP
    end
    local ship = item.ship or Q.shipped(item.id)
    local giver = Q.placeText((Q.fieldPlace(item.rec, ship, "giver")), true)
    if giver then
        lines[#lines + 1] = string.format(L.INSTQ_GIVER, giver)
    end
    local turnin = Q.placeText((Q.fieldPlace(item.rec, ship, "turnin")), true)
    if turnin then
        lines[#lines + 1] = string.format(L.INSTQ_TURNIN, turnin)
    end
    return lines
end

function Q.rowEnter(row)
    local item = row.item
    local tip = Q.tip()
    if not item or not tip then
        return
    end
    tip:SetOwner(row, "ANCHOR_RIGHT")
    Q.tipLine(tip, item.title, Q.COLOR_GOLD)
    local status = Q.status(item.id)
    Q.tipLine(tip, L[Q.STATUS_TEXT[status]], Q.STATUS_COLORS[status])
    local lines = Q.questLines(item)
    for index = 1, #lines do
        Q.tipLine(tip, lines[index], Q.COLOR_WHITE, true)
    end
    tip:Show()
end

function Q.capacity()
    return math.max(1, math.floor((Q.height() - Q.searchTop() - Q.FOOT) / Q.ROW))
end

function Q.filtered(items)
    local finder = Q.finder()
    local needle = finder and finder.needle(Q.filter)
    if not needle then
        return items, false
    end
    local out = {}
    for index = 1, #items do
        if finder.matches(items[index].id, items[index].title, needle) then
            out[#out + 1] = items[index]
        end
    end
    return out, true
end

function Q.layoutSearch(list)
    local finder = Q.finder()
    local active = finder ~= nil and finder.target() ~= nil
    local box = list.search
    if box then
        box:ClearAllPoints()
        box:SetPoint("TOPLEFT", list, "TOPLEFT", box.templated and 12 or 8, -Q.HEAD)
        box:SetPoint("TOPRIGHT", list, "TOPRIGHT", active and -(Q.CLEAR_X_WIDTH + 12) or -8, -Q.HEAD)
        if finder then
            box:Show()
        else
            box:Hide()
        end
    end
    if list.clearX then
        if active then
            list.clearX:Show()
        else
            list.clearX:Hide()
        end
    end
end

function Q.renderList()
    local frame = Q.frame
    local list = frame.list
    frame.detail:Hide()
    list:Show()
    local all = Q.entries(Q.inst)
    local items, filtering = Q.filtered(all)
    Q.layoutSearch(list)
    if filtering then
        list.head:SetText(string.format(L.QFIND_HEAD_FILTER, #items, #all))
    else
        list.head:SetText(string.format(L.INSTQ_HEAD, #items))
    end
    local finder = Q.finder()
    local capacity = Q.capacity()
    Q.listOffset = math.max(0, math.min(Q.listOffset, #items - capacity))
    for index = 1, math.max(capacity, #list.rows) do
        local item = index <= capacity and items[Q.listOffset + index] or nil
        if item then
            local row = Q.listRow(list, index)
            row.item = item
            row.questID = item.id
            row.label:SetText(Q.itemLabel(item))
            local sub, status = Q.itemSub(item)
            row.sub:SetText(sub)
            Q.setColor(row.sub, Q.STATUS_COLORS[status])
            local showable = finder ~= nil and finder.canShow(item.id)
            row.label:ClearAllPoints()
            row.label:SetPoint("TOPLEFT", row, "TOPLEFT", 4, -3)
            row.label:SetPoint("TOPRIGHT", row, "TOPRIGHT", showable and -(Q.SHOW_WIDTH + 6) or -4, -3)
            if showable then
                row.show:Show()
            else
                row.show:Hide()
            end
            row:Show()
        elseif list.rows[index] then
            list.rows[index].item = nil
            list.rows[index].questID = nil
            list.rows[index]:Hide()
        end
    end
    if #items == 0 and filtering then
        list.empty:SetText(L.QFIND_NO_HITS)
        list.empty:Show()
    elseif #items == 0 then
        local text = L.INSTQ_EMPTY
        if not Q.tableOrNil(ns.mapQuests) then
            text = text .. "\n\n" .. L.INSTQ_EMPTY_SCAN
        end
        list.empty:SetText(text)
        list.empty:Show()
    else
        list.empty:Hide()
    end
    if #items > capacity then
        list.foot:SetText(string.format(L.INSTQ_RANGE, Q.listOffset + 1,
            math.min(#items, Q.listOffset + capacity), #items))
    else
        list.foot:SetText("")
    end
    return items
end

function Q.detailLine(detail, index, fonts)
    local line = detail.lines[index]
    if not line then
        line = Q.text(detail.content, fonts or Q.FONT_SMALL)
        Q.wrapText(line)
        detail.lines[index] = line
    end
    return line
end

function Q.rewardRow(detail, index)
    local row = detail.rewards[index]
    if row then
        return row
    end
    row = CreateFrame("Button", nil, detail.content)
    row:SetHeight(Q.REWARD_ROW)
    local highlight = row:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints(row)
    highlight:SetColorTexture(1, 1, 1, 0.1)
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(Q.ICON, Q.ICON)
    row.icon:SetPoint("LEFT", row, "LEFT", 2, 0)
    row.label = Q.text(row, Q.FONT_SMALL)
    row.label:SetPoint("LEFT", row.icon, "RIGHT", 6, 0)
    row.label:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    Q.oneLine(row.label)
    row:EnableMouse(true)
    row:SetScript("OnEnter", Q.safe(Q.rewardEnter))
    row:SetScript("OnLeave", Q.safe(Q.hideTip))
    Q.scrollRow(row)
    detail.rewards[index] = row
    return row
end

function Q.itemInfo(itemID)
    local info = Q.tableOrNil(Q.mapsCall("itemInfo", itemID))
    if info then
        return info
    end
    local fn = C_Item and C_Item.GetItemInfo or GetItemInfo
    if type(fn) ~= "function" then
        return nil
    end
    local ok, name, link, quality = pcall(fn, itemID)
    name = ok and Q.stringOrNil(name) or nil
    if not name then
        return nil
    end
    return { name = name, link = Q.stringOrNil(link), quality = Q.numberOrNil(quality) }
end

function Q.itemIcon(itemID, info)
    local icon = info and (Q.numberOrNil(info.icon) or Q.stringOrNil(info.icon))
    if icon then
        return icon
    end
    local fn = C_Item and C_Item.GetItemIconByID or GetItemIcon
    local value = Q.pcallValue(fn, itemID)
    return Q.numberOrNil(value) or Q.stringOrNil(value)
end

function Q.askItem(itemID)
    if Q.itemAsked[itemID] then
        return
    end
    Q.itemAsked[itemID] = true
    if C_Item and type(C_Item.RequestLoadItemDataByID) == "function" then
        pcall(C_Item.RequestLoadItemDataByID, itemID)
    end
end

function Q.qualityColor(quality)
    local d = Q.maps()
    if d and type(d.qualityColor) == "function" then
        local ok, r, g, b = pcall(d.qualityColor, quality)
        if ok and Q.numberOrNil(r) and Q.numberOrNil(g) and Q.numberOrNil(b) then
            return r, g, b
        end
    end
    return 1, 1, 1
end

function Q.fillReward(row, reward)
    local itemID = Q.idOrNil(reward.i)
    row.itemID = itemID
    row.count = Q.idOrNil(reward.n) or 1
    if not itemID then
        row:Hide()
        return false
    end
    local info = Q.itemInfo(itemID)
    if not info then
        Q.askItem(itemID)
    end
    row.itemName = info and info.name or ("#" .. tostring(itemID))
    row.quality = info and info.quality or nil
    local icon = Q.itemIcon(itemID, info) or Q.ICON_UNKNOWN
    row.icon:SetTexture(icon)
    local text = row.itemName
    if row.count > 1 then
        text = string.format("%s x%d", text, row.count)
    end
    row.label:SetText(text)
    row.label:SetTextColor(Q.qualityColor(row.quality))
    row:Show()
    return true
end

function Q.rewardEnter(row)
    local tip = Q.tip()
    if not row.itemID or not tip then
        return
    end
    tip:SetOwner(row, "ANCHOR_RIGHT")
    local shown = false
    if not Q.gamepad() and type(tip.SetItemByID) == "function" then
        shown = pcall(tip.SetItemByID, tip, row.itemID)
    end
    if not shown then
        local r, g, b = Q.qualityColor(row.quality)
        Q.tipLine(tip, row.itemName, { r, g, b })
    end
    if row.count and row.count > 1 then
        Q.tipLine(tip, string.format(L.INSTQ_COUNT, row.count), Q.COLOR_GRAY)
    end
    tip:Show()
end

function Q.moneyText(money)
    money = Q.numberOrNil(money)
    if not money or money <= 0 then
        return nil
    end
    if type(GetCoinTextureString) == "function" then
        local text = Q.stringOrNil(Q.pcallValue(GetCoinTextureString, money))
        if text then
            return text
        end
    end
    local gold = math.floor(money / 10000)
    local silver = math.floor((money % 10000) / 100)
    local copper = money % 100
    return string.format(L.INSTQ_COIN, gold, silver, copper)
end

function Q.detailItem(questID)
    local quest, dataInst = Q.dataQuest(questID)
    local rec = Q.record(questID, false)
    local item = { id = questID, quest = quest, rec = rec, title = Q.titleOf(questID) }
    item.lvl = (quest and Q.idOrNil(quest.lvl, 1000)) or (rec and Q.idOrNil(rec.lvl, 1000))
    item.esc = (quest and quest.escort == true) or (rec and rec.esc == true) or false
    item.kind = quest and Q.stringOrNil(quest.kind) or nil
    item.ship = Q.shipped(questID)
    item.inst = dataInst or (rec and Q.idOrNil(rec.inst, Q.MAX_MAP)) or (item.ship and item.ship.inst)
    if not rec and not quest and item.ship and item.ship.t then
        item.title = item.ship.t
    end
    return item
end

function Q.mapPlace(item)
    local rec, ship = item.rec, item.ship or Q.shipped(item.id)
    if not rec and not ship then
        return nil, nil
    end
    local fields = { "giver", "turnin" }
    for index = 1, #fields do
        local place = Q.tableOrNil((Q.fieldPlace(rec, ship, fields[index])))
        if place and place.inst and Q.inUnit(Q.numberOrNil(place.x), Q.numberOrNil(place.y)) then
            return place, "inst"
        end
    end
    for index = 1, #fields do
        local place = Q.tableOrNil((Q.fieldPlace(rec, ship, fields[index])))
        if place and place.map then
            return place, "zone"
        end
    end
    return nil, nil
end

function Q.zonePlace(item)
    local rec, ship = item.rec, item.ship or Q.shipped(item.id)
    if not rec and not ship then
        return nil
    end
    local fields = { "giver", "turnin" }
    for index = 1, #fields do
        local place = Q.tableOrNil((Q.fieldPlace(rec, ship, fields[index])))
        if place and place.map and Q.inUnit(Q.numberOrNil(place.x), Q.numberOrNil(place.y)) then
            return place
        end
    end
    return nil
end

function Q.renderDetail()
    local frame = Q.frame
    local detail = frame.detail
    frame.list:Hide()
    detail:Show()
    local item = Q.detailItem(Q.detail)
    local quest, rec = item.quest, item.rec
    local width = Q.width() - 16
    local content = detail.content
    local y = 0
    local used = 0
    local function put(fonts, text, color)
        if not text or text == "" then
            return
        end
        used = used + 1
        local line = Q.detailLine(detail, used, fonts)
        Q.try(line, "SetFontObject", _G[fonts[1]])
        line:ClearAllPoints()
        line:SetPoint("TOPLEFT", content, "TOPLEFT", 8, -y)
        line:SetWidth(width)
        line:SetText(text)
        Q.setColor(line, color or Q.COLOR_WHITE)
        line:Show()
        local height = Q.numberOrNil(Q.call(line, "GetStringHeight")) or 12
        y = y + math.max(12, height) + Q.GAP
    end
    put(Q.FONT_TITLE, item.title, Q.COLOR_GOLD)
    local info = {}
    if item.lvl then
        info[#info + 1] = string.format(L.INSTQ_LEVEL, item.lvl)
    end
    local minimum = quest and Q.idOrNil(quest.min, 1000)
    if minimum then
        info[#info + 1] = string.format(L.INSTQ_MIN_LEVEL, minimum)
    end
    local kind = item.kind and Q.KIND_NAMES[item.kind]
    if kind then
        info[#info + 1] = L[kind]
    end
    if item.esc then
        info[#info + 1] = string.format("|c%s%s|r", Q.COLOR_ESCORT, L.INSTQ_ESCORT)
    end
    if Q.isGuess(item) then
        info[#info + 1] = string.format("|c%s%s|r", Q.COLOR_GUESS, L.INSTQ_SRC_TEXT)
    end
    local giverPlace, giverShipped = Q.fieldPlace(rec, item.ship, "giver")
    local turninPlace, turninShipped = Q.fieldPlace(rec, item.ship, "turnin")
    if (giverShipped and giverPlace) or (turninShipped and turninPlace) then
        info[#info + 1] = string.format("|c%s%s|r", Q.COLOR_GUESS, L.INSTQ_SRC_DATA)
    end
    put(Q.FONT_SMALL, table.concat(info, Q.SEP), Q.COLOR_WHITE)
    local status = Q.status(item.id)
    put(Q.FONT_SMALL, L[Q.STATUS_TEXT[status]], Q.STATUS_COLORS[status])
    if item.inst then
        put(Q.FONT_DIM, Q.instanceName(item.inst), Q.COLOR_GRAY)
    end
    local giver = Q.placeText(giverPlace, true)
    if giver then
        put(Q.FONT_SMALL, string.format(L.INSTQ_GIVER, giver))
    end
    local turnin = Q.placeText(turninPlace, true)
    if turnin then
        put(Q.FONT_SMALL, string.format(L.INSTQ_TURNIN, turnin))
    end
    local objective = (quest and Q.stringOrNil(quest.obj)) or (rec and Q.stringOrNil(rec.obj))
    if objective then
        put(Q.FONT_TITLE, L.INSTQ_OBJECTIVES, Q.COLOR_GOLD)
        put(Q.FONT_SMALL, objective)
    end
    local source = quest or rec or Q.EMPTY
    local rewards = Q.tableOrNil(source.rewards) or Q.EMPTY
    local choices = Q.tableOrNil(source.choices) or Q.EMPTY
    local money = Q.moneyText(source.money)
    local xp = Q.idOrNil(source.xp)
    local rowIndex = 0
    local function rewardRows(list)
        for index = 1, #list do
            local reward = Q.tableOrNil(list[index])
            if reward then
                rowIndex = rowIndex + 1
                local row = Q.rewardRow(detail, rowIndex)
                row:ClearAllPoints()
                row:SetPoint("TOPLEFT", content, "TOPLEFT", 6, -y)
                row:SetWidth(width)
                if Q.fillReward(row, reward) then
                    y = y + Q.REWARD_ROW
                end
            end
        end
    end
    if #rewards > 0 or money or xp then
        put(Q.FONT_TITLE, L.INSTQ_REWARDS, Q.COLOR_GOLD)
        rewardRows(rewards)
        if money then
            put(Q.FONT_SMALL, string.format(L.INSTQ_MONEY, money))
        end
        if xp then
            put(Q.FONT_SMALL, string.format(L.INSTQ_XP, xp))
        end
    end
    if #choices > 0 then
        put(Q.FONT_TITLE, L.INSTQ_CHOICES, Q.COLOR_GOLD)
        rewardRows(choices)
    end
    for index = rowIndex + 1, #detail.rewards do
        detail.rewards[index].itemID = nil
        detail.rewards[index]:Hide()
    end
    local prev = quest and Q.idOrNil(quest.prev)
    if prev then
        put(Q.FONT_SMALL, string.format(L.INSTQ_PREV, Q.titleOf(prev)), Q.COLOR_GRAY)
    end
    local nextQuest = quest and Q.idOrNil(quest["next"])
    if nextQuest then
        put(Q.FONT_SMALL, string.format(L.INSTQ_NEXT, Q.titleOf(nextQuest)), Q.COLOR_GRAY)
    end
    local place = Q.mapPlace(item)
    local zone = Q.zonePlace(item)
    local half = math.floor((width - Q.GAP) / 2)
    detail.showButton:ClearAllPoints()
    detail.wayButton:ClearAllPoints()
    if place then
        detail.showButton:SetWidth(zone and half or width)
        detail.showButton:SetPoint("TOPLEFT", content, "TOPLEFT", 8, -y - 2)
        detail.showButton:Show()
    else
        detail.showButton:Hide()
    end
    if zone then
        detail.wayButton:SetWidth(place and half or width)
        if place then
            detail.wayButton:SetPoint("LEFT", detail.showButton, "RIGHT", Q.GAP, 0)
        else
            detail.wayButton:SetPoint("TOPLEFT", content, "TOPLEFT", 8, -y - 2)
        end
        detail.wayButton:Show()
    else
        detail.wayButton:Hide()
    end
    if place or zone then
        y = y + Q.BUTTON_HEIGHT + Q.GAP + 2
    end
    for index = used + 1, #detail.lines do
        detail.lines[index]:SetText("")
        detail.lines[index]:Hide()
    end
    detail.contentHeight = y
    local visible = Q.height() - Q.BACK - 6
    local limit = math.max(0, y - visible)
    Q.detailOffset = math.max(0, math.min(Q.detailOffset, limit))
    content:SetHeight(math.max(1, y))
    content:ClearAllPoints()
    content:SetPoint("TOPLEFT", detail, "TOPLEFT", 0, -(Q.BACK + 6) + Q.detailOffset)
    content:SetPoint("TOPRIGHT", detail, "TOPRIGHT", 0, -(Q.BACK + 6) + Q.detailOffset)
    return item
end

function Q.render()
    local frame = Q.frame
    if not frame then
        return
    end
    if Q.detail then
        Q.renderDetail()
    else
        Q.renderList()
    end
end

function Q.scroll(delta)
    delta = Q.numberOrNil(delta)
    if not delta or not Q.frame then
        return
    end
    if Q.detail then
        Q.detailOffset = math.max(0, Q.detailOffset - delta * Q.WHEEL)
    else
        Q.listOffset = math.max(0, Q.listOffset - delta)
    end
    Q.render()
end

function Q.showDetail(questID)
    questID = Q.idOrNil(questID)
    if not questID then
        return false
    end
    Q.detail = questID
    Q.detailOffset = 0
    Q.hideTip()
    Q.render()
    return true
end

function Q.backToList()
    Q.detail = nil
    Q.detailOffset = 0
    Q.hideTip()
    Q.render()
end

function Q.refreshPanel(frame, id, entry)
    Q.frame = frame or Q.frame
    id = Q.idOrNil(id, Q.MAX_MAP)
    if id ~= Q.inst then
        Q.inst = id
        Q.detail = nil
        Q.listOffset = 0
        Q.detailOffset = 0
    end
    if Q.frame then
        Q.frame:Show()
        Q.render()
    end
end

function Q.hidePanel(frame)
    Q.hideTip()
    if frame then
        frame:Hide()
    end
end

function Q.openDetail(questID, inst)
    local d = Q.maps()
    inst = Q.idOrNil(inst, Q.MAX_MAP)
    if d and inst and type(d.state) == "table" and d.state.id ~= inst and type(d.open) == "function" then
        pcall(d.open, inst)
    end
    if d and type(d.showPanel) == "function" then
        pcall(d.showPanel, Q.PANEL_KEY)
    end
    if inst then
        Q.inst = inst
    end
    Q.detail = Q.idOrNil(questID)
    Q.detailOffset = 0
    Q.schedulePanel()
    return Q.detail ~= nil
end

function Q.pulseBig(questID)
    local pulse = Q.pulse
    if not pulse or pulse.id ~= questID then
        return false
    end
    local phase = math.floor((Q.tick() - pulse.start) / Q.PULSE_HALF)
    if phase >= Q.PULSE_COUNT * 2 then
        Q.pulse = nil
        return false
    end
    return phase % 2 == 0
end

function Q.pulseStep(token, left)
    if token ~= Q.pulseToken then
        return
    end
    Q.mapsCall("refresh")
    if left > 0 then
        Q.after(Q.PULSE_HALF, function()
            Q.pulseStep(token, left - 1)
        end)
    else
        Q.pulse = nil
        Q.mapsCall("refresh")
    end
end

function Q.showOnMap(questID)
    questID = Q.idOrNil(questID)
    if not questID then
        return false
    end
    local item = Q.detailItem(questID)
    local place, kind = Q.mapPlace(item)
    if not place then
        Q.say(L.INSTQ_NO_PLACE)
        return false
    end
    local d = Q.maps()
    if kind == "inst" then
        if d and type(d.state) == "table" and d.state.id ~= place.inst and type(d.open) == "function" then
            pcall(d.open, place.inst)
        end
        local entry = Q.instanceEntry(place.inst)
        if d and entry and type(d.bringIntoView) == "function" then
            pcall(d.bringIntoView, entry, { view = "world", floor = 0, x = place.x, y = place.y })
        end
        Q.pulseToken = Q.pulseToken + 1
        Q.pulse = { id = questID, start = Q.tick() }
        Q.pulseStep(Q.pulseToken, Q.PULSE_COUNT * 2)
        local text = place.room and string.format(L.INSTQ_SHOWN_ROOM, place.room) or L.INSTQ_SHOWN
        if d and type(d.flashStatus) == "function" then
            pcall(d.flashStatus, text)
        end
        return true
    end
    if Q.gamepad() then
        Q.say(L.INSTQ_GAMEPAD_MAP)
        return false
    end
    if type(ns.openWorldMapSafe) ~= "function" or Q.pcallValue(ns.openWorldMapSafe, place.map) ~= true then
        Q.say(L.INSTQ_MAP_FAILED)
        return false
    end
    return true
end

function Q.setWaypoint(questID)
    questID = Q.idOrNil(questID)
    local item = questID and Q.detailItem(questID)
    local place = item and Q.zonePlace(item)
    if not place then
        Q.say(L.INSTQ_NO_PLACE)
        return false
    end
    local W = Q.tableOrNil(ns.waypoints)
    if not W or type(W.worldPos) ~= "function" or type(W.set) ~= "function" then
        Q.say(L.INSTQ_WAY_FAILED)
        return false
    end
    local ok, instanceID, wx, wy = pcall(W.worldPos, place.map, place.x, place.y)
    if not ok or not Q.numberOrNil(instanceID) or not Q.numberOrNil(wx) or not Q.numberOrNil(wy) then
        Q.say(L.INSTQ_WAY_FAILED)
        return false
    end
    local done, set = pcall(W.set, { i = instanceID, x = wx, y = wy, title = item.title, mapID = place.map })
    if not done or not set then
        Q.say(L.INSTQ_WAY_FAILED)
        return false
    end
    return true
end

function Q.markerSize(big)
    local base = Q.MARKER_SIZE
    local db = Q.db()
    local boss = type(db) == "table" and Q.numberOrNil(db.bossIconSize) or nil
    if boss and boss > 0 then
        base = math.max(Q.MARKER_MIN, math.floor(boss * Q.MARKER_RATIO + 0.5))
    end
    if big then
        return math.floor(base * Q.MARKER_PULSE_RATIO + 0.5)
    end
    return base
end

function Q.markerFor(questID, rec, place, field)
    local item = { id = questID, rec = rec, quest = Q.dataQuest(questID), title = Q.titleOf(questID),
        ship = Q.shipped(questID) }
    rec = rec or Q.EMPTY
    item.lvl = (item.quest and Q.idOrNil(item.quest.lvl, 1000)) or Q.idOrNil(rec.lvl, 1000)
    item.esc = (item.quest and item.quest.escort == true) or rec.esc == true
    item.kind = item.quest and Q.stringOrNil(item.quest.kind) or nil
    local lines = {}
    lines[#lines + 1] = field == "turnin" and L.INSTQ_MARK_TURNIN or L.INSTQ_MARK_GIVER
    local extra = Q.questLines(item)
    for index = 1, #extra do
        lines[#lines + 1] = extra[index]
    end
    return {
        view = "world", floor = 0, x = place.x, y = place.y,
        icon = field == "turnin" and Q.ICON_TURNIN or Q.ICON_GIVER, atlas = false,
        size = Q.markerSize(Q.pulseBig(questID)),
        label = item.title, title = item.title, lines = lines, kind = "quest",
        key = string.format("quest:%d:%s", questID, field),
        questID = questID,
        onClick = function()
            Q.openDetail(questID, place.inst)
        end,
    }
end

function Q.markers(id, entry, layout)
    local out = {}
    id = Q.idOrNil(id, Q.MAX_MAP)
    local store = Q.store(false)
    if not id or not Q.markersOn() then
        return out
    end
    local ids = Q.allIDs(store)
    local groups, order = {}, {}
    local fields = { "giver", "turnin" }
    for index = 1, #ids do
        local questID = ids[index]
        local rec = store and Q.tableOrNil(store[questID]) or nil
        local ship = Q.shipped(questID)
        for f = 1, #fields do
            local place = Q.tableOrNil((Q.fieldPlace(rec, ship, fields[f])))
            local x, y = place and Q.numberOrNil(place.x), place and Q.numberOrNil(place.y)
            if place and place.inst == id and Q.inUnit(x, y) then
                local key = string.format("%.3f:%.3f", x, y)
                if not groups[key] then
                    groups[key] = {}
                    order[#order + 1] = key
                end
                local list = groups[key]
                list[#list + 1] = Q.markerFor(questID, rec, place, fields[f])
            end
        end
    end
    for g = 1, #order do
        local list = groups[order[g]]
        local count = #list
        for index = 1, count do
            local marker = list[index]
            if count > 1 then
                marker.x = math.max(0, math.min(1, marker.x + (index - (count + 1) / 2) * Q.MARKER_SPREAD))
            end
            out[#out + 1] = marker
        end
    end
    return out
end

function Q.zonePoints(uiMapID)
    local out = {}
    uiMapID = Q.idOrNil(uiMapID, Q.MAX_MAP)
    local store = Q.store(false)
    if not uiMapID or not Q.poiOn() then
        return out
    end
    local ids = Q.allIDs(store)
    for index = 1, #ids do
        local questID = ids[index]
        local rec = store and Q.tableOrNil(store[questID]) or nil
        local ship = Q.shipped(questID)
        local giver = Q.tableOrNil((Q.fieldPlace(rec, ship, "giver")))
        local inst = (rec and Q.idOrNil(rec.inst, Q.MAX_MAP)) or (ship and ship.inst)
        local x, y = giver and Q.numberOrNil(giver.x), giver and Q.numberOrNil(giver.y)
        if giver and inst and giver.map == uiMapID and Q.inUnit(x, y) then
            local title = Q.titleOf(questID)
            local item = { id = questID, rec = rec, quest = Q.dataQuest(questID), title = title, ship = ship }
            rec = rec or Q.EMPTY
            item.lvl = (item.quest and Q.idOrNil(item.quest.lvl, 1000)) or Q.idOrNil(rec.lvl, 1000)
            item.esc = (item.quest and item.quest.escort == true) or rec.esc == true
            item.kind = item.quest and Q.stringOrNil(item.quest.kind) or nil
            out[#out + 1] = {
                x = x, y = y, icon = Q.ICON_GIVER, atlas = false, size = Q.POI_SIZE,
                title = string.format(L.INSTQ_POI_TITLE, title, Q.instanceName(inst)), kind = "quest",
                lines = Q.questLines(item), key = string.format("quest:%d", questID), questID = questID,
                onClick = function()
                    Q.openDetail(questID, inst)
                end,
            }
        end
    end
    return out
end

Q.panelDef = {
    label = Q.PANEL_LABEL,
    build = function(parent)
        return Q.buildPanel(parent)
    end,
    refresh = function(frame, id, entry)
        local ok, err = pcall(Q.refreshPanel, frame, id, entry)
        if not ok then
            Q.fail(err)
        end
    end,
    hide = function(frame)
        local ok, err = pcall(Q.hidePanel, frame)
        if not ok then
            Q.fail(err)
        end
    end,
}

function Q.markerProvider(id, entry, layout)
    local ok, list = pcall(Q.markers, id, entry, layout)
    if not ok then
        Q.fail(list)
        return {}
    end
    return list
end

function Q.zoneProvider(uiMapID)
    local ok, list = pcall(Q.zonePoints, uiMapID)
    if not ok then
        Q.fail(list)
        return {}
    end
    return list
end

function Q.connect()
    local d = Q.maps()
    if not Q.connected.panel and d and type(d.addPanel) == "function" then
        Q.connected.panel = pcall(d.addPanel, Q.PANEL_KEY, Q.panelDef) == true
    end
    if not Q.connected.markers and d and type(d.addMarkerProvider) == "function" then
        Q.connected.markers = pcall(d.addMarkerProvider, Q.markerProvider) == true
    end
    local poi = Q.tableOrNil(ns.mapPOI)
    if not Q.connected.poi and poi and type(poi.addProvider) == "function" then
        Q.connected.poi = pcall(poi.addProvider, Q.zoneProvider) == true
    end
    local done = Q.connected.panel and Q.connected.markers and Q.connected.poi
    if not done and not Q.pendingRegistered then
        if type(ns.instanceQuestsPending) ~= "table" then
            ns.instanceQuestsPending = {}
        end
        table.insert(ns.instanceQuestsPending, Q.connect)
        Q.pendingRegistered = true
    end
    return done
end

function Q.scanRanges()
    local data = Q.tableOrNil(ns.mapQuestScan)
    local ranges = {}
    if not data then
        return ranges
    end
    for index = 1, #data do
        local range = Q.tableOrNil(data[index])
        local first = range and Q.idOrNil(range[1])
        local last = range and Q.idOrNil(range[2])
        if first and last and first <= last and last - first < Q.SCAN_SPAN then
            ranges[#ranges + 1] = { first, last }
        end
    end
    return ranges
end

function Q.scanTotal(ranges)
    local total = 0
    for index = 1, #ranges do
        total = total + ranges[index][2] - ranges[index][1] + 1
    end
    return total
end

function Q.scanNext()
    local s = Q.scan
    local ranges = s.ranges or Q.EMPTY
    while s.range <= #ranges do
        local range = ranges[s.range]
        if not s.id or s.id < range[1] then
            s.id = range[1]
        end
        if s.id <= range[2] then
            local id = s.id
            s.id = s.id + 1
            return id
        end
        s.range = s.range + 1
        s.id = nil
    end
    return nil
end

function Q.scanEvent(on)
    local frame = Q.eventFrame
    if not frame or Q.scan.registered == on then
        return
    end
    if on then
        Q.scan.registered = Q.try(frame, "RegisterEvent", Q.SCAN_EVENT) == true
    else
        Q.try(frame, "UnregisterEvent", Q.SCAN_EVENT)
        Q.scan.registered = false
    end
end

function Q.scanSave()
    local db = Q.db()
    if db == Q.EMPTY then
        return
    end
    local s = Q.scan
    db.questScanPos = { range = s.range, id = s.id, requested = s.requested, loaded = s.loaded, failed = s.failed }
end

function Q.scanRestore()
    local s = Q.scan
    s.range, s.id, s.requested, s.loaded, s.failed = 1, nil, 0, 0, 0
    local db = Q.db()
    local saved = db ~= Q.EMPTY and Q.tableOrNil(db.questScanPos) or nil
    if not saved then
        return false
    end
    local range = Q.idOrNil(saved.range)
    if not range or range > #s.ranges then
        return false
    end
    s.range = range
    s.id = Q.idOrNil(saved.id)
    s.requested = Q.numberOrNil(saved.requested) or 0
    s.loaded = Q.numberOrNil(saved.loaded) or 0
    s.failed = Q.numberOrNil(saved.failed) or 0
    return true
end

function Q.scanStart()
    local s = Q.scan
    if s.active then
        Q.say(L.INSTQ_SCAN_RUNNING)
        return false
    end
    if not (C_QuestLog and type(C_QuestLog.RequestLoadQuestByID) == "function") then
        Q.say(L.INSTQ_SCAN_NO_API)
        return false
    end
    local ranges = Q.scanRanges()
    if #ranges == 0 then
        Q.say(L.INSTQ_SCAN_NO_DATA)
        return false
    end
    s.ranges = ranges
    s.total = Q.scanTotal(ranges)
    local resumed = Q.scanRestore()
    s.active = true
    s.token = s.token + 1
    Q.scanEvent(true)
    if resumed and s.requested > 0 then
        Q.say(string.format(L.INSTQ_SCAN_RESUME, s.requested, s.total))
    else
        Q.say(string.format(L.INSTQ_SCAN_START, s.total, math.ceil(s.total / Q.SCAN_BATCH / 60)))
    end
    Q.scanStep(s.token)
    return true
end

function Q.scanStep(token)
    local s = Q.scan
    if not s.active or token ~= s.token then
        return
    end
    for _ = 1, Q.SCAN_BATCH do
        local id = Q.scanNext()
        if not id then
            Q.scanFinish()
            return
        end
        pcall(C_QuestLog.RequestLoadQuestByID, id)
        s.requested = s.requested + 1
        if s.requested % Q.SCAN_REPORT == 0 then
            Q.say(string.format(L.INSTQ_SCAN_PROGRESS, s.requested, s.total, s.loaded, s.failed))
        end
    end
    Q.scanSave()
    if not Q.after(Q.SCAN_GAP, function()
        Q.scanStep(token)
    end) then
        Q.scanStop(true)
    end
end

function Q.scanFinish()
    local s = Q.scan
    s.active = false
    s.token = s.token + 1
    local token = s.token
    local db = Q.db()
    if db ~= Q.EMPTY then
        db.questScanPos = nil
    end
    Q.say(string.format(L.INSTQ_SCAN_DONE, s.requested, s.loaded, s.failed))
    Q.say(L.INSTQ_SCAN_HINT)
    if not Q.after(Q.SCAN_LINGER, function()
        if not Q.scan.active and Q.scan.token == token then
            Q.scanEvent(false)
        end
    end) then
        Q.scanEvent(false)
    end
end

function Q.scanStop(quiet)
    local s = Q.scan
    if not s.active then
        if not quiet then
            Q.say(L.INSTQ_SCAN_IDLE)
        end
        return false
    end
    s.active = false
    s.token = s.token + 1
    Q.scanSave()
    Q.scanEvent(false)
    if not quiet then
        Q.say(string.format(L.INSTQ_SCAN_STOPPED, s.requested, s.total))
    end
    return true
end

function Q.scanStatus()
    local s = Q.scan
    local total = s.total
    if total == 0 then
        total = Q.scanTotal(Q.scanRanges())
    end
    local requested = s.requested
    if not s.active then
        local db = Q.db()
        local saved = db ~= Q.EMPTY and Q.tableOrNil(db.questScanPos) or nil
        requested = saved and Q.numberOrNil(saved.requested) or requested
    end
    Q.say(string.format(L.INSTQ_SCAN_STATUS, s.active and L.INSTQ_SCAN_ACTIVE or L.INSTQ_SCAN_INACTIVE,
        requested, total, s.loaded, s.failed))
end

function Q.onLoadResult(questID, success)
    local s = Q.scan
    if not s.registered then
        return
    end
    if not Q.idOrNil(questID) then
        return
    end
    if not Q.isSecret(success) and success then
        s.loaded = s.loaded + 1
    else
        s.failed = s.failed + 1
    end
end

function Q.counts()
    local c = { total = 0, own = 0, guild = 0, giver = 0, turnin = 0, inst = 0, escort = 0 }
    local store = Q.store(false)
    if not store then
        return c
    end
    for id, rec in pairs(store) do
        rec = Q.tableOrNil(rec)
        if Q.idOrNil(id) and rec then
            c.total = c.total + 1
            if rec.src == "guild" then
                c.guild = c.guild + 1
            else
                c.own = c.own + 1
            end
            if Q.tableOrNil(rec.giver) then
                c.giver = c.giver + 1
            end
            if Q.tableOrNil(rec.turnin) then
                c.turnin = c.turnin + 1
            end
            if Q.idOrNil(rec.inst, Q.MAX_MAP) then
                c.inst = c.inst + 1
            end
            if rec.esc == true then
                c.escort = c.escort + 1
            end
        end
    end
    return c
end

function Q.onOff(value)
    return value and L.STATE_ON or L.STATE_OFF
end

function Q.summary()
    local c = Q.counts()
    Q.say(string.format(L.INSTQ_SUMMARY, c.total, c.giver, c.turnin, c.inst, c.guild, Q.stats.sent))
    return c
end

function Q.debug()
    local c = Q.summary()
    Q.say(string.format(L.INSTQ_DBG_DETAIL, c.own, c.guild, c.escort, Q.dataCount(),
        tostring(ns.mapQuestsBuild or "-")))
    local s = Q.stats
    Q.say(string.format(L.INSTQ_DBG_SHARE, s.sent, s.received, s.added, s.merged, s.duplicates, s.rejected,
        s.ignored))
    Q.say(string.format(L.INSTQ_DBG_OPTIONS, Q.onOff(Q.learnOn()), Q.onOff(Q.shareOn()), Q.onOff(Q.poiOn())))
    Q.say(string.format(L.INSTQ_DBG_LINKS, Q.onOff(Q.connected.panel), Q.onOff(Q.connected.markers),
        Q.onOff(Q.connected.poi)))
    Q.say(string.format(L.INSTQ_DBG_ERROR, Q.failures, Q.lastError or L.INSTQ_NONE))
    Q.say(string.format(L.QFIND_DBG_MARKERS, Q.onOff(Q.markersOn()), Q.onOff(Q.poiOn())))
    local finder = Q.finder()
    if finder and type(finder.debugLines) == "function" then
        local lines = finder.debugLines()
        for index = 1, #lines do
            Q.say(lines[index])
        end
    end
end

function Q.clear(word)
    local now = Q.tick()
    local confirmed = (word and Q.CLEAR_WORDS[word]) or (Q.clearArmed and now - Q.clearArmed <= Q.CLEAR_WINDOW)
    if not confirmed then
        Q.clearArmed = now
        Q.say(string.format(L.INSTQ_CLEAR_ASK, Q.counts().total, Q.CLEAR_WINDOW))
        return false
    end
    Q.clearArmed = nil
    local count = Q.counts().total
    local db = Q.db()
    if db ~= Q.EMPTY then
        db.questLearned = {}
    end
    Q.heard = {}
    Q.detail = nil
    Q.say(string.format(L.INSTQ_CLEARED, count))
    Q.changed(Q.inst)
    return true
end

function Q.lowerWords(words)
    local out = {}
    if type(words) ~= "table" then
        return out
    end
    for index = 1, #words do
        local word = words[index]
        if type(word) == "string" and not Q.isSecret(word) then
            out[#out + 1] = string.lower(word)
        end
    end
    return out
end

function Q.scanCommand(words)
    words = Q.lowerWords(words)
    local action = words[1] or "status"
    if action == "start" then
        Q.scanStart()
    elseif action == "stop" then
        Q.scanStop(false)
    elseif action == "status" then
        Q.scanStatus()
    else
        Q.say(L.INSTQ_HELP_QUESTSCAN)
    end
end

function Q.questsCommand(words)
    local raw = type(words) == "table" and words or {}
    words = Q.lowerWords(words)
    local action = words[1]
    local finder = Q.finder()
    if action and finder and finder.isCommand(action) then
        finder.command(action, raw)
        return
    end
    if not action then
        Q.summary()
    elseif action == "debug" then
        Q.debug()
    elseif action == "clear" then
        Q.clear(words[2])
    else
        Q.say(L.INSTQ_HELP_QUESTS)
    end
end

function Q.command(words)
    words = type(words) == "table" and words or {}
    local first = type(words[1]) == "string" and not Q.isSecret(words[1]) and string.lower(words[1]) or nil
    local rest = {}
    for index = 2, #words do
        rest[#rest + 1] = words[index]
    end
    if first == "questscan" then
        Q.scanCommand(rest)
    else
        Q.questsCommand(rest)
    end
end

function Q.onItemInfo()
    if Q.detail and Q.panelShown() then
        Q.schedulePanel()
    end
end

function Q.onEvent(event, ...)
    if Q.isSecret(event) or type(event) ~= "string" then
        return
    end
    if event == "QUEST_DETAIL" then
        Q.learnDialog("giver")
    elseif event == "QUEST_COMPLETE" then
        Q.learnDialog("turnin")
    elseif event == "QUEST_ACCEPTED" then
        Q.onAccepted(...)
    elseif event == Q.SCAN_EVENT then
        Q.onLoadResult(...)
    elseif event == "GET_ITEM_INFO_RECEIVED" then
        Q.onItemInfo()
    elseif event == "PLAYER_LOGIN" then
        Q.connect()
    elseif event == "PLAYER_LOGOUT" then
        Q.scanStop(true)
    end
end

pcall(function()
    local frame = CreateFrame("Frame")
    frame:SetScript("OnEvent", function(_, event, ...)
        local ok, err = pcall(Q.onEvent, event, ...)
        if not ok then
            Q.fail(err)
        end
    end)
    for index = 1, #Q.EVENTS do
        pcall(frame.RegisterEvent, frame, Q.EVENTS[index])
    end
    Q.eventFrame = frame
end)

if type(ns.onLanguageChanged) == "function" then
    ns.onLanguageChanged(function()
        Q.schedulePanel()
    end)
end

Q.connect()
