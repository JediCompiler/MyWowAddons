local ADDON, ns = ...

local S = {}
ns.sync = S

S.PREFIX = "BMAPSYNC"
S.LIB = "BetterSync-1.0"
S.DISPLAY = "BetterSync"
S.ERROR_MAX = 20
S.MESSAGE_MAX = 120
S.NAME_MAX = 40
S.EARLY_MAX = 50
S.QUEST_SCALE = 10000
S.errorKeys = {}
S.errorCount = 0
S.early = {}
S.registered = false

function S.isSecret(value)
    if type(issecretvalue) == "function" then
        local ok, secret = pcall(issecretvalue, value)
        if ok and secret then
            return true
        end
    end
    return false
end

function S.isSecretTable(value)
    if type(issecrettable) == "function" then
        local ok, secret = pcall(issecrettable, value)
        if ok and secret then
            return true
        end
    end
    return false
end

function S.lib()
    if type(LibStub) ~= "table" then
        return nil
    end
    local ok, lib = pcall(LibStub, S.LIB, true)
    if ok and type(lib) == "table" then
        return lib
    end
    return nil
end

function S.store()
    if type(ns.getDB) ~= "function" then
        return nil
    end
    local ok, db = pcall(ns.getDB)
    if not ok or type(db) ~= "table" or S.isSecretTable(db) then
        return nil
    end
    if type(db.sync) ~= "table" or S.isSecretTable(db.sync) then
        db.sync = {}
    end
    return db.sync
end

function S.version()
    local core = ns.core
    if type(core) == "table" and type(core.ownVersion) == "function" then
        local ok, value = pcall(core.ownVersion)
        if ok and type(value) == "string" then
            return value
        end
    end
    local log = ns.errorLog
    if type(log) == "table" and type(log.version) == "function" then
        local ok, value = pcall(log.version)
        if ok and type(value) == "string" then
            return value
        end
    end
    if type(log) == "table" and type(log.VERSION) == "string" then
        return log.VERSION
    end
    return nil
end

function S.language()
    return ns.activeLanguage
end

S.HELP_LINES = 7

function S.localText(key)
    if type(key) ~= "string" or type(ns.hasText) ~= "function" then
        return nil
    end
    local L = ns.L
    if key == "HELP" then
        local lines = {}
        for index = 1, S.HELP_LINES do
            local name = "BSYNC_HELP_" .. index
            if not ns.hasText(name) then
                return nil
            end
            lines[index] = L[name]
        end
        return lines
    end
    local name = "BSYNC_" .. key
    if ns.hasText(name) then
        return L[name]
    end
    return nil
end

function S.onVersion(version, sender)
    local core = ns.core
    if type(core) == "table" and type(core.onVersion) == "function" and type(core.stripOwnRealm) == "function" then
        core.onVersion(core.stripOwnRealm(sender), sender, version)
        return
    end
    local lib = S.lib()
    if lib then
        lib:UpdateNotice(ADDON, version, S.version())
    end
end

function S.onReceive(kind, payload)
    if kind ~= "bs" and kind ~= "bl" then
        return
    end
    local maps = ns.instanceMaps
    if type(maps) == "table" and type(maps.syncReceive) == "function" then
        maps.syncReceive(kind, payload)
    end
end

function S.onSetting()
    local hub = ns.hub
    if type(hub) == "table" and type(hub.settingChanged) == "function" then
        pcall(hub.settingChanged, "BMAPS_BETTERSYNC")
    end
end

function S.register()
    local lib = S.lib()
    local store = S.store()
    if not lib or not store then
        return false
    end
    local done = lib:Register(ADDON, S.PREFIX, store, {
        onReceive = S.onReceive,
        onVersion = S.onVersion,
        onSetting = S.onSetting,
        language = S.language,
        text = S.localText,
        displayName = S.DISPLAY,
        version = S.version,
    })
    S.registered = done ~= nil
    if S.registered then
        local early = S.early
        S.early = {}
        for index = 1, #early do
            local item = early[index]
            pcall(lib.Queue, lib, ADDON, item[1], item[2], item[3])
        end
    end
    return S.registered
end

