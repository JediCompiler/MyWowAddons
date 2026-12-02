local ADDON, ns = ...
local L = ns.L

local J = {}
ns.encounterData = J

J.DIFFICULTIES = { 1, 14, 3, 4, 9, 148, 173, 2, 175, 176 }
J.MAX_TIERS = 50
J.MAX_INSTANCES = 500
J.MAX_ENCOUNTERS = 60
J.MAX_LOOT = 200
J.LOOT_TRIES = 3

J.instances = nil
J.encounters = {}
J.lootDone = {}
J.lootTries = {}
J.pendingLoot = nil
J.stats = { pins = 0, matched = 0, instance = nil, lootQueries = 0, lootItems = 0, lootEvents = 0,
    lootReceived = false, scanned = false }

function J.maps()
    local D = ns.instanceMaps
    if type(D) ~= "table" then
        return nil
    end
    return D
end

function J.api()
    return type(C_EncounterJournal) == "table" and type(C_EncounterJournal.GetEncountersOnMap) == "function"
end

function J.lootApi()
    return type(EJ_SelectInstance) == "function" and type(EJ_SelectEncounter) == "function"
        and type(EJ_GetNumLoot) == "function"
        and (type(EJ_GetLootInfoByIndex) == "function" or (type(C_EncounterJournal) == "table"
            and type(C_EncounterJournal.GetLootInfoByIndex) == "function"))
end

function J.uiShown()
    local D = J.maps()
    local frame = EncounterJournal
    if not D or type(frame) ~= "table" then
        return false
    end
    return D.bool(frame.IsShown, frame)
end

function J.scanInstances()
    local D = J.maps()
    if J.instances then
        return J.instances
    end
    local map = {}
    if not D or type(EJ_GetNumTiers) ~= "function" or type(EJ_SelectTier) ~= "function"
        or type(EJ_GetInstanceByIndex) ~= "function" or type(EJ_GetInstanceInfo) ~= "function" then
        J.instances = map
        return map
    end
    if J.uiShown() then
        return map
    end
    J.instances = map
    local current = D.numberOrNil(D.pcallValue(EJ_GetCurrentTier))
    local tiers = D.numberOrNil(D.pcallValue(EJ_GetNumTiers)) or 0
    for tier = 1, math.min(tiers, J.MAX_TIERS) do
        if pcall(EJ_SelectTier, tier) then
            for _, raid in ipairs({ false, true }) do
                for index = 1, J.MAX_INSTANCES do
                    local jid = D.numberOrNil(D.pcallValue(EJ_GetInstanceByIndex, index, raid))
                    if not jid then
                        break
                    end
                    local ok, _, _, _, _, _, _, areaMap, _, _, mapID = pcall(EJ_GetInstanceInfo, jid)
                    areaMap, mapID = ok and D.numberOrNil(areaMap), ok and D.numberOrNil(mapID)
                    if mapID and not map[mapID] then
                        map[mapID] = { jid = jid, map = areaMap }
                    end
                end
            end
        end
    end
    if current then
        pcall(EJ_SelectTier, current)
    end
    J.stats.scanned = true
    return map
end

function J.locate(id)
    local D = J.maps()
    if not D then
        return nil
    end
    local known = J.scanInstances()[id]
    if known and known.map then
        return known
    end
    local current, inside = D.currentInstance()
    if inside and current == id and C_Map and type(C_Map.GetBestMapForUnit) == "function" then
        local mapID = D.numberOrNil(D.pcallValue(C_Map.GetBestMapForUnit, "player"))
        local jid = mapID and D.numberOrNil(D.pcallValue(EJ_GetInstanceForMap, mapID))
        if mapID then
            local found = { jid = jid or (known and known.jid), map = mapID }
            J.scanInstances()[id] = found
            return found
        end
    end
    return known
end