function S.queue(kind, key, payload)
    local lib = S.lib()
    if not lib then
        return false
    end
    if not S.registered then
        if #S.early < S.EARLY_MAX then
            S.early[#S.early + 1] = { kind, key, payload }
        end
        return false
    end
    local ok, result = pcall(lib.Queue, lib, ADDON, kind, key, payload)
    return ok and result == true
end

function S.selfTag(lib)
    local ok, name = pcall(UnitName, "player")
    if not ok or S.isSecret(name) or type(name) ~= "string" then
        return ""
    end
    return string.sub(lib:Hash(name), 1, 4)
end

function S.error(entry)
    if type(entry) ~= "table" or entry.addon ~= ADDON or entry.kind == "debug" then
        return false
    end
    local lib = S.lib()
    if not lib then
        return false
    end
    local message = lib:Clean(entry.msg, S.MESSAGE_MAX)
    if message == "" then
        return false
    end
    local key = "e" .. lib:Hash(tostring(entry.kind) .. ";" .. message) .. S.selfTag(lib)
    if not S.errorKeys[key] then
        if S.errorCount >= S.ERROR_MAX then
            return false
        end
        S.errorCount = S.errorCount + 1
        S.errorKeys[key] = true
    end
    local version = lib:Clean(entry.version or S.version() or "?", 20)
    local count = tonumber(entry.count) or 1
    local payload = string.format("%s;%s;%d;%s", version, lib:Clean(entry.kind, 12), count, message)
    return S.queue("er", key, payload)
end

function S.number(value)
    return string.format("%.4f", tonumber(value) or 0)
end

function S.boss(id, key, pos)
    id = tonumber(id)
    if not id or type(key) ~= "string" or type(pos) ~= "table" then
        return false
    end
    local lib = S.lib()
    if not lib or string.find(key, "[;|%c]") then
        return false
    end
    local floor = pos.view == "world" and "w" or tostring(math.floor(tonumber(pos.floor) or 0))
    local payload = string.format("%d;%s;%s;%s;%s;%d", id, key, floor, S.number(pos.x), S.number(pos.y),
        math.floor(tonumber(pos.n) or 1))
    local room = S.text(lib, pos.room)
    if pos.rough == true then
        payload = payload .. ";" .. room .. ";R"
    elseif room ~= "" then
        payload = payload .. ";" .. room
    end
    return S.queue("bs", id .. ":" .. key, payload)
end

function S.text(lib, value)
    if type(value) ~= "string" or S.isSecret(value) then
        return ""
    end
    return lib:Clean(value, S.NAME_MAX)
end

function S.count(value)
    value = tonumber(value)
    if not value or S.isSecret(value) then
        return 1
    end
    return math.max(0, math.floor(value))
end

function S.bossZone(id, key, zone, mini, n)
    id = tonumber(id)
    if not id or type(key) ~= "string" then
        return false
    end
    local lib = S.lib()
    if not lib or string.find(key, "[;|%c]") then
        return false
    end
    local payload = string.format("%d;%s;%s;%s;%d", id, key, S.text(lib, zone), S.text(lib, mini), S.count(n))
    return S.queue("bz", id .. ":" .. key .. ":z", payload)
end

function S.roomSeen(id, zone, mini, matched, n)
    id = tonumber(id)
    if not id or type(zone) ~= "string" or S.isSecret(zone) or zone == "" then
        return false
    end
    local lib = S.lib()
    if not lib then
        return false
    end
    local payload = string.format("%d;%s;%s;%d;%d", id, S.text(lib, zone), S.text(lib, mini), matched and 1 or 0,
        S.count(n))
    return S.queue("rs", id .. ":" .. string.sub(lib:Hash(zone), 1, 4), payload)
end

function S.questScale()
    local quests = ns.instanceQuests
    local scale = type(quests) == "table" and tonumber(quests.SCALE) or nil
    return scale or S.QUEST_SCALE
end

function S.quest(questID, field, rec)
    questID = tonumber(questID)
    if not questID or type(rec) ~= "table" or S.isSecretTable(rec) then
        return false
    end
    local place = rec[field]
    local inst = tonumber(rec.inst)
    if type(place) ~= "table" or S.isSecretTable(place) or not inst then
        return false
    end
    local lib = S.lib()
    if not lib then
        return false
    end
    local npc = math.floor(tonumber(place.npc) or 0)
    local map = math.floor(tonumber(place.map) or 0)
    local mx, my = 0, 0
    local x, y = tonumber(place.x), tonumber(place.y)
    if map > 0 and x and y and x >= 0 and x <= 1 and y >= 0 and y <= 1 then
        local scale = S.questScale()
        mx, my = math.floor(x * scale + 0.5), math.floor(y * scale + 0.5)
    end
    local tag = field == "turnin" and "t" or "g"
    local payload = string.format("%d;%d;%d;%d;%d;%d;%s;%s", questID, npc, map, mx, my, math.floor(inst),
        S.text(lib, place.room), S.text(lib, place.name))
    return S.queue("q" .. tag, questID .. ":" .. tag, payload)
end

S.GRAVE_GRID = 20
S.GRAVE_SOURCES = { api = true, spawn = true, npc = true }

function S.graveyard(i, x, y, n, src, mapID, key)
    i, x, y = tonumber(i), tonumber(x), tonumber(y)
    if not i or not x or not y or S.isSecret(i) or S.isSecret(x) or S.isSecret(y) or not S.GRAVE_SOURCES[src] then
        return false
    end
    if not S.lib() then
        return false
    end
    if type(key) ~= "string" or S.isSecret(key) or string.find(key, "[^%d:%-]") then
        key = string.format("%d:%d", math.floor(x / S.GRAVE_GRID), math.floor(y / S.GRAVE_GRID))
    end
    i = math.floor(i)
    local payload = string.format("%d;%.1f;%.1f;%d;%s;%d", i, x, y, S.count(n), src,
        math.floor(tonumber(mapID) or 0))
    return S.queue("gy", i .. ":" .. key, payload)
end

S.FLIGHT_NODE = "^n%d+$"

function S.flightTime(origin, dest, seconds, hops, n)
    seconds, hops = tonumber(seconds), tonumber(hops)
    if type(origin) ~= "string" or type(dest) ~= "string" or S.isSecret(origin) or S.isSecret(dest)
        or not seconds or S.isSecret(seconds) or seconds <= 0 or (hops and S.isSecret(hops)) then
        return false
    end
    if not string.find(origin, S.FLIGHT_NODE) or not string.find(dest, S.FLIGHT_NODE) or origin == dest then
        return false
    end
    if not S.lib() then
        return false
    end
    local payload = string.format("%d;%d;%d", math.floor(seconds + 0.5), math.max(0, math.floor(hops or 0)),
        S.count(n))
    return S.queue("ft", origin .. ":" .. dest, payload)
end

function S.counts()
    local store = S.store()
    local queue = store and type(store.queue) == "table" and #store.queue or 0
    local received = store and type(store.receivedOrder) == "table" and #store.receivedOrder or 0
    return { enabled = S.enabled(), collecting = S.collecting(), queue = queue, received = received }
end

function S.loot(id, key, itemID, count, name)
    id, itemID = tonumber(id), tonumber(itemID)
    if not id or not itemID or type(key) ~= "string" then
        return false
    end
    local lib = S.lib()
    if not lib or string.find(key, "[;|%c]") then
        return false
    end
    local payload = string.format("%d;%s;%d;%d;%s", id, key, itemID, math.floor(tonumber(count) or 1),
        lib:Clean(name or "", S.NAME_MAX))
    return S.queue("bl", id .. ":" .. key .. ":" .. itemID, payload)
end

function S.enabled()
    local store = S.store()
    return not store or store.enabled ~= false
end

function S.setEnabled(value)
    local lib = S.lib()
    if lib and S.registered then
        lib:SetEnabled(value and true or false)
        return
    end
    local store = S.store()
    if store then
        store.enabled = value and true or false
        store.consentShown = true
    end
end

function S.collecting()
    local lib = S.lib()
    return lib and S.registered and lib:IsCollector(ADDON) or false
end

function S.received(kind)
    local lib = S.lib()
    if not lib or not S.registered then
        return {}
    end
    local ok, list = pcall(lib.Received, lib, ADDON, kind)
    if ok and type(list) == "table" then
        return list
    end
    return {}
end

function S.clearReceived(kind)
    local lib = S.lib()
    if lib and S.registered then
        pcall(lib.ClearReceived, lib, ADDON, kind)
    end
end

pcall(function()
    local frame = CreateFrame("Frame")
    frame:SetScript("OnEvent", function(_, event, name)
        if event == "ADDON_LOADED" and name == ADDON then
            pcall(S.register)
        end
    end)
    pcall(frame.RegisterEvent, frame, "ADDON_LOADED")
    S.frame = frame
end)