function J.floorMaps(base)
    local D = J.maps()
    local list, seen = {}, {}
    local function add(mapID)
        mapID = D.numberOrNil(mapID)
        if mapID and not seen[mapID] then
            seen[mapID] = true
            list[#list + 1] = mapID
        end
    end
    add(base)
    if type(C_Map) ~= "table" then
        return list
    end
    local group = D.numberOrNil(D.pcallValue(C_Map.GetMapGroupID, base))
    local members = group and D.tableOrNil(D.pcallValue(C_Map.GetMapGroupMembersInfo, group))
    if members then
        for index = 1, #members do
            local member = D.tableOrNil(members[index])
            add(member and member.mapID)
        end
    end
    local children = D.tableOrNil(D.pcallValue(C_Map.GetMapChildrenInfo, base))
    if children then
        for index = 1, #children do
            local child = D.tableOrNil(children[index])
            add(child and child.mapID)
        end
    end
    return list
end

function J.encounterInfo(eid)
    local D = J.maps()
    if type(EJ_GetEncounterInfo) ~= "function" then
        return nil
    end
    local ok, name, _, _, _, _, jinst, dungeonEncounter = pcall(EJ_GetEncounterInfo, eid)
    if not ok then
        return nil
    end
    return D.stringOrNil(name), D.numberOrNil(dungeonEncounter), D.numberOrNil(jinst)
end

function J.match(id, name, dungeonEncounter)
    local D = J.maps()
    if dungeonEncounter then
        local list = D.bossList(id)
        for index = 1, #list do
            if list[index].encounter == dungeonEncounter then
                return list[index]
            end
        end
    end
    return name and D.bossByName(id, name) or nil
end

function J.store(field, id, create)
    local D = J.maps()
    return D.subTable(D.dbTable(field, create), D.numberOrNil(id), create)
end

function J.pin(pin)
    local D = J.maps()
    pin = D.tableOrNil(pin)
    if not pin then
        return nil
    end
    local eid = D.numberOrNil(pin.encounterID)
    local x = D.numberOrNil(pin.mapX) or D.numberOrNil(pin.x)
    local y = D.numberOrNil(pin.mapY) or D.numberOrNil(pin.y)
    if not eid or not D.inUnit(x, y) then
        return nil
    end
    return eid, x, y
end

function J.refresh(id)
    local D = J.maps()
    id = D and D.numberOrNil(id)
    local entry = id and D.entry(id)
    if not entry or #D.bossList(id) == 0 or not J.api() then
        return 0
    end
    local info = J.locate(id)
    if not info or not info.map then
        return 0
    end
    local pins, matched = 0, 0
    local found = {}
    local maps = J.floorMaps(info.map)
    for index = 1, #maps do
        local mapID = maps[index]
        local floor = D.floorForMap(entry, mapID)
        local list = D.tableOrNil(D.pcallValue(C_EncounterJournal.GetEncountersOnMap, mapID))
        if list then
            for position = 1, #list do
                local eid, x, y = J.pin(list[position])
                if eid then
                    pins = pins + 1
                    local name, dungeonEncounter, jinst = J.encounterInfo(eid)
                    local boss = J.match(id, name, dungeonEncounter)
                    if boss and floor and not found[boss.key] then
                        found[boss.key] = { floor = floor, x = D.round(x), y = D.round(y), encounterID = eid,
                            journalInstanceID = jinst or info.jid }
                        matched = matched + 1
                    end
                    if boss then
                        J.encounters[D.nameKey(id, boss.key)] = eid
                    end
                end
            end
        end
    end
    if matched > 0 then
        local store = J.store("bossJournal", id, true)
        if store then
            for key, record in pairs(found) do
                store[key] = record
            end
        end
    end
    J.stats.pins, J.stats.matched, J.stats.instance = pins, matched, id
    return matched
end

function J.spot(id, key)
    local D = J.maps()
    local store = J.store("bossJournal", id, false)
    local raw = store and D.tableOrNil(store[key])
    if not raw then
        return nil
    end
    local x, y, floor = D.numberOrNil(raw.x), D.numberOrNil(raw.y), D.numberOrNil(raw.floor)
    if not D.inUnit(x, y) or not floor then
        return nil
    end
    return { view = "art", floor = math.floor(floor), x = x, y = y, encounterID = D.numberOrNil(raw.encounterID) }
end

function J.encounterFor(id, key, info)
    local D = J.maps()
    local tag = D.nameKey(id, key)
    if J.encounters[tag] then
        return J.encounters[tag]
    end
    local store = J.store("bossJournal", id, false)
    local raw = store and D.tableOrNil(store[key])
    local eid = raw and D.numberOrNil(raw.encounterID)
    if eid then
        J.encounters[tag] = eid
        return eid
    end
    if not info or not info.jid or type(EJ_GetEncounterInfoByIndex) ~= "function" then
        return nil
    end
    for index = 1, J.MAX_ENCOUNTERS do
        local ok, name, _, journalEncounter, _, _, _, dungeonEncounter = pcall(EJ_GetEncounterInfoByIndex, index,
            info.jid)
        journalEncounter = ok and D.numberOrNil(journalEncounter)
        if not journalEncounter then
            break
        end
        local boss = J.match(id, D.stringOrNil(name), D.numberOrNil(dungeonEncounter))
        if boss then
            J.encounters[D.nameKey(id, boss.key)] = journalEncounter
        end
    end
    return J.encounters[tag]
end

function J.lootItem(index)
    local D = J.maps()
    local fn = type(C_EncounterJournal) == "table" and C_EncounterJournal.GetLootInfoByIndex or EJ_GetLootInfoByIndex
    if type(fn) ~= "function" then
        fn = EJ_GetLootInfoByIndex
    end
    if type(fn) ~= "function" then
        return nil
    end
    local ok, value = pcall(fn, index)
    if not ok then
        return nil
    end
    if type(value) == "table" then
        if D.isSecretTable(value) then
            return nil
        end
        return D.numberOrNil(value.itemID)
    end
    return D.numberOrNil(value)
end

function J.pickDifficulty()
    local D = J.maps()
    if type(EJ_SetDifficulty) ~= "function" then
        return
    end
    for index = 1, #J.DIFFICULTIES do
        local difficulty = J.DIFFICULTIES[index]
        if type(EJ_IsValidInstanceDifficulty) ~= "function" or D.bool(EJ_IsValidInstanceDifficulty, difficulty) then
            pcall(EJ_SetDifficulty, difficulty)
            return
        end
    end
end

function J.readLoot()
    local D = J.maps()
    local items, seen = {}, {}
    local count = D.numberOrNil(D.pcallValue(EJ_GetNumLoot)) or 0
    for index = 1, math.min(count, J.MAX_LOOT) do
        local itemID = J.lootItem(index)
        if itemID and not seen[itemID] then
            seen[itemID] = true
            items[#items + 1] = itemID
        end
    end
    return items
end

function J.queryLoot(id, key)
    local D = J.maps()
    local tag = D.nameKey(id, key)
    if J.lootDone[tag] or not J.lootApi() or J.uiShown() then
        return false
    end
    local tries = (J.lootTries[tag] or 0) + 1
    J.lootTries[tag] = tries
    if tries > J.LOOT_TRIES then
        J.lootDone[tag] = true
        return false
    end
    local info = J.locate(id)
    local eid = J.encounterFor(id, key, info)
    local jid = info and info.jid
    if not eid or not jid then
        J.lootDone[tag] = true
        return false
    end
    J.stats.lootQueries = J.stats.lootQueries + 1
    local classID, specID
    if type(EJ_GetLootFilter) == "function" then
        local ok, a, b = pcall(EJ_GetLootFilter)
        if ok then
            classID, specID = D.numberOrNil(a), D.numberOrNil(b)
        end
    end
    local difficulty = D.numberOrNil(D.pcallValue(EJ_GetDifficulty))
    local items = {}
    if pcall(EJ_SelectInstance, jid) and pcall(EJ_SelectEncounter, eid) then
        J.pickDifficulty()
        if type(EJ_SetLootFilter) == "function" then
            pcall(EJ_SetLootFilter, 0, 0)
        end
        items = J.readLoot()
    end
    if type(EJ_SetLootFilter) == "function" and classID then
        pcall(EJ_SetLootFilter, classID, specID or 0)
    end
    if difficulty and type(EJ_SetDifficulty) == "function" then
        pcall(EJ_SetDifficulty, difficulty)
    end
    if #items > 0 then
        local store = J.store("lootJournal", id, true)
        if store then
            store[key] = items
        end
        J.lootDone[tag] = true
        J.pendingLoot = nil
        J.stats.lootItems = J.stats.lootItems + #items
        J.stats.lootReceived = true
        return true
    end
    J.pendingLoot = { id = id, key = key }
    return false
end

function J.loot(id, key)
    local D = J.maps()
    if not D or not D.numberOrNil(id) or type(key) ~= "string" then
        return nil
    end
    J.queryLoot(id, key)
    local store = J.store("lootJournal", id, false)
    local list = store and D.tableOrNil(store[key])
    if not list then
        return nil
    end
    local items = {}
    for index = 1, #list do
        local itemID = D.numberOrNil(list[index])
        if itemID then
            items[#items + 1] = itemID
        end
    end
    return items
end

function J.lootArrived()
    local D = J.maps()
    J.stats.lootEvents = J.stats.lootEvents + 1
    local pending = J.pendingLoot
    if not D or not pending then
        return
    end
    if J.queryLoot(pending.id, pending.key) and D.loot and D.loot.id == pending.id and D.loot.key == pending.key then
        D.renderLoot()
    end
end

function J.countStore(field)
    local D = J.maps()
    local count = 0
    local store = D.dbTable(field, false)
    if store then
        for id, list in pairs(store) do
            if D.numberOrNil(id) and type(list) == "table" then
                for key in pairs(list) do
                    if type(key) == "string" then
                        count = count + 1
                    end
                end
            end
        end
    end
    return count
end

function J.debug()
    local D = J.maps()
    if not D then
        return
    end
    local current = D.currentBossInstance()
    if current then
        J.refresh(current)
    end
    local id = current or D.state.id
    local s = J.stats
    D.say(string.format(L.BOSS_DBG_BLIZZARD, D.yesNo(J.api()), D.yesNo(J.lootApi()),
        id and tostring(id) or L.INST_NONE, s.instance == id and s.pins or 0, s.instance == id and s.matched or 0,
        J.countStore("bossJournal"), J.countStore("lootJournal"), D.yesNo(s.lootReceived), s.lootEvents))
end

function J.onEvent(event)
    local D = J.maps()
    if not D or D.isSecret(event) then
        return
    end
    if event == "EJ_LOOT_DATA_RECIEVED" then
        J.lootArrived()
    elseif event == "PLAYER_ENTERING_WORLD" then
        local id = D.currentBossInstance()
        if id and J.refresh(id) > 0 and D.isShown() and D.state.id == id then
            D.refresh()
        end
    end
end

pcall(function()
    local events = CreateFrame("Frame")
    events:SetScript("OnEvent", function(_, event)
        local ok, err = pcall(J.onEvent, event)
        if not ok and type(ns.instanceMaps) == "table" and type(ns.instanceMaps.fail) == "function" then
            pcall(ns.instanceMaps.fail, err)
        end
    end)
    for _, name in ipairs({ "PLAYER_ENTERING_WORLD", "EJ_LOOT_DATA_RECIEVED" }) do
        pcall(events.RegisterEvent, events, name)
    end
    J.eventFrame = events
end)
